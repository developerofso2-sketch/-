extends Node
## Multiplayer for two phones. Host-authoritative. Transport: ENet on the LAN, or RelayPeer (room code over the
## STARLINK online server) on the internet; everything above the transport is identical.
## Discovery: the host broadcasts a beacon AND answers unicast probes; the client listens for beacons
## and also probes its whole /24 subnet (works on networks/phones that filter broadcast).
## Fallback: manual IP entry. No servers, no accounts, no internet needed.

signal status(text: String)
signal hosts_changed(list: Array)
signal lobby_changed(lobby: Dictionary)
signal connected()
signal rejected(reason: String)
signal peer_lost(reason: String)
signal peer_back()
signal match_start(cfg: Dictionary)
signal snapshot(snap: Dictionary)
signal events(evs: Array)
signal input_received(inp: Dictionary)
signal rematch_changed(host_wants: bool, client_wants: bool)
signal remote_paused(paused: bool)
signal calib_state(host_ready: bool, client_ready: bool)
signal input_slot(slot: int, inp: Dictionary)      # team battle: input from the player in `slot`
signal squad_event(text: String)                   # team battle: someone left / came back
signal squad_changed(info: Dictionary)             # friends' 2v2 room: seats changed (host and guests)

const PORT := NetProto.PORT
const PROBE_PORT := NetProto.DISCOVERY_PORT        # host listens for probes here
const BEACON_PORT := NetProto.DISCOVERY_PORT + 1   # client listens for beacons/replies here
const RECONNECT_WINDOW := 20.0
const CONTROL_H := 150.0      # bottom strip of each screen reserved for the HUD (ultimate bar)

var role := ""                # "", "host", "client"
var peer: MultiplayerPeer
var online := false           # true = room-code match over the internet
var room_code := ""
var _host_retry := 0.0
var client_id := 0            # host side: the connected client's peer id
var lobby := {}
var hosts := {}               # ip -> {name, v, port, seen}
var rtt_ms := 0.0
var last_ip := ""
var in_match := false
var remote_lost := false
var lost_t := 0.0
var rematch := [false, false]
var screen_info := {}         # remote phone's screen metrics
var calib := [false, false]
var test_version := ""        # self-test only: pretend to be another version
# matchmade games (online PLAY): info from the matchmaker {mode, code, match_id, slot, host, players}
var mm := {}
var squad := {}               # host, team battle: peer id -> {slot, name, ship, hue, pid, sw, sh}
var friends_slot := 1         # guest: the seat tried in a friends' room (next one when it is taken)
var squad_info := {}          # friends' room as last announced by the host (both sides)
var _mm_wait := 0.0           # seconds left for everyone to join the matchmade room

var _udp_host: PacketPeerUDP  # host: probe listener + beacon sender
var _udp_client: PacketPeerUDP
var _beacon_t := 0.0
var _probe_t := 0.0
var _ping_t := 0.0
var _reconnect_t := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_failed)
	multiplayer.server_disconnected.connect(_on_server_gone)

# ---------------------------------------------------------------- addresses
static func local_ipv4() -> Array:
	var out := []
	for a in IP.get_local_addresses():
		if a.contains(":") or a.begins_with("127.") or a.begins_with("169.254."): continue
		if a.begins_with("192.168.") or a.begins_with("10.") or _is_172(a):
			out.append(a)
	return out

static func _is_172(a: String) -> bool:
	if not a.begins_with("172."): return false
	var b := int(a.split(".")[1])
	return b >= 16 and b <= 31

func my_ip() -> String:
	var ips := local_ipv4()
	# prefer typical Wi-Fi / hotspot ranges
	for ip in ips:
		if ip.begins_with("192.168."): return ip
	return ips[0] if ips.size() > 0 else "?"

# ---------------------------------------------------------------- host
func host(name: String) -> String:
	stop()
	var ep := ENetMultiplayerPeer.new()
	var err := ep.create_server(PORT, 3)        # one guest for a duel, up to three for a 2v2 room
	peer = ep
	if err != OK:
		return "Could not open port %d (error %d). Close other copies of the game and try again." % [PORT, err]
	multiplayer.multiplayer_peer = peer
	role = "host"
	lobby = {"host": _me(name), "client": {}, "mode": "duel", "arena": 0, "state": "waiting", "ranked": true}
	_udp_host = PacketPeerUDP.new()
	_udp_host.set_broadcast_enabled(true)
	var e2 := _udp_host.bind(PROBE_PORT)
	if e2 != OK: push_warning("probe port busy: %d" % e2)
	status.emit("Waiting for a player…")
	lobby_changed.emit(lobby)
	return ""

func _me(name: String) -> Dictionary:
	var ship: int = Game.settings.ship
	return {"name": name, "ship": ship, "hue": Game.hue_for(ship), "ready": false, "pid": Online.player_id(), "cos": Cosmetics.mine()}

# ---------------------------------------------------------------- online rooms (room code)
func host_online(name: String, code := "") -> String:
	stop()
	online = true
	room_code = code if code != "" else Online.new_code()
	var err := _open_relay("host")
	if err != "": return err
	role = "host"
	lobby = {"host": _me(name), "client": {}, "mode": "duel", "arena": 0, "state": "waiting", "ranked": true, "code": room_code}
	status.emit("Creating room %s…" % room_code)
	lobby_changed.emit(lobby)
	Diag.event("net", "online host room " + room_code)
	return ""

func join_online(code: String, name: String) -> String:
	code = Online.clean_code(code)
	if code.length() < 4: return "Room codes have 5 letters, like K7F2P."
	stop()
	online = true
	room_code = code
	Game.settings.last_code = code
	Game.settings.name = name
	Game.save()
	friends_slot = 1
	squad_info = {}
	var err := _open_relay("guest")
	if err != "": return err
	role = "client"
	lobby = {"client": _me(name)}
	status.emit("Joining room %s…" % code)
	Diag.event("net", "online join room " + code)
	return ""

