extends Node3D
class_name TheLoungeEnvironment

var mat_wall: StandardMaterial3D
var mat_wall_dark: StandardMaterial3D
var mat_floor: StandardMaterial3D
var mat_wood: StandardMaterial3D
var mat_plum: StandardMaterial3D
var mat_fabric: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_glass: StandardMaterial3D
var mat_city: StandardMaterial3D
var mat_warm_light: StandardMaterial3D
var mat_leaf: StandardMaterial3D
var mat_ceramic: StandardMaterial3D
var mat_neon: StandardMaterial3D
var wood_dark: StandardMaterial3D
var purple_fabric: StandardMaterial3D
var brass_gold: StandardMaterial3D
var ceramic_cream: StandardMaterial3D
var matte_lavender_wall: StandardMaterial3D
var plant_green: StandardMaterial3D
var neon_pink: StandardMaterial3D
var mat_floor_plank: StandardMaterial3D
var mat_purple_bottle: StandardMaterial3D
var mat_pot: StandardMaterial3D
var mat_card_art_red: StandardMaterial3D
var mat_card_art_dark: StandardMaterial3D
var built: bool = false

func _ready() -> void:
	if built:
		return
	_build_materials()
	_build_lounge()
	built = true

func _build_materials() -> void:
	matte_lavender_wall = _material(Color("#5b3d68"), Color.BLACK, 0.0)
	wood_dark = _material(Color("#5b2e22"), Color.BLACK, 0.0)
	purple_fabric = _material(Color("#6b4bbc"), Color.BLACK, 0.0)
	brass_gold = _material(Color("#ffc857"), Color("#ffc857"), 0.08)
	ceramic_cream = _material(Color("#e9d6f4"), Color.BLACK, 0.0)
	plant_green = _material(Color("#365436"), Color.BLACK, 0.0)
	neon_pink = _material(Color("#ff8db2"), Color("#ff8db2"), 0.8)

	mat_wall = matte_lavender_wall
	mat_wall_dark = _material(Color("#2d2340"), Color.BLACK, 0.0)
	mat_floor = _material(Color("#3a1d1c"), Color.BLACK, 0.0)
	mat_wood = wood_dark
	mat_plum = _material(Color("#2d2340"), Color.BLACK, 0.0)
	mat_fabric = purple_fabric
	mat_gold = brass_gold
	mat_glass = _material(Color(0.25, 0.18, 0.48, 0.58), Color("#6b4bbc"), 0.03)
	mat_city = _material(Color("#1f1831"), Color.BLACK, 0.0)
	mat_warm_light = _material(Color("#ffe9b3"), Color("#ffc857"), 0.42)
	mat_leaf = plant_green
	mat_ceramic = ceramic_cream
	mat_neon = neon_pink
	mat_floor_plank = _material(Color("#4b251f"), Color.BLACK, 0.0)
	mat_purple_bottle = _material(Color("#7d4b87"), Color.BLACK, 0.0)
	mat_pot = _material(Color("#7d4b4c"), Color.BLACK, 0.0)
	mat_card_art_red = _material(Color("#c45771"), Color.BLACK, 0.0)
	mat_card_art_dark = _material(Color("#21192e"), Color.BLACK, 0.0)

func _build_lounge() -> void:
	name = "TheLounge"
	_build_room_shell()
	_build_window_wall()
	_build_bar_counter()
	_build_lounge_corner()
	_build_background_tables()
	_build_wall_shelves()
	_build_plants()
	_build_card_identity_props()
	_build_pinaki_neon()
	_build_lighting()

