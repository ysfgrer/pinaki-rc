extends Node3D
class_name PinakiTableVisual

var mat_felt: StandardMaterial3D
var mat_felt_dark: StandardMaterial3D
var mat_base: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_gold_glow: StandardMaterial3D
var mat_zone: StandardMaterial3D
var mat_zone_team_a: StandardMaterial3D
var mat_zone_team_b: StandardMaterial3D
var mat_cream: StandardMaterial3D
var mat_card_back: StandardMaterial3D
var mat_token_face: StandardMaterial3D
var mat_coffee: StandardMaterial3D
var mat_purple_glass: StandardMaterial3D
var mat_plant_green: StandardMaterial3D
var mat_candle_wax: StandardMaterial3D
var turn_indicator: MeshInstance3D
var built: bool = false

func _ready() -> void:
	if built:
		return
	_build_materials()
	_build_table()
	built = true

func get_turn_indicator() -> MeshInstance3D:
	return turn_indicator

func _build_materials() -> void:
	mat_felt = _material(Color("#3f2457"), Color.BLACK, 0.0)
	mat_felt_dark = _material(Color("#2d183d"), Color.BLACK, 0.0)
	mat_base = _material(Color("#24162f"), Color.BLACK, 0.0)
	mat_gold = _material(Color("#ffc857"), Color("#ffc857"), 0.08)
	mat_gold_glow = _material(Color("#ffde8a"), Color("#ffc857"), 0.22)
	mat_zone = _material(Color(0.93, 0.85, 0.98, 0.26), Color.BLACK, 0.0)
	mat_zone_team_a = _material(Color(0.98, 0.78, 0.86, 0.24), Color.BLACK, 0.0)
	mat_zone_team_b = _material(Color(0.76, 0.86, 0.98, 0.24), Color.BLACK, 0.0)
	mat_cream = _material(Color("#fff4e6"), Color.BLACK, 0.0)
	mat_card_back = _material(Color("#2d183d"), Color("#ffc857"), 0.045)
	mat_token_face = _material(Color("#6b3c73"), Color("#ffc857"), 0.12)
	mat_coffee = _material(Color("#4b2b24"), Color.BLACK, 0.0)
	mat_purple_glass = _material(Color("#70417a"), Color("#b879d6"), 0.08)
	mat_plant_green = _material(Color("#8eb879"), Color.BLACK, 0.0)
	mat_candle_wax = _material(Color("#fff0c7"), Color("#f2c268"), 0.14)

func _build_table() -> void:
	name = "FinalPinakiGameplayTable"
	_build_base()
	_build_surface()
	_build_anchor_guides()
	_build_tabletop_motifs()
	_build_core_gameplay_props()
	_build_decorative_table_dressing()
	_build_turn_indicator()

func _build_base() -> void:
	_add_cylinder("SimplePedestalBase", Vector3(0.0, -0.66, 0.0), 0.72, 0.16, mat_base, 56)
	_add_cylinder("PedestalStem", Vector3(0.0, -0.34, 0.0), 0.28, 0.7, mat_base, 42)
	_add_cylinder("GoldPedestalFootTrim", Vector3(0.0, -0.55, 0.0), 0.76, 0.035, mat_gold, 56)
	_add_cylinder("GoldPedestalTopTrim", Vector3(0.0, -0.02, 0.0), 0.42, 0.035, mat_gold, 42)

	var skirt := _add_cylinder("DarkPlumRoundedSkirt", Vector3(0.0, -0.13, 0.0), 2.9, 0.34, mat_base, 96)
	skirt.scale = Vector3(1.0, 1.0, 1.0)

func _build_surface() -> void:
	_add_cylinder("DeepPurplePaddedFelt", Vector3(0.0, 0.06, 0.0), 2.78, 0.16, mat_felt, 96)
	_add_cylinder("SoftRoundedTableEdge", Vector3(0.0, 0.005, 0.0), 2.92, 0.16, mat_base, 96)

	_add_torus("WarmBrassOuterTrim", Vector3(0.0, 0.17, 0.0), 2.78, 2.9, mat_gold_glow, 128)
	_add_torus("ThinGoldPlayBorder", Vector3(0.0, 0.19, 0.0), 2.17, 2.205, mat_gold, 128)
	_add_torus("SubtleInnerGoldRing", Vector3(0.0, 0.195, 0.0), 0.92, 0.95, mat_gold, 96)

	for index in range(12):
		var angle: float = TAU * float(index) / 12.0
		var tick := _add_box("GoldEdgeTick_%s" % index, Vector3(sin(angle) * 2.52, 0.205, cos(angle) * 2.52), Vector3(0.11, 0.008, 0.032), mat_gold)
		tick.rotation.y = angle

