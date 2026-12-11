extends Node
## Global event bus. Systems talk through these signals instead of hard references.

signal item_added(item_id: String)
signal item_removed(item_id: String)
signal outfit_changed(outfit_id: String)
signal flag_set(flag: String)
signal zone_changed(zone_type: String, room_id: String)
signal objective_updated(obj_id: String, state: int)
signal message(text: String, kind: String)
signal alarm_raised(source: String)
signal alarm_cleared
signal player_caught(by_name: String)
signal mission_completed
signal settings_changed
signal language_changed
signal dialogue_requested(npc: Node, dialog_id: String)
signal document_read(title: String, body: String)
signal player_interacted(interact_id: String, seen: bool)
signal checkpoint_saved
signal npc_killed(npc_id: String)
signal hit_marker(killed: bool)


func toast(text: String, kind: String = "info") -> void:
	message.emit(text, kind)
