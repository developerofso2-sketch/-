# STARLINK v2.0.0 — stability and test report (2026-12-17)

## Crash audit — what was found and fixed
The phone crash logs from 1.0/1.0.1 were not available, so every component was audited and every plausible
native-crash cause removed at the source (no error hiding, no empty handlers):

| # | Finding | Risk | Fix |
|---|---|---|---|
| 1 | 1.0: audio synthesised on a worker thread, results shared with the main thread through a dictionary read **without a lock** | data race → native crash at any moment, also when idle | 1.0.1 removed the thread; **2.0 removes runtime synthesis entirely**: all sounds are WAV files generated at build time (`tools/gen_audio.py`) and imported by Godot |
| 2 | 1.0.1: synthesis moved to the main thread — a single ultimate sound took ~100+ ms on a phone, during matches too | long frame stalls, ANR | gone with #1 (prebuilt WAV) |
| 3 | 2D MSAA in the GL Compatibility renderer (unsupported on many phone GPUs, logged errors even on desktop) | GPU driver failure | removed (1.0.1) |
| 4 | Every line/arc drawn with antialiasing (extra feather geometry per call, thousands per frame) | heavy GPU load, driver edge cases | antialiasing off everywhere; background baked once into a texture instead of ~40 overlapping full-screen circles per frame |
| 5 | Screens connected **lambdas** to the global `Net` signals (LAN, lobby, match); lambdas are not disconnected when the screen is freed | callbacks into freed screens, handlers piling up on every visit | all replaced with bound methods (auto-disconnected on free) |
| 6 | Host could send RPCs to a peer that had just dropped | engine errors during reconnect | sends guarded by a live-peer check (1.0.1) |
| 7 | Android back gesture on the main menu called `quit()` immediately (edge swipes look like a "crash") | app closes unexpectedly | exit now asks "EXIT STARLINK?" |
| 8 | Drone definitions rebuilt per projectile per frame | CPU waste in long survival sessions | cached |
| 9 | Non-finite positions would reach the renderer | driver issues | ships/projectiles with NaN/INF are skipped |
| 10 | Health-bar animation state per ship id grew in survival | slow growth over long sessions | pruned when ships disappear |

## Diagnostics (not visible to players)
`Diag` autoload: an engine-level `Logger` records every engine/script error with component name and script
backtrace to `user://diag/diag.log`; a "running" marker detects a run that did not exit cleanly, and on the next
start on Android the game reads its own **logcat** (Fatal signal / FATAL EXCEPTION / backtrace lines) into
`user://diag/last_crash.txt`. Hidden screen: Settings → tap the version line 5 times → DIAGNOSTICS → COPY REPORT.

## Tests run (this build)
| # | Required check | How | Result |
|---|---|---|---|
| 1 | Launch, main menu | soak start, screenshots | PASS, 0 errors |
| 2 | Start a match | soak: 6 modes × 6 arenas | PASS |
| 3 | Long match without input | soak "idle": 60 s, CPU wins, match restarts | PASS, 0 errors |
| 4 | Repeated normal fire | scripted taps every frame, 30 s per mode | PASS |
| 5 | Repeated ultimates | scripted hold/release every 4 s, all ships used | PASS |
| 6 | Controls + fire + FX + sound together | soak (all systems live) | PASS |
| 7 | Collisions and destruction | unit tests (1017 checks) + soak | PASS |
| 8 | Two game instances connect | `tests/net_test.sh` (two processes, ENet) | PASS |
| 9 | Disconnect + reconnect | net test drops the link at 6 s, reconnects at 7.1 s | PASS |
| 10 | Long session | ~7 min continuous soak, memory flat (64→69 MB in matches) | PASS |
| 11 | Relaunch a match after one ends | soak restarts finished matches | PASS |
| 12 | Transitions between all screens | 180 rapid transitions: memory 85.7→85.8 MB, nodes/objects flat, 0 errors | PASS |
| — | Tilt steering, calibration axes, dead zone, inversion, sensitivity, tap vs hold | `--ui-tests` (16 checks) | PASS |
| — | Version mismatch refused | net test | PASS |