func _build_room_shell() -> void:
	_add_box("DarkWoodFloor", Vector3(0.0, -0.82, 0.0), Vector3(10.8, 0.08, 9.6), mat_floor)
	_add_box("BackPlumWall", Vector3(0.0, 1.36, 4.15), Vector3(10.8, 4.35, 0.12), mat_wall)
	_add_box("LeftPlumWall", Vector3(-5.34, 1.36, 0.15), Vector3(0.12, 4.35, 8.0), mat_wall_dark)
	_add_box("RightPlumWall", Vector3(5.34, 1.36, 0.15), Vector3(0.12, 4.35, 8.0), mat_wall_dark)
	_add_box("LowCeiling", Vector3(0.0, 3.5, 0.15), Vector3(10.8, 0.12, 8.0), _material(Color("#3d2b50"), Color.BLACK, 0.0))

	for x in [-4.8, 4.8]:
		_add_column(Vector3(x, 1.18, 3.86), 0.16, 3.45, mat_plum)

	for index in range(12):
		var z: float = -3.95 + float(index) * 0.72
		var plank := _add_box("FloorPlank_%s" % index, Vector3(0.0, -0.755, z), Vector3(10.4, 0.012, 0.025), mat_floor_plank)
		plank.position.x += 0.08 if index % 2 == 0 else -0.08

func _build_window_wall() -> void:
	_add_arch_window(Vector3(-3.05, 1.25, 4.06), 1.35, 2.35)
	_add_arch_window(Vector3(0.0, 1.25, 4.06), 1.48, 2.45)
	_add_arch_window(Vector3(3.05, 1.25, 4.06), 1.35, 2.35)

	_add_city_layer(Vector3(-3.05, 0.58, 4.0), 1.05)
	_add_city_layer(Vector3(0.0, 0.58, 4.0), 1.12)
	_add_city_layer(Vector3(3.05, 0.58, 4.0), 1.05)

func _build_bar_counter() -> void:
	_add_box("BarCounterTop", Vector3(4.66, -0.18, 0.92), Vector3(0.46, 0.22, 3.45), mat_wood)
	_add_box("BarCounterFace", Vector3(4.84, -0.48, 0.92), Vector3(0.12, 0.6, 3.35), mat_plum)
	for index in range(5):
		var stool_z: float = -0.32 + float(index) * 0.62
		_add_stool(Vector3(4.16, -0.48, stool_z))
	_add_box("BackBarShelfLow", Vector3(5.06, 0.62, 0.1), Vector3(0.12, 0.08, 2.7), mat_gold)
	_add_box("BackBarShelfHigh", Vector3(5.06, 1.28, 0.1), Vector3(0.12, 0.08, 2.7), mat_gold)
	for shelf in [0, 1]:
		for index in range(6):
			var y: float = 0.82 if shelf == 0 else 1.48
			_add_bottle(Vector3(4.95, y, -1.08 + float(index) * 0.42), 0.42 + float(index % 2) * 0.08)

func _build_lounge_corner() -> void:
	_add_couch(Vector3(-3.55, -0.46, 2.5), 0.0)
	_add_low_round_table(Vector3(-2.45, -0.62, 2.05), 0.55)
	_add_lamp(Vector3(-4.55, -0.42, 2.95))
	_add_table_lamp(Vector3(-2.76, -0.1, 2.18), 0.78)
	_add_frame(Vector3(-4.78, 1.35, 1.95), "A")

func _build_background_tables() -> void:
	_add_low_round_table(Vector3(-2.15, -0.62, 3.15), 0.48)
	_add_low_round_table(Vector3(2.12, -0.62, 3.12), 0.48)
	for center in [Vector3(-2.15, -0.62, 3.15), Vector3(2.12, -0.62, 3.12)]:
		for offset in [Vector3(-0.58, 0.0, 0.0), Vector3(0.58, 0.0, 0.0), Vector3(0.0, 0.0, 0.58)]:
			_add_chair(center + offset, center)

func _build_wall_shelves() -> void:
	_add_shelf(Vector3(-4.86, 1.05, -1.35), 1.35)
	_add_shelf(Vector3(-4.86, 1.62, -1.35), 1.15)
	_add_shelf(Vector3(2.95, 1.12, 4.0), 1.25)
	_add_shelf(Vector3(3.95, 1.58, 4.0), 1.05)

func _build_plants() -> void:
	_add_large_plant(Vector3(-4.65, -0.62, 3.45), 1.25)
	_add_large_plant(Vector3(4.5, -0.62, 3.35), 1.08)
	_add_small_plant(Vector3(-4.85, -0.62, -2.65), 0.92)
	_add_small_plant(Vector3(4.85, -0.62, -2.45), 0.92)

