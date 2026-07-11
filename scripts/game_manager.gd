extends Node3D
class_name GameManager

signal round_finished(result: Dictionary)

const CARD_SCENE: PackedScene = preload("res://scenes/Card3D.tscn")
const TABLE_SCENE: PackedScene = preload("res://scenes/table/PinakiTable.tscn")
const ROOM_SCENE: PackedScene = preload("res://scenes/environments/TheLounge.tscn")
const PINAKI_CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/PinakiCharacter.tscn")
const LILA_CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/LilaCharacter.tscn")
const BRUNO_CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/BrunoCharacter.tscn")
const OLLIE_CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/OllieCharacter.tscn")
const MISTY_CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/MistyCharacter.tscn")
const MIRA_SCENE: PackedScene = preload("res://scenes/characters/Mira.tscn")
const LUMO_SCENE: PackedScene = preload("res://scenes/characters/Lumo.tscn")
const PIKO_SCENE: PackedScene = preload("res://scenes/characters/Piko.tscn")
const SOLI_SCENE: PackedScene = preload("res://scenes/characters/Soli.tscn")
const PLAYER_SEAT_SCENE: PackedScene = preload("res://scenes/PlayerSeat.tscn")
const DECK_PILE_SCENE: PackedScene = preload("res://scenes/DeckPile.tscn")
const DISCARD_PILE_SCENE: PackedScene = preload("res://scenes/DiscardPile.tscn")
const MELD_AREA_SCENE: PackedScene = preload("res://scenes/MeldArea.tscn")
const PINAKI_EFFECT_SCENE: PackedScene = preload("res://scenes/PinakiEffect.tscn")
const SCREEN_MANAGER_SCRIPT: GDScript = preload("res://scripts/ui/screen_manager.gd")
const GAME_SESSION_CONFIG_SCRIPT: GDScript = preload("res://scripts/session/game_session_config.gd")
const MOCK_LOBBY_MANAGER_SCRIPT: GDScript = preload("res://scripts/session/mock_lobby_manager.gd")
const BOT_AI_SCRIPT: GDScript = preload("res://scripts/bot_ai.gd")
const AUDIO_MANAGER_SCRIPT: GDScript = preload("res://scripts/audio/audio_manager.gd")
const SUIT_ICON_SCRIPT: GDScript = preload("res://scripts/ui/suit_icon.gd")
const CHARACTER_PROFILE_SCRIPT: GDScript = preload("res://resources/characters/character_profile.gd")
const RELEASE_CANDIDATE_VERSION: String = "Release Candidate v1"
const DEBUG_CAMERA_LOGS: bool = false

var players: Array[PlayerState] = []
var deck: Array[Dictionary] = []
var discard_pile: Array[Dictionary] = []
var melds: Array[Dictionary] = []
var selected_cards: Array[CardInteraction] = []
var selected_hand_indices: Array[int] = []
var hand_nodes: Array[CardInteraction] = []
var discard_nodes: Array[CardInteraction] = []
var pending_discard_index: int = -1
var cut_card: Dictionary = {}
var meld_counter: int = 0
var turn: TurnManager = TurnManager.new()
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var suggestions_panel_has_content: bool = false

var camera: Camera3D
var table_root: Node3D
var seat_root: Node3D
var card_root: Node3D
var hand_root: Node3D
var pile_root: Node3D
var meld_root: Node3D
var effect_root: Node3D
var status_label: Label
var hint_label: Label
var status_panel: PanelContainer
var hand_panel: PanelContainer
var suggestion_panel: PanelContainer
var menu_button: Button
var reset_button: Button
var turn_indicator: MeshInstance3D
var deck_anchor: Node3D
var discard_anchor: Node3D
var deck_input_area: Area3D
var discard_input_area: Area3D

var mat_table: StandardMaterial3D
var mat_plum: StandardMaterial3D
var mat_cream: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_lilac: StandardMaterial3D
var mat_debug: StandardMaterial3D
var mat_wall: StandardMaterial3D
var mat_dusty_purple: StandardMaterial3D
var mat_pastel_green: StandardMaterial3D
var mat_pastel_yellow: StandardMaterial3D
var mat_pastel_blue: StandardMaterial3D
var mat_pastel_pink: StandardMaterial3D
var mat_hand_skin: StandardMaterial3D
var mat_wood: StandardMaterial3D
var mat_sage: StandardMaterial3D
var mat_glow_cream: StandardMaterial3D
var mat_card_back: StandardMaterial3D
var mat_soft_plum: StandardMaterial3D

enum AppScreen { SPLASH, MAIN_MENU, CREATE_ROOM, JOIN_ROOM, LOBBY, MATCH_READY, GAME, ROUND_RESULT, MATCH_RESULT }

var app_screen: AppScreen = AppScreen.SPLASH
var screen_manager: RefCounted = SCREEN_MANAGER_SCRIPT.new()
var session_config: RefCounted = GAME_SESSION_CONFIG_SCRIPT.new()
var mock_lobby: RefCounted = MOCK_LOBBY_MANAGER_SCRIPT.new()
var menu_canvas: CanvasLayer
var menu_root: Control
var gameplay_canvas: CanvasLayer
var gameplay_root: Control
var hand_scroll: ScrollContainer
var hand_strip: HBoxContainer
var hand_fan_area: Control
var sort_button: Button
var selected_count_label: Label
var score_label: Label
var opponent_labels_box: Control
var suggestions_strip: HBoxContainer
var pause_overlay: Control
var discard_viewer: Control
var discard_preview_label: Button
var action_log_panel: PanelContainer
var action_log_box: VBoxContainer
var draw_button: Button
var take_button: Button
var meld_button: Button
var extend_button: Button
var discard_button: Button
var meld_zoom_overlay: Control
var meld_buttons_layer: Control
var meld_board_layer: Control
var meld_board_zones: Dictionary = {}
var meld_board_rows: Dictionary = {}
var center_discard_card: Button
var center_discard_stack: Control
var feedback_layer: Control
var audio_debug_panel: Control
var action_log_expanded: bool = false
var action_log: Array[String] = []
var match_scores: Dictionary = {}
var round_history: Array[Dictionary] = []
var last_round_result: Dictionary = {}
var win_presentation_overlay: Control
var win_presentation_skip_enabled: bool = false
var win_presentation_skip_requested: bool = false
var pending_quick_player_count: int = 4
var selected_discard_viewer_index: int = -1
var ui_theme: Theme
var join_code_field: LineEdit
var toast_label: Label
var countdown_label: Label
var team_a_score: int = 0
var team_b_score: int = 0
var audio_hooks: Dictionary = {}
var audio_manager: Node
var is_local_bot_game: bool = true
var bot_ai: RefCounted = BOT_AI_SCRIPT.new()
var round_finish_in_progress: bool = false
var round_completed: bool = false
var round_finished_signal_emitted: bool = false
var winning_player_index: int = -1
var camera_base_position: Vector3 = Vector3(0.0, 1.48, -5.12)
var camera_base_target: Vector3 = Vector3(0.0, 0.30, -0.02)
var camera_yaw: float = 0.0
var camera_pitch: float = 0.0
var camera_zoom: float = 0.0
var camera_focus_offset: Vector3 = Vector3.ZERO
var camera_dragging: bool = false
var camera_drag_start: Vector2 = Vector2.ZERO
var camera_last_pointer: Vector2 = Vector2.ZERO
var last_click_msec: int = 0
var drag_card_index: int = -1
var drag_card_start: Vector2 = Vector2.ZERO
var hand_drag_pointer: Vector2 = Vector2.ZERO
var hand_drag_press_msec: int = 0
var hand_dragging: bool = false
var hand_insert_index: int = -1
var suppress_hand_click_until_msec: int = 0
var camera_debug_logged: bool = false
var current_player_count: int = 4
var extend_target_mode: bool = false
var legal_extend_targets: Array[int] = []
var last_hud_viewport_size: Vector2 = Vector2.ZERO
var screen_anchor_update_timer: float = 0.0

func _ready() -> void:
	rng.randomize()
	Engine.max_fps = 60
	_make_materials()
	ui_theme = _build_pinaki_theme()
	_build_scene_shell()
	start_local_round(4)
	_build_audio_hooks()
	_build_audio_manager()
	_build_menu_layer()
	_show_splash()

func _build_audio_manager() -> void:
	audio_manager = AUDIO_MANAGER_SCRIPT.new()
	audio_manager.name = "AudioManager"
	add_child(audio_manager)

func _process(_delta: float) -> void:
	_update_active_hand_mouse_drag()
	_update_responsive_hud_if_needed()
	if camera != null:
		_update_keyboard_camera(_delta)
		_apply_camera_pose()
		if DEBUG_CAMERA_LOGS and not camera_debug_logged:
			camera_debug_logged = true
			_debug_camera_forward_hit()
	screen_anchor_update_timer += _delta
	for seat in seat_root.get_children():
		var idle_phase: float = float(Time.get_ticks_msec()) * 0.00125 + float(seat.get_index()) * 0.77
		seat.position.y = 0.32 + sin(idle_phase) * 0.009
		seat.rotation_degrees.z = sin(idle_phase * 0.72) * 0.45
	if screen_anchor_update_timer >= 0.08:
		screen_anchor_update_timer = 0.0
		_position_opponent_labels()
		_position_meld_buttons()

func _input(event: InputEvent) -> void:
	if _handle_presentation_skip_input(event):
		get_viewport().set_input_as_handled()
		return
	if _handle_hand_drag_input(event):
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if _is_menu_visible_or_paused():
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			if _handle_table_pointer_press(mouse_event.position):
				get_viewport().set_input_as_handled()
				return
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			camera_dragging = mouse_event.pressed
			camera_last_pointer = mouse_event.position
			if mouse_event.pressed:
				var now: int = Time.get_ticks_msec()
				if now - last_click_msec < 320:
					reset_camera_view()
				last_click_msec = now
		elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP and mouse_event.pressed:
			camera_zoom = clampf(camera_zoom - 0.1, -0.35, 0.28)
		elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN and mouse_event.pressed:
			camera_zoom = clampf(camera_zoom + 0.1, -0.35, 0.28)
	elif event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_R:
			reset_camera_view()
		elif key_event.pressed and not key_event.echo and key_event.keycode == KEY_F9:
			_toggle_audio_debug_panel()
	elif event is InputEventMouseMotion and camera_dragging:
		var motion := event as InputEventMouseMotion
		_update_camera_drag(motion.position)
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _handle_table_pointer_press(touch.position):
			get_viewport().set_input_as_handled()
			return
		camera_dragging = touch.pressed
		camera_last_pointer = touch.position
		if touch.pressed:
			var now_touch: int = Time.get_ticks_msec()
			if now_touch - last_click_msec < 320:
				reset_camera_view()
			last_click_msec = now_touch
	elif event is InputEventScreenDrag and camera_dragging:
		var drag := event as InputEventScreenDrag
		_update_camera_drag(drag.position)

func _handle_table_pointer_press(screen_position: Vector2) -> bool:
	if camera == null or deck_anchor == null or discard_anchor == null:
		return false
	var origin: Vector3 = camera.project_ray_origin(screen_position)
	var direction: Vector3 = camera.project_ray_normal(screen_position)
	if absf(direction.y) < 0.001:
		return false
	var table_input_y: float = deck_anchor.global_position.y + 0.08
	var distance: float = (table_input_y - origin.y) / direction.y
	if distance <= 0.0:
		return false
	var hit: Vector3 = origin + direction * distance
	var deck_position: Vector3 = deck_anchor.global_position
	var discard_position: Vector3 = discard_anchor.global_position
	var deck_distance: float = Vector2(hit.x - deck_position.x, hit.z - deck_position.z).length()
	var discard_distance: float = Vector2(hit.x - discard_position.x, hit.z - discard_position.z).length()
	if deck_distance <= 0.55 and deck_distance <= discard_distance:
		if DEBUG_CAMERA_LOGS:
			print("Table pointer hit DeckPile via manual camera projection")
		draw_from_deck()
		return true
	if discard_distance <= 0.55:
		if DEBUG_CAMERA_LOGS:
			print("Table pointer hit DiscardPile via manual camera projection")
		_show_discard_viewer()
		return true
	return false

func start_local_round(player_count: int, animate_deal: bool = false) -> void:
	players.clear()
	current_player_count = clampi(player_count, 2, 4)
	var safe_player_count: int = current_player_count
	for seat in range(safe_player_count):
		var player_name: String = "You"
		if seat == 1:
			player_name = "Bot 1"
		elif seat == 2:
			player_name = "Bot 2"
		elif seat == 3:
			player_name = "Bot 3"
		players.append(PlayerState.new("p%s" % [seat + 1], player_name, seat))

	var cut: Dictionary = DeckManager.cut_deck(DeckManager.shuffled_deck(), rng.randi_range(10, 84))
	deck.clear()
	deck.assign(cut["deck"])
	cut_card = cut["cut_card"]
	discard_pile.clear()
	melds.clear()
	action_log.clear()
	selected_cards.clear()
	selected_hand_indices.clear()
	pending_discard_index = -1
	meld_counter = 0
	round_finish_in_progress = false
	round_completed = false
	round_finished_signal_emitted = false
	winning_player_index = -1
	turn.configure(players.size())
	if animate_deal:
		_render_everything()
		_set_hint("Dealing cards...")
		_add_action_log("Dealing %s-player local game." % safe_player_count)
		_deal_initial_cards_async()
	else:
		_deal_initial_cards_instant()
		_begin_player_turn()

func _deal_initial_cards_instant() -> void:
	for card_count in range(18):
		for player in players:
			if not deck.is_empty():
				player.hand.append(deck.pop_front())
	discard_pile.clear()
	if not deck.is_empty():
		discard_pile.append(deck.pop_front())
	_auto_sort_player_hand(false)
	_render_everything()

func _deal_initial_cards_async() -> void:
	await get_tree().create_timer(0.15).timeout
	for card_count in range(18):
		for player_index in range(players.size()):
			if deck.is_empty():
				break
			players[player_index].hand.append(deck.pop_front())
		if card_count % 3 == 2:
			_render_everything()
			await get_tree().create_timer(0.035).timeout
	discard_pile.clear()
	if not deck.is_empty():
		discard_pile.append(deck.pop_front())
	_add_action_log("Initial discard: %s" % CardData.label(discard_pile.back()))
	_auto_sort_player_hand(false)
	_begin_player_turn()

func _begin_player_turn() -> void:
	_render_everything()
	_update_suggestions()
	_set_hint("Draw or take to start your turn.")

func draw_from_deck() -> void:
	if not turn.can_draw() or deck.is_empty() or turn.current_player_index != 0:
		if audio_manager != null:
			audio_manager.play_ui("disabled_button")
		_set_hint("You can draw only at the start of your turn.")
		return
	_focus_camera(Vector3(-0.52, 0.25, -0.08))
	if audio_manager != null:
		audio_manager.play_card("draw_from_deck", deck_anchor.global_position)
	var card: Dictionary = deck.pop_front()
	var actor: CardInteraction = _spawn_card(card, false, "draw")
	card_root.add_child(actor)
	actor.global_position = Vector3(-0.52, 0.6, -0.08)
	actor.rotation_degrees = Vector3(0, 10, 0)
	if CardData.is_pinaki(card):
		await _play_pinaki_card(actor, card)
	else:
		actor.set_face_up(true)
		await actor.animate_to(HandLayout.card_transform(players[0].hand.size(), players[0].hand.size() + 1, false), 0.28)
		_burst_sparkles(Vector2(0.43, 0.42))
	players[0].hand.append(card)
	_add_action_log("You drew from deck%s" % (" and hit PİNAKİ" if CardData.is_pinaki(card) else ""))
	turn.after_draw()
	_render_everything()
	_update_suggestions()
	_show_table_feedback("Drew card", Vector2(0.5, 0.42), Color("#f2c268"))
	_set_hint("Draw complete. Open melds or discard.")

func discard_selected() -> void:
	if round_finish_in_progress or round_completed or not turn.can_use_cards() or selected_hand_indices.is_empty():
		if audio_manager != null:
			audio_manager.play_ui("disabled_button")
		return
	selected_hand_indices.sort()
	var hand_index: int = selected_hand_indices[0]
	if hand_index < 0 or hand_index >= players[0].hand.size():
		selected_hand_indices.clear()
		_render_hand(false)
		return
	var card: Dictionary = players[0].hand[hand_index]
	if not players[0].remove_card(card):
		return
	selected_cards.clear()
	selected_hand_indices.clear()
	var discard_actor: CardInteraction = _spawn_card(card, true, "discard_flight")
	card_root.add_child(discard_actor)
	discard_actor.global_position = camera.global_position + (-camera.global_transform.basis.z * 1.1) + Vector3(0.0, -0.22, 0.0)
	discard_actor.rotation_degrees = Vector3(-54, 0, 0)
	discard_pile.append(card)
	if audio_manager != null:
		audio_manager.play_card("discard_flick", discard_anchor.global_position)
	_add_action_log("You discarded %s" % CardData.label(card))
	_focus_camera(Vector3(0.62, 0.25, -0.08))
	await discard_actor.animate_to(Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(rng.randf_range(-12, 12)), 0)), discard_anchor.global_position + Vector3(0.04, 0.22, 0.04)), 0.22)
	discard_actor.queue_free()
	_burst_sparkles(Vector2(0.57, 0.43))
	if await _try_finish_round_for_player(0):
		_render_everything()
		return
	turn.end_turn()
	turn.next_turn()
	await _run_bot_turns()
	if round_finish_in_progress or round_completed or turn.is_round_closing():
		return
	_render_everything()
	_update_suggestions()
	_set_hint("Draw or take to start your turn.")

func sort_hand_by_suit() -> void:
	players[0].hand = DeckManager.sort_by_suit(players[0].hand)
	selected_cards.clear()
	selected_hand_indices.clear()
	_animate_hand_to_current_order()
	_update_suggestions()
	_set_hint("Hand sorted by suit.")

func sort_hand_by_rank() -> void:
	players[0].hand = DeckManager.sort_by_rank(players[0].hand)
	selected_cards.clear()
	selected_hand_indices.clear()
	_animate_hand_to_current_order()
	_update_suggestions()
	_set_hint("Hand sorted by rank.")

func auto_sort_hand() -> void:
	_auto_sort_player_hand(true)
	_add_action_log("You auto-sorted your hand.")
	if audio_manager != null:
		audio_manager.play_card("sort_hand", camera.global_position)
	_set_hint("Sorted by suit, high-to-low. Pinaki cards grouped.")

func _auto_sort_player_hand(animated: bool) -> void:
	if players.is_empty():
		return
	players[0].hand.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_pinaki: bool = CardData.is_pinaki(a)
		var b_pinaki: bool = CardData.is_pinaki(b)
		if a_pinaki != b_pinaki:
			return not a_pinaki
		var suit_order: Dictionary = {"spades": 0, "hearts": 1, "diamonds": 2, "clubs": 3}
		var suit_a: int = int(suit_order.get(String(a.get("suit", "")), 99))
		var suit_b: int = int(suit_order.get(String(b.get("suit", "")), 99))
		if suit_a != suit_b:
			return suit_a < suit_b
		return CardData.rank_value(a) > CardData.rank_value(b)
	)
	selected_cards.clear()
	selected_hand_indices.clear()
	if animated:
		_animate_hand_to_current_order()
	else:
		_render_hand(false)
	_update_suggestions()

func move_selected_card(direction: int) -> void:
	if selected_hand_indices.size() != 1:
		_set_hint("Select one card to move manually.")
		return
	var index: int = selected_hand_indices[0]
	if index == -1:
		return
	var card: Dictionary = players[0].hand[index]
	var next_index: int = clampi(index + direction, 0, players[0].hand.size() - 1)
	if next_index == index:
		return
	players[0].hand.remove_at(index)
	players[0].hand.insert(next_index, card)
	selected_cards.clear()
	selected_hand_indices.clear()
	_animate_hand_to_current_order()
	_update_suggestions()
	_set_hint("Card moved manually.")

func open_selected_meld() -> void:
	if round_finish_in_progress or round_completed:
		return
	if selected_hand_indices.size() < 3:
		_set_hint("Select at least 3 cards for a meld.")
		return
	var cards: Array[Dictionary] = _selected_card_data()
	var validation: Dictionary = MeldValidator.validate(cards)
	if not bool(validation.get("valid", false)):
		_set_hint(String(validation.get("reason", "Invalid meld.")))
		return
	cards = _ordered_meld_cards(cards, validation)
	for card in cards:
		players[0].remove_card(card)
	meld_counter += 1
	melds.append({
		"id": "meld_%s" % meld_counter,
		"owner_id": players[0].id,
		"owner_seat": players[0].seat,
		"team_id": players[0].team_id,
		"cards": cards,
		"meta": validation,
	})
	if audio_manager != null:
		audio_manager.play_gameplay("open_meld", _player_meld_position(0, 0, 0))
	await _play_meld_open_feedback("MELD OPENED", cards, 0)
	await _animate_selected_to_table(players[0].team_id, melds.size() - 1)
	_add_action_log("You opened %s" % _compact_cards_text(cards))
	selected_cards.clear()
	selected_hand_indices.clear()
	turn.require_discard()
	_render_everything()
	_update_suggestions()
	if await _try_finish_round_for_player(0):
		return
	_set_hint("Meld opened. Discard exactly one card.")

func extend_team_meld() -> void:
	if round_finish_in_progress or round_completed:
		return
	if not turn.can_use_cards():
		_set_hint("Draw or take before extending a meld.")
		return
	if selected_hand_indices.is_empty():
		_set_hint("Select cards, then press PERE İŞLE.")
		return
	legal_extend_targets = _legal_extend_target_indices(_selected_card_data())
	if legal_extend_targets.is_empty():
		extend_target_mode = false
		_render_melds()
		_set_hint("No own/team meld can accept those cards.")
		return
	extend_target_mode = true
	_render_melds()
	_update_meld_buttons()
	_set_hint("PERE İŞLE: tap a glowing own/team meld.")

func _try_extend_selected_to_meld(target_index: int) -> void:
	if round_finish_in_progress or round_completed:
		return
	if not extend_target_mode and not selected_hand_indices.is_empty():
		legal_extend_targets = _legal_extend_target_indices(_selected_card_data())
	if target_index < 0 or target_index >= melds.size():
		return
	if not turn.can_use_cards():
		_set_hint("You cannot extend after discarding.")
		return
	if selected_hand_indices.is_empty():
		_set_hint("Select cards to extend a meld.")
		return
	if not _can_access_meld(target_index):
		_set_hint("You cannot add cards to opponent melds.")
		return
	var cards: Array[Dictionary] = _selected_card_data()
	var existing_cards: Array[Dictionary] = []
	existing_cards.assign(melds[target_index].get("cards", []))
	var validation: Dictionary = MeldValidator.can_extend(existing_cards, cards)
	if not bool(validation.get("valid", false)):
		_set_hint(String(validation.get("reason", "Invalid extension.")))
		return
	if not _selected_cards_unique(cards):
		_set_hint("Duplicate selected card.")
		return
	for card in cards:
		players[0].remove_card(card)
	existing_cards.append_array(cards)
	existing_cards = _ordered_meld_cards(existing_cards, validation)
	melds[target_index]["cards"] = existing_cards
	melds[target_index]["meta"] = validation
	if audio_manager != null:
		audio_manager.play_gameplay("extend_meld", _player_meld_position(int(melds[target_index].get("owner_seat", 0)), 0, 0))
	await _play_meld_open_feedback("MELD EXTENDED", cards, 0)
	await _animate_selected_to_table(players[0].team_id, target_index)
	_add_action_log("You extended a team meld with %s" % _compact_cards_text(cards))
	selected_cards.clear()
	selected_hand_indices.clear()
	extend_target_mode = false
	legal_extend_targets.clear()
	turn.require_discard()
	_render_everything()
	_update_suggestions()
	if await _try_finish_round_for_player(0):
		return
	_set_hint("Team meld extended. Discard exactly one card.")

func _can_access_meld(meld_index: int) -> bool:
	if meld_index < 0 or meld_index >= melds.size() or players.is_empty():
		return false
	var owner_seat: int = int(melds[meld_index].get("owner_seat", -1))
	if owner_seat == 0:
		return true
	if players.size() == 4:
		return String(melds[meld_index].get("team_id", "")) == players[0].team_id
	return false

func _legal_extend_target_indices(cards: Array[Dictionary]) -> Array[int]:
	var result: Array[int] = []
	if cards.is_empty():
		return result
	for meld_index in range(melds.size()):
		if not _can_access_meld(meld_index):
			continue
		var existing_cards: Array[Dictionary] = []
		existing_cards.assign(melds[meld_index].get("cards", []))
		var validation: Dictionary = MeldValidator.can_extend(existing_cards, cards)
		if bool(validation.get("valid", false)):
			result.append(meld_index)
	return result

func _selected_cards_unique(cards: Array[Dictionary]) -> bool:
	var ids: Dictionary = {}
	for card in cards:
		var id: String = String(card.get("id", ""))
		if ids.has(id):
			return false
		ids[id] = true
	return true

func confirm_take_discard() -> void:
	if not turn.can_take_discard() or pending_discard_index < 0 or discard_pile.is_empty():
		if audio_manager != null:
			audio_manager.play_ui("disabled_button")
		_set_hint("You can take discard only before you discard.")
		return
	var taken: Array[Dictionary] = []
	for index in range(pending_discard_index, discard_pile.size()):
		taken.append(discard_pile[index])
	discard_pile = discard_pile.slice(0, pending_discard_index)
	pending_discard_index = -1
	for card in taken:
		players[0].hand.append(card)
	if audio_manager != null:
		audio_manager.play_card("take_discard_%s" % taken.size(), discard_anchor.global_position)
	_add_action_log("You took %s card%s from discard" % [taken.size(), "" if taken.size() == 1 else "s"])
	turn.after_take()
	_render_everything()
	_update_suggestions()
	_show_table_feedback("Took discard", Vector2(0.54, 0.42), Color("#f2c268"))
	_set_hint("Take route active. You may take more, open melds, or discard.")

func _build_scene_shell() -> void:
	camera = Camera3D.new()
	camera.name = "LocalPlayerSeatedCamera"
	camera.position = camera_base_position
	camera.fov = 74
	camera.near = 0.04
	camera.current = true
	add_child(camera)
	camera.look_at(camera_base_target, Vector3.UP)
	_build_camera_debug_marker()

	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -20, 0)
	light.light_energy = 0.58
	light.shadow_enabled = false
	add_child(light)

	var environment: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#2d2340")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d9b8e8")
	env.ambient_light_energy = 0.56
	env.glow_enabled = true
	env.glow_intensity = 0.28
	env.glow_strength = 0.42
	environment.environment = env
	add_child(environment)

	_build_room()
	_build_character_readability_lights()

	table_root = TABLE_SCENE.instantiate() as Node3D
	table_root.name = "Table"
	add_child(table_root)
	if table_root.has_method("get_turn_indicator"):
		turn_indicator = table_root.call("get_turn_indicator") as MeshInstance3D
	else:
		_build_table_visual(table_root)

	seat_root = Node3D.new()
	seat_root.name = "PlayerSeats"
	add_child(seat_root)
	card_root = Node3D.new()
	card_root.name = "Cards"
	add_child(card_root)
	hand_root = Node3D.new()
	hand_root.name = "HandView"
	add_child(hand_root)
	pile_root = Node3D.new()
	pile_root.name = "Piles"
	add_child(pile_root)
	meld_root = Node3D.new()
	meld_root.name = "Melds"
	add_child(meld_root)
	effect_root = Node3D.new()
	effect_root.name = "Effects"
	add_child(effect_root)

	deck_anchor = DECK_PILE_SCENE.instantiate() as Node3D
	deck_anchor.name = "DeckPile"
	deck_anchor.position = Vector3(-0.58, 0.22, -0.16)
	pile_root.add_child(deck_anchor)
	discard_anchor = DISCARD_PILE_SCENE.instantiate() as Node3D
	discard_anchor.name = "DiscardPile"
	discard_anchor.position = Vector3(0.62, 0.22, -0.16)
	pile_root.add_child(discard_anchor)
	_build_pile_input_areas()
	var team_a: Node3D = MELD_AREA_SCENE.instantiate() as Node3D
	team_a.name = "TeamAMeldArea"
	team_a.position = Vector3(-1.38, 0.2, -0.9)
	meld_root.add_child(team_a)
	var team_b: Node3D = MELD_AREA_SCENE.instantiate() as Node3D
	team_b.name = "TeamBMeldArea"
	team_b.position = Vector3(0.55, 0.2, -0.9)
	meld_root.add_child(team_b)

	_build_hud()

