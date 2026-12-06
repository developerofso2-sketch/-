#!/usr/bin/env python3
"""Telegram channel publisher: checks, dedupe, wait-until, retry, journal.

Token is read ONLY from the env var named in config.json (never printed).
chat_id: env var, else config.json.

  python3 telegram/publish.py check              # Bot API + channel access
  python3 telegram/publish.py validate DRAFT     # format / length / dup check, no send
  python3 telegram/publish.py send DRAFT [--at HH:MM] [--dry-run]
  python3 telegram/publish.py status [--date YYYY-MM-DD]
  python3 telegram/publish.py recent [N]         # last N published topics
"""
import argparse, datetime as dt, hashlib, html.parser, json, os, re, sys, time
import urllib.error, urllib.parse, urllib.request
from zoneinfo import ZoneInfo

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = json.load(open(os.path.join(HERE, "config.json")))
TZ = ZoneInfo(CFG["timezone"])
HISTORY = os.path.join(HERE, "history.jsonl")
LOG = os.path.join(HERE, "publish_log.jsonl")
ALLOWED_TAGS = {"b", "strong", "i", "em", "u", "ins", "s", "strike", "del", "a",
                "code", "pre", "blockquote", "tg-spoiler", "span"}


def now():
    return dt.datetime.now(TZ)


def log(event, **kw):
    rec = {"ts": now().isoformat(timespec="seconds"), "event": event, **kw}
    with open(LOG, "a", encoding="utf-8") as f:
        f.write(json.dumps(rec, ensure_ascii=False) + "\n")
    print(json.dumps(rec, ensure_ascii=False))


def read_jsonl(path):
    if not os.path.exists(path):
        return []
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def token():
    t = os.environ.get(CFG["token_env"], "").strip()
    if not t:
        sys.exit(f"MISSING: env var {CFG['token_env']} is not set")
    return t


def chat_id():
    c = os.environ.get(CFG["chat_id_env"], "").strip() or str(CFG.get("chat_id", "")).strip()
    if not c:
        sys.exit(f"MISSING: chat_id (env {CFG['chat_id_env']} or telegram/config.json)")
    return c


class ApiError(Exception):
    def __init__(self, msg, retryable, retry_after=None):
        super().__init__(msg); self.retryable = retryable; self.retry_after = retry_after


def api(method, params=None, timeout=30):
    url = f"https://api.telegram.org/bot{token()}/{method}"
    data = urllib.parse.urlencode(params or {}).encode()
    try:
        with urllib.request.urlopen(urllib.request.Request(url, data=data), timeout=timeout) as r:
            body = json.load(r)
    except urllib.error.HTTPError as e:
        try:
            body = json.load(e)
        except Exception:
            raise ApiError(f"HTTP {e.code}", e.code >= 500)
        ra = (body.get("parameters") or {}).get("retry_after")
        raise ApiError(f"HTTP {e.code}: {body.get('description')}", e.code == 429 or e.code >= 500, ra)
    except urllib.error.URLError as e:
        # connection never established -> the message was not sent, safe to retry
        raise ApiError(f"network: {e.reason}", True)
    except TimeoutError:
        # request may have reached Telegram: NOT safe to retry blindly (duplicate risk)
        raise ApiError("timeout (unknown delivery)", False)
    if not body.get("ok"):
        raise ApiError(str(body.get("description")), False)
    return body["result"]


def cmd_check(_):
    me = api("getMe")
    cid = chat_id()
    chat = api("getChat", {"chat_id": cid})
    member = api("getChatMember", {"chat_id": cid, "user_id": me["id"]})
    can_post = member.get("status") == "creator" or member.get("can_post_messages", False) \
        or (chat.get("type") != "channel" and member.get("status") in ("administrator", "member"))
    out = {"bot": "@" + me.get("username", ""), "chat_title": chat.get("title"),
           "chat_type": chat.get("type"), "bot_status": member.get("status"), "can_post": bool(can_post)}
    print(json.dumps(out, ensure_ascii=False, indent=1))
    if not can_post:
        sys.exit("Bot is not allowed to post in this chat (make it admin with 'Post messages').")


class _TagCheck(html.parser.HTMLParser):
    def __init__(self):
        super().__init__(); self.stack = []; self.errors = []; self.text = []

    def handle_starttag(self, tag, attrs):
        if tag not in ALLOWED_TAGS:
            self.errors.append(f"tag <{tag}> not supported by Telegram")
        self.stack.append(tag)

    def handle_endtag(self, tag):
        if not self.stack or self.stack[-1] != tag:
            self.errors.append(f"bad nesting at </{tag}>")
        else:
            self.stack.pop()

    def handle_data(self, d):
        self.text.append(d)


def fingerprint(text):
    t = re.sub(r"\W+", " ", text.lower())
    return hashlib.sha256(t.strip().encode()).hexdigest()[:16]


def load_draft(path):
    d = json.load(open(path, encoding="utf-8"))
    for k in ("date", "format", "topic", "html", "sources"):
        if k not in d:
            sys.exit(f"draft missing field: {k}")
    return d


