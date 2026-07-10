extends RefCounted
class_name DeckManager

static func create_deck() -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	for deck_index in range(1, 3):
		for suit in CardData.SUITS:
			for rank in CardData.RANKS:
				cards.append(CardData.make_card(deck_index, suit, rank))
	return cards

static func shuffled_deck() -> Array[Dictionary]:
	var cards := create_deck()
	cards.shuffle()
	return cards

static func cut_deck(cards: Array[Dictionary], cut_index: int) -> Dictionary:
	var safe_cut := clampi(cut_index, 1, cards.size() - 2)
	var cut_card := cards[safe_cut]
	var deck: Array[Dictionary] = []
	for index in range(safe_cut + 1, cards.size()):
		deck.append(cards[index])
	for index in range(0, safe_cut):
		deck.append(cards[index])
	return {"deck": deck, "cut_card": cut_card}

static func sort_by_suit(cards: Array[Dictionary]) -> Array[Dictionary]:
	var copy := cards.duplicate()
	var suit_order := {"spades": 0, "hearts": 1, "diamonds": 2, "clubs": 3}
	copy.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var suit_a := int(suit_order.get(String(a.get("suit", "")), 99))
		var suit_b := int(suit_order.get(String(b.get("suit", "")), 99))
		if suit_a != suit_b:
			return suit_a < suit_b
		return CardData.rank_value(a) > CardData.rank_value(b)
	)
	return copy

static func sort_by_rank(cards: Array[Dictionary]) -> Array[Dictionary]:
	var copy := cards.duplicate()
	copy.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var rank_a := CardData.rank_value(a)
		var rank_b := CardData.rank_value(b)
		if rank_a != rank_b:
			return rank_a > rank_b
		return String(a.get("suit", "")) < String(b.get("suit", ""))
	)
	return copy
