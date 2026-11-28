extends Control

# Animated midnight-indigo lo-fi anime developer background with bokeh lights, starlight, and drifting diamond motes.

var _motes: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _bokeh: Array[Dictionary] = []
var _time: float = 0.0
var _initialized: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_init_particles()


func _init_particles() -> void:
	if _initialized:
		return
	_initialized = true

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261129

	var mote_colors := [
		Color("#7CD8FF", 0.34),
		Color("#66E6B8", 0.28),
		Color("#A6B8FF", 0.30),
		Color("#FFE082", 0.26)
	]
	for i in range(16):
		var c: Color = mote_colors[i % mote_colors.size()]
		c.a = rng.randf_range(0.20, 0.44)
		_motes.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"size": rng.randf_range(3.5, 7.5),
			"speed": rng.randf_range(0.010, 0.026),
			"drift": rng.randf_range(-0.008, 0.008),
			"phase": rng.randf_range(0.0, TAU),
			"rot": rng.randf_range(0.0, TAU),
			"rot_speed": rng.randf_range(-0.9, 0.9),
			"color": c
		})

	for i in range(24):
		var col := Color("#C9F0FF") if i % 2 == 0 else Color("#FFE9B8")
		_sparkles.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"size": rng.randf_range(2.5, 6.0),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(1.4, 2.8),
			"color": col
		})

	var bokeh_colors := [
		Color("#4C8DFF", 0.08),
		Color("#66E6B8", 0.06),
		Color("#7C68FF", 0.08),
		Color("#FFB478", 0.05)
	]
	for i in range(8):
		_bokeh.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"radius": rng.randf_range(65.0, 145.0),
			"color": bokeh_colors[i % bokeh_colors.size()]
		})


func _process(delta: float) -> void:
	_time += delta
	for m in _motes:
		m["y"] = fmod(m["y"] - m["speed"] * delta + 1.08, 1.08)
		m["x"] = fmod(m["x"] + m["drift"] * delta + sin(_time * 1.1 + m["phase"]) * 0.005 * delta + 1.0, 1.0)
		m["rot"] += m["rot_speed"] * delta
	queue_redraw()


func _draw() -> void:
	var sz := size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return

	# Vertical midnight-indigo lo-fi gradient bands
	var top_col := Color("#11172E")
	var mid_col := Color("#1B2445")
	var bot_col := Color("#242D54")
	var bands := 12
	var band_h := sz.y / float(bands)
	for i in range(bands):
		var t := float(i) / float(bands - 1)
		var col := top_col.lerp(mid_col, t * 2.0) if t < 0.5 else mid_col.lerp(bot_col, (t - 0.5) * 2.0)
		draw_rect(Rect2(0.0, i * band_h, sz.x, band_h + 2.0), col, true)

	# Soft city-night bokeh glows
	for b in _bokeh:
		draw_circle(Vector2(b["x"] * sz.x, b["y"] * sz.y), b["radius"], b["color"])

	# Twinkling 4-point starlight sparkles
	for s in _sparkles:
		var pulse := 0.25 + 0.75 * (0.5 + 0.5 * sin(_time * s["speed"] + s["phase"]))
		var pos := Vector2(s["x"] * sz.x, s["y"] * sz.y)
		var r: float = s["size"] * (0.7 + 0.3 * pulse)
		var col: Color = s["color"]
		col.a = 0.70 * pulse
		_draw_sparkle(pos, r, col)

	# Drifting geometric light motes (cool lo-fi developer ambiance)
	for m in _motes:
		var pos := Vector2(m["x"] * sz.x, (m["y"] - 0.04) * sz.y)
		_draw_mote(pos, m["size"], m["rot"], m["color"])


func _draw_sparkle(center: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -r),
		center + Vector2(r * 0.26, -r * 0.26),
		center + Vector2(r, 0),
		center + Vector2(r * 0.26, r * 0.26),
		center + Vector2(0, r),
		center + Vector2(-r * 0.26, r * 0.26),
		center + Vector2(-r, 0),
		center + Vector2(-r * 0.26, -r * 0.26)
	])
	draw_colored_polygon(pts, col)


func _draw_mote(center: Vector2, r: float, angle: float, col: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(0, -r),
		Vector2(r * 0.65, 0),
		Vector2(0, r),
		Vector2(-r * 0.65, 0)
	])
	var rotated := PackedVector2Array()
	for pt in pts:
		rotated.append(center + pt.rotated(angle))
	draw_colored_polygon(rotated, col)