func _open_relay(p_role: String) -> String:
	var rp := RelayPeer.new()
	var slot := 1
	if p_role == "guest": slot = int(mm.get("slot", friends_slot)) if not mm.is_empty() else friends_slot
	var url := "%s/ws?code=%s&role=%s&slot=%d" % [ServerConfig.ws_base(), room_code, p_role, slot]
	if rp.start(url, p_role, slot) != OK:
		return "Cannot start the connection to the online server."
	rp.control.connect(_on_relay_control)
	peer = rp
	multiplayer.multiplayer_peer = rp
	return ""

## Joins the room the matchmaker created. No lobby: the host starts as soon as everyone is in.
func join_matchmade(info: Dictionary) -> String:
	stop()
	online = true
	mm = info.duplicate(true)
	room_code = str(info.code)
	var me := _me(str(Game.settings.name))
	if bool(info.host):
		var err := _open_relay("host")
		if err != "": return err
		role = "host"
		lobby = {"host": me, "client": {}, "mode": "duel", "arena": 0, "state": "waiting", "ranked": true, "code": room_code}
	else:
		var err2 := _open_relay("guest")
		if err2 != "": return err2
		role = "client"
		lobby = {"client": me}
	_mm_wait = 25.0
	Diag.event("net", "matchmade %s room %s slot %d host=%s" % [info.mode, room_code, int(info.slot), str(info.host)])
	return ""

func _retry_guest() -> void:
	if role == "client" and not mm.is_empty() and not in_match and _mm_wait > 0.0:
		_open_relay("guest")

func team_mode() -> bool:
	return str(mm.get("mode", "")) in ["team", "capture"]

func _mm_slot_of(pid: String) -> int:
	for p in mm.get("players", []):
		if str(p.id) == pid: return int(p.slot)
	return -1

func _on_relay_control(t: String) -> void:
	match t:
		"hosting":
			status.emit("Room %s is open. Waiting for a player…" % room_code)
			if remote_lost: status.emit("Room reopened. Waiting for the other phone…")
		"code_taken":
			if role == "host" and not in_match and lobby.get("client", {}).is_empty():
				# extremely rare: pick another code
				room_code = Online.new_code()
				lobby.code = room_code
				_open_relay("host")
				lobby_changed.emit(lobby)
		"no_room":
			if not mm.is_empty() and role == "client" and _mm_wait > 0.0:
				# matchmade: the host may simply not have opened the room yet -> try again shortly
				get_tree().create_timer(0.7).timeout.connect(_retry_guest)
				return
			if not remote_lost:
				rejected.emit("No room with the code %s. Check the code with your friend." % room_code)
				stop()
		"room_full":
			if role == "client" and mm.is_empty() and friends_slot < 3 and not in_match:
				# a friends' room has seats 1–3: try the next free one
				friends_slot += 1
				_open_relay("guest")
				return
			rejected.emit("Room %s is full." % room_code)
			stop()
		"kicked":
			if not remote_lost: stop()
		"closed":
			if role == "host" and online and not remote_lost and not in_match and lobby.get("client", {}).is_empty():
				status.emit("Connection to the server lost. Retrying…")

func set_mode_arena(mode: String, arena: int) -> void:
	if role != "host": return
	lobby.mode = mode
	lobby.arena = arena
	_push_lobby()

func set_ranked(on: bool) -> void:
	if role != "host": return
	lobby.ranked = on
	_push_lobby()

# ---------------------------------------------------------------- client / discovery
func start_discovery() -> void:
	if _udp_client != null: return
	hosts.clear()
	_udp_client = PacketPeerUDP.new()
	_udp_client.set_broadcast_enabled(true)
	if _udp_client.bind(BEACON_PORT) != OK:
		_udp_client.bind(0)   # port busy (same device): still works for probe replies
	_probe_t = 0.0

func stop_discovery() -> void:
	if _udp_client != null:
		_udp_client.close()
		_udp_client = null

func join(ip: String, name: String) -> String:
	ip = ip.strip_edges()
	if not ip.is_valid_ip_address():
		return "That is not an IP address. It looks like 192.168.1.23."
	stop_discovery()
	if peer != null: peer.close()
	var ep := ENetMultiplayerPeer.new()
	var err := ep.create_client(ip, PORT)
	peer = ep
	if err != OK:
		return "Could not start connection (error %d)." % err
	multiplayer.multiplayer_peer = peer
	role = "client"
	last_ip = ip
	Game.settings.last_ip = ip
	Game.settings.name = name
	Game.save()
	lobby = {"client": _me(name)}
	status.emit("Connecting to %s…" % ip)
	return ""

func stop() -> void:
	stop_discovery()
	online = false
	room_code = ""
	mm = {}
	squad = {}
	squad_info = {}
	_mm_wait = 0.0
	if _udp_host != null:
		_udp_host.close(); _udp_host = null
	if peer != null:
		peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	peer = null
	role = ""
	client_id = 0
	in_match = false
	remote_lost = false
	rematch = [false, false]
	_drop_ranked("left")

## client side: is the host registered as a connected peer right now (not during a reconnect)?
func _host_alive() -> bool:
	return multiplayer.multiplayer_peer != null and multiplayer.get_peers().has(1)

func connected_peer() -> bool:
	return role == "host" and client_id != 0 or role == "client" and peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

## LAN host still takes players: no guest yet, or a 2v2 room with free seats before the start
func _lan_open() -> bool:
	if mm.get("friends", false): return not in_match and squad.size() < 3
	return client_id == 0