func _build_character_readability_lights() -> void:
	var front_fill := OmniLight3D.new()
	front_fill.name = "CharacterWarmFaceFill"
	front_fill.light_color = Color("#ffe9b3")
	front_fill.light_energy = 0.28
	front_fill.omni_range = 3.3
	front_fill.shadow_enabled = false
	front_fill.position = Vector3(0.0, 1.25, -2.35)
	add_child(front_fill)

	var back_rim := OmniLight3D.new()
	back_rim.name = "CharacterLavenderBackRim"
	back_rim.light_color = Color("#d9b8e8")
	back_rim.light_energy = 0.24
	back_rim.omni_range = 3.7
	back_rim.shadow_enabled = false
	back_rim.position = Vector3(0.0, 1.5, 2.35)
	add_child(back_rim)

func _build_pile_input_areas() -> void:
	deck_input_area = _make_pile_input_area("DeckInputArea", Vector3(0.72, 0.28, 0.86))
	deck_anchor.add_child(deck_input_area)
	deck_input_area.position = Vector3(0.0, 0.12, 0.0)
	deck_input_area.input_event.connect(func(_camera: Camera3D, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
		if _is_press_event(event):
			draw_from_deck()
	)
	deck_input_area.mouse_entered.connect(func() -> void: _set_deck_hover(true))
	deck_input_area.mouse_exited.connect(func() -> void: _set_deck_hover(false))

	discard_input_area = _make_pile_input_area("DiscardInputArea", Vector3(0.72, 0.28, 0.86))
	discard_anchor.add_child(discard_input_area)
	discard_input_area.position = Vector3(0.0, 0.12, 0.0)
	discard_input_area.input_event.connect(func(_camera: Camera3D, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
		if _is_press_event(event):
			_show_discard_viewer()
	)
	discard_input_area.mouse_entered.connect(func() -> void: _set_discard_hover(true))
	discard_input_area.mouse_exited.connect(func() -> void: _set_discard_hover(false))

func _make_pile_input_area(area_name: String, shape_size: Vector3) -> Area3D:
	var area := Area3D.new()
	area.name = area_name
	area.input_ray_pickable = true
	area.collision_layer = 1
	area.collision_mask = 1
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = shape_size
	collision.shape = shape
	area.add_child(collision)
	return area

func _is_press_event(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		return mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		return touch_event.pressed
	return false

func _set_deck_hover(active: bool) -> void:
	for child in deck_anchor.get_children():
		if child is CardInteraction:
			var card_actor := child as CardInteraction
			card_actor.set_selected(active or (turn.can_draw() and turn.current_player_index == 0))

func _set_discard_hover(active: bool) -> void:
	for child in discard_anchor.get_children():
		if child is CardInteraction:
			var card_actor := child as CardInteraction
			card_actor.set_selected(active or (turn.can_take_discard() and turn.current_player_index == 0))

func _update_table_feedback_glow() -> void:
	var local_can_choose: bool = turn.current_player_index == 0 and (turn.can_draw() or turn.can_take_discard())
	if deck_anchor != null:
		for child in deck_anchor.get_children():
			if child is CardInteraction:
				(child as CardInteraction).set_selected(local_can_choose and turn.can_draw())
	if discard_anchor != null:
		for child in discard_anchor.get_children():
			if child is CardInteraction:
				(child as CardInteraction).set_selected(local_can_choose and turn.can_take_discard())
	if turn_indicator != null:
		turn_indicator.visible = not round_completed and not round_finish_in_progress
		var target_scale: Vector3 = Vector3(1.02, 1.02, 1.02) if turn.current_player_index == 0 else Vector3.ONE
		turn_indicator.scale = target_scale
	_update_action_focus_styles()

func _update_action_focus_styles() -> void:
	var is_player_turn: bool = turn.current_player_index == 0 and not round_finish_in_progress and not round_completed
	var can_draw_now: bool = is_player_turn and turn.can_draw()
	var can_take_now: bool = is_player_turn and turn.can_take_discard() and not discard_pile.is_empty()
	var can_discard_now: bool = is_player_turn and turn.can_use_cards() and not selected_hand_indices.is_empty()
	if draw_button != null:
		draw_button.add_theme_stylebox_override("normal", _round_button_style(Color("#ffe7a3") if can_draw_now else Color("#f2c268"), Color("#fff4e6") if can_draw_now else Color("#d7b55d"), 30))
		draw_button.add_theme_color_override("font_color", Color("#4a274f"))
		draw_button.add_theme_color_override("font_disabled_color", Color(0.27, 0.18, 0.31, 0.56))
	if take_button != null:
		take_button.add_theme_stylebox_override("normal", _round_button_style(Color("#ffe7a3") if can_take_now else Color("#5e3a66"), Color("#f2c268") if can_take_now else Color("#d7b55d"), 30))
		take_button.add_theme_color_override("font_color", Color("#4a274f") if can_take_now else Color("#fff4e6"))
		take_button.add_theme_color_override("font_disabled_color", Color(1.0, 0.96, 0.90, 0.48))
	if discard_button != null:
		discard_button.add_theme_stylebox_override("normal", _round_button_style(Color("#ffe7a3") if can_discard_now else Color("#f2c268"), Color("#fff4e6") if can_discard_now else Color("#d7b55d"), 30))
		discard_button.add_theme_color_override("font_color", Color("#4a274f"))
		discard_button.add_theme_color_override("font_disabled_color", Color(0.27, 0.18, 0.31, 0.56))

func _build_room() -> void:
	var room := ROOM_SCENE.instantiate() as Node3D
	room.name = "TheLounge"
	add_child(room)

func _build_local_hands() -> void:
	var hands := Node3D.new()
	hands.name = "LocalHands"
	add_child(hands)
	for side in [-1, 1]:
		var forearm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.075
		arm_mesh.height = 0.72
		forearm.mesh = arm_mesh
		forearm.material_override = mat_hand_skin
		forearm.position = Vector3(0.66 * float(side), 0.37, -2.48)
		forearm.rotation_degrees = Vector3(64, 0, -28 * float(side))
		hands.add_child(forearm)

		var hand := MeshInstance3D.new()
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.14
		hand.mesh = hand_mesh
		hand.material_override = mat_hand_skin
		hand.position = Vector3(0.48 * float(side), 0.62, -2.16)
		hand.scale = Vector3(1.15, 0.82, 0.92)
		hands.add_child(hand)

func _add_wall(parent: Node3D, wall_position: Vector3, wall_size: Vector3, material: Material) -> void:
	var wall := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = wall_size
	wall.mesh = mesh
	wall.material_override = material
	wall.position = wall_position
	parent.add_child(wall)

func _add_room_wall_panel(parent: Node3D, panel_position: Vector3, panel_size: Vector3) -> void:
	var panel := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = panel_size
	panel.mesh = mesh
	panel.material_override = _material(Color("#b987c1"), Color.BLACK, 0.0)
	panel.position = panel_position
	parent.add_child(panel)

	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = panel_size.x * 0.5
	cap_mesh.bottom_radius = panel_size.x * 0.5
	cap_mesh.height = 0.04
	cap_mesh.radial_segments = 24
	cap.mesh = cap_mesh
	cap.material_override = _material(Color("#b987c1"), Color.BLACK, 0.0)
	cap.position = panel_position + Vector3(0.0, panel_size.y * 0.5, -0.006)
	cap.rotation_degrees = Vector3(90, 0, 0)
	parent.add_child(cap)

func _add_room_corner_column(parent: Node3D, column_position: Vector3) -> void:
	var column := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.14
	mesh.bottom_radius = 0.18
	mesh.height = 3.35
	mesh.radial_segments = 18
	column.mesh = mesh
	column.material_override = mat_soft_plum
	column.position = column_position
	parent.add_child(column)

	var ring_top := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.16
	ring_mesh.outer_radius = 0.2
	ring_top.mesh = ring_mesh
	ring_top.material_override = mat_gold
	ring_top.position = column_position + Vector3(0, 1.68, 0)
	parent.add_child(ring_top)

	var ring_bottom := MeshInstance3D.new()
	var ring_bottom_mesh := TorusMesh.new()
	ring_bottom_mesh.inner_radius = 0.16
	ring_bottom_mesh.outer_radius = 0.2
	ring_bottom.mesh = ring_bottom_mesh
	ring_bottom.material_override = mat_gold
	ring_bottom.position = column_position + Vector3(0, -1.58, 0)
	parent.add_child(ring_bottom)

func _add_arch(parent: Node3D, arch_position: Vector3) -> void:
	var arch_back := MeshInstance3D.new()
	var arch_mesh := BoxMesh.new()
	arch_mesh.size = Vector3(1.18, 1.65, 0.035)
	arch_back.mesh = arch_mesh
	arch_back.material_override = _material(Color("#f6b681"), Color("#f2c268"), 0.04)
	arch_back.position = arch_position
	parent.add_child(arch_back)

	var arch_top := MeshInstance3D.new()
	var arch_top_mesh := CylinderMesh.new()
	arch_top_mesh.top_radius = 0.72
	arch_top_mesh.bottom_radius = 0.72
	arch_top_mesh.height = 0.045
	arch_top_mesh.radial_segments = 24
	arch_top.mesh = arch_top_mesh
	arch_top.material_override = mat_wall
	arch_top.position = arch_position + Vector3(0.0, 0.82, -0.02)
	arch_top.rotation_degrees = Vector3(90, 0, 0)
	parent.add_child(arch_top)

	for x in [-0.48, 0.48]:
		var mullion := MeshInstance3D.new()
		var mullion_mesh := BoxMesh.new()
		mullion_mesh.size = Vector3(0.04, 1.36, 0.05)
		mullion.mesh = mullion_mesh
		mullion.material_override = mat_gold
		mullion.position = arch_position + Vector3(x, -0.05, -0.04)
		parent.add_child(mullion)
	var sill := MeshInstance3D.new()
	var sill_mesh := BoxMesh.new()
	sill_mesh.size = Vector3(1.48, 0.09, 0.18)
	sill.mesh = sill_mesh
	sill.material_override = mat_gold
	sill.position = arch_position + Vector3(0.0, -0.88, -0.02)
	parent.add_child(sill)

func _add_wall_niche(parent: Node3D, niche_position: Vector3, symbol: String) -> void:
	var back := MeshInstance3D.new()
	var back_mesh := CylinderMesh.new()
	back_mesh.top_radius = 0.52
	back_mesh.bottom_radius = 0.52
	back_mesh.height = 0.04
	back_mesh.radial_segments = 24
	back.mesh = back_mesh
	back.material_override = mat_soft_plum
	back.position = niche_position
	back.rotation_degrees = Vector3(90, 0, 0)
	parent.add_child(back)

	var niche_box := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(0.94, 0.78, 0.035)
	niche_box.mesh = box_mesh
	niche_box.material_override = mat_soft_plum
	niche_box.position = niche_position + Vector3(0.0, -0.38, 0.0)
	parent.add_child(niche_box)

	var gold_sill := MeshInstance3D.new()
	var sill_mesh := BoxMesh.new()
	sill_mesh.size = Vector3(0.9, 0.06, 0.12)
	gold_sill.mesh = sill_mesh
	gold_sill.material_override = mat_gold
	gold_sill.position = niche_position + Vector3(0.0, -0.78, -0.02)
	parent.add_child(gold_sill)

	var label := Label3D.new()
	label.text = symbol
	label.font_size = 96
	label.outline_size = 5
	label.modulate = Color("#2f1c37") if symbol == "♠" or symbol == "♣" else Color("#a43f63")
	label.position = niche_position + Vector3(0, -0.18, -0.055)
	label.rotation_degrees = Vector3(0, 180, 0)
	parent.add_child(label)

func _add_wall_lamp(parent: Node3D, lamp_position: Vector3) -> void:
	var lamp := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.13
	shade_mesh.bottom_radius = 0.18
	shade_mesh.height = 0.28
	shade_mesh.radial_segments = 14
	lamp.mesh = shade_mesh
	lamp.material_override = _material(Color("#fff4e6"), Color("#f2c268"), 0.18)
	lamp.position = lamp_position
	lamp.rotation_degrees = Vector3(90, 0, 0)
	parent.add_child(lamp)

	var glow := OmniLight3D.new()
	glow.light_color = Color("#ffe6b7")
	glow.light_energy = 0.45
	glow.omni_range = 1.25
	glow.position = lamp_position + Vector3(0, 0.02, -0.12)
	parent.add_child(glow)

func _add_shelf(parent: Node3D, shelf_position: Vector3) -> void:
	var shelf := MeshInstance3D.new()
	var shelf_mesh := BoxMesh.new()
	shelf_mesh.size = Vector3(1.0, 0.08, 0.16)
	shelf.mesh = shelf_mesh
	shelf.material_override = mat_wood
	shelf.position = shelf_position
	parent.add_child(shelf)
	for index in range(3):
		_add_tiny_pot(parent, shelf_position + Vector3(-0.3 + float(index) * 0.3, 0.16, -0.03))

func _add_frame(parent: Node3D, frame_position: Vector3, inner_color: Color, symbol: String = "") -> void:
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(0.72, 0.52, 0.045)
	frame.mesh = frame_mesh
	frame.material_override = mat_gold
	frame.position = frame_position
	parent.add_child(frame)

	var art := MeshInstance3D.new()
	var art_mesh := BoxMesh.new()
	art_mesh.size = Vector3(0.58, 0.38, 0.052)
	art.mesh = art_mesh
	art.material_override = _material(inner_color, Color.BLACK, 0.0)
	art.position = frame_position + Vector3(0, 0, -0.006)
	parent.add_child(art)
	if not symbol.is_empty():
		var label := Label3D.new()
		label.text = symbol
		label.font_size = 54
		label.outline_size = 3
		label.modulate = Color("#4a274f")
		label.position = frame_position + Vector3(0, 0, -0.04)
		label.rotation_degrees = Vector3(0, 180, 0)
		parent.add_child(label)

func _add_plant(parent: Node3D, plant_position: Vector3, plant_scale: float) -> void:
	_add_tiny_pot(parent, plant_position)
	for index in range(5):
		var leaf := MeshInstance3D.new()
		var leaf_mesh := CapsuleMesh.new()
		leaf_mesh.radius = 0.055 * plant_scale
		leaf_mesh.height = 0.46 * plant_scale
		leaf.mesh = leaf_mesh
		leaf.material_override = mat_sage
		leaf.position = plant_position + Vector3(0.0, 0.28 * plant_scale, 0.0)
		leaf.rotation_degrees = Vector3(28 + index * 6, index * 72, 22)
		parent.add_child(leaf)

func _add_tiny_pot(parent: Node3D, pot_position: Vector3) -> void:
	var pot := MeshInstance3D.new()
	var pot_mesh := CylinderMesh.new()
	pot_mesh.top_radius = 0.13
	pot_mesh.bottom_radius = 0.1
	pot_mesh.height = 0.2
	pot_mesh.radial_segments = 12
	pot.mesh = pot_mesh
	pot.material_override = _material(Color("#b88468"), Color.BLACK, 0.0)
	pot.position = pot_position
	parent.add_child(pot)

func _add_floor_rug(parent: Node3D, rug_position: Vector3) -> void:
	var rug := MeshInstance3D.new()
	var rug_mesh := CylinderMesh.new()
	rug_mesh.top_radius = 3.25
	rug_mesh.bottom_radius = 3.25
	rug_mesh.height = 0.025
	rug_mesh.radial_segments = 64
	rug.mesh = rug_mesh
	rug.material_override = _material(Color("#9872a4"), Color.BLACK, 0.0)
	rug.position = rug_position + Vector3(0, -0.72, 0)
	parent.add_child(rug)

	var rug_trim := MeshInstance3D.new()
	var trim_mesh := TorusMesh.new()
	trim_mesh.inner_radius = 2.85
	trim_mesh.outer_radius = 2.89
	trim_mesh.ring_segments = 64
	rug_trim.mesh = trim_mesh
	rug_trim.material_override = mat_gold
	rug_trim.position = rug_position + Vector3(0, -0.69, 0)
	parent.add_child(rug_trim)

func _add_ceiling_light(parent: Node3D, light_position: Vector3) -> void:
	var stem := MeshInstance3D.new()
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.025
	stem_mesh.bottom_radius = 0.025
	stem_mesh.height = 0.42
	stem_mesh.radial_segments = 12
	stem.mesh = stem_mesh
	stem.material_override = mat_gold
	stem.position = light_position + Vector3(0, 0.18, 0)
	parent.add_child(stem)

	var shade := MeshInstance3D.new()
	var shade_mesh := CylinderMesh.new()
	shade_mesh.top_radius = 0.46
	shade_mesh.bottom_radius = 0.36
	shade_mesh.height = 0.22
	shade_mesh.radial_segments = 28
	shade.mesh = shade_mesh
	shade.material_override = mat_glow_cream
	shade.position = light_position
	parent.add_child(shade)

	var glow := OmniLight3D.new()
	glow.light_color = Color("#fff0cf")
	glow.light_energy = 0.72
	glow.omni_range = 3.2
	glow.position = light_position + Vector3(0, -0.08, 0)
	parent.add_child(glow)

func _add_sideboard(parent: Node3D, sideboard_position: Vector3) -> void:
	var cabinet := MeshInstance3D.new()
	var cabinet_mesh := BoxMesh.new()
	cabinet_mesh.size = Vector3(1.08, 0.36, 0.22)
	cabinet.mesh = cabinet_mesh
	cabinet.material_override = mat_plum
	cabinet.position = sideboard_position
	parent.add_child(cabinet)
	for x in [-0.33, 0.0, 0.33]:
		var knob := MeshInstance3D.new()
		var knob_mesh := SphereMesh.new()
		knob_mesh.radius = 0.035
		knob.mesh = knob_mesh
		knob.material_override = mat_gold
		knob.position = sideboard_position + Vector3(x, 0.02, -0.13)
		parent.add_child(knob)
	_add_vase(parent, sideboard_position + Vector3(0.32, 0.32, -0.03), 0.45, mat_pastel_pink)
	_add_tiny_pot(parent, sideboard_position + Vector3(-0.32, 0.28, -0.03))

func _add_books(parent: Node3D, books_position: Vector3) -> void:
	var book_colors: Array[StandardMaterial3D] = [mat_plum, mat_lilac, mat_gold]
	for index in range(4):
		var book := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.08, 0.22 + float(index % 2) * 0.04, 0.14)
		book.mesh = mesh
		book.material_override = book_colors[index % book_colors.size()]
		book.position = books_position + Vector3(float(index) * 0.09, 0.0, 0.0)
		parent.add_child(book)

func _add_vase(parent: Node3D, vase_position: Vector3, vase_scale: float, material: Material) -> void:
	var vase := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.09 * vase_scale
	mesh.bottom_radius = 0.14 * vase_scale
	mesh.height = 0.34 * vase_scale
	mesh.radial_segments = 16
	vase.mesh = mesh
	vase.material_override = material
	vase.position = vase_position
	parent.add_child(vase)

func _add_candle_set(parent: Node3D, candle_position: Vector3) -> void:
	for index in range(3):
		var candle := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.035
		mesh.bottom_radius = 0.04
		mesh.height = 0.22 + float(index) * 0.04
		mesh.radial_segments = 10
		candle.mesh = mesh
		candle.material_override = mat_cream
		candle.position = candle_position + Vector3(float(index) * 0.11, 0.0, 0.0)
		parent.add_child(candle)
		var flame := MeshInstance3D.new()
		var flame_mesh := SphereMesh.new()
		flame_mesh.radius = 0.035
		flame.mesh = flame_mesh
		flame.material_override = mat_glow_cream
		flame.position = candle.position + Vector3(0, 0.14 + float(index) * 0.02, 0)
		parent.add_child(flame)

func _build_hud() -> void:
	var canvas: CanvasLayer = CanvasLayer.new()
	canvas.name = "GameplayHUD"
	gameplay_canvas = canvas
	add_child(canvas)
	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gameplay_root = root
	canvas.add_child(root)

	status_panel = PanelContainer.new()
	status_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	status_panel.position = Vector2(10, 10)
	status_panel.custom_minimum_size = Vector2(176, 56)
	status_panel.z_index = 35
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.29, 0.15, 0.31, 0.76)
	panel_style.border_color = Color("#d7b55d")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	status_panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(status_panel)

	var status_box: VBoxContainer = VBoxContainer.new()
	status_box.add_theme_constant_override("separation", 2)
	status_panel.add_child(status_box)

	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", Color("#fff4e6"))
	status_box.add_child(status_label)

	score_label = Label.new()
	score_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	score_label.position = Vector2(-118, 14)
	score_label.custom_minimum_size = Vector2(104, 36)
	score_label.z_index = 35
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_label.add_theme_font_size_override("font_size", 10)
	score_label.add_theme_color_override("font_color", Color("#4a274f"))
	root.add_child(score_label)

	var discard_preview: Button = Button.new()
	discard_preview.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	discard_preview.position = Vector2(-126, 88)
	discard_preview.custom_minimum_size = Vector2(112, 34)
	discard_preview.z_index = 45
	discard_preview.add_theme_stylebox_override("normal", _small_ui_style(Color(0.98, 0.94, 0.90, 0.78), Color("#f2c268")))
	discard_preview.add_theme_stylebox_override("pressed", _small_ui_style(Color("#fff1cb"), Color("#f2c268")))
	discard_preview.add_theme_color_override("font_color", Color("#4a274f"))
	discard_preview.add_theme_font_size_override("font_size", 10)
	discard_preview.pressed.connect(_show_discard_viewer)
	root.add_child(discard_preview)
	discard_preview_label = discard_preview

	menu_button = Button.new()
	menu_button.text = "≡"
	menu_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_button.position = Vector2(-46, 10)
	menu_button.custom_minimum_size = Vector2(34, 32)
	menu_button.z_index = 90
	menu_button.add_theme_font_size_override("font_size", 18)
	menu_button.add_theme_stylebox_override("normal", _small_ui_style(Color("#5e3a66"), Color("#d7b55d")))
	menu_button.add_theme_stylebox_override("hover", _small_ui_style(Color("#6f5278"), Color("#d7b55d")))
	menu_button.add_theme_stylebox_override("pressed", _small_ui_style(Color("#7d5a88"), Color("#d7b55d")))
	menu_button.add_theme_color_override("font_color", Color("#fff4e6"))
	menu_button.pressed.connect(_show_pause_overlay)
	root.add_child(menu_button)

	reset_button = Button.new()
	reset_button.text = "Reset View"
	reset_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	reset_button.position = Vector2(-126, 54)
	reset_button.custom_minimum_size = Vector2(86, 26)
	reset_button.z_index = 45
	reset_button.add_theme_font_size_override("font_size", 11)
	reset_button.add_theme_stylebox_override("normal", _small_ui_style(Color(0.98, 0.94, 0.90, 0.72), Color("#b79ad6")))
	reset_button.add_theme_stylebox_override("pressed", _small_ui_style(Color("#fff1cb"), Color("#f2c268")))
	reset_button.add_theme_color_override("font_color", Color("#4a274f"))
	reset_button.pressed.connect(reset_camera_view)
	root.add_child(reset_button)

	opponent_labels_box = Control.new()
	opponent_labels_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	opponent_labels_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(opponent_labels_box)
	meld_buttons_layer = Control.new()
	meld_buttons_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	meld_buttons_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(meld_buttons_layer)
	_build_meld_board(root)

	action_log_panel = PanelContainer.new()
	action_log_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	action_log_panel.position = Vector2(10, 72)
	action_log_panel.custom_minimum_size = Vector2(176, 66)
	action_log_panel.z_index = 34
	action_log_panel.add_theme_stylebox_override("panel", _small_ui_style(Color(0.29, 0.15, 0.31, 0.62), Color("#b79ad6")))
	root.add_child(action_log_panel)
	var action_log_outer := VBoxContainer.new()
	action_log_outer.add_theme_constant_override("separation", 3)
	action_log_panel.add_child(action_log_outer)
	var action_header := Button.new()
	action_header.text = "Log"
	action_header.custom_minimum_size = Vector2(0, 20)
	action_header.add_theme_font_size_override("font_size", 10)
	action_header.add_theme_stylebox_override("normal", _small_ui_style(Color("#5e3a66"), Color("#d7b55d")))
	action_header.add_theme_color_override("font_color", Color("#fff4e6"))
	action_header.pressed.connect(_toggle_action_log)
	action_log_outer.add_child(action_header)
	action_log_box = VBoxContainer.new()
	action_log_box.add_theme_constant_override("separation", 1)
	action_log_outer.add_child(action_log_box)

	draw_button = _floating_action_button(root, "🂠\nDRAW", Callable(self, "draw_from_deck"), Vector2(12, -246), Control.PRESET_BOTTOM_LEFT, true)
	discard_button = _floating_action_button(root, "↘\nDISCARD", Callable(self, "discard_selected"), Vector2(-72, -246), Control.PRESET_BOTTOM_RIGHT, true)
	meld_button = _floating_action_button(root, "▤\nMELD", Callable(self, "open_selected_meld"), Vector2(-30, -292), Control.PRESET_CENTER_BOTTOM, false)
	extend_button = _floating_action_button(root, "⛓\nEXTEND", Callable(self, "extend_team_meld"), Vector2(-30, -236), Control.PRESET_CENTER_BOTTOM, false)
	take_button = _floating_action_button(root, "⇧\nTAKE", Callable(self, "_show_discard_viewer"), Vector2(-72, -310), Control.PRESET_BOTTOM_RIGHT, false)

	hand_panel = PanelContainer.new()
	hand_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hand_panel.offset_left = 8
	hand_panel.offset_top = -226
	hand_panel.offset_right = -8
	hand_panel.offset_bottom = -62
	hand_panel.custom_minimum_size = Vector2(0, 164)
	hand_panel.z_index = 30
	var hand_panel_style := StyleBoxFlat.new()
	hand_panel_style.bg_color = Color(0.98, 0.94, 0.90, 0.72)
	hand_panel_style.border_color = Color("#b79ad6")
	hand_panel_style.set_border_width_all(1)
	hand_panel_style.set_corner_radius_all(10)
	hand_panel.add_theme_stylebox_override("panel", hand_panel_style)
	root.add_child(hand_panel)

	suggestion_panel = PanelContainer.new()
	suggestion_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	suggestion_panel.offset_left = 12
	suggestion_panel.offset_top = -292
	suggestion_panel.offset_right = -12
	suggestion_panel.offset_bottom = -236
	suggestion_panel.custom_minimum_size = Vector2(0, 54)
	suggestion_panel.z_index = 28
	var suggestion_style := StyleBoxFlat.new()
	suggestion_style.bg_color = Color(0.38, 0.23, 0.42, 0.48)
	suggestion_style.border_color = Color("#f2c268")
	suggestion_style.set_border_width_all(1)
	suggestion_style.set_corner_radius_all(8)
	suggestion_panel.add_theme_stylebox_override("panel", suggestion_style)
	root.add_child(suggestion_panel)
	var suggestions_scroll: ScrollContainer = ScrollContainer.new()
	suggestions_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	suggestions_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	suggestion_panel.add_child(suggestions_scroll)
	suggestions_strip = HBoxContainer.new()
	suggestions_strip.add_theme_constant_override("separation", 6)
	suggestions_scroll.add_child(suggestions_strip)

	var hand_box: VBoxContainer = VBoxContainer.new()
	hand_box.add_theme_constant_override("separation", 4)
	hand_panel.add_child(hand_box)

	var hand_meta: HBoxContainer = HBoxContainer.new()
	hand_meta.add_theme_constant_override("separation", 10)
	hand_box.add_child(hand_meta)
	selected_count_label = Label.new()
	selected_count_label.text = "Selected: 0"
	selected_count_label.add_theme_font_size_override("font_size", 12)
	selected_count_label.add_theme_color_override("font_color", Color("#4a274f"))
	hand_meta.add_child(selected_count_label)
	hint_label = Label.new()
	hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_label.add_theme_font_size_override("font_size", 12)
	hint_label.add_theme_color_override("font_color", Color("#6f5278"))
	hand_meta.add_child(hint_label)

	sort_button = _floating_sort_button(root)
	hand_fan_area = Control.new()
	hand_fan_area.name = "HandFanArea"
	hand_fan_area.custom_minimum_size = Vector2(0, 136)
	hand_fan_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_fan_area.mouse_filter = Control.MOUSE_FILTER_PASS
	hand_box.add_child(hand_fan_area)
	_build_pause_overlay(root)
	_build_discard_viewer(root)
	_build_meld_zoom_overlay(root)
	_build_audio_debug_panel(root)
	feedback_layer = Control.new()
	feedback_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	feedback_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(feedback_layer)
	_layout_mobile_hud()

func _add_button(parent: Control, text: String, callback: Callable, primary: bool = false) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(78 if primary else 66, 48 if primary else 38)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#f2c268") if primary else Color("#5e3a66")
	normal.set_corner_radius_all(8)
	normal.border_color = Color("#fff4e6") if primary else Color("#d7b55d")
	normal.set_border_width_all(2 if primary else 1)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color("#ffd887") if primary else Color("#7d5a88")
	pressed.set_corner_radius_all(8)
	var disabled := StyleBoxFlat.new()
	disabled.bg_color = Color(0.38, 0.29, 0.40, 0.55)
	disabled.border_color = Color(0.7, 0.64, 0.72, 0.5)
	disabled.set_border_width_all(1)
	disabled.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", Color("#4a274f") if primary else Color("#fff4e6"))
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
	button.add_theme_font_size_override("font_size", 13 if primary else 12)
	button.pressed.connect(func() -> void:
		if audio_manager != null:
			audio_manager.play_ui("primary_button" if primary else "secondary_button")
		callback.call()
	)
	parent.add_child(button)
	return button

func _floating_action_button(parent: Control, text: String, callback: Callable, position_offset: Vector2, preset: Control.LayoutPreset, primary: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.set_anchors_preset(preset)
	button.position = position_offset
	button.custom_minimum_size = Vector2(60 if primary else 56, 60 if primary else 56)
	button.z_index = 80
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", Color("#4a274f") if primary else Color("#fff4e6"))
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
	button.add_theme_stylebox_override("normal", _round_button_style(Color("#f2c268") if primary else Color("#5e3a66"), Color("#fff4e6") if primary else Color("#d7b55d"), 30))
	button.add_theme_stylebox_override("hover", _round_button_style(Color("#ffd887") if primary else Color("#74507c"), Color("#ffe7a3"), 30))
	button.add_theme_stylebox_override("pressed", _round_button_style(Color("#dca94f") if primary else Color("#4a274f"), Color("#ffe7a3"), 30))
	button.add_theme_stylebox_override("disabled", _round_button_style(Color(0.34, 0.26, 0.36, 0.55), Color(0.7, 0.64, 0.72, 0.42), 30))
	button.pressed.connect(func() -> void:
		if audio_manager != null:
			audio_manager.play_ui("primary_button" if primary else "secondary_button")
		callback.call()
	)
	parent.add_child(button)
	return button

func _floating_sort_button(parent: Control) -> Button:
	var button := Button.new()
	button.text = "SORT"
	button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	button.position = Vector2(-24, -54)
	button.custom_minimum_size = Vector2(48, 48)
	button.z_index = 90
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("#4a274f"))
	button.add_theme_stylebox_override("normal", _round_button_style(Color(1.0, 0.96, 0.84, 0.94), Color("#f2c268"), 24))
	button.add_theme_stylebox_override("hover", _round_button_style(Color("#fff1cb"), Color("#f2c268"), 24))
	button.add_theme_stylebox_override("pressed", _round_button_style(Color("#ffe7a3"), Color("#d7b55d"), 24))
	button.pressed.connect(func() -> void:
		if audio_manager != null:
			audio_manager.play_ui("secondary_button")
		auto_sort_hand()
	)
	parent.add_child(button)
	return button

func _round_button_style(color: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _layout_mobile_hud() -> void:
	if gameplay_root == null:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var is_landscape: bool = viewport_size.x > viewport_size.y
	var safe_top: float = 10.0
	var safe_side: float = 10.0
	var safe_bottom: float = 12.0
	var hand_height: float = clampf(viewport_size.y * (0.24 if is_landscape else 0.22), 152.0, 190.0)
	var bottom_controls_height: float = 54.0
	var suggestion_height: float = 42.0 if viewport_size.y < 720.0 else 50.0
	var hide_suggestions_for_short_landscape: bool = is_landscape and viewport_size.y < 480.0

	if status_panel != null:
		status_panel.position = Vector2(safe_side, safe_top)
		status_panel.custom_minimum_size = Vector2(150.0 if viewport_size.x < 430.0 else 174.0, 48.0)
	if score_label != null:
		score_label.position = Vector2(-(110.0 + safe_side), safe_top + 2.0)
		score_label.custom_minimum_size = Vector2(104.0, 34.0)
	if menu_button != null:
		menu_button.position = Vector2(-(36.0 + safe_side), safe_top)
		menu_button.custom_minimum_size = Vector2(34.0, 32.0)
	if reset_button != null:
		reset_button.position = Vector2(-(96.0 + safe_side), safe_top + 40.0)
		reset_button.custom_minimum_size = Vector2(86.0, 24.0)
	if discard_preview_label != null:
		discard_preview_label.position = Vector2(-(122.0 + safe_side), safe_top + 70.0)
		discard_preview_label.custom_minimum_size = Vector2(112.0, 34.0)
	if center_discard_card != null:
		center_discard_card.visible = false
	if center_discard_stack != null:
		var stack_size: Vector2 = Vector2(62.0 if not is_landscape else 56.0, 92.0 if not is_landscape else 82.0)
		var stack_x: float = safe_side + 66.0
		var stack_y: float = viewport_size.y - hand_height - bottom_controls_height - safe_bottom - 130.0
		center_discard_stack.position = Vector2(stack_x, stack_y)
		center_discard_stack.custom_minimum_size = stack_size
		center_discard_stack.size = stack_size
	if action_log_panel != null:
		action_log_panel.position = Vector2(safe_side, safe_top + 54.0)
		action_log_panel.custom_minimum_size = Vector2(150.0 if viewport_size.x < 430.0 else 174.0, 48.0 if not action_log_expanded else minf(112.0, viewport_size.y * 0.16))

	var hand_top_y: float = viewport_size.y - (bottom_controls_height + safe_bottom + hand_height)
	var action_y: float = hand_top_y - 66.0
	_layout_meld_board(viewport_size, safe_top, safe_side, action_y)

	if hand_panel != null:
		hand_panel.offset_left = safe_side
		hand_panel.offset_right = -safe_side
		hand_panel.offset_bottom = -(bottom_controls_height + safe_bottom)
		hand_panel.offset_top = hand_panel.offset_bottom - hand_height
		hand_panel.custom_minimum_size = Vector2(0.0, hand_height)
	if hand_fan_area != null:
		hand_fan_area.custom_minimum_size = Vector2(0.0, maxf(124.0, hand_height - 34.0))
	if suggestion_panel != null:
		var suggestion_width: float = minf(viewport_size.x - safe_side * 2.0 - 150.0, 360.0)
		suggestion_width = maxf(190.0, suggestion_width)
		var suggestion_x: float = (viewport_size.x - suggestion_width) * 0.5
		var suggestion_y: float = hand_top_y - suggestion_height - 8.0
		suggestion_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		suggestion_panel.visible = suggestions_panel_has_content and not hide_suggestions_for_short_landscape
		suggestion_panel.position = Vector2(suggestion_x, suggestion_y)
		suggestion_panel.custom_minimum_size = Vector2(suggestion_width, suggestion_height)
		suggestion_panel.size = Vector2(suggestion_width, suggestion_height)

	if draw_button != null:
		_place_floating_control(draw_button, Vector2(safe_side + 2.0, action_y), Vector2(58.0, 58.0))
	if discard_button != null:
		_place_floating_control(discard_button, Vector2(viewport_size.x - safe_side - 60.0, action_y), Vector2(58.0, 58.0))
	if take_button != null:
		_place_floating_control(take_button, Vector2(viewport_size.x - safe_side - 58.0, action_y - 56.0), Vector2(54.0, 54.0))
	if meld_button != null:
		_place_floating_control(meld_button, Vector2(viewport_size.x * 0.5 - 27.0, action_y - 42.0), Vector2(54.0, 54.0))
	if extend_button != null:
		_place_floating_control(extend_button, Vector2(viewport_size.x * 0.5 - 27.0, action_y + 4.0), Vector2(54.0, 54.0))
	if sort_button != null:
		_place_floating_control(sort_button, Vector2(viewport_size.x * 0.5 - 24.0, viewport_size.y - safe_bottom - 50.0), Vector2(48.0, 48.0))

func _place_floating_control(control: Control, control_position: Vector2, control_size: Vector2) -> void:
	control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	control.position = control_position
	control.custom_minimum_size = control_size
	control.size = control_size

func _update_responsive_hud_if_needed() -> void:
	if gameplay_root == null:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	if viewport_size == last_hud_viewport_size:
		return
	last_hud_viewport_size = viewport_size
	_layout_mobile_hud()
	_render_hand_overlay()

func _small_ui_style(color: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _build_pause_overlay(root: Control) -> void:
	pause_overlay = Control.new()
	pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	root.add_child(pause_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.12, 0.07, 0.14, 0.48)
	pause_overlay.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-118, -112)
	panel.custom_minimum_size = Vector2(236, 224)
	panel.add_theme_stylebox_override("panel", _small_ui_style(Color("#4a274f"), Color("#f2c268")))
	pause_overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Paused"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#fff4e6"))
	box.add_child(title)
	box.add_child(_pause_button("Resume", Callable(self, "_hide_pause_overlay")))
	box.add_child(_pause_button("Settings", Callable(self, "_show_in_game_settings")))
	box.add_child(_pause_button("Restart Round", Callable(self, "_restart_practice_round")))
	box.add_child(_pause_button("Main Menu", Callable(self, "_pause_to_main_menu")))

