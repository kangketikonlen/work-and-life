extends Control

# Custom-drawn 60fps 4-lane rhythm highway supporting Tap Notes, Hold Notes (sustain ribbons),
# 25 unique ~2-minute per-rank charts, Hacker 808 bass-drop shockwaves, Pause/Resume,
# and full Pixel-Art Character Skins (custom pixel note/receptor sprites + themed hit FX).

const RhythmSkinConfig := preload("res://scripts/rhythm_skin_config.gd")

signal judgment_triggered(kind: String, combo: int, score: int, accuracy: float)
signal frenzy_changed(active: bool, tier: int, milestone_combo: int)
signal song_progress_updated(progress: float, elapsed_s: float, total_s: float)
signal rhythm_finished(summary: Dictionary)

const LANE_COUNT := 4
const LANE_KEYS := ["D", "F", "J", "K"]
const LANE_ARROWS := ["<", "v", "^", ">"]
const LANE_COLORS := [
	Color("#FF85B8"), # Sakura
	Color("#7CD8FF"), # Sky
	Color("#66E6B8"), # Mint
	Color("#FFB478")  # Peach
]
const LANE_PITCHES := [0.92, 1.03, 1.15, 1.28]

const PERFECT_WINDOW := 0.088
const GOOD_WINDOW := 0.168
const EARLY_MISS_WINDOW := 0.245
const HOLD_RELEASE_GRACE := 0.185
const HIT_LINE_RATIO := 0.84
const FRENZY_STEP := 100
const FRENZY_SCORE_MULT := 2

var _audio_player: AudioStreamPlayer = null
var _confidant_id: String = "raka"
var _rank: int = 2
var _bpm: float = 116.0
var _base_scroll_time: float = 1.28
var _speed_multiplier: float = 1.0
var _scroll_time: float = 1.28
var _accent_color: Color = Color("#7CD8FF")
var _song_duration: float = 120.0
var _song_time: float = 0.0
var _fallback_time: float = 0.0
var _is_running: bool = false
var _is_paused: bool = false
var _finished_emitted: bool = false

# Notes: {"beat", "time", "hold_beats", "end_time", "lane", "hit", "missed", "holding", "hold_completed", "hold_failed", "hold_tick_acc"}
var _notes: Array[Dictionary] = []
var _drop_beats: Array[float] = []
var _active_holds: Array[int] = [-1, -1, -1, -1]
var _total_notes: int = 0
var _total_holds: int = 0
var _score: int = 0
var _max_possible_score: int = 1
var _combo: int = 0
var _max_combo: int = 0
var _perfect_count: int = 0
var _good_count: int = 0
var _miss_count: int = 0
var _hold_perfect_count: int = 0
var _hold_break_count: int = 0

# Visual FX state
var _lane_flash: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _lane_held: Array[bool] = [false, false, false, false]
var _mouse_lane: int = -1
var _hit_bursts: Array[Dictionary] = []
var _popup_text: String = ""
var _popup_color: Color = Color.WHITE
var _popup_age: float = 9.0
var _speed_banner_text: String = ""
var _speed_banner_age: float = 9.0
var _beat_pulse: float = 0.0
var _drop_flash: float = 0.0
var _triggered_drops: Dictionary = {}
var _font: Font = null

# Frenzy Mode state (activates at 100-note streak, triggers milestone FX at 100, 200, 300, ... & doubles score)
var _frenzy_active: bool = false
var _frenzy_tier: int = 0
var _max_frenzy_tier: int = 0
var _frenzy_flash: float = 0.0
var _frenzy_banner_text: String = ""
var _frenzy_banner_sub: String = ""
var _frenzy_banner_age: float = 9.0
var _frenzy_anim_time: float = 0.0
var _frenzy_sparks: Array[Dictionary] = []

# Active Pixel-Art Skin state
var _skin: Dictionary = {}
var _lane_colors: Array[Color] = [
	Color("#FF85B8"),
	Color("#7CD8FF"),
	Color("#66E6B8"),
	Color("#FFB478")
]
var _note_sheet: Texture2D = null
var _particle_style: String = "mecha_spark"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_init_frenzy_sparks()
	apply_skin(RhythmSkinConfig.get_skin(_confidant_id))


func _init_frenzy_sparks() -> void:
	_frenzy_sparks.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4091
	for i in range(18):
		_frenzy_sparks.append({
			"y": rng.randf(),
			"speed": rng.randf_range(0.32, 0.72),
			"side": i % 2,
			"offset": rng.randf_range(3.0, 14.0),
			"phase": rng.randf_range(0.0, TAU),
		})


func apply_skin(skin: Dictionary) -> void:
	_skin = skin
	var raw_cols: Array = skin.get("lane_colors", [])
	if raw_cols.size() == LANE_COUNT:
		_lane_colors.clear()
		for c in raw_cols:
			_lane_colors.append(c)
	_note_sheet = RhythmSkinConfig.load_pixel_texture(str(skin.get("note_sheet_path", "")))
	_particle_style = str(skin.get("particle_style", "mecha_spark"))
	_accent_color = skin.get("rail_color", _accent_color)
	queue_redraw()


func get_active_skin_id() -> String:
	return str(_skin.get("id", _confidant_id))


func get_note_sheet() -> Texture2D:
	return _note_sheet


func get_drop_flash() -> float:
	return _drop_flash


func is_frenzy_active() -> bool:
	return _frenzy_active


func get_frenzy_tier() -> int:
	return _frenzy_tier


func get_frenzy_flash() -> float:
	return _frenzy_flash


func get_frenzy_color() -> Color:
	if _frenzy_tier >= 3:
		return Color.from_hsv(fmod(_frenzy_anim_time * 0.65, 1.0), 0.78, 1.0)
	if _frenzy_tier == 2:
		var pulse := 0.5 + 0.5 * sin(_frenzy_anim_time * 7.5)
		return Color("#FFE066").lerp(Color("#FF6EC7"), pulse)
	var pulse := 0.5 + 0.5 * sin(_frenzy_anim_time * 6.0)
	return Color("#FFE066").lerp(Color("#FF9E44"), pulse)