# ---------------------------------------------------------------- process
func _process(dt: float) -> void:
	if role == "host" and _udp_host != null:
		while _udp_host.get_available_packet_count() > 0:
			var pkt := _udp_host.get_packet()
			var ip := _udp_host.get_packet_ip()
			var port := _udp_host.get_packet_port()
			if pkt.get_string_from_utf8().begins_with("STARLINK?") and _lan_open():
				_udp_host.set_dest_address(ip, port)
				_udp_host.put_packet(NetProto.beacon(lobby.host.name, PORT))
		_beacon_t -= dt
		if _beacon_t <= 0.0 and _lan_open():
			_beacon_t = 0.5
			var b := NetProto.beacon(lobby.host.name, PORT)
			for target in _broadcast_targets():
				_udp_host.set_dest_address(target, BEACON_PORT)
				_udp_host.put_packet(b)
	if _udp_client != null:
		while _udp_client.get_available_packet_count() > 0:
			var pkt := _udp_client.get_packet()
			var ip := _udp_client.get_packet_ip()
			var info := NetProto.parse_beacon(pkt)
			if info.is_empty(): continue
			if not info.is_empty():
				info.seen = Time.get_ticks_msec()
				var fresh := not hosts.has(ip)
				hosts[ip] = info
				if fresh: _emit_hosts()
		_probe_t -= dt
		if _probe_t <= 0.0:
			_probe_t = 2.0
			_probe_subnets()
		var now := Time.get_ticks_msec()
		var gone := []
		for ip in hosts:
			if now - int(hosts[ip].seen) > 6000: gone.append(ip)
		for ip in gone: hosts.erase(ip)
		if gone.size() > 0: _emit_hosts()
	if connected_peer() and in_match:
		_ping_t -= dt
		if _ping_t <= 0.0:
			_ping_t = 1.0
			if _client_alive(): _ping.rpc_id(client_id, Time.get_ticks_msec())
	_process_ranked(dt)
	if _mm_wait > 0.0 and not in_match:
		_mm_wait -= dt
		if _mm_wait <= 0.0:
			Diag.event("net", "matchmade room %s: not everyone joined" % room_code)
			rejected.emit("The other player did not connect. No rating change.")
			stop()
	if online and role == "host" and peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		_host_retry -= dt
		if _host_retry <= 0.0:
			_host_retry = 2.5
			if in_match and not remote_lost:
				remote_lost = true
				lost_t = 0.0
				peer_lost.emit("Lost the connection to the online server. Reconnecting…")
			_open_relay("host")
	if remote_lost:
		lost_t += dt
		if role == "client":
			_reconnect_t -= dt
			if _reconnect_t <= 0.0 and lost_t < RECONNECT_WINDOW:
				_reconnect_t = 2.5
				_try_reconnect()

func _emit_hosts() -> void:
	var list := []
	for ip in hosts:
		var h: Dictionary = hosts[ip]
		list.append({"ip": ip, "name": h.name, "v": h.v, "ok": h.v == Sim.VERSION})
	hosts_changed.emit(list)

func _broadcast_targets() -> Array:
	var out := ["255.255.255.255"]
	for ip in local_ipv4():
		var p: PackedStringArray = ip.split(".")
		out.append("%s.%s.%s.255" % [p[0], p[1], p[2]])
	return out

func _probe_subnets() -> void:
	var msg := ("STARLINK?" + Sim.VERSION).to_utf8_buffer()
	for ip in local_ipv4():
		var p: PackedStringArray = ip.split(".")
		for i in range(1, 255):
			_udp_client.set_dest_address("%s.%s.%s.%d" % [p[0], p[1], p[2], i], PROBE_PORT)
			_udp_client.put_packet(msg)
	# always probe localhost too (same-device testing)
	_udp_client.set_dest_address("127.0.0.1", PROBE_PORT)
	_udp_client.put_packet(msg)

# ---------------------------------------------------------------- connection events
func _on_peer_connected(id: int) -> void:
	if role != "host": return
	if team_mode(): return            # team battle: up to three guests, checked in _c_hello
	if client_id != 0 and id != client_id and not remote_lost:
		peer.disconnect_peer(id)   # only one opponent
		return
	_set_timeout(id)

func _set_timeout(id: int) -> void:
	if peer == null or not (peer is ENetMultiplayerPeer): return
	var p := (peer as ENetMultiplayerPeer).get_peer(id)
	if p != null: p.set_timeout(32, 3000, 6000)

func _on_peer_disconnected(id: int) -> void:
	if role == "host" and squad.has(id) and mm.get("friends", false) and not in_match:
		squad.erase(id)            # left the friends' room before the start: the seat is free again
		_push_squad()
		Sfx.play("disconnect")
		return
	if role == "host" and squad.has(id):
		var who: Dictionary = squad[id]
		squad.erase(id)
		Sfx.play("disconnect")
		squad_event.emit("%s left the battle — waiting for them to come back" % str(who.name))
		Diag.event("net", "team: slot %d (%s) disconnected" % [int(who.slot), str(who.name)])
		return
	if role == "host" and id == client_id:
		if in_match:
			remote_lost = true
			lost_t = 0.0
			peer_lost.emit("The other phone lost the connection. Waiting for it to come back…")
		else:
			client_id = 0
			lobby.client = {}
			lobby.state = "waiting"
			_push_lobby()
			Sfx.play("disconnect")
			status.emit("Player left. Waiting for a player…")

func _on_connected() -> void:
	_set_timeout(1)
	var vp := get_viewport().get_visible_rect().size
	var h := NetProto.hello(lobby.client.get("name", "Pilot"), Game.settings.ship, Game.hue_for(Game.settings.ship), Vector2i(vp), Game.canvas_dpi())
	if test_version != "": h.v = test_version
	h.pid = Online.player_id()
	h.cos = Cosmetics.mine()
	h.slot = int(mm.slot) if not mm.is_empty() else friends_slot
	if _host_alive(): _c_hello.rpc_id(1, h)
	status.emit("Connected. Checking versions…")