func _build_card_identity_props() -> void:
	_add_card_art_frame(Vector3(1.82, 1.54, 4.0), "♠", mat_card_art_dark)
	_add_card_art_frame(Vector3(2.38, 1.54, 4.0), "♥", mat_card_art_red)
	_add_decor_card_box(Vector3(4.54, -0.02, 1.88), Vector3(0.0, 0.0, 90.0))
	_add_decor_card_box(Vector3(-4.82, 1.84, -1.08), Vector3(0.0, 0.0, 0.0))

func _build_pinaki_neon() -> void:
	var sign_back := _add_box("PinakiNeonBackPlate", Vector3(-1.58, 1.6, 4.02), Vector3(1.55, 0.78, 0.035), _material(Color("#3d2b50"), Color.BLACK, 0.0))
	sign_back.rotation_degrees.z = -1.5
	var label := Label3D.new()
	label.name = "PinakiNeonSign"
	label.text = "Pinaki"
	label.font_size = 72
	label.outline_size = 7
	label.outline_modulate = Color("#5b3d68")
	label.modulate = Color("#ff8db2")
	label.position = Vector3(-1.58, 1.62, 3.965)
	label.rotation_degrees = Vector3(0, 180, 0)
	add_child(label)
	var glow := OmniLight3D.new()
	glow.name = "PinakiNeonGlow"
	glow.light_color = Color("#ff8db2")
	glow.light_energy = 0.42
	glow.omni_range = 2.2
	glow.shadow_enabled = false
	glow.position = Vector3(-1.58, 1.55, 3.2)
	add_child(glow)

func _build_lighting() -> void:
	for x in [-2.8, 0.0, 2.8]:
		_add_pendant(Vector3(x, 2.72, 1.55), 0.68)
	_add_pendant(Vector3(3.9, 2.62, -0.9), 0.46)
	_add_pendant(Vector3(-3.9, 2.62, 2.45), 0.46)

	var table_fill := OmniLight3D.new()
	table_fill.name = "GameplayTableWarmFill"
	table_fill.light_color = Color("#ffe9b3")
	table_fill.light_energy = 0.72
	table_fill.omni_range = 4.0
	table_fill.shadow_enabled = false
	table_fill.position = Vector3(0.0, 2.0, 0.08)
	add_child(table_fill)

	var purple_fill := DirectionalLight3D.new()
	purple_fill.name = "SoftPurpleRoomFill"
	purple_fill.light_color = Color("#d9b8e8")
	purple_fill.light_energy = 0.18
	purple_fill.shadow_enabled = false
	purple_fill.rotation_degrees = Vector3(-38.0, 24.0, 0.0)
	add_child(purple_fill)

func _add_arch_window(window_position: Vector3, width: float, height: float) -> void:
	_add_box("WindowGlass", window_position + Vector3(0.0, -0.15, 0.0), Vector3(width, height * 0.72, 0.035), mat_glass)
	var arch := MeshInstance3D.new()
	var arch_mesh := CylinderMesh.new()
	arch_mesh.top_radius = width * 0.5
	arch_mesh.bottom_radius = width * 0.5
	arch_mesh.height = 0.04
	arch_mesh.radial_segments = 24
	arch.mesh = arch_mesh
	arch.material_override = mat_glass
	arch.position = window_position + Vector3(0.0, height * 0.36, 0.0)
	arch.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	add_child(arch)

	_add_box("WindowFrameLeft", window_position + Vector3(-width * 0.5, -0.2, -0.04), Vector3(0.07, height * 0.83, 0.08), mat_gold)
	_add_box("WindowFrameRight", window_position + Vector3(width * 0.5, -0.2, -0.04), Vector3(0.07, height * 0.83, 0.08), mat_gold)
	_add_box("WindowSill", window_position + Vector3(0.0, -height * 0.5, -0.04), Vector3(width + 0.28, 0.1, 0.2), mat_gold)
	_add_box("WindowMullionVertical", window_position + Vector3(0.0, -0.2, -0.05), Vector3(0.045, height * 0.72, 0.075), mat_gold)
	_add_box("WindowMullionHorizontal", window_position + Vector3(0.0, 0.08, -0.05), Vector3(width * 0.84, 0.045, 0.075), mat_gold)

