extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var overlay: ColorRect = $Overlay
@onready var popup_panel: PanelContainer = $PopupPanel
@onready var sender_label: Label = $PopupPanel/Margin/VBox/HeaderBar/SenderLabel
@onready var alert_badge: Label = $PopupPanel/Margin/VBox/HeaderBar/AlertBadge
@onready var message_body: RichTextLabel = $PopupPanel/Margin/VBox/MessageBody
@onready var accept_btn: Button = $PopupPanel/Margin/VBox/AcceptBtn
@onready var decline_btn: Button = $PopupPanel/Margin/VBox/DeclineBtn
@onready var ping_sfx: AudioStreamPlayer = $PopupPanel/Margin/VBox/PingSFX

var _current_event: Dictionary = {}


func _ready() -> void:
	visible = false
	overlay.visible = false
	popup_panel.visible = false
	overlay.color = Color(0.09, 0.04, 0.18, 0.62)
	popup_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#30214B", 0.98), AnimeUITheme.SAKURA, 20, 3, 16))
	sender_label.add_theme_color_override("font_color", Color("#FFD6EA"))
	sender_label.add_theme_font_size_override("font_size", 16)
	alert_badge.text = "[PING]"
	alert_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	alert_badge.add_theme_color_override("font_color", AnimeUITheme.SAKURA)
	AnimeUITheme.style_pastel_button(accept_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	AnimeUITheme.style_pastel_button(decline_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)

	GameState.client_interruption_triggered.connect(_on_interruption)
	accept_btn.pressed.connect(_on_accept_pressed)
	decline_btn.pressed.connect(_on_decline_pressed)


func _on_interruption(event_data: Dictionary) -> void:
	if event_data.get("use_message_window", false):
		return

	_current_event = event_data
	sender_label.text = event_data.get("sender", "Incoming Message")
	message_body.text = event_data.get("message", "")
	accept_btn.text = event_data.get("accept_label", "Accept")
	decline_btn.text = event_data.get("decline_label", "Decline")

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


func _on_decline_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	var ev := _current_event
	_current_event = {}
	_hide_popup()
	GameState.resolve_client_ping(false, ev)


func _hide_popup() -> void:
	visible = false
	overlay.visible = false
	popup_panel.visible = false