func _on_failed() -> void:
	if remote_lost: return
	if online:
		var why := (peer as RelayPeer).last_error if peer is RelayPeer else ""
		if why in ["no_room", "room_full"]: return   # already reported
		rejected.emit("Cannot reach the STARLINK online server. Check the internet connection.")
		role = ""
		return
	status.emit("Could not reach the host. Same Wi-Fi? Is the host screen open?")
	rejected.emit("Could not reach %s. Check that both phones are on the same Wi-Fi or hotspot, and that the host is waiting." % last_ip)
	role = ""

func _on_server_gone() -> void:
	if in_match:
		remote_lost = true
		lost_t = 0.0
		_reconnect_t = 1.0
		peer_lost.emit("Lost the host. Reconnecting…")
	else:
		peer_lost.emit("The host closed the room.")
		stop()

func _try_reconnect() -> void:
	if online:
		if peer != null: peer.close()
		_open_relay("guest")
		return
	if peer != null: peer.close()
	var ep := ENetMultiplayerPeer.new()
	if ep.create_client(last_ip, PORT) == OK:
		peer = ep
		multiplayer.multiplayer_peer = ep

# ---------------------------------------------------------------- RPC: handshake and lobby
@rpc("any_peer", "call_remote", "reliable")
func _c_hello(h: Dictionary) -> void:
	if role != "host": return
	var id := multiplayer.get_remote_sender_id()
	var why := NetProto.validate_hello(h)
	if why != "":
		_h_reject.rpc_id(id, why)
		get_tree().create_timer(0.5).timeout.connect(func(): if peer and multiplayer.get_peers().has(id): peer.disconnect_peer(id))
		return
	if team_mode():
		_team_hello(id, h)
		return
	if (id != 2 and peer is RelayPeer) or (peer is ENetMultiplayerPeer and client_id != 0 and id != client_id and not remote_lost):
		_h_reject.rpc_id(id, "This room already has two players.")
		return
	if remote_lost and in_match:
		client_id = id
		remote_lost = false
		_h_resume.rpc_id(id)
		peer_back.emit()
		Sfx.play("connect")
		return
	client_id = id
	screen_info = {"size": Vector2(h.sw, h.sh), "dpi": float(h.get("dpi", 0.0))}
	lobby.client = {"name": h.name, "ship": int(h.ship), "hue": float(h.get("hue", 0.0)), "ready": false, "pid": str(h.get("pid", "")),
		"cos": Cosmetics.sanitize(h.get("cos", {}))}
	lobby.state = "lobby"
	Sfx.play("connect")
	status.emit("%s joined." % h.name)
	_push_lobby()
	if not mm.is_empty() and not in_match:
		# matchmade duel: no lobby, start right away with both players' current ships
		var vp := get_viewport().get_visible_rect().size
		start_match(vp, 0.0)

@rpc("authority", "call_remote", "reliable")
func _h_reject(reason: String) -> void:
	rejected.emit(reason)
	stop()

@rpc("authority", "call_remote", "reliable")
func _h_resume() -> void:
	remote_lost = false
	peer_back.emit()
	Sfx.play("connect")

@rpc("authority", "call_remote", "reliable")
func _h_lobby(l: Dictionary) -> void:
	var first = lobby.get("host", {}).is_empty()
	lobby = l
	if first:
		Sfx.play("connect")
		connected.emit()
	lobby_changed.emit(lobby)

func _push_lobby() -> void:
	if role == "host" and client_id != 0:
		_h_lobby.rpc_id(client_id, lobby)
	lobby_changed.emit(lobby)

## both sides: change own ship / colour / ready flag
func select(ship: int, hue: float, ready: bool) -> void:
	if role == "host":
		lobby.host.ship = ship; lobby.host.hue = hue; lobby.host.ready = ready
		_push_lobby()
	elif role == "client" and connected_peer():
		if _host_alive(): _c_select.rpc_id(1, ship, hue, ready)

@rpc("any_peer", "call_remote", "reliable")
func _c_select(ship: int, hue: float, ready: bool) -> void:
	if role != "host" or multiplayer.get_remote_sender_id() != client_id: return
	lobby.client.ship = clampi(ship, 0, ShipDB.count() - 1)
	lobby.client.hue = hue
	lobby.client.ready = ready
	_push_lobby()

func both_ready() -> bool:
	return role == "host" and client_id != 0 and lobby.host.ready and lobby.client.get("ready", false)

## host: compute shared geometry and start the match on both phones
func start_match(my_screen: Vector2, my_dpi: float) -> void:
	if role != "host": return
	var cs: Vector2 = screen_info.get("size", my_screen)
	var strip := Vector2(0, CONTROL_H)
	var phys := Calib.physical(my_screen - strip, 0.0 if online else my_dpi, cs - strip, 0.0 if online else float(screen_info.get("dpi", 0.0)))
	# online: players are far apart, each phone shows the whole arena split in two (the opponent is visible)
	var hh: float = phys.hh
	if online: hh = minf(Calib.split_half_height(my_screen, CONTROL_H), Calib.split_half_height(cs, CONTROL_H))
	var cfg := {"mode": lobby.mode, "arena": lobby.arena, "ships": [lobby.host.ship, lobby.client.ship], "hues": [lobby.host.hue, lobby.client.hue],
		"hh": hh, "seed": randi() % 100000, "names": [lobby.host.name, lobby.client.name], "net": true,
		"ranked": bool(lobby.get("ranked", true)) and lobby.mode == "duel", "match_id": str(mm.match_id) if not mm.is_empty() else Rank.new_match_id(),
		"matchmade": not mm.is_empty(),
		"online": online, "pids": [str(lobby.host.get("pid", "")), str(lobby.client.get("pid", ""))],
		"cos": [Cosmetics.sanitize(lobby.host.get("cos", {})), Cosmetics.sanitize(lobby.client.get("cos", {}))]}
	var ccfg := cfg.duplicate()
	cfg.scale = phys.s_a
	cfg.team = 0
	ccfg.scale = phys.s_b
	ccfg.team = 1
	in_match = true
	rematch = [false, false]
	calib = [false, false]
	_begin_ranked(cfg)
	_h_start.rpc_id(client_id, ccfg)
	match_start.emit(cfg)

