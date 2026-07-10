extends Node3D
class_name CharacterController

const EXPRESSION_CONTROLLER_SCRIPT: GDScript = preload("res://scripts/characters/character_expression_controller.gd")
const ANIMATION_CONTROLLER_SCRIPT: GDScript = preload("res://scripts/characters/character_animation_controller.gd")

@export var display_name: String = "Pinaki"
@export var character_id: String = "pinaki"
@export var auto_build_on_ready: bool = true

var profile: Resource
var expression_controller: CharacterExpressionController
var animation_controller: CharacterAnimationController
var parts: Dictionary = {}
var body_material: StandardMaterial3D
var secondary_body_material: StandardMaterial3D
var accent_material: StandardMaterial3D
var cheek_material: StandardMaterial3D
var eye_material: StandardMaterial3D
var card_material: StandardMaterial3D
var card_accent_material: StandardMaterial3D
var visual_root: Node3D
var built: bool = false

func _ready() -> void:
	if auto_build_on_ready and not built:
		setup_from_profile(_default_profile())

func setup_from_profile(profile_data: Resource) -> void:
	profile = profile_data
	display_name = String(profile.get("display_name"))
	character_id = String(profile.get("character_id"))
	_build_character_visual()
	_setup_controllers()
	set_expression("neutral")
	play_animation("seated_idle")

func play_animation(animation_name: String) -> void:
	if not built:
		setup_from_profile(_default_profile())
	match animation_name:
		"look_at_cards", "holding_cards", "thinking":
			set_expression("thinking")
		"draw_from_deck", "deal_cards", "take_discard", "discard", "open_meld", "extend_meld":
			set_expression("excited")
		"react_pinaki", "surprised":
			set_expression("surprised")
		"celebrate", "happy":
			set_expression("happy")
		"win_pose", "victory", "win":
			set_expression("win")
		"defeat", "lose":
			set_expression("thinking")
		_:
			set_expression("neutral")
	if animation_controller != null:
		animation_controller.play_animation(animation_name)

func set_expression(expression_name: String) -> void:
	if expression_controller != null:
		expression_controller.apply_expression(expression_name)

func set_local_pov_hidden(is_hidden: bool) -> void:
	visible = not is_hidden

func _build_character_visual() -> void:
	var existing_visual := get_node_or_null("CharacterVisualRoot")
	if existing_visual != null:
		existing_visual.free()
	parts.clear()
	visual_root = Node3D.new()
	visual_root.name = "CharacterVisualRoot"
	visual_root.position = Vector3(0.0, 0.0, -0.04)
	add_child(visual_root)

	body_material = _make_material(profile.get("body_color") as Color, Color.BLACK, 0.0)
	secondary_body_material = _make_material(profile.get("secondary_body_color") as Color, Color.BLACK, 0.0)
	accent_material = _make_material(profile.get("accent_color") as Color, Color.BLACK, 0.0)
	cheek_material = _make_material(profile.get("cheek_color") as Color, Color.BLACK, 0.0)
	eye_material = _make_material(profile.get("eye_color") as Color, Color.BLACK, 0.0)
	card_material = _make_material(profile.get("card_color") as Color, profile.get("card_accent_color") as Color, 0.025)
	card_accent_material = _make_material(profile.get("card_accent_color") as Color, profile.get("card_accent_color") as Color, 0.04)

	var id := character_id.to_lower()
	var body_root := Node3D.new()
	body_root.name = "%sRig" % display_name
	body_root.position = Vector3(0.0, 0.0, -0.04)
	visual_root.add_child(body_root)
	parts["body_root"] = body_root

	var body_mesh := SphereMesh.new()
	body_mesh.radius = 0.36
	body_mesh.height = 0.72
	body_mesh.radial_segments = 18
	body_mesh.rings = 9
	var body := _mesh(body_root, "%sBody" % display_name, body_mesh, body_material, _body_position(id), Vector3.ZERO, _body_scale(id))
	parts["body"] = body

	_add_belly_or_outfit(body_root, id)
	_add_head_accessory(body_root, id)
	_add_side_limbs(body_root, id)
	_add_feet(body_root, id)
	_add_face(body_root, id)
	_add_held_card_fan(body_root, id)
	built = true

