extends RefCounted
class_name MeldValidator

static func validate(cards: Array[Dictionary]) -> Dictionary:
	if cards.size() < 3:
		return {"valid": false, "reason": "A meld needs at least 3 cards."}

	var natural_cards: Array[Dictionary] = []
	for card in cards:
		if not CardData.is_pinaki(card):
			natural_cards.append(card)

	var joker_count := cards.size() - natural_cards.size()
	if natural_cards.is_empty():
		return {"valid": false, "reason": "A meld needs at least one suited card."}

	var suit := String(natural_cards[0].get("suit", ""))
	var values: Array[int] = []
	for card in natural_cards:
		if String(card.get("suit", "")) != suit:
			return {"valid": false, "reason": "All non-Pinaki cards must share one suit."}
		var value := CardData.rank_value(card)
		if values.has(value):
			return {"valid": false, "reason": "A sequence cannot repeat the same rank."}
		values.append(value)

	var ascending := _can_build_sequence(values, joker_count, 1)
	var descending := _can_build_sequence(values, joker_count, -1)
	if not bool(ascending.get("valid", false)) and not bool(descending.get("valid", false)):
		return {"valid": false, "reason": "Cards must form a sequence; Pinaki cards may fill gaps."}

	var chosen: Dictionary = descending if bool(descending.get("valid", false)) else ascending
	chosen["suit"] = suit
	chosen["valid"] = true
	return chosen

static func can_extend(meld_cards: Array[Dictionary], added_cards: Array[Dictionary]) -> Dictionary:
	var combined: Array[Dictionary] = meld_cards.duplicate()
	combined.append_array(added_cards)
	return validate(combined)

static func _can_build_sequence(values: Array[int], joker_count: int, direction: int) -> Dictionary:
	var sorted: Array[int] = values.duplicate()
	sorted.sort()
	if direction == -1:
		sorted.reverse()

	var needed_jokers: int = 0
	var assignments: Array[int] = []
	for index in range(sorted.size() - 1):
		var current: int = sorted[index]
		var next: int = sorted[index + 1]
		var gap: int = absi(next - current) - 1
		if gap < 0:
			return {"valid": false}
		needed_jokers += gap
		for offset in range(1, gap + 1):
			assignments.append(current + offset * direction)

	if needed_jokers > joker_count:
		return {"valid": false}

	var sequence: Array[int] = sorted.duplicate()
	for assignment in assignments:
		sequence.append(assignment)

	var extra_jokers: int = joker_count - needed_jokers
	while extra_jokers > 0:
		var low: int = sequence.min()
		var high: int = sequence.max()
		if direction == 1 and low > 3:
			sequence.append(low - 1)
			assignments.append(low - 1)
		elif direction == -1 and high < 14:
			sequence.append(high + 1)
			assignments.append(high + 1)
		elif direction == 1 and high < 14:
			sequence.append(high + 1)
			assignments.append(high + 1)
		elif direction == -1 and low > 3:
			sequence.append(low - 1)
			assignments.append(low - 1)
		else:
			return {"valid": false}
		extra_jokers -= 1

	sequence.sort()
	if direction == -1:
		sequence.reverse()

	return {
		"valid": true,
		"direction": "ascending" if direction == 1 else "descending",
		"sequence": sequence,
		"joker_assignments": assignments,
	}
