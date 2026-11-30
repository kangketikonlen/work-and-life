extends Control

# Full-screen beat-reactive Pixel-Art Stage Backdrop for the Rhythm Game.
# Renders the active confidant's 8-frame looping 342x192 pixel-art sprite sheet with
# TEXTURE_FILTER_NEAREST plus 60fps pixel-snapped dynamic particles & beat pulses.

const RhythmSkinConfig := preload("res://scripts/rhythm_skin_config.gd")

const PIXEL_STEP := 4.0

var _confidant_id: String = ""
var _skin: Dictionary = {}
var _bg_sheet: Texture2D = null
var _fps: float = 6.0
var _anim_time: float = 0.0
var _frame_index: int = 0
var _beat_pulse: float = 0.0
var _drop_flash: float = 0.0
var _frenzy_active: bool = false
var _frenzy_tier: int = 0
var _frenzy_flash: float = 0.0
var _is_paused: bool = false
var _particles: Array[Dictionary] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func set_skin(confidant_id: String, bpm: float = 116.0) -> void:
	_confidant_id = confidant_id
	_skin = RhythmSkinConfig.get_skin(confidant_id)
	_bg_sheet = RhythmSkinConfig.load_pixel_texture(str(_skin.get("bg_sheet_path", "")))
	# Scale loop speed slightly with song BPM so faster tracks feel livelier!
	var base_fps := float(_skin.get("fps", 6.0))
	var bpm_scale := clampf(bpm / 116.0, 0.78, 1.38)
	_fps = base_fps * bpm_scale
	_anim_time = 0.0
	_frame_index = 0
	_beat_pulse = 0.0
	_drop_flash = 0.0
	_frenzy_active = false
	_frenzy_tier = 0
	_frenzy_flash = 0.0
	_is_paused = false
	_rebuild_particles()
	visible = true
	queue_redraw()


func clear_skin() -> void:
	_confidant_id = ""
	_skin = {}
	_bg_sheet = null
	_frenzy_active = false
	_frenzy_tier = 0
	_frenzy_flash = 0.0
	_particles.clear()
	visible = false
	queue_redraw()


func set_beat_state(beat_pulse: float, drop_flash: float = 0.0) -> void:
	_beat_pulse = clampf(beat_pulse, 0.0, 1.0)
	_drop_flash = clampf(drop_flash, 0.0, 1.0)


func set_frenzy_state(active: bool, tier: int, frenzy_flash: float = 0.0) -> void:
	_frenzy_active = active
	_frenzy_tier = tier
	_frenzy_flash = clampf(frenzy_flash, 0.0, 1.0)


func set_paused(paused: bool) -> void:
	_is_paused = paused


func get_frame_index() -> int:
	return _frame_index


func get_active_confidant() -> String:
	return _confidant_id


func _rebuild_particles() -> void:
	_particles.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("pixel_stage_%s" % _confidant_id)
	var count := 28 if _confidant_id in ["girlfriend", "hacker"] else 22
	for i in range(count):
		_particles.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"speed_x": rng.randf_range(-0.025, 0.045),
			"speed_y": rng.randf_range(0.035, 0.115),
			"phase": rng.randf_range(0.0, TAU),
			"variant": i % 4
		})


func _process(delta: float) -> void:
	if not visible or _bg_sheet == null or _is_paused:
		return

	_anim_time += delta
	_frame_index = int(floor(_anim_time * _fps)) % RhythmSkinConfig.FRAME_COUNT

	for p in _particles:
		match _confidant_id:
			"girlfriend":
				# Gently drifting & swaying sakura petals falling diagonally
				p["x"] = fmod(float(p["x"]) + (0.032 + float(p["speed_x"]) * 0.4) * delta + sin(_anim_time * 2.2 + float(p["phase"])) * 0.012 * delta + 1.0, 1.0)
				p["y"] = fmod(float(p["y"]) + (0.048 + float(p["speed_y"]) * 0.35) * delta, 1.0)
			"mom":
				# Rising warm hearth embers & curling kitchen steam motes
				p["y"] = fmod(float(p["y"]) - (0.042 + float(p["speed_y"]) * 0.35) * delta + 1.0, 1.0)
				p["x"] = fmod(float(p["x"]) + sin(_anim_time * 1.8 + float(p["phase"])) * 0.015 * delta + 1.0, 1.0)
			"raka":
				# Fast rising plasma sparks in mecha hangar
				p["y"] = fmod(float(p["y"]) - (0.085 + float(p["speed_y"]) * 0.65) * delta + 1.0, 1.0)
			"client":
				# Gracefully rising golden musical notes & candlelight sparkles
				p["y"] = fmod(float(p["y"]) - (0.036 + float(p["speed_y"]) * 0.30) * delta + 1.0, 1.0)
				p["x"] = fmod(float(p["x"]) + sin(_anim_time * 1.4 + float(p["phase"])) * 0.010 * delta + 1.0, 1.0)
			"hacker":
				# Fast falling matrix hex rain drops
				p["y"] = fmod(float(p["y"]) + (0.14 + float(p["speed_y"]) * 0.95) * delta, 1.0)

	queue_redraw()


