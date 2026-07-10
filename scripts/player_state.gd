extends RefCounted
class_name PlayerState

var id: String
var display_name: String
var seat: int
var team_id: String
var hand: Array[Dictionary] = []

func _init(next_id: String = "", next_name: String = "", next_seat: int = 0) -> void:
	id = next_id
	display_name = next_name
	seat = next_seat
	team_id = CardData.team_id_for_seat(seat)
	hand = []

func card_count() -> int:
	return hand.size()

func remove_card(card: Dictionary) -> bool:
	var index := hand.find(card)
	if index == -1:
		return false
	hand.remove_at(index)
	return true
