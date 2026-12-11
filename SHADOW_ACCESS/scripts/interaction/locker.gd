class_name Locker
extends Interactable
## A changing point: wardrobe or locker holding one outfit. Changing takes a moment
## and is suspicious if a watcher sees it.

@export var outfit_id := "waiter"
var busy := false


func setup(oid: String) -> void:
	outfit_id = oid
	interact_id = "locker_" + oid
	restricted = true
	radius = 1.7


func get_prompt() -> String:
	if GameState.outfit == outfit_id:
		return Loc.t("act_change_back")
	return Loc.t("act_change", [Loc.t(GameData.outfit(outfit_id).get("name_key", outfit_id))])


func get_detail() -> String:
	if GameState.outfit == outfit_id:
		return Loc.t(GameData.outfit("civilian").get("name_key", ""))
	var zones: Array = GameData.outfit(outfit_id).get("zones", [])
	var names: Array = []
	for z in zones:
		names.append(Loc.t("zone_" + str(z).to_lower()))
	return Loc.t("detail_access", [", ".join(names)])


func can_interact() -> bool:
	return enabled and not busy


func interact(player: Node) -> void:
	if busy:
		return
	busy = true
	announce_use()
	Sfx.play_at("locker", global_position + Vector3.UP, -2.0)
	var target := "civilian" if GameState.outfit == outfit_id else outfit_id
	if player and player.get("weapon"):
		player.weapon.holster()
	if player and player.has_method("play_change"):
		await player.play_change()
	Sfx.play_ui("cloth")
	GameState.set_outfit(target)
	if GameData.items.has("clothes_" + outfit_id):
		GameState.add_item("clothes_" + outfit_id)
	Events.toast(Loc.t("msg_outfit", [Loc.t(GameData.outfit(target).get("name_key", target))]), "outfit")
	busy = false
