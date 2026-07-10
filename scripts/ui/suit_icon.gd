extends Control
class_name SuitIcon

var suit_name: String = "spades"
var suit_color: Color = Color("#4a274f")

func setup(next_suit: String, next_color: Color) -> void:
	suit_name = next_suit
	suit_color = next_color
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var center: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.28
	match suit_name:
		"diamonds":
			draw_colored_polygon([
				center + Vector2(0, -r * 1.45),
				center + Vector2(r, 0),
				center + Vector2(0, r * 1.45),
				center + Vector2(-r, 0),
			], suit_color)
		"hearts":
			draw_circle(center + Vector2(-r * 0.45, -r * 0.35), r * 0.58, suit_color)
			draw_circle(center + Vector2(r * 0.45, -r * 0.35), r * 0.58, suit_color)
			draw_colored_polygon([
				center + Vector2(-r * 1.08, -r * 0.18),
				center + Vector2(r * 1.08, -r * 0.18),
				center + Vector2(0, r * 1.35),
			], suit_color)
		"clubs":
			draw_circle(center + Vector2(0, -r * 0.72), r * 0.55, suit_color)
			draw_circle(center + Vector2(-r * 0.62, 0), r * 0.55, suit_color)
			draw_circle(center + Vector2(r * 0.62, 0), r * 0.55, suit_color)
			draw_colored_polygon([
				center + Vector2(-r * 0.22, r * 0.22),
				center + Vector2(r * 0.22, r * 0.22),
				center + Vector2(r * 0.36, r * 1.16),
				center + Vector2(-r * 0.36, r * 1.16),
			], suit_color)
		_:
			draw_circle(center + Vector2(-r * 0.45, -r * 0.20), r * 0.58, suit_color)
			draw_circle(center + Vector2(r * 0.45, -r * 0.20), r * 0.58, suit_color)
			draw_colored_polygon([
				center + Vector2(-r * 1.0, -r * 0.05),
				center + Vector2(r * 1.0, -r * 0.05),
				center + Vector2(0, -r * 1.45),
			], suit_color)
			draw_colored_polygon([
				center + Vector2(-r * 0.20, r * 0.2),
				center + Vector2(r * 0.20, r * 0.2),
				center + Vector2(r * 0.38, r * 1.15),
				center + Vector2(-r * 0.38, r * 1.15),
			], suit_color)
