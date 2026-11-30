extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var backdrop: ColorRect = $Backdrop
@onready var box_anchor: Control = $BoxAnchor
@onready var nameplate_panel: PanelContainer = $BoxAnchor/VBox/HeaderRow/NameplatePanel
@onready var nameplate_icon: TextureRect = $BoxAnchor/VBox/HeaderRow/NameplatePanel/NameplateMargin/NameplateRow/NameplateIcon
@onready var speaker_label: Label = $BoxAnchor/VBox/HeaderRow/NameplatePanel/NameplateMargin/NameplateRow/SpeakerLabel
@onready var mood_label: Label = $BoxAnchor/VBox/HeaderRow/MoodLabel
@onready var dialogue_panel: PanelContainer = $BoxAnchor/VBox/DialoguePanel
@onready var chibi_avatar = $BoxAnchor/VBox/DialoguePanel/DialogueMargin/DialogueRow/AvatarCenter/ChibiAvatar
@onready var dialogue_text: RichTextLabel = $BoxAnchor/VBox/DialoguePanel/DialogueMargin/DialogueRow/ContentVBox/DialogueText
@onready var beat_counter: Label = $BoxAnchor/VBox/DialoguePanel/DialogueMargin/DialogueRow/ContentVBox/FooterRow/BeatCounter
@onready var continue_icon: TextureRect = $BoxAnchor/VBox/DialoguePanel/DialogueMargin/DialogueRow/ContentVBox/FooterRow/ContinueIcon
@onready var continue_hint: Label = $BoxAnchor/VBox/DialoguePanel/DialogueMargin/DialogueRow/ContentVBox/FooterRow/ContinueHint

const CHARS_PER_SECOND := 32.0

var _queue: Array[Dictionary] = []
var _current_entry: Dictionary = {}
var _current_lines: Array[String] = []
var _line_index: int = 0
var _char_progress: float = 0.0
var _last_blip_char: int = 0
var _speaker_pitch: float = 1.0
var _is_typing: bool = false
var _accent_color: Color = Color("#8be9fd")


func _ready() -> void:
	visible = false
	nameplate_icon.texture = AnimeUITheme.get_icon("chip")
	continue_icon.texture = AnimeUITheme.get_icon("deploy")
	backdrop.gui_input.connect(_on_click_input)
	dialogue_panel.gui_input.connect(_on_click_input)
	GameState.vn_monologue_requested.connect(_on_monologue_requested)
	_apply_vn_styles(_accent_color)


func _process(delta: float) -> void:
	if not visible:
		return

	if _is_typing:
		_char_progress += delta * CHARS_PER_SECOND
		var target_chars := int(_char_progress)
		var total := dialogue_text.get_total_character_count()
		if target_chars >= total:
			dialogue_text.visible_characters = -1
			_is_typing = false
			continue_icon.visible = true
			continue_hint.visible = true
		else:
			dialogue_text.visible_characters = target_chars
			if target_chars - _last_blip_char >= 3:
				_last_blip_char = target_chars
				SoundManager.play_sfx("vn_blip", -14.0, _speaker_pitch * randf_range(0.95, 1.05))
	else:
		# Classic VN blinking prompt
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0065)
		var alpha := lerpf(0.35, 1.0, pulse)
		continue_icon.modulate.a = alpha
		continue_hint.modulate.a = alpha


func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			advance_or_complete()
			get_viewport().set_input_as_handled()


func _on_click_input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance_or_complete()
		get_viewport().set_input_as_handled()


func _on_monologue_requested(payload: Dictionary) -> void:
	var raw_lines: Array = payload.get("lines", [])
	if raw_lines.is_empty():
		return

	if payload.get("clear_queue", false):
		_queue.clear()
		_queue.append(payload)
		_start_next_entry()
		return

	_queue.append(payload)
	if not visible:
		_start_next_entry()
	else:
		continue_hint.text = StoryData.tr_ui("vn_next", "Next / Space >>")
		continue_icon.texture = AnimeUITheme.get_icon("heart")