func _add_city_layer(layer_position: Vector3, layer_scale: float) -> void:
	for index in range(7):
		var height: float = (0.28 + float(index % 3) * 0.16) * layer_scale
		var width: float = 0.12 * layer_scale
		var x: float = -0.42 * layer_scale + float(index) * 0.14 * layer_scale
		_add_box("CitySilhouette_%s" % index, layer_position + Vector3(x, -0.45 + height * 0.5, -0.035), Vector3(width, height, 0.025), mat_city)
		if index % 2 == 0:
			_add_box("CityWarmWindow_%s" % index, layer_position + Vector3(x, -0.38 + height * 0.5, -0.055), Vector3(width * 0.36, 0.035, 0.018), mat_warm_light)

func _add_pendant(light_position: Vector3, energy: float) -> void:
	var stem := _add_cylinder("PendantStem", light_position + Vector3(0.0, 0.25, 0.0), 0.018, 0.5, mat_gold)
	stem.rotation_degrees = Vector3.ZERO
	var shade := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.26
	shade_mesh.bottom_radius = 0.38
	shade_mesh.height = 0.22
	shade_mesh.radial_segments = 22
	shade.mesh = shade_mesh
	shade.material_override = mat_plum
	shade.position = light_position
	add_child(shade)
	var bulb := MeshInstance3D.new()
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.11
	bulb_mesh.height = 0.14
	bulb_mesh.radial_segments = 12
	bulb_mesh.rings = 6
	bulb.mesh = bulb_mesh
	bulb.material_override = mat_warm_light
	bulb.position = light_position + Vector3(0.0, -0.12, 0.0)
	add_child(bulb)
	var glow := OmniLight3D.new()
	glow.name = "PendantWarmLight"
	glow.light_color = Color("#ffe0a0")
	glow.light_energy = energy
	glow.omni_range = 2.0
	glow.shadow_enabled = false
	glow.position = bulb.position
	add_child(glow)

func _add_shelf(shelf_position: Vector3, shelf_width: float) -> void:
	_add_box("WallShelf", shelf_position, Vector3(0.12 if abs(shelf_position.x) > 4.0 else shelf_width, 0.08, shelf_width if abs(shelf_position.x) > 4.0 else 0.14), mat_wood)
	for index in range(4):
		var offset: Vector3
		if abs(shelf_position.x) > 4.0:
			offset = Vector3(0.0, 0.17, -shelf_width * 0.35 + float(index) * shelf_width * 0.22)
		else:
			offset = Vector3(-shelf_width * 0.35 + float(index) * shelf_width * 0.22, 0.17, 0.0)
		if index % 2 == 0:
			_add_book_stack(shelf_position + offset)
		else:
			_add_bottle(shelf_position + offset, 0.28)
	if shelf_width > 1.2:
		var plant_offset := Vector3(0.0, 0.18, shelf_width * 0.33) if abs(shelf_position.x) > 4.0 else Vector3(shelf_width * 0.33, 0.18, 0.0)
		_add_small_plant(shelf_position + plant_offset, 0.38)

func _add_book_stack(stack_position: Vector3) -> void:
	for index in range(3):
		_add_box("TinyBook_%s" % index, stack_position + Vector3(0.0, float(index) * 0.045, 0.0), Vector3(0.18, 0.035, 0.12), [mat_plum, mat_gold, mat_wall][index % 3])

func _add_bottle(bottle_position: Vector3, bottle_height: float) -> void:
	_add_cylinder("PurpleDecorBottle", bottle_position, 0.055, bottle_height, mat_purple_bottle)
	_add_cylinder("BottleNeck", bottle_position + Vector3(0.0, bottle_height * 0.5 + 0.05, 0.0), 0.028, 0.1, mat_gold)

func _add_stool(stool_position: Vector3) -> void:
	_add_cylinder("BarStoolSeat", stool_position + Vector3(0.0, 0.28, 0.0), 0.18, 0.06, mat_fabric)
	_add_cylinder("BarStoolLeg", stool_position, 0.035, 0.58, mat_gold)

