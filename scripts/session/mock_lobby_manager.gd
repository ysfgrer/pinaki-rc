extends RefCounted
class_name MockLobbyManager

var players: Array[Dictionary] = []

func setup_host() -> void:
	players = [
		{"name": "You", "host": true, "ready": true, "color": Color("#f7c6d7")},
	]

func fill_to_count(count: int) -> void:
	while players.size() < count:
		add_mock_player()

func add_mock_player() -> void:
	if players.size() >= 4:
		return
	var index := players.size() + 1
	var colors: Array[Color] = [Color("#f7c6d7"), Color("#bfd8f7"), Color("#c9e7c5"), Color("#ffe7a3")]
	players.append({
		"name": "Player_%s" % index,
		"host": false,
		"ready": true,
		"color": colors[(index - 1) % colors.size()],
	})

func remove_mock_player() -> void:
	if players.size() > 1:
		players.pop_back()

func toggle_ready(index: int) -> void:
	if index >= 0 and index < players.size():
		players[index]["ready"] = not bool(players[index].get("ready", false))

func is_match_ready(required_count: int) -> bool:
	if players.size() < required_count:
		return false
	for player in players:
		if not bool(player.get("ready", false)):
			return false
	return true