func _pause_button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(190, 38)
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("#4a274f"))
	button.add_theme_stylebox_override("normal", _small_ui_style(Color("#fff4e6"), Color("#d7b55d")))
	button.add_theme_stylebox_override("pressed", _small_ui_style(Color("#ffe7a3"), Color("#f2c268")))
	button.pressed.connect(callback)
	return button

func _show_pause_overlay() -> void:
	if pause_overlay != null:
		pause_overlay.visible = true

func _hide_pause_overlay() -> void:
	if pause_overlay != null:
		pause_overlay.visible = false

func _restart_practice_round() -> void:
	_hide_pause_overlay()
	is_local_bot_game = true
	start_local_round(4)

func _pause_to_main_menu() -> void:
	_hide_pause_overlay()
	_set_menu_visible(true)
	_show_main_menu()

func _show_in_game_settings() -> void:
	_hide_pause_overlay()
	app_screen = AppScreen.GAME
	_show_settings(true)

func _build_discard_viewer(root: Control) -> void:
	discard_viewer = Control.new()
	discard_viewer.set_anchors_preset(Control.PRESET_FULL_RECT)
	discard_viewer.visible = false
	discard_viewer.z_index = 520
	discard_viewer.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(discard_viewer)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.12, 0.07, 0.14, 0.28)
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_hide_discard_viewer()
		elif event is InputEventScreenTouch and event.pressed:
			_hide_discard_viewer()
	)
	discard_viewer.add_child(dim)

	var panel := PanelContainer.new()
	panel.name = "DiscardViewerPanel"
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(56, 210)
	panel.custom_minimum_size = Vector2(276, 220)
	panel.size = Vector2(276, 220)
	panel.z_index = 2
	panel.add_theme_stylebox_override("panel", _small_ui_style(Color("#4a274f"), Color("#f2c268")))
	discard_viewer.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Take Discard"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color("#fff4e6"))
	box.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.name = "DiscardViewerScroll"
	scroll.custom_minimum_size = Vector2(0, 190)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	box.add_child(scroll)

	var list := VBoxContainer.new()
	list.name = "DiscardViewerList"
	list.add_theme_constant_override("separation", 5)
	scroll.add_child(list)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	box.add_child(actions)
	var take_selected_button: Button = _pause_button("Take", Callable(self, "_take_selected_from_viewer"))
	take_selected_button.custom_minimum_size = Vector2(118, 34)
	var close_button: Button = _pause_button("Close", Callable(self, "_hide_discard_viewer"))
	close_button.custom_minimum_size = Vector2(118, 34)
	actions.add_child(take_selected_button)
	actions.add_child(close_button)

	center_discard_card = Button.new()
	center_discard_card.name = "CenterDiscardCard"
	center_discard_card.text = ""
	center_discard_card.z_index = 58
	center_discard_card.focus_mode = Control.FOCUS_NONE
	center_discard_card.add_theme_stylebox_override("normal", _card_button_style(false, false))
	center_discard_card.add_theme_stylebox_override("hover", _card_button_style(true, false))
	center_discard_card.add_theme_stylebox_override("pressed", _card_button_style(true, false))
	center_discard_card.pressed.connect(_show_discard_viewer)
	center_discard_card.visible = false
	root.add_child(center_discard_card)

	center_discard_stack = Control.new()
	center_discard_stack.name = "CenterDiscardStack"
	center_discard_stack.z_index = 58
	center_discard_stack.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(center_discard_stack)

func _build_meld_zoom_overlay(root: Control) -> void:
	meld_zoom_overlay = Control.new()
	meld_zoom_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	meld_zoom_overlay.visible = false
	root.add_child(meld_zoom_overlay)
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.12, 0.07, 0.14, 0.5)
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_hide_meld_zoom()
		elif event is InputEventScreenTouch and event.pressed:
			_hide_meld_zoom()
	)
	meld_zoom_overlay.add_child(dim)

	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-165, -90)
	panel.custom_minimum_size = Vector2(330, 180)
	panel.add_theme_stylebox_override("panel", _small_ui_style(Color("#4a274f"), Color("#f2c268")))
	meld_zoom_overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

func _build_meld_board(root: Control) -> void:
	meld_board_layer = Control.new()
	meld_board_layer.name = "ReadableMeldBoard"
	meld_board_layer.set_anchors_preset(Control.PRESET_TOP_LEFT)
	meld_board_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meld_board_layer.z_index = 26
	root.add_child(meld_board_layer)
	for seat_index in range(4):
		var zone := PanelContainer.new()
		zone.name = "MeldBoardZone_%s" % seat_index
		zone.visible = false
		zone.mouse_filter = Control.MOUSE_FILTER_PASS
		zone.add_theme_stylebox_override("panel", _meld_board_zone_style(false, false, false))
		meld_board_layer.add_child(zone)
		meld_board_zones[seat_index] = zone

		var box := VBoxContainer.new()
		box.name = "Box"
		box.add_theme_constant_override("separation", 3)
		zone.add_child(box)

		var header := Label.new()
		header.name = "Header"
		header.add_theme_font_size_override("font_size", 9)
		header.add_theme_color_override("font_color", Color("#fff4e6"))
		header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(header)

		var list := GridContainer.new()
		list.name = "MeldList"
		list.columns = 3
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.size_flags_vertical = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("h_separation", 4)
		list.add_theme_constant_override("v_separation", 4)
		box.add_child(list)

func _layout_meld_board(viewport_size: Vector2, safe_top: float, safe_side: float, action_y: float) -> void:
	if meld_board_layer == null:
		return
	meld_board_layer.size = viewport_size
	var is_landscape: bool = viewport_size.x > viewport_size.y
	var board_width: float = minf(viewport_size.x - safe_side * 2.0, 620.0 if is_landscape else 340.0)
	var board_height: float = minf(maxf(220.0, viewport_size.y * (0.40 if is_landscape else 0.32)), action_y - (safe_top + 130.0))
	board_height = clampf(board_height, 210.0, 320.0 if not is_landscape else 285.0)
	var board_position := Vector2((viewport_size.x - board_width) * 0.5, safe_top + (122.0 if not is_landscape else 74.0))
	if board_position.y + board_height > action_y - 8.0:
		board_position.y = maxf(safe_top + 66.0, action_y - board_height - 8.0)

	var top_height: float = 74.0 if not is_landscape else 86.0
	var bottom_height: float = 82.0 if not is_landscape else 94.0
	var side_width: float = board_width * (0.31 if not is_landscape else 0.34)
	var middle_width: float = board_width - side_width * 2.0 - 10.0
	var middle_x: float = board_position.x + side_width + 5.0
	var side_y: float = board_position.y + top_height + 5.0
	var side_height: float = maxf(76.0, board_height - top_height - bottom_height - 10.0)
	var rects: Dictionary = {
		0: Rect2(middle_x, board_position.y + board_height - bottom_height, middle_width, bottom_height),
		1: Rect2(board_position.x + board_width - side_width, side_y, side_width, side_height),
		2: Rect2(middle_x, board_position.y, middle_width, top_height),
		3: Rect2(board_position.x, side_y, side_width, side_height),
	}
	if players.size() == 2:
		rects[1] = Rect2(board_position.x + board_width * 0.18, board_position.y, board_width * 0.64, top_height + 18.0)
		rects[2] = Rect2()
		rects[3] = Rect2()
	elif players.size() == 3:
		rects[1] = Rect2(board_position.x + board_width - side_width, side_y - 8.0, side_width, side_height + 8.0)
		rects[2] = Rect2(board_position.x, side_y - 8.0, side_width, side_height + 8.0)
		rects[3] = Rect2()
	for seat_index in range(4):
		var zone: PanelContainer = meld_board_zones.get(seat_index, null) as PanelContainer
		if zone == null:
			continue
		var rect: Rect2 = rects.get(seat_index, Rect2())
		zone.visible = seat_index < players.size() and rect.size.x > 1.0
		if zone.visible:
			zone.position = rect.position
			zone.custom_minimum_size = rect.size
			zone.size = rect.size
			var list: GridContainer = zone.find_child("MeldList", true, false) as GridContainer
			if list != null:
				list.columns = clampi(floori(rect.size.x / 46.0), 1, 5)
	_render_meld_board()

func _render_meld_board() -> void:
	if meld_board_layer == null:
		return
	meld_board_rows.clear()
	for seat_index in range(4):
		var zone: PanelContainer = meld_board_zones.get(seat_index, null) as PanelContainer
		if zone == null:
			continue
		var header: Label = zone.find_child("Header", true, false) as Label
		var list: GridContainer = zone.find_child("MeldList", true, false) as GridContainer
		if list == null:
			continue
		_clear_control_children(list)
		if seat_index >= players.size():
			continue
		var is_teammate: bool = players.size() == 4 and players[seat_index].team_id == players[0].team_id and seat_index != 0
		var is_current: bool = turn.current_player_index == seat_index
		var has_legal_target: bool = _seat_has_legal_extend_target(seat_index)
		zone.add_theme_stylebox_override("panel", _meld_board_zone_style(is_teammate, is_current, has_legal_target))
		if header != null:
			header.text = "%s  •  %s" % [players[seat_index].display_name, _team_label_for_seat(seat_index)]
			header.add_theme_color_override("font_color", Color("#ffe7a3") if is_teammate or is_current else Color("#fff4e6"))
		var seat_meld_indices: Array[int] = _meld_indices_for_seat(seat_index)
		if seat_meld_indices.is_empty():
			var empty := Label.new()
			empty.text = "No opened melds"
			empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty.add_theme_font_size_override("font_size", 8)
			empty.add_theme_color_override("font_color", Color(1, 0.96, 0.9, 0.68))
			list.add_child(empty)
			continue
		for meld_index in seat_meld_indices:
			list.add_child(_meld_board_row(meld_index))

func _meld_board_row(meld_index: int) -> Button:
	var meld: Dictionary = melds[meld_index]
	var is_legal_extend_target: bool = extend_target_mode and legal_extend_targets.has(meld_index)
	var button := Button.new()
	button.name = "MeldBoardRow_%s" % meld_index
	button.text = ""
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.custom_minimum_size = Vector2(44, 88)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_stylebox_override("normal", _meld_board_row_style(is_legal_extend_target, false))
	button.add_theme_stylebox_override("hover", _meld_board_row_style(is_legal_extend_target, true))
	button.add_theme_stylebox_override("pressed", _meld_board_row_style(true, true))
	button.pressed.connect(Callable(self, "_on_meld_board_meld_pressed").bind(meld_index))
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 1)
	button.add_child(column)
	var cards: Array[Dictionary] = []
	cards.assign(meld.get("cards", []))
	cards = _ordered_meld_cards(cards, meld.get("meta", {}))
	var shown_cards: int = mini(cards.size(), 7)
	for card_index in range(shown_cards):
		column.add_child(_mini_meld_card_label(cards[card_index]))
	if cards.size() > shown_cards:
		var more := Label.new()
		more.text = "+%s more" % (cards.size() - shown_cards)
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		more.add_theme_font_size_override("font_size", 8)
		more.add_theme_color_override("font_color", Color("#ffe7a3"))
		more.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(more)
	meld_board_rows[meld_index] = button
	return button

func _mini_meld_card_label(card: Dictionary) -> Control:
	return _readable_card_control(card, Vector2(36, 15), 8, 10, true)

func _readable_card_control(card: Dictionary, card_size: Vector2, rank_font_size: int, suit_size: int, compact: bool) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = card_size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _card_button_style(false, CardData.is_pinaki(card)))
	var color: Color = Color("#c84d5b") if CardData.is_red_suit(card) else Color("#4a274f")
	if compact:
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 1)
		panel.add_child(row)
		var rank := Label.new()
		rank.text = String(card.get("rank", "?"))
		rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rank.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rank.add_theme_font_size_override("font_size", rank_font_size)
		rank.add_theme_color_override("font_color", color)
		rank.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(rank)
		var small_icon = SUIT_ICON_SCRIPT.new()
		small_icon.custom_minimum_size = Vector2(suit_size, suit_size)
		small_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		small_icon.setup(String(card.get("suit", "spades")), color)
		row.add_child(small_icon)
		return panel
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 0)
	panel.add_child(box)
	var rank_label := Label.new()
	rank_label.text = String(card.get("rank", "?"))
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rank_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rank_label.add_theme_font_size_override("font_size", rank_font_size)
	rank_label.add_theme_color_override("font_color", color)
	rank_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(rank_label)
	var suit_icon = SUIT_ICON_SCRIPT.new()
	suit_icon.custom_minimum_size = Vector2(suit_size, suit_size)
	suit_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	suit_icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	suit_icon.setup(String(card.get("suit", "spades")), color)
	box.add_child(suit_icon)
	if CardData.is_pinaki(card):
		var pinaki := Label.new()
		pinaki.text = "PINAKI"
		pinaki.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pinaki.add_theme_font_size_override("font_size", maxi(7, rank_font_size - 5))
		pinaki.add_theme_color_override("font_color", Color("#c84d5b"))
		pinaki.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pinaki)
	return panel

func _on_meld_board_meld_pressed(meld_index: int) -> void:
	if extend_target_mode:
		_try_extend_selected_to_meld(meld_index)
		return
	if meld_index >= 0 and meld_index < melds.size():
		_show_meld_zoom(melds[meld_index])

func _seat_has_legal_extend_target(seat_index: int) -> bool:
	for meld_index in legal_extend_targets:
		if meld_index >= 0 and meld_index < melds.size() and int(melds[meld_index].get("owner_seat", -1)) == seat_index:
			return true
	return false

func _meld_indices_for_seat(seat_index: int) -> Array[int]:
	var result: Array[int] = []
	for meld_index in range(melds.size()):
		if int(melds[meld_index].get("owner_seat", -1)) == seat_index:
			result.append(meld_index)
	return result

func _team_label_for_seat(seat_index: int) -> String:
	if players.size() == 4:
		return "Team A" if players[seat_index].team_id == "team_a" else "Team B"
	return "Solo"