func _add_low_round_table(table_position: Vector3, radius: float) -> void:
	_add_cylinder("BackgroundRoundTableTop", table_position + Vector3(0.0, 0.42, 0.0), radius, 0.08, mat_plum)
	_add_cylinder("BackgroundRoundTableLeg", table_position + Vector3(0.0, 0.16, 0.0), 0.06, 0.42, mat_gold)
	_add_candle(table_position + Vector3(0.0, 0.52, 0.0), 0.85)

func _add_chair(chair_position: Vector3, look_target: Vector3) -> void:
	var seat := _add_box("BackgroundChairSeat", chair_position + Vector3(0.0, 0.22, 0.0), Vector3(0.45, 0.12, 0.42), mat_fabric)
	var back := _add_box("BackgroundChairBack", chair_position + Vector3(0.0, 0.55, 0.18), Vector3(0.45, 0.62, 0.1), mat_fabric)
	seat.look_at(Vector3(look_target.x, seat.global_position.y, look_target.z), Vector3.UP)
	back.look_at(Vector3(look_target.x, back.global_position.y, look_target.z), Vector3.UP)

func _add_couch(couch_position: Vector3, rotation_y: float) -> void:
	var base := _add_box("LoungeCouchBase", couch_position + Vector3(0.0, 0.22, 0.0), Vector3(1.35, 0.26, 0.58), mat_fabric)
	var back := _add_box("LoungeCouchBack", couch_position + Vector3(0.0, 0.62, 0.26), Vector3(1.35, 0.72, 0.14), mat_fabric)
	var left_arm := _add_box("LoungeCouchArmL", couch_position + Vector3(-0.75, 0.4, 0.0), Vector3(0.14, 0.48, 0.58), mat_fabric)
	var right_arm := _add_box("LoungeCouchArmR", couch_position + Vector3(0.75, 0.4, 0.0), Vector3(0.14, 0.48, 0.58), mat_fabric)
	for node in [base, back, left_arm, right_arm]:
		node.rotation_degrees.y = rotation_y

func _add_lamp(lamp_position: Vector3) -> void:
	_add_cylinder("FloorLampStem", lamp_position + Vector3(0.0, 0.55, 0.0), 0.026, 1.1, mat_gold)
	var shade := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.22
	shade_mesh.bottom_radius = 0.32
	shade_mesh.height = 0.28
	shade_mesh.radial_segments = 18
	shade.mesh = shade_mesh
	shade.material_override = mat_warm_light
	shade.position = lamp_position + Vector3(0.0, 1.18, 0.0)
	add_child(shade)

func _add_table_lamp(lamp_position: Vector3, lamp_scale: float) -> void:
	_add_cylinder("SmallTableLampBase", lamp_position, 0.09 * lamp_scale, 0.05 * lamp_scale, mat_gold)
	_add_cylinder("SmallTableLampStem", lamp_position + Vector3(0.0, 0.16 * lamp_scale, 0.0), 0.02 * lamp_scale, 0.3 * lamp_scale, mat_gold)
	var shade := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.12 * lamp_scale
	shade_mesh.bottom_radius = 0.2 * lamp_scale
	shade_mesh.height = 0.18 * lamp_scale
	shade_mesh.radial_segments = 14
	shade.mesh = shade_mesh
	shade.material_override = mat_warm_light
	shade.position = lamp_position + Vector3(0.0, 0.34 * lamp_scale, 0.0)
	add_child(shade)

func _add_candle(candle_position: Vector3, candle_scale: float) -> void:
	_add_cylinder("CeramicCandle", candle_position, 0.04 * candle_scale, 0.12 * candle_scale, mat_ceramic)
	var flame := MeshInstance3D.new()
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.035 * candle_scale
	flame_mesh.height = 0.052 * candle_scale
	flame_mesh.radial_segments = 8
	flame_mesh.rings = 4
	flame.mesh = flame_mesh
	flame.material_override = mat_warm_light
	flame.position = candle_position + Vector3(0.0, 0.085 * candle_scale, 0.0)
	flame.scale = Vector3(0.7, 1.18, 0.7)
	add_child(flame)

