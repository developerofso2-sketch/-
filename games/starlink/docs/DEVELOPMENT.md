# STARLINK — architecture and progress

## Layout
| Path | What |
|---|---|
| `scripts/sim/` | Pure game logic, no rendering: `Sim` (60 Hz, host-authoritative), `ShipDB` (24 ships), `ShipState`, `Proj`, `Weapons`, `Ultimates` (24), `AIBrain`, `ArenaDB` (6 arenas) |
| `scripts/net/` | `NetProto` (handshake, version check, input packing, beacons), `Calib` (two-screen geometry, physical size matching) |
| `scripts/autoload/` | `Game` (settings, save, achievements), `Net` (ENet, discovery, lobby, reconnect), `Sfx` (all audio synthesised in code), `SaveData` |
| `scripts/render/` | `Art` (vector ships), `WorldView` (draws snapshots, interpolation, particles, shake, darkness/cloak per viewer) |
| `scripts/ui/` | Router `main.gd`, `UIK` toolkit, screens (menu, play, hangar/collection, LAN, lobby, match), touch controls |
| `tests/` | `run_tests.gd` (unit), `net_test.sh` + `net_selftest.gd` (two processes), `screenshots.gd` |

## Shared world
World is 720 units wide and `2*hh` tall. Team 0 (host) owns the bottom half, team 1 (client) the top half; the
line `y = hh` is the **top edge of both screens**. The client draws the world rotated 180° and flips its joystick.
`Calib.physical()` picks one world-unit size in millimetres for both phones (from screen DPI) so a ship keeps
its size when it crosses, and takes the smaller usable height as `hh`. An x-offset slider fixes sideways misalignment.

## Network
Host runs the only `Sim`. Client → host: input (unreliable ordered, 60/s). Host → client: snapshot (unreliable
ordered, 30/s; client interpolates ships and extrapolates projectiles) + events (reliable: sounds, FX).
Discovery: host broadcasts a beacon every 0.5 s and answers unicast probes; the client also probes every
address in its /24 (works where Wi-Fi filters broadcast). Manual IP fallback. Version mismatch is refused with a
clear message. Disconnect in a match: host freezes, client retries for 20 s, match resumes on reconnect.

## Adding a ship
Append one dictionary in `ShipDB.all()` (parts, colours, stats, weapon, ult id) and, for a new ultimate, a branch in
`Ultimates.activate()`. Tests check uniqueness and "no ship dominates" automatically.

## Progress (v1.0.0)
- [x] 24 ships, 24 ultimates, 10 weapon types, charge / early-release / cancel, cooldowns, energy
- [x] Duel, Training, Survival, Co-op, Chaos; 6 arenas with obstacles/gravity/walls/darkness
- [x] LAN host/join, discovery, manual IP, lobby, ready, calibration, rematch, back to lobby, reconnect, version check
- [x] Hangar with live weapon/ult preview, colour customisation, ship collection, 14 achievements, settings
- [x] Original synthesised SFX for every weapon and ultimate, music loop, vibration toggle, volumes
- [x] Android APK (arm64 + armv7), back button, pause on background, immersive mode
- [ ] Physical two-phone test (see LAN_TEST_PROCEDURE.md) — not possible from the build machine
