class_name Keypad
extends Interactable
## Code lock next to a door. Works once the player knows the code (archive_code clue).

var door: Door
var code_item := "archive_code"


func setup(d: Door) -> void:
	door = d
	interact_id = "keypad_archive"
	restricted = true
	radius = 1.4


func marker_offset() -> Vector3:
	return Vector3(0, 0.15, 0)


func get_prompt() -> String:
	return Loc.t("act_keypad")


func get_detail() -> String:
	return Loc.t("detail_code_known") if GameState.has_item(code_item) else Loc.t("detail_code_unknown")


func can_interact() -> bool:
	return enabled and door != null and door.is_locked_for_player()


func interact(_player: Node) -> void:
	announce_use()
	for i in 4:
		Sfx.play_at("keypad", global_position, -6.0, 1.0 + i * 0.06)
	if GameState.has_item(code_item):
		door.unlock_with_code()
		GameState.set_flag("archive_unlocked")
		Events.toast(Loc.t("msg_code_ok"), "item")
	else:
		Sfx.play_at("door_locked", global_position, -4.0)
		Events.toast(Loc.t("msg_code_unknown"), "warn")
