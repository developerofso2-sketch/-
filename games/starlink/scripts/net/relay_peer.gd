class_name RelayPeer
extends MultiplayerPeerExtension
## Online transport: a MultiplayerPeer that tunnels Godot's multiplayer packets through the STARLINK room relay
## (a WebSocket to the Cloudflare Worker). The host is peer 1, the guest is peer 2, so every existing RPC in
## Net (lobby, match, ranked handshake, reconnect) works unchanged over the internet.
##
## Frames: binary = [1 byte channel/mode] + Godot packet, forwarded by the server to the other player.
## Text = control from the server: hosting / connected / peer_joined / peer_left / code_taken / no_room /
## room_full / kicked.

signal control(t: String)

var ws := WebSocketPeer.new()
var role := "host"
var _status := MultiplayerPeer.CONNECTION_DISCONNECTED
var _incoming: Array = []          # [PackedByteArray, from_peer]
var _target := 0
var _other_present := false
var _was_open := false
var last_error := ""

func start(url: String, p_role: String) -> Error:
	role = p_role
	ws.inbound_buffer_size = 1 << 20
	ws.outbound_buffer_size = 1 << 20
	ws.max_queued_packets = 4096
	var err := ws.connect_to_url(url)
	if err != OK:
		last_error = "connect error %d" % err
		return err
	_status = MultiplayerPeer.CONNECTION_CONNECTING
	return OK

func _other_id() -> int:
	return 2 if role == "host" else 1

# ---------------------------------------------------------------- MultiplayerPeerExtension
func _get_unique_id() -> int:
	return 1 if role == "host" else 2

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
	if ws.get_ready_state() != WebSocketPeer.STATE_OPEN or not _other_present:
		return ERR_UNAVAILABLE
	return ws.put_packet(buffer)

func _is_server_relay_supported() -> bool:
	return false

func _is_refusing_new_connections() -> bool:
	return false

func _set_refuse_new_connections(_enable: bool) -> void:
	pass

func _get_transfer_channel() -> int:
	return 0

func _get_transfer_mode() -> MultiplayerPeer.TransferMode:
	return MultiplayerPeer.TRANSFER_MODE_RELIABLE

func _set_transfer_channel(_ch: int) -> void:
	pass

func _set_transfer_mode(_m: MultiplayerPeer.TransferMode) -> void:
	pass

func _disconnect_peer(p_peer: int, _force: bool) -> void:
	if role == "host" and p_peer == 2 and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		ws.send_text("kick")

func _close() -> void:
	ws.close(1000, "bye")
	_end()

func _poll() -> void:
	ws.poll()
	var st := ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN:
		_was_open = true
		while ws.get_available_packet_count() > 0:
			var pkt := ws.get_packet()
			if ws.was_string_packet():
				_on_control(pkt.get_string_from_utf8())
			elif _other_present:
				_incoming.append([pkt, _other_id()])
	elif st == WebSocketPeer.STATE_CLOSED:
		if _status != MultiplayerPeer.CONNECTION_DISCONNECTED:
			if last_error == "":
				last_error = "closed %d %s" % [ws.get_close_code(), ws.get_close_reason()] if _was_open else "cannot reach the server"
			_end()

func _on_control(text: String) -> void:
	var d = JSON.parse_string(text)
	if typeof(d) != TYPE_DICTIONARY: return
	var t := str(d.get("t", ""))
	match t:
		"hosting":
			_status = MultiplayerPeer.CONNECTION_CONNECTED
		"connected":
			_status = MultiplayerPeer.CONNECTION_CONNECTED
			_other_present = true
			peer_connected.emit(1)
		"peer_joined":
			if role == "host" and not _other_present:
				_other_present = true
				peer_connected.emit(2)
		"peer_left":
			_incoming.clear()          # packets from a player who has left must not be delivered
			if _other_present:
				_other_present = false
				peer_disconnected.emit(_other_id())
		"code_taken", "no_room", "room_full", "kicked":
			last_error = t
			ws.close(1000, t)
			_end()
	control.emit(t)

func _end() -> void:
	_incoming.clear()
	var was := _status
	_status = MultiplayerPeer.CONNECTION_DISCONNECTED
	if _other_present:
		_other_present = false
		peer_disconnected.emit(_other_id())
	if was != MultiplayerPeer.CONNECTION_DISCONNECTED:
		control.emit("closed")
