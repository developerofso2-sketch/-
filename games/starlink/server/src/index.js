// STARLINK online — Cloudflare Worker (free plan).
//
//  GET  /                          health check
//  GET  /ws?code=K7F2&role=host    WebSocket: create room K7F2 (host)
//  GET  /ws?code=K7F2&role=guest   WebSocket: join room K7F2 (guest)
//       Binary frames are game packets and are forwarded unchanged to the other player.
//       Text frames are control messages from the server: {"t":"hosting"|"connected"|"peer_joined"|"peer_left"|
//       "code_taken"|"no_room"|"room_full"}. A host may send the text "kick" to drop the guest.
//  POST /rank/register {id, secret, name}
//  POST /rank/report   {id, secret, name, match_id, opp_id, winner}   winner = player id or "draw"
//  GET  /rank/match?id=MATCH&player=ID
//  GET  /rank/player?id=ID
//  GET  /rank/top
//  GET  /mm?mode=duel|team|capture&id=ID&rating=R&name=N&v=VERSION[&ns=test]   WebSocket: matchmaking queue
//       server -> {"t":"queued"|"status"|"match"|"timeout"|"replaced"}; client may send "cancel"
//  POST /rank/report_team {id, secret, match_id, team_a:[id,id], team_b:[id,id], winner:"a"|"b"|"draw"}
//
// A ranked result is applied only when BOTH players report the same winner for the same match id, once.

const CODE_RE = /^[A-Z0-9]{4,6}$/;
const ID_RE = /^[a-f0-9]{16,64}$/;
const WIN = 25, LOSS = -15, DRAW = 0, START = 100;

function json(obj, status = 200) {
  return new Response(JSON.stringify(obj), {
    status,
    headers: { "content-type": "application/json", "access-control-allow-origin": "*" },
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/" || url.pathname === "/health") {
      return json({ ok: true, service: "starlink-online", time: Date.now() });
    }
    if (url.pathname === "/ws") {
      if (request.headers.get("Upgrade") !== "websocket") return json({ error: "websocket expected" }, 426);
      const code = (url.searchParams.get("code") || "").toUpperCase();
      const role = url.searchParams.get("role");
      if (!CODE_RE.test(code) || (role !== "host" && role !== "guest")) return json({ error: "bad code or role" }, 400);
      const stub = env.ROOMS.get(env.ROOMS.idFromName(code));
      return stub.fetch(request);
    }
    if (url.pathname === "/mm") {
      if (request.headers.get("Upgrade") !== "websocket") return json({ error: "websocket expected" }, 426);
      const ns = url.searchParams.get("ns") === "test" ? "mm-test" : "mm-season1";
      return env.MATCHMAKER.get(env.MATCHMAKER.idFromName(ns)).fetch(request);
    }
    if (url.pathname.startsWith("/rank/")) {
      // Tests send "X-Starlink-Ladder: test" and play on a separate ladder, so the real TOP 50 stays clean.
      const ns = request.headers.get("X-Starlink-Ladder") === "test" ? "test" : "season1";
      const stub = env.LADDER.get(env.LADDER.idFromName(ns));
      return stub.fetch(request);
    }
    return json({ error: "not found" }, 404);
  },
};

// ---------------------------------------------------------------- one room = one Durable Object
// A room has one host (peer 1) and up to 3 guests (peer 2..4; guest slot N -> peer N+1). Star topology:
// guests talk only to the host. Frame headers (1 byte):
//   host  -> server : [target peer (0 = all guests)] + payload   -> guest receives payload only
//   guest -> server : payload                                     -> host receives [sender peer] + payload
// Text frames from the server: {"t":"hosting"} / {"t":"connected"} / {"t":"peer_joined","id":N} /
// {"t":"peer_left","id":N} / code_taken / no_room / room_full / kicked
export class Room {
  constructor(ctx, env) {
    this.ctx = ctx;
  }

