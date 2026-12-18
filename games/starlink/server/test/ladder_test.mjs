// Integration test for the STARLINK online server. Run against `wrangler dev` (default http://127.0.0.1:8787)
// or a deployed URL: SERVER=https://starlink-online.xxx.workers.dev node test/ladder_test.mjs
const TEST = { headers: { "X-Starlink-Ladder": "test" } };
const BASE = process.env.SERVER || "http://127.0.0.1:8787";
const WS = BASE.replace(/^http/, "ws");
let pass = 0, fail = 0;
const check = (c, m) => { if (c) pass++; else { fail++; console.log("  FAIL", m); } };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const hex = (n) => [...crypto.getRandomValues(new Uint8Array(n))].map((b) => b.toString(16).padStart(2, "0")).join("");

function open(code, role) {
  return new Promise((resolve) => {
    const ws = new WebSocket(`${WS}/ws?code=${code}&role=${role}`);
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
// a real edge delivers the close a few seconds after the refusal message: wait up to 6 s for it
for (let i = 0; i < 60 && !h2.closed; i++) await sleep(100);
check(h2.text.includes("code_taken") && h2.closed, "second host with the same code is refused");
const none = await open("NOPE" + hex(1).toUpperCase().slice(0, 1), "guest");
await sleep(300);
check(none.text.includes("no_room"), "guest to an unknown code gets no_room");
const g = await open(code, "guest");
await sleep(300);
check(g.text.includes("connected") && h.text.includes("peer_joined"), "guest joins, host notified");
const g2 = await open(code, "guest");
await sleep(300);
check(g2.text.includes("room_full"), "third player refused");
h.ws.send(new Uint8Array([1, 2, 3]));
g.ws.send(new Uint8Array([9, 8]));
await sleep(300);
check(g.bin.length === 1 && g.bin[0][2] === 3 && h.bin.length === 1 && h.bin[0][0] === 9, "binary packets relayed both ways");
// burst: 200 packets in order
for (let i = 0; i < 200; i++) h.ws.send(new Uint8Array([i & 255, i >> 8]));
await sleep(1500);
const got = g.bin.slice(1).map((b) => b[0] + (b[1] << 8));
check(got.length === 200 && got.every((v, i) => v === i), `200 packets arrive in order (${got.length})`);
g.ws.close();
await sleep(400);
check(h.text.includes("peer_left"), "host told when the guest leaves");
const g3 = await open(code, "guest");
await sleep(300);
check(g3.text.includes("connected"), "guest can reconnect to the same room");
h.ws.send("kick");
await sleep(400);
check(g3.closed || g3.text.includes("kicked"), "host can kick the guest");
h.ws.close();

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
console.log(`server tests: ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
