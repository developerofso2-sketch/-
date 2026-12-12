class_name Access
extends RefCounted
## Access rules: which zone types an outfit (plus carried items) allows, and which lock tags
## the player can open. Data comes from data/outfits/outfits.json and data/items/items.json.

const ZONE_TYPES := ["PUBLIC", "EVENT", "SERVICE", "TECH", "OFFICE", "SECURE"]


static func allowed_zones(outfit_id: String, items: Array) -> Array:
	var zones: Array = GameData.outfit(outfit_id).get("zones", ["PUBLIC"]).duplicate()
	for it in items:
		for z in GameData.item(str(it)).get("grants_zones", []):
			if not zones.has(z):
				zones.append(z)
	return zones


static func zone_allowed(outfit_id: String, items: Array, zone_type: String) -> bool:
	if zone_type == "" or zone_type == "PUBLIC":
		return true
	return allowed_zones(outfit_id, items).has(zone_type)


static func can_open(lock_tag: String, outfit_id: String = "", items: Array = []) -> bool:
	if lock_tag == "":
		return true
	var o := outfit_id if outfit_id != "" else GameState.outfit
	var its := items if not items.is_empty() else GameState.items
	if GameData.outfit(o).get("opens", []).has(lock_tag):
		return true
	for it in its:
		if GameData.item(str(it)).get("opens", []).has(lock_tag):
			return true
	return false


## Which outfit/item lets the player through `lock_tag` (for hint text).
static func key_hint(lock_tag: String) -> String:
	match lock_tag:
		"tech":
			return Loc.t("hint_need_tech")
		"elevator":
			return Loc.t("hint_need_elevator")
		"archive":
			return Loc.t("hint_need_archive")
		"suite701":
			return Loc.t("hint_need_suite")
		"guest_room":
			return Loc.t("hint_guest_room")
		"office_lift":
			return Loc.t("hint_need_office_lift")
		"exec":
			return Loc.t("hint_need_exec")
		"boss_office", "cash":
			return Loc.t("hint_need_lotus_key")
		"staff":
			return Loc.t("hint_need_staff")
	return Loc.t("hint_locked")