  open(tag) {
    // only sockets that are still open (a closing socket can linger in the list for a moment)
    return this.ctx.getWebSockets(tag).filter((w) => w.readyState === 1);
  }

  send(ws, obj) {
    try { ws.send(JSON.stringify(obj)); } catch (e) { /* socket already closing */ }
  }

  peerOf(ws) {
    const tags = this.ctx.getTags(ws);
    if (tags.includes("host")) return 1;
    const t = tags.find((x) => x.startsWith("p"));
    return t ? parseInt(t.slice(1), 10) : 2;
  }

  refuse(server, t, code) {
    // send the reason, let the client close; close ourselves only if it does not (some clients drop a message
    // that arrives in the same moment as the close frame)
    server.accept();
    this.send(server, { t });
    setTimeout(() => { try { server.close(code, t); } catch (e) { /* closed */ } }, 5000);
  }

  async fetch(request) {
    const url = new URL(request.url);
    const role = url.searchParams.get("role");
    const slot = Math.max(1, Math.min(3, parseInt(url.searchParams.get("slot") || "1", 10) || 1));
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    const hosts = this.open("host");
    if (role === "host") {
      if (hosts.length > 0) { this.refuse(server, "code_taken", 4001); return new Response(null, { status: 101, webSocket: client }); }
      this.ctx.acceptWebSocket(server, ["host", "p1"]);
      this.send(server, { t: "hosting" });
      for (const g of this.open("guest")) this.send(server, { t: "peer_joined", id: this.peerOf(g) });
      for (const g of this.open("guest")) this.send(g, { t: "peer_joined", id: 1 });
      return new Response(null, { status: 101, webSocket: client });
    }
    const pid = slot + 1;
    if (hosts.length === 0) { this.refuse(server, "no_room", 4004); return new Response(null, { status: 101, webSocket: client }); }
    if (this.open("p" + pid).length > 0) { this.refuse(server, "room_full", 4003); return new Response(null, { status: 101, webSocket: client }); }
    this.ctx.acceptWebSocket(server, ["guest", "p" + pid]);
    this.send(server, { t: "connected", id: pid });
    for (const h of hosts) this.send(h, { t: "peer_joined", id: pid });
    return new Response(null, { status: 101, webSocket: client });
  }

  async webSocketMessage(ws, message) {
    const from = this.peerOf(ws);
    if (typeof message === "string") {
      if (from === 1 && message.startsWith("kick")) {
        const target = parseInt(message.slice(5) || "0", 10);
        for (const g of this.open("guest")) {
          if (target && this.peerOf(g) !== target) continue;
          this.send(g, { t: "kicked" });
          try { g.close(4005, "kicked"); } catch (e) { /* already closed */ }
        }
      } else if (message === "ping") {
        this.send(ws, { t: "pong" });
      }
      return;
    }
    const data = new Uint8Array(message);
    if (from === 1) {
      if (data.length < 1) return;
      const target = data[0];
      const payload = data.subarray(1);
      for (const g of this.open("guest")) {
        if (target !== 0 && this.peerOf(g) !== target) continue;
        try { g.send(payload); } catch (e) { /* closing */ }
      }
    } else {
      const out = new Uint8Array(data.length + 1);
      out[0] = from;
      out.set(data, 1);
      for (const h of this.open("host")) {
        try { h.send(out); } catch (e) { /* closing */ }
      }
    }
  }

  async webSocketClose(ws, code, reason, wasClean) {
    const id = this.peerOf(ws);
    // a fast reconnect can open the new socket before the old one finished closing:
    // only report "left" if nobody with this peer id is connected any more
    const still = this.open("p" + id).filter((w) => w !== ws);
    if (still.length === 0) {
      const targets = id === 1 ? this.open("guest") : this.open("host");
      for (const o of targets) this.send(o, { t: "peer_left", id });
    }
    try { ws.close(code, "bye"); } catch (e) { /* already closed */ }
  }

  async webSocketError(ws) {
    await this.webSocketClose(ws, 1011, "error", false);
  }
}

