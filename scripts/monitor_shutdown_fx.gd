extends Control

signal transition_finished

# Procedural CRT glitch + monitor shutdown overlay for Hunger / Energy / Sanity Game Overs,
# plus smooth fade-out for relationship Game Overs and Day-7 Endings.

var _mode: String = "idle" # idle, glitch, collapse_v, collapse_h, dot_fade, fade_out
var _elapsed: float = 0.0
var _phase_duration: float = 0.0
var _reason_id: String = ""
var _shake_target: Control = null
var _shake_origin: Vector2 = Vector2.ZERO
var _glitch_slices: Array[Dictionary] = []
var _alert_text: String = ""
var _accent_col: Color = Color("#FF5555")
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_rng.randomize()


func play_monitor_shutdown(reason_id: String, shake_target: Control = null) -> void:
	_reason_id = reason_id
	_shake_target = shake_target
	if _shake_target != null:
		_shake_origin = _shake_target.position

	match reason_id:
		"GAMEOVER_HUNGER":
			_alert_text = "CRITICAL VITALS // LOW GLUCOSE"
			_accent_col = Color("#FFB478")
		"GAMEOVER_ENERGY":
			_alert_text = "POWER LOSS // SYSTEM SHUTDOWN"
			_accent_col = Color("#7CD8FF")
		"GAMEOVER_SANITY":
			_alert_text = "ERR_0x404 // SIGNAL CORRUPTED"
			_accent_col = Color("#FF4D6D")
		_:
			_alert_text = "SIGNAL LOST"
			_accent_col = Color("#FF5555")

	visible = true
	_mode = "glitch"
	_elapsed = 0.0
	_phase_duration = 0.78
	_rebuild_glitch_slices()
	queue_redraw()


func play_smooth_fade(duration: float = 0.45) -> void:
	_shake_target = null
	visible = true
	_mode = "fade_out"
	_elapsed = 0.0
	_phase_duration = maxf(0.1, duration)
	queue_redraw()


func _process(delta: float) -> void:
	if _mode == "idle":
		return

	_elapsed += delta
	var t := clampf(_elapsed / maxf(0.001, _phase_duration), 0.0, 1.0)

	match _mode:
		"glitch":
			_rebuild_glitch_slices()
			if _shake_target != null:
				var mag := lerpf(4.0, 12.0, t)
				_shake_target.position = _shake_origin + Vector2(_rng.randf_range(-mag, mag), _rng.randf_range(-mag * 0.6, mag * 0.6))
			if t >= 1.0:
				if _shake_target != null:
					_shake_target.position = _shake_origin
				_mode = "collapse_v"
				_elapsed = 0.0
				_phase_duration = 0.28
		"collapse_v":
			if t >= 1.0:
				_mode = "collapse_h"
				_elapsed = 0.0
				_phase_duration = 0.20
		"collapse_h":
			if t >= 1.0:
				_mode = "dot_fade"
				_elapsed = 0.0
				_phase_duration = 0.30
		"dot_fade":
			if t >= 1.0:
				_finish()
				return
		"fade_out":
			if t >= 1.0:
				_finish()
				return

	queue_redraw()


func _finish() -> void:
	if _shake_target != null:
		_shake_target.position = _shake_origin
	_mode = "idle"
	transition_finished.emit()


func _rebuild_glitch_slices() -> void:
	_glitch_slices.clear()
	var slice_count := 16 if _reason_id == "GAMEOVER_SANITY" else 10
	var palette := [
		_accent_col,
		Color("#FF3864"),
		Color("#7CD8FF"),
		Color("#C59BFF"),
		Color("#FFF5FA")
	]
	for _i in range(slice_count):
		var col: Color = palette[_rng.randi() % palette.size()]
		col.a = _rng.randf_range(0.16, 0.58)
		_glitch_slices.append({
			"y": _rng.randf(),
			"h": _rng.randf_range(0.008, 0.055),
			"x": _rng.randf_range(-0.08, 0.25),
			"w": _rng.randf_range(0.35, 1.05),
			"color": col
		})


