# Known issues (v3.0.0)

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

## Online
| # | Issue | Status |
|---|---|---|
| 12 | Server deployed 2026-12-18 at https://starlink-online.starlink-9f3k.workers.dev (Cloudflare free plan). Online needs internet on both phones. | Done |
| 13 | Online traffic goes through the relay (no direct phone-to-phone WebRTC yet): works on every network, adds the round trip to the nearest Cloudflare location. | By design for v1 |
| 14 | Two own phones can farm the online ladder (both reports agree). | Needs accounts/anti-cheat later |

## 3.0.0
| # | Issue | Status |
|---|---|---|
| 15 | Matchmaking and 2v2 are relay-only (star topology through the Cloudflare room). Direct P2P (WebRTC) needs the webrtc-native GDExtension, which was not added; relay works on every network, including mobile data behind carrier NAT. | Honest limit |
| 16 | Tested over the internet with separate game processes (2 and 4 players) against the deployed server, not yet on four physical phones. | Needs a real-device check |
| 17 | A 2v2 result is applied when 3 of the 4 phones report the same result; if two players leave before reporting, the match is not rated (no rating change for anyone). | By design (no double rating) |
| 18 | The matchmaking queue needs players of the same game version online at the same time; with few players the wait ends after 120 s with "nobody found", and the rating window widens 25 points per second. | Depends on player count |
| 19 | Ship and ultimate descriptions (50 ships) are still English in the Russian UI; all menus, events, HUD, results and customization are translated. | Planned |
| 20 | Close handshake through Cloudflare can take ~3 s after CANCEL; the game closes its own socket at once, so the button reacts immediately. | Harmless |
| 21 | AAB is built and signed with the debug-grade key; Google Play needs the owner's own upload key before publishing. | Owner action for a store release |
| 22 | Free-plan limits: 100 000 Worker requests/day, Durable Objects 100 000 requests/day and 13 000 GB-s/day. One match uses a handful of requests (WebSocket messages to a Durable Object count 20:1), enough for hundreds of matches a day. | Free tier |

## 4.0.0
| # | Issue | Status |
|---|---|---|
| 23 | Ship names and descriptions were translated by the developer (RU, KK, ZH); a native Kazakh / Chinese speaker should proofread them. | Proofreading welcome |
| 24 | The Chinese font is a subset of Noto Sans CJK SC (OFL) with the ~970 characters the game uses. After changing zh.json run `tools/cjk_subset.py` again. | Build step |
| 25 | Ship hulls 51–151 are generated from 12 hull archetypes, wing add-ons and details seeded by the ship's name; every outline and colour is different, but they are simpler than the hand-made 50. | By design |
| 26 | Online play still goes through the Cloudflare relay (no direct P2P). Latency was reduced (compressed 20 Hz snapshots, one broadcast instead of one copy per player, stale packets dropped instead of queued); a slow mobile connection still adds its own delay. | Improved |
| 27 | LAN 2v2 needs every phone on the same Wi-Fi / hotspot; phones see the whole arena (no top-to-top layout with four phones). | By design |
| 28 | Physical phones: tilt feel, FPS and 4-phone LAN / online play are tested with game processes, not on real devices. | Needs a device check |
