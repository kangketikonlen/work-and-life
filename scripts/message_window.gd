extends PanelContainer

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var header_icon: TextureRect = $Margin/VBox/HeaderRow/HeaderIcon
@onready var header_label: Label = $Margin/VBox/HeaderRow/HeaderLabel
@onready var chat_scroll: ScrollContainer = $Margin/VBox/ChatScroll
@onready var chat_history: RichTextLabel = $Margin/VBox/ChatScroll/ChatHistory
@onready var option_a_btn: Button = $Margin/VBox/ReplyBox/OptionABtn
@onready var option_b_btn: Button = $Margin/VBox/ReplyBox/OptionBBtn

var _log_entries: Array[String] = []
var _active_event: Dictionary = {}
var _awaiting_reply: bool = false


func _ready() -> void:
	add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#32224F", 0.93), AnimeUITheme.SKY, 18, 2, 10))
	header_icon.texture = AnimeUITheme.get_icon("chat")
	header_label.add_theme_color_override("font_color", Color("#FFAED6"))
	header_label.text = StoryData.tr_ui("msg_header", "MESSAGES")
	StoryData.language_changed.connect(func(_l: String) -> void:
		if not _awaiting_reply:
			header_label.text = StoryData.tr_ui("msg_header", "MESSAGES")
	)
	AnimeUITheme.style_pastel_button(option_a_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	AnimeUITheme.style_pastel_button(option_b_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)

	chat_history.bbcode_enabled = true
	chat_history.scroll_following = true

	option_a_btn.pressed.connect(func() -> void: _on_reply_selected(true))
	option_b_btn.pressed.connect(func() -> void: _on_reply_selected(false))

	_set_reply_buttons(false)
	if not GameState.desktop_chat_log.is_empty():
		_log_entries = GameState.desktop_chat_log.duplicate()
		_render_history()
	else:
		var connected_note = StoryData.get_story("story_ui_labels", "sys_connected")
		_append_system_note(connected_note.get("text", "Connected to GigChat & WhatsApp..."))

	GameState.client_interruption_triggered.connect(_on_message_arrived)
	GameState.ambient_message_received.connect(_on_ambient_message)
	GameState.day_ended.connect(_on_day_ended)


func export_log() -> Array[String]:
	return _log_entries.duplicate()


func _on_ambient_message(sender: String, msg: String) -> void:
	SoundManager.play_sfx("message_chime", -9.0, 1.08)
	var stamp := "D%d %02d:%02d" % [GameState.current_day, GameState.hour, GameState.minute]
	var bubble := "[color=#ff9ec8][b]%s[/b][/color] [color=#8b7ab0][%s][/color]\n%s\n\n" % [
		sender,
		stamp,
		msg
	]
	_log_entries.append(bubble)
	_render_history()


func _on_message_arrived(event_data: Dictionary) -> void:
	var sender: String = event_data.get("sender", "Unknown")
	var msg: String = event_data.get("message", "")
	var stamp := "D%d %02d:%02d" % [GameState.current_day, GameState.hour, GameState.minute]

	header_label.text = sender
	var bubble := "[color=#8be9fd][b]%s[/b][/color] [color=#6272a4][%s][/color]\n%s\n\n" % [
		sender,
		stamp,
		msg
	]
	_log_entries.append(bubble)
	_render_history()

	# If this event routes replies into the docked window (or mirrors popup choices)
	if event_data.get("use_message_window", false):
		_active_event = event_data
		_awaiting_reply = true
		AnimeUITheme.set_button_icon_text(option_a_btn, event_data.get("accept_label", "Accept"))
		AnimeUITheme.set_button_icon_text(option_b_btn, event_data.get("decline_label", "Decline"))
		_set_reply_buttons(true)


func _on_reply_selected(accepted: bool) -> void:
	if not _awaiting_reply:
		return

	var chosen_label := AnimeUITheme.get_button_icon_text(option_a_btn if accepted else option_b_btn)
	_log_entries.append("[right][color=#50fa7b][b]You:[/b] %s[/color][/right]\n\n" % chosen_label)
	_render_history()

	_awaiting_reply = false
	_set_reply_buttons(false)
	header_label.text = StoryData.tr_ui("msg_header", "MESSAGES")

	var ev := _active_event
	_active_event = {}
	GameState.resolve_client_ping(accepted, ev)


func _on_day_ended(day_num: int) -> void:
	var day_end_note = StoryData.get_story("story_ui_labels", "sys_day_end")
	_append_system_note(day_end_note.get("text", "--- End of Day %d ---") % day_num)


func _append_system_note(text: String) -> void:
	_log_entries.append("[center][color=#6272a4]%s[/color][/center]\n\n" % text)
	_render_history()


func _render_history() -> void:
	chat_history.clear()
	for entry in _log_entries:
		AnimeUITheme.append_rich_with_icons(chat_history, entry, 15, true)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	chat_scroll.scroll_vertical = int(chat_scroll.get_v_scroll_bar().max_value)


func _set_reply_buttons(active: bool) -> void:
	option_a_btn.visible = active
	option_b_btn.visible = active
	option_a_btn.disabled = not active
	option_b_btn.disabled = not active
