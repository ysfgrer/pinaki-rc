extends Node
class_name CharacterAnimationController

var body_root: Node3D
var body: Node3D
var left_wing: Node3D
var right_wing: Node3D
var held_cards: Node3D
var tuft_root: Node3D
var active_tween: Tween
var idle_time: float = 0.0
var idle_enabled: bool = true
var base_body_root_position: Vector3
var base_body_position: Vector3
var base_left_wing_rotation: Vector3
var base_right_wing_rotation: Vector3
var base_cards_position: Vector3
var base_cards_rotation: Vector3

func setup(parts: Dictionary) -> void:
	body_root = parts.get("body_root") as Node3D
	body = parts.get("body") as Node3D
	left_wing = parts.get("left_wing") as Node3D
	right_wing = parts.get("right_wing") as Node3D
	held_cards = parts.get("held_cards") as Node3D
	tuft_root = parts.get("tuft_root") as Node3D
	if body_root != null:
		base_body_root_position = body_root.position
	if body != null:
		base_body_position = body.position
	if left_wing != null:
		base_left_wing_rotation = left_wing.rotation_degrees
	if right_wing != null:
		base_right_wing_rotation = right_wing.rotation_degrees
	if held_cards != null:
		base_cards_position = held_cards.position
		base_cards_rotation = held_cards.rotation_degrees
	play_animation("seated_idle", 0.0)

func _process(delta: float) -> void:
	if not idle_enabled or body_root == null:
		return
	idle_time += delta
	body_root.position.y = base_body_root_position.y + sin(idle_time * 2.3) * 0.012
	if tuft_root != null:
		tuft_root.rotation_degrees.z = sin(idle_time * 2.8) * 3.0

func play_animation(animation_name: String, duration: float = 0.18) -> void:
	idle_enabled = animation_name == "seated_idle"
	match animation_name:
		"look_at_cards", "holding_cards":
			_pose_cards(duration)
		"deal_cards", "draw_from_deck":
			_pose_deal(duration)
		"take_discard":
			_pose_take(duration)
		"discard", "discard_card":
			_pose_discard(duration)
		"open_meld":
			_pose_meld(duration)
		"extend_meld":
			_pose_extend(duration)
		"thinking":
			_pose_thinking(duration)
		"react_pinaki", "happy", "surprised", "celebrate":
			_pose_celebrate(duration)
		"win_pose", "victory", "win":
			_pose_win(duration)
		"defeat", "lose":
			_pose_lose(duration)
		_:
			_pose_idle(duration)

func _pose_idle(duration: float) -> void:
	_tween_parts(
		Vector3.ZERO,
		base_left_wing_rotation,
		base_right_wing_rotation,
		base_cards_position,
		base_cards_rotation,
		duration
	)

func _pose_cards(duration: float) -> void:
	_tween_parts(
		Vector3(-5.0, 0.0, 0.0),
		Vector3(0.0, -8.0, -22.0),
		Vector3(0.0, 8.0, 22.0),
		base_cards_position + Vector3(0.0, 0.03, -0.03),
		Vector3(-68.0, 0.0, 0.0),
		duration
	)

func _pose_deal(duration: float) -> void:
	_tween_parts(
		Vector3(-6.0, 0.0, -3.0),
		Vector3(-8.0, -18.0, -36.0),
		Vector3(-22.0, 20.0, 40.0),
		base_cards_position + Vector3(0.02, 0.02, -0.04),
		Vector3(-70.0, 0.0, -5.0),
		duration
	)

func _pose_take(duration: float) -> void:
	_tween_parts(
		Vector3(-5.0, 0.0, 4.0),
		Vector3(-22.0, -20.0, -42.0),
		Vector3(-8.0, 14.0, 24.0),
		base_cards_position + Vector3(-0.02, 0.02, -0.04),
		Vector3(-70.0, 0.0, 5.0),
		duration
	)