func _meld_board_zone_style(is_teammate: bool, is_current: bool, has_legal_target: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.29, 0.15, 0.31, 0.52)
	style.border_color = Color("#f2c268") if is_teammate or has_legal_target or is_current else Color(0.73, 0.60, 0.84, 0.62)
	style.set_border_width_all(2 if is_teammate or has_legal_target or is_current else 1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func _meld_board_row_style(is_legal_target: bool, is_hover: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.84, 0.48, 0.42) if is_legal_target else Color(1, 0.96, 0.9, 0.14)
	if is_hover:
		style.bg_color = Color(1, 0.91, 0.62, 0.52) if is_legal_target else Color(1, 0.96, 0.9, 0.25)
	style.border_color = Color("#f2c268") if is_legal_target else Color(1, 1, 1, 0.12)
	style.set_border_width_all(2 if is_legal_target else 1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	return style

func _build_audio_debug_panel(root: Control) -> void:
	audio_debug_panel = PanelContainer.new()
	audio_debug_panel.name = "AudioDebugPanel"
	audio_debug_panel.visible = false
	audio_debug_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	audio_debug_panel.position = Vector2(-190, 170)
	audio_debug_panel.custom_minimum_size = Vector2(176, 344)
	audio_debug_panel.add_theme_stylebox_override("panel", _small_ui_style(Color(0.29, 0.15, 0.31, 0.88), Color("#f2c268")))
	root.add_child(audio_debug_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	audio_debug_panel.add_child(box)
	var title := Label.new()
	title.text = "Audio Debug (F9)"
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color("#fff4e6"))
	box.add_child(title)
	for item in [
		{"label": "Play UI Click", "key": "ui"},
		{"label": "Play Draw", "key": "draw"},
		{"label": "Play Discard", "key": "discard"},
		{"label": "Play Meld", "key": "meld"},
		{"label": "Play Win", "key": "win"},
		{"label": "Play Ambience", "key": "ambience"},
		{"label": "Music On/Off", "key": "music"},
	]:
		var button := Button.new()
		button.text = String(item["label"])
		button.custom_minimum_size = Vector2(150, 28)
		button.add_theme_font_size_override("font_size", 11)
		button.add_theme_stylebox_override("normal", _small_ui_style(Color("#6a4771"), Color("#d7b55d")))
		button.add_theme_color_override("font_color", Color("#fff4e6"))
		button.pressed.connect(func() -> void:
			if audio_manager != null:
				audio_manager.debug_play(String(item["key"]))
		)
		box.add_child(button)
	var debug_title := Label.new()
	debug_title.text = "Round Debug"
	debug_title.add_theme_font_size_override("font_size", 12)
	debug_title.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(debug_title)
	for debug_item in [
		{"label": "Set Hand To 1", "call": Callable(self, "_debug_set_local_hand_to_one")},
		{"label": "Force Local Win", "call": Callable(self, "_debug_force_local_win")},
		{"label": "Force Bot Win", "call": Callable(self, "_debug_force_bot_win")},
	]:
		var debug_button := Button.new()
		debug_button.text = String(debug_item["label"])
		debug_button.custom_minimum_size = Vector2(150, 28)
		debug_button.add_theme_font_size_override("font_size", 11)
		debug_button.add_theme_stylebox_override("normal", _small_ui_style(Color("#6a4771"), Color("#d7b55d")))
		debug_button.add_theme_color_override("font_color", Color("#fff4e6"))
		debug_button.pressed.connect(debug_item["call"])
		box.add_child(debug_button)

func _toggle_audio_debug_panel() -> void:
	if audio_debug_panel != null:
		audio_debug_panel.visible = not audio_debug_panel.visible

func _handle_presentation_skip_input(event: InputEvent) -> bool:
	if not win_presentation_skip_enabled or win_presentation_overlay == null or not win_presentation_overlay.visible:
		return false
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			win_presentation_skip_requested = true
			return true
	if event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed:
			win_presentation_skip_requested = true
			return true
	return false

func _debug_set_local_hand_to_one() -> void:
	if players.is_empty() or round_finish_in_progress or round_completed:
		return
	if players[0].hand.is_empty():
		players[0].hand.append(CardData.make_card(9001, "spades", "A"))
	while players[0].hand.size() > 1:
		players[0].hand.remove_at(players[0].hand.size() - 1)
	selected_hand_indices.clear()
	selected_hand_indices.append(0)
	_render_everything()
	_set_hint("Debug: local hand set to 1 card.")

func _debug_force_local_win() -> void:
	if players.is_empty() or round_finish_in_progress or round_completed:
		return
	players[0].hand.clear()
	_handle_round_win(0)

func _debug_force_bot_win() -> void:
	if players.size() < 2 or round_finish_in_progress or round_completed:
		return
	players[1].hand.clear()
	_handle_round_win(1)

func _show_meld_zoom(meld: Dictionary) -> void:
	if meld_zoom_overlay == null:
		return
	if audio_manager != null:
		audio_manager.play_ui("modal_open")
	var box: VBoxContainer = meld_zoom_overlay.find_child("Box", true, false) as VBoxContainer
	if box == null:
		return
	_clear_children(box)
	var owner_name: String = "Player"
	var owner_seat: int = int(meld.get("owner_seat", 0))
	if owner_seat >= 0 and owner_seat < players.size():
		owner_name = players[owner_seat].display_name
	var title := Label.new()
	title.text = "%s Meld%s" % [owner_name, " • TEAM" if String(meld.get("team_id", "")) == players[0].team_id else ""]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var cards: Array[Dictionary] = []
	cards.assign(meld.get("cards", []))
	for card in cards:
		row.add_child(_readable_card_control(card, Vector2(48, 78), 13, 20, false))
	meld_zoom_overlay.visible = true

func _show_player_meld_zoom(seat_index: int) -> void:
	if meld_zoom_overlay == null:
		return
	if audio_manager != null:
		audio_manager.play_ui("modal_open")
	var box: VBoxContainer = meld_zoom_overlay.find_child("Box", true, false) as VBoxContainer
	if box == null:
		return
	_clear_children(box)
	var player_name: String = players[seat_index].display_name if seat_index >= 0 and seat_index < players.size() else "Player"
	var team_label: String = "Team A" if seat_index % 2 == 0 else "Team B"
	var title := Label.new()
	title.text = "%s Melds • %s%s" % [player_name, team_label, " • YOUR TEAM" if players.size() == 4 and players[seat_index].team_id == players[0].team_id else ""]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(title)
	var seat_melds: Array[Dictionary] = _melds_for_seat(seat_index)
	for meld_index in range(seat_melds.size()):
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		box.add_child(row)
		var cards: Array[Dictionary] = []
		cards.assign(seat_melds[meld_index].get("cards", []))
		for card in cards:
			row.add_child(_readable_card_control(card, Vector2(44, 70), 12, 18, false))
	var close_button := _pause_button("Close", Callable(self, "_hide_meld_zoom"))
	box.add_child(close_button)
	_focus_camera(_seat_focus_target(seat_index))
	meld_zoom_overlay.visible = true

func _hide_meld_zoom() -> void:
	if meld_zoom_overlay != null:
		meld_zoom_overlay.visible = false
	if audio_manager != null:
		audio_manager.play_ui("modal_close")

func _show_discard_viewer() -> void:
	if discard_viewer == null:
		return
	if turn.current_player_index != 0 or not turn.can_take_discard() or discard_pile.is_empty():
		if audio_manager != null:
			audio_manager.play_ui("disabled_button")
		_set_hint("Discard pile is available only before you discard.")
		return
	if audio_manager != null:
		audio_manager.play_ui("modal_open")
	selected_discard_viewer_index = discard_pile.size() - 1
	pending_discard_index = selected_discard_viewer_index
	_refresh_discard_viewer()
	_layout_discard_viewer_panel()
	_layout_mobile_hud()
	_set_table_overlay_controls_visible(false)
	discard_viewer.visible = true

func _hide_discard_viewer() -> void:
	if discard_viewer != null:
		discard_viewer.visible = false
	_set_table_overlay_controls_visible(true)
	_layout_mobile_hud()
	_update_center_discard_card()
	if audio_manager != null:
		audio_manager.play_ui("modal_close")

func _set_table_overlay_controls_visible(should_show: bool) -> void:
	for control in [draw_button, take_button, meld_button, extend_button, discard_button]:
		if control != null:
			control.visible = should_show
	if meld_board_layer != null:
		meld_board_layer.visible = should_show
	if suggestion_panel != null:
		suggestion_panel.visible = should_show and suggestions_panel_has_content
	if center_discard_card != null:
		center_discard_card.visible = false
	if center_discard_stack != null:
		center_discard_stack.visible = should_show and not discard_pile.is_empty()

func _layout_discard_viewer_panel() -> void:
	if discard_viewer == null:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var panel: PanelContainer = discard_viewer.find_child("DiscardViewerPanel", true, false) as PanelContainer
	var scroll: ScrollContainer = discard_viewer.find_child("DiscardViewerScroll", true, false) as ScrollContainer
	if panel == null or scroll == null:
		return
	var card_count: int = maxi(discard_pile.size(), 1)
	var panel_width: float = clampf(viewport_size.x * 0.72, 236.0, 312.0)
	var max_panel_height: float = maxf(158.0, minf(360.0, viewport_size.y - 180.0))
	var max_list_height: float = maxf(44.0, max_panel_height - 110.0)
	var list_height: float = clampf(float(card_count) * 34.0, 44.0, max_list_height)
	var panel_height: float = clampf(list_height + 106.0, 158.0, max_panel_height)
	scroll.custom_minimum_size = Vector2(0.0, list_height)
	panel.custom_minimum_size = Vector2(panel_width, panel_height)
	panel.size = Vector2(panel_width, panel_height)
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	var x: float = clampf((viewport_size.x - panel_width) * 0.5, 10.0, maxf(10.0, viewport_size.x - panel_width - 10.0))
	var y: float = clampf((viewport_size.y - panel_height) * 0.42, 74.0, maxf(74.0, viewport_size.y - panel_height - 112.0))
	panel.position = Vector2(x, y)

func _refresh_discard_viewer() -> void:
	if discard_viewer == null:
		return
	var list: VBoxContainer = discard_viewer.find_child("DiscardViewerList", true, false) as VBoxContainer
	if list == null:
		return
	_clear_children(list)
	for index in range(discard_pile.size() - 1, -1, -1):
		var button := Button.new()
		var card: Dictionary = discard_pile[index]
		var is_taken: bool = selected_discard_viewer_index >= 0 and index >= selected_discard_viewer_index
		button.text = "%s%s" % [CardData.label(card), "   TAKE" if is_taken else ""]
		button.custom_minimum_size = Vector2(250, 28)
		button.add_theme_font_size_override("font_size", 12)
		button.add_theme_color_override("font_color", Color("#c84d5b") if CardData.is_red_suit(card) else Color("#4a274f"))
		button.add_theme_stylebox_override("normal", _small_ui_style(Color("#fff1cb") if is_taken else Color("#fff4e6"), Color("#f2c268") if is_taken else Color("#d9d7e1")))
		button.add_theme_stylebox_override("pressed", _small_ui_style(Color("#ffe7a3"), Color("#f2c268")))
		button.pressed.connect(Callable(self, "_select_discard_viewer_index").bind(index))
		list.add_child(button)
	_layout_discard_viewer_panel()

func _select_discard_viewer_index(index: int) -> void:
	selected_discard_viewer_index = index
	pending_discard_index = index
	_refresh_discard_viewer()

func _take_selected_from_viewer() -> void:
	if selected_discard_viewer_index < 0:
		return
	if not turn.can_take_discard():
		_set_hint("You can take discard until you discard.")
		return
	pending_discard_index = selected_discard_viewer_index
	_hide_discard_viewer()
	confirm_take_discard()

func _add_action_log(text: String) -> void:
	action_log.push_front(text)
	if action_log.size() > 24:
		action_log.resize(24)
	_refresh_action_log()

func _toggle_action_log() -> void:
	action_log_expanded = not action_log_expanded
	_layout_mobile_hud()
	_refresh_action_log()

func _refresh_action_log() -> void:
	if action_log_box == null:
		return
	_clear_children(action_log_box)
	var visible_count: int = mini(action_log.size(), 6 if action_log_expanded else 2)
	for index in range(visible_count):
		var label := Label.new()
		label.text = String(action_log[index])
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 10)
		label.add_theme_color_override("font_color", Color("#fff4e6"))
		action_log_box.add_child(label)

func _update_action_controls() -> void:
	var round_locked: bool = round_finish_in_progress or round_completed or turn.is_round_closing()
	var is_player_turn: bool = turn.current_player_index == 0 and not round_locked
	var can_draw_now: bool = is_player_turn and turn.can_draw()
	var can_take_now: bool = is_player_turn and turn.can_take_discard() and not discard_pile.is_empty()
	var can_use_now: bool = is_player_turn and turn.can_use_cards()
	if draw_button != null:
		draw_button.disabled = not can_draw_now
		_pulse_available_button(draw_button, can_draw_now)
	if take_button != null:
		take_button.disabled = not can_take_now
	if meld_button != null:
		meld_button.disabled = not can_use_now
	if extend_button != null:
		extend_button.disabled = not (can_use_now and not selected_hand_indices.is_empty())
		_pulse_available_button(extend_button, can_use_now and not selected_hand_indices.is_empty())
	if discard_button != null:
		discard_button.disabled = not (can_use_now and not selected_hand_indices.is_empty())
		_pulse_available_button(discard_button, can_use_now and not selected_hand_indices.is_empty())

func _pulse_available_button(button: Button, active: bool) -> void:
	if not active:
		button.scale = Vector2.ONE
		return
	if absf(button.scale.x - 1.0) < 0.01:
		var tween: Tween = create_tween()
		tween.tween_property(button, "scale", Vector2(1.04, 1.04), 0.34)
		tween.tween_property(button, "scale", Vector2.ONE, 0.34)

func _show_table_feedback(text: String, viewport_ratio: Vector2, color: Color = Color("#fff4e6")) -> void:
	if feedback_layer == null:
		return
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.18, 0.09, 0.2, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.position = get_viewport().get_visible_rect().size * viewport_ratio - Vector2(90, 20)
	label.custom_minimum_size = Vector2(180, 34)
	feedback_layer.add_child(label)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 26.0, 0.65)
	tween.tween_property(label, "modulate:a", 0.0, 0.65)
	tween.finished.connect(label.queue_free)

func _show_meld_open_popup(text: String, cards: Array[Dictionary], seat_index: int) -> void:
	var owner_text: String = text
	if seat_index > 0 and seat_index < players.size():
		owner_text = "%s opened a meld" % players[seat_index].display_name
	_show_table_feedback("%s\n%s" % [owner_text, _compact_cards_text(cards)], Vector2(0.5, 0.38), Color("#f2c268"))
	_burst_sparkles(Vector2(0.5, 0.42))

func _play_meld_open_feedback(text: String, cards: Array[Dictionary], seat_index: int) -> void:
	if feedback_layer == null:
		_show_meld_open_popup(text, cards, seat_index)
		await get_tree().create_timer(0.75).timeout
		return
	var dim := ColorRect.new()
	dim.color = Color(0.12, 0.07, 0.14, 0.34)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	feedback_layer.add_child(dim)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size = Vector2(320, 150)
	box.position = get_viewport().get_visible_rect().size * Vector2(0.5, 0.36) - Vector2(160, 75)
	feedback_layer.add_child(box)
	var title := Label.new()
	title.text = text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30 if cards.size() >= 5 else 24)
	title.add_theme_color_override("font_color", Color("#f2c268"))
	title.add_theme_color_override("font_shadow_color", Color(0.18, 0.09, 0.2, 0.8))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var ordered_cards: Array[Dictionary] = _ordered_meld_cards(cards)
	for card in ordered_cards:
		row.add_child(_readable_card_control(card, Vector2(48, 78), 13, 20, false))
	_burst_sparkles(Vector2(0.5, 0.42))
	var tween := create_tween().set_parallel(true)
	box.scale = Vector2(0.88, 0.88)
	tween.tween_property(box, "scale", Vector2.ONE, 0.18)
	tween.tween_property(dim, "modulate:a", 0.0, 1.15).set_delay(0.35)
	tween.tween_property(box, "modulate:a", 0.0, 1.15).set_delay(0.35)
	await get_tree().create_timer(1.28 if cards.size() < 5 else 1.55).timeout
	dim.queue_free()
	box.queue_free()

func _burst_sparkles(viewport_ratio: Vector2) -> void:
	if feedback_layer == null:
		return
	var origin: Vector2 = get_viewport().get_visible_rect().size * viewport_ratio
	var colors: Array[Color] = [Color("#f2c268"), Color("#ffe7a3"), Color("#f7c6d7"), Color("#fff4e6")]
	for index in range(10):
		var sparkle := ColorRect.new()
		sparkle.color = colors[index % colors.size()]
		var size: float = rng.randf_range(3.5, 7.0)
		sparkle.custom_minimum_size = Vector2(size, size)
		sparkle.position = origin + Vector2(rng.randf_range(-8.0, 8.0), rng.randf_range(-6.0, 6.0))
		sparkle.rotation = rng.randf_range(-0.7, 0.7)
		sparkle.z_index = 185
		feedback_layer.add_child(sparkle)
		var angle: float = TAU * float(index) / 10.0
		var target: Vector2 = origin + Vector2(cos(angle), sin(angle)) * rng.randf_range(30.0, 46.0)
		var tween: Tween = create_tween().set_parallel(true)
		tween.tween_property(sparkle, "position", target, 0.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(sparkle, "rotation", sparkle.rotation + rng.randf_range(-1.4, 1.4), 0.52)
		tween.tween_property(sparkle, "modulate:a", 0.0, 0.52)
		tween.finished.connect(sparkle.queue_free)

func _burst_confetti(viewport_ratio: Vector2, count: int) -> void:
	if feedback_layer == null:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var origin: Vector2 = viewport_size * viewport_ratio
	var colors: Array[Color] = [Color("#f2c268"), Color("#ffe7a3"), Color("#f7c6d7"), Color("#b79ad6"), Color("#fff4e6")]
	var safe_count: int = mini(count, 28)
	for index in range(safe_count):
		var piece := ColorRect.new()
		piece.color = colors[index % colors.size()]
		piece.custom_minimum_size = Vector2(rng.randf_range(4.0, 8.0), rng.randf_range(8.0, 14.0))
		piece.position = origin + Vector2(rng.randf_range(-55.0, 55.0), rng.randf_range(-20.0, 16.0))
		piece.rotation = rng.randf_range(-0.8, 0.8)
		piece.z_index = 190
		feedback_layer.add_child(piece)
		var drift := Vector2(rng.randf_range(-140.0, 140.0), rng.randf_range(80.0, 190.0))
		var tween := create_tween().set_parallel(true)
		tween.tween_property(piece, "position", piece.position + drift, rng.randf_range(0.8, 1.25)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(piece, "rotation", piece.rotation + rng.randf_range(-2.6, 2.6), 1.0)
		tween.tween_property(piece, "modulate:a", 0.0, 1.0).set_delay(0.25)
		tween.finished.connect(piece.queue_free)

func _show_action_near_player(text: String, seat_index: int) -> void:
	if camera == null or seat_index < 0 or seat_index >= seat_root.get_child_count():
		_show_table_feedback(text, Vector2(0.5, 0.38))
		return
	var seat_node: Node3D = seat_root.get_child(seat_index) as Node3D
	var world_position: Vector3 = seat_node.global_position + Vector3(0.0, 1.2, 0.0)
	if camera.is_position_behind(world_position):
		_show_table_feedback(text, Vector2(0.5, 0.38))
		return
	var screen_position: Vector2 = camera.unproject_position(world_position)
	if feedback_layer == null:
		return
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	label.add_theme_color_override("font_shadow_color", Color(0.18, 0.09, 0.2, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.custom_minimum_size = Vector2(180, 34)
	label.position = screen_position - Vector2(90, 18)
	feedback_layer.add_child(label)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 22.0, 0.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.8)
	tween.finished.connect(label.queue_free)

func _build_menu_layer() -> void:
	menu_canvas = CanvasLayer.new()
	menu_canvas.name = "MenuFlow"
	menu_canvas.layer = 20
	add_child(menu_canvas)
	menu_root = Control.new()
	menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_root.theme = ui_theme
	menu_canvas.add_child(menu_root)
	toast_label = Label.new()
	toast_label.visible = false
	toast_label.position = Vector2(26, 790)
	toast_label.add_theme_color_override("font_color", Color("#f2c268"))
	toast_label.add_theme_font_size_override("font_size", 13)
	menu_root.add_child(toast_label)

func _build_audio_hooks() -> void:
	for hook in ["button_press", "room_created", "player_joined", "player_ready", "countdown", "match_start", "round_win", "match_win"]:
		var player := AudioStreamPlayer.new()
		player.name = "Audio_%s" % hook
		add_child(player)
		audio_hooks[hook] = player

func _show_splash() -> void:
	if audio_manager != null:
		audio_manager.play_menu_music()
	_show_main_menu()

func _show_main_menu() -> void:
	if audio_manager != null:
		audio_manager.play_menu_music()
	app_screen = AppScreen.MAIN_MENU
	screen_manager.change_to("main_menu")
	_clear_menu()
	_set_menu_visible(true)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 18)
	menu_root.add_child(margin)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.12, 0.06, 0.16, 0.94), 24))
	margin.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	box.add_child(top_bar)
	var avatar := Label.new()
	avatar.text = "P"
	avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.custom_minimum_size = Vector2(48, 48)
	avatar.add_theme_font_size_override("font_size", 22)
	avatar.add_theme_color_override("font_color", Color("#fff4e6"))
	avatar.add_theme_stylebox_override("normal", _panel_style(Color("#6b48bc"), 24))
	top_bar.add_child(avatar)
	var profile := Label.new()
	profile.text = "YSFGRER\nLevel 12"
	profile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile.add_theme_font_size_override("font_size", 13)
	profile.add_theme_color_override("font_color", Color("#fff4e6"))
	top_bar.add_child(profile)
	var gear := _small_button("Settings", Callable(self, "_show_settings"))
	top_bar.add_child(gear)

	_add_spacer(box, 18)
	var logo := Label.new()
	logo.text = "Pinaki"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 54)
	logo.add_theme_color_override("font_color", Color("#f7c6d7"))
	logo.add_theme_color_override("font_shadow_color", Color("#6b48bc"))
	logo.add_theme_constant_override("shadow_offset_x", 2)
	logo.add_theme_constant_override("shadow_offset_y", 3)
	box.add_child(logo)
	var subtitle := Label.new()
	subtitle.text = "101 Card Game"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(subtitle)
	_add_spacer(box, 22)
	box.add_child(_menu_button("QUICK PLAY", "Start a cozy local match", true, Callable(self, "_show_quick_play_setup")))
	box.add_child(_menu_button("HOW TO PLAY", "Learn Pinaki rules", false, Callable(self, "_show_mode_info")))
	box.add_child(_menu_button("SETTINGS", "Music, ambience, SFX", false, Callable(self, "_show_settings")))
	_add_spacer(box, 8)
	var footer := Label.new()
	footer.text = "Home"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(footer)

func _show_settings(in_game: bool = false) -> void:
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("SETTINGS", "Audio settings" if in_game else "Before match start")
	box.add_child(_section_label("Audio"))
	if audio_manager != null:
		box.add_child(_volume_row("Master Volume", "master", audio_manager.master_volume))
		box.add_child(_volume_row("Music Volume", "music", audio_manager.music_volume))
		box.add_child(_volume_row("Ambience Volume", "ambience", audio_manager.ambience_volume))
		box.add_child(_volume_row("Sound Effects Volume", "sfx", audio_manager.sfx_volume))
		box.add_child(_volume_row("UI Volume", "ui", audio_manager.ui_volume))
		box.add_child(_volume_row("Character Voices", "reactions", audio_manager.reaction_volume))
		var mute_row := HBoxContainer.new()
		var mute_label := Label.new()
		mute_label.text = "Mute All"
		mute_label.custom_minimum_size = Vector2(210, 28)
		mute_label.add_theme_color_override("font_color", Color("#fff4e6"))
		mute_row.add_child(mute_label)
		var mute_box := CheckBox.new()
		mute_box.button_pressed = audio_manager.muted
		mute_box.toggled.connect(func(value: bool) -> void:
			audio_manager.set_muted(value)
			audio_manager.play_ui("toggle")
		)
		mute_row.add_child(mute_box)
		box.add_child(mute_row)
	box.add_child(_section_label("Match Length"))
	if in_game:
		var locked := Label.new()
		locked.text = "%s rounds - locked during active match" % session_config.match_rounds
		locked.add_theme_color_override("font_color", Color("#fff4e6"))
		box.add_child(locked)
	else:
		for rounds in [6, 8, 11]:
			box.add_child(_selection_button("%s" % rounds, "ROUNDS", session_config.match_rounds == rounds, Callable(self, "_select_menu_match_length").bind(rounds)))
	box.add_child(_back_button(Callable(self, "_return_from_game_settings") if in_game else Callable(self, "_show_main_menu")))

func _return_from_game_settings() -> void:
	_clear_menu()
	app_screen = AppScreen.GAME
	_set_menu_visible(false)

func _volume_row(label_text: String, kind: String, value: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(150, 28)
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(150, 28)
	slider.value_changed.connect(func(next_value: float) -> void:
		if audio_manager != null:
			audio_manager.set_volume(kind, float(next_value))
	)
	row.add_child(slider)
	return row

func _select_menu_match_length(rounds: int) -> void:
	if app_screen == AppScreen.GAME:
		_toast("Match length is locked during an active match.")
		return
	session_config.match_rounds = rounds
	_show_settings(false)

func _show_quick_play_setup() -> void:
	app_screen = AppScreen.MAIN_MENU
	screen_manager.change_to("quick_play")
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("QUICK PLAY", "How many opponents?")
	box.add_child(_menu_button("1 OPPONENT", "2 total players", true, Callable(self, "_show_match_length_setup").bind(2)))
	box.add_child(_menu_button("2 OPPONENTS", "3 total players", false, Callable(self, "_show_match_length_setup").bind(3)))
	box.add_child(_menu_button("3 OPPONENTS", "4 total players with teams", false, Callable(self, "_show_match_length_setup").bind(4)))
	box.add_child(_back_button(Callable(self, "_show_main_menu")))

func _show_match_length_setup(player_count: int) -> void:
	pending_quick_player_count = clampi(player_count, 2, 4)
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("MATCH LENGTH", "How many rounds?")
	for rounds in [6, 8, 11]:
		box.add_child(_menu_button("%s ROUNDS" % rounds, "Selected before match start", rounds == session_config.match_rounds, Callable(self, "_start_quick_play_with_rounds").bind(pending_quick_player_count, rounds)))
	box.add_child(_back_button(Callable(self, "_show_quick_play_setup")))

func _show_create_room() -> void:
	app_screen = AppScreen.CREATE_ROOM
	screen_manager.change_to("create_room")
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("ODA KUR", "Choose the local prototype match setup")
	box.add_child(_back_button(Callable(self, "_show_main_menu")))
	box.add_child(_section_label("Player Count"))
	var players_row := HBoxContainer.new()
	players_row.add_theme_constant_override("separation", 8)
	for count in [2, 3, 4]:
		players_row.add_child(_selection_button("%s" % count, "PLAYERS", session_config.player_count == count, Callable(self, "_select_player_count").bind(count)))
	box.add_child(players_row)
	box.add_child(_section_label("Match Length"))
	var rounds_row := HBoxContainer.new()
	rounds_row.add_theme_constant_override("separation", 8)
	for rounds in [6, 8, 11]:
		rounds_row.add_child(_selection_button("%s" % rounds, "ROUNDS", session_config.match_rounds == rounds, Callable(self, "_select_rounds").bind(rounds)))
	box.add_child(rounds_row)
	box.add_child(_section_label("Room Privacy"))
	var privacy_row := HBoxContainer.new()
	privacy_row.add_theme_constant_override("separation", 8)
	for privacy in ["PRIVATE", "PUBLIC"]:
		privacy_row.add_child(_selection_button(privacy, "", session_config.privacy == privacy, Callable(self, "_select_privacy").bind(privacy)))
	box.add_child(privacy_row)
	box.add_child(_toggle_row("Allow spectators", false))
	box.add_child(_toggle_row("Custom rules", false))
	box.add_child(_menu_button("CREATE ROOM", "Generate local room code", true, Callable(self, "_create_room")))

func _show_join_room() -> void:
	app_screen = AppScreen.JOIN_ROOM
	screen_manager.change_to("join_room")
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("ODAYA KATIL", "Enter a mock room code")
	box.add_child(_back_button(Callable(self, "_show_main_menu")))
	join_code_field = LineEdit.new()
	join_code_field.placeholder_text = "PINAKI"
	join_code_field.max_length = 6
	join_code_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	join_code_field.add_theme_font_size_override("font_size", 34)
	join_code_field.text_changed.connect(_on_join_code_changed)
	box.add_child(join_code_field)
	box.add_child(_menu_button("JOIN ROOM", "PINAKI is accepted in prototype", true, Callable(self, "_join_room")))
	box.add_child(_menu_button("QR SCAN", "Placeholder", false, Callable(self, "_toast").bind("QR scan is a placeholder.")))

func _show_lobby() -> void:
	app_screen = AppScreen.LOBBY
	screen_manager.change_to("lobby")
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("ROOM: %s" % session_config.room_code, "%s • %s rounds" % [session_config.mode_label(), session_config.match_rounds])
	box.add_child(_back_button(Callable(self, "_show_main_menu")))
	box.add_child(_menu_button("COPY CODE", "Copies locally soon", false, Callable(self, "_toast").bind("Room code copied: %s" % session_config.room_code)))
	box.add_child(_section_label("Players (%s/%s)" % [mock_lobby.players.size(), session_config.player_count]))
	for index in range(session_config.player_count):
		box.add_child(_player_row(index))
	var can_start_match: bool = mock_lobby.is_match_ready(session_config.player_count)
	var start_button := _menu_button("START GAME", "Enabled when all seats are ready", true, Callable(self, "_show_match_ready"))
	start_button.disabled = not can_start_match
	box.add_child(start_button)
	box.add_child(_section_label("Developer Mock Controls"))
	var dev_row := HBoxContainer.new()
	dev_row.add_theme_constant_override("separation", 8)
	dev_row.add_child(_small_button("+ Mock", Callable(self, "_lobby_add_mock")))
	dev_row.add_child(_small_button("- Mock", Callable(self, "_lobby_remove_mock")))
	dev_row.add_child(_small_button("Ready All", Callable(self, "_lobby_ready_all")))
	box.add_child(dev_row)

func _show_match_ready() -> void:
	app_screen = AppScreen.MATCH_READY
	screen_manager.change_to("match_ready")
	session_config.reset_rounds()
	team_a_score = 0
	team_b_score = 0
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("READY?", "%s • %s rounds" % [session_config.mode_label(), session_config.match_rounds])
	countdown_label = Label.new()
	countdown_label.text = "3"
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.add_theme_font_size_override("font_size", 72)
	countdown_label.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(countdown_label)
	for player in mock_lobby.players:
		box.add_child(_ready_avatar_row(player))
	_run_countdown()

func _show_round_result() -> void:
	app_screen = AppScreen.ROUND_RESULT
	screen_manager.change_to("round_result")
	_clear_menu()
	_set_menu_visible(true)
	var title_text: String = String(last_round_result.get("title", "ROUND COMPLETE"))
	var box := _screen_box(title_text, "Round %s / %s" % [session_config.current_round, session_config.match_rounds])
	_add_round_team_stage(box)
	_add_round_score_breakdown(box)
	box.add_child(_menu_button("SHOW SCOREBOARD", "Overall match scores", true, Callable(self, "_show_match_scoreboard")))

func _show_match_result() -> void:
	app_screen = AppScreen.MATCH_RESULT
	screen_manager.change_to("match_result")
	_clear_menu()
	_set_menu_visible(true)
	var winner_label: String = _match_winner_label()
	var box := _screen_box("MATCH OVER", "%s wins" % winner_label)
	var comparison := Label.new()
	comparison.text = _match_comparison_text()
	comparison.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	comparison.add_theme_font_size_override("font_size", 14)
	comparison.add_theme_color_override("font_color", Color("#ffe7a3"))
	box.add_child(comparison)
	for key in match_scores.keys():
		box.add_child(_score_row(_score_label_for_key(String(key)), "%s" % int(match_scores[key]), String(key) == _match_winner_key()))
	_burst_sparkles(Vector2(0.5, 0.36))
	box.add_child(_menu_button("PLAY AGAIN", "Same setup", true, Callable(self, "_restart_match_same_setup")))
	box.add_child(_menu_button("MAIN MENU", "Clear session", false, Callable(self, "_reset_to_main_menu")))

func _show_match_scoreboard() -> void:
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("SCOREBOARD", "Round %s / %s" % [session_config.current_round, session_config.match_rounds])
	for key in match_scores.keys():
		var own_suffix: String = " (You)" if (String(key) == "team_a" and session_config.player_count == 4) or String(key) == "p1" else ""
		box.add_child(_score_row("%s%s" % [_score_label_for_key(String(key)), own_suffix], "%s" % int(match_scores[key]), int(match_scores[key]) >= 0))
	if not round_history.is_empty():
		var history_label := Label.new()
		history_label.text = _round_history_text()
		history_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		history_label.add_theme_font_size_override("font_size", 12)
		history_label.add_theme_color_override("font_color", Color("#fff4e6"))
		box.add_child(history_label)
	var final_round_done: bool = session_config.current_round >= session_config.match_rounds
	if final_round_done:
		box.add_child(_menu_button("MATCH RESULT", "Show final winner", true, Callable(self, "_show_match_result")))
	else:
		box.add_child(_menu_button("NEXT ROUND", "Shuffle and deal again", true, Callable(self, "_continue_after_round")))
	box.add_child(_menu_button("MAIN MENU", "Leave match", false, Callable(self, "_reset_to_main_menu")))

func _quick_match() -> void:
	session_config.player_count = 4
	session_config.match_rounds = 8
	session_config.privacy = "PUBLIC"
	session_config.room_code = _generate_room_code()
	mock_lobby.setup_host()
	mock_lobby.fill_to_count(session_config.player_count)
	_show_lobby()

func _start_practice() -> void:
	session_config.practice_mode = true
	session_config.player_count = 4
	session_config.match_rounds = 8
	session_config.room_code = "BOT888"
	mock_lobby.setup_host()
	mock_lobby.fill_to_count(4)
	_show_match_ready()

func _start_quick_play(player_count: int) -> void:
	_start_quick_play_with_rounds(player_count, session_config.match_rounds)

func _start_quick_play_with_rounds(player_count: int, rounds: int) -> void:
	if audio_manager != null:
		audio_manager.play_ui("match_option")
		audio_manager.play_game_music("normal")
	session_config.practice_mode = true
	session_config.player_count = clampi(player_count, 2, 4)
	session_config.match_rounds = rounds
	session_config.current_round = 1
	_reset_match_scores()
	app_screen = AppScreen.GAME
	_set_menu_visible(false)
	is_local_bot_game = true
	start_local_round(session_config.player_count, true)

func _reset_match_scores() -> void:
	match_scores.clear()
	round_history.clear()
	team_a_score = 0
	team_b_score = 0
	if session_config.player_count == 4:
		match_scores["team_a"] = 0
		match_scores["team_b"] = 0
	else:
		for index in range(session_config.player_count):
			match_scores["p%s" % [index + 1]] = 0

func _create_room() -> void:
	session_config.room_code = _generate_room_code()
	session_config.practice_mode = false
	mock_lobby.setup_host()
	_show_lobby()

func _join_room() -> void:
	var code := join_code_field.text.strip_edges().to_upper()
	if code != "PINAKI" and code.length() < 5:
		_toast("Enter PINAKI or a 5+ character mock code.")
		return
	session_config.room_code = code
	mock_lobby.setup_host()
	mock_lobby.fill_to_count(session_config.player_count)
	_show_lobby()

func _select_player_count(count: int) -> void:
	session_config.player_count = count
	_show_create_room()

func _select_rounds(rounds: int) -> void:
	session_config.match_rounds = rounds
	_show_create_room()

func _select_privacy(privacy: String) -> void:
	session_config.privacy = privacy
	_show_create_room()

func _lobby_add_mock() -> void:
	mock_lobby.add_mock_player()
	_show_lobby()

func _lobby_remove_mock() -> void:
	mock_lobby.remove_mock_player()
	_show_lobby()

func _lobby_ready_all() -> void:
	mock_lobby.fill_to_count(session_config.player_count)
	for index in range(mock_lobby.players.size()):
		mock_lobby.players[index]["ready"] = true
	_show_lobby()

func _run_countdown() -> void:
	for text in ["3", "2", "1", "START"]:
		countdown_label.text = text
		_pulse_control(countdown_label)
		await get_tree().create_timer(0.45).timeout
	_enter_game_table()

func _enter_game_table() -> void:
	app_screen = AppScreen.GAME
	_set_menu_visible(false)
	start_local_round(session_config.player_count, true)

func _continue_after_round() -> void:
	session_config.current_round += 1
	if session_config.current_round > session_config.match_rounds:
		_show_match_result()
	else:
		_enter_game_table()

func _restart_match_same_setup() -> void:
	session_config.current_round = 1
	_reset_match_scores()
	app_screen = AppScreen.GAME
	_set_menu_visible(false)
	start_local_round(session_config.player_count, true)

func _play_again() -> void:
	session_config.reset_rounds()
	team_a_score = 0
	team_b_score = 0
	mock_lobby.fill_to_count(session_config.player_count)
	_show_lobby()

func _score_label_for_key(key: String) -> String:
	if key == "team_a":
		return "Team A"
	if key == "team_b":
		return "Team B"
	for player in players:
		if player.id == key:
			return player.display_name
	return key

func _match_winner_key() -> String:
	var best_key: String = ""
	var best_score: int = -999999
	for key in match_scores.keys():
		var score: int = int(match_scores[key])
		if best_key.is_empty() or score > best_score:
			best_key = String(key)
			best_score = score
	return best_key

func _match_winner_label() -> String:
	return _score_label_for_key(_match_winner_key())

func _round_history_text() -> String:
	var lines: Array[String] = []
	for item in round_history:
		lines.append("R%s: %s" % [int(item.get("round", 0)), String(item.get("title", ""))])
	return "\n".join(lines)

func _reset_to_main_menu() -> void:
	session_config = GAME_SESSION_CONFIG_SCRIPT.new()
	mock_lobby = MOCK_LOBBY_MANAGER_SCRIPT.new()
	team_a_score = 0
	team_b_score = 0
	_show_main_menu()

func _show_mode_info() -> void:
	_clear_menu()
	_set_menu_visible(true)
	var box := _screen_box("HOW TO PLAY", "Pinaki local prototype")
	var rules := Label.new()
	rules.text = "Goal: empty your hand by opening same-suit sequences.\n\nTurn: draw from the deck or take from discard, then optionally open/extend melds, then discard exactly one card.\n\nMelds: 3+ cards in sequence. Non-jokers must share suit.\n\nPinaki: every 2 is a joker and can fill a missing sequence card.\n\n4 players: You + Bot 2 are Team A; Bot 1 + Bot 3 are Team B. Teammates may extend each other's melds.\n\nScoring: 2/3-player winner gets +10. In 4-player mode the winning team gets +20. Cards left in hand become negative penalty points."
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules.add_theme_font_size_override("font_size", 14)
	rules.add_theme_color_override("font_color", Color("#fff4e6"))
	box.add_child(rules)
	box.add_child(_menu_button("BACK", "Return to menu", true, Callable(self, "_show_main_menu")))

func _on_join_code_changed(new_text: String) -> void:
	var upper := new_text.to_upper()
	if upper != new_text:
		join_code_field.text = upper
		join_code_field.caret_column = upper.length()

func _clear_menu() -> void:
	for child in menu_root.get_children():
		if child != toast_label:
			child.queue_free()
	toast_label.visible = false

func _set_menu_visible(should_show: bool) -> void:
	menu_canvas.visible = should_show
	if gameplay_canvas != null:
		gameplay_canvas.visible = not should_show or app_screen == AppScreen.GAME

func _screen_box(title: String, subtitle: String) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 18)
	menu_root.add_child(margin)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.29, 0.15, 0.31, 0.9), 18))
	margin.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 38)
	title_label.add_theme_color_override("font_color", Color("#fff4e6"))
	box.add_child(title_label)

	var sub_label := Label.new()
	sub_label.text = subtitle
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.add_theme_font_size_override("font_size", 14)
	sub_label.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(sub_label)
	return box

