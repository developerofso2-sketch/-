// Integration test for the STARLINK online server. Run against `wrangler dev` (default http://127.0.0.1:8787)
// or a deployed URL: SERVER=https://starlink-online.xxx.workers.dev node test/ladder_test.mjs
const TEST = { headers: { "X-Starlink-Ladder": "test" } };
const BASE = process.env.SERVER || "http://127.0.0.1:8787";
const WS = BASE.replace(/^http/, "ws");
let pass = 0, fail = 0;
const check = (c, m) => { if (c) pass++; else { fail++; console.log("  FAIL", m); } };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const hex = (n) => [...crypto.getRandomValues(new Uint8Array(n))].map((b) => b.toString(16).padStart(2, "0")).join("");

function open(code, role, slot = 1) {
  return new Promise((resolve) => {
    const ws = new WebSocket(`${WS}/ws?code=${code}&role=${role}&slot=${slot}`);
    ws.binaryType = "arraybuffer";
    const box = { ws, text: [], bin: [], closed: false };
    ws.onmessage = (e) => (typeof e.data === "string" ? box.text.push(JSON.parse(e.data).t) : box.bin.push(new Uint8Array(e.data)));
    ws.onclose = () => (box.closed = true);
    ws.onopen = () => resolve(box);
    ws.onerror = () => resolve(box);
  });
}

async function post(path, body) {
  const r = await fetch(BASE + path, { method: "POST", body: JSON.stringify(body), headers: { "content-type": "application/json", "X-Starlink-Ladder": "test" } });
  return [r.status, await r.json()];
}

const health = await (await fetch(BASE + "/")).json();
check(health.ok, "health");

// ---- rooms
const code = "T" + hex(2).toUpperCase().slice(0, 4);
const h = await open(code, "host");
await sleep(200);
check(h.text.includes("hosting"), "host gets 'hosting'");
const h2 = await open(code, "host");
await sleep(300);
check(h2.text.includes("code_taken"), "second host with the same code is refused");
const none = await open("NOPE" + hex(1).toUpperCase().slice(0, 1), "guest");
await sleep(300);
check(none.text.includes("no_room"), "guest to an unknown code gets no_room");
const g = await open(code, "guest");
await sleep(300);
check(g.text.includes("connected") && h.text.includes("peer_joined"), "guest joins, host notified");
const g2 = await open(code, "guest");
await sleep(300);
check(g2.text.includes("room_full"), "a second guest for the same slot is refused");
// host frames carry a target byte; guest frames reach the host prefixed with the sender id
h.ws.send(new Uint8Array([2, 1, 2, 3]));
g.ws.send(new Uint8Array([9, 8]));
await sleep(300);
check(g.bin.length === 1 && g.bin[0].length === 3 && g.bin[0][2] === 3, "host -> guest 2: payload only");
check(h.bin.length === 1 && h.bin[0][0] === 2 && h.bin[0][1] === 9, "guest 2 -> host: [sender 2] + payload");
for (let i = 0; i < 200; i++) h.ws.send(new Uint8Array([2, i & 255, i >> 8]));
await sleep(1500);
const got = g.bin.slice(1).map((b) => b[0] + (b[1] << 8));
check(got.length === 200 && got.every((v, i) => v === i), `200 packets arrive in order (${got.length})`);
// four players: slots 1..3 -> peers 2..4, targeted and broadcast frames
const g3s = await open(code, "guest", 2);
const g4s = await open(code, "guest", 3);
await sleep(400);
check(g3s.text.includes("connected") && g4s.text.includes("connected"), "guests for slots 2 and 3 join");
const before = [g.bin.length, g3s.bin.length, g4s.bin.length];
h.ws.send(new Uint8Array([4, 77]));
h.ws.send(new Uint8Array([0, 55]));
await sleep(400);
check(g4s.bin.length === before[2] + 2 && g3s.bin.length === before[1] + 1 && g.bin.length === before[0] + 1, "targeted frame reaches only peer 4, broadcast reaches all");
g4s.ws.send(new Uint8Array([5]));
await sleep(300);
check(h.bin.at(-1)[0] === 4 && h.bin.at(-1)[1] === 5, "peer 4 identified as the sender");
g3s.ws.close(); g4s.ws.close();
g.ws.close();
await sleep(500);
check(h.text.includes("peer_left"), "host told when a guest leaves");
const g3 = await open(code, "guest");
await sleep(300);
check(g3.text.includes("connected"), "guest can reconnect to the same room");
h.ws.send("kick");
await sleep(400);
check(g3.closed || g3.text.includes("kicked"), "host can kick the guest");
h.ws.close();

