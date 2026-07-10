extends Node
class_name CharacterExpressionController

var left_eye: Node3D
var right_eye: Node3D
var left_eyelid: Node3D
var right_eyelid: Node3D
var beak: Node3D
var cheek_left: Node3D
var cheek_right: Node3D

var default_left_eye_position: Vector3
var default_right_eye_position: Vector3
var default_beak_scale: Vector3 = Vector3.ONE

func setup(parts: Dictionary) -> void:
	left_eye = parts.get("left_eye") as Node3D
	right_eye = parts.get("right_eye") as Node3D
	left_eyelid = parts.get("left_eyelid") as Node3D
	right_eyelid = parts.get("right_eyelid") as Node3D
	beak = parts.get("beak") as Node3D
	cheek_left = parts.get("cheek_left") as Node3D
	cheek_right = parts.get("cheek_right") as Node3D
	if left_eye != null:
		default_left_eye_position = left_eye.position
	if right_eye != null:
		default_right_eye_position = right_eye.position
	if beak != null:
		default_beak_scale = beak.scale
	apply_expression("neutral")

func apply_expression(expression_name: String) -> void:
	_reset_expression()
	match expression_name:
		"happy":
			_set_eye_scale(Vector3(1.12, 0.9, 1.0))
			_set_beak_scale(Vector3(1.12, 1.08, 1.08))
		"excited":
			_set_eye_scale(Vector3(1.22, 1.18, 1.0))
			_set_beak_scale(Vector3(1.25, 1.16, 1.14))
			_set_cheek_scale(Vector3(1.18, 1.18, 1.0))
		"thinking":
			_set_eye_scale(Vector3(0.92, 0.58, 1.0))
			_set_eyelids_visible(true)
			_set_beak_scale(Vector3(0.92, 0.92, 1.0))
		"surprised":
			_set_eye_scale(Vector3(1.34, 1.34, 1.0))
			_set_beak_scale(Vector3(1.32, 1.28, 1.16))
		"win":
			_set_eye_scale(Vector3(1.18, 1.12, 1.0))
			_set_beak_scale(Vector3(1.36, 1.22, 1.16))
			_set_cheek_scale(Vector3(1.26, 1.26, 1.0))
		_:
			pass

func _reset_expression() -> void:
	_set_eyelids_visible(false)
	_set_eye_scale(Vector3.ONE)
	_set_beak_scale(default_beak_scale)
	_set_cheek_scale(Vector3.ONE)
	if left_eye != null:
		left_eye.position = default_left_eye_position
	if right_eye != null:
		right_eye.position = default_right_eye_position

func _set_eye_scale(target_scale: Vector3) -> void:
	if left_eye != null:
		left_eye.scale = target_scale
	if right_eye != null:
		right_eye.scale = target_scale

func _set_beak_scale(target_scale: Vector3) -> void:
	if beak != null:
		beak.scale = target_scale

func _set_cheek_scale(target_scale: Vector3) -> void:
	if cheek_left != null:
		cheek_left.scale = target_scale
	if cheek_right != null:
		cheek_right.scale = target_scale

func _set_eyelids_visible(is_visible: bool) -> void:
	if left_eyelid != null:
		left_eyelid.visible = is_visible
	if right_eyelid != null:
		right_eyelid.visible = is_visible