func _menu_button(text: String, subtitle: String, primary: bool, callback: Callable) -> Button:
	var button := Button.new()
	button.text = "%s\n%s" % [text, subtitle]
	button.custom_minimum_size = Vector2(0, 68)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("#4a274f") if primary else Color("#fff4e6"))
	button.add_theme_stylebox_override("normal", _panel_style(Color("#f2c268") if primary else Color("#6a4771"), 10))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#ffd887") if primary else Color("#7e5a86"), 10))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#dca94f") if primary else Color("#4a274f"), 10))
	button.pressed.connect(func() -> void:
		_button_bounce(button)
		if audio_manager != null:
			audio_manager.play_ui("primary_button" if primary else "secondary_button")
		callback.call()
	)
	return button

func _selection_button(top: String, bottom: String, selected: bool, callback: Callable) -> Button:
	var button := Button.new()
	button.text = top if bottom.is_empty() else "%s\n%s" % [top, bottom]
	button.custom_minimum_size = Vector2(82, 64)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("#fff4e6"))
	var style := _panel_style(Color("#6a4771"), 10)
	style.border_color = Color("#f2c268") if selected else Color(1, 1, 1, 0.16)
	style.set_border_width_all(2 if selected else 1)
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(callback)
	return button

func _small_button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(88, 38)
	button.add_theme_stylebox_override("normal", _panel_style(Color("#6a4771"), 8))
	button.add_theme_color_override("font_color", Color("#fff4e6"))
	button.pressed.connect(callback)
	return button

func _back_button(callback: Callable) -> Button:
	return _small_button("← Back", callback)

func _section_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("#f2c268"))
	return label

func _toggle_row(text: String, active: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(220, 28)
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	row.add_child(label)
	var toggle := CheckBox.new()
	toggle.button_pressed = active
	toggle.disabled = true
	row.add_child(toggle)
	return row

func _player_row(index: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_avatar_dot(index))
	var label := Label.new()
	if index < mock_lobby.players.size():
		var player: Dictionary = mock_lobby.players[index]
		label.text = "%s. %s%s — %s" % [
			index + 1,
			String(player.get("name", "Player")),
			" 👑" if bool(player.get("host", false)) else "",
			"Ready" if bool(player.get("ready", false)) else "Not Ready",
		]
	else:
		label.text = "%s. Empty Slot" % [index + 1]
	label.custom_minimum_size = Vector2(250, 34)
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	row.add_child(label)
	return row

func _ready_avatar_row(player: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_avatar_dot(mock_lobby.players.find(player)))
	var label := Label.new()
	label.text = "%s  ✓" % String(player.get("name", "Player"))
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	row.add_child(label)
	return row

func _add_round_team_stage(box: VBoxContainer) -> void:
	var winner_key: String = String(last_round_result.get("winner_key", ""))
	var stage := HBoxContainer.new()
	stage.add_theme_constant_override("separation", 10)
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if session_config.player_count == 4:
		stage.add_child(_round_team_pose_panel("team_a", winner_key == "team_a"))
		stage.add_child(_round_team_pose_panel("team_b", winner_key == "team_b"))
	else:
		for player in players:
			stage.add_child(_round_player_pose_panel(player.seat, player.id == winner_key))
	box.add_child(stage)

	var winner := Label.new()
	winner.text = "%s wins this round" % _score_label_for_key(winner_key)
	winner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	winner.add_theme_font_size_override("font_size", 18)
	winner.add_theme_color_override("font_color", Color("#9ce7c5"))
	box.add_child(winner)

func _round_team_pose_panel(team_key: String, did_win: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style_color: Color = Color(0.34, 0.20, 0.38, 0.92) if did_win else Color(0.24, 0.16, 0.28, 0.78)
	var border_color: Color = Color("#9ce7c5") if did_win else Color("#f7a8b6")
	panel.add_theme_stylebox_override("panel", _result_card_style(style_color, border_color))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)
	var title := Label.new()
	title.text = "%s  %s" % [_score_label_for_key(team_key), "HAPPY" if did_win else "SAD"]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("#9ce7c5") if did_win else Color("#f7a8b6"))
	box.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	for player in players:
		if player.team_id == team_key:
			row.add_child(_result_avatar_pose(player.seat, did_win))
	box.add_child(row)
	return panel

func _round_player_pose_panel(seat_index: int, did_win: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _result_card_style(Color(0.34, 0.20, 0.38, 0.9), Color("#9ce7c5") if did_win else Color("#f7a8b6")))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)
	var title := Label.new()
	title.text = "%s  %s" % [players[seat_index].display_name, "HAPPY" if did_win else "SAD"]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color("#9ce7c5") if did_win else Color("#f7a8b6"))
	box.add_child(title)
	box.add_child(_result_avatar_pose(seat_index, did_win))
	return panel

func _result_avatar_pose(seat_index: int, did_win: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var face := Label.new()
	face.text = "★_★" if did_win else "._."
	face.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	face.custom_minimum_size = Vector2(46, 38)
	face.add_theme_font_size_override("font_size", 18)
	face.add_theme_color_override("font_color", Color("#4a274f"))
	face.add_theme_stylebox_override("normal", _avatar_pose_style(seat_index, did_win))
	box.add_child(face)
	var player_name_label := Label.new()
	player_name_label.text = players[seat_index].display_name if seat_index < players.size() else "Player"
	player_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_name_label.add_theme_font_size_override("font_size", 9)
	player_name_label.add_theme_color_override("font_color", Color("#fff4e6"))
	box.add_child(player_name_label)
	return box

func _avatar_pose_style(seat_index: int, did_win: bool) -> StyleBoxFlat:
	var colors: Array[Color] = [Color("#f7c6d7"), Color("#bfd8f7"), Color("#c9e7c5"), Color("#ffe7a3")]
	var style := StyleBoxFlat.new()
	style.bg_color = colors[seat_index % colors.size()].lightened(0.08 if did_win else -0.08)
	style.border_color = Color("#f2c268") if did_win else Color("#6f5278")
	style.set_border_width_all(2 if did_win else 1)
	style.set_corner_radius_all(18)
	return style

func _add_round_score_breakdown(box: VBoxContainer) -> void:
	var breakdown: Dictionary = last_round_result.get("breakdown", {})
	if breakdown.is_empty():
		return
	var title := Label.new()
	title.text = "Score Calculation"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 2 if breakdown.size() <= 2 else 1
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for key in breakdown.keys():
		var item: Dictionary = breakdown[key]
		grid.add_child(_round_score_breakdown_panel(String(key), item))

func _round_score_breakdown_panel(key: String, item: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _result_card_style(Color(0.98, 0.94, 0.90, 0.12), Color("#d7b55d")))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)
	var title := Label.new()
	title.text = _score_label_for_key(key)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("#fff4e6"))
	box.add_child(title)
	box.add_child(_score_calc_row("Opened cards", int(item.get("opened_points", 0)), true, false))
	box.add_child(_score_calc_row("Cards in hand", -int(item.get("hand_penalty", 0)), false, false))
	box.add_child(_score_calc_row("Winner bonus", int(item.get("winner_bonus", 0)), true, false))
	box.add_child(_score_calc_row("Round total", int(item.get("round_total", 0)), int(item.get("round_total", 0)) >= 0, true))
	box.add_child(_score_calc_row("Match total", int(item.get("cumulative_total", 0)), int(item.get("cumulative_total", 0)) >= 0, true))
	return panel

func _score_calc_row(label_text: String, value: int, positive: bool, emphasized: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 11 if not emphasized else 13)
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	row.add_child(label)
	var score := Label.new()
	score.text = "0"
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score.custom_minimum_size = Vector2(62, 22)
	score.add_theme_font_size_override("font_size", 14 if not emphasized else 18)
	score.add_theme_color_override("font_color", Color("#9ce7c5") if positive else Color("#f7a8b6"))
	row.add_child(score)
	_animate_score_count(score, _signed_score_text(value))
	return row

func _result_card_style(color: Color, border: Color) -> StyleBoxFlat:
	var style := _panel_style(color, 12)
	style.border_color = border
	style.set_border_width_all(1)
	return style

func _score_row(label_text: String, score_text: String, positive: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(190, 36)
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	row.add_child(label)
	var score := Label.new()
	score.text = "0"
	score.add_theme_color_override("font_color", Color("#9ce7c5") if positive else Color("#f7a8b6"))
	score.add_theme_font_size_override("font_size", 22)
	row.add_child(score)
	_animate_score_count(score, score_text)
	_pulse_control(score)
	return row

func _add_round_comparison_summary(box: VBoxContainer) -> void:
	var breakdown: Dictionary = last_round_result.get("breakdown", {})
	if breakdown.is_empty():
		return
	var title := Label.new()
	title.text = "Team Comparison" if session_config.player_count == 4 else "Player Comparison"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("#f2c268"))
	box.add_child(title)
	for key in breakdown.keys():
		var item: Dictionary = breakdown[key]
		var line := Label.new()
		line.text = "%s  Opened +%s  Hand -%s  Bonus +%s" % [
			_score_label_for_key(String(key)),
			int(item.get("opened_points", 0)),
			int(item.get("hand_penalty", 0)),
			int(item.get("winner_bonus", 0)),
		]
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.add_theme_font_size_override("font_size", 12)
		line.add_theme_color_override("font_color", Color("#fff4e6"))
		box.add_child(line)

func _match_comparison_text() -> String:
	var lines: Array[String] = []
	for key in match_scores.keys():
		lines.append("%s: %s" % [_score_label_for_key(String(key)), int(match_scores[key])])
	return "  •  ".join(lines)

func _animate_score_count(label: Label, score_text: String) -> void:
	var target: int = _parse_score_text(score_text)
	var tween := create_tween()
	tween.tween_method(func(value: float) -> void:
		var rounded: int = roundi(value)
		label.text = _score_display_text(rounded, score_text)
	, 0.0, float(target), 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _parse_score_text(score_text: String) -> int:
	var clean: String = score_text.replace("+", "").strip_edges()
	if clean.is_valid_int():
		return int(clean)
	return 0

func _score_display_text(value: int, original_text: String) -> String:
	if original_text.begins_with("+") and value > 0:
		return "+%s" % value
	return "%s" % value

func _avatar_dot(index: int) -> ColorRect:
	var colors: Array[Color] = [Color("#f7c6d7"), Color("#bfd8f7"), Color("#c9e7c5"), Color("#ffe7a3")]
	var dot := ColorRect.new()
	dot.color = colors[index % colors.size()]
	dot.custom_minimum_size = Vector2(28, 28)
	return dot

func _add_profile_header(box: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(_avatar_dot(0))
	var label := Label.new()
	label.text = "You  •  Level 1"
	label.add_theme_color_override("font_color", Color("#fff4e6"))
	row.add_child(label)
	box.add_child(row)

func _panel_style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _pulse_control(control: Control) -> void:
	control.pivot_offset = control.size * 0.5
	var tween := create_tween()
	tween.tween_property(control, "scale", Vector2(1.04, 1.04), 0.12)
	tween.tween_property(control, "scale", Vector2.ONE, 0.18)

func _button_bounce(button: Button) -> void:
	button.pivot_offset = button.size * 0.5
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector2(0.98, 0.98), 0.06)
	tween.tween_property(button, "scale", Vector2.ONE, 0.1)

func _toast(text: String) -> void:
	toast_label.text = text
	toast_label.visible = true
	var tween := create_tween()
	tween.tween_interval(1.35)
	tween.tween_callback(func() -> void: toast_label.visible = false)

func _generate_room_code() -> String:
	var chars := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var code := ""
	for index in range(5):
		code += chars[rng.randi_range(0, chars.length() - 1)]
	return code

func _add_spacer(box: VBoxContainer, height: int) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, height)
	box.add_child(spacer)

func _build_pinaki_theme() -> Theme:
	var theme := Theme.new()
	theme.set_color("font_color", "Label", Color("#fff4e6"))
	theme.set_font_size("font_size", "Label", 14)
	theme.set_color("font_color", "Button", Color("#fff4e6"))
	return theme

func _render_everything() -> void:
	_clear_children(card_root)
	_clear_children(hand_root)
	_clear_children(seat_root)
	_clear_children(deck_anchor)
	_clear_children(discard_anchor)
	_clear_children(meld_root)
	_build_pile_input_areas()
	hand_nodes.clear()
	discard_nodes.clear()
	_render_seats()
	_render_deck()
	_render_discard()
	_render_melds()
	_render_hand(false)
	_update_status()
	_update_action_controls()
	_update_meld_buttons()

func _render_seats() -> void:
	var colors: Array[Color] = [Color("#f7c6d7"), Color("#bfd8f7"), Color("#c9e7c5"), Color("#ffe7a3")]
	for index in range(players.size()):
		var seat_angle: float = _seat_angle(index, players.size())
		var seat: Node3D = PLAYER_SEAT_SCENE.instantiate() as Node3D
		seat.name = players[index].display_name
		seat.position = Vector3(sin(seat_angle) * 3.18, 0.32, cos(seat_angle) * 3.18)
		seat_root.add_child(seat)
		seat.look_at(Vector3.ZERO, Vector3.UP)
		_build_player_primitive(seat, colors[index % colors.size()], index == 0, index)
		if index != 0:
			_render_opponent_cards(index, seat_angle)

func _render_deck() -> void:
	for index in range(mini(deck.size(), 12)):
		var actor: CardInteraction = _spawn_card({}, false, "deck")
		actor.position = Vector3(0, 0.02 * float(index), 0)
		actor.rotation_degrees = Vector3(0, 7, 0)
		actor.scale = Vector3(0.94, 0.94, 0.94)
		actor.set_selected(turn.can_draw() and turn.current_player_index == 0)
		actor.card_tapped.connect(func(_card_node: CardInteraction) -> void: draw_from_deck())
		actor.mouse_entered.connect(func() -> void: actor.set_selected(true))
		actor.mouse_exited.connect(func() -> void: actor.set_selected(turn.can_draw() and turn.current_player_index == 0))
		deck_anchor.add_child(actor)

func _render_discard() -> void:
	var start_index: int = maxi(0, discard_pile.size() - 4)
	for index in range(start_index, discard_pile.size()):
		var actor: CardInteraction = _spawn_card(discard_pile[index], true, "discard")
		var stack_index: int = index - start_index
		actor.position = Vector3(0.026 * float(stack_index), 0.018 * float(stack_index), 0.02 * float(stack_index))
		actor.rotation_degrees = Vector3(0, -4 + float(stack_index) * 2.0, 0)
		actor.scale = Vector3(0.9, 0.9, 0.9)
		actor.set_selected((turn.can_take_discard() and turn.current_player_index == 0) or (pending_discard_index >= 0 and index >= pending_discard_index))
		actor.card_tapped.connect(func(_card_node: CardInteraction) -> void: _show_discard_viewer())
		actor.mouse_entered.connect(func() -> void: actor.set_selected(true))
		actor.mouse_exited.connect(func() -> void: actor.set_selected((turn.can_take_discard() and turn.current_player_index == 0) or (pending_discard_index >= 0 and index >= pending_discard_index)))
		discard_anchor.add_child(actor)
		discard_nodes.append(actor)

func _render_hand(_animated: bool) -> void:
	for actor in hand_nodes:
		if is_instance_valid(actor):
			actor.queue_free()
	hand_nodes.clear()
	_render_hand_overlay()

func _animate_hand_to_current_order() -> void:
	_render_hand(true)

func _render_hand_overlay() -> void:
	if hand_fan_area == null:
		return
	for child in hand_fan_area.get_children():
		child.queue_free()
	var count: int = players[0].hand.size()
	for index in range(players[0].hand.size()):
		var card: Dictionary = players[0].hand[index]
		var is_selected: bool = selected_hand_indices.has(index)
		var button: Button = _hand_card_button(card, is_selected, _card_can_extend_teammate_meld(card))
		var card_size: Vector2 = _hand_card_size(count)
		var card_position: Vector2 = _hand_card_position(index, count, is_selected)
		button.position = card_position
		button.size = card_size
		button.pivot_offset = card_size * 0.5
		button.rotation_degrees = _hand_card_rotation(index, count)
		button.z_index = 100 + index + (60 if is_selected else 0)
		button.focus_mode = Control.FOCUS_NONE
		button.gui_input.connect(Callable(self, "_on_hand_card_gui_input").bind(index, button))
		button.pressed.connect(Callable(self, "_toggle_hand_index").bind(index))
		hand_fan_area.add_child(button)
	_update_selected_count()

func _hand_card_button(card: Dictionary, is_selected: bool, can_extend_teammate: bool) -> Button:
	var button := Button.new()
	button.text = ""
	button.add_theme_stylebox_override("normal", _card_button_style(is_selected, CardData.is_pinaki(card)))
	button.add_theme_stylebox_override("hover", _card_button_style(is_selected, CardData.is_pinaki(card)))
	button.add_theme_stylebox_override("pressed", _card_button_style(true, CardData.is_pinaki(card)))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 0)
	button.add_child(box)
	var rank := Label.new()
	rank.text = String(card.get("rank", "?"))
	rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rank.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rank.add_theme_font_size_override("font_size", 16)
	rank.add_theme_color_override("font_color", Color("#c84d5b") if CardData.is_red_suit(card) else Color("#4a274f"))
	rank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(rank)
	var suit_icon = SUIT_ICON_SCRIPT.new()
	suit_icon.custom_minimum_size = Vector2(22, 22)
	suit_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	suit_icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	suit_icon.setup(String(card.get("suit", "spades")), Color("#c84d5b") if CardData.is_red_suit(card) else Color("#4a274f"))
	box.add_child(suit_icon)
	if CardData.is_pinaki(card):
		var pinaki := Label.new()
		pinaki.text = "PINAKI"
		pinaki.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pinaki.add_theme_font_size_override("font_size", 8)
		pinaki.add_theme_color_override("font_color", Color("#c84d5b"))
		pinaki.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pinaki)
	if can_extend_teammate:
		var link := Label.new()
		link.text = "⛓"
		link.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		link.position = Vector2(-18, 2)
		link.custom_minimum_size = Vector2(16, 16)
		link.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		link.add_theme_font_size_override("font_size", 12)
		link.add_theme_color_override("font_color", Color("#f2c268"))
		link.add_theme_color_override("font_shadow_color", Color("#4a274f"))
		link.add_theme_constant_override("shadow_offset_x", 1)
		link.add_theme_constant_override("shadow_offset_y", 1)
		link.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(link)
	return button

func _hand_card_size(count: int) -> Vector2:
	if count <= 14:
		return Vector2(50, 78)
	if count <= 20:
		return Vector2(38, 56)
	return Vector2(34, 52)

func _hand_layers(count: int) -> Array[int]:
	if count <= 14:
		return [count]
	var lower: int = ceili(float(count) * 0.54)
	return [lower, count - lower]

func _hand_card_layer_info(index: int, count: int) -> Dictionary:
	var layers: Array[int] = _hand_layers(count)
	if layers.size() == 1 or index < int(layers[0]):
		return {"layer": 0, "index": index, "count": int(layers[0])}
	return {"layer": 1, "index": index - int(layers[0]), "count": int(layers[1])}

func _hand_card_position(index: int, count: int, selected: bool = false) -> Vector2:
	var info: Dictionary = _hand_card_layer_info(index, count)
	var layer: int = int(info.get("layer", 0))
	var layer_index: int = int(info.get("index", 0))
	var layer_count: int = maxi(1, int(info.get("count", count)))
	var card_size: Vector2 = _hand_card_size(count)
	var area_size: Vector2 = _hand_fan_area_size()
	var usable_width: float = maxf(220.0, area_size.x - 18.0)
	var step: float = 0.0 if layer_count <= 1 else minf(card_size.x * 0.70, (usable_width - card_size.x) / float(layer_count - 1))
	var span: float = step * float(layer_count - 1)
	var x: float = (area_size.x - span) * 0.5 + float(layer_index) * step - card_size.x * 0.5
	var normalized: float = 0.0 if layer_count <= 1 else (float(layer_index) / float(layer_count - 1)) * 2.0 - 1.0
	var curve: float = absf(normalized) * (6.0 if layer == 0 else 3.0)
	var y_base: float = area_size.y - card_size.y - 4.0
	if count > 14:
		if layer == 1:
			y_base = 2.0
		else:
			y_base = maxf(card_size.y + 14.0, area_size.y - card_size.y - 4.0)
	var lift: float = 12.0 if selected else 0.0
	return Vector2(x, y_base + curve - lift)

func _hand_card_rotation(index: int, count: int) -> float:
	var info: Dictionary = _hand_card_layer_info(index, count)
	var layer_index: int = int(info.get("index", 0))
	var layer_count: int = maxi(1, int(info.get("count", count)))
	if layer_count <= 1:
		return 0.0
	var normalized: float = (float(layer_index) / float(layer_count - 1)) * 2.0 - 1.0
	return normalized * (10.0 if count <= 14 else 7.0)

func _hand_insert_position(insert_index: int, count: int) -> Vector2:
	if count <= 0:
		return Vector2(_hand_fan_area_size().x * 0.5, 36)
	var clamped_index: int = clampi(insert_index, 0, count)
	if clamped_index == count:
		return _hand_card_position(count - 1, count) + Vector2(_hand_card_size(count).x + 5.0, 8.0)
	return _hand_card_position(clamped_index, count) + Vector2(-5.0, 8.0)

func _hand_fan_area_size() -> Vector2:
	if hand_fan_area != null and hand_fan_area.size.x > 8.0:
		return hand_fan_area.size
	return Vector2(get_viewport().get_visible_rect().size.x - 24.0, 196.0)

func _card_can_extend_teammate_meld(card: Dictionary) -> bool:
	if players.size() != 4 or players.is_empty():
		return false
	for meld_index in range(melds.size()):
		var meld: Dictionary = melds[meld_index]
		if int(meld.get("owner_seat", -1)) == 0:
			continue
		if String(meld.get("team_id", "")) != players[0].team_id:
			continue
		var existing_cards: Array[Dictionary] = []
		existing_cards.assign(meld.get("cards", []))
		var added: Array[Dictionary] = [card]
		var validation: Dictionary = MeldValidator.can_extend(existing_cards, added)
		if bool(validation.get("valid", false)):
			return true
	return false

func _hand_card_text(card: Dictionary) -> String:
	var label_text: String = CardData.label(card)
	if CardData.is_pinaki(card):
		return "%s\nPINAKI" % label_text
	return label_text

