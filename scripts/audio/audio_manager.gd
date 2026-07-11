extends Node
class_name AudioManager

const SETTINGS_PATH: String = "user://pinaki_audio.cfg"
const BUS_NAMES: Array[String] = ["Master", "Music", "Sound Effects", "UI", "Ambience", "Character Reactions"]
const SAMPLE_RATE: int = 22050
const MENU_MUSIC_PATH: String = "res://resources/audio/music/pinaki_menu.mp3"
const GAME_MUSIC_PATH: String = "res://resources/audio/music/rainy_night_card_game.mp3"

var master_volume: float = 1.0
var music_volume: float = 0.45
var sfx_volume: float = 1.0
var ui_volume: float = 0.8
var ambience_volume: float = 0.25
var reaction_volume: float = 0.7
var muted: bool = false

var ui_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var music_player_alt: AudioStreamPlayer
var active_music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var ambience_layers: Array[AudioStreamPlayer] = []
var ambience_event_pool: Array[AudioStreamPlayer] = []
var ambience_event_timer: Timer
var reaction_player: AudioStreamPlayer3D
var sfx_pool: Array[AudioStreamPlayer3D] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var last_variation: Dictionary = {}
var streams: Dictionary = {}
var current_music_key: String = ""

func _ready() -> void:
	rng.randomize()
	_ensure_buses()
	_build_players()
	_build_placeholder_streams()
	load_settings()
	muted = false
	_apply_volumes()
	_start_ambience()
	print("Pinaki audio ready: MP3 music, procedural ambience, and placeholder SFX assigned.")

func play_ui(action: String) -> void:
	var key: String = "ui_secondary"
	if action.contains("primary"):
		key = "ui_primary"
	elif action.contains("disabled"):
		key = "ui_disabled"
	elif action.contains("modal"):
		key = "ui_modal"
	elif action.contains("toggle") or action.contains("match_option"):
		key = "ui_secondary"
	_play_2d(key, ui_player, false)

func play_card(action: String, position: Vector3 = Vector3.ZERO) -> void:
	var key: String = "card_select"
	if action.contains("draw"):
		key = "card_draw"
	elif action.contains("discard"):
		key = "card_discard"
	elif action.contains("take"):
		key = "card_take"
	elif action.contains("sort") or action.contains("drop") or action.contains("reorder"):
		key = "card_reorder"
	elif action.contains("select"):
		key = "card_select"
	_play_spatial(key, position, "Sound Effects")

func play_gameplay(action: String, position: Vector3 = Vector3.ZERO) -> void:
	var key: String = "meld_open"
	if action.contains("extend"):
		key = "meld_extend"
	elif action.contains("pinaki"):
		key = "pinaki_draw"
	elif action.contains("meld"):
		key = "meld_open"
	_play_spatial(key, position, "Sound Effects")

func play_reaction(action: String, position: Vector3 = Vector3.ZERO) -> void:
	var key: String = "bot_reaction"
	if action.contains("victory"):
		key = "round_win"
	reaction_player.global_position = position
	_play_spatial_with_player(key, reaction_player)

func play_victory(local_player: bool) -> void:
	_play_2d("round_win" if local_player else "round_loss", ui_player, false)

func play_menu_music() -> void:
	_play_music("music_menu")

func play_game_music(_state: String = "normal") -> void:
	_play_music("music_game")

func stop_music() -> void:
	if music_player != null:
		music_player.stop()
	if music_player_alt != null:
		music_player_alt.stop()
	current_music_key = ""

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("audio", "ui_volume", ui_volume)
	config.set_value("audio", "ambience_volume", ambience_volume)
	config.set_value("audio", "reaction_volume", reaction_volume)
	config.set_value("audio", "muted", muted)
	config.save(SETTINGS_PATH)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	master_volume = float(config.get_value("audio", "master_volume", master_volume))
	music_volume = float(config.get_value("audio", "music_volume", music_volume))
	sfx_volume = float(config.get_value("audio", "sfx_volume", sfx_volume))
	ui_volume = float(config.get_value("audio", "ui_volume", ui_volume))
	ambience_volume = float(config.get_value("audio", "ambience_volume", ambience_volume))
	reaction_volume = float(config.get_value("audio", "reaction_volume", reaction_volume))
	muted = bool(config.get_value("audio", "muted", false))

