extends RefCounted
class_name TurnManager

enum Phase { TURN_START, DRAW_ROUTE_ACTIVE, TAKE_ROUTE_ACTIVE, MELD_PHASE, DISCARD_REQUIRED, TURN_END, ROUND_FINISHING, ROUND_COMPLETE, COMPLETE }

var current_player_index: int = 0
var phase: Phase = Phase.TURN_START
var player_count: int = 0

func configure(next_player_count: int) -> void:
	player_count = next_player_count
	current_player_index = 0
	phase = Phase.TURN_START

func can_draw() -> bool:
	return phase == Phase.TURN_START

func can_take_discard() -> bool:
	return phase == Phase.TURN_START or phase == Phase.TAKE_ROUTE_ACTIVE

func can_use_cards() -> bool:
	return phase == Phase.DRAW_ROUTE_ACTIVE or phase == Phase.TAKE_ROUTE_ACTIVE or phase == Phase.MELD_PHASE or phase == Phase.DISCARD_REQUIRED

func is_round_closing() -> bool:
	return phase == Phase.ROUND_FINISHING or phase == Phase.ROUND_COMPLETE or phase == Phase.COMPLETE

func require_discard() -> void:
	phase = Phase.DISCARD_REQUIRED

func after_draw() -> void:
	phase = Phase.DRAW_ROUTE_ACTIVE

func after_take() -> void:
	phase = Phase.TAKE_ROUTE_ACTIVE

func enter_meld_phase() -> void:
	if phase == Phase.DRAW_ROUTE_ACTIVE or phase == Phase.TAKE_ROUTE_ACTIVE:
		phase = Phase.MELD_PHASE

func end_turn() -> void:
	phase = Phase.TURN_END

func next_turn() -> void:
	if player_count <= 0 or is_round_closing():
		return
	current_player_index = (current_player_index + 1) % player_count
	phase = Phase.TURN_START

func finish_round() -> void:
	phase = Phase.ROUND_FINISHING

func complete_round() -> void:
	phase = Phase.ROUND_COMPLETE

func phase_label() -> String:
	match phase:
		Phase.TURN_START:
			return "Turn Start"
		Phase.DRAW_ROUTE_ACTIVE:
			return "Draw Route"
		Phase.TAKE_ROUTE_ACTIVE:
			return "Take Route"
		Phase.MELD_PHASE:
			return "Meld"
		Phase.DISCARD_REQUIRED:
			return "Discard"
		Phase.TURN_END:
			return "Turn End"
		Phase.ROUND_FINISHING:
			return "Round Finishing"
		Phase.ROUND_COMPLETE:
			return "Round Complete"
		Phase.COMPLETE:
			return "Complete"
	return "Unknown"
