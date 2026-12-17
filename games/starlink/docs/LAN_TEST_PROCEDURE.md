# Two-phone LAN test procedure (must be done on real devices)

Status: **NOT YET VERIFIED on physical phones.** The build machine has no phones; only two game processes on one
computer were tested (see TEST_REPORT.md). Please run this list and report what fails.

Equipment: two Android phones (ideally different screen sizes), same APK on both.

| # | Step | Expected |
|---|---|---|
| 1 | Both on home Wi-Fi. A: HOST A GAME. B: LOCAL MULTIPLAYER | Room "A's name" appears on B within 3 s |
| 2 | B taps JOIN | Both see each other in the lobby |
| 3 | Repeat with A's hotspot, B connected to it | Same as 1–2 |
| 4 | If the room never appears: type the IP shown on A into B, CONNECT | Lobby opens |
| 5 | Change ships on both, toggle READY, host changes mode/arena | Other phone updates within 1 s; START only when both READY |
| 6 | START. Place phones top-to-top, align dashed lines, READY on both | Countdown starts on both phones |
| 7 | Fire straight up from A | Shot leaves A's top edge and enters B's top edge at the same spot, same speed |
| 8 | Move B's ship | A sees B's shots arrive where B aimed; motion smooth (no jumps) |
| 9 | Use an ultimate on each phone, incl. early release | VFX on both phones, sound on both, weaker effect on early release |
| 10 | Play a full best-of-3 | Same winner on both phones; REMATCH works when both tap it |
| 11 | Turn Wi-Fi off on B for 5 s, then on | "Connection lost" on A, B reconnects, match continues |
| 12 | Press Home on B for 3 s, return | A shows "OPPONENT PAUSED"; the match continues after return |
| 13 | Install an older/newer version on B and join | B sees "Version mismatch" message |
| 14 | Check PING in the bottom bar | Usually < 40 ms on home Wi-Fi |
