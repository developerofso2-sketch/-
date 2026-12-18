class_name ServerConfig
## Address of the STARLINK online server (Cloudflare Worker), deployed 2026-12-18.
## Tests override it with the environment variable STARLINK_SERVER (e.g. http://127.0.0.1:8787).
const URL := "https://starlink-online.starlink-9f3k.workers.dev"

static func http_base() -> String:
	var env := OS.get_environment("STARLINK_SERVER")
	var u := env if env != "" else str(Game.settings.get("online_server", "")) if str(Game.settings.get("online_server", "")) != "" else URL
	return u.trim_suffix("/")

static func ws_base() -> String:
	var b := http_base()
	if b.begins_with("https://"): return "wss://" + b.substr(8)
	if b.begins_with("http://"): return "ws://" + b.substr(7)
	return b