func _card_button_style(is_selected: bool, is_pinaki_card: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#fff4e6") if not is_pinaki_card else Color("#fff1cb")
	style.border_color = Color("#f2c268") if is_selected or is_pinaki_card else Color("#d9d7e1")
	style.set_border_width_all(2 if is_selected else 1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style

func _toggle_hand_index(index: int) -> void:
	if Time.get_ticks_msec() < suppress_hand_click_until_msec:
		return
	if hand_dragging:
		hand_dragging = false
		return
	if index < 0 or index >= players[0].hand.size():
		return
	if selected_hand_indices.has(index):
		selected_hand_indices.erase(index)
	else:
		selected_hand_indices.append(index)
	if audio_manager != null:
		audio_manager.play_card("select_card", camera.global_position)
	selected_hand_indices.sort()
	extend_target_mode = false
	legal_extend_targets.clear()
	selected_cards.clear()
	_render_hand_overlay()
	_render_melds()
	_update_action_controls()
	_set_hint("%s card%s selected." % [selected_hand_indices.size(), "" if selected_hand_indices.size() == 1 else "s"])

func _update_selected_count() -> void:
	if selected_count_label != null:
		selected_count_label.text = "Selected: %s" % selected_hand_indices.size()

func _on_hand_card_gui_input(event: InputEvent, index: int, button: Button) -> void:
	if round_finish_in_progress or round_completed or turn.is_round_closing():
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				drag_card_index = index
				drag_card_start = button.get_global_position() + mouse_event.position
				hand_drag_pointer = drag_card_start
				hand_drag_press_msec = Time.get_ticks_msec()
				hand_dragging = false
			elif drag_card_index == index and hand_dragging:
				_finish_hand_drag(button.get_global_position() + mouse_event.position)
	elif event is InputEventMouseMotion and drag_card_index == index:
		var motion := event as InputEventMouseMotion
		var screen_position: Vector2 = button.get_global_position() + motion.position
		hand_drag_pointer = screen_position
		_update_hand_drag_at(screen_position, false)
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			drag_card_index = index
			drag_card_start = button.get_global_position() + touch.position
			hand_drag_pointer = drag_card_start
			hand_drag_press_msec = Time.get_ticks_msec()
			hand_dragging = false
		elif drag_card_index == index and hand_dragging:
			_finish_hand_drag(button.get_global_position() + touch.position)
	elif event is InputEventScreenDrag and drag_card_index == index:
		var touch_drag := event as InputEventScreenDrag
		var touch_screen_position: Vector2 = button.get_global_position() + touch_drag.position
		hand_drag_pointer = touch_screen_position
		_update_hand_drag_at(touch_screen_position, true)

func _handle_hand_drag_input(event: InputEvent) -> bool:
	if drag_card_index < 0:
		return false
	if round_finish_in_progress or round_completed or turn.is_round_closing():
		_reset_hand_drag_state()
		return false
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		_update_hand_drag_at(motion.position, false)
		return hand_dragging
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and not mouse_event.pressed:
			if hand_dragging:
				_finish_hand_drag(mouse_event.position)
				return true
			_reset_hand_drag_state()
			return false
	if event is InputEventScreenDrag:
		var touch_drag := event as InputEventScreenDrag
		_update_hand_drag_at(touch_drag.position, true)
		return true
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if not touch.pressed:
			if hand_dragging:
				_finish_hand_drag(touch.position)
				return true
			_reset_hand_drag_state()
			return false
	return false

func _update_active_hand_mouse_drag() -> void:
	if drag_card_index < 0:
		return
	if round_finish_in_progress or round_completed or turn.is_round_closing():
		_reset_hand_drag_state()
		return
	var mouse_position: Vector2 = get_viewport().get_mouse_position()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_hand_drag_at(mouse_position, false)
		return
	if hand_dragging:
		_finish_hand_drag(mouse_position)
	else:
		_reset_hand_drag_state()

func _update_hand_drag_at(screen_position: Vector2, require_hold: bool) -> void:
	hand_drag_pointer = screen_position
	if require_hold and Time.get_ticks_msec() - hand_drag_press_msec < 180:
		return
	if screen_position.distance_to(drag_card_start) <= 8.0:
		return
	hand_dragging = true
	_select_dragged_card_if_needed()
	legal_extend_targets = _legal_extend_target_indices(_selected_card_data())
	extend_target_mode = not legal_extend_targets.is_empty()
	_render_melds()
	_update_hand_insert_index()

func _reset_hand_drag_state() -> void:
	drag_card_index = -1
	hand_insert_index = -1
	hand_dragging = false

func _select_dragged_card_if_needed() -> void:
	if selected_hand_indices.has(drag_card_index):
		return
	selected_hand_indices.clear()
	selected_hand_indices.append(drag_card_index)

func _finish_hand_drag(end_screen_position: Vector2) -> void:
	if drag_card_index < 0 or drag_card_index >= players[0].hand.size():
		drag_card_index = -1
		return
	if not selected_hand_indices.has(drag_card_index):
		selected_hand_indices.clear()
		selected_hand_indices.append(drag_card_index)
	var drop_target: int = _meld_index_at_screen_position(end_screen_position)
	if drop_target != -1:
		_try_extend_selected_to_meld(drop_target)
		drag_card_index = -1
		hand_insert_index = -1
		hand_dragging = false
		suppress_hand_click_until_msec = Time.get_ticks_msec() + 180
		return
	_update_hand_insert_index()
	var target_index: int = clampi(hand_insert_index, 0, players[0].hand.size())
	if target_index > drag_card_index:
		target_index -= 1
	if target_index != drag_card_index:
		var card: Dictionary = players[0].hand[drag_card_index]
		players[0].hand.remove_at(drag_card_index)
		players[0].hand.insert(target_index, card)
		selected_cards.clear()
		selected_hand_indices.clear()
		_render_hand(true)
		_update_suggestions()
		if audio_manager != null:
			audio_manager.play_card("drop_reorder", camera.global_position)
		_set_hint("Card moved.")
	drag_card_index = -1
	hand_insert_index = -1
	hand_dragging = false
	suppress_hand_click_until_msec = Time.get_ticks_msec() + 180

func _update_hand_insert_index() -> void:
	if hand_fan_area == null:
		return
	var local_pointer: Vector2 = hand_drag_pointer - hand_fan_area.get_global_position()
	var next_index: int = _hand_insert_index_for_local_point(local_pointer)
	hand_insert_index = clampi(next_index, 0, players[0].hand.size())
	_render_hand_overlay()

func _hand_insert_index_for_local_point(local_point: Vector2) -> int:
	var count: int = players[0].hand.size()
	if count <= 1:
		return count
	var layers: Array[int] = _hand_layers(count)
	var selected_layer: int = 0
	if layers.size() > 1:
		selected_layer = 1 if local_point.y < _hand_fan_area_size().y * 0.52 else 0
	var start_index: int = 0 if selected_layer == 0 else int(layers[0])
	var layer_count: int = int(layers[selected_layer])
	var best_index: int = start_index + layer_count
	for local_index in range(layer_count):
		var global_index: int = start_index + local_index
		var center_x: float = _hand_card_position(global_index, count).x + _hand_card_size(count).x * 0.5
		if local_point.x < center_x:
			best_index = global_index
			break
	return clampi(best_index, 0, count)

func _meld_index_at_screen_position(screen_position: Vector2) -> int:
	if camera == null:
		return -1
	for raw_meld_index in meld_board_rows.keys():
		var meld_index_from_board: int = int(raw_meld_index)
		var row_button: Button = meld_board_rows[raw_meld_index] as Button
		if row_button != null and row_button.visible and row_button.get_global_rect().has_point(screen_position):
			if _can_access_meld(meld_index_from_board):
				return meld_index_from_board
	var owner_counts: Dictionary = {}
	for meld_index in range(melds.size()):
		var owner_seat: int = int(melds[meld_index].get("owner_seat", 0))
		var row_index: int = int(owner_counts.get(owner_seat, 0))
		owner_counts[owner_seat] = row_index + 1
		if not _can_access_meld(meld_index):
			continue
		var selected_cards_to_check: Array[Dictionary] = _selected_card_data()
		if selected_cards_to_check.is_empty():
			continue
		var existing_cards: Array[Dictionary] = []
		existing_cards.assign(melds[meld_index].get("cards", []))
		var validation: Dictionary = MeldValidator.can_extend(existing_cards, selected_cards_to_check)
		if not bool(validation.get("valid", false)):
			continue
		var cards: Array = melds[meld_index].get("cards", [])
		for card_index in range(cards.size()):
			var world_position: Vector3 = _player_meld_position(owner_seat, row_index, card_index)
			if camera.is_position_behind(world_position):
				continue
			var card_screen_position: Vector2 = camera.unproject_position(world_position)
			var hit_rect := Rect2(card_screen_position - Vector2(42.0, 58.0), Vector2(84.0, 116.0))
			if hit_rect.has_point(screen_position):
				return meld_index
	return -1

func _update_suggestions() -> void:
	if suggestions_strip == null or players.is_empty():
		return
	_clear_children(suggestions_strip)
	if turn.current_player_index != 0 or not turn.can_use_cards():
		suggestions_panel_has_content = false
		if suggestion_panel != null:
			suggestion_panel.visible = false
		return
	var suggestions: Array[Dictionary] = bot_ai.find_suggestions(players[0].hand, melds, players[0].team_id, false, false)
	if suggestions.is_empty():
		suggestions_panel_has_content = false
		if suggestion_panel != null:
			suggestion_panel.visible = false
		return
	suggestions_panel_has_content = true
	if suggestion_panel != null:
		suggestion_panel.visible = true
		_layout_mobile_hud()
	for index in range(suggestions.size()):
		var suggestion: Dictionary = suggestions[index]
		var cards: Array[Dictionary] = []
		cards.assign(suggestion.get("cards", []))
		cards = _ordered_meld_cards(cards, suggestion.get("meta", {}))
		suggestion["cards"] = cards
		var button: Button = _suggestion_card_group(suggestion)
		button.pressed.connect(Callable(self, "_apply_suggestion").bind(suggestion))
		suggestions_strip.add_child(button)

func _suggestion_card_group(suggestion: Dictionary) -> Button:
	var button := Button.new()
	button.text = ""
	button.custom_minimum_size = Vector2(170, 72)
	button.add_theme_stylebox_override("normal", _small_ui_style(Color(0.45, 0.25, 0.5, 0.82), Color("#f2c268")))
	button.add_theme_stylebox_override("hover", _small_ui_style(Color(0.56, 0.34, 0.62, 0.95), Color("#ffe7a3")))
	button.add_theme_stylebox_override("pressed", _small_ui_style(Color("#6f5278"), Color("#ffe7a3")))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 3)
	button.add_child(box)
	var title := Label.new()
	title.text = "OPEN MELD"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 9)
	title.add_theme_color_override("font_color", Color("#ffe7a3"))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 3)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	var cards: Array[Dictionary] = []
	cards.assign(suggestion.get("cards", []))
	for card in cards:
		var label := Label.new()
		label.text = CardData.label(card)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.custom_minimum_size = Vector2(30, 40)
		label.add_theme_font_size_override("font_size", 10)
		label.add_theme_color_override("font_color", Color("#c84d5b") if CardData.is_red_suit(card) else Color("#4a274f"))
		label.add_theme_stylebox_override("normal", _card_button_style(false, false))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(label)
	button.mouse_entered.connect(func() -> void:
		var tween := create_tween()
		tween.tween_property(button, "position:y", button.position.y - 4.0, 0.1)
	)
	button.mouse_exited.connect(func() -> void:
		var tween := create_tween()
		tween.tween_property(button, "position:y", button.position.y + 4.0, 0.1)
	)
	return button

func _compact_cards_text(raw_cards: Array) -> String:
	var labels: Array[String] = []
	for raw_card in raw_cards:
		var card: Dictionary = raw_card
		labels.append(CardData.label(card))
	return " ".join(labels)

func _ordered_meld_cards(cards: Array[Dictionary], meta: Dictionary = {}) -> Array[Dictionary]:
	var natural_by_value: Dictionary = {}
	var jokers: Array[Dictionary] = []
	for card in cards:
		if CardData.is_pinaki(card):
			jokers.append(card)
		else:
			natural_by_value[CardData.rank_value(card)] = card
	var sequence_values: Array[int] = []
	if meta.has("sequence"):
		for raw_value in meta.get("sequence", []):
			sequence_values.append(int(raw_value))
	else:
		for value in natural_by_value.keys():
			sequence_values.append(int(value))
	sequence_values.sort()
	sequence_values.reverse()
	var ordered: Array[Dictionary] = []
	for value in sequence_values:
		if natural_by_value.has(value):
			ordered.append(natural_by_value[value])
		elif not jokers.is_empty():
			ordered.append(jokers.pop_front())
	while not jokers.is_empty():
		ordered.append(jokers.pop_front())
	return ordered

func _apply_suggestion(suggestion: Dictionary) -> void:
	if not turn.can_use_cards():
		return
	var cards: Array[Dictionary] = []
	cards.assign(suggestion.get("cards", []))
	if cards.is_empty():
		return
	var kind: String = String(suggestion.get("kind", "meld"))
	if kind == "extend":
		var target_index: int = int(suggestion.get("target_index", -1))
		if target_index < 0 or target_index >= melds.size():
			return
		var existing_cards: Array[Dictionary] = []
		existing_cards.assign(melds[target_index].get("cards", []))
		var validation: Dictionary = MeldValidator.can_extend(existing_cards, cards)
		if not bool(validation.get("valid", false)):
			_set_hint(String(validation.get("reason", "Invalid extension.")))
			return
		for card in cards:
			players[0].remove_card(card)
		existing_cards.append_array(cards)
		existing_cards = _ordered_meld_cards(existing_cards, validation)
		melds[target_index]["cards"] = existing_cards
		melds[target_index]["meta"] = validation
		_add_action_log("You extended a team meld with %s" % _compact_cards_text(cards))
		_set_hint("Suggested team extension played.")
	else:
		var validation: Dictionary = MeldValidator.validate(cards)
		if not bool(validation.get("valid", false)):
			_set_hint(String(validation.get("reason", "Invalid meld.")))
			return
		cards = _ordered_meld_cards(cards, validation)
		for card in cards:
			players[0].remove_card(card)
		meld_counter += 1
		melds.append({
			"id": "meld_%s" % meld_counter,
			"owner_id": players[0].id,
			"owner_seat": players[0].seat,
			"team_id": players[0].team_id,
			"cards": cards,
			"meta": validation,
		})
		_show_meld_open_popup("MELD OPENED", cards, 0)
		_add_action_log("You opened %s" % _compact_cards_text(cards))
		_set_hint("Suggested meld opened.")
	selected_cards.clear()
	selected_hand_indices.clear()
	turn.require_discard()
	_render_everything()
	_update_suggestions()
	if await _try_finish_round_for_player(0):
		return

func _update_opponent_labels() -> void:
	if opponent_labels_box == null:
		return
	_clear_children(opponent_labels_box)
	for index in range(1, players.size()):
		var player: PlayerState = players[index]
		var label := Label.new()
		var team_label: String = "Team A" if player.team_id == "team_a" else "Team B"
		label.name = "OpponentLabel_%s" % index
		label.text = "%s\n%s cards\n%s" % [player.display_name, player.card_count(), team_label]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.custom_minimum_size = Vector2(66, 40)
		label.add_theme_font_size_override("font_size", 9)
		label.add_theme_color_override("font_color", Color("#4a274f"))
		opponent_labels_box.add_child(label)
	_position_opponent_labels()

func _position_opponent_labels() -> void:
	if opponent_labels_box == null or camera == null or seat_root == null:
		return
	for index in range(1, players.size()):
		var label: Label = opponent_labels_box.get_node_or_null("OpponentLabel_%s" % index) as Label
		if label == null or index >= seat_root.get_child_count():
			continue
		var seat_node: Node3D = seat_root.get_child(index) as Node3D
		var world_position: Vector3 = seat_node.global_position + Vector3(0.0, 1.45, 0.0)
		if camera.is_position_behind(world_position):
			label.visible = false
			continue
		label.visible = true
		var screen_position: Vector2 = camera.unproject_position(world_position)
		label.position = screen_position - Vector2(label.custom_minimum_size.x * 0.5, label.custom_minimum_size.y)

func _update_meld_buttons() -> void:
	if meld_buttons_layer == null:
		return
	_clear_children(meld_buttons_layer)
	for seat_index in range(players.size()):
		if _melds_for_seat(seat_index).is_empty():
			continue
		var button := Button.new()
		button.name = "MeldInspect_%s" % seat_index
		button.text = "⌕"
		button.custom_minimum_size = Vector2(28, 28)
		button.add_theme_font_size_override("font_size", 14)
		var is_teammate: bool = players.size() == 4 and players[seat_index].team_id == players[0].team_id and seat_index != 0
		button.add_theme_stylebox_override("normal", _small_ui_style(Color("#f2c268") if is_teammate else Color("#fff4e6"), Color("#d7b55d")))
		button.add_theme_color_override("font_color", Color("#4a274f"))
		button.pressed.connect(Callable(self, "_show_player_meld_zoom").bind(seat_index))
		meld_buttons_layer.add_child(button)
	_position_meld_buttons()

func _position_meld_buttons() -> void:
	if meld_buttons_layer == null or camera == null:
		return
	for seat_index in range(players.size()):
		var button: Button = meld_buttons_layer.get_node_or_null("MeldInspect_%s" % seat_index) as Button
		if button == null:
			continue
		var world_position: Vector3 = _player_meld_position(seat_index, 0, 0) + Vector3(0.0, 0.32, 0.0)
		if camera.is_position_behind(world_position):
			button.visible = false
			continue
		button.visible = true
		button.position = camera.unproject_position(world_position) - Vector2(14, 14)

