extends Control
## RANK page: current emblem, rank name, points, progress to the next rank, rating history graph,
## recent ranked matches, and the ladder of all 18 ranks.

var m: Node
var tab := "lan"


func setup(main: Node, data: Dictionary) -> void:
	m = main
	tab = str(data.get("tab", "lan"))

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pg := UIK.page("RANK", m.back)
	add_child(pg[0])
	var v0: VBoxContainer = pg[1]
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := UIK.vbox(16)
	UIK.expand(v)
	sc.add_child(v)
	v0.add_child(sc)
	var tabs := UIK.hbox(12)
	for pair in [["LAN", "lan"], ["ONLINE", "online"]]:
		var b := UIK.button(pair[0], func(): m.go("rank", {"tab": pair[1]}, false), 70)
		b.toggle_mode = true
		b.button_pressed = tab == pair[1]
		tabs.add_child(UIK.expand(b))
	v0.add_child(tabs)
	v0.move_child(tabs, 1)
	Game.rank_view_rating = int(Game.settings.get("online_rating", Rank.START)) if tab == "online" else Rank.rating(Game.settings)
	if tab == "online":
		_build_online(v)
		return
	var hero := Hero.new()
	hero.custom_minimum_size = Vector2(0, 430)
	v.add_child(hero)
	v.add_child(UIK.label("RATING HISTORY", 24, UIK.PINK, 0, true))
	var g := Graph.new()
	g.custom_minimum_size = Vector2(0, 200)
	v.add_child(UIK.panel(g))
	v.add_child(UIK.label("RECENT MATCHES", 24, UIK.PINK, 0, true))
	var hist: Array = Game.settings.get("rank_history", [])
	if hist.is_empty():
		v.add_child(UIK.label("No ranked matches yet", 22, UIK.DIM))
	for k in range(hist.size() - 1, maxi(-1, hist.size() - 11), -1):
		var h: Dictionary = hist[k]
		var row := UIK.hbox(12)
		var res: String = str(h.result)
		var rl := UIK.label({"win": "WIN", "loss": "LOSS", "draw": "DRAW"}.get(res, res), 22, UIK.GREEN if res == "win" else (UIK.PINK if res == "loss" else UIK.DIM), 0, true)
		rl.custom_minimum_size = Vector2(130, 0)
		row.add_child(rl)
		var ol := UIK.label(Loc.t("vs %s · %s") % [str(h.get("opp", "?")), Loc.ship_name(ShipDB.get_ship(int(h.get("opp_ship", 0))))], 20, Color.WHITE)
		ol.autowrap_mode = TextServer.AUTOWRAP_OFF
		ol.clip_text = true
		row.add_child(UIK.expand(ol))
		var dl := UIK.label("%+d  →  %d" % [int(h.delta), int(h.after)], 22, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		dl.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(dl)
		v.add_child(UIK.panel(row))
	v.add_child(UIK.label("ALL RANKS", 24, UIK.PINK, 0, true))
	var ladder := Ladder.new()
	ladder.custom_minimum_size = Vector2(0, 5 * 165)
	v.add_child(ladder)
	v.add_child(UIK.label("Ranked matches: two phones, DUEL mode. Win +25, loss −15, draw 0.", 20, UIK.DIM))
	v.add_child(UIK.label("Ratings are stored on each phone. Without a server they cannot be fully protected against tampering.", 18, Color(1, 1, 1, 0.4)))

func _build_online(v: VBoxContainer) -> void:
	var hero := Hero.new()
	hero.custom_minimum_size = Vector2(0, 430)
	v.add_child(hero)
	var info := UIK.label("Loading…", 22, UIK.DIM)
	v.add_child(info)
	v.add_child(UIK.label("TOP 50", 26, UIK.PINK, 0, true))
	var list := UIK.vbox(8)
	v.add_child(list)
	v.add_child(UIK.label("Online rating is kept on the STARLINK server. A match counts only when both phones report the same result.", 18, Color(1, 1, 1, 0.45)))
	var me: Dictionary = await Online.me()
	if not is_inside_tree(): return
	if me.has("player"):
		Game.rank_view_rating = int(me.player.rating)
		info.text = "%s  ·  %s %d  ·  %s %d" % [str(me.player.name), Loc.t("Wins"), int(me.player.wins), Loc.t("Losses"), int(me.player.losses)]
	elif str(me.get("_error", "")) == "unknown player":
		info.text = Loc.t("No ranked matches yet")
	else:
		info.text = Loc.t("Server unreachable — check the internet connection")
	var top: Array = await Online.top()
	if not is_inside_tree(): return
	var my_id := Online.player_id()
	for i in top.size():
		var p: Dictionary = top[i]
		var row := UIK.hbox(10)
		var pos := UIK.label("%d" % (i + 1), 24, UIK.GOLD, 0, true)
		pos.custom_minimum_size = Vector2(52, 0)
		row.add_child(pos)
		var em := EmblemDot.new()
		em.rank = Rank.index_for(int(p.rating))
		em.custom_minimum_size = Vector2(48, 48)
		row.add_child(em)
		var nl := UIK.label(str(p.name), 24, UIK.CYAN if str(p.id) == my_id else Color.WHITE, 0, true)
		nl.autowrap_mode = TextServer.AUTOWRAP_OFF
		nl.clip_text = true
		row.add_child(UIK.expand(nl))
		var rl := UIK.label("%d RP" % int(p.rating), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
		rl.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(rl)
		list.add_child(UIK.panel(row))
	UIK.fix_scroll(self)

class EmblemDot extends Control:
	var rank := 0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS
	func _draw() -> void:
		Emblem.draw(self, size / 2.0, minf(size.x, size.y) * 0.42, rank, 0.0)

class Hero extends Control:
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var r: int = Game.rank_view_rating if Game.rank_view_rating >= 0 else Rank.rating(Game.settings)
		var i := Rank.index_for(r)
		var c := Vector2(size.x / 2.0, 150)
		Emblem.draw(self, c, 115.0, i, t)
		var f: Font = UIK.heavy_font
		var name := Loc.rank_name(i).to_upper()
		var w := f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
		draw_string(f, Vector2((size.x - w) / 2.0, 318), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color.WHITE)
		var pts := "%d RP" % r
		w = f.get_string_size(pts, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		draw_string(f, Vector2((size.x - w) / 2.0, 356), pts, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UIK.CYAN)
		var pr := Rank.progress(r)
		var bx := 40.0
		var bw := size.x - 80.0
		draw_rect(Rect2(bx, 376, bw, 16), Color(1, 1, 1, 0.12))
		draw_rect(Rect2(bx, 376, bw * float(pr[2]), 16), Color("#3ee6ff"))
		var s := Loc.t("to") + " %s: %d RP" % [Loc.rank_name(i + 1), int(pr[1]) - r] if int(pr[1]) > 0 else "MAX"
		draw_string(UIK.body_font, Vector2(bx, 420), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UIK.DIM)

class Graph extends Control:
	func _draw() -> void:
		var hist: Array = Game.settings.get("rank_history", [])
		var vals: Array = [Rank.START]
		for h in hist.slice(maxi(0, hist.size() - 30)): vals.append(int(h.after))
		var lo := 1e9; var hi := -1e9
		for x in vals:
			lo = minf(lo, x); hi = maxf(hi, x)
		if hi - lo < 50: hi = lo + 50
		var pad := 18.0
		var pts := PackedVector2Array()
		for k in vals.size():
			var px := pad + (size.x - pad * 2) * (float(k) / maxf(1.0, vals.size() - 1))
			var py := size.y - pad - (size.y - pad * 2) * ((float(vals[k]) - lo) / (hi - lo))
			pts.append(Vector2(px, py))
		# rank boundaries inside the visible range
		for ti in Rank.TIERS.size():
			var tier: Array = Rank.TIERS[ti]
			var tv: int = tier[1]
			if tv > lo and tv < hi:
				var y := size.y - pad - (size.y - pad * 2) * ((tv - lo) / (hi - lo))
				draw_line(Vector2(pad, y), Vector2(size.x - pad, y), Color(1, 1, 1, 0.08), 1.0)
				draw_string(UIK.body_font, Vector2(size.x - 130, y - 4), Loc.rank_name(ti), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.3))
		if pts.size() >= 2:
			draw_polyline(pts, Color("#3ee6ff"), 3.0)
		for p in pts: draw_circle(p, 4.0, UIK.PINK)

class Ladder extends Control:
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var cur := Rank.index_for(Game.rank_view_rating if Game.rank_view_rating >= 0 else Rank.rating(Game.settings))
		var cur_fam := cur / 3
		var cols := 3
		var cw := size.x / cols
		var f: Font = UIK.body_font
		for fi in Rank.FAMILIES.size():
			var i := fi * 3 + (cur % 3 if fi == cur_fam else 0)
			var c := Vector2(cw * (fi % cols) + cw / 2.0, 62.0 + 165.0 * (fi / cols))
			if fi == cur_fam: draw_circle(c, 64.0, Color(UIK.PINK, 0.18))
			Emblem.draw(self, c, 46.0, i, t)
			var n: String = Loc.t(Rank.FAMILY_NAMES[fi]).to_upper()
			var fs := 18
			while fs > 12 and f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > cw - 8: fs -= 1
			var w := f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(f, Vector2(c.x - w / 2.0, c.y + 74), n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Rank.color(fi * 3) if fi <= cur_fam else Color(1, 1, 1, 0.45))
			var th := "%d+" % int(Rank.TIERS[fi * 3][1])
			w = f.get_string_size(th, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			draw_string(f, Vector2(c.x - w / 2.0, c.y + 94), th, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UIK.DIM)