// ---- matchmaking
function queue(mode, id, rating, extra = "") {
  return new Promise((resolve) => {
    const ws = new WebSocket(`${WS}/mm?ns=test&mode=${mode}&id=${id}&rating=${rating}&name=P${rating}&v=test-${RUN}${extra}`);
    const box = { ws, msgs: [], closed: false };
    ws.onmessage = (e) => box.msgs.push(JSON.parse(e.data));
    ws.onclose = () => (box.closed = true);
    ws.onopen = () => resolve(box);
    ws.onerror = () => resolve(box);
  });
}
const RUN = hex(3);
const last = (b, t) => b.msgs.filter((m) => m.t === t).at(-1);
const q1 = await queue("duel", hex(16), 1000);
const q2 = await queue("duel", hex(16), 1900);   // far apart: no instant match
await sleep(1500);
check(!last(q1, "match") && !last(q2, "match"), "players 900 points apart are not matched at once");
const q3 = await queue("duel", hex(16), 1060);
await sleep(1500);
const mm1 = last(q1, "match"), mm3 = last(q3, "match");
check(mm1 && mm3 && mm1.code === mm3.code && mm1.match_id === mm3.match_id, "close ratings are matched into one room");
check(mm1 && mm3 && mm1.slot !== mm3.slot && (mm1.host !== mm3.host), "one host, one guest, different slots");
check(!last(q2, "match"), "the far player keeps waiting");
const qv = await queue("duel", hex(16), 1900, "&dummy=1");
const qOther = await new Promise((resolve) => {   // a different game version never meets q2
  const ws = new WebSocket(`${WS}/mm?ns=test&mode=duel&id=${hex(16)}&rating=1900&name=X&v=other-${RUN}`);
  const box = { ws, msgs: [] }; ws.onmessage = (e) => box.msgs.push(JSON.parse(e.data)); ws.onopen = () => resolve(box);
});
await sleep(1500);
check(last(q2, "match") && last(qv, "match") && last(q2, "match").code === last(qv, "match").code, "same-rating players matched");
check(!last(qOther, "match"), "different game versions are never matched");
qOther.ws.close();
// duplicate entry: the same player queues twice -> the old entry is replaced
const dupId = hex(16);
const d1 = await queue("duel", dupId, 500);
const d2 = await queue("duel", dupId, 500);
await sleep(800);
check(d1.msgs.some((m) => m.t === "replaced"), "queuing twice replaces the old entry");
d2.ws.send("cancel");
await sleep(5000);   // the close handshake through the edge can take a few seconds
check(d2.closed, "cancel leaves the queue");
// timeout
const to = await queue("duel", hex(16), 4000, "&timeout=2");
await sleep(4500);
check(to.msgs.some((m) => m.t === "timeout"), "search times out");
// team 2v2: four players -> balanced teams, one room, slots 0..3
const tq = [];
for (const r of [1200, 1000, 1100, 1300]) tq.push(await queue("team", hex(16), r));
await sleep(1500);
check(!tq.some((b) => last(b, "match")), "300-point spread: not matched in the first second (window +-100)");
await sleep(4000);   // windows widen 25/s -> all four fit after ~4 s
const tm = tq.map((b) => last(b, "match"));
check(tm.every((m) => m && m.code === tm[0].code && m.mode === "team"), "four team players matched into one room");
if (tm.every((m) => m)) {
  const slots = tm.map((m) => m.slot).sort();
  check(slots.join() === "0,1,2,3" && tm.filter((m) => m.host).length === 1, "slots 0..3 and exactly one host");
  const pl = tm[0].players;
  const sum = (t) => pl.filter((p) => p.team === t).reduce((a, p) => a + p.rating, 0);
  check(Math.abs(sum(0) - sum(1)) <= 200, `teams are balanced (${sum(0)} vs ${sum(1)})`);
}

