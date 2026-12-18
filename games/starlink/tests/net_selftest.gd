extends Node
## Two-process LAN self-test (run by tests/net_test.sh): one process hosts, one joins over 127.0.0.1.
## Exercises discovery, handshake, version check, lobby, calibration, match traffic, disconnect + reconnect.
## This proves the networking code works between two separate game instances; it is NOT a physical
## two-phone test (no Wi-Fi, no real radio latency).

var main: Node
var role := ""
var t := 0.0
var phase := "start"
var log_lines := []
var snaps := 0
var evs := 0
var saw_cross := false
var result := {}

func run(p_main: Node, p_role: String) -> void:
	main = p_main
	role = p_role
	Game.settings.tilt_calibrated = true
	Net.snapshot.connect(func(s): snaps += 1; _check_cross(s))
	Net.events.connect(func(e): evs += e.size())
	_log("selftest role=" + role)
	if role == "host":
		Game.settings.name = "HostBot"
		Game.settings.ship = 30
		var err := Net.host("HostBot")
		_log("host: " + (err if err != "" else "listening on %d" % Net.PORT))
		main.go("lobby", {}, false)
		phase = "wait_client"
	elif role.begins_with("mm"):
		# mm:duel:N / mm:team:N — full matchmaking path through the real UI screens
		var parts := role.split(":")
		Game.settings.name = "Bot%s" % parts[2]
		Game.settings.ship = (int(parts[2]) * 11 + 3) % ShipDB.count()
		Game.settings.online_rating = 100
		main.go("queue", {"mode": parts[1]})
		phase = "mm_queue"
	elif role == "lhost":
		# LAN lobby -> 2v2 room: host + two phones on the Wi-Fi, one Normal bot
		Game.settings.name = "LanHost"
		Game.settings.ship = 60
		Game.settings.online_rating = 100
		_log("host: " + Net.host("LanHost"))
		main.go("lobby", {}, false)
		phase = "l_wait"
	elif role.begins_with("lclient"):
		Game.settings.name = "Lan" + role.substr(7)
		Game.settings.ship = 70 + int(role.substr(7))
		Game.settings.online_rating = 100
		main.go("lan", {}, false)
		_log("join: " + Net.join("127.0.0.1", Game.settings.name))
		phase = "f_join"
	elif role == "fhost":
		# friends' room: host + one friend vs two bots, Territory Control, unranked
		Game.settings.name = "Captain"
		Game.settings.ship = 50
		Game.settings.online_rating = 100
		var e4 := Net.host_squad("Captain", "capture", OS.get_environment("STARLINK_CODE"))
		_log("friends room %s %s" % [Net.room_code, e4])
		main.go("squad", {}, false)
		phase = "f_wait"
	elif role == "fguest":
		Game.settings.name = "Mate"
		Game.settings.ship = 77
		Game.settings.online_rating = 100
		main.go("online", {}, false)
		var e5 := Net.join_online(OS.get_environment("STARLINK_CODE"), "Mate")
		_log("join friends room: %s" % e5)
		phase = "f_join"
	elif role == "ohost":
		Game.settings.name = "HostBot"
		Game.settings.ship = 30
		var err2 := Net.host_online("HostBot", OS.get_environment("STARLINK_CODE"))
		_log("online host: room %s %s" % [Net.room_code, err2])
		main.go("lobby", {}, false)
		phase = "wait_client"
	elif role == "oclient":
		Game.settings.name = "ClientBot"
		Game.settings.ship = 45
		var err3 := Net.join_online(OS.get_environment("STARLINK_CODE"), "ClientBot")
		_log("online join: %s" % err3)
		phase = "joining"
	elif role == "badclient":
		Net.test_version = "0.9.0"
		Net.rejected.connect(func(r): _log("REJECTED as expected: " + r); _finish(true))
		Net.join("127.0.0.1", "OldPhone")
		phase = "bad"
	else:
		Game.settings.name = "ClientBot"
		Game.settings.ship = 45
		Net.start_discovery()
		phase = "discover"

func _log(s: String) -> void:
	var line := "[%s %.1fs] %s" % [role, t, s]
	print(line)
	log_lines.append(line)

func _check_cross(s: Dictionary) -> void:
	# projectiles from the host's ship reaching the client's half (y < hh) = crossing the phone boundary
	var pr: PackedFloat32Array = s.pr
	for i in range(0, pr.size() - 8, 9):
		if int(pr[i + 6]) == 0 and pr[i + 2] < float(s.hh) - 20.0:
			saw_cross = true