func _pose_discard(duration: float) -> void:
	_tween_parts(
		Vector3(-4.0, 4.0, -3.0),
		Vector3(4.0, -8.0, -16.0),
		Vector3(-22.0, 22.0, 40.0),
		base_cards_position + Vector3(0.035, 0.035, -0.06),
		Vector3(-72.0, 0.0, -9.0),
		duration
	)

func _pose_meld(duration: float) -> void:
	_tween_parts(
		Vector3(-8.0, 0.0, 0.0),
		Vector3(-18.0, -12.0, -38.0),
		Vector3(-18.0, 12.0, 38.0),
		base_cards_position + Vector3(0.0, 0.01, -0.075),
		Vector3(-76.0, 0.0, 0.0),
		duration
	)

func _pose_extend(duration: float) -> void:
	_tween_parts(
		Vector3(-6.0, 5.0, -2.0),
		Vector3(-8.0, -12.0, -24.0),
		Vector3(-22.0, 22.0, 40.0),
		base_cards_position + Vector3(0.035, 0.02, -0.06),
		Vector3(-72.0, 0.0, -8.0),
		duration
	)

func _pose_thinking(duration: float) -> void:
	_tween_parts(
		Vector3(-3.0, 0.0, 5.0),
		Vector3(2.0, -4.0, -12.0),
		Vector3(-10.0, 18.0, 28.0),
		base_cards_position + Vector3(0.0, 0.0, -0.02),
		Vector3(-68.0, 0.0, 0.0),
		duration
	)

func _pose_celebrate(duration: float) -> void:
	_tween_parts(
		Vector3(1.0, 0.0, 0.0),
		Vector3(-34.0, -18.0, -70.0),
		Vector3(-34.0, 18.0, 70.0),
		base_cards_position + Vector3(0.0, 0.05, -0.02),
		Vector3(-62.0, 0.0, 0.0),
		duration
	)

func _pose_win(duration: float) -> void:
	_tween_parts(
		Vector3(2.0, 0.0, 0.0),
		Vector3(-42.0, -18.0, -74.0),
		Vector3(-42.0, 18.0, 74.0),
		base_cards_position + Vector3(0.0, 0.08, -0.01),
		Vector3(-58.0, 0.0, 0.0),
		duration
	)

func _pose_lose(duration: float) -> void:
	_tween_parts(
		Vector3(10.0, 0.0, 0.0),
		Vector3(12.0, -6.0, -8.0),
		Vector3(12.0, 6.0, 8.0),
		base_cards_position + Vector3(0.0, -0.03, 0.02),
		Vector3(-64.0, 0.0, 0.0),
		duration
	)

func _tween_parts(body_rotation: Vector3, left_rotation: Vector3, right_rotation: Vector3, card_position: Vector3, card_rotation: Vector3, duration: float) -> void:
	if active_tween != null:
		active_tween.kill()
	active_tween = create_tween().set_parallel(true)
	_tween_node(body, body_rotation, base_body_position, body.scale if body != null else Vector3.ONE, duration)
	_tween_node(left_wing, left_rotation, left_wing.position if left_wing != null else Vector3.ZERO, left_wing.scale if left_wing != null else Vector3.ONE, duration)
	_tween_node(right_wing, right_rotation, right_wing.position if right_wing != null else Vector3.ZERO, right_wing.scale if right_wing != null else Vector3.ONE, duration)
	_tween_node(held_cards, card_rotation, card_position, held_cards.scale if held_cards != null else Vector3.ONE, duration)

func _tween_node(node: Node3D, target_rotation: Vector3, target_position: Vector3, target_scale: Vector3, duration: float) -> void:
	if node == null:
		return
	if duration <= 0.0:
		node.rotation_degrees = target_rotation
		node.position = target_position
		node.scale = target_scale
		return
	active_tween.tween_property(node, "rotation_degrees", target_rotation, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	active_tween.tween_property(node, "position", target_position, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	active_tween.tween_property(node, "scale", target_scale, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