func set_volume(kind: String, value: float) -> void:
	var clamped: float = clampf(value, 0.0, 1.0)
	match kind:
		"master":
			master_volume = clamped
		"music":
			music_volume = clamped
		"sfx":
			sfx_volume = clamped
		"ui":
			ui_volume = clamped
		"ambience":
			ambience_volume = clamped
		"reactions":
			reaction_volume = clamped
	_apply_volumes()
	save_settings()

func set_muted(value: bool) -> void:
	muted = value
	_apply_volumes()
	save_settings()

func debug_play(key: String) -> void:
	match key:
		"ui":
			play_ui("primary_button")
		"draw":
			play_card("draw_from_deck", Vector3.ZERO)
		"discard":
			play_card("discard_flick", Vector3.ZERO)
		"meld":
			play_gameplay("open_meld", Vector3.ZERO)
		"win":
			play_victory(true)
		"music":
			if music_player.playing:
				stop_music()
			else:
				play_menu_music()
		"ambience":
			_play_random_ambience_event()

func _ensure_buses() -> void:
	for bus_name in BUS_NAMES:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	for bus_name in BUS_NAMES:
		var index: int = AudioServer.get_bus_index(bus_name)
		if index == -1:
			continue
		AudioServer.set_bus_mute(index, false)
		AudioServer.set_bus_solo(index, false)
		if bus_name != "Master":
			AudioServer.set_bus_send(index, "Master")

func _build_players() -> void:
	ui_player = AudioStreamPlayer.new()
	ui_player.name = "UIAudio"
	ui_player.bus = "UI"
	add_child(ui_player)

	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicAudio"
	music_player.bus = "Music"
	add_child(music_player)
	music_player_alt = AudioStreamPlayer.new()
	music_player_alt.name = "MusicAudioAlt"
	music_player_alt.bus = "Music"
	add_child(music_player_alt)
	active_music_player = music_player

	for layer_name in ["RoomAir", "Ventilation", "WindowExterior"]:
		var ambience_layer := AudioStreamPlayer.new()
		ambience_layer.name = "Ambience%s" % layer_name
		ambience_layer.bus = "Ambience"
		add_child(ambience_layer)
		ambience_layers.append(ambience_layer)
	ambience_player = ambience_layers[0]

	for index in range(4):
		var ambience_event := AudioStreamPlayer.new()
		ambience_event.name = "AmbienceEvent_%s" % index
		ambience_event.bus = "Ambience"
		add_child(ambience_event)
		ambience_event_pool.append(ambience_event)

	ambience_event_timer = Timer.new()
	ambience_event_timer.name = "AmbienceEventTimer"
	ambience_event_timer.one_shot = true
	ambience_event_timer.timeout.connect(_on_ambience_event_timer_timeout)
	add_child(ambience_event_timer)

	reaction_player = AudioStreamPlayer3D.new()
	reaction_player.name = "ReactionAudio"
	reaction_player.bus = "Character Reactions"
	reaction_player.unit_size = 2.0
	reaction_player.max_distance = 24.0
	add_child(reaction_player)

	for index in range(12):
		var player := AudioStreamPlayer3D.new()
		player.name = "SpatialSFX_%s" % index
		player.bus = "Sound Effects"
		player.unit_size = 2.0
		player.max_distance = 24.0
		add_child(player)
		sfx_pool.append(player)