@rpc("authority", "call_remote", "reliable")
func _h_start(cfg: Dictionary) -> void:
	_begin_ranked(cfg)
	calib = [false, false]
	in_match = true
	rematch = [false, false]
	match_start.emit(cfg)

# ---------------------------------------------------------------- RPC: match traffic
func send_input(inp: Dictionary) -> void:
	if role == "client" and connected_peer() and not remote_lost:
		if _host_alive(): _c_input.rpc_id(1, NetProto.pack_input(Vector2(inp.get("mx", 0.0), inp.get("my", 0.0)), inp.get("fire", false), inp.get("ult", false)))

@rpc("any_peer", "call_remote", "unreliable_ordered")
func _c_input(p: PackedFloat32Array) -> void:
	if role != "host": return
	var sender := multiplayer.get_remote_sender_id()
	if squad.has(sender):
		var ti := NetProto.unpack_input(p)
		if not ti.is_empty(): input_slot.emit(int(squad[sender].slot), ti)
		return
	if sender != client_id: return
	var inp := NetProto.unpack_input(p)
	if not inp.is_empty(): input_received.emit(inp)

func _client_alive() -> bool:
	return role == "host" and client_id != 0 and not remote_lost and multiplayer.get_peers().has(client_id)

func _squad_ids() -> Array:
	return squad.keys().filter(func(id): return multiplayer.get_peers().has(id))

## Snapshots travel compressed (deflate, ~40 % of the raw size) and without the static obstacle list, which every
## phone rebuilds from the arena itself. In team modes one broadcast goes to the relay, which fans it out, instead
## of one copy per player from the host's phone. They are unreliable: a stale one is dropped, never queued.
static func pack_snapshot(snap: Dictionary) -> PackedByteArray:
	var s := snap.duplicate()
	s.erase("ob")
	var raw := var_to_bytes(s)
	var out := PackedByteArray()
	out.resize(4)
	out.encode_u32(0, raw.size())
	out.append_array(raw.compress(FileAccess.COMPRESSION_DEFLATE))
	return out

static func unpack_snapshot(b: PackedByteArray) -> Dictionary:
	if b.size() < 5: return {}
	var n := b.decode_u32(0)
	if n <= 0 or n > 4 * 1024 * 1024: return {}
	var raw := b.slice(4).decompress(n, FileAccess.COMPRESSION_DEFLATE)
	if raw.size() != n: return {}
	var v = bytes_to_var(raw)
	return v if v is Dictionary else {}

func send_snapshot(snap: Dictionary) -> void:
	var b := pack_snapshot(snap)
	if team_mode():
		if not _squad_ids().is_empty(): _h_snapz.rpc(b)
		return
	if _client_alive():
		_h_snapz.rpc_id(client_id, b)

@rpc("authority", "call_remote", "unreliable_ordered")
func _h_snapz(b: PackedByteArray) -> void:
	var snap := unpack_snapshot(b)
	if not snap.is_empty(): snapshot.emit(snap)

func send_events(evs: Array) -> void:
	if team_mode() and evs.size() > 0:
		if not _squad_ids().is_empty(): _h_events.rpc(evs)
		return
	if _client_alive() and evs.size() > 0:
		_h_events.rpc_id(client_id, evs)

@rpc("authority", "call_remote", "reliable")
func _h_events(evs: Array) -> void:
	events.emit(evs)

@rpc("authority", "call_remote", "unreliable")
func _ping(t: int) -> void:
	if _host_alive(): _pong.rpc_id(1, t)

@rpc("any_peer", "call_remote", "unreliable")
func _pong(t: int) -> void:
	rtt_ms = lerpf(rtt_ms, float(Time.get_ticks_msec() - t), 0.3) if rtt_ms > 0 else float(Time.get_ticks_msec() - t)
	if _client_alive(): _rtt.rpc_id(client_id, rtt_ms)

@rpc("authority", "call_remote", "unreliable")
func _rtt(v: float) -> void:
	rtt_ms = v

## pause from the app going to background
func send_pause(p: bool) -> void:
	if not connected_peer(): return
	if role == "host": _pause.rpc_id(client_id, p)
	elif _host_alive(): _pause.rpc_id(1, p)

@rpc("any_peer", "call_remote", "reliable")
func _pause(p: bool) -> void:
	remote_paused.emit(p)

func want_rematch() -> void:
	var team := 0 if role == "host" else 1
	rematch[team] = true
	if role == "host":
		_rematch_state.rpc_id(client_id, rematch[0], rematch[1])
	else:
		_c_rematch.rpc_id(1)
	rematch_changed.emit(rematch[0], rematch[1])

@rpc("any_peer", "call_remote", "reliable")
func _c_rematch() -> void:
	rematch[1] = true
	_rematch_state.rpc_id(client_id, rematch[0], rematch[1])
	rematch_changed.emit(rematch[0], rematch[1])

@rpc("authority", "call_remote", "reliable")
func _rematch_state(a: bool, b: bool) -> void:
	rematch = [a, b]
	rematch_changed.emit(a, b)

func leave_match() -> void:
	in_match = false
	_drop_ranked("left the match")
	if role == "host" and team_mode():
		for id in _squad_ids(): _bye.rpc_id(id)
	elif role == "host" and client_id != 0:
		_bye.rpc_id(client_id)
	elif role == "client" and connected_peer():
		_bye.rpc_id(1)

