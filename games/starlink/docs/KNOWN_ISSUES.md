# Known issues (v2.0.0)

| # | Issue | Status |
|---|---|---|
| 1 | Not yet run on a physical Android phone (crash fix, tilt feel, FPS unconfirmed). | Diagnostics screen will show the cause if anything fails |
| 2 | Some routers ("guest" Wi-Fi, AP isolation) block phones from seeing each other. | Use a phone hotspot or manual IP |
| 3 | Broadcast discovery can be filtered on some phones. | Subnet probing + manual IP |
| 4 | Tilt control and lying the phones top-to-top on a table do not mix; for table play choose TOUCH controls. | By design |
| 5 | Ship descriptions and ultimate names are English in the Russian UI. | Planned |
| 6 | Debug-grade signing key kept in the repo so updates install over older versions; not for a store release. | Intentional |

## Fixed in 2.0.1 — "this phone has no tilt sensor"
Cause: Godot 4 registers Android SensorManager listeners only for sensors enabled in project settings
(`input_devices/sensors/enable_accelerometer`, `enable_gravity`, `enable_gyroscope`), and all are **off by default**
(core/input/input.cpp, Godot.kt `registerSensorsIfNeeded`). The game therefore read zeros on every phone.
Fix: the three settings are enabled (verified inside the built APK's project.binary). Detection now uses real
readings per sensor type over a 2.5 s window (gravity, accelerometer fallback, gyroscope optional) instead of one
read; readings pass a One Euro filter; calibration averages 0.4 s of readings; touch controls are offered
automatically only when no tilt data arrives at all. Settings show which sensors answered.
Not verified on a real phone (no device available to the build machine).

## 2.1.0
| # | Issue | Status |
|---|---|---|
| 7 | Duel length tuned with a simulated "human-like" player; real duels still need a check on phones. | Tune `scripts/sim/balance.gd` |
| 8 | Ratings live on each phone; without a server they cannot be fully protected against editing the save file. | Honest limitation of LAN-only play |
| 9 | If the connection drops after the host counted the result but before the "commit" reaches the guest, only the host's rating changes. | Very narrow window; logged in diagnostics |
| 10 | 50 ships use 30 ultimate mechanics: 20 of the new ships have their own named ultimate built on an existing mechanic. | By design |
| 11 | Only 2-phone DUEL matches are ranked (vs CPU, chaos and co-op are not). | By design (prevents farming) |

## Online (in progress)
| # | Issue | Status |
|---|---|---|
| 12 | Online server not deployed yet: needs the owner's Cloudflare API token (see server/DEPLOY.md). Until then the ONLINE screen shows "Server unreachable". | Waiting for token |
| 13 | Online traffic goes through the relay (no direct phone-to-phone WebRTC yet): works on every network, adds the round trip to the nearest Cloudflare location. | By design for v1 |
| 14 | Two own phones can farm the online ladder (both reports agree). | Needs accounts/anti-cheat later |
