extends Area3D
class_name CardInteraction

signal card_tapped(card_node: CardInteraction)

static var _shared_face_material: StandardMaterial3D
static var _shared_back_material: StandardMaterial3D
static var _shared_selected_material: StandardMaterial3D
static var _shared_pinaki_material: StandardMaterial3D
static var _shared_gold_material: StandardMaterial3D
static var _shared_plum_material: StandardMaterial3D

var card: Dictionary = {}
var face_up: bool = true
var selected: bool = false
var interaction_kind: String = "hand"

var _body: MeshInstance3D
var _border: Node3D
var _diamond_top: MeshInstance3D
var _diamond_bottom: MeshInstance3D
var _label: Label3D
var _suit_label: Label3D
var _corner_label: Label3D
var _back_emblem_label: Label3D
var _pinaki_label: Label3D
var _collision: CollisionShape3D
var _face_material: StandardMaterial3D
var _back_material: StandardMaterial3D
var _selected_material: StandardMaterial3D
var _pinaki_material: StandardMaterial3D
var _gold_material: StandardMaterial3D
var _plum_material: StandardMaterial3D

func _ready() -> void:
	input_ray_pickable = true
	_build_card()
	_refresh()

func setup(next_card: Dictionary, next_face_up: bool, next_kind: String) -> void:
	card = next_card
	face_up = next_face_up
	interaction_kind = next_kind
	if is_inside_tree():
		_refresh()

func set_selected(value: bool) -> void:
	selected = value
	_refresh()

func set_face_up(value: bool) -> void:
	face_up = value
	_refresh()

func animate_to(target_transform: Transform3D, duration: float = 0.22) -> Signal:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "global_transform", target_transform, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tween.finished

func _input_event(_camera: Camera3D, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		card_tapped.emit(self)
	elif event is InputEventScreenTouch and event.pressed:
		card_tapped.emit(self)

func _build_card() -> void:
	_ensure_shared_materials()
	_face_material = _shared_face_material
	_back_material = _shared_back_material
	_selected_material = _shared_selected_material
	_pinaki_material = _shared_pinaki_material
	_gold_material = _shared_gold_material
	_plum_material = _shared_plum_material

	_body = MeshInstance3D.new()
	var card_mesh := BoxMesh.new()
	card_mesh.size = Vector3(0.42, 0.018, 0.62)
	_body.mesh = card_mesh
	add_child(_body)

	_border = Node3D.new()
	_add_border_bar(_border, Vector3(0.0, 0.017, -0.27), Vector3(0.34, 0.006, 0.018))
	_add_border_bar(_border, Vector3(0.0, 0.017, 0.27), Vector3(0.34, 0.006, 0.018))
	_add_border_bar(_border, Vector3(-0.18, 0.017, 0.0), Vector3(0.018, 0.006, 0.54))
	_add_border_bar(_border, Vector3(0.18, 0.017, 0.0), Vector3(0.018, 0.006, 0.54))
	_add_border_bar(_border, Vector3(0.0, 0.019, 0.0), Vector3(0.018, 0.006, 0.42))
	_add_border_bar(_border, Vector3(0.0, 0.020, 0.0), Vector3(0.22, 0.006, 0.018))
	add_child(_border)

	_diamond_top = _make_back_diamond(Vector3(0.0, 0.019, -0.12), 45.0)
	add_child(_diamond_top)
	_diamond_bottom = _make_back_diamond(Vector3(0.0, 0.02, 0.12), 45.0)
	add_child(_diamond_bottom)

	_label = Label3D.new()
	_label.name = "CardRankLabel"
	_label.position = Vector3(-0.055, 0.026, -0.035)
	_label.rotation_degrees = Vector3(-90, 0, 0)
	_label.font_size = 58
	_label.outline_size = 5
	add_child(_label)

	_suit_label = Label3D.new()
	_suit_label.name = "CardSuitLabel"
	_suit_label.position = Vector3(0.09, 0.027, 0.075)
	_suit_label.rotation_degrees = Vector3(-90, 0, 0)
	_suit_label.font_size = 44
	_suit_label.outline_size = 4
	add_child(_suit_label)

	_corner_label = Label3D.new()
	_corner_label.name = "CardCornerLabel"
	_corner_label.position = Vector3(-0.135, 0.028, -0.21)
	_corner_label.rotation_degrees = Vector3(-90, 0, 0)
	_corner_label.font_size = 18
	_corner_label.outline_size = 2
	add_child(_corner_label)

	_back_emblem_label = Label3D.new()
	_back_emblem_label.name = "CardBackSpadeEmblem"
	_back_emblem_label.text = "♠"
	_back_emblem_label.position = Vector3(0.0, 0.031, 0.0)
	_back_emblem_label.rotation_degrees = Vector3(-90, 0, 0)
	_back_emblem_label.font_size = 42
	_back_emblem_label.outline_size = 3
	_back_emblem_label.modulate = Color("#ffc857")
	_back_emblem_label.outline_modulate = Color("#2d183d")
	add_child(_back_emblem_label)

	_pinaki_label = Label3D.new()
	_pinaki_label.name = "PinakiCardLabel"
	_pinaki_label.position = Vector3(0.0, 0.029, 0.205)
	_pinaki_label.rotation_degrees = Vector3(-90, 0, 0)
	_pinaki_label.font_size = 17
	_pinaki_label.outline_size = 2
	_pinaki_label.modulate = Color("#a43f63")
	add_child(_pinaki_label)

	_collision = CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.46, 0.06, 0.66)
	_collision.shape = shape
	add_child(_collision)