def validate(d):
    errs = []
    p = _TagCheck(); p.feed(d["html"]); p.close()
    errs += p.errors
    if p.stack:
        errs.append(f"unclosed tags: {p.stack}")
    plain = "".join(p.text)
    if len(plain) > 4096:
        errs.append(f"text too long: {len(plain)} > 4096 chars")
    if len(plain) < 200:
        errs.append("text suspiciously short")
    pl = d.get("poll")
    if pl:
        if not (2 <= len(pl.get("options", [])) <= 10):
            errs.append("poll needs 2..10 options")
        if len(pl.get("question", "")) > 300:
            errs.append("poll question > 300 chars")
    hist = read_jsonl(HISTORY)
    fp = fingerprint(plain)
    for h in hist:
        if h.get("fingerprint") == fp:
            errs.append(f"duplicate text of post from {h['date']}")
        if h.get("date") == d["date"]:
            errs.append(f"already published for {d['date']} (message {h.get('message_id')})")
    return errs, fp, plain


def cmd_validate(a):
    d = load_draft(a.draft)
    errs, fp, plain = validate(d)
    print(json.dumps({"ok": not errs, "errors": errs, "chars": len(plain), "fingerprint": fp},
                     ensure_ascii=False, indent=1))
    sys.exit(1 if errs else 0)


def wait_until(hhmm):
    h, m = map(int, hhmm.split(":"))
    target = now().replace(hour=h, minute=m, second=0, microsecond=0)
    secs = (target - now()).total_seconds()
    if secs > 0:
        print(f"waiting {int(secs)} s until {target.isoformat()}", flush=True)
        time.sleep(secs)


def send_with_retry(method, params, tries=4):
    delay = 20
    for i in range(1, tries + 1):
        try:
            return api(method, params)
        except ApiError as e:
            log("send_error", method=method, attempt=i, error=str(e), retryable=e.retryable)
            if not e.retryable or i == tries:
                raise
            time.sleep(e.retry_after or delay); delay *= 2


def cmd_send(a):
    d = load_draft(a.draft)
    errs, fp, plain = validate(d)
    if errs:
        log("rejected", date=d["date"], errors=errs)
        sys.exit(1)
    if a.dry_run:
        print("DRY RUN OK:", d["topic"], len(plain), "chars"); return
    cid = chat_id(); token()
    if a.at:
        wait_until(a.at)
        errs, fp, plain = validate(d)  # re-check: a parallel run may have posted meanwhile
        if errs:
            log("rejected", date=d["date"], errors=errs); sys.exit(1)
    try:
        res = send_with_retry("sendMessage", {"chat_id": cid, "text": d["html"], "parse_mode": "HTML",
                                              "link_preview_options": json.dumps({"is_disabled": True})})
    except ApiError as e:
        log("failed", date=d["date"], topic=d["topic"], error=str(e)); sys.exit(2)
    rec = {"date": d["date"], "published_at": now().isoformat(timespec="seconds"),
           "message_id": res["message_id"], "format": d["format"], "topic": d["topic"],
           "keywords": d.get("keywords", []), "sources": d["sources"], "fingerprint": fp,
           "draft": os.path.relpath(a.draft, HERE)}
    with open(HISTORY, "a", encoding="utf-8") as f:
        f.write(json.dumps(rec, ensure_ascii=False) + "\n")
    log("published", date=d["date"], message_id=res["message_id"], topic=d["topic"])
    pl = d.get("poll")
    if pl:
        try:
            r2 = send_with_retry("sendPoll", {"chat_id": cid, "question": pl["question"],
                                              "options": json.dumps([{"text": o} for o in pl["options"]]),
                                              "is_anonymous": "true"})
            log("poll_published", date=d["date"], message_id=r2["message_id"])
        except ApiError as e:
            log("poll_failed", date=d["date"], error=str(e))


def cmd_status(a):
    day = a.date or now().date().isoformat()
    hit = [h for h in read_jsonl(HISTORY) if h["date"] == day]
    print(json.dumps({"date": day, "published": bool(hit), "entry": hit[-1] if hit else None},
                     ensure_ascii=False, indent=1))


def cmd_recent(a):
    for h in read_jsonl(HISTORY)[-a.n:]:
        print(f"{h['date']}  [{h['format']}]  {h['topic']}  | {', '.join(h.get('keywords', []))}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); sp = ap.add_subparsers(dest="cmd", required=True)
    sp.add_parser("check").set_defaults(f=cmd_check)
    v = sp.add_parser("validate"); v.add_argument("draft"); v.set_defaults(f=cmd_validate)
    s = sp.add_parser("send"); s.add_argument("draft"); s.add_argument("--at"); s.add_argument("--dry-run", action="store_true"); s.set_defaults(f=cmd_send)
    st = sp.add_parser("status"); st.add_argument("--date"); st.set_defaults(f=cmd_status)
    r = sp.add_parser("recent"); r.add_argument("n", nargs="?", type=int, default=30); r.set_defaults(f=cmd_recent)
    a = ap.parse_args(); a.f(a)
