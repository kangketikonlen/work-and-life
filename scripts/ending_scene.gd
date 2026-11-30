extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@export var ending_id: String = "ENDING_BALANCED_PRO"
@export var story_category: String = "story_endings" # "story_endings" or "story_game_overs"
@export var artwork_path: String = ""
@export var default_accent: Color = Color("#FF85B8")

@onready var artwork_rect: TextureRect = $ArtworkRect
@onready var vignette: ColorRect = $Vignette
@onready var anime_backdrop: Control = $AnimeBackdrop
@onready var vn_box = $VNDialogueBox
@onready var epilogue_card: PanelContainer = $EpilogueCard
@onready var chibi_avatar = $EpilogueCard/Margin/VBox/HeaderRow/ChibiAvatar
@onready var badge_panel: PanelContainer = $EpilogueCard/Margin/VBox/HeaderRow/TitleVBox/BadgeRow/BadgePanel
@onready var badge_label: Label = $EpilogueCard/Margin/VBox/HeaderRow/TitleVBox/BadgeRow/BadgePanel/BadgeMargin/BadgeLabel
@onready var title_label: Label = $EpilogueCard/Margin/VBox/HeaderRow/TitleVBox/TitleLabel
@onready var subtitle_label: Label = $EpilogueCard/Margin/VBox/HeaderRow/TitleVBox/SubtitleLabel
@onready var story_panel: PanelContainer = $EpilogueCard/Margin/VBox/StoryPanel
@onready var story_text: RichTextLabel = $EpilogueCard/Margin/VBox/StoryPanel/StoryMargin/StoryText
@onready var tip_label: Label = $EpilogueCard/Margin/VBox/TipLabel
@onready var summary_label: Label = $EpilogueCard/Margin/VBox/SummaryLabel
@onready var retry_btn: Button = $EpilogueCard/Margin/VBox/ButtonRow/RetryBtn
@onready var menu_btn: Button = $EpilogueCard/Margin/VBox/ButtonRow/MenuBtn

const DESKTOP_SCENE := "res://scenes/desktop_main.tscn"
const MENU_SCENE := "res://scenes/main_menu.tscn"

var _vn_finished: bool = false


func _ready() -> void:
	theme = AnimeUITheme.build_theme()
	GameState.is_paused = true

	var data: Dictionary = StoryData.get_story(story_category, ending_id)
	var accent := Color(data.get("accent", default_accent.to_html()))

	_load_artwork()
	_populate_epilogue_card(data, accent)
	_play_ending_music()

	# Smooth fade-in from black so arrival from monitor shutdown feels cinematic
	modulate = Color(0.0, 0.0, 0.0, 1.0)
	var fade_in := create_tween()
	fade_in.tween_property(self, "modulate", Color.WHITE, 0.45)

	retry_btn.pressed.connect(_on_retry_pressed)
	menu_btn.pressed.connect(_on_menu_pressed)
	GameState.vn_monologue_finished.connect(_on_vn_finished)

	var vn_beats: Array = data.get("vn_scene", [])
	if vn_beats.is_empty():
		_reveal_epilogue_card()
	else:
		epilogue_card.visible = false
		vignette.color = Color(0.06, 0.03, 0.12, 0.28)
		for i in range(vn_beats.size()):
			var beat: Dictionary = vn_beats[i]
			GameState.trigger_custom_monologue(
				beat.get("lines", []),
				beat.get("mood", ""),
				beat.get("color", accent.to_html()),
				beat.get("speaker", "MC"),
				i == 0
			)


func _load_artwork() -> void:
	if artwork_path == "":
		anime_backdrop.visible = true
		return

	var tex: Texture2D = null
	if ResourceLoader.exists(artwork_path):
		var loaded = load(artwork_path)
		if loaded is Texture2D:
			tex = loaded

	if tex == null:
		var abs_path := ProjectSettings.globalize_path(artwork_path)
		if FileAccess.file_exists(abs_path):
			var img := Image.new()
			if img.load(abs_path) == OK:
				tex = ImageTexture.create_from_image(img)

	if tex != null:
		artwork_rect.texture = tex
		artwork_rect.visible = true
		anime_backdrop.visible = false
	else:
		artwork_rect.visible = false
		anime_backdrop.visible = true