Raw output:
```
1017 checks passed, 0 failed
UI TESTS: 16 passed, 0 failed
SOAK start mem=57.1MB nodes=25 objects=1644 errors=0
SOAK duel arena=0 frames=1584 avg=18.9ms worst=31.8ms restarts=0  mem=64.0MB nodes=31 objects=1773 errors=0
SOAK survival arena=1 frames=1590 avg=18.9ms worst=29.0ms restarts=0  mem=64.2MB nodes=31 objects=1779 errors=0
SOAK chaos arena=2 frames=1595 avg=18.8ms worst=33.3ms restarts=0  mem=64.4MB nodes=31 objects=1789 errors=0
SOAK coop arena=3 frames=1383 avg=21.7ms worst=34.9ms restarts=0  mem=64.5MB nodes=31 objects=1813 errors=0
SOAK training arena=4 frames=1551 avg=19.3ms worst=32.8ms restarts=0  mem=64.5MB nodes=31 objects=1787 errors=0
SOAK duel arena=5 frames=1559 avg=19.2ms worst=29.8ms restarts=0  mem=64.7MB nodes=31 objects=1805 errors=0
SOAK idle frames=3256 avg=18.4ms worst=36.7ms restarts=1  mem=69.4MB nodes=31 objects=1803 errors=0
SOAK transitions 60 mem=85.7MB nodes=41 objects=1933 errors=0
SOAK transitions 120 mem=85.8MB nodes=41 objects=1934 errors=0
SOAK transitions 180 mem=85.8MB nodes=41 objects=1933 errors=0
SOAK after 60 transitions mem=85.8MB nodes=41 objects=1926 errors=0
SOAK DONE errors=0
[client 0.0s] selftest role=client
[client 0.2s] discovered host HostBot (127.0.0.1)
[client 0.2s] in lobby with HostBot
[client 0.3s] calibration ready, hh=636
[client 6.0s] simulating a Wi-Fi drop: closing the connection
[client 7.1s] reconnected after 7.1 s
[client 16.0s] snapshots=448 events=143 rtt=17ms ships_seen=4 crossed=true
[client 16.0s] RESULT PASS
host=0 client=0 version_check=0
```

## NOT verified (no Android device or emulator available on the build machine)
- The game running on a real phone; the original crash could not be reproduced here, so whether 2.0 is crash-free
  on the user's phone is **unconfirmed**. If it still closes, the diagnostics screen now shows the exact cause.
- Real gyroscope/accelerometer behaviour (sign conventions are measured by the calibration wizard, covered by tests).
- Frame rate on phones (desktop numbers above use a software GPU and are not representative).
- Two physical phones over Wi-Fi/hotspot — see LAN_TEST_PROCEDURE.md.

---
# STARLINK 2.1.0 update — balance, 50 ships, enemy arrow, ship select, ranks (2026-12-18)

## What was built
| Feature | Status |
|---|---|
| Balance in one config file (`scripts/sim/balance.gd`): normal damage ×1.7, ultimate damage ×1.2, hull ×1.0, max 40% hull per hit (no one-shots), round 75 s | done, tested |
| Exactly 50 ships (26 new, `ship_db2.gd`), each with its own silhouette, palette, stats, weapon and named ultimate; 30 different ultimate mechanics (6 new: overdrive, repair, mines, starfall, shockwave, swarm) | done, tested (every ship spawns, every ultimate fires) |
| Off-screen enemy indicator: edge arrow pointing at the enemy, distance in metres, fade in/out, red pulse while the enemy charges, hidden while cloaked | done, seen in screenshots |
| SELECT SHIP screen: card grid with picture/name/class/speed-maneuver-hull-damage, class filter, details with live preview + colour, CONFIRM; replaces the arrows in the lobby | done, tested (all 50 picked) |
| Ranked LAN duels: 18 ranks with the requested thresholds, start 100, +25/−15/0, never negative, 3-step confirmed result handshake, idempotent per match id, saved locally | done, tested |
| RANK page: emblem, rank, points, progress, rating graph, recent matches, ladder of all 18 emblems; animated rating change on the results screen | done, seen in screenshots |
| Main menu: PLAY, 2 PHONES, SELECT SHIP, RANK, TRAINING, SETTINGS (+ small achievements/credits) | done |

## Balance measurement (`tools/measure_balance.gd`, bot vs bot, random ship pairs)
Bots aim and fire much better than people, so a "human-like" model was added (taps ~3/s, 0.25 s reaction lag, aim error).
With the final numbers the human-like model gives a **match median ≈ 25 s (rounds ≈ 7–9 s)**; real players miss more,
so real duels are expected around 30–60 s — this has to be confirmed on phones and can be tuned in `balance.gd`.
Finding: in bot fights ultimates decide most rounds; the normal-damage multiplier changes duration less than expected.

