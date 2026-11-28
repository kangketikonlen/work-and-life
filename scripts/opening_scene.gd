extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

const DESKTOP_SCENE := "res://scenes/desktop_main.tscn"

@onready var artwork_a: TextureRect = $ArtworkA
@onready var artwork_b: TextureRect = $ArtworkB
@onready var vignette: ColorRect = $Vignette
@onready var vn_box = $VNDialogueBox
@onready var chapter_panel: PanelContainer = $TopBar/ChapterPanel
@onready var chapter_label: Label = $TopBar/ChapterPanel/ChapterMargin/ChapterLabel
@onready var lang_btn: Button = $TopBar/LangBtn
@onready var mute_btn: Button = $TopBar/MuteBtn
@onready var skip_btn: Button = $TopBar/SkipBtn
@onready var fade_overlay: ColorRect = $FadeOverlay

var _beats: Array = []
var _beat_index: int = 0
var _current_artwork_path: String = ""
var _showing_a: bool = true
var _is_finishing: bool = false
var _texture_cache: Dictionary = {}


func _ready() -> void:
	theme = AnimeUITheme.build_theme()
	GameState.is_paused = true

	AnimeUITheme.style_pastel_button(lang_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	AnimeUITheme.style_pastel_button(mute_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	AnimeUITheme.style_pastel_button(skip_btn, AnimeUITheme.SAKURA, AnimeUITheme.SAKURA_DEEP)
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if SoundManager.is_muted else "sound_on")

	lang_btn.pressed.connect(_on_lang_pressed)
	mute_btn.pressed.connect(_on_mute_pressed)
	skip_btn.pressed.connect(_on_skip_pressed)
	GameState.vn_monologue_finished.connect(_on_vn_beat_finished)
	StoryData.language_changed.connect(_on_language_changed)

	SoundManager.play_bgm("opening", 0.9)
	_load_beats()
	_refresh_chrome_labels()

	# Smooth fade in from black
	fade_overlay.visible = true
	fade_overlay.color = Color(0.05, 0.03, 0.10, 1.0)
	var fade_in := create_tween()
	fade_in.tween_property(fade_overlay, "color:a", 0.0, 0.55)
	fade_in.tween_callback(func() -> void: fade_overlay.visible = false)

	_play_beat(0)


func _load_beats() -> void:
	_beats = StoryData.get_all_story("story_intro")


func _refresh_chrome_labels() -> void:
	lang_btn.text = StoryData.current_lang.to_upper()
	skip_btn.text = StoryData.tr_ui("opening_skip", "Skip Prologue >>")


func _load_texture(res_path: String) -> Texture2D:
	if res_path == "":
		return null
	if _texture_cache.has(res_path):
		return _texture_cache[res_path]

	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		var loaded = load(res_path)
		if loaded is Texture2D:
			tex = loaded

	if tex == null:
		var abs_path := ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var img := Image.new()
			if img.load(abs_path) == OK:
				tex = ImageTexture.create_from_image(img)

	if tex != null:
		_texture_cache[res_path] = tex
	return tex


func _transition_artwork(art_path: String) -> void:
	if art_path == "" or art_path == _current_artwork_path:
		return
	var tex := _load_texture(art_path)
	if tex == null:
		return

	var is_first := _current_artwork_path == ""
	_current_artwork_path = art_path

	if is_first:
		artwork_a.texture = tex
		artwork_a.modulate.a = 1.0
		artwork_a.visible = true
		artwork_b.visible = false
		_showing_a = true
		return

	var incoming := artwork_b if _showing_a else artwork_a
	var outgoing := artwork_a if _showing_a else artwork_b
	_showing_a = not _showing_a

	incoming.texture = tex
	incoming.modulate.a = 0.0
	incoming.visible = true
	# Bring incoming above outgoing
	move_child(incoming, outgoing.get_index() + 1)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(incoming, "modulate:a", 1.0, 0.55)
	tween.tween_property(outgoing, "modulate:a", 0.0, 0.55)
	tween.chain().tween_callback(func() -> void: outgoing.visible = false)


func _play_beat(idx: int) -> void:
	if _is_finishing:
		return
	if idx < 0 or idx >= _beats.size():
		_finish_opening()
		return

	_beat_index = idx
	var beat: Dictionary = _beats[idx]
	var accent := Color(beat.get("accent", "#FF85B8"))
	var chapter_text: String = beat.get("chapter", "PROLOGUE")
	var art_path: String = beat.get("artwork", "")

	chapter_label.text = chapter_text
	chapter_label.add_theme_color_override("font_color", accent.lightened(0.25))
	chapter_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1D1333", 0.88), accent, 12, 2, 6))

	_transition_artwork(art_path)

	# Subtle narrative SFX cues on specific prologue moments
	var beat_id: String = beat.get("id", "")
	if beat_id == "open_room_landlord":
		SoundManager.play_sfx("message_chime", -5.0)

	GameState.trigger_custom_monologue(
		beat.get("lines", []),
		beat.get("mood", ""),
		beat.get("accent", "#FF85B8"),
		beat.get("speaker", "MC"),
		true
	)


func _on_vn_beat_finished() -> void:
	if _is_finishing or not is_inside_tree():
		return
	var next_idx := _beat_index + 1
	if next_idx < _beats.size():
		_play_beat(next_idx)
	else:
		_finish_opening()


func _on_language_changed(_lang: String) -> void:
	_load_beats()
	_refresh_chrome_labels()
	if not _is_finishing and _beat_index < _beats.size():
		_play_beat(_beat_index)


func _on_lang_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	StoryData.toggle_language()


func _on_mute_pressed() -> void:
	var muted := SoundManager.toggle_mute()
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if muted else "sound_on")
	if not muted:
		SoundManager.play_sfx("ui_click")


func _on_skip_pressed() -> void:
	if _is_finishing:
		return
	SoundManager.play_sfx("ui_click")
	_finish_opening()


func _finish_opening() -> void:
	if _is_finishing or not is_inside_tree():
		return
	_is_finishing = true
	if vn_box != null:
		vn_box.visible = false
	fade_overlay.visible = true
	fade_overlay.color = Color(0.05, 0.03, 0.10, 0.0)
	var tween := create_tween()
	tween.tween_property(fade_overlay, "color:a", 1.0, 0.4)
	tween.tween_callback(func() -> void:
		if is_inside_tree():
			get_tree().change_scene_to_file(DESKTOP_SCENE)
	)