func _refresh() -> void:
	if _body == null:
		return
	if selected:
		_body.material_override = _selected_material
	elif face_up and CardData.is_pinaki(card):
		_body.material_override = _pinaki_material
	else:
		_body.material_override = _face_material if face_up else _back_material
	_border.visible = not face_up
	_diamond_top.visible = not face_up
	_diamond_bottom.visible = not face_up
	_back_emblem_label.visible = not face_up
	if face_up and not card.is_empty():
		var rank := String(card.get("rank", "?"))
		var suit := String(card.get("suit", "spades"))
		var suit_symbol := String(CardData.SUIT_SYMBOLS.get(suit, ""))
		var ink := Color("#a43f63") if CardData.is_red_suit(card) else Color("#2d183d")
		_label.visible = true
		_suit_label.visible = true
		_corner_label.visible = true
		_label.text = rank
		_suit_label.text = suit_symbol
		_corner_label.text = "%s\n%s" % [rank, suit_symbol]
		_label.modulate = ink
		_suit_label.modulate = ink
		_corner_label.modulate = ink
		_label.outline_modulate = Color("#fff4e6")
		_suit_label.outline_modulate = Color("#fff4e6")
		_corner_label.outline_modulate = Color("#fff4e6")
		_pinaki_label.visible = CardData.is_pinaki(card)
		_pinaki_label.text = "PINAKI"
	else:
		_label.visible = false
		_suit_label.visible = false
		_corner_label.visible = false
		_pinaki_label.visible = false

func _make_back_diamond(next_position: Vector3, angle: float) -> MeshInstance3D:
	var diamond := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.12, 0.006, 0.12)
	diamond.mesh = mesh
	diamond.position = next_position
	diamond.rotation_degrees = Vector3(0, angle, 0)
	diamond.material_override = _gold_material
	return diamond

func _add_border_bar(parent: Node3D, bar_position: Vector3, bar_size: Vector3) -> void:
	var bar := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = bar_size
	bar.mesh = mesh
	bar.position = bar_position
	bar.material_override = _gold_material
	parent.add_child(bar)

static func _ensure_shared_materials() -> void:
	if _shared_face_material != null:
		return
	_shared_face_material = _make_shared_material(Color("#fff4e6"), Color.BLACK, 0.0)
	_shared_back_material = _make_shared_material(Color("#2d183d"), Color("#ffc857"), 0.055)
	_shared_selected_material = _make_shared_material(Color("#ffe7a8"), Color("#ffc857"), 0.28)
	_shared_pinaki_material = _make_shared_material(Color("#fff1d9"), Color("#f7c6d7"), 0.5)
	_shared_gold_material = _make_shared_material(Color("#ffc857"), Color("#ffc857"), 0.08)
	_shared_plum_material = _make_shared_material(Color("#5e3a66"), Color.BLACK, 0.0)

static func _make_shared_material(color: Color, emission: Color, emission_energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.0
	material.roughness = 0.96
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material

func _make_material(color: Color, emission: Color, emission_energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.0
	material.roughness = 0.96
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material