func _start_next_entry() -> void:
	if _queue.is_empty():
		_close_box()
		return

	_current_entry = _queue.pop_front()
	_current_lines.clear()
	for line in _current_entry.get("lines", []):
		_current_lines.append(str(line))

	_line_index = 0
	var speaker: String = _current_entry.get("speaker", "MC")
	var mood: String = _current_entry.get("mood", "")
	var color_hex: String = _current_entry.get("color", "#8be9fd")
	_accent_color = Color(color_hex)

	speaker_label.text = speaker
	var sp_low := speaker.to_lower()
	if sp_low.contains("mom") or sp_low.contains("emak") or sp_low.contains("girlfriend") or sp_low.contains("partner") or sp_low.contains("ayang"):
		_speaker_pitch = 1.18
	elif sp_low.contains("doctor") or sp_low.contains("dokter") or sp_low.contains("client") or sp_low.contains("klien") or sp_low.contains("hendra") or sp_low.contains("dimas") or sp_low.contains("alvin") or sp_low.contains("reza") or sp_low.contains("bagas") or sp_low.contains("broker") or sp_low.contains("landlord") or sp_low.contains("ibu kos") or sp_low.contains("hr") or sp_low.contains("boss"):
		_speaker_pitch = 0.86
	elif sp_low.contains("raka") or sp_low.contains("friend") or sp_low.contains("sobat"):
		_speaker_pitch = 0.96
	elif sp_low.contains("hacker") or sp_low.contains("neko") or sp_low.contains("phantom") or sp_low.contains("shadowboard"):
		_speaker_pitch = 0.90
	elif sp_low.contains("narrator") or sp_low.contains("narator"):
		_speaker_pitch = 0.94
	else:
		_speaker_pitch = 1.02
	speaker_label.add_theme_color_override("font_color", AnimeUITheme.DARK_TEXT)
	mood_label.text = ("- " + mood) if mood != "" else ""
	mood_label.visible = mood != ""
	continue_hint.add_theme_color_override("font_color", _accent_color)
	chibi_avatar.set_character(speaker, mood, _accent_color)
	_apply_vn_styles(_accent_color)

	# Release focus so Space/Enter never re-triggers a LifeDock button
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()

	var was_visible := visible
	visible = true
	if not was_visible:
		modulate.a = 0.0
		var tween := create_tween()
		tween.tween_property(self, "modulate:a", 1.0, 0.14)

	_show_current_line()


func _show_current_line() -> void:
	var line_text := _current_lines[_line_index]
	dialogue_text.text = line_text
	dialogue_text.visible_characters = 0
	_char_progress = 0.0
	_last_blip_char = 0
	_is_typing = true
	continue_icon.visible = false
	continue_hint.visible = false

	var is_last_beat := (_line_index >= _current_lines.size() - 1) and _queue.is_empty()
	continue_hint.text = StoryData.tr_ui("vn_close", "Close / Space") if is_last_beat else StoryData.tr_ui("vn_next", "Next / Space >>")
	continue_icon.texture = AnimeUITheme.get_icon("deploy")
	beat_counter.text = "%d / %d" % [_line_index + 1, _current_lines.size()]
	beat_counter.visible = _current_lines.size() > 1


func advance_or_complete() -> void:
	if not visible:
		return

	if _is_typing:
		dialogue_text.visible_characters = -1
		_is_typing = false
		continue_icon.visible = true
		continue_hint.visible = true
		return

	SoundManager.play_sfx("ui_click", -9.0, 1.05)
	_line_index += 1
	if _line_index < _current_lines.size():
		_show_current_line()
	else:
		_start_next_entry()


func _close_box() -> void:
	visible = false
	_current_entry = {}
	_current_lines.clear()
	_is_typing = false
	GameState.finish_vn_monologue()


func _apply_vn_styles(accent: Color) -> void:
	var box_style := StyleBoxFlat.new()
	box_style.bg_color = Color("#2A1D42", 0.96)
	box_style.border_color = accent
	box_style.set_border_width_all(3)
	box_style.corner_radius_top_right = 18
	box_style.corner_radius_bottom_left = 18
	box_style.corner_radius_bottom_right = 18
	box_style.shadow_color = Color(0.08, 0.03, 0.2, 0.45)
	box_style.shadow_size = 14
	box_style.shadow_offset = Vector2(0, 6)
	dialogue_panel.add_theme_stylebox_override("panel", box_style)

	var plate_style := StyleBoxFlat.new()
	plate_style.bg_color = accent
	plate_style.border_color = accent.lightened(0.25)
	plate_style.border_width_left = 2
	plate_style.border_width_top = 2
	plate_style.border_width_right = 2
	plate_style.border_width_bottom = 0
	plate_style.corner_radius_top_left = 14
	plate_style.corner_radius_top_right = 14
	nameplate_panel.add_theme_stylebox_override("panel", plate_style)
