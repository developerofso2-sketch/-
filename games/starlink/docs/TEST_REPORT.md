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