func _build_placeholder_streams() -> void:
	streams["ui_primary"] = _tone_stream([660.0, 880.0], 0.11, 0.32)
	streams["ui_secondary"] = _tone_stream([520.0, 650.0], 0.09, 0.26)
	streams["ui_disabled"] = _tone_stream([210.0, 150.0], 0.13, 0.24)
	streams["ui_modal"] = _tone_stream([420.0, 560.0, 700.0], 0.15, 0.23)
	streams["card_select"] = _tone_stream([760.0], 0.06, 0.18)
	streams["card_draw"] = _noise_tone_stream(440.0, 0.18, 0.36)
	streams["card_discard"] = _noise_tone_stream(220.0, 0.16, 0.34)
	streams["card_take"] = _tone_stream([320.0, 420.0, 540.0], 0.22, 0.32)
	streams["card_reorder"] = _tone_stream([480.0, 620.0], 0.10, 0.24)
	streams["meld_open"] = _tone_stream([392.0, 523.25, 659.25], 0.36, 0.4)
	streams["meld_extend"] = _tone_stream([523.25, 659.25, 783.99], 0.28, 0.34)
	streams["pinaki_draw"] = _tone_stream([659.25, 880.0, 1174.66, 1567.98], 0.72, 0.46)
	streams["round_win"] = _tone_stream([523.25, 659.25, 783.99, 1046.5], 0.9, 0.48)
	streams["round_loss"] = _tone_stream([330.0, 260.0, 196.0], 0.62, 0.36)
	streams["bot_reaction"] = _tone_stream([300.0, 360.0], 0.18, 0.25)
	streams["music_menu"] = _cozy_music_stream([261.63, 329.63, 392.0, 493.88], 36.0, 0.13)
	streams["music_game"] = _cozy_music_stream([220.0, 277.18, 329.63, 415.3, 493.88], 44.0, 0.12)
	streams["ambience_room_air"] = _air_stream(42.0, 0.035, 19)
	streams["ambience_vent"] = _air_stream(37.0, 0.025, 41)
	streams["ambience_window"] = _air_stream(53.0, 0.022, 73)
	streams["ambience_bird"] = _bird_stream()
	streams["ambience_car"] = _passing_car_stream()
	streams["ambience_horn"] = _soft_horn_stream()
	streams["ambience_leaves"] = _leaves_stream()
	streams["ambience_creak"] = _wood_creak_stream()
	streams["ambience_cloth"] = _cloth_stream()
	streams["ambience_chatter"] = _distant_chatter_stream()
	_load_music_assets()

func _load_music_assets() -> void:
	var menu_music: AudioStream = _load_mp3_stream(MENU_MUSIC_PATH)
	if menu_music != null:
		streams["music_menu"] = menu_music
	var game_music: AudioStream = _load_mp3_stream(GAME_MUSIC_PATH)
	if game_music != null:
		streams["music_game"] = game_music

