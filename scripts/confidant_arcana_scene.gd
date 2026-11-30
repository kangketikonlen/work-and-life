extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

const HANGOUT_SCENE := "res://scenes/hangout_scene.tscn"
const DESKTOP_SCENE := "res://scenes/desktop_main.tscn"

@onready var stage_fx = $ArcanaStageFX
@onready var badge_panel: PanelContainer = $TopBar/BadgePanel
@onready var badge_label: Label = $TopBar/BadgePanel/BadgeMargin/BadgeLabel
@onready var lang_btn: Button = $TopBar/LangBtn
@onready var mute_btn: Button = $TopBar/MuteBtn

@onready var card_container: CenterContainer = $CardCenter
@onready var arcana_card: PanelContainer = $CardCenter/ArcanaCard
@onready var numeral_label: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/ArcanaHeader/NumeralLabel
@onready var arcana_name_label: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/ArcanaHeader/ArcanaNameLabel
@onready var chibi_avatar = $CardCenter/ArcanaCard/CardMargin/CardVBox/AvatarCenter/ChibiAvatar
@onready var confidant_name_label: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/ConfidantNameLabel
@onready var arcana_sub_label: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/ArcanaSubLabel
@onready var stars_row: HBoxContainer = $CardCenter/ArcanaCard/CardMargin/CardVBox/StarsRow
@onready var rank_banner_label: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/RankBannerLabel
@onready var oath_panel: PanelContainer = $CardCenter/ArcanaCard/CardMargin/CardVBox/OathPanel
@onready var oath_label: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/OathPanel/OathMargin/OathLabel
@onready var perk_panel: PanelContainer = $CardCenter/ArcanaCard/CardMargin/CardVBox/PerkPanel
@onready var perk_title: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/PerkPanel/PerkMargin/PerkVBox/PerkTitle
@onready var perk_desc: Label = $CardCenter/ArcanaCard/CardMargin/CardVBox/PerkPanel/PerkMargin/PerkVBox/PerkDesc
@onready var continue_btn: Button = $CardCenter/ArcanaCard/CardMargin/CardVBox/ContinueBtn

@onready var vn_box = $VNDialogueBox
@onready var fade_overlay: ColorRect = $FadeOverlay

var _mode: String = "first_encounter" # "first_encounter" or "rank_max"
var _confidant_id: String = "raka"
var _return_scene: String = HANGOUT_SCENE
var _is_transitioning: bool = false
var _vn_done: bool = false