@rpc("any_peer", "call_remote", "reliable")
func _bye() -> void:
	in_match = false
	_drop_ranked("the other player left")
	peer_lost.emit("The other player left the match.")

## calibration: each phone says "placed and aligned"
func set_calib_ready(on: bool) -> void:
	if role == "host":
		calib[0] = on
		_calib_state.rpc_id(client_id, calib[0], calib[1])
		calib_state.emit(calib[0], calib[1])
	elif connected_peer():
		calib[1] = on
		if _host_alive(): _c_calib.rpc_id(1, on)
		calib_state.emit(calib[0], calib[1])

@rpc("any_peer", "call_remote", "reliable")
func _c_calib(on: bool) -> void:
	calib[1] = on
	_calib_state.rpc_id(client_id, calib[0], calib[1])
	calib_state.emit(calib[0], calib[1])

@rpc("authority", "call_remote", "reliable")
func _calib_state(a: bool, b: bool) -> void:
	calib = [a, b]
	calib_state.emit(a, b)

## host: back to the lobby for both (change ships)
func back_to_lobby() -> void:
	in_match = false
	if role == "host":
		lobby.host.ready = false
		if lobby.client.size() > 0: lobby.client.ready = false
		_h_back_lobby.rpc_id(client_id)
		_push_lobby()

signal lobby_return()

@rpc("authority", "call_remote", "reliable")
func _h_back_lobby() -> void:
	in_match = false
	lobby_return.emit()

# ---------------------------------------------------------------- ranked result handshake
# host: RESULT(id) -> client stores it, ACK(id) -> host applies, COMMIT(id) -> client applies.
# Every message is idempotent (Rank.apply refuses an id it has seen). A lost connection before the
# step that applies leaves the rating unchanged; nothing is ever counted for a match that did not end.
signal rank_applied(info: Dictionary)
signal rank_unconfirmed(reason: String)

var ranked := {}               # {id, names, ships, team, winner, stage}
var confirmed_ids: Array = []  # match ids this phone has counted (LAN or online), for idempotent re-sends
var _result_retry := 0.0
var _result_tries := 0

func _begin_ranked(cfg: Dictionary) -> void:
	ranked = {}
	if cfg.get("ranked", false) and str(cfg.get("match_id", "")) != "":
		ranked = {"id": str(cfg.match_id), "names": cfg.names, "ships": cfg.ships, "team": int(cfg.get("team", 0)), "winner": -9, "stage": "playing",
			"online": bool(cfg.get("online", false)), "pids": cfg.get("pids", ["", ""])}

func _drop_ranked(reason: String) -> void:
	if not ranked.is_empty() and ranked.stage != "applied":
		Diag.event("net", "ranked %s not confirmed (%s): rating unchanged" % [ranked.id, reason])
		rank_unconfirmed.emit(reason)
	ranked = {}

func _result_for(team: int, winner: int) -> String:
	if winner == team: return "win"
	if winner == 0 or winner == 1: return "loss"
	return "draw"

func _apply_ranked() -> void:
	if ranked.is_empty() or ranked.stage == "applied": return
	var me: int = ranked.team
	var res := _result_for(me, int(ranked.winner))
	confirmed_ids.append(str(ranked.id))
	if confirmed_ids.size() > 50: confirmed_ids.pop_front()
	if ranked.online:
		ranked.stage = "applied"
		_apply_online(ranked.duplicate(true), res)
		return
	var info := Rank.apply(Game.settings, ranked.id, res, str(ranked.names[1 - me]), int(ranked.ships[me]), int(ranked.ships[1 - me]))
	ranked.stage = "applied"
	if info.is_empty(): return            # already applied earlier (duplicate)
	Game.save()
	Diag.event("net", "ranked %s applied: %s %+d -> %d" % [ranked.id, res, info.delta, info.after])
	rank_applied.emit(info)

## host: called by the match when the host's simulation reaches match_over
func report_result(match_id: String, winner: int) -> void:
	if role != "host" or ranked.is_empty() or ranked.id != match_id or ranked.stage != "playing": return
	ranked.winner = winner
	ranked.stage = "sent"
	_result_tries = 0
	_result_retry = 0.0
	_send_result()

func _send_result() -> void:
	if _client_alive():
		_h_result.rpc_id(client_id, ranked.id, int(ranked.winner))
	_result_tries += 1

func _process_ranked(dt: float) -> void:
	if role == "host" and not ranked.is_empty() and ranked.stage == "sent":
		_result_retry += dt
		if _result_retry >= 1.0:
			_result_retry = 0.0
			if _result_tries >= 12:
				ranked.stage = "failed"
				_drop_ranked("no answer")
			else:
				_send_result()

@rpc("authority", "call_remote", "reliable")
func _h_result(match_id: String, winner: int) -> void:
	if ranked.is_empty() or ranked.id != match_id:
		if match_id in confirmed_ids or match_id in Game.settings.get("match_ids", []):
			if _host_alive(): _c_ack.rpc_id(1, match_id)   # we applied it already: just confirm again
		return
	if ranked.stage == "playing" or ranked.stage == "acked":
		ranked.winner = winner
		ranked.stage = "acked"
	if _host_alive(): _c_ack.rpc_id(1, match_id)

@rpc("any_peer", "call_remote", "reliable")
func _c_ack(match_id: String) -> void:
	if role != "host" or multiplayer.get_remote_sender_id() != client_id: return
	if not ranked.is_empty() and ranked.id == match_id and ranked.stage == "sent":
		_apply_ranked()
	if (match_id in confirmed_ids or match_id in Game.settings.get("match_ids", [])) and _client_alive():
		_h_commit.rpc_id(client_id, match_id)