func _load_mp3_stream(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		var imported_stream: AudioStream = load(path) as AudioStream
		if imported_stream != null:
			if imported_stream is AudioStreamMP3:
				(imported_stream as AudioStreamMP3).loop = true
			return imported_stream
	if not FileAccess.file_exists(path):
		push_warning("Pinaki music file missing: %s" % path)
		return null
	var data: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if data.is_empty():
		push_warning("Pinaki music file is empty: %s" % path)
		return null
	var stream := AudioStreamMP3.new()
	stream.data = data
	stream.loop = true
	return stream

func _start_ambience() -> void:
	var layer_keys: Array[String] = ["ambience_room_air", "ambience_vent", "ambience_window"]
	var layer_volumes: Array[float] = [-12.0, -17.0, -19.0]
	for index in range(mini(ambience_layers.size(), layer_keys.size())):
		var layer: AudioStreamPlayer = ambience_layers[index]
		layer.stream = streams[layer_keys[index]]
		layer.volume_db = layer_volumes[index]
		layer.pitch_scale = rng.randf_range(0.97, 1.03)
		layer.play()
	_schedule_next_ambience_event()

func _schedule_next_ambience_event() -> void:
	if ambience_event_timer == null:
		return
	ambience_event_timer.wait_time = rng.randf_range(20.0, 90.0)
	ambience_event_timer.start()

func _on_ambience_event_timer_timeout() -> void:
	if rng.randf() < 0.28:
		_schedule_next_ambience_event()
		return
	_play_random_ambience_event()
	_schedule_next_ambience_event()

func _play_random_ambience_event() -> void:
	if ambience_event_pool.is_empty() or muted:
		return
	var keys: Array[String] = [
		"ambience_bird",
		"ambience_car",
		"ambience_horn",
		"ambience_leaves",
		"ambience_creak",
		"ambience_cloth",
		"ambience_chatter",
	]
	var key: String = keys[rng.randi_range(0, keys.size() - 1)]
	var player: AudioStreamPlayer = ambience_event_pool[0]
	for candidate in ambience_event_pool:
		if not candidate.playing:
			player = candidate
			break
	player.stream = streams[key]
	player.pitch_scale = rng.randf_range(0.93, 1.06)
	player.volume_db = rng.randf_range(-18.0, -10.0)
	player.play()

func _play_music(key: String) -> void:
	if muted or music_player == null or music_player_alt == null or not streams.has(key):
		return
	if current_music_key == key and active_music_player != null and active_music_player.playing:
		return
	var outgoing: AudioStreamPlayer = active_music_player
	var incoming: AudioStreamPlayer = music_player_alt if active_music_player == music_player else music_player
	current_music_key = key
	incoming.stream = streams[key]
	incoming.pitch_scale = 1.0
	incoming.volume_db = -28.0
	incoming.play()
	active_music_player = incoming
	var target_db: float = -7.0
	var tween: Tween = create_tween()
	tween.tween_property(incoming, "volume_db", target_db, 0.45)
	if outgoing != null and outgoing != incoming and outgoing.playing:
		tween.parallel().tween_property(outgoing, "volume_db", -36.0, 0.45)
		tween.tween_callback(outgoing.stop)

func _play_2d(key: String, player: AudioStreamPlayer, _loop: bool) -> void:
	if muted or player == null or not streams.has(key):
		return
	player.stream = streams[key]
	_configure_variation(key, player)
	player.play()

func _play_spatial(key: String, position: Vector3, bus_name: String) -> void:
	if muted or sfx_pool.is_empty() or not streams.has(key):
		return
	var player: AudioStreamPlayer3D = sfx_pool[0]
	for candidate in sfx_pool:
		if not candidate.playing:
			player = candidate
			break
	player.bus = bus_name
	player.global_position = position
	_play_spatial_with_player(key, player)

func _play_spatial_with_player(key: String, player: AudioStreamPlayer3D) -> void:
	if muted or player == null or not streams.has(key):
		return
	player.stream = streams[key]
	_configure_variation(key, player)
	player.play()

func _configure_variation(key: String, player: Node) -> void:
	var variation: int = rng.randi_range(0, 4)
	if int(last_variation.get(key, -1)) == variation:
		variation = (variation + 1) % 5
	last_variation[key] = variation
	player.set("pitch_scale", rng.randf_range(0.96, 1.04))
	player.set("volume_db", rng.randf_range(-3.0, -0.2))

func _apply_volumes() -> void:
	_set_bus_volume("Master", 0.0 if muted else master_volume)
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("Sound Effects", sfx_volume)
	_set_bus_volume("UI", ui_volume)
	_set_bus_volume("Ambience", ambience_volume)
	_set_bus_volume("Character Reactions", reaction_volume)
	for bus_name in BUS_NAMES:
		var index: int = AudioServer.get_bus_index(bus_name)
		if index != -1:
			AudioServer.set_bus_mute(index, false)

func _set_bus_volume(bus_name: String, linear_volume: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index == -1:
		return
	var safe_volume: float = maxf(linear_volume, 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(safe_volume))

func _tone_stream(frequencies: Array[float], duration: float, amplitude: float) -> AudioStreamWAV:
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var envelope: float = _envelope(float(sample_index) / float(maxi(1, sample_count - 1)))
		var value: float = 0.0
		for freq_index in range(frequencies.size()):
			var phase_offset: float = float(freq_index) * 0.08
			value += sin(TAU * frequencies[freq_index] * (t + phase_offset))
		value = (value / float(maxi(1, frequencies.size()))) * amplitude * envelope
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _noise_tone_stream(frequency: float, duration: float, amplitude: float) -> AudioStreamWAV:
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = int(frequency * 1000.0) + sample_count
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var envelope: float = _envelope(float(sample_index) / float(maxi(1, sample_count - 1)))
		var noise: float = local_rng.randf_range(-0.45, 0.45)
		var tone: float = sin(TAU * frequency * t) * 0.55
		var value: float = (tone + noise) * amplitude * envelope
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _music_stream(notes: Array[float], duration: float, amplitude: float) -> AudioStreamWAV:
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var beat_length: float = duration / float(notes.size())
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var note_index: int = mini(int(t / beat_length), notes.size() - 1)
		var root_freq: float = notes[note_index]
		var pad: float = sin(TAU * root_freq * t) * 0.45
		pad += sin(TAU * root_freq * 1.5 * t) * 0.25
		pad += sin(TAU * root_freq * 2.0 * t) * 0.14
		var pulse: float = 0.72 + 0.28 * sin(TAU * 2.0 * t)
		var value: float = pad * amplitude * pulse
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, true)

func _cozy_music_stream(notes: Array[float], duration: float, amplitude: float) -> AudioStreamWAV:
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var phrase_length: float = duration / float(maxi(1, notes.size()))
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var phrase_index: int = mini(int(t / phrase_length), notes.size() - 1)
		var phrase_progress: float = fmod(t, phrase_length) / phrase_length
		var root: float = notes[phrase_index]
		var chord_wash: float = 0.0
		var chord: Array[float] = [1.0, 1.25, 1.5, 2.0]
		for tone_index in range(chord.size()):
			var freq: float = root * chord[tone_index]
			var wobble: float = sin(TAU * 0.08 * t + float(tone_index)) * 0.002
			chord_wash += sin(TAU * freq * (t + wobble)) * (0.34 / float(tone_index + 1))
		var bass: float = sin(TAU * root * 0.5 * t) * 0.20
		var rhodes: float = sin(TAU * root * 2.5 * t) * 0.08 * smoothstep(0.08, 0.35, phrase_progress) * (1.0 - smoothstep(0.72, 1.0, phrase_progress))
		var tape_softness: float = 0.92 + 0.08 * sin(TAU * 0.17 * t)
		var value: float = (chord_wash + bass + rhodes) * amplitude * tape_softness
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, true)