func start_song(
	confidant_id: String,
	rank: int,
	bpm: float,
	total_bars: int,
	accent: Color,
	audio_player: AudioStreamPlayer,
	drop_beats: Array = []
) -> void:
	_confidant_id = confidant_id
	_rank = clampi(rank, 1, 5)
	_bpm = maxf(60.0, bpm)
	_base_scroll_time = lerpf(1.38, 1.12, float(_rank - 1) / 4.0)
	_speed_multiplier = clampf(GameState.rhythm_scroll_speed, 0.5, 4.0)
	_scroll_time = _base_scroll_time / _speed_multiplier
	_accent_color = accent
	_audio_player = audio_player
	apply_skin(RhythmSkinConfig.get_skin(_confidant_id))

	_drop_beats.clear()
	for d in drop_beats:
		_drop_beats.append(float(d))

	_notes = _build_chart(_confidant_id, _rank, _bpm, maxi(16, total_bars), _drop_beats)
	_total_notes = _notes.size()
	_total_holds = 0
	for n in _notes:
		if float(n["hold_beats"]) > 0.0:
			_total_holds += 1

	_score = 0
	_max_possible_score = maxi(1, _total_notes * 100 + _total_holds * 120)
	_combo = 0
	_max_combo = 0
	_perfect_count = 0
	_good_count = 0
	_miss_count = 0
	_hold_perfect_count = 0
	_hold_break_count = 0
	_song_time = 0.0
	_fallback_time = 0.0
	_is_paused = false
	_finished_emitted = false
	_popup_text = ""
	_popup_age = 9.0
	_drop_flash = 0.0
	_triggered_drops.clear()
	_hit_bursts.clear()
	_frenzy_active = false
	_frenzy_tier = 0
	_max_frenzy_tier = 0
	_frenzy_flash = 0.0
	_frenzy_banner_text = ""
	_frenzy_banner_sub = ""
	_frenzy_banner_age = 9.0
	_frenzy_anim_time = 0.0
	_mouse_lane = -1
	for i in range(LANE_COUNT):
		_lane_flash[i] = 0.0
		_lane_held[i] = false
		_active_holds[i] = -1

	var beat_sec := 60.0 / _bpm
	var track_end := float(total_bars * 4) * beat_sec
	var last_note_end := 20.0
	for n in _notes:
		last_note_end = maxf(last_note_end, float(n["end_time"]))
	_song_duration = maxf(track_end, last_note_end + 1.5)
	_is_running = true
	frenzy_changed.emit(false, 0, 0)
	queue_redraw()


func set_speed_multiplier(mult: float, show_banner: bool = true) -> void:
	_speed_multiplier = clampf(mult, 0.5, 4.0)
	_scroll_time = _base_scroll_time / _speed_multiplier
	if show_banner:
		_speed_banner_text = "SPEED %.2fx" % _speed_multiplier
		_speed_banner_age = 0.0
	queue_redraw()


func get_speed_multiplier() -> float:
	return _speed_multiplier


func get_scroll_time() -> float:
	return _scroll_time


func set_paused(paused: bool) -> void:
	if not _is_running:
		return
	_is_paused = paused
	if paused:
		for i in range(LANE_COUNT):
			_lane_held[i] = false
		_mouse_lane = -1
	else:
		_fallback_time = _song_time
	queue_redraw()


func is_paused() -> bool:
	return _is_paused


func stop_song() -> void:
	_is_running = false
	_is_paused = false
	_frenzy_active = false
	_frenzy_tier = 0
	_frenzy_flash = 0.0
	_frenzy_banner_age = 9.0
	for i in range(LANE_COUNT):
		_active_holds[i] = -1
		_lane_held[i] = false
	queue_redraw()


func get_beat_pulse() -> float:
	return _beat_pulse


func get_current_accuracy() -> float:
	var judged := _perfect_count + _good_count + _miss_count + _hold_perfect_count + _hold_break_count
	if judged <= 0:
		return 1.0
	var weighted := float(_perfect_count + _hold_perfect_count) * 1.0 + float(_good_count) * 0.65
	return clampf(weighted / float(judged), 0.0, 1.0)


func get_final_accuracy() -> float:
	var denom := maxi(1, _total_notes + _total_holds)
	var weighted := float(_perfect_count + _hold_perfect_count) * 1.0 + float(_good_count) * 0.65
	return clampf(weighted / float(denom), 0.0, 1.0)


func _process(delta: float) -> void:
	if not _is_running or _is_paused:
		return

	_fallback_time += delta
	if _audio_player != null and _audio_player.playing and not _audio_player.stream_paused and not SoundManager.is_muted:
		var raw_pos := _audio_player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
		if raw_pos > 0.0 and absf(raw_pos - _fallback_time) < 0.40:
			_song_time = maxf(_song_time, raw_pos)
		else:
			_song_time = _fallback_time
	else:
		_song_time = _fallback_time

	var beat_sec := 60.0 / _bpm
	var beat_frac := fmod(maxf(0.0, _song_time) / beat_sec, 1.0)
	_beat_pulse = pow(1.0 - beat_frac, 3.0)
	_frenzy_anim_time += delta
	_frenzy_flash = maxf(0.0, _frenzy_flash - delta * 1.15)
	_frenzy_banner_age += delta
	if _frenzy_active:
		for sp in _frenzy_sparks:
			sp["y"] = fmod(float(sp["y"]) - float(sp["speed"]) * delta + 1.0, 1.0)

	# Trigger dramatic 808 bass-drop shockwave visuals on configured drop beats
	_drop_flash = maxf(0.0, _drop_flash - delta * 2.1)
	if not _drop_beats.is_empty():
		for db in _drop_beats:
			var drop_t := db * beat_sec
			if _song_time >= drop_t and not _triggered_drops.has(db):
				_triggered_drops[db] = true
				_drop_flash = 1.0

	# Update active holds (sustain ticks + forgiving tail completion)
	var hold_tick_interval := maxf(0.10, beat_sec * 0.25)
	for lane in range(LANE_COUNT):
		var idx := _active_holds[lane]
		if idx < 0:
			continue
		var n: Dictionary = _notes[idx]
		if not n["holding"]:
			_active_holds[lane] = -1
			continue

		_lane_flash[lane] = maxf(_lane_flash[lane], 0.72)
		n["hold_tick_acc"] = float(n["hold_tick_acc"]) + delta
		while float(n["hold_tick_acc"]) >= hold_tick_interval:
			n["hold_tick_acc"] = float(n["hold_tick_acc"]) - hold_tick_interval
			_combo += 1
			_max_combo = maxi(_max_combo, _combo)
			_update_frenzy_state()
			_add_score(25)
			_hit_bursts.append({"lane": lane, "age": 0.0, "color": _lane_colors[lane], "strong": _frenzy_active, "frenzy": _frenzy_active})
			judgment_triggered.emit("HOLD_TICK", _combo, _score, get_current_accuracy())

		# Auto-complete hold cleanly when song reaches its tail
		if _song_time >= float(n["end_time"]) - 0.02:
			n["holding"] = false
			n["hold_completed"] = true
			_active_holds[lane] = -1
			_register_hold_finish(true, lane)

	# Auto-miss notes whose head passed past the late window
	for note in _notes:
		if note["hit"] or note["missed"]:
			continue
		if _song_time - float(note["time"]) > GOOD_WINDOW:
			note["missed"] = true
			if float(note["hold_beats"]) > 0.0:
				note["hold_failed"] = true
				_hold_break_count += 1
			_register_judgment("MISS", int(note["lane"]))

	# Decay lane flashes & hit bursts
	for i in range(LANE_COUNT):
		_lane_flash[i] = maxf(0.0, _lane_flash[i] - delta * 5.2)

	for i in range(_hit_bursts.size() - 1, -1, -1):
		_hit_bursts[i]["age"] = float(_hit_bursts[i]["age"]) + delta
		if float(_hit_bursts[i]["age"]) >= 0.34:
			_hit_bursts.remove_at(i)

	_popup_age += delta
	_speed_banner_age += delta
	song_progress_updated.emit(clampf(_song_time / maxf(0.1, _song_duration), 0.0, 1.0), _song_time, _song_duration)

	if _song_time >= _song_duration and not _finished_emitted:
		_finished_emitted = true
		_is_running = false
		rhythm_finished.emit({
			"score": _score,
			"max_score": _max_possible_score,
			"accuracy": get_final_accuracy(),
			"perfect": _perfect_count,
			"good": _good_count,
			"miss": _miss_count,
			"hold_perfect": _hold_perfect_count,
			"hold_break": _hold_break_count,
			"max_combo": _max_combo,
			"max_frenzy_tier": _max_frenzy_tier,
			"total_notes": _total_notes,
			"total_holds": _total_holds
		})

	queue_redraw()