func _populate_epilogue_card(data: Dictionary, accent: Color) -> void:
	epilogue_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#241738", 0.92), accent, 22, 3, 18))
	story_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1A102B", 0.94), accent.darkened(0.25), 14, 2, 0))

	var badge_txt: String = data.get("badge", "GAME OVER" if story_category == "story_game_overs" else "WEEK COMPLETE")
	badge_label.text = badge_txt
	badge_label.add_theme_color_override("font_color", AnimeUITheme.DARK_TEXT)
	badge_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(accent, accent.lightened(0.2), 10, 1, 0))

	chibi_avatar.set_character("MC", data.get("chibi_mood", "happy"), accent)
	title_label.text = data.get("title", ending_id)
	title_label.add_theme_color_override("font_color", accent.lightened(0.22))

	var sub: String = data.get("subtitle", "")
	if story_category == "story_game_overs":
		subtitle_label.text = "%s (Day %d/%d, %02d:%02d)" % [sub, GameState.current_day, GameState.MAX_DAYS, GameState.hour, GameState.minute]
	else:
		subtitle_label.text = "%s (Day %d/%d Complete)" % [sub, mini(GameState.current_day, GameState.MAX_DAYS), GameState.MAX_DAYS]
	subtitle_label.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)

	story_text.text = data.get("story", data.get("text", ""))
	tip_label.add_theme_color_override("font_color", accent.lightened(0.18))
	AnimeUITheme.set_label_icon_text(tip_label, data.get("tip", ""))

	var cash_str := StoryData.format_money(GameState.cash)
	if StoryData.current_lang == "id":
		summary_label.text = "Duit: %s | TNG: %d | PRT: %d | WRS: %d | Ayang: %d | Klien: %d | Emak: %d" % [
			cash_str,
			int(GameState.energy),
			int(GameState.hunger),
			int(GameState.sanity),
			GameState.partner_bond,
			GameState.client_trust,
			GameState.mom_bond
		]
	else:
		summary_label.text = "Cash: %s | NRG: %d | HNG: %d | SAN: %d | Partner: %d | Client: %d | Mom: %d" % [
			cash_str,
			int(GameState.energy),
			int(GameState.hunger),
			int(GameState.sanity),
			GameState.partner_bond,
			GameState.client_trust,
			GameState.mom_bond
		]
	summary_label.add_theme_color_override("font_color", Color("#D8C6F2"))

	AnimeUITheme.style_pastel_button(retry_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	retry_btn.icon = AnimeUITheme.get_icon("deploy")
	retry_btn.text = StoryData.tr_ui("ending_retry", "Try Again (New Week)")
	AnimeUITheme.style_pastel_button(menu_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	menu_btn.text = StoryData.tr_ui("ending_menu", "Main Menu")


func _on_vn_finished() -> void:
	if _vn_finished or not is_inside_tree():
		return
	_vn_finished = true
	_reveal_epilogue_card()


func _reveal_epilogue_card() -> void:
	epilogue_card.visible = true
	epilogue_card.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(vignette, "color", Color(0.06, 0.03, 0.14, 0.58), 0.35)
	tween.tween_property(epilogue_card, "modulate:a", 1.0, 0.35)


func _play_ending_music() -> void:
	if ending_id in ["ENDING_BALANCED_PRO", "ENDING_CHAOTIC_SURVIVOR", "ENDING_BROKE_ROMANTIC"]:
		SoundManager.play_bgm("ending_good", 0.9)
	elif ending_id == "ENDING_CYBER_OUTLAW":
		SoundManager.play_bgm("darknet", 0.9)
	else:
		SoundManager.play_bgm("ending_bad", 0.9)


func _on_retry_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	GameState.reset_game()
	get_tree().change_scene_to_file(DESKTOP_SCENE)


func _on_menu_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	GameState.reset_game()
	get_tree().change_scene_to_file(MENU_SCENE)
