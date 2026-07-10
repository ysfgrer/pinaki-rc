extends RefCounted
class_name HandLayout

static func card_transform(index: int, count: int, selected: bool) -> Transform3D:
	var spread: float = minf(3.18, float(count) * 0.17)
	var step: float = spread / float(maxi(1, count - 1))
	var x: float = -spread * 0.5 + float(index) * step
	var lift: float = 0.18 if selected else 0.0
	var curve: float = absf(x) * 0.08
	var fan_angle: float = x * 7.0
	var basis: Basis = Basis.from_euler(Vector3(deg_to_rad(-52.0), deg_to_rad(fan_angle), deg_to_rad(-x * 3.5)))
	return Transform3D(basis, Vector3(x, 0.68 + lift, -2.05 + curve))

static func meld_position(team_id: String, meld_index: int, card_index: int) -> Vector3:
	var base_x := -1.42 if team_id == "team_a" else 0.42
	var base_z := -0.74 + float(meld_index) * 0.22
	return Vector3(base_x + float(card_index) * 0.17, 0.28 + float(card_index) * 0.002, base_z)

static func opponent_hand_position(seat_angle: float, index: int) -> Vector3:
	var center := Vector3(sin(seat_angle) * 2.28, 0.31, cos(seat_angle) * 2.28)
	return center + Vector3((float(index) - 3.0) * 0.04, float(index) * 0.003, 0.0)