@rpc("authority", "call_remote", "reliable")
func _h_commit(match_id: String) -> void:
	if not ranked.is_empty() and ranked.id == match_id and ranked.stage == "acked":
		_apply_ranked()

## online ranked: both phones report to the server, which counts the match once when both agree
func _apply_online(r: Dictionary, res: String) -> void:
	var me: int = r.team
	var pids: Array = r.pids
	var winner_pid := "draw"
	if int(r.winner) == 0 or int(r.winner) == 1: winner_pid = str(pids[int(r.winner)])
	var out: Dictionary = await Online.report_and_wait(str(r.id), str(pids[1 - me]), winner_pid)
	if str(out.get("status", "")) == "applied":
		var info := {"before": int(out.before), "after": int(out.after), "delta": int(out.delta), "result": str(out.result),
			"rank_before": Rank.index_for(int(out.before)), "rank_after": Rank.index_for(int(out.after)), "online": true}
		Diag.event("net", "online ranked %s: %s %+d -> %d" % [r.id, res, info.delta, info.after])
		rank_applied.emit(info)
	else:
		Diag.event("net", "online ranked %s not counted: %s" % [r.id, out])
		rank_unconfirmed.emit({"timeout": "the other phone did not confirm", "disputed": "the phones disagreed",
			"expired": "too late", "error": "no connection to the server"}.get(str(out.get("status", "")), str(out.get("status", ""))))

# ---------------------------------------------------------------- TEAM BATTLE 2v2 (matchmade, four phones)
func _team_hello(id: int, h: Dictionary) -> void:
	var pid := str(h.get("pid", ""))
	if mm.get("friends", false):
		_friend_hello(id, h, pid)
		return
	var slot := _mm_slot_of(pid)
	if slot < 1 or slot != int(h.get("slot", -1)):
		_h_reject.rpc_id(id, "This seat belongs to another player.")
		return
	for other in squad.keys():          # the same player reconnecting with a new peer id
		if int(squad[other].slot) == slot: squad.erase(other)
	squad[id] = {"slot": slot, "name": str(h.name), "ship": clampi(int(h.ship), 0, ShipDB.count() - 1), "hue": float(h.get("hue", 0.0)),
		"pid": pid, "sw": int(h.sw), "sh": int(h.sh), "cos": Cosmetics.sanitize(h.get("cos", {}))}
	Sfx.play("connect")
	if in_match:
		_h_resume.rpc_id(id)
		_h_start.rpc_id(id, _team_cfg_for(slot))
		squad_event.emit("%s is back" % str(h.name))
		Diag.event("net", "team: slot %d back" % slot)
		return
	status.emit("%d / %d players" % [squad.size() + 1, 4])
	if squad.size() == 3:
		_start_team()

var _team_cfg := {}

# ---------------------------------------------------------------- FRIENDS' ROOM 2v2 / CAPTURE (room code, bots fill empty seats)
## host: open a room for up to three friends. Seats 0,1 = team A (you + the first friend), 2,3 = team B.
func host_squad(name: String, mode: String, code := "") -> String:
	stop()
	online = true
	room_code = code if code != "" else Online.new_code()
	mm = {"mode": mode, "friends": true, "slot": 0, "code": room_code, "match_id": "fr-" + Rank.new_match_id(), "ai": 1}
	var err := _open_relay("host")
	if err != "": return err
	role = "host"
	Game.settings.name = name
	lobby = {"host": _me(name), "client": {}, "mode": mode, "arena": 0, "state": "squad", "code": room_code}
	_push_squad()
	Diag.event("net", "friends room %s (%s)" % [room_code, mode])
	return ""

## LAN lobby -> 2v2 room on the same Wi-Fi: up to four phones, bots (Normal) take the empty seats.
## A guest who is already in the lobby keeps seat 2 (your teammate).
func lan_to_squad() -> void:
	if role != "host" or online or in_match: return
	mm = {"mode": "team", "friends": true, "slot": 0, "lan": true, "match_id": "lan-" + Rank.new_match_id(), "ai": 1}
	squad = {}
	if client_id != 0 and not lobby.get("client", {}).is_empty():
		var c: Dictionary = lobby.client
		var sz: Vector2 = screen_info.get("size", get_viewport().get_visible_rect().size)
		squad[client_id] = {"slot": 1, "name": str(c.name), "ship": int(c.ship), "hue": float(c.get("hue", 0.0)), "pid": str(c.get("pid", "")),
			"sw": int(sz.x), "sh": int(sz.y), "cos": c.get("cos", {})}
	client_id = 0
	lobby.state = "squad"
	_push_squad()
	Diag.event("net", "LAN lobby became a 2v2 room")

func set_squad_mode(mode: String, ai: int) -> void:
	if role != "host" or not mm.get("friends", false): return
	mm.mode = mode
	mm.ai = clampi(ai, 0, AIBrain.level_count() - 1)
	_push_squad()

func _friend_hello(id: int, h: Dictionary, pid: String) -> void:
	var seat := clampi(int(h.get("slot", 1)), 1, 3)
	if in_match:
		for other in squad.keys():
			if str(squad[other].pid) == pid:
				seat = int(squad[other].slot)
				squad.erase(other)
				squad[id] = {"slot": seat, "name": str(h.name), "ship": clampi(int(h.ship), 0, ShipDB.count() - 1), "hue": float(h.get("hue", 0.0)),
					"pid": pid, "sw": int(h.sw), "sh": int(h.sh), "cos": Cosmetics.sanitize(h.get("cos", {}))}
				_h_resume.rpc_id(id)
				_h_start.rpc_id(id, _team_cfg_for(seat))
				squad_event.emit("%s is back" % str(h.name))
				return
		_h_reject.rpc_id(id, "The battle has already started.")
		return
	var taken := {}
	for other in squad.keys():
		if other != id: taken[int(squad[other].slot)] = true
	if taken.has(seat):
		seat = -1
		for k in [1, 2, 3]:
			if not taken.has(k):
				seat = k
				break
		if seat < 0:
			_h_reject.rpc_id(id, "This room is full.")
			return
	squad[id] = {"slot": seat, "name": str(h.name), "ship": clampi(int(h.ship), 0, ShipDB.count() - 1), "hue": float(h.get("hue", 0.0)),
		"pid": pid, "sw": int(h.sw), "sh": int(h.sh), "cos": Cosmetics.sanitize(h.get("cos", {}))}
	Sfx.play("connect")
	squad_event.emit("%s joined" % str(h.name))
	_push_squad()