func _build_anchor_guides() -> void:
	_add_zone_pad("DrawDeckVisualZone", Vector3(-0.58, 0.202, -0.16), Vector3(0.74, 0.008, 0.92), mat_zone)
	_add_zone_pad("DiscardVisualZone", Vector3(0.62, 0.204, -0.16), Vector3(0.74, 0.008, 0.92), mat_zone)
	_add_table_label("DRAW", Vector3(-0.58, 0.226, -0.66), 15)
	_add_table_label("TAKE", Vector3(0.62, 0.226, -0.66), 15)

	for seat_index in range(4):
		var seat_angle: float = _seat_angle(seat_index, 4)
		var zone_material: Material = mat_zone_team_a if seat_index == 0 or seat_index == 2 else mat_zone_team_b
		var zone_position := Vector3(sin(seat_angle) * 1.58, 0.204, cos(seat_angle) * 1.58)
		var marker_position := Vector3(sin(seat_angle) * 2.34, 0.21, cos(seat_angle) * 2.34)
		var zone := _add_zone_pad("MeldGuideZone_%s" % seat_index, zone_position, Vector3(0.9, 0.006, 0.42), zone_material)
		zone.rotation.y = seat_angle
		_add_diamond("SeatGoldMarker_%s" % seat_index, marker_position, 0.2, mat_gold)
		_add_edge_plaque(seat_angle, ["♥", "♦", "♣", "♠"][seat_index])

	_add_table_label("TEAM A", Vector3(-1.38, 0.226, -1.28), 14)
	_add_table_label("TEAM B", Vector3(0.55, 0.226, -1.28), 14)

func _build_tabletop_motifs() -> void:
	_add_diamond("CentralPinakiDiamond", Vector3(0.0, 0.212, 0.0), 0.38, mat_gold)
	_add_suit_text("♠", Vector3(0.0, 0.226, 0.0), 38, Color("#3f2457"))
	for index in range(4):
		var seat_angle: float = _seat_angle(index, 4)
		_add_suit_text(["♥", "♦", "♣", "♠"][index], Vector3(sin(seat_angle) * 1.1, 0.222, cos(seat_angle) * 1.1), 20, Color(0.95, 0.76, 0.41, 0.5))

func _build_core_gameplay_props() -> void:
	_add_card_shoe(Vector3(-0.58, 0.2, -0.16))
	_add_dealer_token(Vector3(1.36, 0.226, 0.82))
	_add_round_timer_prop(Vector3(-1.36, 0.226, 0.82))

func _build_decorative_table_dressing() -> void:
	_add_coffee_cup_on_coaster(Vector3(-2.08, 0.232, 1.1))
	_add_menu_card(Vector3(2.02, 0.235, 1.08), -28.0)
	_add_flower_vase(Vector3(2.12, 0.232, -1.18))
	_add_low_candle(Vector3(-2.12, 0.232, -1.18))

func _build_turn_indicator() -> void:
	turn_indicator = MeshInstance3D.new()
	turn_indicator.name = "GoldTurnIndicatorRing"
	var token := CylinderMesh.new()
	token.top_radius = 0.22
	token.bottom_radius = 0.22
	token.height = 0.04
	token.radial_segments = 36
	turn_indicator.mesh = token
	turn_indicator.material_override = mat_gold_glow
	turn_indicator.position = Vector3(0.0, 0.235, -2.48)
	add_child(turn_indicator)
	_add_token_label(turn_indicator, "TURN", Vector3(0.0, 0.028, 0.0), 13, Color("#2d183d"))

func _add_card_shoe(origin: Vector3) -> void:
	var holder := Node3D.new()
	holder.name = "PinakiCardShoe"
	holder.position = origin
	add_child(holder)

	var base := _add_box_to(holder, "CardShoeBase", Vector3(0.0, -0.025, 0.0), Vector3(0.64, 0.055, 0.82), mat_base)
	base.rotation_degrees = Vector3.ZERO
	_add_box_to(holder, "CardShoeGoldFrontLip", Vector3(0.0, 0.018, -0.38), Vector3(0.62, 0.04, 0.045), mat_gold)
	_add_box_to(holder, "CardShoeLeftRail", Vector3(-0.34, 0.02, 0.0), Vector3(0.045, 0.13, 0.74), mat_card_back)
	_add_box_to(holder, "CardShoeRightRail", Vector3(0.34, 0.02, 0.0), Vector3(0.045, 0.13, 0.74), mat_card_back)
	_add_box_to(holder, "CardShoeBackStop", Vector3(0.0, 0.035, 0.41), Vector3(0.68, 0.14, 0.045), mat_card_back)
	_add_diamond_in_parent(holder, "CardShoeGoldEmblem", Vector3(0.0, 0.07, 0.42), 0.16, mat_gold)

