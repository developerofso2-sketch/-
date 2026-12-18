extends Node
## Online ladder client: player identity (random id + secret kept on this phone), match reports, leaderboard.
## The server applies a ranked result only when both players report the same winner, once per match.

signal profile_changed(p: Dictionary)

const ALPHABET := "ABCDEFGHJKMNPQRSTUVWXYZ23456789"   # no 0/O, 1/I/L
var profile := {}           # last known {rating, wins, losses, draws, name}
var server_ok := -1         # -1 unknown, 0 down, 1 up

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_identity()

static func _hex(n: int) -> String:
	var b := Crypto.new().generate_random_bytes(n)
	return b.hex_encode()

func _ensure_identity() -> void:
	if str(Game.settings.get("online_id", "")) == "":
		Game.settings.online_id = _hex(16)
		Game.settings.online_secret = _hex(24)
		Game.save()

func player_id() -> String:
	_ensure_identity()
	return str(Game.settings.online_id)

static func new_code() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var s := ""
	for i in 5: s += ALPHABET[rng.randi() % ALPHABET.length()]
	return s

static func clean_code(s: String) -> String:
	var out := ""
	for ch in s.to_upper().strip_edges():
		if ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789": out += ch
	return out.substr(0, 6)

# ---------------------------------------------------------------- HTTP helpers (each call: its own HTTPRequest)
func _request(path: String, method := HTTPClient.METHOD_GET, body := {}) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = 8.0
	add_child(req)
	var headers := PackedStringArray(["content-type: application/json"])
	# automated tests set STARLINK_LADDER=test so their matches never reach the real online ladder
	if OS.get_environment("STARLINK_LADDER") == "test":
		headers.append("X-Starlink-Ladder: test")
	var err := req.request(ServerConfig.http_base() + path, headers, method, JSON.stringify(body) if method == HTTPClient.METHOD_POST else "")
	if err != OK:
		req.queue_free()
		return {"_error": "request failed %d" % err}
	var res: Array = await req.request_completed
	req.queue_free()
	var code: int = res[1]
	var text: String = (res[3] as PackedByteArray).get_string_from_utf8()
	var data = JSON.parse_string(text)
	if res[0] != HTTPRequest.RESULT_SUCCESS:
		Diag.record("WARN", "online", "http %s failed (result %d)" % [path, res[0]])
		return {"_error": "no connection"}
	if typeof(data) != TYPE_DICTIONARY:
		return {"_error": "bad answer %d" % code}
	if code >= 400:
		data["_error"] = str(data.get("error", "error %d" % code))
	return data

func check_server() -> bool:
	var r := await _request("/")
	server_ok = 1 if r.get("ok", false) else 0
	return server_ok == 1

func register() -> Dictionary:
	var r := await _request("/rank/register", HTTPClient.METHOD_POST, _auth())
	if r.has("player"): _set_profile(r.player)
	return r

func _auth() -> Dictionary:
	_ensure_identity()
	return {"id": Game.settings.online_id, "secret": Game.settings.online_secret, "name": str(Game.settings.name)}

func _set_profile(p: Dictionary) -> void:
	profile = p
	Game.settings.online_rating = int(p.get("rating", Rank.START))
	Game.save()
	profile_changed.emit(p)

func me() -> Dictionary:
	var r := await _request("/rank/player?id=" + player_id())
	if r.has("player"): _set_profile(r.player)
	return r

func top() -> Array:
	var r := await _request("/rank/top")
	return r.get("top", [])

## Reports a finished ranked online match and waits (up to ~25 s) until the other phone confirmed it.
## Returns {status: applied|disputed|expired|timeout|error, before, after, delta, result}
func report_and_wait(match_id: String, opp_id: String, winner_id: String) -> Dictionary:
	var body := _auth()
	body.match_id = match_id
	body.opp_id = opp_id
	body.winner = winner_id
	var r := await _request("/rank/report", HTTPClient.METHOD_POST, body)
	var tries := 0
	while not r.has("_error") and str(r.get("status", "")) == "waiting" and tries < 25:
		await get_tree().create_timer(1.0).timeout
		tries += 1
		r = await _request("/rank/match?id=%s&player=%s" % [match_id.uri_encode(), player_id()])
	if r.has("_error"):
		return {"status": "error", "detail": r._error}
	if str(r.get("status", "")) == "waiting":
		return {"status": "timeout"}
	if str(r.status) == "applied":
		Game.settings.online_rating = int(r.after)
		var hist: Array = Game.settings.get("online_history", [])
		hist.append({"id": match_id, "t": int(Time.get_unix_time_from_system()), "result": r.result, "delta": int(r.delta), "after": int(r.after)})
		if hist.size() > 60: hist = hist.slice(hist.size() - 60)
		Game.settings.online_history = hist
		Game.save()
	return r