func _melds_for_seat(seat_index: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for meld in melds:
		if int(meld.get("owner_seat", -1)) == seat_index:
			result.append(meld)
	return result

func _render_melds() -> void:
	_clear_children(meld_root)
	var owner_counts: Dictionary = {}
	for meld_index in range(melds.size()):
		var meld: Dictionary = melds[meld_index]
		var owner_seat: int = int(meld.get("owner_seat", 0))
		var row_index: int = int(owner_counts.get(owner_seat, 0))
		owner_counts[owner_seat] = row_index + 1
		var cards: Array[Dictionary] = []
		cards.assign(meld.get("cards", []))
		var is_team_meld: bool = players.size() == 4 and String(meld.get("team_id", "")) == players[0].team_id and owner_seat != 0
		var is_legal_extend_target: bool = extend_target_mode and legal_extend_targets.has(meld_index)
		for card_index in range(cards.size()):
			var actor: CardInteraction = _spawn_card(cards[card_index], true, "meld")
			actor.position = _player_meld_position(owner_seat, row_index, card_index)
			actor.rotation_degrees = Vector3(0, rad_to_deg(_seat_angle(owner_seat, players.size())), 0)
			actor.scale = Vector3(0.42, 0.42, 0.42) if is_team_meld else Vector3(0.34, 0.34, 0.34)
			actor.set_selected(is_legal_extend_target or is_team_meld)
			actor.card_tapped.connect(Callable(self, "_on_meld_actor_tapped").bind(meld_index))
			meld_root.add_child(actor)
	_render_meld_board()

func _on_meld_actor_tapped(_card_node: CardInteraction, meld_index: int) -> void:
	if extend_target_mode:
		_try_extend_selected_to_meld(meld_index)
		return
	if meld_index >= 0 and meld_index < melds.size():
		_show_meld_zoom(melds[meld_index])

func _player_meld_position(owner_seat: int, meld_index: int, card_index: int) -> Vector3:
	var seat_angle: float = _seat_angle(owner_seat, players.size())
	var forward: Vector3 = Vector3(sin(seat_angle), 0.0, cos(seat_angle)).normalized()
	var right: Vector3 = Vector3(forward.z, 0.0, -forward.x).normalized()
	var center: Vector3 = forward * 1.18 + right * ((float(meld_index) - 0.5) * 0.34)
	var vertical_step: Vector3 = forward * 0.085
	return Vector3(center.x, 0.285 + float(card_index) * 0.004, center.z) + vertical_step * float(card_index)

func _render_opponent_cards(seat: int, seat_angle: float) -> void:
	var visible_backs: int = mini(players[seat].card_count(), 7)
	for index in range(visible_backs):
		var actor: CardInteraction = _spawn_card({}, false, "opponent")
		actor.position = HandLayout.opponent_hand_position(seat_angle, index)
		actor.rotation_degrees = Vector3(0, rad_to_deg(seat_angle), 0)
		actor.scale = Vector3(0.46, 0.46, 0.46)
		card_root.add_child(actor)

func _on_hand_card_tapped(actor: CardInteraction) -> void:
	if selected_cards.has(actor):
		selected_cards.erase(actor)
		actor.set_selected(false)
	else:
		selected_cards.append(actor)
		actor.set_selected(true)
	for index in range(hand_nodes.size()):
		var selected: bool = selected_cards.has(hand_nodes[index])
		hand_nodes[index].set_selected(selected)
		hand_nodes[index].animate_to(HandLayout.card_transform(index, hand_nodes.size(), selected), 0.16)

func _on_discard_tapped(_actor: CardInteraction, index: int) -> void:
	if not turn.can_take_discard():
		return
	pending_discard_index = index
	for node_index in range(discard_nodes.size()):
		discard_nodes[node_index].set_selected(node_index >= index)
	_focus_camera(Vector3(0.62, 0.25, -0.08))
	_show_discard_viewer()

func _spawn_card(card: Dictionary, face_up: bool, kind: String) -> CardInteraction:
	var actor: CardInteraction = CARD_SCENE.instantiate() as CardInteraction
	actor.setup(card, face_up, kind)
	return actor

func _selected_card_data() -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	if not selected_hand_indices.is_empty():
		for index in selected_hand_indices:
			if index >= 0 and index < players[0].hand.size():
				cards.append(players[0].hand[index])
		return cards
	for actor in selected_cards:
		cards.append(actor.card)
	return cards

func _animate_selected_to_table(team_id: String, meld_index: int) -> Signal:
	if selected_cards.is_empty():
		return get_tree().create_timer(0.12).timeout
	var tween: Tween = create_tween()
	for index in range(selected_cards.size()):
		var target: Transform3D = Transform3D(Basis.IDENTITY, HandLayout.meld_position(team_id, meld_index, index))
		tween.parallel().tween_property(selected_cards[index], "global_transform", target, 0.18)
	return tween.finished

func _play_pinaki_card(actor: CardInteraction, _card: Dictionary) -> void:
	if audio_manager != null:
		audio_manager.play_gameplay("pinaki_sting", actor.global_position)
	var reveal: Transform3D = Transform3D(Basis.from_euler(Vector3(deg_to_rad(-58), deg_to_rad(180), 0)), Vector3(0, 1.02, -2.36))
	await actor.animate_to(reveal, 0.48)
	actor.set_face_up(true)
	var effect: Node3D = PINAKI_EFFECT_SCENE.instantiate() as Node3D
	effect_root.add_child(effect)
	_build_pinaki_effect(effect, actor.global_position)
	_react_opponents()
	_haptic_pulse(70)
	_set_hint("PİNAKİ!")
	await get_tree().create_timer(1.05).timeout
	effect.queue_free()
	await actor.animate_to(HandLayout.card_transform(players[0].hand.size(), players[0].hand.size() + 1, false), 0.18)

func _react_opponents() -> void:
	for seat_index in range(seat_root.get_child_count()):
		var seat: Node3D = seat_root.get_child(seat_index) as Node3D
		if seat == null or seat.name == "You":
			continue
		_play_character_animation(seat_index, "react_pinaki")
		var start_scale: Vector3 = seat.scale
		var start_rotation: Vector3 = seat.rotation_degrees
		var tween: Tween = create_tween()
		tween.tween_property(seat, "scale", start_scale * 1.04, 0.12)
		tween.parallel().tween_property(seat, "rotation_degrees:x", start_rotation.x - 4.0, 0.12)
		tween.tween_property(seat, "scale", start_scale, 0.18)
		tween.parallel().tween_property(seat, "rotation_degrees", start_rotation, 0.18)

func _play_win_feedback() -> void:
	await _handle_round_win(0)

func _play_round_win_celebration(winner_index: int) -> void:
	var local_team_won: bool = winner_index == 0 or (players.size() == 4 and players[winner_index].team_id == players[0].team_id)
	var winner_title: String = "YOU WIN!" if winner_index == 0 else ("%s WINS" % players[winner_index].display_name.to_upper())
	if players.size() == 4:
		winner_title = "TEAM A WINS!" if players[winner_index].team_id == "team_a" else "TEAM B WINS!"
		if local_team_won:
			winner_title = "YOU WIN!"
	_set_hint(winner_title)
	if audio_manager != null:
		audio_manager.play_victory(local_team_won)
		if winner_index != 0:
			audio_manager.play_reaction("victory_cheer", _seat_world_position(winner_index))
	_show_win_presentation_overlay(winner_index, winner_title, local_team_won)
	_haptic_pulse(95 if local_team_won else 50)
	var ring: MeshInstance3D = MeshInstance3D.new()
	var mesh: TorusMesh = TorusMesh.new()
	mesh.inner_radius = 2.55
	mesh.outer_radius = 2.68
	ring.mesh = mesh
	ring.material_override = mat_gold
	ring.position.y = 0.22
	effect_root.add_child(ring)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(ring, "scale", Vector3(1.08, 1.08, 1.08), 0.6)
	tween.tween_property(ring, "position:y", 0.34, 0.6)
	tween.finished.connect(ring.queue_free)
	_burst_sparkles(Vector2(0.5, 0.35))
	_burst_sparkles(Vector2(0.42, 0.42))
	_burst_sparkles(Vector2(0.58, 0.42))
	_burst_confetti(Vector2(0.5, 0.32), 30)
	if winner_index == 0:
		_play_character_animation(0, "victory")
		camera_zoom = clampf(camera_zoom - 0.1, -0.35, 0.28)
		camera_yaw = clampf(camera_yaw + 0.035, deg_to_rad(-25.0), deg_to_rad(25.0))
		_react_opponents()
	else:
		_focus_camera(_seat_focus_target(winner_index))
		for seat_index in range(players.size()):
			_play_character_animation(seat_index, "victory" if seat_index == winner_index else "defeat")
	camera_focus_offset = Vector3(0.0, 0.08, -0.05)
	await _wait_win_presentation(2.35 if local_team_won else 1.85)
	camera_focus_offset = Vector3.ZERO
	_clear_win_presentation_overlay()

func _haptic_pulse(duration_ms: int) -> void:
	if duration_ms <= 0:
		return
	Input.vibrate_handheld(duration_ms)

func _show_win_presentation_overlay(winner_index: int, winner_title: String, local_team_won: bool) -> void:
	if feedback_layer == null:
		return
	_clear_win_presentation_overlay()
	win_presentation_skip_enabled = false
	win_presentation_skip_requested = false
	win_presentation_overlay = Control.new()
	win_presentation_overlay.name = "WinPresentationOverlay"
	win_presentation_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	win_presentation_overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	win_presentation_overlay.z_index = 180
	feedback_layer.add_child(win_presentation_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.18, 0.08, 0.22, 0.2 if local_team_won else 0.34)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_presentation_overlay.add_child(dim)

	var logo := Label.new()
	logo.text = "PINAKI"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 54)
	logo.add_theme_color_override("font_color", Color("#f2c268"))
	logo.add_theme_color_override("font_shadow_color", Color("#5e3a66"))
	logo.add_theme_constant_override("shadow_offset_x", 3)
	logo.add_theme_constant_override("shadow_offset_y", 3)
	logo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	logo.offset_top = 92
	logo.offset_bottom = 162
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_presentation_overlay.add_child(logo)

	var title := Label.new()
	title.text = winner_title
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#fff4e6") if local_team_won else Color("#f7c6d7"))
	title.add_theme_color_override("font_shadow_color", Color("#4a274f"))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 154
	title.offset_bottom = 204
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_presentation_overlay.add_child(title)

	var sub := Label.new()
	sub.text = _winner_presentation_subtitle(winner_index, local_team_won)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color("#ffe7a3"))
	sub.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sub.offset_top = 205
	sub.offset_bottom = 232
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_presentation_overlay.add_child(sub)

	var skip := Label.new()
	skip.name = "SkipHint"
	skip.text = "Tap to skip"
	skip.visible = false
	skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skip.add_theme_font_size_override("font_size", 12)
	skip.add_theme_color_override("font_color", Color(1, 0.96, 0.9, 0.74))
	skip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	skip.offset_top = -120
	skip.offset_bottom = -92
	skip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	win_presentation_overlay.add_child(skip)

	var tween := create_tween().set_parallel(true)
	logo.scale = Vector2(0.82, 0.82)
	title.scale = Vector2(0.88, 0.88)
	tween.tween_property(logo, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(title, "scale", Vector2.ONE, 0.28).set_delay(0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(dim, "color:a", 0.34 if local_team_won else 0.42, 0.35)
	_burst_confetti(Vector2(0.5, 0.28), 40 if local_team_won else 20)
	_burst_sparkles(Vector2(0.5, 0.25))

func _winner_presentation_subtitle(winner_index: int, local_team_won: bool) -> String:
	if players.size() == 4:
		return "Your team wins the round" if local_team_won else "%s takes the round" % _score_label_for_key(players[winner_index].team_id)
	return "Round cleared" if local_team_won else "%s cleared their hand" % players[winner_index].display_name

func _wait_win_presentation(duration: float) -> void:
	await get_tree().create_timer(1.0).timeout
	win_presentation_skip_enabled = true
	if win_presentation_overlay != null:
		var skip: Label = win_presentation_overlay.get_node_or_null("SkipHint") as Label
		if skip != null:
			skip.visible = true
	var elapsed: float = 1.0
	while elapsed < duration and not win_presentation_skip_requested:
		await get_tree().create_timer(0.08).timeout
		elapsed += 0.08
	win_presentation_skip_enabled = false

func _clear_win_presentation_overlay() -> void:
	win_presentation_skip_enabled = false
	win_presentation_skip_requested = false
	if win_presentation_overlay != null and is_instance_valid(win_presentation_overlay):
		win_presentation_overlay.queue_free()
	win_presentation_overlay = null

func _handle_round_win(winner_index: int) -> void:
	if round_finish_in_progress or round_completed:
		return
	if winner_index < 0 or winner_index >= players.size():
		return
	round_finish_in_progress = true
	round_completed = true
	winning_player_index = winner_index
	turn.finish_round()
	_disable_gameplay_input_for_round_finish()
	_render_everything()
	_update_action_controls()
	_calculate_round_score(winner_index)
	if not round_finished_signal_emitted:
		round_finished_signal_emitted = true
		round_finished.emit(last_round_result)
	await _play_round_win_celebration(winner_index)
	turn.complete_round()
	round_finish_in_progress = false
	_show_round_result()

func _try_finish_round_for_player(player_index: int) -> bool:
	if round_finish_in_progress or round_completed:
		return true
	if player_index < 0 or player_index >= players.size():
		return false
	if not players[player_index].hand.is_empty():
		return false
	await _handle_round_win(player_index)
	return true

func _disable_gameplay_input_for_round_finish() -> void:
	selected_cards.clear()
	selected_hand_indices.clear()
	extend_target_mode = false
	legal_extend_targets.clear()
	pending_discard_index = -1
	if discard_viewer != null:
		discard_viewer.visible = false
	if meld_zoom_overlay != null:
		meld_zoom_overlay.visible = false

func _demo_opponent_turns() -> void:
	while turn.current_player_index != 0:
		var player: PlayerState = players[turn.current_player_index]
		if not deck.is_empty():
			player.hand.append(deck.pop_front())
		if not player.hand.is_empty():
			discard_pile.append(player.hand.pop_back())
		turn.next_turn()

func _run_bot_turns() -> void:
	while turn.current_player_index != 0 and not turn.is_round_closing() and not round_finish_in_progress and not round_completed:
		var bot: PlayerState = players[turn.current_player_index]
		_set_hint("%s is thinking..." % bot.display_name)
		_play_character_animation(bot.seat, "look_at_cards")
		_focus_camera(_seat_focus_target(bot.seat))
		await get_tree().create_timer(0.2).timeout
		_play_character_animation(bot.seat, "thinking")
		await _run_single_bot_turn(bot)
		_render_everything()
		await get_tree().create_timer(0.38).timeout

func _run_single_bot_turn(bot: PlayerState) -> void:
	if round_finish_in_progress or round_completed or turn.is_round_closing():
		return
	var bot_index: int = bot.seat
	if turn.can_draw():
		var take_index: int = bot_ai.choose_discard_take_index(bot.hand, discard_pile, melds, bot.team_id)
		var bot_took_discard: bool = false
		if take_index >= 0 and not discard_pile.is_empty():
			_play_character_animation(bot.seat, "take_discard")
			var take_count: int = discard_pile.size() - take_index
			for index in range(take_index, discard_pile.size()):
				bot.hand.append(discard_pile[index])
			discard_pile = discard_pile.slice(0, take_index)
			bot_took_discard = true
			_add_action_log("%s took %s cards from discard" % [bot.display_name, take_count])
			_show_action_near_player("%s took %s cards" % [bot.display_name, take_count], bot.seat)
			if audio_manager != null:
				audio_manager.play_card("bot_take_discard", _seat_world_position(bot.seat))
		elif not deck.is_empty():
			_play_character_animation(bot.seat, "draw_from_deck")
			bot.hand.append(deck.pop_front())
			_add_action_log("%s drew from deck" % bot.display_name)
			_show_action_near_player("%s drew from deck" % bot.display_name, bot.seat)
			if audio_manager != null:
				audio_manager.play_card("bot_draw", _seat_world_position(bot.seat))
		if bot_took_discard:
			turn.after_take()
		else:
			turn.after_draw()

	var played_any: bool = true
	while played_any:
		played_any = false
		var suggestions: Array[Dictionary] = bot_ai.find_suggestions(bot.hand, melds, bot.team_id)
		if not suggestions.is_empty():
			var suggestion: Dictionary = suggestions[0]
			if _bot_apply_suggestion(bot, suggestion):
				played_any = true
				if await _try_finish_round_for_player(bot_index):
					return

	if await _try_finish_round_for_player(bot_index):
		return

	if not bot.hand.is_empty():
		var next_index: int = (bot_index + 1) % players.size()
		var discard_index: int = bot_ai.choose_discard(bot.hand, players[next_index].team_id, melds)
		discard_index = clampi(discard_index, 0, bot.hand.size() - 1)
		var discard_card: Dictionary = bot.hand[discard_index]
		_play_character_animation(bot.seat, "discard")
		bot.hand.remove_at(discard_index)
		discard_pile.append(discard_card)
		_add_action_log("%s discarded %s" % [bot.display_name, CardData.label(discard_card)])
		_show_action_near_player("%s discarded %s" % [bot.display_name, CardData.label(discard_card)], bot.seat)
		if audio_manager != null:
			audio_manager.play_card("bot_discard", discard_anchor.global_position)
			audio_manager.play_reaction("neutral_murmur", _seat_world_position(bot.seat))
		if await _try_finish_round_for_player(bot_index):
			return
		turn.end_turn()
		turn.next_turn()

func _bot_apply_suggestion(bot: PlayerState, suggestion: Dictionary) -> bool:
	var cards: Array[Dictionary] = []
	cards.assign(suggestion.get("cards", []))
	if cards.is_empty():
		return false
	var kind: String = String(suggestion.get("kind", "meld"))
	if kind == "extend":
		_play_character_animation(bot.seat, "extend_meld")
		var target_index: int = int(suggestion.get("target_index", -1))
		if target_index < 0 or target_index >= melds.size():
			return false
		var existing_cards: Array[Dictionary] = []
		existing_cards.assign(melds[target_index].get("cards", []))
		var validation: Dictionary = MeldValidator.can_extend(existing_cards, cards)
		if not bool(validation.get("valid", false)):
			return false
		for card in cards:
			bot.remove_card(card)
		existing_cards.append_array(cards)
		existing_cards = _ordered_meld_cards(existing_cards, validation)
		melds[target_index]["cards"] = existing_cards
		melds[target_index]["meta"] = validation
		_add_action_log("%s extended a team meld with %s" % [bot.display_name, _compact_cards_text(cards)])
		_show_meld_open_popup("%s extended a meld" % bot.display_name, cards, bot.seat)
		if audio_manager != null:
			audio_manager.play_gameplay("bot_extend_meld", _player_meld_position(bot.seat, 0, 0))
		_react_bot(bot.seat)
		return true

	var validation_meld: Dictionary = MeldValidator.validate(cards)
	if not bool(validation_meld.get("valid", false)):
		return false
	_play_character_animation(bot.seat, "open_meld")
	cards = _ordered_meld_cards(cards, validation_meld)
	for card in cards:
		bot.remove_card(card)
	meld_counter += 1
	melds.append({
		"id": "meld_%s" % meld_counter,
		"owner_id": bot.id,
		"owner_seat": bot.seat,
		"team_id": bot.team_id,
		"cards": cards,
		"meta": validation_meld,
	})
	_add_action_log("%s opened %s" % [bot.display_name, _compact_cards_text(cards)])
	_show_meld_open_popup("%s opened a meld" % bot.display_name, cards, bot.seat)
	if audio_manager != null:
		audio_manager.play_gameplay("bot_open_meld", _player_meld_position(bot.seat, 0, 0))
	_react_bot(bot.seat)
	return true

func _react_bot(seat_index: int) -> void:
	if seat_index < 0 or seat_index >= seat_root.get_child_count():
		return
	var reaction_poses: Array[String] = ["thinking", "look_at_cards", "react_pinaki"]
	_play_character_animation(seat_index, reaction_poses[rng.randi_range(0, reaction_poses.size() - 1)])
	var seat_node: Node3D = seat_root.get_child(seat_index) as Node3D
	var start_rotation: Vector3 = seat_node.rotation_degrees
	var tween: Tween = create_tween()
	tween.tween_property(seat_node, "rotation_degrees:x", start_rotation.x - rng.randf_range(2.5, 4.5), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(seat_node, "rotation_degrees", start_rotation, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _calculate_round_score(winner_index: int) -> void:
	if match_scores.is_empty():
		_reset_match_scores()
	var entries: Array[Dictionary] = []
	var detail_lines: Array[String] = []
	var breakdown: Dictionary = {}
	if players.size() == 4:
		var winner_team: String = players[winner_index].team_id
		for team_key in ["team_a", "team_b"]:
			var opened_points: int = _opened_points_for_team(team_key)
			var hand_penalty: int = _hand_penalty_for_team(team_key)
			var winner_bonus: int = 20 if team_key == winner_team else 0
			var round_total: int = opened_points - hand_penalty + winner_bonus
			var cumulative_total: int = int(match_scores.get(team_key, 0)) + round_total
			match_scores[team_key] = cumulative_total
			breakdown[team_key] = {
				"opened_points": opened_points,
				"hand_penalty": hand_penalty,
				"winner_bonus": winner_bonus,
				"round_total": round_total,
				"cumulative_total": cumulative_total,
			}
			entries.append({
				"label": _score_label_for_key(team_key),
				"delta": round_total,
				"score_text": _signed_score_text(round_total),
			})
			detail_lines.append("%s: opened %s - hand %s + bonus %s = %s" % [
				_score_label_for_key(team_key),
				opened_points,
				hand_penalty,
				winner_bonus,
				_signed_score_text(round_total),
			])
		team_a_score = int(match_scores.get("team_a", 0))
		team_b_score = int(match_scores.get("team_b", 0))
		last_round_result = {
			"title": "%s Wins" % _score_label_for_key(winner_team),
			"winner_key": winner_team,
			"winner_player_index": winner_index,
			"winning_team": winner_team,
			"round": session_config.current_round,
			"match_rounds": session_config.match_rounds,
			"match_complete": session_config.current_round >= session_config.match_rounds,
			"entries": entries,
			"breakdown": breakdown,
			"detail": "\n".join(detail_lines),
		}
	else:
		var winner_key: String = players[winner_index].id
		for player in players:
			var opened_points: int = _opened_points_for_player(player.seat)
			var hand_penalty: int = _hand_penalty(player.hand)
			var winner_bonus: int = 10 if player.seat == winner_index else 0
			var round_total: int = opened_points - hand_penalty + winner_bonus
			var cumulative_total: int = int(match_scores.get(player.id, 0)) + round_total
			match_scores[player.id] = cumulative_total
			breakdown[player.id] = {
				"opened_points": opened_points,
				"hand_penalty": hand_penalty,
				"winner_bonus": winner_bonus,
				"round_total": round_total,
				"cumulative_total": cumulative_total,
			}
			entries.append({"label": player.display_name, "delta": round_total, "score_text": _signed_score_text(round_total)})
			detail_lines.append("%s: opened %s - hand %s + bonus %s = %s" % [
				player.display_name,
				opened_points,
				hand_penalty,
				winner_bonus,
				_signed_score_text(round_total),
			])
		last_round_result = {
			"title": "%s Wins" % players[winner_index].display_name,
			"winner_key": winner_key,
			"winner_player_index": winner_index,
			"round": session_config.current_round,
			"match_rounds": session_config.match_rounds,
			"match_complete": session_config.current_round >= session_config.match_rounds,
			"entries": entries,
			"breakdown": breakdown,
			"detail": "\n".join(detail_lines),
		}
	round_history.append({
		"round": session_config.current_round,
		"title": String(last_round_result.get("title", "")),
		"entries": entries,
		"breakdown": breakdown,
	})

func _hand_penalty(hand: Array[Dictionary]) -> int:
	var total: int = 0
	for card in hand:
		total += CardData.penalty(card)
	return total

func _opened_points_for_team(team_key: String) -> int:
	var total: int = 0
	for meld in melds:
		if String(meld.get("team_id", "")) == team_key:
			var cards: Array = []
			cards.assign(meld.get("cards", []))
			total += _card_points(cards)
	return total

func _opened_points_for_player(seat_index: int) -> int:
	var total: int = 0
	for meld in melds:
		if int(meld.get("owner_seat", -1)) == seat_index:
			var cards: Array = []
			cards.assign(meld.get("cards", []))
			total += _card_points(cards)
	return total

func _hand_penalty_for_team(team_key: String) -> int:
	var total: int = 0
	for player in players:
		if player.team_id == team_key:
			total += _hand_penalty(player.hand)
	return total

func _card_points(raw_cards: Array) -> int:
	var total: int = 0
	for raw_card in raw_cards:
		var card: Dictionary = raw_card
		total += CardData.penalty(card)
	return total

func _signed_score_text(score: int) -> String:
	if score > 0:
		return "+%s" % score
	return "%s" % score

func _focus_camera(target: Vector3) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "camera_focus_offset", Vector3(target.x * 0.055, 0.025, target.z * 0.035), 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "camera_focus_offset", Vector3.ZERO, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _seat_focus_target(seat_index: int) -> Vector3:
	var angle: float = _seat_angle(seat_index, players.size())
	return Vector3(sin(angle), 0.2, cos(angle))

func _seat_world_position(seat_index: int) -> Vector3:
	if seat_root != null and seat_index >= 0 and seat_index < seat_root.get_child_count():
		var seat_node: Node3D = seat_root.get_child(seat_index) as Node3D
		return seat_node.global_position
	var angle: float = _seat_angle(seat_index, players.size())
	return Vector3(sin(angle) * 3.18, 0.32, cos(angle) * 3.18)

func _apply_camera_pose() -> void:
	if camera == null:
		return
	var t: float = float(Time.get_ticks_msec()) * 0.001
	var yaw_offset: float = camera_yaw
	var pitch_offset: float = camera_pitch
	var next_position: Vector3 = camera_base_position + Vector3(yaw_offset * 0.9, sin(t * 0.85) * 0.004 + pitch_offset * 0.35, camera_zoom)
	var next_target: Vector3 = camera_base_target + Vector3(yaw_offset * 0.45, pitch_offset * 0.28, 0.0) + camera_focus_offset
	camera.position = camera.position.lerp(next_position, 0.22)
	camera.look_at(next_target, Vector3.UP)

func _update_camera_drag(pointer_position: Vector2) -> void:
	var delta: Vector2 = pointer_position - camera_last_pointer
	camera_last_pointer = pointer_position
	camera_yaw = clampf(camera_yaw - delta.x * 0.0024, deg_to_rad(-25.0), deg_to_rad(25.0))
	camera_pitch = clampf(camera_pitch + delta.y * 0.0018, deg_to_rad(-15.0), deg_to_rad(15.0))

func _update_keyboard_camera(delta: float) -> void:
	if _is_menu_visible_or_paused():
		return
	var yaw_input: float = 0.0
	var pitch_input: float = 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		yaw_input += 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		yaw_input -= 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		pitch_input += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		pitch_input -= 1.0
	camera_yaw = clampf(camera_yaw + yaw_input * delta * 0.72, deg_to_rad(-25.0), deg_to_rad(25.0))
	camera_pitch = clampf(camera_pitch + pitch_input * delta * 0.48, deg_to_rad(-15.0), deg_to_rad(15.0))

func reset_camera_view() -> void:
	camera_yaw = 0.0
	camera_pitch = 0.0
	camera_zoom = 0.0
	camera_focus_offset = Vector3.ZERO
	_apply_camera_pose()

func _is_menu_visible_or_paused() -> bool:
	if menu_canvas != null and menu_canvas.visible:
		return true
	if pause_overlay != null and pause_overlay.visible:
		return true
	if discard_viewer != null and discard_viewer.visible:
		return true
	if meld_zoom_overlay != null and meld_zoom_overlay.visible:
		return true
	return false

func _debug_camera_forward_hit() -> void:
	if camera == null:
		return
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = camera.global_position
	var forward: Vector3 = -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + forward * 1.4)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit: Dictionary = space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		var distance: float = origin.distance_to(hit.get("position"))
		var object_name: String = collider.get("name") if collider != null else "Unknown"
		print("Camera forward close hit: %s at %.2fm" % [object_name, distance])
	else:
		print("Camera forward close hit: none within 1.4m")

func _build_table_visual(parent: Node3D) -> void:
	_clear_children(parent)
	var surface: MeshInstance3D = MeshInstance3D.new()
	surface.name = "PaddedLavenderSurface"
	var table_mesh: CylinderMesh = CylinderMesh.new()
	table_mesh.top_radius = 2.78
	table_mesh.bottom_radius = 2.78
	table_mesh.height = 0.16
	table_mesh.radial_segments = 72
	surface.mesh = table_mesh
	surface.material_override = mat_table
	surface.position.y = 0.06
	parent.add_child(surface)

	var table_base := MeshInstance3D.new()
	table_base.name = "DarkPlumTableSkirt"
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 2.9
	base_mesh.bottom_radius = 2.98
	base_mesh.height = 0.34
	base_mesh.radial_segments = 72
	table_base.mesh = base_mesh
	table_base.material_override = mat_plum
	table_base.position.y = -0.16
	parent.add_child(table_base)

	var trim_outer := MeshInstance3D.new()
	trim_outer.name = "WarmGoldOuterEdge"
	var trim_outer_mesh := TorusMesh.new()
	trim_outer_mesh.inner_radius = 2.78
	trim_outer_mesh.outer_radius = 2.88
	trim_outer_mesh.ring_segments = 96
	trim_outer.mesh = trim_outer_mesh
	trim_outer.material_override = mat_gold
	trim_outer.position.y = 0.17
	parent.add_child(trim_outer)

	var trim_inner := MeshInstance3D.new()
	trim_inner.name = "GoldMeldZoneRing"
	var trim_inner_mesh := TorusMesh.new()
	trim_inner_mesh.inner_radius = 2.12
	trim_inner_mesh.outer_radius = 2.16
	trim_inner_mesh.ring_segments = 96
	trim_inner.mesh = trim_inner_mesh
	trim_inner.material_override = mat_gold
	trim_inner.position.y = 0.18
	parent.add_child(trim_inner)

	var trim_mid := MeshInstance3D.new()
	trim_mid.name = "GoldCenterRing"
	var trim_mid_mesh := TorusMesh.new()
	trim_mid_mesh.inner_radius = 0.92
	trim_mid_mesh.outer_radius = 0.96
	trim_mid_mesh.ring_segments = 64
	trim_mid.mesh = trim_mid_mesh
	trim_mid.material_override = mat_gold
	trim_mid.position.y = 0.185
	parent.add_child(trim_mid)

	for index in range(4):
		var angle: float = TAU * float(index) / 4.0 + PI / 4.0
		var leg := MeshInstance3D.new()
		leg.name = "RoundedSturdyTableLeg_%s" % index
		var leg_mesh := CylinderMesh.new()
		leg_mesh.top_radius = 0.18
		leg_mesh.bottom_radius = 0.22
		leg_mesh.height = 0.86
		leg_mesh.radial_segments = 18
		leg.mesh = leg_mesh
		leg.material_override = mat_plum
		leg.position = Vector3(sin(angle) * 2.24, -0.56, cos(angle) * 2.24)
		parent.add_child(leg)

		var foot := MeshInstance3D.new()
		var foot_mesh := CylinderMesh.new()
		foot_mesh.top_radius = 0.22
		foot_mesh.bottom_radius = 0.26
		foot_mesh.height = 0.08
		foot_mesh.radial_segments = 16
		foot.mesh = foot_mesh
		foot.material_override = mat_gold
		foot.position = leg.position + Vector3(0, -0.38, 0)
		parent.add_child(foot)

	_add_table_diamond(parent, Vector3(0, 0.205, 0), 0.38, mat_gold)
	_add_suit_motif(parent, "♠", Vector3(0.0, 0.218, 0.0), 34, Color("#5e3a66"))
	_add_table_zone_pad(parent, Vector3(-0.58, 0.196, -0.16), Vector3(0.72, 0.008, 0.92), mat_soft_plum)
	_add_table_zone_pad(parent, Vector3(0.62, 0.198, -0.16), Vector3(0.72, 0.008, 0.92), mat_cream)
	_add_table_label(parent, "DRAW", Vector3(-0.58, 0.215, -0.66))
	_add_table_label(parent, "TAKE", Vector3(0.62, 0.215, -0.66))
	for index in range(4):
		var seat_angle: float = _seat_angle(index, 4)
		var marker_position := Vector3(sin(seat_angle) * 2.34, 0.205, cos(seat_angle) * 2.34)
		var meld_position := Vector3(sin(seat_angle) * 1.58, 0.198, cos(seat_angle) * 1.58)
		_add_table_zone_pad(parent, meld_position, Vector3(0.9, 0.006, 0.44), [mat_pastel_pink, mat_pastel_blue, mat_pastel_green, mat_pastel_yellow][index % 4])
		_add_table_diamond(parent, marker_position, 0.22, mat_gold)
		_add_table_zone_arc(parent, marker_position, index)
		_add_suit_motif(parent, ["♥", "♦", "♣", "♠"][index], Vector3(sin(seat_angle) * 1.08, 0.214, cos(seat_angle) * 1.08), 20, Color("#6b4772"))
		_add_edge_plaque(parent, seat_angle, ["♥", "♦", "♣", "♠"][index])

	turn_indicator = MeshInstance3D.new()
	turn_indicator.name = "GoldTurnIndicatorRing"
	var ring: TorusMesh = TorusMesh.new()
	ring.inner_radius = 2.98
	ring.outer_radius = 3.06
	ring.ring_segments = 64
	turn_indicator.mesh = ring
	turn_indicator.material_override = mat_gold
	turn_indicator.position.y = 0.2
	parent.add_child(turn_indicator)

	_add_deck_box(parent, Vector3(-0.58, 0.23, -0.16))
	_add_table_label(parent, "TEAM A", Vector3(-1.38, 0.215, -1.28))
	_add_table_label(parent, "TEAM B", Vector3(0.55, 0.215, -1.28))

func _build_player_primitive(parent: Node3D, _color: Color, hidden_local_player: bool, variant_index: int) -> void:
	if hidden_local_player:
		return
	var visible_variant_index: int = variant_index - 1 if variant_index > 0 else variant_index
	var profile: Dictionary = _character_profile(visible_variant_index)
	var scene: PackedScene = profile["scene"]
	var character := scene.instantiate() as Node3D
	character.name = "PinakiCharacter_%s" % String(profile["name"])
	parent.add_child(character)
	character.add_to_group("pinaki_characters")
	character.set_meta("character_kind", String(profile["name"]))
	character.set_meta("base_position", character.position)
	character.set_meta("base_rotation", character.rotation_degrees)
	if bool(profile.get("uses_character_controller", false)):
		_build_character_chair(character)
		if character.has_method("setup_from_profile"):
			character.call("setup_from_profile", _character_profile_resource(profile))
		if character.has_method("play_animation"):
			character.call("play_animation", "seated_idle")
		return
	_clear_children(character)
	_build_character_chair(character)
	_build_character_rig(character, profile)
	_apply_character_pose(character, "seated_idle", 0.0)

func _character_profile(variant_index: int) -> Dictionary:
	var profiles: Array[Dictionary] = [
		{
			"name": "Pinaki",
			"display_name": "Pinaki",
			"character_id": "pinaki",
			"scene": PINAKI_CHARACTER_SCENE,
			"uses_character_controller": true,
			"body_color": Color("#9874dc"),
			"secondary_body_color": Color("#b79bea"),
			"accent_color": Color("#ffc857"),
			"cheek_color": Color("#ffb6c9"),
			"eye_color": Color("#24122b"),
			"card_color": Color("#432448"),
			"card_accent_color": Color("#ffc857"),
			"personality_type": "playful",
			"idle_animation_style": "bouncy",
			"reaction_style": "sparkly",
			"win_animation_style": "wing_cheer",
			"lose_animation_style": "soft_droop",
		},
		{
			"name": "Lila",
			"display_name": "Lila",
			"character_id": "lila",
			"scene": LILA_CHARACTER_SCENE,
			"uses_character_controller": true,
			"body_color": Color("#f4e1ed"),
			"secondary_body_color": Color("#d1b3e6"),
			"accent_color": Color("#a88bc7"),
			"cheek_color": Color("#ffc7d5"),
			"eye_color": Color("#2b1830"),
			"card_color": Color("#432448"),
			"card_accent_color": Color("#ffc857"),
			"personality_type": "supportive",
			"idle_animation_style": "gentle",
			"reaction_style": "soft_cheer",
			"win_animation_style": "happy_bounce",
			"lose_animation_style": "small_sigh",
		},
		{
			"name": "Bruno",
			"display_name": "Bruno",
			"character_id": "bruno",
			"scene": BRUNO_CHARACTER_SCENE,
			"uses_character_controller": true,
			"body_color": Color("#d09a6b"),
			"secondary_body_color": Color("#5f3a31"),
			"accent_color": Color("#b084cc"),
			"cheek_color": Color("#e0b6a1"),
			"eye_color": Color("#2b1830"),
			"card_color": Color("#432448"),
			"card_accent_color": Color("#ffc857"),
			"personality_type": "confident",
			"idle_animation_style": "steady",
			"reaction_style": "proud_nod",
			"win_animation_style": "victory_card",
			"lose_animation_style": "grumpy_sigh",
		},
		{
			"name": "Ollie",
			"display_name": "Ollie",
			"character_id": "ollie",
			"scene": OLLIE_CHARACTER_SCENE,
			"uses_character_controller": true,
			"body_color": Color("#8fc77a"),
			"secondary_body_color": Color("#d7e8a0"),
			"accent_color": Color("#ffc857"),
			"cheek_color": Color("#f8c6d5"),
			"eye_color": Color("#2b1830"),
			"card_color": Color("#432448"),
			"card_accent_color": Color("#ffc857"),
			"personality_type": "smart",
			"idle_animation_style": "observant",
			"reaction_style": "glasses_wiggle",
			"win_animation_style": "pleased_bounce",
			"lose_animation_style": "thoughtful_slump",
		},
		{
			"name": "Misty",
			"display_name": "Misty",
			"character_id": "misty",
			"scene": MISTY_CHARACTER_SCENE,
			"uses_character_controller": true,
			"body_color": Color("#4a4054"),
			"secondary_body_color": Color("#78559a"),
			"accent_color": Color("#ffc857"),
			"cheek_color": Color("#a66a78"),
			"eye_color": Color("#ffc857"),
			"card_color": Color("#432448"),
			"card_accent_color": Color("#ffc857"),
			"personality_type": "calm",
			"idle_animation_style": "quiet",
			"reaction_style": "slow_blink",
			"win_animation_style": "tiny_smile",
			"lose_animation_style": "sleepy_sigh",
		},
	]
	return profiles[variant_index % profiles.size()]

func _character_profile_resource(profile: Dictionary) -> Resource:
	var resource: Resource = CHARACTER_PROFILE_SCRIPT.new()
	resource.set("display_name", String(profile.get("display_name", profile.get("name", "Pinaki"))))
	resource.set("character_id", String(profile.get("character_id", "pinaki")))
	resource.set("body_color", profile.get("body_color", Color("#8f69d9")))
	resource.set("secondary_body_color", profile.get("secondary_body_color", Color("#b79bea")))
	resource.set("accent_color", profile.get("accent_color", Color("#ffc857")))
	resource.set("cheek_color", profile.get("cheek_color", Color("#ffb6c9")))
	resource.set("eye_color", profile.get("eye_color", Color("#24122b")))
	resource.set("card_color", profile.get("card_color", Color("#432448")))
	resource.set("card_accent_color", profile.get("card_accent_color", Color("#ffc857")))
	resource.set("personality_type", String(profile.get("personality_type", "playful")))
	resource.set("idle_animation_style", String(profile.get("idle_animation_style", "bouncy")))
	resource.set("reaction_style", String(profile.get("reaction_style", "sparkly")))
	resource.set("win_animation_style", String(profile.get("win_animation_style", "wing_cheer")))
	resource.set("lose_animation_style", String(profile.get("lose_animation_style", "soft_droop")))
	return resource

func _build_character_chair(parent: Node3D) -> void:
	var chair_material: StandardMaterial3D = _material(Color("#6b4772"), Color.BLACK, 0.0)
	var back := MeshInstance3D.new()
	back.name = "RoundedChairBack"
	var back_mesh := BoxMesh.new()
	back_mesh.size = Vector3(0.8, 0.78, 0.14)
	back.mesh = back_mesh
	back.material_override = chair_material
	back.position = Vector3(0.0, 0.55, 0.34)
	parent.add_child(back)
	var seat := MeshInstance3D.new()
	seat.name = "RoundedChairSeat"
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(0.86, 0.14, 0.72)
	seat.mesh = seat_mesh
	seat.material_override = chair_material
	seat.position = Vector3(0.0, 0.17, 0.05)
	parent.add_child(seat)
	for side in [-1, 1]:
		var chair_leg := MeshInstance3D.new()
		chair_leg.name = "ChairLeg_%s" % side
		var chair_leg_mesh := CylinderMesh.new()
		chair_leg_mesh.top_radius = 0.045
		chair_leg_mesh.bottom_radius = 0.06
		chair_leg_mesh.height = 0.38
		chair_leg_mesh.radial_segments = 10
		chair_leg.mesh = chair_leg_mesh
		chair_leg.material_override = mat_wood
		chair_leg.position = Vector3(0.32 * float(side), -0.06, 0.05)
		parent.add_child(chair_leg)

func _build_character_rig(parent: Node3D, profile: Dictionary) -> void:
	var body_material: StandardMaterial3D = _material(profile["color"], Color.BLACK, 0.0)
	var face_material: StandardMaterial3D = _material(Color("#2b1830"), Color.BLACK, 0.0)
	var rig := Node3D.new()
	rig.name = "ReusableSeatedRig"
	parent.add_child(rig)

	var torso := MeshInstance3D.new()
	torso.name = "Torso"
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.18
	torso_mesh.height = float(profile["body_height"])
	torso.mesh = torso_mesh
	torso.material_override = body_material
	torso.position = Vector3(0.0, 0.58, -0.03)
	torso.scale = profile["body_scale"]
	rig.add_child(torso)

	var head := MeshInstance3D.new()
	head.name = "Head"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.34
	head_mesh.height = 0.68
	head_mesh.radial_segments = 18
	head_mesh.rings = 9
	head.mesh = head_mesh
	head.material_override = body_material
	head.position = Vector3(0.0, 1.14, -0.05)
	head.scale = profile["head_scale"]
	rig.add_child(head)

	for side in [-1, 1]:
		var x: float = 0.095 * float(side)
		var eye := MeshInstance3D.new()
		eye.name = "LeftEye" if side < 0 else "RightEye"
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.026
		eye_mesh.height = 0.052
		eye_mesh.radial_segments = 8
		eye_mesh.rings = 4
		eye.mesh = eye_mesh
		eye.material_override = face_material
		eye.position = Vector3(x, 1.16, -0.388)
		rig.add_child(eye)

	var mouth := MeshInstance3D.new()
	mouth.name = "Mouth"
	var mouth_mesh := BoxMesh.new()
	mouth_mesh.size = Vector3(0.07, 0.01, 0.012)
	mouth.mesh = mouth_mesh
	mouth.material_override = face_material
	mouth.position = Vector3(0.0, 1.065, -0.392)
	rig.add_child(mouth)

	_add_character_limbs(rig, body_material, float(profile["arm_length"]))
	_add_character_accessory(rig, String(profile["name"]), body_material)
	_add_held_card_fan(rig, String(profile["name"]))

func _add_character_limbs(parent: Node3D, body_material: Material, arm_length: float) -> void:
	for side in [-1, 1]:
		var upper_arm := MeshInstance3D.new()
		upper_arm.name = "LeftArm" if side < 0 else "RightArm"
		var arm_mesh := CylinderMesh.new()
		arm_mesh.top_radius = 0.045
		arm_mesh.bottom_radius = 0.052
		arm_mesh.height = arm_length
		arm_mesh.radial_segments = 10
		upper_arm.mesh = arm_mesh
		upper_arm.material_override = body_material
		upper_arm.position = Vector3(0.24 * float(side), 0.61, -0.14)
		upper_arm.rotation_degrees = Vector3(68, 0, 20 * float(side))
		parent.add_child(upper_arm)

		var forearm := MeshInstance3D.new()
		forearm.name = "LeftForearm" if side < 0 else "RightForearm"
		var forearm_mesh := CylinderMesh.new()
		forearm_mesh.top_radius = 0.04
		forearm_mesh.bottom_radius = 0.047
		forearm_mesh.height = arm_length * 0.72
		forearm_mesh.radial_segments = 10
		forearm.mesh = forearm_mesh
		forearm.material_override = body_material
		forearm.position = Vector3(0.32 * float(side), 0.42, -0.32)
		forearm.rotation_degrees = Vector3(78, 0, -12 * float(side))
		parent.add_child(forearm)

		var hand := MeshInstance3D.new()
		hand.name = "LeftHand" if side < 0 else "RightHand"
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.075
		hand_mesh.height = 0.15
		hand_mesh.radial_segments = 10
		hand_mesh.rings = 5
		hand.mesh = hand_mesh
		hand.material_override = body_material
		hand.position = Vector3(0.36 * float(side), 0.31, -0.49)
		hand.scale = Vector3(1.1, 0.86, 0.9)
		parent.add_child(hand)

		var leg := MeshInstance3D.new()
		leg.name = "LeftLeg" if side < 0 else "RightLeg"
		var leg_mesh := CylinderMesh.new()
		leg_mesh.top_radius = 0.065
		leg_mesh.bottom_radius = 0.075
		leg_mesh.height = 0.46
		leg_mesh.radial_segments = 10
		leg.mesh = leg_mesh
		leg.material_override = body_material
		leg.position = Vector3(0.13 * float(side), 0.11, -0.16)
		leg.rotation_degrees = Vector3(78, 0, 7 * float(side))
		parent.add_child(leg)

func _add_character_accessory(parent: Node3D, character_name: String, body_material: Material) -> void:
	if character_name == "Mira":
		var star := Label3D.new()
		star.name = "MiraStarAccessory"
		star.text = "✦"
		star.font_size = 32
		star.outline_size = 1
		star.modulate = Color("#ffc857")
		star.position = Vector3(0.21, 1.48, -0.11)
		star.rotation_degrees = Vector3(0, 180, 0)
		parent.add_child(star)
	elif character_name == "Piko":
		var leaf := MeshInstance3D.new()
		leaf.name = "PikoLeafHair"
		var mesh := CapsuleMesh.new()
		mesh.radius = 0.04
		mesh.height = 0.2
		leaf.mesh = mesh
		leaf.material_override = body_material
		leaf.position = Vector3(0.0, 1.5, -0.04)
		leaf.rotation_degrees = Vector3(34, 0, 22)
		parent.add_child(leaf)
	elif character_name == "Soli":
		for side in [-1, 1]:
			var bow := MeshInstance3D.new()
			bow.name = "SoliBowTie"
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.1, 0.07, 0.03)
			bow.mesh = mesh
			bow.material_override = mat_plum
			bow.position = Vector3(0.055 * float(side), 0.9, -0.24)
			bow.rotation_degrees = Vector3(0, 0, 35 * float(side))
			parent.add_child(bow)

func _add_held_card_fan(parent: Node3D, character_name: String) -> void:
	var count: int = 5 if character_name != "Piko" else 4
	for index in range(count):
		var card := MeshInstance3D.new()
		card.name = "HeldCardBack"
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.14, 0.006, 0.2)
		card.mesh = mesh
		card.material_override = mat_card_back
		card.position = Vector3(-0.16 + float(index) * 0.08, 0.39, -0.55)
		card.rotation_degrees = Vector3(-72, 0, -12 + float(index) * 6.0)
		parent.add_child(card)

func _character_node_for_seat(seat_index: int) -> Node3D:
	if seat_index < 0 or seat_index >= seat_root.get_child_count():
		return null
	var seat_node := seat_root.get_child(seat_index) as Node3D
	if seat_node == null:
		return null
	for child in seat_node.get_children():
		if child is Node3D and String(child.name).begins_with("PinakiCharacter_"):
			return child as Node3D
	return null

func _play_character_animation(seat_index: int, animation_name: String) -> void:
	var character: Node3D = _character_node_for_seat(seat_index)
	if character == null:
		return
	if character.has_method("play_animation"):
		character.call("play_animation", animation_name)
	else:
		_apply_character_pose(character, animation_name, 0.14)
	var hold_time: float = 0.28
	if animation_name == "victory" or animation_name == "defeat":
		hold_time = 1.1
	elif animation_name == "react_pinaki":
		hold_time = 0.58
	var character_ref: WeakRef = weakref(character)
	get_tree().create_timer(hold_time).timeout.connect(func() -> void:
		var live_character: Node3D = character_ref.get_ref() as Node3D
		if live_character != null:
			if live_character.has_method("play_animation"):
				live_character.call("play_animation", "seated_idle")
			else:
				_apply_character_pose(live_character, "seated_idle", 0.18)
	)

func _apply_character_pose(character: Node3D, pose_name: String, duration: float) -> void:
	var rig: Node3D = character.get_node_or_null("ReusableSeatedRig") as Node3D
	if rig == null:
		return
	var kind: String = String(character.get_meta("character_kind", "Mira"))
	var torso: Node3D = rig.get_node_or_null("Torso") as Node3D
	var head: Node3D = rig.get_node_or_null("Head") as Node3D
	var left_arm: Node3D = rig.get_node_or_null("LeftArm") as Node3D
	var right_arm: Node3D = rig.get_node_or_null("RightArm") as Node3D
	var left_forearm: Node3D = rig.get_node_or_null("LeftForearm") as Node3D
	var right_forearm: Node3D = rig.get_node_or_null("RightForearm") as Node3D
	var left_hand: Node3D = rig.get_node_or_null("LeftHand") as Node3D
	var right_hand: Node3D = rig.get_node_or_null("RightHand") as Node3D
	var mouth: Node3D = rig.get_node_or_null("Mouth") as Node3D

	var torso_rot: Vector3 = _idle_torso_rotation(kind)
	var head_rot: Vector3 = Vector3.ZERO
	var left_arm_rot: Vector3 = Vector3(68, 0, -20)
	var right_arm_rot: Vector3 = Vector3(68, 0, 20)
	var left_forearm_rot: Vector3 = Vector3(78, 0, 12)
	var right_forearm_rot: Vector3 = Vector3(78, 0, -12)
	var left_hand_pos: Vector3 = Vector3(-0.36, 0.31, -0.49)
	var right_hand_pos: Vector3 = Vector3(0.36, 0.31, -0.49)
	var mouth_scale: Vector3 = Vector3.ONE

	match pose_name:
		"look_at_cards":
			head_rot = Vector3(-13, 0, 0)
			torso_rot.x -= 4.0
		"draw_from_deck":
			head_rot = Vector3(-8, 6, 0)
			right_arm_rot = Vector3(88, 0, 38)
			right_forearm_rot = Vector3(92, 0, -28)
			right_hand_pos = Vector3(0.22, 0.36, -0.72)
		"take_discard":
			head_rot = Vector3(-8, -6, 0)
			left_arm_rot = Vector3(88, 0, -38)
			left_forearm_rot = Vector3(92, 0, 28)
			left_hand_pos = Vector3(-0.2, 0.36, -0.72)
		"discard":
			right_arm_rot = Vector3(54, 0, 54)
			right_forearm_rot = Vector3(66, 0, -44)
			right_hand_pos = Vector3(0.48, 0.5, -0.68)
		"open_meld":
			torso_rot.x -= 8.0
			head_rot = Vector3(-10, 0, 0)
			left_hand_pos = Vector3(-0.28, 0.3, -0.72)
			right_hand_pos = Vector3(0.28, 0.3, -0.72)
		"extend_meld":
			torso_rot.x -= 5.0
			right_arm_rot = Vector3(82, 0, 48)
			right_hand_pos = Vector3(0.42, 0.34, -0.72)
		"react_pinaki":
			head_rot = Vector3(-5, 0, 0)
			left_arm_rot = Vector3(34, 0, -42)
			right_arm_rot = Vector3(34, 0, 42)
			left_hand_pos = Vector3(-0.34, 0.66, -0.38)
			right_hand_pos = Vector3(0.34, 0.66, -0.38)
			mouth_scale = Vector3(1.2, 1.2, 1.0)
		"victory":
			torso_rot.x -= 2.0
			left_arm_rot = Vector3(16, 0, -35)
			right_arm_rot = Vector3(16, 0, 35)
			left_hand_pos = Vector3(-0.3, 0.86, -0.25)
			right_hand_pos = Vector3(0.3, 0.86, -0.25)
			mouth_scale = Vector3(1.35, 1.2, 1.0)
		"defeat":
			torso_rot.x += 14.0
			head_rot = Vector3(18, 0, 0)
			left_arm_rot = Vector3(86, 0, -8)
			right_arm_rot = Vector3(86, 0, 8)
			left_hand_pos = Vector3(-0.2, 0.22, -0.35)
			right_hand_pos = Vector3(0.2, 0.22, -0.35)
			mouth_scale = Vector3(0.65, 0.7, 1.0)
		"thinking":
			head_rot = Vector3(-4, 0, 8)
			right_hand_pos = Vector3(0.18, 0.82, -0.36)
			right_arm_rot = Vector3(30, 0, 28)

	if duration <= 0.0:
		_set_pose_node(torso, torso_rot, torso.position if torso != null else Vector3.ZERO, torso.scale if torso != null else Vector3.ONE, false)
		_set_pose_node(head, head_rot, head.position if head != null else Vector3.ZERO, head.scale if head != null else Vector3.ONE, false)
		_set_pose_node(left_arm, left_arm_rot, left_arm.position if left_arm != null else Vector3.ZERO, left_arm.scale if left_arm != null else Vector3.ONE, false)
		_set_pose_node(right_arm, right_arm_rot, right_arm.position if right_arm != null else Vector3.ZERO, right_arm.scale if right_arm != null else Vector3.ONE, false)
		_set_pose_node(left_forearm, left_forearm_rot, left_forearm.position if left_forearm != null else Vector3.ZERO, left_forearm.scale if left_forearm != null else Vector3.ONE, false)
		_set_pose_node(right_forearm, right_forearm_rot, right_forearm.position if right_forearm != null else Vector3.ZERO, right_forearm.scale if right_forearm != null else Vector3.ONE, false)
		_set_pose_node(left_hand, left_hand.rotation_degrees if left_hand != null else Vector3.ZERO, left_hand_pos, Vector3(1.1, 0.86, 0.9), true)
		_set_pose_node(right_hand, right_hand.rotation_degrees if right_hand != null else Vector3.ZERO, right_hand_pos, Vector3(1.1, 0.86, 0.9), true)
		_set_pose_node(mouth, mouth.rotation_degrees if mouth != null else Vector3.ZERO, mouth.position if mouth != null else Vector3.ZERO, mouth_scale, false)
		return

	var tween: Tween = create_tween().set_parallel(true)
	_tween_pose_node(tween, torso, torso_rot, torso.position if torso != null else Vector3.ZERO, torso.scale if torso != null else Vector3.ONE, duration)
	_tween_pose_node(tween, head, head_rot, head.position if head != null else Vector3.ZERO, head.scale if head != null else Vector3.ONE, duration)
	_tween_pose_node(tween, left_arm, left_arm_rot, left_arm.position if left_arm != null else Vector3.ZERO, left_arm.scale if left_arm != null else Vector3.ONE, duration)
	_tween_pose_node(tween, right_arm, right_arm_rot, right_arm.position if right_arm != null else Vector3.ZERO, right_arm.scale if right_arm != null else Vector3.ONE, duration)
	_tween_pose_node(tween, left_forearm, left_forearm_rot, left_forearm.position if left_forearm != null else Vector3.ZERO, left_forearm.scale if left_forearm != null else Vector3.ONE, duration)
	_tween_pose_node(tween, right_forearm, right_forearm_rot, right_forearm.position if right_forearm != null else Vector3.ZERO, right_forearm.scale if right_forearm != null else Vector3.ONE, duration)
	_tween_pose_node(tween, left_hand, left_hand.rotation_degrees if left_hand != null else Vector3.ZERO, left_hand_pos, Vector3(1.1, 0.86, 0.9), duration)
	_tween_pose_node(tween, right_hand, right_hand.rotation_degrees if right_hand != null else Vector3.ZERO, right_hand_pos, Vector3(1.1, 0.86, 0.9), duration)
	_tween_pose_node(tween, mouth, mouth.rotation_degrees if mouth != null else Vector3.ZERO, mouth.position if mouth != null else Vector3.ZERO, mouth_scale, duration)

func _idle_torso_rotation(character_name: String) -> Vector3:
	match character_name:
		"Lumo":
			return Vector3(-6, 0, 0)
		"Piko":
			return Vector3(-10, 0, 0)
		"Soli":
			return Vector3(3, 0, 0)
	return Vector3(-2, 0, 0)

func _set_pose_node(node: Node3D, target_rotation: Vector3, target_position: Vector3, target_scale: Vector3, include_position: bool) -> void:
	if node == null:
		return
	node.rotation_degrees = target_rotation
	if include_position:
		node.position = target_position
	node.scale = target_scale

func _tween_pose_node(tween: Tween, node: Node3D, target_rotation: Vector3, target_position: Vector3, target_scale: Vector3, duration: float) -> void:
	if node == null:
		return
	tween.tween_property(node, "rotation_degrees", target_rotation, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "position", target_position, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", target_scale, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _build_pinaki_effect(parent: Node3D, origin: Vector3) -> void:
	var glow: OmniLight3D = OmniLight3D.new()
	glow.light_color = Color("#d9c6ea")
	glow.light_energy = 1.45
	glow.omni_range = 2.4
	glow.shadow_enabled = false
	glow.position = origin
	parent.add_child(glow)
	var text: Label3D = Label3D.new()
	text.text = "PİNAKİ"
	text.font_size = 86
	text.outline_size = 7
	text.outline_modulate = Color("#5e3a66")
	text.modulate = Color("#f6d982")
	text.position = Vector3(0, 1.42, -2.0)
	text.rotation_degrees = Vector3(-14, 180, 0)
	text.scale = Vector3(0.82, 0.82, 0.82)
	parent.add_child(text)
	var headline_tween: Tween = create_tween().set_parallel(true)
	headline_tween.tween_property(text, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	headline_tween.tween_property(text, "modulate:a", 0.0, 0.52).set_delay(0.68)
	headline_tween.tween_property(glow, "light_energy", 0.0, 0.84).set_delay(0.28)
	for index in range(14):
		var sparkle: MeshInstance3D = MeshInstance3D.new()
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = rng.randf_range(0.018, 0.028)
		mesh.height = mesh.radius * 2.0
		sparkle.mesh = mesh
		sparkle.material_override = mat_gold if index % 3 != 0 else mat_glow_cream
		sparkle.position = origin + Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(0.0, 0.55), rng.randf_range(-0.2, 0.22))
		parent.add_child(sparkle)
		var tween: Tween = create_tween().set_parallel(true)
		tween.tween_property(sparkle, "position", sparkle.position + Vector3(rng.randf_range(-0.24, 0.24), rng.randf_range(0.14, 0.38), rng.randf_range(-0.14, 0.14)), 0.74).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(sparkle, "scale", Vector3.ZERO, 0.74).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

func _add_table_label(parent: Node3D, text: String, label_position: Vector3) -> void:
	var marker := MeshInstance3D.new()
	var marker_mesh := BoxMesh.new()
	marker_mesh.size = Vector3(0.42, 0.006, 0.04)
	marker.mesh = marker_mesh
	marker.position = label_position
	marker.material_override = mat_gold if text == "DRAW" or text == "DISCARD" or text == "TAKE" else mat_lilac
	parent.add_child(marker)

	var label := Label3D.new()
	label.text = text
	label.font_size = 18
	label.outline_size = 2
	label.modulate = Color("#4a274f")
	label.position = label_position + Vector3(0.0, 0.018, 0.055)
	label.rotation_degrees = Vector3(-90, 0, 0)
	parent.add_child(label)

func _add_table_zone_pad(parent: Node3D, pad_position: Vector3, pad_size: Vector3, material: Material) -> void:
	var pad := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = pad_size
	pad.mesh = mesh
	pad.material_override = material
	pad.position = pad_position
	parent.add_child(pad)

func _add_table_diamond(parent: Node3D, diamond_position: Vector3, size: float, material: Material) -> void:
	var diamond := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size, 0.007, size)
	diamond.mesh = mesh
	diamond.material_override = material
	diamond.position = diamond_position
	diamond.rotation_degrees = Vector3(0, 45, 0)
	parent.add_child(diamond)

	var inner := MeshInstance3D.new()
	var inner_mesh := BoxMesh.new()
	inner_mesh.size = Vector3(size * 0.55, 0.008, size * 0.55)
	inner.mesh = inner_mesh
	inner.material_override = mat_table
	inner.position = diamond_position + Vector3(0, 0.004, 0)
	inner.rotation_degrees = Vector3(0, 45, 0)
	parent.add_child(inner)

func _add_suit_motif(parent: Node3D, symbol: String, motif_position: Vector3, font_size: int, color: Color) -> void:
	var label := Label3D.new()
	label.text = symbol
	label.font_size = font_size
	label.outline_size = 1
	label.modulate = color
	label.position = motif_position
	label.rotation_degrees = Vector3(-90, 0, 0)
	parent.add_child(label)

func _add_table_zone_arc(parent: Node3D, marker_position: Vector3, index: int) -> void:
	var marker := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.42, 0.006, 0.035)
	marker.mesh = mesh
	marker.material_override = [mat_pastel_pink, mat_pastel_blue, mat_pastel_green, mat_pastel_yellow][index % 4]
	marker.position = marker_position
	marker.rotation.y = atan2(marker_position.x, marker_position.z)
	parent.add_child(marker)