func _snap(v: float) -> float:
	return floorf(v / PIXEL_STEP) * PIXEL_STEP


func _draw() -> void:
	if size.x < 8.0 or size.y < 8.0:
		return

	# 1) Draw crisp 8-frame pixel-art background loop (nearest-neighbor!)
	if _bg_sheet != null:
		var src := Rect2(
			float(_frame_index * RhythmSkinConfig.FRAME_WIDTH),
			0.0,
			float(RhythmSkinConfig.FRAME_WIDTH),
			float(RhythmSkinConfig.FRAME_HEIGHT)
		)
		draw_texture_rect_region(_bg_sheet, Rect2(Vector2.ZERO, size), src)

	# 2) Subtle BPM beat-reactive ambient pulse
	if _beat_pulse > 0.02:
		var rail_col: Color = _skin.get("rail_color", Color.WHITE)
		# Crisp pixel edge pulse along top & bottom frame
		var edge_a := 0.14 * _beat_pulse
		draw_rect(Rect2(0, 0, size.x, PIXEL_STEP * 3.0), Color(rail_col.r, rail_col.g, rail_col.b, edge_a), true)
		draw_rect(Rect2(0, size.y - PIXEL_STEP * 3.0, size.x, PIXEL_STEP * 3.0), Color(rail_col.r, rail_col.g, rail_col.b, edge_a), true)

	# 3) 60fps Pixel-Snapped Live Overlay Particles (authentic 4px pixel grid!)
	for p in _particles:
		var px := _snap(float(p["x"]) * size.x)
		var py := _snap(float(p["y"]) * size.y)
		var v: int = int(p["variant"])

		match _confidant_id:
			"girlfriend":
				# Fluttering 2-tone pixel sakura petals
				var c1 := Color("#FFD6EC", 0.88) if v % 2 == 0 else Color("#FF8EC4", 0.85)
				var flip := sin(_anim_time * 3.5 + float(p["phase"])) > 0.0
				draw_rect(Rect2(px, py, PIXEL_STEP * 2.0, PIXEL_STEP), c1, true)
				draw_rect(Rect2(px + (PIXEL_STEP if flip else 0.0), py + PIXEL_STEP, PIXEL_STEP, PIXEL_STEP), Color("#FFF5FA", 0.90), true)
			"mom":
				# Warm floating spice-gold sparkles & cozy hearth embers
				var pulse := 0.45 + 0.55 * absf(sin(_anim_time * 2.5 + float(p["phase"])))
				var col := Color("#FFE082", 0.72 * pulse) if v % 2 == 0 else Color("#FFB478", 0.65 * pulse)
				draw_rect(Rect2(px, py, PIXEL_STEP, PIXEL_STEP), col, true)
				if v == 0:
					draw_rect(Rect2(px - PIXEL_STEP, py, PIXEL_STEP * 3.0, PIXEL_STEP), Color(col.r, col.g, col.b, col.a * 0.45), true)
					draw_rect(Rect2(px, py - PIXEL_STEP, PIXEL_STEP, PIXEL_STEP * 3.0), Color(col.r, col.g, col.b, col.a * 0.45), true)
			"raka":
				# Rising mecha plasma sparks & vertical energy streaks
				var col := Color("#52F5FF", 0.85) if v % 2 == 0 else Color("#FFD24C", 0.82)
				var h_mult := 3.0 if _beat_pulse > 0.4 else 2.0
				draw_rect(Rect2(px, py, PIXEL_STEP, PIXEL_STEP * h_mult), col, true)
			"client":
				# Golden pixel eighth-notes & warm candlelight dust
				var gold := Color("#FFE580", 0.78)
				if v == 0 or v == 1:
					# Tiny crisp pixel eighth-note sprite
					draw_rect(Rect2(px, py + PIXEL_STEP * 2.0, PIXEL_STEP * 2.0, PIXEL_STEP), gold, true)
					draw_rect(Rect2(px + PIXEL_STEP, py, PIXEL_STEP, PIXEL_STEP * 2.0), gold, true)
					draw_rect(Rect2(px + PIXEL_STEP * 2.0, py, PIXEL_STEP, PIXEL_STEP), gold, true)
				else:
					var tw := 0.4 + 0.6 * absf(sin(_anim_time * 3.0 + float(p["phase"])))
					draw_rect(Rect2(px, py, PIXEL_STEP, PIXEL_STEP), Color("#FFF5C8", tw * 0.75), true)
			"hacker":
				# Falling crisp neon matrix pixels
				var col := Color("#39FF88", 0.78) if v != 3 else Color("#FF4D6D", 0.82)
				draw_rect(Rect2(px, py, PIXEL_STEP, PIXEL_STEP), Color("#FFFFFF", 0.80), true)
				draw_rect(Rect2(px, py - PIXEL_STEP * 2.0, PIXEL_STEP, PIXEL_STEP * 2.0), col, true)
				draw_rect(Rect2(px, py - PIXEL_STEP * 5.0, PIXEL_STEP, PIXEL_STEP * 2.0), Color(col.r, col.g, col.b, 0.35), true)

	# 4) Hacker 808 DROP! full-screen CRT horizontal pixel glitch slices
	if _confidant_id == "hacker" and _drop_flash > 0.04:
		var slices := 6
		for s_i in range(slices):
			var sy := _snap(fmod(float(s_i) * 0.17 + _anim_time * 1.9, 1.0) * size.y)
			var sh := PIXEL_STEP * (2.0 if s_i % 2 == 0 else 1.0)
			var gcol := Color("#FF4D6D", 0.34 * _drop_flash) if s_i % 2 == 0 else Color("#39FF88", 0.26 * _drop_flash)
			draw_rect(Rect2(0.0, sy, size.x, sh), gcol, true)

	# 5) Frenzy Mode full-stage aura & milestone shockwave (100, 200, 300, ... streak)
	if _frenzy_active or _frenzy_flash > 0.03:
		var fcol := Color("#FFE066")
		if _frenzy_tier >= 3:
			fcol = Color.from_hsv(fmod(_anim_time * 0.65, 1.0), 0.78, 1.0)
		elif _frenzy_tier == 2:
			fcol = Color("#FFE066").lerp(Color("#FF6EC7"), 0.5 + 0.5 * sin(_anim_time * 7.5))
		else:
			fcol = Color("#FFE066").lerp(Color("#FF9E44"), 0.5 + 0.5 * sin(_anim_time * 6.0))

		if _frenzy_active:
			var edge_w := PIXEL_STEP * 3.0
			var border_a := 0.24 + 0.20 * _beat_pulse
			var edge_col := Color(fcol.r, fcol.g, fcol.b, border_a)
			draw_rect(Rect2(0.0, 0.0, size.x, edge_w), edge_col, true)
			draw_rect(Rect2(0.0, size.y - edge_w, size.x, edge_w), edge_col, true)
			draw_rect(Rect2(0.0, 0.0, edge_w, size.y), edge_col, true)
			draw_rect(Rect2(size.x - edge_w, 0.0, edge_w, size.y), edge_col, true)

			for p in _particles:
				if int(p["variant"]) % 2 == 0:
					var px := _snap(float(p["x"]) * size.x)
					var py := _snap(float(p["y"]) * size.y)
					var tw := 0.5 + 0.5 * absf(sin(_anim_time * 6.0 + float(p["phase"])))
					var star_col := Color(fcol.r, fcol.g, fcol.b, 0.72 * tw)
					draw_rect(Rect2(px - PIXEL_STEP, py, PIXEL_STEP * 3.0, PIXEL_STEP), star_col, true)
					draw_rect(Rect2(px, py - PIXEL_STEP, PIXEL_STEP, PIXEL_STEP * 3.0), Color(1.0, 0.98, 0.85, 0.80 * tw), true)

		if _frenzy_flash > 0.03:
			draw_rect(Rect2(0.0, 0.0, size.x, size.y), Color(fcol.r, fcol.g, fcol.b, 0.14 * _frenzy_flash), true)
			for b_i in range(4):
				var sy := _snap(fmod(float(b_i) * 0.23 + (1.0 - _frenzy_flash) * 0.85, 1.0) * size.y)
				draw_rect(Rect2(0.0, sy, size.x, PIXEL_STEP * 2.0), Color(fcol.r, fcol.g, fcol.b, 0.36 * _frenzy_flash), true)