func _input(event: InputEvent) -> void:
	if not _is_running or _is_paused or not is_visible_in_tree():
		return
	if not (event is InputEventKey):
		return

	var lane := _keycode_to_lane(event.keycode)
	if lane < 0:
		lane = _keycode_to_lane(event.physical_keycode)
	if lane < 0:
		return

	if event.pressed and not event.echo:
		_lane_held[lane] = true
		_trigger_lane_press(lane)
		get_viewport().set_input_as_handled()
	elif not event.pressed:
		_lane_held[lane] = false
		_trigger_lane_release(lane)
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if not _is_running or _is_paused:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var lane := clampi(int((event.position.x / maxf(1.0, size.x)) * LANE_COUNT), 0, LANE_COUNT - 1)
		if event.pressed:
			_mouse_lane = lane
			_lane_held[lane] = true
			_trigger_lane_press(lane)
			accept_event()
		else:
			var rel_lane := _mouse_lane if _mouse_lane >= 0 else lane
			_mouse_lane = -1
			_lane_held[rel_lane] = false
			_trigger_lane_release(rel_lane)
			accept_event()


func _keycode_to_lane(code: int) -> int:
	match code:
		KEY_D, KEY_LEFT:
			return 0
		KEY_F, KEY_DOWN:
			return 1
		KEY_J, KEY_UP:
			return 2
		KEY_K, KEY_RIGHT:
			return 3
	return -1


func _trigger_lane_press(lane: int) -> void:
	_lane_flash[lane] = 1.0

	var best_idx := -1
	var best_abs := 999.0
	for i in range(_notes.size()):
		var n: Dictionary = _notes[i]
		if n["hit"] or n["missed"] or int(n["lane"]) != lane:
			continue
		var diff := absf(_song_time - float(n["time"]))
		if diff < best_abs:
			best_abs = diff
			best_idx = i

	if best_idx < 0:
		return

	var target_note: Dictionary = _notes[best_idx]
	if best_abs <= PERFECT_WINDOW:
		target_note["hit"] = true
		_register_judgment("PERFECT", lane)
		if float(target_note["hold_beats"]) > 0.0:
			target_note["holding"] = true
			target_note["hold_tick_acc"] = 0.0
			_active_holds[lane] = best_idx
	elif best_abs <= GOOD_WINDOW:
		target_note["hit"] = true
		_register_judgment("GOOD", lane)
		if float(target_note["hold_beats"]) > 0.0:
			target_note["holding"] = true
			target_note["hold_tick_acc"] = 0.0
			_active_holds[lane] = best_idx
	elif best_abs <= EARLY_MISS_WINDOW:
		target_note["missed"] = true
		if float(target_note["hold_beats"]) > 0.0:
			target_note["hold_failed"] = true
			_hold_break_count += 1
		_register_judgment("MISS", lane)


func _trigger_lane_release(lane: int) -> void:
	var idx := _active_holds[lane]
	if idx < 0:
		return
	var n: Dictionary = _notes[idx]
	_active_holds[lane] = -1
	if not n["holding"]:
		return
	n["holding"] = false

	if _song_time >= float(n["end_time"]) - HOLD_RELEASE_GRACE:
		n["hold_completed"] = true
		_register_hold_finish(true, lane)
	else:
		n["hold_failed"] = true
		_register_hold_finish(false, lane)


func _add_score(base_points: int) -> int:
	var mult := FRENZY_SCORE_MULT if _frenzy_active else 1
	var gained := base_points * mult
	_score += gained
	return gained


func _update_frenzy_state() -> void:
	var new_tier := _combo / FRENZY_STEP
	if new_tier > _frenzy_tier:
		var milestone := new_tier * FRENZY_STEP
		_frenzy_tier = new_tier
		_frenzy_active = true
		_max_frenzy_tier = maxi(_max_frenzy_tier, new_tier)
		_frenzy_flash = 1.0
		_frenzy_banner_age = 0.0
		if new_tier == 1:
			_frenzy_banner_text = StoryData.tr_ui("hangout_frenzy_banner_start", "FRENZY MODE! 2X SCORE")
		else:
			_frenzy_banner_text = StoryData.tr_ui("hangout_frenzy_banner_tier", "%d STREAK! FRENZY 2X!") % milestone
		_frenzy_banner_sub = StoryData.tr_ui("hangout_frenzy_sub", "DOUBLE POINTS ACTIVE")
		var burst_col := get_frenzy_color()
		for lane in range(LANE_COUNT):
			_hit_bursts.append({"lane": lane, "age": 0.0, "color": burst_col, "strong": true, "frenzy": true})
		SoundManager.play_sfx("deploy_success", -7.0, 1.0 + minf(0.35, float(new_tier - 1) * 0.08))
		frenzy_changed.emit(true, _frenzy_tier, milestone)
	elif new_tier == 0 and _frenzy_active:
		_frenzy_active = false
		_frenzy_tier = 0
		_frenzy_flash = 0.0
		frenzy_changed.emit(false, 0, 0)


func _register_hold_finish(success: bool, lane: int) -> void:
	if success:
		_hold_perfect_count += 1
		_combo += 1
		_max_combo = maxi(_max_combo, _combo)
		_update_frenzy_state()
		_add_score(80 + mini(40, _combo))
		_popup_text = "HOLD PERFECT!"
		_popup_color = _skin.get("judg_perfect", Color("#FFE066"))
		_hit_bursts.append({"lane": lane, "age": 0.0, "color": _popup_color, "strong": true, "frenzy": _frenzy_active})
		SoundManager.play_sfx("bug_fix", -11.0, LANE_PITCHES[lane] * 1.08)
		_popup_age = 0.0
		judgment_triggered.emit("HOLD_PERFECT", _combo, _score, get_current_accuracy())
	else:
		_hold_break_count += 1
		_combo = 0
		_update_frenzy_state()
		_popup_text = "HOLD BREAK"
		_popup_color = _skin.get("judg_miss", Color("#FF5C77"))
		SoundManager.play_sfx("key_err", -11.0, 0.88)
		_popup_age = 0.0
		judgment_triggered.emit("HOLD_BREAK", _combo, _score, get_current_accuracy())