func _add_belly_or_outfit(parent: Node3D, id: String) -> void:
	if id == "bruno":
		var vest_mesh := BoxMesh.new()
		vest_mesh.size = Vector3(0.42, 0.34, 0.035)
		_mesh(parent, "BrunoVest", vest_mesh, secondary_body_material, Vector3(0.0, 0.57, -0.385), Vector3(-3.0, 0.0, 0.0), Vector3.ONE)
		for side in [-1, 1]:
			var bow_mesh := BoxMesh.new()
			bow_mesh.size = Vector3(0.09, 0.065, 0.028)
			_mesh(parent, "BrunoBowTie", bow_mesh, accent_material, Vector3(0.045 * float(side), 0.75, -0.43), Vector3(0.0, 0.0, 32.0 * float(side)), Vector3.ONE)
		return
	if id == "misty":
		var hoodie_mesh := SphereMesh.new()
		hoodie_mesh.radius = 0.28
		hoodie_mesh.height = 0.32
		hoodie_mesh.radial_segments = 14
		hoodie_mesh.rings = 7
		_mesh(parent, "MistyHoodiePatch", hoodie_mesh, secondary_body_material, Vector3(0.0, 0.52, -0.36), Vector3(-4.0, 0.0, 0.0), Vector3(1.15, 0.86, 0.2))
		return
	var belly_mesh := SphereMesh.new()
	belly_mesh.radius = 0.22
	belly_mesh.height = 0.34
	belly_mesh.radial_segments = 14
	belly_mesh.rings = 7
	_mesh(parent, "%sBellyPatch" % display_name, belly_mesh, secondary_body_material, Vector3(0.0, 0.53, -0.36), Vector3(-4.0, 0.0, 0.0), Vector3(1.2, 0.92, 0.22))

func _add_head_accessory(parent: Node3D, id: String) -> void:
	if id == "pinaki":
		var tuft_root := Node3D.new()
		tuft_root.name = "FeatherTuftRoot"
		tuft_root.position = Vector3(0.0, 1.04, -0.05)
		parent.add_child(tuft_root)
		parts["tuft_root"] = tuft_root
		for index in range(3):
			var tuft_mesh := CapsuleMesh.new()
			tuft_mesh.radius = 0.028
			tuft_mesh.height = 0.14
			tuft_mesh.radial_segments = 8
			var offset := Vector3((float(index) - 1.0) * 0.045, 0.035 + abs(float(index) - 1.0) * 0.01, -0.005)
			_mesh(tuft_root, "PinakiFeather_%s" % index, tuft_mesh, body_material, offset, Vector3(0.0, 0.0, -18.0 + float(index) * 18.0), Vector3.ONE)
	elif id == "lila":
		for side in [-1, 1]:
			var ear_mesh := CapsuleMesh.new()
			ear_mesh.radius = 0.07
			ear_mesh.height = 0.5
			ear_mesh.radial_segments = 10
			var ear := _mesh(parent, "LilaEar", ear_mesh, body_material, Vector3(0.13 * float(side), 1.15, -0.08), Vector3(-8.0, 0.0, 10.0 * float(side)), Vector3(0.82, 1.0, 0.72))
			var inner_mesh := CapsuleMesh.new()
			inner_mesh.radius = 0.04
			inner_mesh.height = 0.36
			inner_mesh.radial_segments = 8
			_mesh(ear, "LilaInnerEar", inner_mesh, cheek_material, Vector3(0.0, 0.0, -0.018), Vector3.ZERO, Vector3(0.78, 0.92, 0.42))
		var beret_mesh := SphereMesh.new()
		beret_mesh.radius = 0.2
		beret_mesh.height = 0.08
		beret_mesh.radial_segments = 14
		beret_mesh.rings = 5
		_mesh(parent, "LilaBeret", beret_mesh, accent_material, Vector3(-0.08, 1.02, -0.09), Vector3(0.0, 0.0, -12.0), Vector3(1.22, 0.42, 0.9))
	elif id == "bruno":
		for side in [-1, 1]:
			var ear_mesh := SphereMesh.new()
			ear_mesh.radius = 0.105
			ear_mesh.height = 0.13
			ear_mesh.radial_segments = 10
			ear_mesh.rings = 5
			_mesh(parent, "BrunoRoundEar", ear_mesh, body_material, Vector3(0.24 * float(side), 0.92, -0.12), Vector3.ZERO, Vector3(1.0, 1.0, 0.72))
		var hat_mesh := CylinderMesh.new()
		hat_mesh.top_radius = 0.14
		hat_mesh.bottom_radius = 0.16
		hat_mesh.height = 0.09
		hat_mesh.radial_segments = 12
		_mesh(parent, "BrunoSmallHat", hat_mesh, secondary_body_material, Vector3(0.0, 1.04, -0.08), Vector3.ZERO, Vector3.ONE)
	elif id == "ollie":
		for side in [-1, 1]:
			var eye_bump_mesh := SphereMesh.new()
			eye_bump_mesh.radius = 0.09
			eye_bump_mesh.height = 0.11
			eye_bump_mesh.radial_segments = 10
			eye_bump_mesh.rings = 5
			_mesh(parent, "OllieEyeBump", eye_bump_mesh, body_material, Vector3(0.14 * float(side), 0.96, -0.16), Vector3.ZERO, Vector3(1.0, 0.9, 0.72))
		for side in [-1, 1]:
			var glass_mesh := TorusMesh.new()
			glass_mesh.inner_radius = 0.052
			glass_mesh.outer_radius = 0.062
			_mesh(parent, "OllieGlasses", glass_mesh, accent_material, Vector3(0.105 * float(side), 0.82, -0.435), Vector3(90.0, 0.0, 0.0), Vector3.ONE)
	elif id == "misty":
		for side in [-1, 1]:
			var ear_mesh := PrismMesh.new()
			ear_mesh.size = Vector3(0.16, 0.2, 0.12)
			_mesh(parent, "MistyCatEar", ear_mesh, body_material, Vector3(0.18 * float(side), 1.0, -0.12), Vector3(0.0, 0.0, -18.0 * float(side)), Vector3.ONE)

