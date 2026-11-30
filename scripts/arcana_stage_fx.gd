extends Control

# Persona-inspired dramatic animated backdrop for First Confidant Awakening & MAX Rank ceremonies.

var accent_color: Color = Color("#FF85B8")
var is_max_mode: bool = false
var _time: float = 0.0
var _stars: Array[Dictionary] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7772026
	for i in range(36):
		_stars.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"size": rng.randf_range(2.5, 7.5),
			"speed": rng.randf_range(0.02, 0.06),
			"phase": rng.randf_range(0.0, TAU)
		})


func configure(accent: Color, max_mode: bool) -> void:
	accent_color = accent
	is_max_mode = max_mode
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	for s in _stars:
		s["y"] = fmod(float(s["y"]) - float(s["speed"]) * delta + 1.05, 1.05)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return

	# Deep dramatic Persona-style gradient background
	var top_col := Color("#160E28") if not is_max_mode else Color("#1D132A")
	var bot_col := accent_color.darkened(0.68) if not is_max_mode else Color("#3A2510").lerp(accent_color.darkened(0.55), 0.45)
	var bands := 10
	var bh := h / float(bands)
	for i in range(bands):
		var t := float(i) / float(bands - 1)
		draw_rect(Rect2(0, i * bh, w, bh + 2.0), top_col.lerp(bot_col, t), true)

	# Bold diagonal Persona-style dynamic stripes sweeping across the background
	var stripe_col := Color("#FFE066", 0.14) if is_max_mode else Color(accent_color.r, accent_color.g, accent_color.b, 0.14)
	var drift := fmod(_time * 48.0, 220.0)
	for idx in range(-3, 9):
		var sx := idx * 220.0 + drift
		var poly := PackedVector2Array([
			Vector2(sx, 0),
			Vector2(sx + 68.0, 0),
			Vector2(sx - 180.0, h),
			Vector2(sx - 248.0, h)
		])
		draw_colored_polygon(poly, stripe_col)

	# Rotating radial sunburst rays behind the Tarot/Arcana card
	var center := Vector2(w * 0.5, h * 0.48)
	var ray_count := 16 if is_max_mode else 12
	var ray_len := maxf(w, h) * 0.65
	var base_rot := _time * (0.28 if is_max_mode else 0.16)
	for i in range(ray_count):
		var a0 := base_rot + (float(i) / float(ray_count)) * TAU
		var half_w := (0.085 if is_max_mode else 0.06)
		var rcol := Color("#FFE066", 0.11 if i % 2 == 0 else 0.05) if is_max_mode else Color(accent_color.r, accent_color.g, accent_color.b, 0.10 if i % 2 == 0 else 0.04)
		var tri := PackedVector2Array([
			center,
			center + Vector2(cos(a0 - half_w), sin(a0 - half_w)) * ray_len,
			center + Vector2(cos(a0 + half_w), sin(a0 + half_w)) * ray_len
		])
		draw_colored_polygon(tri, rcol)

	# Sacred geometric Tarot halo circles rotating around the center
	var halo_col := Color("#FFE066", 0.55) if is_max_mode else Color(accent_color.r, accent_color.g, accent_color.b, 0.48)
	var r1 := minf(w, h) * 0.34
	var r2 := minf(w, h) * 0.39
	draw_arc(center, r1, 0.0, TAU, 48, halo_col, 2.2, true)
	draw_arc(center, r2, base_rot * 1.4, base_rot * 1.4 + PI * 1.35, 36, halo_col.lightened(0.25), 3.0, true)
	draw_arc(center, r2 + 12.0, -base_rot * 1.2, -base_rot * 1.2 + PI * 1.1, 32, Color("#FFF5FA", 0.32), 1.8, true)

	# Drifting Persona starlight diamonds
	for s in _stars:
		var pulse := 0.4 + 0.6 * (0.5 + 0.5 * sin(_time * 2.8 + float(s["phase"])))
		var p := Vector2(float(s["x"]) * w, float(s["y"]) * h)
		var rad := float(s["size"]) * (0.75 + 0.35 * pulse)
		var scol := Color("#FFE680", 0.75 * pulse) if is_max_mode else Color("#FFF5FA", 0.65 * pulse)
		var pts := PackedVector2Array([
			p + Vector2(0, -rad),
			p + Vector2(rad * 0.32, -rad * 0.32),
			p + Vector2(rad, 0),
			p + Vector2(rad * 0.32, rad * 0.32),
			p + Vector2(0, rad),
			p + Vector2(-rad * 0.32, rad * 0.32),
			p + Vector2(-rad, 0),
			p + Vector2(-rad * 0.32, -rad * 0.32)
		])
		draw_colored_polygon(pts, scol)