func _ready() -> void:
	theme = AnimeUITheme.build_theme()
	GameState.is_hangout_mode = true
	GameState.is_paused = true

	var ev: Dictionary = GameState.pending_arcana_event
	if not ev.is_empty():
		_mode = str(ev.get("mode", "first_encounter"))
		_confidant_id = str(ev.get("confidant_id", "raka"))
		_return_scene = str(ev.get("return_scene", HANGOUT_SCENE if _mode == "first_encounter" else DESKTOP_SCENE))
		GameState.pending_arcana_event.clear()

	AnimeUITheme.style_pastel_button(lang_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	AnimeUITheme.style_pastel_button(mute_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if SoundManager.is_muted else "sound_on")

	lang_btn.pressed.connect(_on_lang_pressed)
	mute_btn.pressed.connect(_on_mute_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	GameState.vn_monologue_finished.connect(_on_vn_finished)
	StoryData.language_changed.connect(func(_l: String) -> void: _populate_card())

	_populate_card()

	if _mode == "rank_max":
		SoundManager.play_bgm("ending_good", 0.7)
		SoundManager.play_sfx("deploy_success", -2.0, 1.08)
	else:
		SoundManager.play_bgm("opening", 0.7)
		SoundManager.play_sfx("message_chime", -3.0, 1.15)

	# Dramatic entrance fade + card scale pop
	fade_overlay.visible = true
	fade_overlay.color = Color(0.05, 0.03, 0.10, 1.0)
	arcana_card.scale = Vector2(0.86, 0.86)
	arcana_card.modulate.a = 0.0
	continue_btn.visible = false

	var intro_tw := create_tween().set_parallel(true)
	intro_tw.tween_property(fade_overlay, "color:a", 0.0, 0.45)
	intro_tw.tween_property(arcana_card, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro_tw.tween_property(arcana_card, "modulate:a", 1.0, 0.45)
	intro_tw.chain().tween_callback(func() -> void:
		fade_overlay.visible = false
		_start_arcana_vn()
	)


func _populate_card() -> void:
	lang_btn.text = StoryData.current_lang.to_upper()
	var data: Dictionary = StoryData.get_story("story_hangouts", _confidant_id)
	var accent := Color(data.get("accent", "#FF85B8"))
	var is_max := _mode == "rank_max"
	var border_col := Color("#FFE066") if is_max else accent

	stage_fx.configure(accent, is_max)

	badge_label.text = StoryData.tr_ui("arcana_max_badge", "ULTIMATE BOND AWAKENED") if is_max else StoryData.tr_ui("arcana_first_badge", "CONFIDANT ESTABLISHED")
	badge_label.add_theme_color_override("font_color", AnimeUITheme.DARK_TEXT)
	badge_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(border_col, border_col.lightened(0.2), 12, 2, 10))

	arcana_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1A1130", 0.94), border_col, 22, 4, 22))
	oath_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#241740", 0.94), accent.darkened(0.15), 14, 2, 0))
	perk_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#2E2312", 0.96), Color("#FFE066"), 14, 2, 6))

	numeral_label.text = str(data.get("arcana_numeral", "I"))
	numeral_label.add_theme_color_override("font_color", Color("#FFE066") if is_max else accent)
	arcana_name_label.text = str(data.get("arcana_name", "ARCANA"))
	arcana_name_label.add_theme_color_override("font_color", Color("#FFF5FA"))

	chibi_avatar.custom_minimum_size = Vector2(112, 112)
	var speaker_name: String = data.get("speaker", data.get("name", _confidant_id))
	var mood_str := "love" if is_max else "sparkle"
	chibi_avatar.set_character(speaker_name, mood_str, border_col)

	confidant_name_label.text = str(data.get("name", _confidant_id.capitalize()))
	confidant_name_label.add_theme_color_override("font_color", border_col.lightened(0.15))
	arcana_sub_label.text = str(data.get("arcana_subtitle", ""))
	arcana_sub_label.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)

	# Build 5-star Persona rank bar
	for child in stars_row.get_children():
		child.queue_free()
	var filled := GameState.CONFIDANT_MAX_RANK if is_max else GameState.get_confidant_rank(_confidant_id)
	for i in range(GameState.CONFIDANT_MAX_RANK):
		var star := TextureRect.new()
		star.custom_minimum_size = Vector2(24, 24)
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.texture = AnimeUITheme.get_icon("star_filled" if i < filled else "star_empty")
		stars_row.add_child(star)

	if is_max:
		rank_banner_label.text = StoryData.tr_ui("hangout_rank_max", "RANK MAX")
		rank_banner_label.add_theme_color_override("font_color", Color("#FFE066"))
		oath_label.text = str(data.get("max_rank_oath", ""))
		perk_panel.visible = true
		perk_title.text = StoryData.tr_ui("arcana_perk_unlocked", "ULTIMATE PERK UNLOCKED")
		perk_title.add_theme_color_override("font_color", Color("#FFE066"))
		AnimeUITheme.set_label_icon_text(perk_desc, str(data.get("perk_desc", "")))
		continue_btn.text = StoryData.tr_ui("arcana_max_btn", "Return to Desk ->")
		AnimeUITheme.style_pastel_button(continue_btn, Color("#FFE066"), Color("#B88B1D"))
	else:
		rank_banner_label.text = StoryData.tr_ui("hangout_rank_label", "RANK %d / %d") % [filled, GameState.CONFIDANT_MAX_RANK]
		rank_banner_label.add_theme_color_override("font_color", accent.lightened(0.2))
		oath_label.text = str(data.get("first_encounter_oath", ""))
		perk_panel.visible = false
		continue_btn.text = StoryData.tr_ui("arcana_first_btn", "Begin Hangout ->")
		AnimeUITheme.style_pastel_button(continue_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)


func _start_arcana_vn() -> void:
	if not is_inside_tree():
		return
	var data: Dictionary = StoryData.get_story("story_hangouts", _confidant_id)
	var lines: Array = data.get("max_rank_lines", []) if _mode == "rank_max" else data.get("first_encounter_lines", [])
	if lines.is_empty():
		_reveal_continue()
		return
	var accent_hex: String = "#FFE066" if _mode == "rank_max" else str(data.get("accent", "#FF85B8"))
	var speaker_name: String = data.get("speaker", data.get("name", _confidant_id))
	var mood_str := "love" if _mode == "rank_max" else "sparkle"
	GameState.trigger_custom_monologue(lines, mood_str, accent_hex, speaker_name, true)


func _on_vn_finished() -> void:
	if _vn_done or not is_inside_tree():
		return
	_vn_done = true
	_reveal_continue()


func _reveal_continue() -> void:
	continue_btn.visible = true
	continue_btn.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(continue_btn, "modulate:a", 1.0, 0.28)


func _on_lang_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	StoryData.toggle_language()


func _on_mute_pressed() -> void:
	var muted := SoundManager.toggle_mute()
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if muted else "sound_on")
	if not muted:
		SoundManager.play_sfx("ui_click")


func _on_continue_pressed() -> void:
	if _is_transitioning or not is_inside_tree():
		return
	_is_transitioning = true
	SoundManager.play_sfx("ui_click")

	if _mode == "first_encounter":
		GameState.confidant_encountered[_confidant_id] = true
		GameState.pending_hangout_confidant = _confidant_id
	elif _mode == "rank_max":
		GameState.confidant_maxed_seen[_confidant_id] = true

	fade_overlay.visible = true
	fade_overlay.color = Color(0.05, 0.03, 0.10, 0.0)
	var tw := create_tween()
	tw.tween_property(fade_overlay, "color:a", 1.0, 0.35)
	tw.tween_callback(func() -> void:
		if is_inside_tree():
			get_tree().change_scene_to_file(_return_scene)
	)
