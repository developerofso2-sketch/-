class_name Terminal
extends Interactable
## Computer terminal. kind "confirm" verifies the stolen report against the database
## (needs the document); kind "email" reveals the archive code; kind "cctv" shows guard routes.

@export var kind := "confirm"
var used := false


func setup(k: String) -> void:
	kind = k
	interact_id = "terminal_" + k
	restricted = true
	radius = 1.6


func marker_offset() -> Vector3:
	return Vector3(0, 1.25, 0)


func get_prompt() -> String:
	match kind:
		"confirm":
			return Loc.t("act_terminal_confirm")
		"email":
			return Loc.t("act_terminal_email")
		"cctv":
			return Loc.t("act_terminal_cctv")
		"keycard":
			return Loc.t("act_terminal_keycard")
		"copy":
			return Loc.t("act_terminal_copy")
	return Loc.t("act_use")


func get_detail() -> String:
	if kind == "confirm" and not GameState.has_item("document"):
		return Loc.t("detail_need_document")
	if kind == "keycard" and GameState.outfit != "technician":
		return Loc.t("detail_need_technician")
	return ""


func can_interact() -> bool:
	if not enabled:
		return false
	if kind == "confirm":
		return not GameState.has_flag("info_confirmed")
	if kind == "email":
		return not GameState.has_item("archive_code")
	if kind == "keycard":
		return not GameState.has_item("suite_key")
	if kind == "copy":
		return not GameState.has_flag("registry_copied")
	return true


func interact(_player: Node) -> void:
	announce_use()
	Sfx.play_at("typing", global_position + Vector3.UP, -3.0)
	match kind:
		"confirm":
			if not GameState.has_item("document"):
				Events.toast(Loc.t("msg_need_document"), "warn")
				return
			GameState.set_flag("info_confirmed")
			GameState.set_flag("confirmed_by_terminal")
			Events.document_read.emit(Loc.t("read_confirm_title"), Loc.t("read_confirm_body"))
		"email":
			GameState.add_item("archive_code")
			Events.document_read.emit(Loc.t("read_email_title"), Loc.t("read_email_body"))
		"cctv":
			GameState.set_flag("saw_cctv")
			var mid := GameState.mission_id
			var body_key := "read_cctv_body" if mid == "closed_reception" else "read_cctv_body_%s" % mid
			Events.document_read.emit(Loc.t("read_cctv_title"), Loc.t(body_key))
		"keycard":
			if GameState.outfit != "technician":
				Sfx.play_at("door_locked", global_position + Vector3.UP, -4.0)
				Events.toast(Loc.t("detail_need_technician"), "warn")
				return
			GameState.add_item("suite_key")
			Events.toast(Loc.t("msg_got_item", [Loc.t("item_suite_key")]), "item")
		"copy":
			GameState.set_flag("registry_copied")
			GameState.add_item("registry_copy")
			Events.document_read.emit(Loc.t("read_copy_title"), Loc.t("read_registry_copy"))