func _add_side_limbs(parent: Node3D, id: String) -> void:
	for side in [-1, 1]:
		var limb_mesh := CapsuleMesh.new()
		limb_mesh.radius = 0.082 if id == "pinaki" else 0.058
		limb_mesh.height = 0.36 if id == "pinaki" else 0.4
		limb_mesh.radial_segments = 10
		var limb_name := "LeftWing" if side < 0 else "RightWing"
		if id != "pinaki":
			limb_name = "LeftArm" if side < 0 else "RightArm"
		var limb := _mesh(
			parent,
			limb_name,
			limb_mesh,
			body_material,
			Vector3(0.32 * float(side), 0.57, -0.1),
			Vector3(16.0, 0.0, 28.0 * float(side)),
			Vector3(1.0, 0.92, 0.78)
		)
		parts["left_wing" if side < 0 else "right_wing"] = limb

func _add_feet(parent: Node3D, id: String) -> void:
	var foot_material: Material = accent_material if id == "pinaki" or id == "ollie" else body_material
	for side in [-1, 1]:
		var foot_mesh := SphereMesh.new()
		foot_mesh.radius = 0.06
		foot_mesh.height = 0.08
		foot_mesh.radial_segments = 10
		foot_mesh.rings = 5
		_mesh(parent, "LeftFoot" if side < 0 else "RightFoot", foot_mesh, foot_material, Vector3(0.12 * float(side), 0.25, -0.2), Vector3.ZERO, Vector3(1.35, 0.55, 0.9))

func _add_face(parent: Node3D, id: String) -> void:
	for side in [-1, 1]:
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.045
		eye_mesh.height = 0.07
		eye_mesh.radial_segments = 12
		eye_mesh.rings = 6
		var eye_y: float = 0.8
		var eye_x: float = 0.125
		if id == "ollie":
			eye_y = 0.89
			eye_x = 0.135
		elif id == "misty":
			eye_y = 0.78
			eye_x = 0.135
		var eye := _mesh(parent, "LeftEye" if side < 0 else "RightEye", eye_mesh, eye_material, Vector3(eye_x * float(side), eye_y, -0.405), Vector3.ZERO, Vector3(0.92, 1.0, 0.35))
		parts["left_eye" if side < 0 else "right_eye"] = eye

		var eyelid_mesh := BoxMesh.new()
		eyelid_mesh.size = Vector3(0.082, 0.014, 0.012)
		var eyelid := _mesh(parent, "LeftEyelid" if side < 0 else "RightEyelid", eyelid_mesh, body_material, Vector3(eye_x * float(side), eye_y + 0.018, -0.422), Vector3.ZERO, Vector3.ONE)
		eyelid.visible = false
		parts["left_eyelid" if side < 0 else "right_eyelid"] = eyelid

		var cheek_mesh := SphereMesh.new()
		cheek_mesh.radius = 0.05
		cheek_mesh.height = 0.06
		cheek_mesh.radial_segments = 10
		cheek_mesh.rings = 5
		var cheek := _mesh(parent, "LeftBlush" if side < 0 else "RightBlush", cheek_mesh, cheek_material, Vector3(0.205 * float(side), 0.685, -0.395), Vector3.ZERO, Vector3(1.0, 0.82, 0.18))
		parts["cheek_left" if side < 0 else "cheek_right"] = cheek

	var mouth_mesh := SphereMesh.new()
	mouth_mesh.radius = 0.055
	mouth_mesh.height = 0.07
	mouth_mesh.radial_segments = 10
	mouth_mesh.rings = 5
	var mouth_material: Material = accent_material if id == "pinaki" else eye_material
	var mouth_scale := Vector3(1.2, 0.62, 0.72) if id == "pinaki" else Vector3(0.9, 0.34, 0.26)
	var mouth_position := Vector3(0.0, 0.71, -0.43) if id == "pinaki" else Vector3(0.0, 0.67, -0.432)
	var mouth := _mesh(parent, "TinyBeakOrMouth", mouth_mesh, mouth_material, mouth_position, Vector3.ZERO, mouth_scale)
	parts["beak"] = mouth

	if id == "lila" or id == "bruno" or id == "misty":
		var nose_mesh := SphereMesh.new()
		nose_mesh.radius = 0.028
		nose_mesh.height = 0.032
		nose_mesh.radial_segments = 8
		nose_mesh.rings = 4
		_mesh(parent, "%sNose" % display_name, nose_mesh, eye_material, Vector3(0.0, 0.72, -0.445), Vector3.ZERO, Vector3(1.0, 0.82, 0.4))