func _add_frame(frame_position: Vector3, text: String) -> void:
	_add_box("WallFrameGold", frame_position, Vector3(0.52, 0.68, 0.035), mat_gold)
	_add_box("WallFrameArt", frame_position + Vector3(0.0, 0.0, -0.02), Vector3(0.42, 0.56, 0.03), mat_ceramic)
	var label := Label3D.new()
	label.text = text
	label.font_size = 52
	label.outline_size = 3
	label.modulate = Color("#5b3d68")
	label.position = frame_position + Vector3(0.0, 0.0, -0.05)
	label.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	add_child(label)

func _add_card_art_frame(frame_position: Vector3, symbol: String, symbol_material: Material) -> void:
	_add_box("CardArtworkFrame", frame_position, Vector3(0.42, 0.58, 0.035), mat_gold)
	_add_box("CardArtworkPaper", frame_position + Vector3(0.0, 0.0, -0.02), Vector3(0.32, 0.46, 0.03), mat_ceramic)
	var label := Label3D.new()
	label.name = "SuitArtwork"
	label.text = symbol
	label.font_size = 42
	label.outline_size = 2
	var standard_material := symbol_material as StandardMaterial3D
	label.modulate = standard_material.albedo_color if standard_material != null else Color("#2d2340")
	label.position = frame_position + Vector3(0.0, 0.0, -0.055)
	label.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	add_child(label)

func _add_decor_card_box(box_position: Vector3, box_rotation: Vector3) -> void:
	var box := _add_box("DecorCardBox", box_position, Vector3(0.34, 0.08, 0.22), mat_plum)
	box.rotation_degrees = box_rotation
	var lid := _add_box("DecorCardBoxGoldLid", box_position + Vector3(0.0, 0.052, 0.0), Vector3(0.28, 0.018, 0.16), mat_gold)
	lid.rotation_degrees = box_rotation
	var card := _add_box("DecorSingleCard", box_position + Vector3(0.16, 0.075, 0.02), Vector3(0.14, 0.01, 0.2), mat_ceramic)
	card.rotation_degrees = box_rotation + Vector3(0.0, 0.0, 8.0)

func _add_large_plant(plant_position: Vector3, plant_scale: float) -> void:
	_add_plant(plant_position, plant_scale, 7)

func _add_small_plant(plant_position: Vector3, plant_scale: float) -> void:
	_add_plant(plant_position, plant_scale, 4)

func _add_plant(plant_position: Vector3, plant_scale: float, leaf_count: int) -> void:
	_add_cylinder("PlantPot", plant_position + Vector3(0.0, 0.1, 0.0), 0.16 * plant_scale, 0.24 * plant_scale, mat_pot)
	for index in range(leaf_count):
		var leaf := MeshInstance3D.new()
		var leaf_mesh := CapsuleMesh.new()
		leaf_mesh.radius = 0.045 * plant_scale
		leaf_mesh.height = 0.48 * plant_scale
		leaf_mesh.radial_segments = 8
		leaf.mesh = leaf_mesh
		leaf.material_override = mat_leaf
		leaf.position = plant_position + Vector3(0.0, 0.42 * plant_scale, 0.0)
		leaf.rotation_degrees = Vector3(28.0 + float(index % 3) * 8.0, float(index) * 51.0, 22.0)
		add_child(leaf)

func _add_column(column_position: Vector3, radius: float, height: float, material: Material) -> void:
	_add_cylinder("RoundedWallColumn", column_position, radius, height, material)
	_add_cylinder("ColumnGoldCapTop", column_position + Vector3(0.0, height * 0.5, 0.0), radius * 1.25, 0.08, mat_gold)
	_add_cylinder("ColumnGoldCapBottom", column_position + Vector3(0.0, -height * 0.5, 0.0), radius * 1.25, 0.08, mat_gold)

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

func _add_cylinder(node_name: String, cylinder_position: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	node.mesh = mesh
	node.material_override = material
	node.position = cylinder_position
	add_child(node)
	return node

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
