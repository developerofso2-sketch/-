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
export class Room {
  constructor(ctx, env) {
    this.ctx = ctx;
  }

  sockets(role) {
    // only sockets that are still open (a closing socket can linger in the list for a moment)
    return this.ctx.getWebSockets(role).filter((w) => w.readyState === 1);
  }

  send(ws, obj) {
    try { ws.send(JSON.stringify(obj)); } catch (e) { /* socket already closing */ }
  }

  async fetch(request) {
    const url = new URL(request.url);
    const role = url.searchParams.get("role");
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    const hosts = this.sockets("host");
    const guests = this.sockets("guest");
    if (role === "host" && hosts.length > 0) {
      server.accept();
      this.send(server, { t: "code_taken" });
      server.close(4001, "code taken");
      return new Response(null, { status: 101, webSocket: client });
    }
    if (role === "guest" && hosts.length === 0) {
      server.accept();
      this.send(server, { t: "no_room" });
      server.close(4004, "no room");
      return new Response(null, { status: 101, webSocket: client });
    }
    if (role === "guest" && guests.length > 0) {
      server.accept();
      this.send(server, { t: "room_full" });
      server.close(4003, "room full");
      return new Response(null, { status: 101, webSocket: client });
    }
    // hibernation API: the object can sleep between messages; sockets stay open
    this.ctx.acceptWebSocket(server, [role]);
    if (role === "host") {
      this.send(server, { t: "hosting" });
      for (const g of guests) { this.send(g, { t: "peer_joined" }); this.send(server, { t: "peer_joined" }); }
    } else {
      this.send(server, { t: "connected" });
      for (const h of hosts) this.send(h, { t: "peer_joined" });
    }
    return new Response(null, { status: 101, webSocket: client });
  }

  roleOf(ws) {
    const tags = this.ctx.getTags(ws);
    return tags.includes("host") ? "host" : "guest";
  }

  async webSocketMessage(ws, message) {
    const role = this.roleOf(ws);
    const other = role === "host" ? "guest" : "host";
    if (typeof message === "string") {
      if (message === "kick" && role === "host") {
        for (const g of this.sockets("guest")) {
          this.send(g, { t: "kicked" });
          try { g.close(4005, "kicked"); } catch (e) { /* already closed */ }
        }
      } else if (message === "ping") {
        this.send(ws, { t: "pong" });
      }
      return;
    }
    for (const o of this.sockets(other)) {
      try { o.send(message); } catch (e) { /* closing */ }
    }
  }

  async webSocketClose(ws, code, reason, wasClean) {
    const role = this.roleOf(ws);
    const other = role === "host" ? "guest" : "host";
    // a fast reconnect can open the new socket before the old one finished closing:
    // only report "left" if nobody with this role is connected any more
    const still = this.sockets(role).filter((w) => w !== ws);
    if (still.length === 0) {
      for (const o of this.sockets(other)) this.send(o, { t: "peer_left" });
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
    if (p.secret_hash !== h) return [null, json({ error: "wrong secret" }, 403)];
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
