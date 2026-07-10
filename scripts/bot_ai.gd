extends RefCounted
class_name BotAI

const MAX_SUGGESTIONS: int = 5

static func find_suggestions(hand: Array[Dictionary], melds: Array[Dictionary], team_id: String, allow_jokers: bool = true, include_extensions: bool = true) -> Array[Dictionary]:
	var suggestions: Array[Dictionary] = []
	var seen: Dictionary = {}
	var max_size: int = mini(5, hand.size())
	for size in range(3, max_size + 1):
		var groups: Array[Array] = _combinations(hand, size)
		for raw_group in groups:
			var cards: Array[Dictionary] = _typed_cards(raw_group)
			if not allow_jokers and _has_pinaki(cards):
				continue
			var validation: Dictionary = MeldValidator.validate(cards)
			if bool(validation.get("valid", false)):
				var key: String = "meld:%s" % _card_key(cards)
				if not seen.has(key):
					seen[key] = true
					suggestions.append({
						"kind": "meld",
						"label": "Open Meld",
						"cards": cards,
						"target_index": -1,
						"score": _meld_score(cards),
						"meta": validation,
					})

	if include_extensions:
		for meld_index in range(melds.size()):
			var meld: Dictionary = melds[meld_index]
			if String(meld.get("team_id", "")) != team_id:
				continue
			var existing: Array[Dictionary] = []
			existing.assign(meld.get("cards", []))
			for size in range(1, mini(3, hand.size()) + 1):
				var extension_groups: Array[Array] = _combinations(hand, size)
				for raw_extension in extension_groups:
					var extension_cards: Array[Dictionary] = _typed_cards(raw_extension)
					if not allow_jokers and _has_pinaki(extension_cards):
						continue
					var validation: Dictionary = MeldValidator.can_extend(existing, extension_cards)
					if bool(validation.get("valid", false)):
						var key: String = "extend:%s:%s" % [meld_index, _card_key(extension_cards)]
						if not seen.has(key):
							seen[key] = true
							suggestions.append({
								"kind": "extend",
								"label": "Extend Team Meld",
								"cards": extension_cards,
								"target_index": meld_index,
								"score": _meld_score(extension_cards) + 4,
								"meta": validation,
							})

	suggestions.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	if not allow_jokers and not include_extensions:
		suggestions = _prefer_longest_non_overlapping(suggestions)
	if suggestions.size() > MAX_SUGGESTIONS:
		return suggestions.slice(0, MAX_SUGGESTIONS)
	return suggestions

static func _has_pinaki(cards: Array[Dictionary]) -> bool:
	for card in cards:
		if CardData.is_pinaki(card):
			return true
	return false

static func _prefer_longest_non_overlapping(suggestions: Array[Dictionary]) -> Array[Dictionary]:
	var filtered: Array[Dictionary] = []
	var used_ids: Dictionary = {}
	for suggestion in suggestions:
		var cards: Array[Dictionary] = []
		cards.assign(suggestion.get("cards", []))
		var overlaps: bool = false
		for card in cards:
			if used_ids.has(String(card.get("id", ""))):
				overlaps = true
				break
		if overlaps:
			continue
		filtered.append(suggestion)
		for card in cards:
			used_ids[String(card.get("id", ""))] = true
	return filtered

static func choose_discard_take_index(hand: Array[Dictionary], discard_pile: Array[Dictionary], melds: Array[Dictionary], team_id: String) -> int:
	var best_index: int = -1
	var best_score: int = 0
	for index in range(discard_pile.size()):
		var test_hand: Array[Dictionary] = hand.duplicate()
		for pile_index in range(index, discard_pile.size()):
			test_hand.append(discard_pile[pile_index])
		var suggestions: Array[Dictionary] = find_suggestions(test_hand, melds, team_id)
		var score: int = 0
		for suggestion in suggestions:
			score += int(suggestion.get("score", 0))
		score -= (discard_pile.size() - index - 1) * 2
		if score > best_score:
			best_score = score
			best_index = index
	return best_index

static func choose_discard(hand: Array[Dictionary], next_player_team_id: String, melds: Array[Dictionary]) -> int:
	var best_index: int = 0
	var best_score: int = 9999
	for index in range(hand.size()):
		var card: Dictionary = hand[index]
		var score: int = _card_utility(card, hand)
		if _extends_team(card, next_player_team_id, melds):
			score += 8
		if CardData.is_pinaki(card):
			score += 12
		if score < best_score:
			best_score = score
			best_index = index
	return best_index

static func _extends_team(card: Dictionary, next_player_team_id: String, melds: Array[Dictionary]) -> bool:
	for meld in melds:
		if String(meld.get("team_id", "")) != next_player_team_id:
			continue
		var existing: Array[Dictionary] = []
		existing.assign(meld.get("cards", []))
		var added: Array[Dictionary] = [card]
		if bool(MeldValidator.can_extend(existing, added).get("valid", false)):
			return true
	return false

static func _card_utility(card: Dictionary, hand: Array[Dictionary]) -> int:
	var utility: int = 0
	var suit: String = String(card.get("suit", ""))
	var value: int = CardData.rank_value(card)
	for other in hand:
		if String(other.get("id", "")) == String(card.get("id", "")):
			continue
		if String(other.get("suit", "")) != suit:
			continue
		var gap: int = absi(CardData.rank_value(other) - value)
		if gap == 1:
			utility += 5
		elif gap == 2:
			utility += 3
		elif gap == 3:
			utility += 1
	utility -= CardData.penalty(card)
	return utility

static func _meld_score(cards: Array[Dictionary]) -> int:
	var score: int = cards.size() * 5
	for card in cards:
		if CardData.is_pinaki(card):
			score += 2
	return score

static func _card_key(cards: Array[Dictionary]) -> String:
	var ids: Array[String] = []
	for card in cards:
		ids.append(String(card.get("id", "")))
	ids.sort()
	return ",".join(ids)

static func _typed_cards(raw_cards: Array) -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	for card in raw_cards:
		cards.append(card)
	return cards

static func _combinations(cards: Array[Dictionary], size: int) -> Array[Array]:
	var results: Array[Array] = []
	_collect_combinations(cards, size, 0, [], results)
	return results

static func _collect_combinations(cards: Array[Dictionary], size: int, start: int, current: Array, results: Array[Array]) -> void:
	if current.size() == size:
		results.append(current.duplicate())
		return
	var remaining: int = size - current.size()
	for index in range(start, cards.size() - remaining + 1):
		current.append(cards[index])
		_collect_combinations(cards, size, index + 1, current, results)
		current.pop_back()