// ---------------------------------------------------------------- global online ladder (one Durable Object)
async function sha256(text) {
  const buf = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

export class Ladder {
  constructor(ctx, env) {
    this.ctx = ctx;
    this.sql = ctx.storage.sql;
    this.sql.exec(`CREATE TABLE IF NOT EXISTS players (id TEXT PRIMARY KEY, secret_hash TEXT, name TEXT, rating INTEGER,
      wins INTEGER DEFAULT 0, losses INTEGER DEFAULT 0, draws INTEGER DEFAULT 0, updated INTEGER)`);
    this.sql.exec(`CREATE TABLE IF NOT EXISTS matches (id TEXT PRIMARY KEY, created INTEGER, a TEXT, b TEXT,
      a_winner TEXT, b_winner TEXT, status TEXT)`);
    this.sql.exec(`CREATE TABLE IF NOT EXISTS history (player TEXT, match TEXT, result TEXT, delta INTEGER, after INTEGER,
      opp TEXT, t INTEGER)`);
    this.sql.exec(`CREATE INDEX IF NOT EXISTS history_player ON history(player, t)`);
  }

  player(id) {
    const rows = this.sql.exec("SELECT * FROM players WHERE id = ?", id).toArray();
    return rows.length ? rows[0] : null;
  }

  async auth(body) {
    const id = String(body.id || "");
    const secret = String(body.secret || "");
    if (!ID_RE.test(id) || secret.length < 16) return [null, json({ error: "bad id" }, 400)];
    const p = this.player(id);
    const h = await sha256(secret);
    if (!p) {
      const name = String(body.name || "Pilot").slice(0, 16);
      this.sql.exec("INSERT INTO players (id, secret_hash, name, rating, updated) VALUES (?, ?, ?, ?, ?)", id, h, name, START, Date.now());
      return [this.player(id), null];
    }
    if (p.secret_hash === null) {
      this.sql.exec("UPDATE players SET secret_hash = ? WHERE id = ?", h, id);
    } else if (p.secret_hash !== h) return [null, json({ error: "wrong secret" }, 403)];
    if (body.name) this.sql.exec("UPDATE players SET name = ? WHERE id = ?", String(body.name).slice(0, 16), id);
    return [this.player(id), null];
  }

  pub(p) {
    return p ? { id: p.id, name: p.name, rating: p.rating, wins: p.wins, losses: p.losses, draws: p.draws } : null;
  }

  async fetch(request) {
    const url = new URL(request.url);
    const path = url.pathname;
    try {
      if (path === "/rank/register" && request.method === "POST") {
        const [p, err] = await this.auth(await request.json());
        return err || json({ player: this.pub(p) });
      }
      if (path === "/rank/report" && request.method === "POST") return await this.report(await request.json());
      if (path === "/rank/report_team" && request.method === "POST") return await this.reportTeam(await request.json());
      if (path === "/rank/match") return this.matchStatus(url.searchParams.get("id") || "", url.searchParams.get("player") || "");
      if (path === "/rank/player") {
        const p = this.player(url.searchParams.get("id") || "");
        if (!p) return json({ error: "unknown player" }, 404);
        const hist = this.sql.exec("SELECT match, result, delta, after, opp, t FROM history WHERE player = ? ORDER BY t DESC LIMIT 20", p.id).toArray();
        return json({ player: this.pub(p), history: hist });
      }
      if (path === "/rank/top") {
        const rows = this.sql.exec("SELECT id, name, rating, wins, losses, draws FROM players WHERE wins + losses + draws > 0 ORDER BY rating DESC, wins DESC LIMIT 50").toArray();
        return json({ top: rows });
      }
    } catch (e) {
      return json({ error: "server error", detail: String(e) }, 500);
    }
    return json({ error: "not found" }, 404);
  }

  async report(body) {
    const [p, err] = await this.auth(body);
    if (err) return err;
    const mid = String(body.match_id || "");
    const opp = String(body.opp_id || "");
    const winner = String(body.winner || "");
    if (mid.length < 8 || mid.length > 64 || !ID_RE.test(opp) || opp === p.id) return json({ error: "bad report" }, 400);
    if (winner !== "draw" && winner !== p.id && winner !== opp) return json({ error: "bad winner" }, 400);
    const now = Date.now();
    let m = this.sql.exec("SELECT * FROM matches WHERE id = ?", mid).toArray()[0];
    if (!m) {
      this.sql.exec("INSERT INTO matches (id, created, a, b, a_winner, status) VALUES (?, ?, ?, ?, ?, 'waiting')", mid, now, p.id, opp, winner);
      return this.matchStatus(mid, p.id);
    }
    if (m.status !== "waiting") return this.matchStatus(mid, p.id);
    if (m.a === p.id) return this.matchStatus(mid, p.id);              // repeated report: idempotent
    if (m.b !== p.id || m.a !== opp) return json({ error: "players do not match this match" }, 409);
    if (now - m.created > 10 * 60 * 1000) {
      this.sql.exec("UPDATE matches SET status = 'expired' WHERE id = ?", mid);
      return this.matchStatus(mid, p.id);
    }
    this.sql.exec("UPDATE matches SET b_winner = ? WHERE id = ?", winner, mid);
    if (m.a_winner !== winner) {
      this.sql.exec("UPDATE matches SET status = 'disputed' WHERE id = ?", mid);
      return this.matchStatus(mid, p.id);
    }
    // both phones agree: apply exactly once
    this.ctx.storage.transactionSync(() => {
      for (const [who, other] of [[m.a, m.b], [m.b, m.a]]) {
        const pl = this.player(who);
        const res = winner === "draw" ? "draw" : (winner === who ? "win" : "loss");
        const d = res === "win" ? WIN : (res === "loss" ? LOSS : DRAW);
        const after = Math.max(0, pl.rating + d);
        const col = res === "win" ? "wins" : (res === "loss" ? "losses" : "draws");
        this.sql.exec(`UPDATE players SET rating = ?, ${col} = ${col} + 1, updated = ? WHERE id = ?`, after, now, who);
        const oppName = (this.player(other) || {}).name || "?";
        this.sql.exec("INSERT INTO history (player, match, result, delta, after, opp, t) VALUES (?, ?, ?, ?, ?, ?, ?)", who, mid, res, after - pl.rating, after, oppName, now);
      }
      this.sql.exec("UPDATE matches SET status = 'applied' WHERE id = ?", mid);
    });
    return this.matchStatus(mid, p.id);
  }

  // 2v2: each of the four phones reports; when 3 or more identical reports exist the result is applied once
  async reportTeam(body) {
    const [p, err] = await this.auth(body);
    if (err) return err;
    const mid = String(body.match_id || "");
    const ta = (body.team_a || []).map(String).sort();
    const tb = (body.team_b || []).map(String).sort();
    const winner = String(body.winner || "");
    const all = [...ta, ...tb];
    if (mid.length < 8 || mid.length > 64 || ta.length !== 2 || tb.length !== 2 || new Set(all).size !== 4 ||
        !all.every((x) => ID_RE.test(x)) || !all.includes(p.id) || !["a", "b", "draw"].includes(winner)) {
      return json({ error: "bad report" }, 400);
    }
    this.sql.exec(`CREATE TABLE IF NOT EXISTS team_reports (match TEXT, player TEXT, sig TEXT, t INTEGER, PRIMARY KEY (match, player))`);
    const sig = ta.join(",") + "|" + tb.join(",") + "|" + winner;
    let m = this.sql.exec("SELECT * FROM matches WHERE id = ?", mid).toArray()[0];
    const now = Date.now();
    if (!m) {
      this.sql.exec("INSERT INTO matches (id, created, a, b, status) VALUES (?, ?, ?, ?, 'waiting')", mid, now, ta.join(","), tb.join(","));
      m = this.sql.exec("SELECT * FROM matches WHERE id = ?", mid).toArray()[0];
    }
    if (m.status === "waiting") {
      this.sql.exec("INSERT OR REPLACE INTO team_reports (match, player, sig, t) VALUES (?, ?, ?, ?)", mid, p.id, sig, now);
      const rows = this.sql.exec("SELECT sig, COUNT(*) AS n FROM team_reports WHERE match = ? GROUP BY sig ORDER BY n DESC", mid).toArray();
      if (rows.length && rows[0].n >= 3) {
        const [, , w] = rows[0].sig.split("|");
        this.ctx.storage.transactionSync(() => {
          for (const who of all) {
            let pl = this.player(who);
            if (!pl) {
              this.sql.exec("INSERT INTO players (id, secret_hash, name, rating, updated) VALUES (?, NULL, 'Pilot', ?, ?)", who, START, now);
              pl = this.player(who);
            }
            const mine = ta.includes(who) ? "a" : "b";
            const res = w === "draw" ? "draw" : (w === mine ? "win" : "loss");
            const d = res === "win" ? WIN : (res === "loss" ? LOSS : DRAW);
            const after = Math.max(0, pl.rating + d);
            const col = res === "win" ? "wins" : (res === "loss" ? "losses" : "draws");
            this.sql.exec(`UPDATE players SET rating = ?, ${col} = ${col} + 1, updated = ? WHERE id = ?`, after, now, who);
            this.sql.exec("INSERT INTO history (player, match, result, delta, after, opp, t) VALUES (?, ?, ?, ?, ?, ?, ?)", who, mid, res, after - pl.rating, after, "2v2", now);
          }
          this.sql.exec("UPDATE matches SET status = 'applied' WHERE id = ?", mid);
        });
      }
    }
    return this.matchStatus(mid, p.id);
  }

  matchStatus(mid, pid) {
    const m = this.sql.exec("SELECT * FROM matches WHERE id = ?", mid).toArray()[0];
    if (!m) return json({ status: "unknown" });
    const out = { status: m.status };
    if (m.status === "applied") {
      const h = this.sql.exec("SELECT result, delta, after FROM history WHERE player = ? AND match = ?", pid, mid).toArray()[0];
      if (h) { out.result = h.result; out.delta = h.delta; out.after = h.after; out.before = h.after - h.delta; }
    }
    return json(out);
  }
}

// ---------------------------------------------------------------- matchmaking (one Durable Object per season)
// Players wait in a queue per (mode, game version). A pair (duel) or four (team 2v2) is formed when their
// ratings are within everyone's search window; the window starts at +-100 and widens 25 points per second
// of waiting. Each player is removed from the queue the moment a match is formed, so no duplicate matches.
const MM_TIMEOUT_MS = 120000;
const CODE_CHARS = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";

function randomCode(n) {
  let s = "";
  const b = crypto.getRandomValues(new Uint8Array(n));
  for (const x of b) s += CODE_CHARS[x % CODE_CHARS.length];
  return s;
}

export class Matchmaker {
  constructor(ctx, env) {
    this.ctx = ctx;
    this.queue = [];
  }

  send(ws, obj) {
    try { ws.send(JSON.stringify(obj)); } catch (e) { /* closed */ }
  }

  window(e, now) {
    return Math.min(1500, 100 + 25 * ((now - e.t) / 1000));
  }

  remove(e) {
    this.queue = this.queue.filter((q) => q !== e);
  }

  async fetch(request) {
    const url = new URL(request.url);
    const asked = url.searchParams.get("mode");
    const mode = ["team", "capture"].includes(asked) ? asked : "duel";      // team + capture: 4 players
    const id = url.searchParams.get("id") || "";
    if (!ID_RE.test(id)) return json({ error: "bad id" }, 400);
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    server.accept();
    const e = {
      ws: server, id, mode, t: Date.now(),
      v: (url.searchParams.get("v") || "").slice(0, 16),
      rating: Math.max(0, Math.min(5000, parseInt(url.searchParams.get("rating") || "100", 10) || 100)),
      name: (url.searchParams.get("name") || "Pilot").slice(0, 16),
      // tests (ns=test) may shorten the search timeout
      timeout: url.searchParams.get("ns") === "test" && url.searchParams.get("timeout") ? parseInt(url.searchParams.get("timeout"), 10) * 1000 : MM_TIMEOUT_MS,
    };
    for (const old of this.queue.filter((q) => q.id === id)) {   // same player twice: keep the newest
      this.send(old.ws, { t: "replaced" });
      const ow = old.ws;
      setTimeout(() => { try { ow.close(4010, "replaced"); } catch (err) { /* closed */ } }, 3000);
      this.remove(old);
    }
    this.queue.push(e);
    server.addEventListener("message", (m) => {
      if (m.data === "cancel") { this.remove(e); try { server.close(1000, "cancelled"); } catch (err) { /* closed */ } }
    });
    server.addEventListener("close", () => this.remove(e));
    server.addEventListener("error", () => this.remove(e));
    this.send(server, { t: "queued", mode });
    this.tick();
    await this.ctx.storage.setAlarm(Date.now() + 1000);
    return new Response(null, { status: 101, webSocket: client });
  }

  async alarm() {
    this.tick();
    if (this.queue.length > 0) await this.ctx.storage.setAlarm(Date.now() + 1000);
  }

  tick() {
    const now = Date.now();
    for (const e of [...this.queue]) {
      if (e.ws.readyState !== 1) { this.remove(e); continue; }
      if (now - e.t > e.timeout) {
        this.send(e.ws, { t: "timeout" });
        const w = e.ws;
        setTimeout(() => { try { w.close(4008, "timeout"); } catch (err) { /* closed */ } }, 3000);
        this.remove(e);
      }
    }
    let formed = true;
    while (formed) {
      formed = false;
      const waiting = [...this.queue].sort((a, b) => a.t - b.t);
      for (const a of waiting) {
        const need = a.mode === "duel" ? 1 : 3;
        const fits = waiting.filter((b) => b !== a && b.mode === a.mode && b.v === a.v && b.id !== a.id &&
          Math.abs(a.rating - b.rating) <= Math.min(this.window(a, now), this.window(b, now)));
        if (fits.length < need) continue;
        fits.sort((x, y) => Math.abs(x.rating - a.rating) - Math.abs(y.rating - a.rating));
        const group = [a, ...fits.slice(0, need)];
        this.start(group, a.mode);
        formed = true;
        break;
      }
    }
    for (const e of this.queue) {
      const same = this.queue.filter((q) => q.mode === e.mode && q.v === e.v).length;
      this.send(e.ws, { t: "status", waiting: same, seconds: Math.floor((now - e.t) / 1000), window: Math.round(this.window(e, now)) });
    }
  }

  start(group, mode) {
    for (const g of group) this.remove(g);
    const code = randomCode(6);
    const matchId = "mm-" + Date.now().toString(16) + "-" + randomCode(8).toLowerCase();
    let order;
    if (mode !== "duel") {
      // balanced teams: strongest + weakest vs the two in the middle
      const byRating = [...group].sort((x, y) => y.rating - x.rating);
      order = [byRating[0], byRating[3], byRating[1], byRating[2]];   // slots 0,1 = team 0; slots 2,3 = team 1
    } else {
      order = group;
    }
    const players = order.map((g, i) => ({ id: g.id, name: g.name, rating: g.rating, slot: i, team: mode !== "duel" ? (i < 2 ? 0 : 1) : i }));
    order.forEach((g, i) => {
      this.send(g.ws, { t: "match", mode, code, match_id: matchId, slot: i, host: i === 0, team: players[i].team, players });
      // the client closes after reading "match"; close ourselves later only as a fallback
      setTimeout(() => { try { g.ws.close(1000, "matched"); } catch (err) { /* closed */ } }, 10000);
    });
  }
}
