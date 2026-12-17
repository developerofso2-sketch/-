# STARLINK v1.0.0 — test report (2026-12-17)

## 1. Automated simulation tests — PASS
`godot --headless -s res://tests/run_tests.gd` → **1017 checks passed, 0 failed** (23 test groups):
- ok   test_fleet_is_24_unique
- ok   test_movement_and_bounds
- ok   test_normal_fire
- ok   test_weapon_kinds_all_fire
- ok   test_projectile_crosses_halves
- ok   test_damage_and_energy
- ok   test_ult_requires_energy
- ok   test_ult_charge_and_release
- ok   test_ult_early_release_weaker
- ok   test_ult_cancel_early
- ok   test_all_ultimates_activate
- ok   test_ult_cooldown
- ok   test_round_and_match_flow
- ok   test_training_dummy
- ok   test_survival_waves
- ok   test_coop_allies
- ok   test_chaos_modifiers
- ok   test_arenas_obstacles
- ok   test_snapshot_roundtrip
- ok   test_net_messages
- ok   test_save_load
- ok   test_coordinate_transform
- ok   test_determinism

Covers: 24 unique ships and no dominant ship, movement/bounds/banking, every weapon type, projectile crossing the
phone boundary, damage/energy/spawn shield, ultimate needs full energy, charge and release, early release is weaker,
cancel below threshold, all 24 ultimates take effect and run 3 s without errors, cooldown, best-of-3 flow, training
dummy, survival waves, co-op allies, chaos modifiers, arena obstacles, snapshot size < 12 KB, network message
packing + version check + beacons, save/load with corrupt-file fallback, two-screen coordinate transform, determinism.

## 2. Two-process network test — PASS (NOT a physical-phone test)
`tests/net_test.sh` starts two separate STARLINK processes on one Linux machine:
```
[host 0.0s] selftest role=host
[host 0.0s] host: listening on 47067
[host 2.2s] client ClientBot ready, ship 17
[host 2.3s] calibration ready, hh=591
[host 16.0s] snapshots=0 events=0 rtt=17ms ships_seen=4 crossed=false
[host 16.0s] host sim: state=play time=14.9 projs=23 p0hp=91 p1hp=73
[host 16.0s] RESULT PASS
[client 0.0s] selftest role=client
[client 0.2s] discovered host HostBot (127.0.0.1)
[client 0.2s] in lobby with HostBot
[client 0.3s] calibration ready, hh=591
[client 6.0s] simulating a Wi-Fi drop: closing the connection
[client 7.1s] reconnected after 7.1 s
[client 16.0s] snapshots=448 events=132 rtt=17ms ships_seen=4 crossed=true
[client 16.0s] RESULT PASS
[badclient 0.0s] selftest role=badclient
[badclient 0.2s] REJECTED as expected: Version mismatch: 0.9.0 vs 1.0.0. Install the same STARLINK version on both phones.
[badclient 0.2s] RESULT PASS
host=0 client=0 version_check=0
```
Proven: discovery (probe/beacon), ENet handshake, lobby sync, calibration handshake, host-authoritative match,
~28 snapshots/s received, shots crossing from host half into client half, a forced connection drop with automatic
reconnect, and refusal of a mismatched version. Not proven: real Wi-Fi/hotspot behaviour, broadcast filtering on
specific phones, real latency, physical alignment of two screens. → `LAN_TEST_PROCEDURE.md`.

## 3. Visual check — PASS
16 screenshots rendered (720×1560, OpenGL compatibility renderer under Xvfb) of menu, start, hangar, collection,
LAN, settings, achievements, credits, all 5 modes on all 6 arenas, results. Contact sheet: `contact_sheet.png`.

## 4. Android build — PASS (build only)
`build/STARLINK.apk`, package `com.drclaude.starlink`, minSdk 24, arm64-v8a + armeabi-v7a, signed (debug-grade
key in `android_keys/`), permissions INTERNET, ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE, CHANGE_WIFI_MULTICAST_STATE,
VIBRATE. **Not yet run on a physical Android device.** Frame rate on mid-range phones is therefore unmeasured.