func _draw() -> void:
	var sz := size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return

	var t := clampf(_elapsed / maxf(0.001, _phase_duration), 0.0, 1.0)

	match _mode:
		"glitch":
			# Flickering tinted static wash + CRT scanlines
			var flicker := 0.14 + 0.22 * t + (_rng.randf() * 0.14)
			draw_rect(Rect2(Vector2.ZERO, sz), Color(0.05, 0.02, 0.09, flicker), true)

			var y := 0.0
			while y < sz.y:
				draw_rect(Rect2(0.0, y, sz.x, 2.0), Color(0.0, 0.0, 0.0, 0.24), true)
				y += 6.0

			# Horizontal chromatic tear bars
			for s in _glitch_slices:
				var r := Rect2(s["x"] * sz.x, s["y"] * sz.y, s["w"] * sz.x, s["h"] * sz.y)
				draw_rect(r, s["color"], true)

			# Flashing warning banner strip near center
			if int(_elapsed * 18.0) % 2 == 0:
				var strip_h := 46.0
				var strip_y := (sz.y - strip_h) * 0.5 + _rng.randf_range(-6.0, 6.0)
				draw_rect(Rect2(0.0, strip_y, sz.x, strip_h), Color(0.06, 0.02, 0.10, 0.86), true)
				draw_rect(Rect2(0.0, strip_y, sz.x, 3.0), _accent_col, true)
				draw_rect(Rect2(0.0, strip_y + strip_h - 3.0, sz.x, 3.0), _accent_col, true)
				var font := ThemeDB.fallback_font
				if font != null:
					draw_string(font, Vector2(0.0, strip_y + 30.0), _alert_text, HORIZONTAL_ALIGNMENT_CENTER, sz.x, 20, _accent_col.lightened(0.2))

		"collapse_v":
			# Classic CRT monitor vertical collapse into glowing center horizontal line
			var eased := 1.0 - pow(1.0 - t, 3.0)
			var open_h := lerpf(sz.y, 4.0, eased)
			var shutter_h := maxf(0.0, (sz.y - open_h) * 0.5)
			draw_rect(Rect2(0.0, 0.0, sz.x, shutter_h), Color.BLACK, true)
			draw_rect(Rect2(0.0, sz.y - shutter_h, sz.x, shutter_h), Color.BLACK, true)
			# Bright phosphor flash inside shrinking slit
			var glow_a := lerpf(0.25, 0.95, eased)
			draw_rect(Rect2(0.0, shutter_h, sz.x, open_h), Color("#FFF5FA", glow_a), true)
			draw_rect(Rect2(0.0, shutter_h - 3.0, sz.x, open_h + 6.0), Color(_accent_col, 0.45 * eased), true)

		"collapse_h":
			# Horizontal beam collapses into a bright center phosphor dot
			var eased := t * t
			draw_rect(Rect2(Vector2.ZERO, sz), Color.BLACK, true)
			var beam_w := lerpf(sz.x, 8.0, eased)
			var beam_h := lerpf(5.0, 8.0, eased)
			var bx := (sz.x - beam_w) * 0.5
			var by := (sz.y - beam_h) * 0.5
			draw_rect(Rect2(bx - 6.0, by - 4.0, beam_w + 12.0, beam_h + 8.0), Color(_accent_col, 0.5), true)
			draw_rect(Rect2(bx, by, beam_w, beam_h), Color("#FFFFFF", 0.98), true)

		"dot_fade":
			# Phosphor dot fades out into total black silence
			draw_rect(Rect2(Vector2.ZERO, sz), Color.BLACK, true)
			var dot_a := clampf(1.0 - (t * 2.2), 0.0, 1.0)
			if dot_a > 0.01:
				var center := sz * 0.5
				draw_circle(center, 14.0 * dot_a, Color(_accent_col, dot_a * 0.55))
				draw_circle(center, 5.0 * dot_a, Color(1.0, 1.0, 1.0, dot_a))

		"fade_out":
			draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.02, 0.06, t), true)
