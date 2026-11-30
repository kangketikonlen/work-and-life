extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var overlay: ColorRect = $Overlay
@onready var popup_panel: PanelContainer = $PopupPanel
@onready var sender_label: Label = $PopupPanel/Margin/VBox/HeaderBar/SenderLabel
@onready var alert_badge: Label = $PopupPanel/Margin/VBox/HeaderBar/AlertBadge
@onready var message_body: RichTextLabel = $PopupPanel/Margin/VBox/MessageBody
@onready var accept_btn: Button = $PopupPanel/Margin/VBox/AcceptBtn
@onready var decline_btn: Button = $PopupPanel/Margin/VBox/DeclineBtn
@onready var close_btn: Button = $PopupPanel/Margin/VBox/CloseBtn
@onready var ping_sfx: AudioStreamPlayer = $PopupPanel/Margin/VBox/PingSFX

var _current_event: Dictionary = {}
var _event_queue: Array[Dictionary] = []


func _ready() -> void:
	visible = false
	overlay.visible = false
	popup_panel.visible = false
	GameState.is_popup_active = false
	overlay.color = Color(0.09, 0.04, 0.18, 0.62)
	popup_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#30214B", 0.98), AnimeUITheme.SAKURA, 20, 3, 16))
	sender_label.add_theme_color_override("font_color", Color("#FFD6EA"))
	sender_label.add_theme_font_size_override("font_size", 16)
	alert_badge.text = "[PING]"
	alert_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	alert_badge.add_theme_color_override("font_color", AnimeUITheme.SAKURA)
	AnimeUITheme.style_pastel_button(accept_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	AnimeUITheme.style_pastel_button(decline_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)
	AnimeUITheme.style_pastel_button(close_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)

	GameState.client_interruption_triggered.connect(_on_interruption)
	GameState.vn_monologue_finished.connect(_on_vn_monologue_finished)
	accept_btn.pressed.connect(_on_accept_pressed)
	decline_btn.pressed.connect(_on_decline_pressed)
	close_btn.pressed.connect(_on_close_pressed)
	overlay.gui_input.connect(_on_overlay_gui_input)


func _input(event: InputEvent) -> void:
	if visible and bool(_current_event.get("closable", false)) and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_on_close_pressed()
		get_viewport().set_input_as_handled()


func _on_interruption(event_data: Dictionary) -> void:
	if event_data.get("use_message_window", false):
		return

	# Never overwrite an active popup — queue incoming interruptions cleanly!
	if visible or not _current_event.is_empty():
		_event_queue.append(event_data.duplicate(true))
		GameState.is_popup_active = true
		return

	_present_event(event_data)


func _present_event(event_data: Dictionary) -> void:
	_current_event = event_data
	GameState.is_popup_active = true
	GameState.is_paused = true
	sender_label.text = event_data.get("sender", "Incoming Message")
	AnimeUITheme.set_rich_with_icons(message_body, event_data.get("message", ""), 16, true)
	AnimeUITheme.set_button_icon_text(accept_btn, event_data.get("accept_label", "Accept"))
	AnimeUITheme.set_button_icon_text(decline_btn, event_data.get("decline_label", "Decline"))
	var is_closable := bool(event_data.get("closable", false))
	close_btn.visible = is_closable
	if is_closable:
		close_btn.text = StoryData.tr_ui("quest_modal_close", "Close")

	visible = true
	overlay.visible = true
	popup_panel.visible = true
	if event_data.get("id", "") == "evt_d2_mom_call":
		SoundManager.play_sfx("phone_ring", -3.0)
	else:
		SoundManager.play_sfx("message_chime", -4.0)

	# Use custom_minimum_size for pivot since size may not be calculated yet
	popup_panel.pivot_offset = popup_panel.custom_minimum_size * 0.5
	popup_panel.scale = Vector2(0.92, 0.92)
	var tween := create_tween()
	tween.tween_property(popup_panel, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK)


func _on_accept_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	var ev := _current_event
	_current_event = {}
	_hide_popup()
	GameState.resolve_client_ping(true, ev)
	_try_flush_queue()


func _on_decline_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	var ev := _current_event
	_current_event = {}
	_hide_popup()
	GameState.resolve_client_ping(false, ev)
	_try_flush_queue()


func _on_close_pressed() -> void:
	if not visible or not bool(_current_event.get("closable", false)):
		return
	SoundManager.play_sfx("ui_click")
	_current_event = {}
	_hide_popup()
	GameState.dismiss_client_ping()
	_try_flush_queue()


func _on_overlay_gui_input(event: InputEvent) -> void:
	if visible and bool(_current_event.get("closable", false)) and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_close_pressed()


func _on_vn_monologue_finished() -> void:
	if not visible and not _event_queue.is_empty():
		_try_flush_queue()


func _try_flush_queue() -> void:
	if visible or _event_queue.is_empty():
		GameState.is_popup_active = visible or not _event_queue.is_empty()
		return
	if GameState.is_vn_active or GameState.pending_ending != "" or GameState.game_over_reason != "":
		GameState.is_popup_active = true
		return
	var next_ev: Dictionary = _event_queue.pop_front()
	_present_event(next_ev)


func _hide_popup() -> void:
	visible = false
	overlay.visible = false
	popup_panel.visible = false
	GameState.is_popup_active = not _event_queue.is_empty()
