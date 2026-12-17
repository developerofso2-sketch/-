# Known issues / bugs (v1.0.0)

| # | Issue | Status |
|---|---|---|
| 1 | Not tested on physical phones yet (LAN, touch, FPS, audio latency). | Needs the LAN_TEST_PROCEDURE run |
| 2 | Some routers ("guest" Wi-Fi, AP isolation) block phones from seeing each other. | Use a phone hotspot or manual IP |
| 3 | Broadcast discovery may be filtered on some Android phones (no multicast lock without a Java plugin). | Subnet probing + manual IP cover this |
| 4 | Screen DPI reported by some phones is wrong, so ship size may differ slightly across the gap. | Visual only; x-offset slider fixes position |
| 5 | Pressing Home on the client during a match for more than ~6 s drops the connection; it reconnects within 20 s after returning. | By design |
| 6 | No client-side prediction: the client's own ship reacts with one round-trip of delay (~20–40 ms on home Wi-Fi). | Acceptable on LAN |
| 7 | UI text is English only. | Planned |
| 8 | Signing key is a debug-grade key kept in the repo so future versions install over this one. Do not use it for a store release. | Intentional |