## Tests (this build)
| # | Required check | Result |
|---|---|---|
| 1 | Launch | PASS (soak, screenshots, packed build) |
| 2 | Transitions between all screens | PASS — 120 rapid transitions incl. ship select/rank, memory flat, 0 errors |
| 3 | Select each of the 50 ships | PASS — soak picks every ship on the select screen, confirms, flies it: 50/50 |
| 4 | Second player sees the selected ship | PASS — net test: host ship 30, client ship 45 seen correctly on both |
| 5 | Enemy indicator | PASS visually (screenshot 10); not measurable headless |
| 6 | Damage rules | PASS — unit tests: no ship dies to one giant hit; one normal shot ≤ 40% of the weakest hull |
| 7 | Win and loss | PASS — net test forces a host win: host +25 (125), client −15 (85) |
| 8 | Rating changes | PASS — unit tests for all thresholds, +25/−15/0, clamp at 0, duplicates refused |
| 9 | Rating survives restart | PASS — both processes restarted, ratings read back from disk (125 / 85) |
| 10 | LAN reconnect | PASS — drop at 6 s, back at 7.1 s, rating unchanged mid-match |
| 11 | Disconnect during a match | PASS — no rating change until the result is confirmed; a resent result packet is ignored |
| 12 | Reopen screens / return to the game | PASS — soak (lobby↔ship select is covered by `_ready` guards) |
| — | Rapid button presses | PASS — every menu button pressed 5× in one frame, 10 rounds, 0 errors |

```
3550 checks passed, 0 failed
UI TESTS: 16 passed, 0 failed
SOAK start mem=58.1MB nodes=25 objects=1654 errors=0
SOAK duel arena=0 frames=1159 avg=17.2ms worst=26.3ms restarts=0  mem=65.1MB nodes=31 objects=1798 errors=0
SOAK survival arena=1 frames=1181 avg=16.9ms worst=24.0ms restarts=0  mem=65.2MB nodes=31 objects=1790 errors=0
SOAK chaos arena=2 frames=1178 avg=17.0ms worst=27.8ms restarts=0  mem=65.4MB nodes=31 objects=1814 errors=0
SOAK coop arena=3 frames=995 avg=20.1ms worst=31.1ms restarts=0  mem=65.5MB nodes=31 objects=1815 errors=0
SOAK training arena=4 frames=1178 avg=17.0ms worst=23.3ms restarts=0  mem=65.5MB nodes=31 objects=1801 errors=0
SOAK duel arena=5 frames=1118 avg=17.9ms worst=30.5ms restarts=0  mem=65.6MB nodes=31 objects=1811 errors=0
SOAK idle frames=2216 avg=18.0ms worst=36.0ms restarts=1  mem=70.4MB nodes=31 objects=1819 errors=0
SOAK all ships selected and spawned: 50/50  mem=76.1MB nodes=33 objects=1856 errors=0
SOAK after button mashing mem=86.9MB nodes=44 objects=2011 errors=0
SOAK transitions 60 mem=88.4MB nodes=46 objects=1973 errors=0
SOAK transitions 120 mem=89.4MB nodes=38 objects=2079 errors=0
SOAK after 60 transitions mem=88.2MB nodes=42 objects=1997 errors=0
SOAK DONE errors=0
[host 0.0s] selftest role=host
[host 0.0s] host: listening on 47067
[host 2.2s] client ClientBot ready, ship 45
[host 2.2s] calibration ready, hh=636
[host 9.5s] rating after the mid-match connection drop: 100 (must be unchanged)
[host 9.5s] ships in this match: host=30 client=45
[host 10.0s] forcing the end: host wins the match
[host 13.0s] re-sending the same result packet (must be ignored)
[host 17.0s] snapshots=0 events=0 rtt=17ms ships_seen=2 crossed=false
[host 17.0s] rating now 125, on disk 125, ranked matches recorded 1
[host 17.0s] host sim: state=match_over time=15.9
[host 17.0s] RESULT PASS
[client 0.0s] selftest role=client
[client 0.2s] discovered host HostBot (127.0.0.1)
[client 0.2s] in lobby with HostBot
[client 0.3s] calibration ready, hh=636
[client 6.0s] simulating a Wi-Fi drop: closing the connection
[client 7.1s] reconnected after 7.1 s
[client 9.5s] rating after the mid-match connection drop: 100 (must be unchanged)
[client 9.5s] ships in this match: host=30 client=45
[client 17.0s] snapshots=472 events=84 rtt=17ms ships_seen=2 crossed=true
[client 17.0s] rating now 85, on disk 85, ranked matches recorded 1
[client 17.0s] RESULT PASS
[badclient 0.0s] selftest role=badclient
[badclient 0.2s] REJECTED as expected: Version mismatch: 0.9.0 vs 2.1.0. Install the same STARLINK version on both phones.
[badclient 0.2s] RESULT PASS
RANK CHECK rating=125 expected=125
RANK CHECK rating=85 expected=85
host=0 client=0 restart_host=0 restart_client=0 version_check=0
```

