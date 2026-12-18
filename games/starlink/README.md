# STARLINK

A two-phone space battle for Android (Godot 4.8, GDScript, 2D vector neon).
Lay two phones top-to-top: each phone shows its half of one arena, and shots fly across the edge into the other phone.

## Install (Android)
1. Copy `STARLINK-v4.0.0.apk` to the phone and open it.
2. Allow "install unknown apps" for the file manager or browser if Android asks.
3. Install the same APK on the second phone. Both phones must have the **same version**.

## Play on two phones (LAN)
1. Put both phones on the same Wi-Fi network. Without a router, phone A turns on its **hotspot** and phone B connects to it.
2. Phone A: **LOCAL MULTIPLAYER → HOST A GAME**. The lobby shows phone A's IP address.
3. Phone B: **LOCAL MULTIPLAYER**. The room appears under JOIN A GAME within ~2 s. Tap JOIN.
   If it does not appear, type phone A's IP in the box and tap CONNECT.
4. In the lobby, both pick ships (‹ ›) and tap READY. The host picks mode (Duel / Chaos / Co-op) and arena, then taps START MATCH.
5. **Place the phones:** flat on a table, screens up, top edges touching, facing each other.
   Move the slider until the yellow dashed lines meet across the gap, then tap READY on both.
6. Controls (default TILT): tilt the phone to fly; TAP anywhere = shoot; HOLD anywhere = charge the ultimate, release to fire
   (early release = weaker). The first match opens a 3-step tilt calibration (Settings → CALIBRATE TILT to redo it).
   TOUCH controls (joystick + buttons) can be chosen in Settings, e.g. for playing with phones lying on a table.

LAN play needs no internet. Network ports: UDP 47067 (game), 47068–47069 (discovery).

## Play online (any distance, v2.2.0+)
1. Both phones need internet (Wi-Fi or mobile data).
2. Phone A: **ONLINE → CREATE ROOM**. The lobby shows a room code.
3. Phone B: **ONLINE**, type the code, **JOIN**. Then pick ships, READY, START MATCH as in LAN.
4. Online DUEL results go to the world ladder (RANK → ONLINE, TOP 50); a result counts only when both phones agree.
Server: `server/` (Cloudflare Worker, free plan), address in `scripts/net/server_config.gd`.

## What is new in 4.0.0
- **151 ships** (101 new): every ship has its own hull, a unique ultimate + weapon + passive trait combination,
  a catalog with search (name, ultimate, trait) and class filters.
- **Ability overhaul**: plain stat buffs (shield, invisibility, phasing, heal, fire-rate boost, damage reduction)
  were replaced by 21 interactive ultimates (Hijack, Portal, Mirror Wall, Crystal Bulwark, Splinter Rounds,
  Siphon Beam, Tether, Snare Net, Echo Strike, Orbital Strike, Grapple Hook, Jammer, Sticky Bomb, Inverter,
  Reversal, Laser Grid, Hunter Drone, Bouncer Orb, Stasis Field, Vortex, Storm Rod) and 12 weapon traits.
- **REFLECTOR** — "Payback": a 3–5 s shell stores every hit, then returns 115 % to the attackers.
- **4 languages**: Русский, English, Қазақша, 中文 (Settings → Language, applies at once).
- **Territory Control** (2v2, three points on the centre line) online, with friends, on LAN and vs bots.
- **2v2 with revive** (hover over the ally's wreck), 2v2 / Territory Control vs bots on one phone.
- **PLAY** opens Online / 2 phones / vs bots. Friends' room (code) and LAN lobby 2 VS 2 for up to 4 phones;
  empty seats are filled by Normal bots.
- **Online**: every phone sees the whole arena split in two (the opponent is visible); lower, steadier ping.
- **Co-op**: when you are down, you watch your partner.
- **Ranks**: 14 ranks × 3 divisions (Iron → Supreme), 75 RP per division (3 wins).
- Backward flight is as fast as forward (tilt is measured as a real angle); bots dodge far less perfectly;
  two new events (Energy Pulse, Blackout) and no event repeats within three.

## Online matchmaking and 2v2 (v3.0.0+)
- **ONLINE → RANKED DUEL**: the server queue finds an opponent with a close rating (window ±100, +25 per second
  waited, up to 120 s), both phones connect and the match starts automatically. CANCEL leaves the queue.
- **ONLINE → TEAM BATTLE 2v2**: four real players; teams are balanced by rating (strongest + weakest vs the middle
  two). Your ship has a gold ring, your ally cyan, enemies red. A 2v2 result counts when 3 of 4 phones agree.
- Leaving or losing the connection: the other side gets a message; no rating change if the match never started.
- Traffic goes through the Cloudflare relay (no direct P2P).

## Match events, HUD, customization (v3.0.0+)
- Duel and 2v2 get random, mirrored events every 25–40 s after a 3 s warning: Asteroid Storm, Gravity Anomaly,
  Energy Rift, Nebula Interference, Space Distortion. Both sides see the same event.
- HUD: enemy cards on top (ship, pilot, HP, ultimate ring), your card (and ally's) at the bottom; the off-screen
  arrow stays.
- MENU → CUSTOMIZATION: hull colour, engine colour, trail, hit/spawn/destruction effects, hull pattern, victory
  animation, with a live preview. Purely visual; saved on the phone and shown to opponents.
- Bots (Easy / Normal / Hard / Expert) differ in reaction time, aim error and dodging, never in HP or damage.

## Ranks
Two-phone DUEL matches with "RANKED MATCH" on change your rating: win +25, loss −15, draw 0; 18 ranks from
Bronze I to The Legend; everyone starts at 100. The RANK page shows your emblem, progress and history.

## Single phone
START GAME → Duel vs CPU (3 difficulties), Survival, Co-op with a CPU wingman, Chaos. TRAINING has an endless target and full energy.

## Develop / test (in this repo)
```
godot --headless -s res://tests/run_tests.gd      # 1017 simulation checks
tests/net_test.sh                                  # two game processes over ENet (not physical phones)
xvfb-run -a godot --rendering-driver opengl3 --resolution 720x1560 -- --shots   # screenshots to user://shots
godot --headless --export-release Android build/STARLINK.apk
```
Docs: `docs/DEVELOPMENT.md` (architecture + progress), `docs/TEST_REPORT.md`, `docs/LAN_TEST_PROCEDURE.md`, `docs/KNOWN_ISSUES.md`.