func _add_dealer_token(token_position: Vector3) -> void:
	var token := _add_cylinder("PinakiDealerToken", token_position, 0.17, 0.035, mat_token_face, 36)
	_add_token_label(token, "P", Vector3(0.0, 0.03, 0.0), 24, Color("#ffc857"))
	_add_torus("PinakiDealerTokenGoldRim", token_position + Vector3(0.0, 0.025, 0.0), 0.155, 0.175, mat_gold, 48)

func _add_round_timer_prop(timer_position: Vector3) -> void:
	var timer := _add_cylinder("RoundTimerProp", timer_position, 0.15, 0.028, mat_cream, 32)
	_add_token_label(timer, "⏱", Vector3(0.0, 0.028, 0.0), 18, Color("#5e3a66"))
	_add_box("RoundTimerGoldBase", timer_position + Vector3(0.0, -0.005, -0.14), Vector3(0.2, 0.028, 0.035), mat_gold)

func _add_coffee_cup_on_coaster(origin: Vector3) -> void:
	_add_cylinder("TableDressingCoaster", origin, 0.22, 0.014, mat_token_face, 36)
	_add_torus("TableDressingCoasterGoldRim", origin + Vector3(0.0, 0.012, 0.0), 0.195, 0.215, mat_gold, 48)
	var cup := _add_cylinder("TableDressingCoffeeCup", origin + Vector3(0.0, 0.072, 0.0), 0.105, 0.105, mat_cream, 28)
	cup.scale = Vector3(1.0, 1.0, 0.92)
	_add_cylinder("TableDressingCoffeeSurface", origin + Vector3(0.0, 0.128, 0.0), 0.076, 0.006, mat_coffee, 28)
	_add_torus("TableDressingCupHandle", origin + Vector3(0.12, 0.075, 0.0), 0.045, 0.062, mat_cream, 20)

func _add_menu_card(menu_position: Vector3, yaw_degrees: float) -> void:
	var card := _add_box("TableDressingMenuCard", menu_position, Vector3(0.32, 0.012, 0.42), mat_card_back)
	card.rotation_degrees = Vector3(0.0, yaw_degrees, 0.0)
	var trim := _add_box("TableDressingMenuGoldRule", menu_position + Vector3(0.0, 0.012, -0.13), Vector3(0.22, 0.008, 0.018), mat_gold)
	trim.rotation_degrees = card.rotation_degrees
	_add_token_label(card, "7", Vector3(0.0, 0.016, 0.02), 22, Color("#ffc857"))

func _add_flower_vase(origin: Vector3) -> void:
	var vase := _add_cylinder("TableDressingFlowerVase", origin + Vector3(0.0, 0.065, 0.0), 0.09, 0.13, mat_purple_glass, 18)
	vase.scale = Vector3(0.82, 1.0, 0.82)
	_add_cylinder("TableDressingVaseNeck", origin + Vector3(0.0, 0.155, 0.0), 0.045, 0.09, mat_purple_glass, 16)
	for index in range(5):
		var angle := TAU * float(index) / 5.0
		var stem := _add_box("TableDressingFlowerStem_%s" % index, origin + Vector3(sin(angle) * 0.025, 0.23, cos(angle) * 0.025), Vector3(0.012, 0.16, 0.012), mat_plant_green)
		stem.rotation_degrees = Vector3(12.0 + float(index) * 2.0, rad_to_deg(angle), 18.0)
		var blossom := _add_cylinder("TableDressingFlowerBlossom_%s" % index, origin + Vector3(sin(angle) * 0.08, 0.315, cos(angle) * 0.08), 0.035, 0.018, mat_gold, 12)
		blossom.rotation_degrees = Vector3(90.0, 0.0, 0.0)

func _add_low_candle(origin: Vector3) -> void:
	_add_cylinder("TableDressingCandleSaucer", origin, 0.18, 0.014, mat_gold, 32)
	_add_cylinder("TableDressingCandleWax", origin + Vector3(0.0, 0.075, 0.0), 0.075, 0.13, mat_candle_wax, 24)
	var flame := _add_cylinder("TableDressingCandleFlame", origin + Vector3(0.0, 0.165, 0.0), 0.032, 0.06, mat_gold_glow, 16)
	flame.scale = Vector3(0.72, 1.0, 0.72)