func _add_held_card_fan(parent: Node3D, id: String) -> void:
	var cards_root := Node3D.new()
	cards_root.name = "HeldCards"
	cards_root.position = Vector3(0.0, 0.40, -0.5)
	cards_root.rotation_degrees = Vector3(-68.0, 0.0, 0.0)
	parent.add_child(cards_root)
	parts["held_cards"] = cards_root
	var card_count: int = 4 if id == "pinaki" or id == "ollie" else 5
	for card_index in range(card_count):
		var card_mesh := BoxMesh.new()
		card_mesh.size = Vector3(0.14, 0.008, 0.2)
		var card := _mesh(cards_root, "%sHeldCard_%s" % [display_name, card_index], card_mesh, card_material, Vector3(-0.105 + float(card_index) * 0.07, 0.0, 0.0), Vector3(0.0, 0.0, -10.0 + float(card_index) * 6.5), Vector3.ONE)
		var mark_mesh := BoxMesh.new()
		mark_mesh.size = Vector3(0.032, 0.01, 0.032)
		_mesh(card, "GoldCardDiamond", mark_mesh, card_accent_material, Vector3(0.0, -0.006, -0.02), Vector3(0.0, 0.0, 45.0), Vector3.ONE)

func _body_position(id: String) -> Vector3:
	match id:
		"bruno":
			return Vector3(0.0, 0.62, -0.05)
		"ollie":
			return Vector3(0.0, 0.58, -0.05)
		"misty":
			return Vector3(0.0, 0.61, -0.05)
		"lila":
			return Vector3(0.0, 0.62, -0.05)
	return Vector3(0.0, 0.66, -0.05)

func _body_scale(id: String) -> Vector3:
	match id:
		"lila":
			return Vector3(0.88, 1.02, 0.82)
		"bruno":
			return Vector3(1.08, 0.95, 0.94)
		"ollie":
			return Vector3(1.08, 0.82, 0.94)
		"misty":
			return Vector3(0.94, 0.96, 0.88)
	return Vector3(1.06, 1.0, 0.92)

func _setup_controllers() -> void:
	if expression_controller == null:
		expression_controller = EXPRESSION_CONTROLLER_SCRIPT.new() as CharacterExpressionController
		expression_controller.name = "ExpressionController"
		add_child(expression_controller)
	if animation_controller == null:
		animation_controller = ANIMATION_CONTROLLER_SCRIPT.new() as CharacterAnimationController
		animation_controller.name = "AnimationController"
		add_child(animation_controller)
	expression_controller.setup(parts)
	animation_controller.setup(parts)

func _default_profile() -> Resource:
	var default_resource := CharacterProfile.new()
	default_resource.display_name = display_name
	default_resource.character_id = character_id
	return default_resource

func _make_material(color: Color, emission_color: Color, emission_energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	material.metallic = 0.0
	if character_id == "misty" and color.get_luminance() < 0.25:
		material.rim_enabled = true
		material.rim = 0.18
		material.rim_tint = 0.42
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission_color
		material.emission_energy_multiplier = emission_energy
	return material

func _mesh(parent: Node, node_name: String, mesh: Mesh, material: Material, mesh_position: Vector3, mesh_rotation_degrees: Vector3, mesh_scale: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.position = mesh_position
	node.rotation_degrees = mesh_rotation_degrees
	node.scale = mesh_scale
	parent.add_child(node)
	return node
