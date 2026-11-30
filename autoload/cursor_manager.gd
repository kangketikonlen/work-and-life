extends Node

# Global stylized Anime Pastel-Twilight mouse cursor manager + subtle click-ripple FX.
# Uses hardware custom cursors via Input.set_custom_mouse_cursor() for zero input lag.

const CURSOR_SPECS := {
	"arrow": {"shape": Input.CURSOR_ARROW, "hotspot": Vector2(3, 2)},
	"hand": {"shape": Input.CURSOR_POINTING_HAND, "hotspot": Vector2(10, 2)},
	"ibeam": {"shape": Input.CURSOR_IBEAM, "hotspot": Vector2(16, 16)},
	"help": {"shape": Input.CURSOR_HELP, "hotspot": Vector2(3, 2)},
}

var _cursor_textures: Dictionary = {}
var _fx_layer: CanvasLayer = null
var _ripple_canvas: Control = null


class _ClickRippleCanvas extends Control:
	var _ripples: Array[Dictionary] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		process_mode = Node.PROCESS_MODE_ALWAYS

	func spawn_ripple(pos: Vector2, is_right: bool = false) -> void:
		var col := Color("#7CD8FF") if is_right else Color("#FF85B8")
		_ripples.append({"pos": pos, "age": 0.0, "dur": 0.24, "color": col})
		if _ripples.size() > 10:
			_ripples.remove_at(0)
		queue_redraw()

	func _process(delta: float) -> void:
		if _ripples.is_empty():
			return
		for i in range(_ripples.size() - 1, -1, -1):
			_ripples[i]["age"] = float(_ripples[i]["age"]) + delta
			if float(_ripples[i]["age"]) >= float(_ripples[i]["dur"]):
				_ripples.remove_at(i)
		queue_redraw()

	func _draw() -> void:
		for r in _ripples:
			var t := clampf(float(r["age"]) / maxf(0.01, float(r["dur"])), 0.0, 1.0)
			var ease_t := 1.0 - pow(1.0 - t, 2.2)
			var pos: Vector2 = r["pos"]
			var col: Color = r["color"]
			var alpha := (1.0 - t) * 0.80
			var radius := lerpf(4.0, 19.0, ease_t)
			draw_arc(pos, radius, 0.0, TAU, 24, Color(col.r, col.g, col.b, alpha), 2.2 * (1.0 - t * 0.4), true)
			if t < 0.55:
				var inner_a := (1.0 - t / 0.55) * 0.55
				draw_circle(pos, lerpf(3.0, 8.0, t / 0.55), Color(1.0, 0.96, 0.98, inner_a))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_all_cursors()
	_apply_cursors()
	_mount_ripple_layer()


func _build_all_cursors() -> void:
	for key in CURSOR_SPECS.keys():
		var svg := _get_cursor_svg(key)
		if svg == "":
			continue
		var img := Image.new()
		var err := img.load_svg_from_string(svg, 1.0)
		if err != OK:
			push_error("CursorManager: Failed to rasterize cursor '%s' (err %d)" % [key, err])
			continue
		_cursor_textures[key] = ImageTexture.create_from_image(img)


func _apply_cursors() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for key in CURSOR_SPECS.keys():
		if not _cursor_textures.has(key):
			continue
		var spec: Dictionary = CURSOR_SPECS[key]
		Input.set_custom_mouse_cursor(_cursor_textures[key], int(spec["shape"]), spec["hotspot"])


func _mount_ripple_layer() -> void:
	_fx_layer = CanvasLayer.new()
	_fx_layer.name = "CursorFXLayer"
	_fx_layer.layer = 128
	add_child(_fx_layer)

	_ripple_canvas = _ClickRippleCanvas.new()
	_ripple_canvas.name = "ClickRippleCanvas"
	_fx_layer.add_child(_ripple_canvas)


func _input(event: InputEvent) -> void:
	if _ripple_canvas == null:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_ripple_canvas.spawn_ripple(event.position, false)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_ripple_canvas.spawn_ripple(event.position, true)


func get_cursor_texture(cursor_key: String) -> Texture2D:
	return _cursor_textures.get(cursor_key, null)


