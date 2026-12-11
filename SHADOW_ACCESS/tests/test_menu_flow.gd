extends Node
## Regression test for the "endless loading" bug: presses the real "New game" button in the
## main menu and checks that the loading screen goes away, the game scene runs, the intro is
## interactive and the flow survives Menu -> Game -> Menu -> Game.
## godot --headless --path . --fixed-fps 60 res://tests/test_menu_flow.tscn

var passed := 0
var failed := 0
var main: Node


func check(c: bool, label: String) -> void:
	if c:
		passed += 1
		print("  ok   ", label)
	else:
		failed += 1
		print("  FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	_run()


func _find_button(root: Node, text: String) -> Button:
	for c in root.find_children("*", "Button", true, false):
		var b: Button = c
		if b.text.strip_edges().to_lower() == text.to_lower() and b.is_visible_in_tree():
			return b
	return null


func _loading_visible() -> bool:
	return main.get("loading") != null and is_instance_valid(main.loading) and main.loading.is_visible_in_tree()


func _run() -> void:
	SaveSystem.delete()
	main = load("res://scenes/main/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await frames(10)
	for round_i in 2:
		print("-- round %d" % (round_i + 1))
		var b := _find_button(main.ui, Loc.t("menu_new"))
		check(b != null, "New game button found")
		if b == null:
			break
		b.pressed.emit()
		var t := 0
		while _loading_visible() and t < 60 * 20:
			await frames(1)
			t += 1
		check(not _loading_visible(), "loading screen closed (%d frames)" % t)
		check(GameState.world != null and is_instance_valid(GameState.world), "game scene running")
		var g: Game = GameState.world
		if g == null:
			break
		check(g.player != null and g.player.is_inside_tree(), "player spawned")
		check(g.overlays.is_open(), "intro brief shown")
		var start := _find_button(g.overlays, Loc.t("intro_start"))
		check(start != null, "intro start button reachable")
		if start:
			start.pressed.emit()
		await frames(30)
		check(not get_tree().paused, "game unpaused after the intro")
		var p0: Vector3 = g.player.global_position
		g.player.input_dir = Vector2(0, 1)
		await frames(60)
		g.player.input_dir = Vector2.ZERO
		check(g.player.global_position.distance_to(p0) > 0.5, "player can move after loading")
		g.quit_to_menu()
		await frames(20)
		check(GameState.world == null or not is_instance_valid(GameState.world), "back in the menu")
	# continue button
	var c := _find_button(main.ui, Loc.t("menu_continue"))
	check(c != null, "Continue appears after a saved run")
	if c:
		c.pressed.emit()
		var t2 := 0
		while _loading_visible() and t2 < 1200:
			await frames(1)
			t2 += 1
		check(not _loading_visible() and GameState.world != null, "Continue loads the game")
	SaveSystem.delete()
	print("== Menu flow: %d passed, %d failed ==" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