func _air_stream(duration: float, amplitude: float, noise_seed: int) -> AudioStreamWAV:
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = noise_seed
	var filtered: float = 0.0
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		filtered = lerpf(filtered, local_rng.randf_range(-1.0, 1.0), 0.018)
		var hum: float = sin(TAU * 48.0 * t) * 0.08 + sin(TAU * 96.0 * t) * 0.035
		var value: float = (filtered * 0.42 + hum) * amplitude
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, true)

func _bird_stream() -> AudioStreamWAV:
	var duration: float = 1.65
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var chirp_a: float = _event_pulse(t, 0.18, 0.28) * sin(TAU * (1450.0 + 260.0 * t) * t)
		var chirp_b: float = _event_pulse(t, 0.56, 0.22) * sin(TAU * (1180.0 + 170.0 * t) * t)
		var value: float = (chirp_a + chirp_b) * 0.12
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _passing_car_stream() -> AudioStreamWAV:
	var duration: float = 4.8
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = 221
	var noise: float = 0.0
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var progress: float = t / duration
		noise = lerpf(noise, local_rng.randf_range(-1.0, 1.0), 0.035)
		var pass_env: float = smoothstep(0.0, 0.24, progress) * (1.0 - smoothstep(0.62, 1.0, progress))
		var rumble: float = sin(TAU * lerpf(72.0, 49.0, progress) * t) * 0.38
		var value: float = (rumble + noise * 0.18) * pass_env * 0.16
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _soft_horn_stream() -> AudioStreamWAV:
	var duration: float = 1.7
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var env: float = _event_pulse(t, 0.18, 1.08)
		var value: float = (sin(TAU * 311.0 * t) * 0.6 + sin(TAU * 392.0 * t) * 0.24) * env * 0.13
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _leaves_stream() -> AudioStreamWAV:
	return _soft_noise_event(2.9, 0.09, 0.055, 337)

