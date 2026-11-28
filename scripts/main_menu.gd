extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var title_card: PanelContainer = $TitleCard
@onready var chibi_avatar = $TitleCard/Margin/CenterBox/ChibiCenter/ChibiAvatar
@onready var title_label: Label = $TitleCard/Margin/CenterBox/TitleLabel
@onready var subtitle_label: Label = $TitleCard/Margin/CenterBox/SubtitleLabel
@onready var start_btn: Button = $TitleCard/Margin/CenterBox/StartBtn
@onready var lang_btn: Button = $TitleCard/Margin/CenterBox/LangBtn
@onready var quit_btn: Button = $TitleCard/Margin/CenterBox/QuitBtn

const OPENING_SCENE := "res://scenes/opening_scene.tscn"


func _ready() -> void:
	theme = AnimeUITheme.build_theme()
	title_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1A2342", 0.95), AnimeUITheme.SKY, 22, 3, 14))
	title_label.add_theme_color_override("font_color", Color("#D8F3FF"))
	subtitle_label.add_theme_color_override("font_color", Color("#9BB8FF"))
	chibi_avatar.set_character("MC", "happy", AnimeUITheme.SKY)

	AnimeUITheme.style_pastel_button(start_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	start_btn.icon = AnimeUITheme.get_icon("deploy")
	AnimeUITheme.style_pastel_button(lang_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	AnimeUITheme.style_pastel_button(quit_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)

	start_btn.pressed.connect(_on_start_pressed)
	lang_btn.pressed.connect(_on_lang_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	StoryData.language_changed.connect(func(_l: String) -> void: _refresh_labels())

	_refresh_labels()
	SoundManager.play_bgm("main_menu", 0.5)


func _refresh_labels() -> void:
	title_label.text = StoryData.tr_ui("menu_title", "DEADLINE & RENT")
	subtitle_label.text = StoryData.tr_ui("menu_subtitle", "7 Days to Survive the Freelance Grind")
	start_btn.text = StoryData.tr_ui("menu_start", "Start New Week")
	lang_btn.text = StoryData.tr_ui("menu_lang", "Bahasa: Indonesia (Ganti ke EN)")
	quit_btn.text = StoryData.tr_ui("menu_quit", "Quit")


func _on_lang_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	StoryData.toggle_language()


func _on_start_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	GameState.reset_game()
	get_tree().change_scene_to_file(OPENING_SCENE)


func _on_quit_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	get_tree().quit()
