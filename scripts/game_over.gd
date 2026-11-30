extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var card: PanelContainer = $Card
@onready var chibi_avatar = $Card/Margin/VBox/HeaderRow/ChibiAvatar
@onready var title_label: Label = $Card/Margin/VBox/HeaderRow/TitleVBox/TitleLabel
@onready var subtitle_label: Label = $Card/Margin/VBox/HeaderRow/TitleVBox/SubtitleLabel
@onready var story_panel: PanelContainer = $Card/Margin/VBox/StoryPanel
@onready var story_text: RichTextLabel = $Card/Margin/VBox/StoryPanel/StoryMargin/StoryText
@onready var tip_label: Label = $Card/Margin/VBox/TipLabel
@onready var summary_label: Label = $Card/Margin/VBox/SummaryLabel
@onready var retry_btn: Button = $Card/Margin/VBox/ButtonRow/RetryBtn
@onready var menu_btn: Button = $Card/Margin/VBox/ButtonRow/MenuBtn

const DESKTOP_SCENE := "res://scenes/desktop_main.tscn"
const MENU_SCENE := "res://scenes/main_menu.tscn"


func _ready() -> void:
	theme = AnimeUITheme.build_theme()

	var reason := GameState.game_over_reason
	if reason == "":
		reason = "GAMEOVER_SANITY"

	var data: Dictionary = StoryData.get_story("story_game_overs", reason)
	var accent := Color(data.get("accent", "#ff5555"))

	card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#2A1B40", 0.96), accent, 22, 3, 16))
	story_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1D1330", 0.96), accent.darkened(0.25), 14, 2, 0))

	chibi_avatar.set_mood(data.get("chibi_mood", "dizzy"), accent)
	title_label.text = data.get("title", "GAME OVER")
	title_label.add_theme_color_override("font_color", accent.lightened(0.22))
	subtitle_label.text = "%s (Day %d/%d, %02d:%02d)" % [
		data.get("subtitle", "Run ended"),
		GameState.current_day,
		GameState.MAX_DAYS,
		GameState.hour,
		GameState.minute
	]
	subtitle_label.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)

	story_text.text = data.get("story", "Your week came to an unexpected halt.")
	tip_label.add_theme_color_override("font_color", accent.lightened(0.15))
	AnimeUITheme.set_label_icon_text(tip_label, data.get("tip", ""))

	summary_label.text = StoryData.localize_currency_in_text("Cash: $%d | NRG: %d | HNG: %d | SAN: %d | Partner: %d | Client: %d | Mom: %d" % [
		GameState.cash,
		int(GameState.energy),
		int(GameState.hunger),
		int(GameState.sanity),
		GameState.partner_bond,
		GameState.client_trust,
		GameState.mom_bond
	])
	summary_label.add_theme_color_override("font_color", Color("#D2C0EC"))

	AnimeUITheme.style_pastel_button(retry_btn, AnimeUITheme.SAKURA, AnimeUITheme.SAKURA_DEEP)
	retry_btn.icon = AnimeUITheme.get_icon("flower")
	AnimeUITheme.style_pastel_button(menu_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)

	retry_btn.pressed.connect(_on_retry_pressed)
	menu_btn.pressed.connect(_on_menu_pressed)


func _on_retry_pressed() -> void:
	GameState.reset_game()
	get_tree().change_scene_to_file(DESKTOP_SCENE)


func _on_menu_pressed() -> void:
	GameState.reset_game()
	get_tree().change_scene_to_file(MENU_SCENE)
