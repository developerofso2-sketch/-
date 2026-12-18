class_name RelayPeer
extends MultiplayerPeerExtension
## Online transport: a MultiplayerPeer that tunnels Godot's multiplayer packets through the STARLINK room relay
## (a WebSocket to the Cloudflare Worker). The host is peer 1; guest slot N is peer N+1 (2..4). Star topology:
## guests talk only to the host, so every existing RPC in Net works unchanged over the internet.
##
## Binary frames: host -> server [target peer, 0 = all] + packet; server -> host [sender peer] + packet;
## guest <-> server: the packet only. Text frames are control messages: hosting / connected / peer_joined{id} /
## peer_left{id} / code_taken / no_room / room_full / kicked.

signal control(t: String)

var ws := WebSocketPeer.new()
var role := "host"
var slot := 1                      # guest slot (1..3) -> peer id slot+1
var present := {}                  # peer ids currently connected on the other side(s)
var _status := MultiplayerPeer.CONNECTION_DISCONNECTED
var _incoming: Array = []          # [PackedByteArray, from_peer]
var _target := 0
var _mode := MultiplayerPeer.TRANSFER_MODE_RELIABLE
var _was_open := false
var dropped := 0                   # unreliable packets skipped because the connection was backed up
## When more than this is still waiting to leave the phone, unreliable packets (snapshots, inputs) are skipped:
## a newer one will follow. Queuing them would only add delay (the "suddenly 800 ms ping" effect on mobile data).
const BACKLOG_LIMIT := 12 * 1024
var last_error := ""

func start(url: String, p_role: String, p_slot := 1) -> Error:
	role = p_role
	slot = p_slot
	ws.inbound_buffer_size = 1 << 20
	ws.outbound_buffer_size = 1 << 20
	ws.max_queued_packets = 4096
	var err := ws.connect_to_url(url)
	if err != OK:
		last_error = "connect error %d" % err
		return err
	_status = MultiplayerPeer.CONNECTION_CONNECTING
	return OK

# ---------------------------------------------------------------- MultiplayerPeerExtension
func _get_unique_id() -> int:
	return 1 if role == "host" else slot + 1

func _is_server() -> bool:
	return role == "host"

func _get_connection_status() -> MultiplayerPeer.ConnectionStatus:
	return _status

func _get_max_packet_size() -> int:
	return 1 << 20

func _set_target_peer(peer: int) -> void:
	_target = peer

func _get_packet_peer() -> int:
	return _incoming[0][1] if not _incoming.is_empty() else 0

func _get_packet_channel() -> int:
	return 0

func _get_packet_mode() -> MultiplayerPeer.TransferMode:
	return MultiplayerPeer.TRANSFER_MODE_RELIABLE

func _get_available_packet_count() -> int:
	return _incoming.size()

func _get_packet_script() -> PackedByteArray:
	if _incoming.is_empty(): return PackedByteArray()
	var p: Array = _incoming.pop_front()
	return p[0]

func _put_packet_script(buffer: PackedByteArray) -> Error:
	if ws.get_ready_state() != WebSocketPeer.STATE_OPEN or present.is_empty():
		return ERR_UNAVAILABLE
	if _mode != MultiplayerPeer.TRANSFER_MODE_RELIABLE and ws.get_current_outbound_buffered_amount() > BACKLOG_LIMIT:
		dropped += 1
		return OK
	if role != "host":
		return ws.put_packet(buffer)
	# host: one frame per target ([target] + packet); 0 = everyone, negative = everyone except that peer
	var targets: Array = []
	if _target > 0: targets = [_target] if present.has(_target) else []
	elif _target == 0: targets = [0]
	else:
		for id in present:
			if id != -_target: targets.append(id)
	var err := OK
	for t in targets:
		var f := PackedByteArray([t])
		f.append_array(buffer)
		err = ws.put_packet(f)
	return err

func _is_server_relay_supported() -> bool:
	return false

func _is_refusing_new_connections() -> bool:
	return false

func _set_refuse_new_connections(_enable: bool) -> void:
	pass

func _get_transfer_channel() -> int:
	return 0

func _get_transfer_mode() -> MultiplayerPeer.TransferMode:
	return _mode

func _set_transfer_channel(_ch: int) -> void:
	pass

func _set_transfer_mode(m: MultiplayerPeer.TransferMode) -> void:
	_mode = m

func _disconnect_peer(p_peer: int, _force: bool) -> void:
	if role == "host" and p_peer >= 2 and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		ws.send_text("kick %d" % p_peer)

func _close() -> void:
	ws.close(1000, "bye")
	_end()

func _poll() -> void:
	ws.poll()
	var st := ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN: _was_open = true
	# read everything that arrived, also after the server closed the socket (it sends no_room / room_full first)
	while ws.get_available_packet_count() > 0:
		var pkt := ws.get_packet()
		if ws.was_string_packet():
			_on_control(pkt.get_string_from_utf8())
		elif role == "host":
			if pkt.size() >= 2 and present.has(int(pkt[0])):
				_incoming.append([pkt.slice(1), int(pkt[0])])
		elif present.has(1):
			_incoming.append([pkt, 1])
	if ws.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		if _status != MultiplayerPeer.CONNECTION_DISCONNECTED:
			if last_error == "":
				last_error = "closed %d %s" % [ws.get_close_code(), ws.get_close_reason()] if _was_open else "cannot reach the server"
			_end()

func _on_control(text: String) -> void:
	var d = JSON.parse_string(text)
	if typeof(d) != TYPE_DICTIONARY: return
	var t := str(d.get("t", ""))
	var id := int(d.get("id", 0))
	match t:
		"hosting":
			_status = MultiplayerPeer.CONNECTION_CONNECTED
		"connected":
			_status = MultiplayerPeer.CONNECTION_CONNECTED
			_add(1)
		"peer_joined":
			if id > 0: _add(id)
		"peer_left":
			if id > 0: _remove(id)
		"code_taken", "no_room", "room_full", "kicked":
			last_error = t
			ws.close(1000, t)
			_end()
	control.emit(t)

func _add(id: int) -> void:
	if present.has(id): return
	present[id] = true
	peer_connected.emit(id)

func _remove(id: int) -> void:
	# packets from a player who has left must not be delivered
	_incoming = _incoming.filter(func(p): return int(p[1]) != id)
	if present.erase(id):
		peer_disconnected.emit(id)

func _end() -> void:
	_incoming.clear()
	var was := _status
	_status = MultiplayerPeer.CONNECTION_DISCONNECTED
	for id in present.keys():
		present.erase(id)
		peer_disconnected.emit(id)
	if was != MultiplayerPeer.CONNECTION_DISCONNECTED:
		control.emit("closed")