func _wood_creak_stream() -> AudioStreamWAV:
	var duration: float = 1.05
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = 803
	var filtered: float = 0.0
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var progress: float = t / duration
		filtered = lerpf(filtered, local_rng.randf_range(-1.0, 1.0), 0.06)
		var tone: float = sin(TAU * lerpf(240.0, 162.0, progress) * t) * 0.24
		var env: float = smoothstep(0.0, 0.16, progress) * (1.0 - smoothstep(0.58, 1.0, progress))
		var value: float = (tone + filtered * 0.22) * env * 0.18
		_write_i16(data, sample_index * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _cloth_stream() -> AudioStreamWAV:
	return _soft_noise_event(0.82, 0.16, 0.065, 509)

func _distant_chatter_stream() -> AudioStreamWAV:
	var duration: float = 3.2
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var t: float = float(sample_index) / float(SAMPLE_RATE)
		var progress: float = t / duration
		var murmur: float = sin(TAU * 170.0 * t) * 0.18 + sin(TAU * 233.0 * (t + 0.2)) * 0.12
		murmur += sin(TAU * 310.0 * (t * 0.98)) * 0.08
		var env: float = smoothstep(0.0, 0.18, progress) * (1.0 - smoothstep(0.72, 1.0, progress))
		_write_i16(data, sample_index * 2, int(clampf(murmur * env * 0.12, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _soft_noise_event(duration: float, smoothing: float, amplitude: float, noise_seed: int) -> AudioStreamWAV:
	var sample_count: int = int(float(SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = noise_seed
	var filtered: float = 0.0
	for sample_index in range(sample_count):
		var progress: float = float(sample_index) / float(maxi(1, sample_count - 1))
		filtered = lerpf(filtered, local_rng.randf_range(-1.0, 1.0), smoothing)
		var env: float = smoothstep(0.0, 0.12, progress) * (1.0 - smoothstep(0.74, 1.0, progress))
		_write_i16(data, sample_index * 2, int(clampf(filtered * env * amplitude, -1.0, 1.0) * 32767.0))
	return _wav(data, false)

func _event_pulse(t: float, start: float, duration: float) -> float:
	var progress: float = clampf((t - start) / duration, 0.0, 1.0)
	return smoothstep(0.0, 0.2, progress) * (1.0 - smoothstep(0.55, 1.0, progress))

func _envelope(progress: float) -> float:
	var attack: float = smoothstep(0.0, 0.08, progress)
	var release: float = 1.0 - smoothstep(0.78, 1.0, progress)
	return attack * release

func _wav(data: PackedByteArray, loop: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(float(data.size()) / 2.0)
	return stream

func _write_i16(data: PackedByteArray, offset: int, value: int) -> void:
	var clamped: int = clampi(value, -32768, 32767)
	if clamped < 0:
		clamped = 65536 + clamped
	data[offset] = clamped & 0xff
	data[offset + 1] = (clamped >> 8) & 0xff
