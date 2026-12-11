class_name ElevatorPanel
extends Interactable
## Call panel of the glass elevator. Riding needs a staff keycard or a staff outfit.
## The ride itself (fade, car movement, arrival) is run by the Game node.

var floor_index := 0
var lock_tag := "elevator"


func setup(f: int) -> void:
	floor_index = f
	interact_id = "elevator_%d" % f
	radius = 1.8


func marker_offset() -> Vector3:
	return Vector3(0, 1.3, 0)


func get_prompt() -> String:
	return Loc.t("act_elevator_up") if floor_index == 0 else Loc.t("act_elevator_down")


func get_detail() -> String:
	return "" if Access.can_open(lock_tag) else Access.key_hint(lock_tag)


func interact(_player: Node) -> void:
	if not Access.can_open(lock_tag):
		Sfx.play_at("door_locked", global_position + Vector3.UP, -4.0)
		Events.toast(Access.key_hint(lock_tag), "warn")
		return
	if GameState.world and GameState.world.has_method("ride_elevator"):
		GameState.world.ride_elevator(floor_index)
