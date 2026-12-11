class_name InfoBoard
extends Interactable
## Event schedule stand in the lobby. Reading it gives the schedule clue and tells
## when the next speech starts (live, from the speaker's routine).


func setup() -> void:
	interact_id = "info_board"
	title_key = "act_read_board"
	radius = 1.9


func marker_offset() -> Vector3:
	return Vector3(0, 1.9, 0)


func interact(_player: Node) -> void:
	announce_use(false)
	Sfx.play_ui("paper")
	if not GameState.has_item("schedule"):
		GameState.add_item("schedule")
	GameState.set_flag("read_schedule")
	var eta := ""
	if GameState.world and GameState.world.has_method("speech_eta"):
		var s: float = GameState.world.speech_eta()
		eta = Loc.t("board_speech_now") if s <= 0.0 else Loc.t("board_speech_in", ["%d:%02d" % [int(s) / 60, int(s) % 60]])
	Events.document_read.emit(Loc.t("read_board_title"), Loc.t("read_schedule") + "\n\n" + eta)