## Not verified
- **Two physical Android phones** (no devices available here): Wi-Fi/hotspot behaviour, real duel length, tilt feel.
- APK installation on a phone (the APK is built, signed and its manifest/settings were inspected).

---
# STARLINK 3.0.0 — online matchmaking, 2v2, HUD, events, customization, bots (2026-12-18)

Server: https://starlink-online.starlink-9f3k.workers.dev (Cloudflare Workers + Durable Objects, free plan),
redeployed 2026-12-18 with the Matchmaker class (migration v2). All online tests below ran **against this real
server over the internet** (separate game processes; tests use the separate "test" ladder and queue).

| # | Required check | How | Result |
|---|---|---|---|
| 1 | App launch | soak start, screenshots, release pack (LinuxCheck) start | PASS, 0 errors |
| 2 | Single-player vs bots | soak: 6 modes × 6 arenas, scripted play | PASS |
| 3 | All bot levels | unit test `test_bot_levels` (measured: damage taken/s Easy 18.5 → Expert 3.1; dealt 3.3 → 8.7; no HP/damage boosts); soak cycles levels 0–3 | PASS |
| 4 | Two devices over the internet | `SERVER=… tests/online_test.sh` (room code) and `tests/mm_test.sh duel` | PASS |
| 5 | Automatic matchmaking | `tests/mm_test.sh duel`: matched in ~1 s, auto connect, auto start, 487 snapshots on the guest | PASS |
| 6 | Cancel search | server test "cancel leaves the queue" (real server) | PASS |
| 7 | Finish and restart a match | soak restarts finished matches; LAN test restart_host / restart_client | PASS |
| 8 | Four players in 2v2 | `tests/mm_test.sh team`: 4 processes, balanced teams, all see 4 ships, ~490 snapshots each | PASS |
| 9 | Event sync | unit test `test_match_events` (5 kinds, mirrored zones, equal pull, cleanup); events travel in the snapshot (`evk/evp/evt/evx/evy`) | PASS |
| 10 | Customization | screenshots + ui test `test_text_fit` on the screen; cosmetics sanitized against the catalog, sent in hello/cfg; no stat effect (visual only) | PASS |
| 11 | Settings persistence | settings/cosmetics stored in the save (`Game.settings.cosmetics`), net tests read ratings back from disk | PASS |
| 12 | Long texts | ui test `test_text_fit`: 10 screens × EN/RU with a 38-character pilot name and a long toast — nothing outside the screen or its box | PASS |
| 13 | LAN and room codes | `tests/net_test.sh` (LAN, drop/reconnect, version check), `tests/online_test.sh` (room code) | PASS |
| 14 | Ratings after wins and losses | duel 125/85 and 2v2 125/125/85/85 on the phones = server values; applied once (3-of-4 / 2-of-2 agreement) | PASS |

Raw:
```
Sim unit tests: 3596 checks passed, 0 failed
UI TESTS: 58 passed, 0 failed
server tests (real server): 49 passed, 0 failed
matchmaking duel: PASS (2 players, server https://starlink-online.starlink-9f3k.workers.dev)
matchmaking team: PASS (4 players, ratings 125/125/85/85 = server)
online room code: RESULT PASS (client rating 85, server 85)
LAN: host=0 client=0 restart_host=0 restart_client=0 version_check=0
SOAK duel arena=0 frames=2148 avg=18.6ms worst=29.6ms mem=67.1MB errors=0
SOAK coop arena=3 frames=1719 avg=23.3ms worst=51.2ms mem=67.7MB errors=0
SOAK idle restarts=2 mem=72.5MB errors=0
SOAK all ships selected and spawned: 50/50 mem=78.2MB errors=0
SOAK after 60 transitions mem=90.4MB nodes=46 objects=2044 errors=0
SOAK DONE errors=0
```

