class_name Pickup
extends Interactable
## An item lying in the world (pass, key, document). Taking it adds it to the inventory.

@export var item_id := ""
var visual: Node3D
var sound := "pickup"


func setup(id: String, vis: Node3D, is_restricted: bool, snd: String = "pickup") -> void:
	item_id = id
	interact_id = "pickup_" + id
	restricted = is_restricted
	sound = snd
	radius = 1.6
	if vis:
		visual = vis
		add_child(vis)


func marker_offset() -> Vector3:
	return Vector3(0, 0.35, 0)


func get_prompt() -> String:
	return Loc.t("act_take", [Loc.t(GameData.item(item_id).get("name_key", item_id))])


func can_interact() -> bool:
	return enabled and not GameState.has_item(item_id)


func interact(_player: Node) -> void:
	if GameState.has_item(item_id):
		return
	GameState.add_item(item_id)
	Sfx.play_ui(sound)
	announce_use()
	Events.toast(Loc.t("msg_got_item", [Loc.t(GameData.item(item_id).get("name_key", item_id))]), "item")
	sync_from_state()


## Hide if the item is already carried (after loading a save).
func sync_from_state() -> void:
	var taken := GameState.has_item(item_id)
	enabled = not taken
	if visual:
		visual.visible = not taken
	set_marker_visible(not taken)