## the seat list everyone sees: [{name, ship} or {} for a bot seat]
func _push_squad() -> void:
	var seats := [{"name": str(Game.settings.name), "ship": int(Game.settings.ship)}, {}, {}, {}]
	for id in squad: seats[int(squad[id].slot)] = {"name": str(squad[id].name), "ship": int(squad[id].ship)}
	squad_info = {"mode": str(mm.get("mode", "team")), "ai": int(mm.get("ai", 1)), "code": room_code, "seats": seats, "match_id": str(mm.get("match_id", ""))}
	for id in squad: _h_squad.rpc_id(id, squad_info, int(squad[id].slot))
	squad_changed.emit(squad_info)

@rpc("authority", "call_remote", "reliable")
func _h_squad(info: Dictionary, my_slot: int) -> void:
	squad_info = info
	mm = {"mode": str(info.get("mode", "team")), "friends": true, "slot": my_slot, "code": room_code, "match_id": str(info.get("match_id", ""))}
	squad_changed.emit(info)

## host: START in the friends' room. Empty seats are flown by bots.
func start_squad() -> void:
	if role != "host" or not mm.get("friends", false) or in_match: return
	_start_team()

func _team_cfg_for(slot: int) -> Dictionary:
	var c := _team_cfg.duplicate(true)
	c.slot = slot
	c.team = 0 if slot < 2 else 1
	return c

func _start_team() -> void:
	var seats := []
	seats.resize(4)
	var me := get_viewport().get_visible_rect().size
	seats[0] = {"name": str(Game.settings.name), "ship": int(Game.settings.ship), "hue": Game.hue_for(int(Game.settings.ship)), "pid": Online.player_id(), "sw": int(me.x), "sh": int(me.y), "cos": Cosmetics.mine()}
	for id in squad: seats[int(squad[id].slot)] = squad[id]
	# friends' room: empty seats are bots (a random ship each; they use the host's screen size)
	var bots := []
	var brng := RandomNumberGenerator.new()
	brng.randomize()
	for i in 4:
		if seats[i] == null:
			bots.append(i)
			seats[i] = {"name": "CPU", "ship": brng.randi() % ShipDB.count(), "hue": 0.0, "pid": "", "sw": int(me.x), "sh": int(me.y), "cos": Cosmetics.defaults()}
	# shared half height: the shortest usable screen (each phone scales to its own width)
	# every phone shows the whole arena split in two: the shortest screen decides the height
	var hh := 1400.0
	for st in seats:
		hh = minf(hh, Calib.split_half_height(Vector2(float(st.sw), float(st.sh)), CONTROL_H))
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_team_cfg = {"mode": str(mm.get("mode", "team")), "arena": rng.randi() % ArenaDB.count(), "hh": hh, "seed": rng.randi() % 100000, "net": true, "online": true,
		"ranked": not mm.get("friends", false), "matchmade": not mm.get("friends", false), "match_id": str(mm.match_id),
		"bots": bots, "ai": int(mm.get("ai", 1)),
		"ships": seats.map(func(x): return int(x.ship)), "hues": seats.map(func(x): return float(x.hue)),
		"names": seats.map(func(x): return str(x.name)), "pids": seats.map(func(x): return str(x.pid)),
		"cos": seats.map(func(x): return x.get("cos", {}))}
	in_match = true
	ranked = {"id": str(mm.match_id), "stage": "playing", "team_battle": true}
	for id in squad: _h_start.rpc_id(id, _team_cfg_for(int(squad[id].slot)))
	Diag.event("net", "team battle %s starts" % str(mm.match_id))
	match_start.emit(_team_cfg_for(0))

## host: the team battle ended -> every phone reports to the online ladder (applied when 3 of 4 agree)
func report_team_result(match_id: String, winner: int) -> void:
	if role != "host" or not team_mode(): return
	for id in _squad_ids(): _h_team_result.rpc_id(id, match_id, winner)
	_report_team(match_id, winner, _team_cfg.get("pids", []))

@rpc("authority", "call_remote", "reliable")
func _h_team_result(match_id: String, winner: int) -> void:
	_report_team(match_id, winner, ranked_pids)

var ranked_pids: Array = []     # set by the match screen on clients (cfg.pids)

func _report_team(match_id: String, winner: int, pids: Array) -> void:
	if pids.size() != 4 or match_id in confirmed_ids: return
	confirmed_ids.append(match_id)
	var w := "a" if winner == 0 else ("b" if winner == 1 else "draw")
	var out: Dictionary = await Online.report_team_and_wait(match_id, [pids[0], pids[1]], [pids[2], pids[3]], w)
	if str(out.get("status", "")) == "applied":
		var info := {"before": int(out.before), "after": int(out.after), "delta": int(out.delta), "result": str(out.result),
			"rank_before": Rank.index_for(int(out.before)), "rank_after": Rank.index_for(int(out.after)), "online": true}
		rank_applied.emit(info)
	else:
		rank_unconfirmed.emit({"timeout": "not enough players confirmed", "error": "no connection to the server"}.get(str(out.get("status", "")), str(out.get("status", ""))))