func _process(dt: float) -> void:
	t += dt
	match phase:
		"discover":
			if Net.hosts.size() > 0:
				var ip: String = Net.hosts.keys()[0]
				_log("discovered host %s (%s)" % [Net.hosts[ip].name, ip])
				Net.join(ip, "ClientBot")
				phase = "joining"
			elif t > 8.0:
				_log("discovery found nothing in 8 s, falling back to manual IP")
				Net.join("127.0.0.1", "ClientBot")
				phase = "joining"
		"joining":
			if Net.lobby.has("host") and not Net.lobby.host.is_empty():
				_log("in lobby with " + Net.lobby.host.name)
				Net.select(45, 0.0, true)
				phase = "lobby"
		"wait_client":
			if Net.client_id != 0 and Net.lobby.client.get("ready", false):
				_log("client %s ready, ship %d" % [Net.lobby.client.name, Net.lobby.client.ship])
				Net.set_mode_arena("duel", 2)
				Net.select(30, 0.0, true)
				phase = "starting"
		"starting":
			if Net.both_ready():
				Net.start_match(Vector2(720, 1280), 0.0)
				phase = "calib"
		"lobby", "calib":
			var mt = main.current
			if mt != null and main.current_name == "match":
				mt.scripted = true
				if not mt.my_ready:
					mt.my_ready = true
					Net.set_calib_ready(true)
					_log("calibration ready, hh=%.0f" % float(mt.hh))
				phase = "match"
				t = 0.0
		"match":
			var mt = main.current
			if role.ends_with("client") and t > 6.0 and not result.has("reconnect"):
				result.reconnect = "testing"
				_log("simulating a Wi-Fi drop: closing the connection")
				Net.peer.close()
				Net._on_server_gone()
			if role.ends_with("client") and result.get("reconnect", "") == "testing" and not Net.remote_lost and Net.connected_peer():
				result.reconnect = "ok"
				_log("reconnected after %.1f s" % t)
			if t > 9.5 and not result.has("mid_rating"):
				result.mid_rating = int(Game.settings.get("online_rating", 100)) if role.begins_with("o") else Rank.rating(Game.settings)
				_log("rating after the mid-match connection drop: %d (must be unchanged)" % result.mid_rating)
				var lb: Dictionary = Net.lobby
				result.ships_seen = [int(mt.cfg.ships[0]), int(mt.cfg.ships[1])]
				_log("ships in this match: host=%d client=%d" % result.ships_seen)
			if role.ends_with("host") and t > 10.0 and not result.has("forced"):
				var s: Sim = mt.sim
				if s.state == "play":
					result.forced = true
					_log("forcing the end: host wins the match")
					s.score[0] = 1
					s.player(1).hp = 0.0
					s.player(1).alive = false
			if role.ends_with("host") and t > 13.0 and not result.has("dup"):
				result.dup = true
				_log("re-sending the same result packet (must be ignored)")
				Net._h_result.rpc_id(Net.client_id, str(mt.cfg.match_id), 0)
			if t > 17.0:
				phase = "finishing"   # the checks below await the server; stop re-entering
				_log("snapshots=%d events=%d rtt=%.0fms ships_seen=%d crossed=%s" % [snaps, evs, Net.rtt_ms, mt.view.cur.get("ships", {}).size() if mt else 0, str(saw_cross)])
				_log("ranked state: %s  peers=%s client_id=%d" % [str(Net.ranked), str(multiplayer.get_peers()), Net.client_id])
				var onl := role.begins_with("o")
				var key := "online_rating" if onl else "rating"
				var hist: Array = Game.settings.get("online_history" if onl else "rank_history", [])
				var disk := SaveData.read(Game.SAVE_PATH)
				var now_r := int(Game.settings.get(key, 100))
				_log("%s now %d, on disk %d, ranked matches recorded %d" % [key, now_r, int(disk.get(key, -1)), hist.size()])
				var expect := 125 if role.ends_with("host") else 85
				var rank_ok: bool = result.get("mid_rating", -1) == 100 and now_r == expect and int(disk.get(key, -1)) == expect and hist.size() == 1
				if onl:
					var srv: Dictionary = await Online.me()
					_log("server says: %s" % str(srv.get("player", {})))
					rank_ok = rank_ok and int(srv.get("player", {}).get("rating", -1)) == expect
				var ships_ok: bool = result.get("ships_seen", []) == [30, 45]
				if role.ends_with("host"):
					var s: Sim = mt.sim
					_log("host sim: state=%s time=%.1f" % [s.state, s.time])
					_finish(s.time > 8.0 and s.state == "match_over" and rank_ok and ships_ok)
				else:
					var ok: bool = snaps > 200 and evs > 10 and result.get("reconnect", "") == "ok" and saw_cross and rank_ok and ships_ok
					_finish(ok)
		"l_wait":
			if Net.client_id != 0 and not result.has("converted"):
				result.converted = true
				_log("first phone in the lobby; switching to 2 VS 2")
				main.current._to_squad()
				t = 0.0
			if result.has("converted"):
				phase = "f_wait"
			elif t > 30.0:
				_log("nobody joined"); _finish(false)
		"f_wait":
			var need_friends := 2 if role == "lhost" else 1
			if Net.squad.size() >= need_friends and t > 4.0:
				_log("friend in the room: %s; starting with %d bots" % [str(Net.squad_info.get("seats", [])), 2])
				Net.start_squad()
				phase = "mm_queue"
				t = 0.0
			elif t > 30.0:
				_log("no friend joined"); _finish(false)
		"f_join":
			if main.current_name == "squad" and not result.has("saw_squad"):
				result.saw_squad = true
				_log("guest sees the friends' room: mode=%s seats=%s" % [str(Net.squad_info.get("mode", "")), str(Net.squad_info.get("seats", []))])
			if main.current_name == "match":
				phase = "mm_queue"
				t = 0.0
			elif t > 40.0:
				_log("never got into the friends' match"); _finish(false)
		"mm_queue":
			if main.current_name == "match":
				var mt = main.current
				mt.scripted = true
				result.team_battle = mt.team_battle
				result.slot = mt.slot
				_log("match started: mode=%s slot=%d team=%d host=%s ships=%s" % [mt.cfg.mode, mt.slot, mt.team, str(Net.role == "host"), str(mt.cfg.ships)])
				phase = "mm_match"
				t = 0.0
			elif t > 40.0:
				_log("never got into a match")
				_finish(false)
		"mm_match":
			var mt = main.current
			if mt == null or main.current_name != "match":
				return
			if Net.role == "host" and t > 8.0 and not result.has("forced"):
				var s: Sim = mt.sim
				if s.state == "play":
					result.forced = true
					_log("forcing the end: team 0 wins")
					s.score[0] = 1
					if s.mode == "capture": s.cap_score = [TeamPlay.CAP_TARGET, 0.0]
					for sh in s.ships:
						if sh.team == 1:
							sh.hp = 0.0
							sh.alive = false
			if t > 16.0:
				phase = "finishing"
				var ships_seen: int = mt.view.cur.get("ships", {}).size() if not mt.view.cur.is_empty() else 0
				var my_team: int = mt.team
				var expect := 125 if my_team == 0 else 85
				if role.begins_with("f") or role.begins_with("l"): expect = 100     # friends' / LAN rooms are not ranked
				var got := int(Game.settings.get("online_rating", -1))
				var srv: Dictionary = {}
				if not role.begins_with("l"): srv = await Online.me()
				var srv_r := int(srv.get("player", {}).get("rating", -1))
				_log("ships seen %d, snapshots %d, rating %d (server %d), expected %d" % [ships_seen, snaps, got, srv_r, expect])
				var need_ships := 4 if result.get("team_battle", false) else 2
				var lan := role.begins_with("l")
				var ok: bool = ships_seen == need_ships and got == expect and (srv_r == expect or role.begins_with("f") or lan) and (Net.role == "host" or snaps > 100)
				if role.begins_with("f"):
					ok = ok and str(mt.cfg.mode) == "capture" and mt.cfg.get("bots", []).size() == 2 and (role == "fhost" or result.has("saw_squad"))
				if lan:
					ok = ok and str(mt.cfg.mode) == "team" and mt.cfg.get("bots", []).size() == 1 and int(mt.cfg.get("ai", -1)) == 1 and mt.full_view
				_finish(ok)
		"bad":
			if t > 6.0:
				_log("badclient was NOT rejected")
				_finish(false)

func _finish(ok: bool) -> void:
	phase = "done"
	_log("RESULT " + ("PASS" if ok else "FAIL"))
	var f := FileAccess.open("user://selftest_%s.log" % role, FileAccess.WRITE)
	if f: f.store_string("\n".join(log_lines) + "\n")
	await get_tree().create_timer(1.0).timeout
	get_tree().quit(0 if ok else 1)
