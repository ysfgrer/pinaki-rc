extends RefCounted
class_name CardData

const SUITS: Array[String] = ["spades", "hearts", "diamonds", "clubs"]
const RANKS: Array[String] = ["A", "K", "Q", "J", "10", "9", "8", "7", "6", "5", "4", "3", "2"]
const SUIT_SYMBOLS: Dictionary = {
	"spades": "♠",
	"hearts": "♥",
	"diamonds": "♦",
	"clubs": "♣",
}
const RANK_VALUES: Dictionary = {
	"A": 14,
	"K": 13,
	"Q": 12,
	"J": 11,
	"10": 10,
	"9": 9,
	"8": 8,
	"7": 7,
	"6": 6,
	"5": 5,
	"4": 4,
	"3": 3,
	"2": 2,
}

static func make_card(deck_index: int, suit: String, rank: String) -> Dictionary:
	return {
		"id": "%s-%s-%s" % [deck_index, suit, rank],
		"deck_index": deck_index,
		"suit": suit,
		"rank": rank,
	}

static func is_pinaki(card: Dictionary) -> bool:
	return String(card.get("rank", "")) == "2"

static func penalty(card: Dictionary) -> int:
	var rank := String(card.get("rank", ""))
	return 2 if rank == "A" or rank == "2" else 1

static func rank_value(card: Dictionary) -> int:
	return int(RANK_VALUES.get(String(card.get("rank", "")), 0))

static func label(card: Dictionary) -> String:
	var rank := String(card.get("rank", "?"))
	var suit := String(card.get("suit", "spades"))
	return "%s%s" % [rank, String(SUIT_SYMBOLS.get(suit, ""))]

static func team_id_for_seat(seat: int) -> String:
	return "team_a" if seat % 2 == 0 else "team_b"

static func is_red_suit(card: Dictionary) -> bool:
	var suit := String(card.get("suit", ""))
	return suit == "hearts" or suit == "diamonds"