// ---- ladder
const A = { id: hex(16), secret: hex(16), name: "Alpha" };
const B = { id: hex(16), secret: hex(16), name: "Bravo" };
let [s, r] = await post("/rank/register", A);
check(s === 200 && r.player.rating === 100, "register A starts at 100");
[s, r] = await post("/rank/register", B);
check(s === 200, "register B");
[s] = await post("/rank/register", { ...A, secret: hex(16) });
check(s === 403, "wrong secret refused");
const m1 = "m-" + hex(8);
[s, r] = await post("/rank/report", { ...A, match_id: m1, opp_id: B.id, winner: A.id });
check(r.status === "waiting", "first report waits for the other phone");
[s, r] = await post("/rank/report", { ...A, match_id: m1, opp_id: B.id, winner: A.id });
check(r.status === "waiting", "repeated report is harmless");
[s, r] = await post("/rank/report", { ...B, match_id: m1, opp_id: A.id, winner: A.id });
check(r.status === "applied" && r.delta === -15 && r.after === 85, "both agree -> applied; loser -15");
[s, r] = await post("/rank/report", { ...B, match_id: m1, opp_id: A.id, winner: A.id });
check(r.status === "applied" && r.after === 85, "applied only once");
r = await (await fetch(`${BASE}/rank/match?id=${m1}&player=${A.id}`, TEST)).json();
check(r.status === "applied" && r.delta === 25 && r.after === 125, "winner +25");
const m2 = "m-" + hex(8);
await post("/rank/report", { ...A, match_id: m2, opp_id: B.id, winner: A.id });
[s, r] = await post("/rank/report", { ...B, match_id: m2, opp_id: A.id, winner: B.id });
check(r.status === "disputed", "disagreeing reports change nothing");
r = await (await fetch(`${BASE}/rank/player?id=${A.id}`, TEST)).json();
check(r.player.rating === 125 && r.player.wins === 1 && r.history.length === 1, "A has one counted match");
[s] = await post("/rank/report", { ...A, match_id: "m-" + hex(8), opp_id: A.id, winner: A.id });
check(s === 400, "cannot play against yourself");
const C = { id: hex(16), secret: hex(16), name: "Charlie" };
await post("/rank/register", C);
const m3 = "m-" + hex(8);
await post("/rank/report", { ...A, match_id: m3, opp_id: B.id, winner: A.id });
[s] = await post("/rank/report", { ...C, match_id: m3, opp_id: A.id, winner: A.id });
check(s === 409, "a third player cannot confirm someone else's match");
const top = await (await fetch(`${BASE}/rank/top`, TEST)).json();
check(top.top.length >= 2 && top.top[0].rating >= top.top[1].rating, "leaderboard sorted");
// floor at zero
const D = { id: hex(16), secret: hex(16), name: "Delta" };
for (let i = 0; i < 8; i++) {
  const mid = "m-" + hex(8);
  await post("/rank/report", { ...C, match_id: mid, opp_id: D.id, winner: C.id });
  [s, r] = await post("/rank/report", { ...D, match_id: mid, opp_id: C.id, winner: C.id });
}
check(r.after === 0, "rating never below zero (" + r.after + ")");
// ---- 2v2 ladder: applied when 3 of 4 agree, once
const T = [0, 1, 2, 3].map((i) => ({ id: hex(16), secret: hex(16), name: "T" + i }));
for (const t of T) await post("/rank/register", t);
const tmid = "mm-" + hex(8);
const body = (t, w) => ({ ...t, match_id: tmid, team_a: [T[0].id, T[1].id], team_b: [T[2].id, T[3].id], winner: w });
[s, r] = await post("/rank/report_team", body(T[0], "a"));
check(r.status === "waiting", "2v2: one report waits");
[s, r] = await post("/rank/report_team", body(T[2], "b"));
check(r.status === "waiting", "2v2: a disagreeing report does not apply anything");
[s, r] = await post("/rank/report_team", body(T[1], "a"));
check(r.status === "waiting", "2v2: two agreeing reports are not enough");
[s, r] = await post("/rank/report_team", body(T[3], "a"));
check(r.status === "applied" && r.delta === -15, "2v2: three agreeing reports apply the result (team b -15)");
r = await (await fetch(`${BASE}/rank/match?id=${tmid}&player=${T[0].id}`, TEST)).json();
check(r.status === "applied" && r.delta === 25, "2v2: team a +25");
[s, r] = await post("/rank/report_team", body(T[1], "a"));
check(r.after === 125, "2v2: counted once");
[s] = await post("/rank/report_team", { ...body(T[0], "a"), team_b: [T[2].id, T[0].id] });
check(s === 400, "2v2: malformed teams refused");

console.log(`server tests: ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