func _add_edge_plaque(parent: Node3D, seat_angle: float, symbol: String) -> void:
	var plaque_position := Vector3(sin(seat_angle) * 2.86, -0.03, cos(seat_angle) * 2.86)
	var plaque := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.38, 0.16, 0.08)
	plaque.mesh = mesh
	plaque.material_override = mat_gold
	plaque.position = plaque_position
	plaque.rotation.y = seat_angle
	parent.add_child(plaque)

	var label := Label3D.new()
	label.text = symbol
	label.font_size = 24
	label.outline_size = 1
	label.modulate = Color("#5e3a66")
	label.position = plaque_position + Vector3(0, 0.02, -0.055)
	label.rotation_degrees = Vector3(0, rad_to_deg(seat_angle) + 180.0, 0)
	parent.add_child(label)

func _add_deck_box(parent: Node3D, box_position: Vector3) -> void:
	var box := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.58, 0.12, 0.78)
	box.mesh = mesh
	box.material_override = mat_card_back
	box.position = box_position + Vector3(0, -0.055, 0)
	parent.add_child(box)

	_add_table_diamond(parent, box_position + Vector3(0, 0.012, 0), 0.18, mat_gold)

func _make_materials() -> void:
	mat_table = _material(Color("#b79ad6"), Color("#cdb4db"), 0.015)
	mat_plum = _material(Color("#5e3a66"), Color.BLACK, 0.0)
	mat_cream = _material(Color("#fff4e6"), Color.BLACK, 0.0)
	mat_gold = _material(Color("#f2c268"), Color("#f2c268"), 0.12)
	mat_lilac = _material(Color("#e6d6f2"), Color.BLACK, 0.0)
	mat_debug = _material(Color("#6d3f82"), Color("#d7b55d"), 0.18)
	mat_wall = _material(Color("#cdb4db"), Color.BLACK, 0.0)
	mat_dusty_purple = _material(Color("#879ad6"), Color.BLACK, 0.0)
	mat_pastel_green = _material(Color("#c9e7c5"), Color.BLACK, 0.0)
	mat_pastel_yellow = _material(Color("#ffe7a3"), Color.BLACK, 0.0)
	mat_pastel_blue = _material(Color("#bfd8f7"), Color.BLACK, 0.0)
	mat_pastel_pink = _material(Color("#f7c6d7"), Color.BLACK, 0.0)
	mat_hand_skin = _material(Color("#f3c7a9"), Color.BLACK, 0.0)
	mat_wood = _material(Color("#9f6b46"), Color.BLACK, 0.0)
	mat_sage = _material(Color("#9fcf95"), Color.BLACK, 0.0)
	mat_glow_cream = _material(Color("#fff4e6"), Color("#f2c268"), 0.18)
	mat_card_back = _material(Color("#4a274f"), Color("#f2c268"), 0.025)
	mat_soft_plum = _material(Color("#7b5686"), Color.BLACK, 0.0)

func _build_camera_debug_marker() -> void:
	var marker: MeshInstance3D = MeshInstance3D.new()
	marker.name = "LocalPlayerCameraAnchor"
	marker.visible = false
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = 0.055
	marker.mesh = mesh
	marker.material_override = mat_debug
	marker.position = camera.position + Vector3(0.0, -0.2, 0.24)
	add_child(marker)

	var label: Label3D = Label3D.new()
	label.name = "LocalPlayerCameraAnchorLabel"
	label.text = "LocalPlayerCameraAnchor"
	label.font_size = 10
	label.pixel_size = 0.003
	label.modulate = Color("#4a274f")
	label.position = marker.position + Vector3(0.0, 0.14, 0.0)
	label.rotation_degrees = Vector3(-18, 180, 0)
	label.visible = false
	add_child(label)

func _material(color: Color, emission: Color, emission_energy: float) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.0
	material.roughness = 0.96
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material

func _seat_angle(seat: int, player_count: int) -> float:
	if player_count == 2:
		return PI if seat == 0 else 0.0
	if player_count == 3:
		return PI + TAU * float(seat) / 3.0
	return PI + TAU * float(seat) / 4.0

func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		child.queue_free()

func _clear_control_children(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _update_status() -> void:
	if status_label == null:
		return
	var active_player: String = players[turn.current_player_index].display_name if not players.is_empty() else "Player"
	var p1_count: int = players[0].card_count() if players.size() > 0 else 0
	var p2_count: int = players[1].card_count() if players.size() > 1 else 0
	var p3_count: int = players[2].card_count() if players.size() > 2 else 0
	var p4_count: int = players[3].card_count() if players.size() > 3 else 0
	status_label.text = "Round 1 / 11  •  %s\nTurn: %s\nDeck %s  •  Discard %s" % [
		turn.phase_label(),
		active_player,
		deck.size(),
		discard_pile.size(),
	]
	if score_label != null:
		score_label.text = "You %s\nP2 %s  P3 %s  P4 %s" % [p1_count, p2_count, p3_count, p4_count]
	if discard_preview_label != null:
		var top_discard: String = CardData.label(discard_pile[discard_pile.size() - 1]) if not discard_pile.is_empty() else "--"
		discard_preview_label.text = "Discard: %s\n%s cards" % [top_discard, discard_pile.size()]
	_update_center_discard_card()
	_update_selected_count()
	_update_opponent_labels()
	_update_table_feedback_glow()
	_render_meld_board()
	_refresh_action_log()

func _set_hint(text: String) -> void:
	_update_status()
	if hint_label != null:
		hint_label.text = text

func _update_center_discard_card() -> void:
	if center_discard_stack == null:
		return
	if discard_pile.is_empty():
		center_discard_stack.visible = false
		return
	center_discard_stack.visible = true
	_clear_control_children(center_discard_stack)
	var can_take_now: bool = turn.can_take_discard() and turn.current_player_index == 0
	var shown_count: int = mini(discard_pile.size(), 3)
	var first_index: int = discard_pile.size() - shown_count
	for stack_index in range(shown_count):
		var discard_index: int = first_index + stack_index
		var card: Dictionary = discard_pile[discard_index]
		var button: Button = _mini_discard_stack_button(card, discard_index, can_take_now)
		button.position = Vector2(float(stack_index) * 7.0, float(shown_count - stack_index - 1) * 18.0)
		button.z_index = 20 + stack_index
		center_discard_stack.add_child(button)

func _mini_discard_stack_button(card: Dictionary, discard_index: int, can_take_now: bool) -> Button:
	var button := Button.new()
	button.text = ""
	button.custom_minimum_size = Vector2(50, 62)
	button.size = Vector2(50, 62)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_stylebox_override("normal", _card_button_style(can_take_now, CardData.is_pinaki(card)))
	button.add_theme_stylebox_override("hover", _card_button_style(true, CardData.is_pinaki(card)))
	button.add_theme_stylebox_override("pressed", _card_button_style(true, CardData.is_pinaki(card)))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 0)
	button.add_child(box)
	var rank := Label.new()
	rank.text = String(card.get("rank", "?"))
	rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rank.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rank.add_theme_font_size_override("font_size", 12)
	rank.add_theme_color_override("font_color", Color("#c84d5b") if CardData.is_red_suit(card) else Color("#4a274f"))
	rank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(rank)
	var icon = SUIT_ICON_SCRIPT.new()
	icon.custom_minimum_size = Vector2(18, 18)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	icon.setup(String(card.get("suit", "spades")), Color("#c84d5b") if CardData.is_red_suit(card) else Color("#4a274f"))
	box.add_child(icon)
	button.pressed.connect(Callable(self, "_take_center_discard_from_index").bind(discard_index))
	return button

func _take_center_discard_from_index(discard_index: int) -> void:
	if not turn.can_take_discard() or turn.current_player_index != 0:
		_show_discard_viewer()
		return
	selected_discard_viewer_index = clampi(discard_index, 0, discard_pile.size() - 1)
	pending_discard_index = selected_discard_viewer_index
	confirm_take_discard()