func _get_cursor_svg(cursor_key: String) -> String:
	match cursor_key:
		"arrow":
			# Sleek Anime Pastel-Twilight pointer with Sakura spine & golden star glint
			return """<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
				<path d="M4 3 L24 15.5 L15.4 17.6 L19.4 26.2 L15.6 28 L11.6 19.4 L6.4 24.4 Z"
					fill="#FFF5FA" stroke="#2B193D" stroke-width="2.2" stroke-linejoin="round"/>
				<path d="M7.2 7.4 L18.8 14.8 L13.4 16.1 L9.2 19.4 Z" fill="#FF85B8" opacity="0.88"/>
				<path d="M25.5 4.5 L26.5 7.0 L29.0 8.0 L26.5 9.0 L25.5 11.5 L24.5 9.0 L22.0 8.0 L24.5 7.0 Z"
					fill="#FFE066" stroke="#2B193D" stroke-width="0.9" stroke-linejoin="round"/>
			</svg>"""
		"hand":
			# Cute pastel gloved pointing hand with mint/sakura cuff & star glint
			return """<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
				<path d="M10.5 3.2 C12.0 3.2 13.0 4.3 13.0 5.8 V12.2 C13.7 11.4 15.2 11.4 16.0 12.6 C16.9 11.9 18.6 12.1 19.2 13.5 C20.3 13.0 21.8 13.8 22.0 15.3 L22.2 19.5 C22.3 23.0 20.0 25.5 16.6 25.8 H12.4 C9.6 25.8 7.8 24.0 6.5 21.4 L4.6 17.5 C3.9 16.1 4.6 14.5 6.0 14.2 C7.0 14.0 7.9 14.6 8.3 15.5 V5.8 C8.3 4.3 9.2 3.2 10.5 3.2 Z"
					fill="#FFF5FA" stroke="#2B193D" stroke-width="2.0" stroke-linejoin="round"/>
				<rect x="9.8" y="25.2" width="10.2" height="4.0" rx="1.8" fill="#FF85B8" stroke="#2B193D" stroke-width="1.8"/>
				<circle cx="14.9" cy="27.2" r="1.1" fill="#FFE066"/>
				<path d="M24.2 5.2 L25.0 7.2 L27.0 8.0 L25.0 8.8 L24.2 10.8 L23.4 8.8 L21.4 8.0 L23.4 7.2 Z"
					fill="#66E6B8" stroke="#2B193D" stroke-width="0.8" stroke-linejoin="round"/>
			</svg>"""
		"ibeam":
			# Crisp glowing Sky/Lavender I-beam for coding IDE & text boxes
			return """<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
				<path d="M10.5 5 H21.5 M16 5 V27 M10.5 27 H21.5"
					fill="none" stroke="#2B193D" stroke-width="5.2" stroke-linecap="round"/>
				<path d="M10.5 5 H21.5 M16 5 V27 M10.5 27 H21.5"
					fill="none" stroke="#7CD8FF" stroke-width="2.4" stroke-linecap="round"/>
				<circle cx="16" cy="16" r="2.2" fill="#FFF5FA" stroke="#2B193D" stroke-width="1.0"/>
			</svg>"""
		"help":
			# Pastel pointer + cute golden '?' help badge for HUD stat tooltips
			return """<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
				<path d="M3.5 3 L19.5 13.0 L12.6 14.8 L15.6 21.4 L12.4 22.8 L9.4 16.2 L5.4 20.2 Z"
					fill="#FFF5FA" stroke="#2B193D" stroke-width="2.0" stroke-linejoin="round"/>
				<path d="M6.2 6.8 L15.2 12.5 L11.0 13.6 L7.6 16.4 Z" fill="#C59BFF" opacity="0.85"/>
				<circle cx="23.2" cy="23.2" r="7.0" fill="#FFE066" stroke="#2B193D" stroke-width="1.9"/>
				<path d="M21.2 21.2 C21.2 19.7 22.3 19.0 23.4 19.0 C24.6 19.0 25.4 19.7 25.4 20.8 C25.4 21.7 24.7 22.2 23.9 22.7 C23.4 23.0 23.2 23.3 23.2 24.0"
					fill="none" stroke="#2B193D" stroke-width="2.0" stroke-linecap="round"/>
				<circle cx="23.2" cy="26.5" r="1.15" fill="#2B193D"/>
			</svg>"""
	return ""