func _add_token_label(parent: Node3D, text: String, label_position: Vector3, font_size: int, color: Color) -> void:
	var label := Label3D.new()
	label.name = "%sLabel" % parent.name
	label.text = text
	label.font_size = font_size
	label.outline_size = 2
	label.modulate = color
	label.outline_modulate = Color("#fff4e6")
	label.position = label_position
	label.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	parent.add_child(label)

func _add_box_to(parent: Node3D, node_name: String, box_position: Vector3, box_size: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	node.mesh = mesh
	node.material_override = material
	node.position = box_position
	parent.add_child(node)
	return node

func _add_diamond_in_parent(parent: Node3D, node_name: String, diamond_position: Vector3, size: float, material: Material) -> MeshInstance3D:
	var diamond := _add_box_to(parent, node_name, diamond_position, Vector3(size, 0.008, size), material)
	diamond.rotation_degrees = Vector3(0.0, 45.0, 0.0)
	return diamond

func _add_zone_pad(node_name: String, pad_position: Vector3, pad_size: Vector3, material: Material) -> MeshInstance3D:
	var pad := _add_box(node_name, pad_position, pad_size, material)
	return pad

func _add_table_label(text: String, label_position: Vector3, font_size: int) -> void:
	var marker := _add_box("%sLabelRule" % text, label_position, Vector3(0.42, 0.006, 0.035), mat_gold if text == "DRAW" or text == "TAKE" else mat_zone)
	marker.rotation_degrees = Vector3.ZERO
	var label := Label3D.new()
	label.name = "%sLabel" % text
	label.text = text
	label.font_size = font_size
	label.outline_size = 2
	label.modulate = Color("#fff4e6")
	label.outline_modulate = Color("#2d183d")
	label.position = label_position + Vector3(0.0, 0.02, 0.055)
	label.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	add_child(label)

func _add_edge_plaque(seat_angle: float, symbol: String) -> void:
	var plaque_position := Vector3(sin(seat_angle) * 2.82, -0.005, cos(seat_angle) * 2.82)
	var plaque := _add_box("GoldSeatPlaque", plaque_position, Vector3(0.34, 0.13, 0.06), mat_gold)
	plaque.rotation.y = seat_angle
	var symbol_label := Label3D.new()
	symbol_label.text = symbol
	symbol_label.font_size = 22
	symbol_label.outline_size = 2
	symbol_label.modulate = Color("#2d183d")
	symbol_label.position = plaque_position + Vector3(0.0, 0.0, 0.035)
	symbol_label.rotation_degrees = Vector3(0.0, rad_to_deg(seat_angle) + 180.0, 0.0)
	add_child(symbol_label)

func _add_diamond(node_name: String, diamond_position: Vector3, size: float, material: Material) -> MeshInstance3D:
	var diamond := _add_box(node_name, diamond_position, Vector3(size, 0.008, size), material)
	diamond.rotation_degrees = Vector3(0.0, 45.0, 0.0)
	var inner := _add_box("%sInner" % node_name, diamond_position + Vector3(0.0, 0.006, 0.0), Vector3(size * 0.52, 0.007, size * 0.52), mat_felt)
	inner.rotation_degrees = Vector3(0.0, 45.0, 0.0)
	return diamond

func _add_suit_text(symbol: String, text_position: Vector3, font_size: int, color: Color) -> void:
	var label := Label3D.new()
	label.name = "TableSuitMotif"
	label.text = symbol
	label.font_size = font_size
	label.outline_size = 1
	label.modulate = color
	label.position = text_position
	label.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	add_child(label)

func _add_cylinder(node_name: String, cylinder_position: Vector3, radius: float, height: float, material: Material, segments: int) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	node.mesh = mesh
	node.material_override = material
	node.position = cylinder_position
	add_child(node)
	return node

func _add_torus(node_name: String, torus_position: Vector3, inner_radius: float, outer_radius: float, material: Material, segments: int) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.ring_segments = segments
	node.mesh = mesh
	node.material_override = material
	node.position = torus_position
	add_child(node)
	return node

func _add_box(node_name: String, box_position: Vector3, box_size: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = box_size
	node.mesh = mesh
	node.material_override = material
	node.position = box_position
	add_child(node)
	return node

func _seat_angle(seat: int, player_count: int) -> float:
	if player_count == 2:
		return 0.0 if seat == 1 else PI
	if player_count == 3:
		return [PI, -TAU / 3.0, TAU / 3.0][seat]
	return [PI, -PI / 2.0, 0.0, PI / 2.0][seat]

func _material(color: Color, emission: Color, emission_energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	material.metallic = 0.0
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material