Builds: `STARLINK-v3.0.0.apk` (release export, versionCode 8, signed with the same key as earlier versions so it
installs over them, permissions INTERNET/network/Wi-Fi/vibrate) and `STARLINK-v3.0.0.aab` (Gradle build,
signed, for Google Play; Play needs its own upload key — this one is the debug-grade key).

NOT verified: real phones (tilt feel, FPS, four physical devices in 2v2), WebRTC P2P (not implemented — relay only).

---
# STARLINK 4.0.0 — fleet 151, ability overhaul, 4 languages, Territory Control, new ranks (2026-12-18)

All online tests below ran against the redeployed real server (https://starlink-online.starlink-9f3k.workers.dev).

| # | Required check | How | Result |
|---|---|---|---|
| 1 | All four languages | `--ui-tests` test_languages: 11 screens × RU/KK/ZH with miss tracking, no English words on Chinese screens, live switch, Kazakh letters in all fonts, Chinese glyphs in the fallback font; test_text_fit: 11 screens × 4 languages, nothing outside the screen; `tools/i18n_build.py`: 822 texts, 0 missing in RU/KK/ZH, placeholders checked | PASS |
| 2 | All 150+ ships | test_fleet_is_151_unique (151 ships, unique names, unique ultimate/weapon/trait combinations, 46 mechanics, unique silhouettes and colours, no ship dominates another); soak flies all 151 | PASS |
| 3 | All abilities | test_all_ultimates_activate (every ship's ultimate fires and runs 3 s), test_new_ultimates (21 new mechanics + interaction checks), test_traits (12 traits), screenshots of every new ultimate | PASS |
| 4 | Reflector | test_reflector: 3–5 s shell, damage stored per attacker, 115 % returned, no ping-pong between two Reflectors, 45 % cap, released if destroyed | PASS |
| 5 | Random events | test_match_events (7 kinds, mirrored zones), test_events_no_repeat (no repeat within 3 events, energy pulse pushes both sides equally) | PASS |
| 6 | 1v1 | `tests/mm_test.sh duel`, `tests/online_test.sh`, soak duel | PASS |
| 7 | 2v2 | `tests/mm_test.sh team` (4 processes), test_team_revive, test_team_bots, `tests/friends_test.sh`, `tests/lan2v2_test.sh` | PASS |
| 8 | Territory Control | test_capture_mode (symmetric points, capture, contest, take back, respawn, score + time win), `tests/mm_test.sh capture` (4 processes, real server) | PASS |
| 9 | Two phones (LAN) | `tests/net_test.sh` (duel, drop + reconnect, restart, version check), `tests/lan2v2_test.sh` (3 phones + 1 Normal bot) | PASS |
| 10 | Backward flight | ui test: same tilt angle forward/backward gives the same speed (8°/15°/22°), diagonal, old calibrations still work | PASS |
| 11 | Bots | test_bot_levels: damage taken per s Easy 23.9 → Expert 10.2 (before: Expert 3.1 = near-perfect dodging), each shot judged once, reaction delay | PASS |
| 12 | Menu & navigation | PLAY hub (Online / 2 phones / vs bots / back), soak: 60 rapid transitions incl. new screens | PASS |
| 13 | Text on screens | test_text_fit + card subtitles that shrink instead of being cut | PASS |
| 14 | No crashes | soak: 8 modes incl. team + capture, idle match, all 151 ships, button mashing, transitions — see raw output | PASS |
| 15 | Repeated abilities | soak: scripted hold/release every 4 s in every mode, all 151 ships | PASS |
| 16 | Online sync | all 4-player online tests check ships seen = 4 and > 100 snapshots on every guest, ratings = server | PASS |

Latency changes measured: one snapshot 2.8 KB raw → 1.1 KB compressed; 20 instead of 30 per second online; in
team modes the host now uploads one copy (the relay fans it out) instead of three: host upload in 2v2 dropped from
~250 KB/s to ~22 KB/s. Unreliable packets are skipped when more than 12 KB is waiting to leave the phone, so a slow
moment no longer builds a growing delay.

NOT verified on real devices: tilt feel, FPS on weak phones, four physical phones online/LAN.
