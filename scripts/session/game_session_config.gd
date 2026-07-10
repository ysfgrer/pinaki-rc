extends RefCounted
class_name GameSessionConfig

var player_count: int = 4
var match_rounds: int = 11
var privacy: String = "PRIVATE"
var room_code: String = "PINAKI"
var practice_mode: bool = false
var current_round: int = 1

func mode_label() -> String:
	if player_count == 4:
		return "4 Players / Team Mode"
	return "%s Players" % player_count

func reset_rounds() -> void:
	current_round = 1