func _register_judgment(kind: String, lane: int) -> void:
	match kind:
		"PERFECT":
			_perfect_count += 1
			_combo += 1
			_max_combo = maxi(_max_combo, _combo)
			_update_frenzy_state()
			_add_score(100 + mini(50, _combo * 2))
			_popup_text = "PERFECT!"
			_popup_color = _skin.get("judg_perfect", Color("#FFE066"))
			_hit_bursts.append({"lane": lane, "age": 0.0, "color": _popup_color, "strong": true, "frenzy": _frenzy_active})
			SoundManager.play_sfx("bug_fix", -12.0, LANE_PITCHES[lane])
		"GOOD":
			_good_count += 1
			_combo += 1
			_max_combo = maxi(_max_combo, _combo)
			_update_frenzy_state()
			_add_score(60 + mini(25, _combo))
			_popup_text = "GOOD!"
			_popup_color = _skin.get("judg_good", Color("#7CD8FF"))
			_hit_bursts.append({"lane": lane, "age": 0.0, "color": _lane_colors[lane], "strong": _frenzy_active, "frenzy": _frenzy_active})
			SoundManager.play_sfx("key_click", -11.0, LANE_PITCHES[lane])
		"MISS":
			_miss_count += 1
			_combo = 0
			_update_frenzy_state()
			_popup_text = "MISS"
			_popup_color = _skin.get("judg_miss", Color("#FF5C77"))
			SoundManager.play_sfx("key_err", -11.0, 0.92)

	_popup_age = 0.0
	judgment_triggered.emit(kind, _combo, _score, get_current_accuracy())


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return

	var lane_w := w / float(LANE_COUNT)
	var hit_y := h * HIT_LINE_RATIO
	var beat_sec := 60.0 / _bpm
	var hw_bg: Color = _skin.get("highway_bg", Color("#130E24", 0.72))
	var div_col: Color = _skin.get("lane_divider", Color("#5D4887", 0.55))
	var hit_col: Color = _skin.get("hit_line_color", Color("#FFF5FA", 0.85))
	var core_col: Color = _skin.get("hold_core_color", Color("#FFF5FA"))
	var glyph_col: Color = _skin.get("glyph_color", Color("#1A102B"))

	# Translucent skinned highway backing (lets animated pixel-art world shine behind lanes!)
	draw_rect(Rect2(0, 0, w, h), hw_bg, true)
	var frenzy_col := get_frenzy_color() if _frenzy_active else Color("#FFE066")
	if _frenzy_active:
		var aura_a := 0.10 + 0.08 * _beat_pulse
		draw_rect(Rect2(0, 0, 14.0, h), Color(frenzy_col.r, frenzy_col.g, frenzy_col.b, aura_a), true)
		draw_rect(Rect2(w - 14.0, 0, 14.0, h), Color(frenzy_col.r, frenzy_col.g, frenzy_col.b, aura_a), true)
	if _frenzy_flash > 0.01:
		draw_rect(Rect2(0, 0, w, h), Color(frenzy_col.r, frenzy_col.g, frenzy_col.b, 0.24 * _frenzy_flash), true)
	if _drop_flash > 0.01:
		draw_rect(Rect2(0, 0, w, h), Color("#FF4D6D", 0.24 * _drop_flash), true)

	# Subtle per-lane tint & active press/hold beam
	for i in range(LANE_COUNT):
		var lx := i * lane_w
		var lane_col: Color = _lane_colors[i]
		var base_tint := Color(lane_col.r, lane_col.g, lane_col.b, 0.05 if i % 2 == 0 else 0.085)
		draw_rect(Rect2(lx, 0, lane_w, h), base_tint, true)

		var is_holding_lane := _active_holds[i] >= 0
		var flash := maxf(_lane_flash[i], 0.65 if is_holding_lane else (0.45 if _lane_held[i] else 0.0))
		if flash > 0.01:
			var beam := Color(lane_col.r, lane_col.g, lane_col.b, (0.32 if is_holding_lane else 0.22) * flash)
			draw_rect(Rect2(lx + 2, 0, lane_w - 4, hit_y + 18), beam, true)

	# Scrolling beat measure lines synced to exact BPM
	if _is_running or _song_time > 0.0:
		var first_beat := int(floorf((_song_time - 0.3) / beat_sec))
		var last_beat := int(ceilf((_song_time + _scroll_time + 0.2) / beat_sec))
		for b in range(maxi(0, first_beat), last_beat + 1):
			var bt := float(b) * beat_sec
			var rel := (bt - _song_time) / _scroll_time
			var y: float = floorf(hit_y - rel * (hit_y - 16.0))
			if y >= 0.0 and y <= h:
				var is_bar := (b % 4) == 0
				var line_col := Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.30 if is_bar else 0.11)
				draw_rect(Rect2(0, y, w, 2.0 if is_bar else 1.0), line_col, true)

	# Crisp pixel lane dividers
	for i in range(1, LANE_COUNT):
		var lx: float = floorf(i * lane_w)
		draw_rect(Rect2(lx - 1.0, 0, 2.0, h), div_col, true)

	# Outer BPM-pulsing pixel rails + corner brackets (Frenzy Mode supercharges rails!)
	var rail_base := frenzy_col if _frenzy_active else _accent_color
	var rail_col := rail_base.lerp(Color.WHITE, 0.38 * _beat_pulse)
	var rail_w := (6.0 if _beat_pulse < 0.45 else 8.0) if _frenzy_active else (4.0 if _beat_pulse < 0.45 else 6.0)
	draw_rect(Rect2(0, 0, rail_w, h), rail_col, true)
	draw_rect(Rect2(w - rail_w, 0, rail_w, h), rail_col, true)
	# Crisp pixel corner ticks
	var tick_len := 20.0 if _frenzy_active else 14.0
	draw_rect(Rect2(0, 0, tick_len, 4.0), rail_col, true)
	draw_rect(Rect2(w - tick_len, 0, tick_len, 4.0), rail_col, true)
	draw_rect(Rect2(0, h - 4.0, tick_len, 4.0), rail_col, true)
	draw_rect(Rect2(w - tick_len, h - 4.0, tick_len, 4.0), rail_col, true)

	# Rising pixel rail sparks while Frenzy Mode is active
	if _frenzy_active:
		var p := 4.0
		for sp in _frenzy_sparks:
			var sy: float = floorf((float(sp["y"]) * h) / p) * p
			var sx_off: float = floorf((float(sp["offset"]) + sin(_frenzy_anim_time * 5.0 + float(sp["phase"])) * 3.0) / p) * p
			var sx: float = sx_off if int(sp["side"]) == 0 else (w - sx_off - p)
			var scol := frenzy_col if int(sp["side"]) == 0 else Color("#FFF5FA")
			scol.a = 0.72 + 0.25 * _beat_pulse
			draw_rect(Rect2(sx, sy, p, p * 2.0), scol, true)

	# Judgment line glow & pixel-art lane receptors
	var hit_glow_col := frenzy_col if _frenzy_active else _accent_color
	draw_rect(Rect2(0, hit_y - 14, w, 28), Color(hit_glow_col.r, hit_glow_col.g, hit_glow_col.b, (0.22 if _frenzy_active else 0.14) + 0.12 * _beat_pulse), true)
	draw_rect(Rect2(0, floorf(hit_y) - 1.0, w, 3.0), frenzy_col.lightened(0.35) if _frenzy_active else hit_col, true)

	for i in range(LANE_COUNT):
		var cx := (i + 0.5) * lane_w
		var lane_col: Color = _lane_colors[i]
		var pressed_scale := 1.12 if (_lane_held[i] or _active_holds[i] >= 0 or _lane_flash[i] > 0.3) else 1.0
		var rw: float = floorf((lane_w * 0.76) * pressed_scale)
		var rh: float = floorf(28.0 * pressed_scale)
		var rect := Rect2(floorf(cx - rw * 0.5), floorf(hit_y - rh * 0.5), rw, rh)

		if _note_sheet != null:
			if pressed_scale > 1.0:
				var glow_a := 0.46 if _active_holds[i] >= 0 else 0.32
				draw_rect(rect.grow(3.0), Color(lane_col.r, lane_col.g, lane_col.b, glow_a), true)
			var rec_src := Rect2(float(i * 32), 32.0, 32.0, 16.0)
			draw_texture_rect_region(_note_sheet, rect, rec_src)
		else:
			var fill := Color(lane_col.r, lane_col.g, lane_col.b, 0.52 if _active_holds[i] >= 0 else (0.42 if pressed_scale > 1.0 else 0.16))
			draw_rect(rect, fill, true)
			draw_rect(rect, lane_col, false, 2.8)

		if _font != null:
			var key_txt: String = "%s (%s)" % [LANE_KEYS[i], LANE_ARROWS[i]]
			var tw := _font.get_string_size(key_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			draw_string(_font, Vector2(cx - tw * 0.5 + 1.0, hit_y + 41.0), key_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.72))
			draw_string(_font, Vector2(cx - tw * 0.5, hit_y + 40.0), key_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, lane_col.lightened(0.24))

	# Pass 1: Draw themed Pixel Hold Note sustain ribbons behind heads
	for note in _notes:
		var hold_b: float = float(note["hold_beats"])
		if hold_b <= 0.0 or note["hold_completed"]:
			continue

		var dt_head := float(note["time"]) - _song_time
		var dt_tail := float(note["end_time"]) - _song_time
		if dt_head > _scroll_time + 0.12 or dt_tail < -0.25:
			continue

		var lane: int = int(note["lane"])
		var lane_col: Color = _lane_colors[lane]
		var is_dead: bool = note["missed"] or note["hold_failed"]
		var is_active: bool = note["holding"]

		var rel_head := dt_head / _scroll_time
		var rel_tail := dt_tail / _scroll_time
		var head_y := hit_y if is_active else (hit_y - rel_head * (hit_y - 16.0))
		var tail_y := clampf(hit_y - rel_tail * (hit_y - 16.0), 0.0, hit_y + 18.0)
		var bot_y := minf(head_y, hit_y + 16.0)
		if bot_y <= tail_y + 2.0:
			continue

		var cx: float = floorf((lane + 0.5) * lane_w)
		var body_w: float = floorf(lane_w * 0.36)
		var body_rect := Rect2(floorf(cx - body_w * 0.5), floorf(tail_y), body_w, floorf(bot_y - tail_y))

		if is_dead:
			draw_rect(body_rect, Color("#6B5A7A", 0.32), true)
		else:
			var body_col := lane_col.lightened(0.20) if is_active else lane_col
			# Outer pixel glow halo
			draw_rect(body_rect.grow_side(SIDE_LEFT, 4.0).grow_side(SIDE_RIGHT, 4.0), Color(body_col.r, body_col.g, body_col.b, 0.28 if is_active else 0.16), true)
			# Crisp dark pixel outline + filled ribbon body
			draw_rect(body_rect.grow_side(SIDE_LEFT, 2.0).grow_side(SIDE_RIGHT, 2.0), Color(0.05, 0.03, 0.09, 0.72), true)
			draw_rect(body_rect, Color(body_col.r, body_col.g, body_col.b, 0.78 if is_active else 0.60), true)
			# Glowing center pixel core bar
			var cw_bar := 6.0 if is_active else 4.0
			draw_rect(Rect2(cx - cw_bar * 0.5, floorf(tail_y) + 2.0, cw_bar, maxf(2.0, floorf(bot_y - tail_y) - 4.0)), Color(core_col.r, core_col.g, core_col.b, 0.88 if is_active else 0.56), true)
			# Crisp pixel-stepped square/diamond tail cap
			var cap_w: float = body_w + 6.0
			draw_rect(Rect2(cx - cap_w * 0.5, floorf(tail_y) - 5.0, cap_w, 10.0), body_col.lightened(0.24), true)
			draw_rect(Rect2(cx - cap_w * 0.28, floorf(tail_y) - 3.0, cap_w * 0.56, 6.0), core_col, true)

			# Active hold pixel energy frame at receptor
			if is_active:
				var pulse_sz: float = 20.0 + floorf(6.0 * _beat_pulse)
				var hbox := Rect2(cx - pulse_sz, hit_y - pulse_sz * 0.65, pulse_sz * 2.0, pulse_sz * 1.3)
				draw_rect(hbox, Color("#FFE066", 0.92), false, 3.0)

	# Pass 2: Draw falling pixel-art note heads
	for note in _notes:
		if note["hit"]:
			continue
		var dt := float(note["time"]) - _song_time
		if dt > _scroll_time + 0.08 or dt < -0.25:
			continue

		var lane: int = int(note["lane"])
		var lane_col: Color = _lane_colors[lane]
		var is_hold: bool = float(note["hold_beats"]) > 0.0
		var is_missed: bool = bool(note["missed"])

		var rel := dt / _scroll_time
		var ny: float = floorf(hit_y - rel * (hit_y - 16.0))
		var cx: float = floorf((lane + 0.5) * lane_w)
		var nw: float = floorf(lane_w * (0.78 if is_hold else 0.74))
		var nh := 30.0 if is_hold else 26.0
		var nrect := Rect2(floorf(cx - nw * 0.5), floorf(ny - nh * 0.5), nw, nh)

		if _note_sheet != null:
			if not is_missed:
				draw_rect(nrect.grow(3.0), Color(lane_col.r, lane_col.g, lane_col.b, 0.28), true)
			var src_row := 16.0 if is_hold else 0.0
			var src_rect := Rect2(float(lane * 32), src_row, 32.0, 16.0)
			var mod_col := Color(0.42, 0.36, 0.50, 0.52) if is_missed else Color.WHITE
			draw_texture_rect_region(_note_sheet, nrect, src_rect, mod_col)
		else:
			if is_missed:
				lane_col = Color("#6B5A7A", 0.45)
			else:
				draw_rect(nrect.grow(3.5), Color(lane_col.r, lane_col.g, lane_col.b, 0.30), true)
			draw_rect(nrect, lane_col, true)
			draw_rect(Rect2(nrect.position.x + 4, nrect.position.y + 3, nrect.size.x - 8, 5.0), Color(1, 1, 1, 0.58), true)
			var border_col := Color("#FFE066", 0.95) if (is_hold and not is_missed) else Color("#FFF5FA", 0.85 if not is_missed else 0.3)
			draw_rect(nrect, border_col, false, 2.5 if is_hold else 2.0)

		if _font != null and not is_missed:
			var glyph: String = "HOLD" if is_hold else LANE_ARROWS[lane]
			var fsz := 11 if is_hold else 14
			var aw := _font.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			draw_string(_font, Vector2(cx - aw * 0.5 + 1.0, ny + (4.5 if is_hold else 5.5) + 1.0), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1, 1, 1, 0.45))
			draw_string(_font, Vector2(cx - aw * 0.5, ny + (4.5 if is_hold else 5.5)), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, glyph_col)

	# Pass 3: Themed Pixel-Art Hit-Burst Particles!
	for burst in _hit_bursts:
		_draw_themed_hit_burst(burst, lane_w, hit_y)

	# Frenzy Mode milestone shockwave sweep (at 100, 200, 300, ...)
	if _frenzy_flash > 0.03:
		var sweep_prog := 1.0 - _frenzy_flash
		var wave_y := hit_y - sweep_prog * (hit_y + 24.0)
		draw_rect(Rect2(0, wave_y - 6.0, w, 12.0), Color(frenzy_col.r, frenzy_col.g, frenzy_col.b, 0.58 * _frenzy_flash), true)
		draw_rect(Rect2(0, wave_y - 2.0, w, 4.0), Color(1.0, 1.0, 1.0, 0.72 * _frenzy_flash), true)

	# Dramatic 808 DROP! banner flash on Hacker Hip-Hop bass drops
	if _font != null and _drop_flash > 0.05:
		var drop_txt := ">>> 808 DROP! <<<"
		var dw := _font.get_string_size(drop_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var dy := 54.0 + (1.0 - _drop_flash) * 14.0
		draw_rect(Rect2(0, hit_y - 4.0 - (1.0 - _drop_flash) * 24.0, w, 8.0), Color("#FF4D6D", 0.55 * _drop_flash), true)
		draw_string(_font, Vector2(w * 0.5 - dw * 0.5 + 2, dy + 2), drop_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0, 0, 0, _drop_flash * 0.7))
		draw_string(_font, Vector2(w * 0.5 - dw * 0.5, dy), drop_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#FF4D6D", _drop_flash))

	# Frenzy Mode milestone banner pill (100, 200, 300, ... streak)
	if _font != null and _frenzy_banner_age < 1.65 and _frenzy_banner_text != "":
		var ft := clampf(_frenzy_banner_age / 1.65, 0.0, 1.0)
		var fa := 1.0 - pow(ft, 2.4)
		var slide_y := 52.0 - minf(1.0, _frenzy_banner_age * 7.0) * 6.0
		var fw := _font.get_string_size(_frenzy_banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		var fsub_w := _font.get_string_size(_frenzy_banner_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var box_w := maxf(fw, fsub_w) + 34.0
		var fpill := Rect2(w * 0.5 - box_w * 0.5, slide_y, box_w, 46.0)
		var fcol := get_frenzy_color()
		draw_rect(fpill, Color(0.09, 0.04, 0.16, 0.90 * fa), true)
		draw_rect(fpill, Color(fcol.r, fcol.g, fcol.b, 0.96 * fa), false, 3.0)
		draw_rect(fpill.grow(-3.0), Color(1.0, 1.0, 1.0, 0.40 * fa), false, 1.0)
		draw_string(_font, Vector2(w * 0.5 - fw * 0.5 + 1.0, slide_y + 22.0), _frenzy_banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0, 0, 0, 0.75 * fa))
		draw_string(_font, Vector2(w * 0.5 - fw * 0.5, slide_y + 21.0), _frenzy_banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(fcol.r, fcol.g, fcol.b, fa))
		draw_string(_font, Vector2(w * 0.5 - fsub_w * 0.5, slide_y + 38.0), _frenzy_banner_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.96, 0.88, fa))

	# Floating judgment text & combo inside highway
	if _font != null and _popup_age < 0.72 and _popup_text != "":
		var pt := clampf(_popup_age / 0.72, 0.0, 1.0)
		var py := hit_y - 88.0 - pt * 22.0
		var col := _popup_color
		col.a = 1.0 - pow(pt, 2.0)
		var psize := 24 if (_popup_text == "PERFECT!" or _popup_text == "HOLD PERFECT!") else 20
		var pw := _font.get_string_size(_popup_text, HORIZONTAL_ALIGNMENT_LEFT, -1, psize).x
		draw_string(_font, Vector2(w * 0.5 - pw * 0.5 + 2, py + 2), _popup_text, HORIZONTAL_ALIGNMENT_LEFT, -1, psize, Color(0, 0, 0, col.a * 0.75))
		draw_string(_font, Vector2(w * 0.5 - pw * 0.5, py), _popup_text, HORIZONTAL_ALIGNMENT_LEFT, -1, psize, col)

		if _combo >= 2:
			var combo_txt := ("%dx COMBO • 2X!" % _combo) if _frenzy_active else ("%dx COMBO" % _combo)
			var cw := _font.get_string_size(combo_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			var ccol := Color(frenzy_col.r, frenzy_col.g, frenzy_col.b, col.a) if _frenzy_active else Color("#FFF5FA", col.a)
			draw_string(_font, Vector2(w * 0.5 - cw * 0.5 + 1, py + 25.0), combo_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0, 0, 0, col.a * 0.7))
			draw_string(_font, Vector2(w * 0.5 - cw * 0.5, py + 24.0), combo_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ccol)

	# Brief speed-change feedback pill at top of highway
	if _font != null and _speed_banner_age < 1.15 and _speed_banner_text != "":
		var st := clampf(_speed_banner_age / 1.15, 0.0, 1.0)
		var sa := 1.0 - pow(st, 2.2)
		var sw := _font.get_string_size(_speed_banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		var pill := Rect2(w * 0.5 - sw * 0.5 - 14.0, 14.0, sw + 28.0, 28.0)
		draw_rect(pill, Color(0.08, 0.05, 0.16, 0.86 * sa), true)
		draw_rect(pill, Color("#FFE066", 0.9 * sa), false, 2.0)
		draw_string(_font, Vector2(w * 0.5 - sw * 0.5, 33.5), _speed_banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#FFE066", sa))


func _draw_themed_hit_burst(burst: Dictionary, lane_w: float, hit_y: float) -> void:
	var lane: int = int(burst["lane"])
	var age: float = float(burst["age"])
	var t := clampf(age / 0.34, 0.0, 1.0)
	var cx: float = floorf((lane + 0.5) * lane_w)
	var strong: bool = bool(burst["strong"])
	var bcol: Color = burst["color"]
	var alpha := (1.0 - t) * 0.94
	bcol.a = alpha
	var p := 4.0 # Crisp 4px pixel unit
	var spread := lerpf(10.0, 58.0 if strong else 40.0, t)

	match _particle_style:
		"mecha_spark":
			# Crisp expanding mecha targeting diamond/square + 8 cyan/gold pixel sparks
			var r_sq: float = floorf(lerpf(14.0, 44.0 if strong else 32.0, t))
			draw_rect(Rect2(cx - r_sq, hit_y - r_sq * 0.55, r_sq * 2.0, r_sq * 1.1), bcol, false, 3.0)
			for k in range(8):
				var ang := float(k) * (TAU / 8.0) + 0.35
				var px: float = floorf((cx + cos(ang) * spread) / p) * p
				var py: float = floorf((hit_y + sin(ang) * spread * 0.72) / p) * p
				var sc := Color("#52F5FF", alpha) if k % 2 == 0 else Color("#FFE45C", alpha)
				draw_rect(Rect2(px, py, p * (2.0 if strong else 1.0), p), sc, true)
		"steam_heart":
			# Rising cozy pixel steam puffs & tiny pixel hearts
			for k in range(6):
				var side := (float(k) - 2.5) * 14.0 * t
				var rise := -lerpf(6.0, 48.0 if strong else 34.0, t) - float(k % 3) * 6.0
				var px: float = floorf((cx + side) / p) * p
				var py: float = floorf((hit_y + rise) / p) * p
				if k % 2 == 0:
					# Tiny pixel heart
					var hc := Color("#FF8578", alpha) if strong else Color("#FFB85C", alpha)
					draw_rect(Rect2(px - p, py, p, p), hc, true)
					draw_rect(Rect2(px + p, py, p, p), hc, true)
					draw_rect(Rect2(px - p, py + p, p * 3.0, p), hc, true)
					draw_rect(Rect2(px, py + p * 2.0, p, p), hc, true)
				else:
					draw_rect(Rect2(px, py, p * 2.0, p * 2.0), Color("#FFF5E1", alpha * 0.8), true)
		"sakura_petal":
			# Fluttering 5-pixel pink & white sakura petals spiraling outward
			for k in range(8 if strong else 5):
				var ang := float(k) * (TAU / (8.0 if strong else 5.0)) + t * 1.4
				var px: float = floorf((cx + cos(ang) * spread) / p) * p
				var py: float = floorf((hit_y + sin(ang) * spread * 0.75 - t * 14.0) / p) * p
				var pc := Color("#FFD6EC", alpha) if k % 2 == 0 else Color("#FF85B8", alpha)
				draw_rect(Rect2(px, py, p * 2.0, p), pc, true)
				draw_rect(Rect2(px + p, py + p, p, p), Color("#FFF5FA", alpha), true)
		"music_note":
			# Golden pixel eighth-notes & 4-point baroque candlelight stars
			var r_box: float = floorf(lerpf(14.0, 40.0 if strong else 28.0, t))
			draw_rect(Rect2(cx - r_box, hit_y - r_box * 0.5, r_box * 2.0, r_box), Color("#FFE580", alpha * 0.7), false, 2.0)
			for k in range(6):
				var ang := float(k) * (TAU / 6.0)
				var px: float = floorf((cx + cos(ang) * spread * 0.85) / p) * p
				var py: float = floorf((hit_y + sin(ang) * spread * 0.60 - t * 18.0) / p) * p
				var gc := Color("#FFE580", alpha) if k % 2 == 0 else Color("#FFF8E0", alpha)
				draw_rect(Rect2(px, py + p * 2.0, p * 2.0, p), gc, true)
				draw_rect(Rect2(px + p, py, p, p * 2.0), gc, true)
				draw_rect(Rect2(px + p * 2.0, py, p, p), gc, true)
		"hex_glitch":
			# Razor-sharp neon green/crimson CRT hex shards + horizontal glitch bar
			var bar_w := lerpf(lane_w * 0.6, lane_w * 1.35, t)
			draw_rect(Rect2(cx - bar_w * 0.5, floorf(hit_y) - p * 0.5, bar_w, p), Color("#39FF88", alpha * 0.85), true)
			for k in range(8):
				var ang := float(k) * (TAU / 8.0)
				var px: float = floorf((cx + cos(ang) * spread * 1.05) / p) * p
				var py: float = floorf((hit_y + sin(ang) * spread * 0.75) / p) * p
				var hc := Color("#FF4D6D", alpha) if k % 2 == 0 else Color("#39FF88", alpha)
				draw_rect(Rect2(px, py, p * (2.0 if k % 3 == 0 else 1.0), p), hc, true)
		_:
			var radius := lerpf(16.0, 56.0 if strong else 42.0, t)
			draw_arc(Vector2(cx, hit_y), radius, 0.0, TAU, 24, bcol, 3.5 * (1.0 - t * 0.5), true)

	# Extra Frenzy Mode golden/prismatic 4-point pixel star burst
	if bool(burst.get("frenzy", false)):
		var fcol := get_frenzy_color()
		fcol.a = alpha * 0.92
		var fspread := lerpf(16.0, 68.0, t)
		for k in range(4):
			var ang := float(k) * (TAU / 4.0) + 0.78 + t * 1.2
			var px: float = floorf((cx + cos(ang) * fspread) / p) * p
			var py: float = floorf((hit_y + sin(ang) * fspread * 0.75) / p) * p
			draw_rect(Rect2(px - p, py, p * 3.0, p), fcol, true)
			draw_rect(Rect2(px, py - p, p, p * 3.0), Color(1.0, 0.98, 0.85, alpha), true)


func _build_chart(
	confidant_id: String,
	rank: int,
	bpm: float,
	total_bars: int,
	drop_beats: Array[float]
) -> Array[Dictionary]:
	# Deterministic musical 2-minute chart builder tailored per Confidant & Rank (1..5),
	# featuring Tap Notes, glowing Hold Notes, hold-while-tapping patterns, chords, and Hacker Drops.
	var beat_sec := 60.0 / bpm
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s_rank_%d_v2" % [confidant_id, rank])

	var chart: Array[Dictionary] = []
	var lane_busy_until: Array[float] = [-10.0, -10.0, -10.0, -10.0]
	var prev_lane: int = 0

	var drop_map: Dictionary = {}
	for db in drop_beats:
		drop_map[int(round(db))] = true

	var add_note := func(b: float, lane: int, hold_b: float = 0.0) -> bool:
		var clamped_lane := clampi(lane, 0, LANE_COUNT - 1)
		if b < lane_busy_until[clamped_lane]:
			return false
		chart.append({
			"beat": b,
			"time": b * beat_sec,
			"hold_beats": hold_b,
			"end_time": (b + hold_b) * beat_sec,
			"lane": clamped_lane,
			"hit": false,
			"missed": false,
			"holding": false,
			"hold_completed": false,
			"hold_failed": false,
			"hold_tick_acc": 0.0
		})
		lane_busy_until[clamped_lane] = b + hold_b + (0.45 if hold_b > 0.0 else 0.22)
		return true

	# Start playing after 2-bar warm-up intro (bar 2 -> beat 8), end cleanly 2 bars before outro finishes
	var start_bar := 4 if confidant_id == "hacker" else 2
	var end_bar := maxi(start_bar + 4, total_bars - 2)

	for bar in range(start_bar, end_bar):
		var b0 := float(bar * 4)
		var frac := float(bar) / float(total_bars)
		var is_chorus := (frac >= 0.32 and frac < 0.54) or (frac >= 0.78)
		var is_bridge := (frac >= 0.70 and frac < 0.78)

		# Special Hacker 808 Drop choreography!
		if confidant_id == "hacker":
			var is_drop_bar := drop_map.has(int(b0))
			var next_is_drop := drop_map.has(int(b0 + 4.0))
			if is_drop_bar:
				# Massive double-note drop impact or hold-slam right on the 808 drop!
				var drop_hold := 1.5 if (rank >= 2 and bar % 2 == 0) else 0.0
				add_note.call(b0, 0, drop_hold)
				add_note.call(b0, 3, drop_hold)
				if drop_hold == 0.0:
					add_note.call(b0 + 0.75, 1, 0.0)
					add_note.call(b0 + 1.5, 2, 0.0)
				else:
					add_note.call(b0 + 1.0, 2, 0.0)
				add_note.call(b0 + 2.0, 1, 0.0)
				add_note.call(b0 + 2.5, 2, 0.0)
				if rank >= 3:
					add_note.call(b0 + 3.0, 3, 0.0)
					add_note.call(b0 + 3.5, 0, 0.0)
				else:
					add_note.call(b0 + 3.0, 3, 0.0)
				prev_lane = 2
				continue

			# Leave crisp pre-drop tension silence right before next bar's drop!
			if next_is_drop:
				add_note.call(b0, prev_lane, 1.5)
				add_note.call(b0 + 2.0, (prev_lane + 2) % 4, 1.0)
				continue

		# Bridge bars: expressive long Hold Notes (classic rhythm-game breather!)
		if is_bridge:
			var l1 := bar % 4
			var l2 := (l1 + 2) % 4
			add_note.call(b0, l1, 2.0)
			if rank >= 3:
				add_note.call(b0 + 1.0, (l1 + 1) % 4, 0.0)
			add_note.call(b0 + 2.0, l2, 1.5)
			prev_lane = l2
			continue

		# Build rank-scaled rhythm pattern for this bar
		var steps: Array = []
		if rank == 1:
			steps = [0.0, 1.0, 2.0, 3.0] if is_chorus else [0.0, 2.0]
		elif rank == 2:
			steps = [0.0, 1.0, 2.0, 2.5, 3.0] if is_chorus else [0.0, 1.0, 2.0, 3.0]
		elif rank == 3:
			steps = [0.0, 0.5, 1.0, 2.0, 2.5, 3.0] if is_chorus else [0.0, 1.0, 1.5, 2.0, 3.0]
		elif rank == 4:
			steps = [0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5] if is_chorus else [0.0, 0.75, 1.5, 2.0, 2.75, 3.5]
		else:
			# Rank 5 MAX Encore!
			steps = [0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5] if is_chorus else [0.0, 0.5, 1.0, 2.0, 2.5, 3.0, 3.5]

		# Character-themed phrasing tweaks
		if confidant_id == "mom" and rank <= 2 and not is_chorus:
			steps = [0.0, 1.0, 2.0]
		elif confidant_id == "client" and rank >= 3 and not is_chorus:
			steps = [0.0, 0.75, 1.5, 2.0, 3.0, 3.5]

		var hold_chance := 0.22 if is_chorus else 0.16
		var chord_chance := 0.0 if rank == 1 else (0.10 if rank == 2 else (0.18 if rank == 3 else (0.26 if rank == 4 else 0.34)))

		for s_idx in range(steps.size()):
			var off: float = float(steps[s_idx])
			var beat_pos := b0 + off

			# Smooth musical lane contour (stepwise motion with occasional jumps)
			var delta_lane: int = rng.randi_range(-1, 1)
			if delta_lane == 0:
				delta_lane = 1 if rng.randf() < 0.5 else -1
			var lane := (prev_lane + delta_lane + LANE_COUNT) % LANE_COUNT
			if beat_pos < lane_busy_until[lane]:
				# Pick a free lane for clean hold-while-tapping playability!
				for alt in range(LANE_COUNT):
					var cand := (lane + alt) % LANE_COUNT
					if beat_pos >= lane_busy_until[cand]:
						lane = cand
						break

			# Decide if this beat becomes a Hold Note!
			var make_hold := (
				(off == 0.0 or off == 2.0)
				and rng.randf() < hold_chance
				and (bar < end_bar - 1)
			)
			var hold_len := 0.0
			if make_hold:
				if is_chorus and rank >= 3 and off == 0.0:
					hold_len = 2.0 if rng.randf() < 0.65 else 3.0
				else:
					hold_len = 1.0 if rng.randf() < 0.55 else 1.5

			if add_note.call(beat_pos, lane, hold_len):
				prev_lane = lane
				# Add harmonious 2-note chord on strong beats (Ranks 2-5)
				if hold_len == 0.0 and (off == 0.0 or off == 2.0) and is_chorus and rng.randf() < chord_chance:
					var partner_lane := (lane + 2) % LANE_COUNT
					if beat_pos >= lane_busy_until[partner_lane]:
						add_note.call(beat_pos, partner_lane, 0.0)

	# Sort chronologically by time for crisp rendering & hit lookup
	chart.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(float(a["time"]), float(b["time"])):
			return int(a["lane"]) < int(b["lane"])
		return float(a["time"]) < float(b["time"])
	)
	return chart
