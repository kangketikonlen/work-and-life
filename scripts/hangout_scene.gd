extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")
const ChibiAvatarScript := preload("res://scripts/chibi_avatar.gd")
const RhythmSkinConfig := preload("res://scripts/rhythm_skin_config.gd")

const DESKTOP_SCENE := "res://scenes/desktop_main.tscn"
const ARCANA_SCENE := "res://scenes/confidant_arcana_scene.tscn"
const RHYTHM_BGM_VOLUME_DB := 2.5

@onready var pixel_backdrop = $PixelStageBackdrop
@onready var accent_wash: ColorRect = $AccentWash
@onready var top_bar: PanelContainer = $MainLayout/TopBar
@onready var title_label: Label = $MainLayout/TopBar/TopRow/TitleLabel
@onready var clock_label: Label = $MainLayout/TopBar/TopRow/ClockLabel
@onready var speed_down_btn: Button = $MainLayout/TopBar/TopRow/SpeedBox/SpeedDownBtn
@onready var speed_val_lbl: Label = $MainLayout/TopBar/TopRow/SpeedBox/SpeedValueLabel
@onready var speed_up_btn: Button = $MainLayout/TopBar/TopRow/SpeedBox/SpeedUpBtn
@onready var lang_btn: Button = $MainLayout/TopBar/TopRow/LangBtn
@onready var mute_btn: Button = $MainLayout/TopBar/TopRow/MuteBtn
@onready var pause_btn: Button = $MainLayout/TopBar/TopRow/PauseBtn
@onready var back_btn: Button = $MainLayout/TopBar/TopRow/BackBtn

# Phase 1: Confidant Selector
@onready var select_view: VBoxContainer = $MainLayout/SelectView
@onready var select_subtitle: Label = $MainLayout/SelectView/SelectSubtitle
@onready var confidant_grid: GridContainer = $MainLayout/SelectView/SelectScroll/GridCenter/ConfidantGrid

# Phase 3: Rhythm Stage
@onready var rhythm_view: HBoxContainer = $MainLayout/RhythmView
@onready var left_panel: PanelContainer = $MainLayout/RhythmView/LeftStagePanel
@onready var mc_avatar = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/McAvatarCenter/McAvatar
@onready var score_title_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/ScoreTitle
@onready var score_val_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/ScoreVal
@onready var combo_title_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/ComboTitle
@onready var combo_val_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/ComboVal
@onready var frenzy_badge_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/FrenzyBadge
@onready var acc_title_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/AccTitle
@onready var acc_val_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/AccVal
@onready var grade_preview_lbl: Label = $MainLayout/RhythmView/LeftStagePanel/LeftMargin/LeftVBox/GradePreview

@onready var center_frame: PanelContainer = $MainLayout/RhythmView/HighwayFrame
@onready var song_title_lbl: Label = $MainLayout/RhythmView/HighwayFrame/HighwayMargin/HighwayVBox/SongHeaderRow/SongTitleLabel
@onready var song_time_lbl: Label = $MainLayout/RhythmView/HighwayFrame/HighwayMargin/HighwayVBox/SongHeaderRow/SongTimeLabel
@onready var song_progress: ProgressBar = $MainLayout/RhythmView/HighwayFrame/HighwayMargin/HighwayVBox/SongProgress
@onready var highway = $MainLayout/RhythmView/HighwayFrame/HighwayMargin/HighwayVBox/HighwayWrap/RhythmHighway
@onready var countdown_label: Label = $MainLayout/RhythmView/HighwayFrame/HighwayMargin/HighwayVBox/HighwayWrap/CountdownLabel
@onready var rhythm_hint_lbl: Label = $MainLayout/RhythmView/HighwayFrame/HighwayMargin/HighwayVBox/RhythmHintLabel

@onready var right_panel: PanelContainer = $MainLayout/RhythmView/RightStagePanel
@onready var conf_avatar = $MainLayout/RhythmView/RightStagePanel/RightMargin/RightVBox/ConfAvatarCenter/ConfAvatar
@onready var conf_stage_name: Label = $MainLayout/RhythmView/RightStagePanel/RightMargin/RightVBox/ConfStageName
@onready var conf_stage_arcana: Label = $MainLayout/RhythmView/RightStagePanel/RightMargin/RightVBox/ConfStageArcana
@onready var stage_skin_badge: Label = $MainLayout/RhythmView/RightStagePanel/RightMargin/RightVBox/StageSkinBadge
@onready var conf_stage_stars: HBoxContainer = $MainLayout/RhythmView/RightStagePanel/RightMargin/RightVBox/ConfStageStars
@onready var conf_stage_bond: Label = $MainLayout/RhythmView/RightStagePanel/RightMargin/RightVBox/ConfStageBond
@onready var conf_stage_venue: Label = $MainLayout/RhythmView/RightStagePanel/RightMargin/RightVBox/ConfStageVenue

# Phase 4: Result Card
@onready var result_view: CenterContainer = $MainLayout/ResultView
@onready var result_card: PanelContainer = $MainLayout/ResultView/ResultCard
@onready var result_title: Label = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/ResultTitle
@onready var result_avatar = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/HeroRow/ResultAvatar
@onready var result_grade_lbl: Label = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/HeroRow/GradeBox/ResultGrade
@onready var result_status_lbl: Label = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/HeroRow/GradeBox/ResultStatus
@onready var result_quote_lbl: Label = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/QuotePanel/QuoteMargin/ResultQuote
@onready var result_quote_panel: PanelContainer = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/QuotePanel
@onready var result_stats_lbl: Label = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/ResultStats
@onready var result_stars_row: HBoxContainer = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/ResultStarsRow
@onready var result_rank_lbl: Label = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/ResultRankLabel
@onready var result_xp_bar: ProgressBar = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/ResultXpBar
@onready var result_deltas_lbl: Label = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/ResultDeltas
@onready var result_return_btn: Button = $MainLayout/ResultView/ResultCard/ResultMargin/ResultVBox/ResultReturnBtn

@onready var rhythm_audio: AudioStreamPlayer = $RhythmAudio
@onready var vn_box = $VNDialogueBox
@onready var pause_overlay: ColorRect = $PauseOverlay
@onready var pause_card: PanelContainer = $PauseOverlay/PauseCenter/PauseCard
@onready var pause_title_lbl: Label = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/PauseTitle
@onready var pause_song_lbl: Label = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/PauseSongLabel
@onready var pause_speed_title_lbl: Label = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/PauseSpeedRow/PauseSpeedTitle
@onready var pause_speed_down_btn: Button = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/PauseSpeedRow/PauseSpeedDownBtn
@onready var pause_speed_val_lbl: Label = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/PauseSpeedRow/PauseSpeedVal
@onready var pause_speed_up_btn: Button = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/PauseSpeedRow/PauseSpeedUpBtn
@onready var resume_btn: Button = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/ResumeBtn
@onready var restart_btn: Button = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/RestartBtn
@onready var give_up_btn: Button = $PauseOverlay/PauseCenter/PauseCard/PauseMargin/PauseVBox/GiveUpBtn
@onready var fade_overlay: ColorRect = $FadeOverlay

var _phase: String = "select" # select -> intro_vn -> countdown -> rhythm -> result
var _active_confidant: String = ""
var _active_rank: int = 2
var _active_story: Dictionary = {}
var _active_track: Dictionary = {}
var _last_outcome: Dictionary = {}
var _is_transitioning: bool = false
var _is_song_paused: bool = false
var _countdown_token: int = 0
var _active_skin: Dictionary = {}


func _process(_delta: float) -> void:
	if pixel_backdrop != null and pixel_backdrop.visible:
		if _phase == "rhythm":
			pixel_backdrop.set_beat_state(highway.get_beat_pulse(), highway.get_drop_flash())
			pixel_backdrop.set_frenzy_state(highway.is_frenzy_active(), highway.get_frenzy_tier(), highway.get_frenzy_flash())
			pixel_backdrop.set_paused(_is_song_paused)
		else:
			pixel_backdrop.set_beat_state(0.0, 0.0)
			pixel_backdrop.set_frenzy_state(false, 0, 0.0)
			pixel_backdrop.set_paused(false)
	if _phase == "rhythm" and highway != null and highway.is_frenzy_active():
		var fcol: Color = highway.get_frenzy_color()
		frenzy_badge_lbl.add_theme_color_override("font_color", fcol)
		combo_val_lbl.add_theme_color_override("font_color", fcol)
		accent_wash.color = Color(fcol.r, fcol.g, fcol.b, 0.07 + 0.05 * highway.get_beat_pulse())


func _ready() -> void:
	theme = AnimeUITheme.build_theme()
	GameState.is_hangout_mode = true
	GameState.is_paused = true

	_apply_styles()

	speed_down_btn.pressed.connect(func() -> void: _change_rhythm_speed(-1))
	speed_up_btn.pressed.connect(func() -> void: _change_rhythm_speed(1))
	pause_speed_down_btn.pressed.connect(func() -> void: _change_rhythm_speed(-1))
	pause_speed_up_btn.pressed.connect(func() -> void: _change_rhythm_speed(1))
	lang_btn.pressed.connect(_on_lang_pressed)
	mute_btn.pressed.connect(_on_mute_pressed)
	pause_btn.pressed.connect(_toggle_song_pause)
	back_btn.pressed.connect(_on_back_pressed)
	resume_btn.pressed.connect(_resume_song)
	restart_btn.pressed.connect(_restart_song)
	give_up_btn.pressed.connect(_give_up_song)
	result_return_btn.pressed.connect(_on_result_return_pressed)

	highway.judgment_triggered.connect(_on_judgment)
	highway.frenzy_changed.connect(_on_frenzy_changed)
	highway.song_progress_updated.connect(_on_song_progress)
	highway.rhythm_finished.connect(_on_rhythm_finished)
	GameState.vn_monologue_finished.connect(_on_vn_finished)
	StoryData.language_changed.connect(func(_l: String) -> void: _refresh_all_labels())

	_refresh_all_labels()

	# Smooth fade-in
	fade_overlay.visible = true
	fade_overlay.color = Color(0.05, 0.03, 0.10, 1.0)
	var tw := create_tween()
	tw.tween_property(fade_overlay, "color:a", 0.0, 0.35)
	tw.tween_callback(func() -> void: fade_overlay.visible = false)

	# If returning from First Encounter Arcana ceremony, jump straight into that confidant's hangout!
	if GameState.pending_hangout_confidant != "":
		var cid := GameState.pending_hangout_confidant
		GameState.pending_hangout_confidant = ""
		_begin_confidant_hangout(cid)
	else:
		_show_select_phase()


func _apply_styles() -> void:
	var bar_sb := AnimeUITheme.make_panel_style(Color("#202847", 0.95), AnimeUITheme.SKY, 16, 2, 6)
	bar_sb.content_margin_left = 20
	bar_sb.content_margin_right = 20
	bar_sb.content_margin_top = 11
	bar_sb.content_margin_bottom = 11
	top_bar.add_theme_stylebox_override("panel", bar_sb)

	title_label.add_theme_color_override("font_color", Color("#FFD6EA"))
	clock_label.add_theme_color_override("font_color", Color("#C9DEFF"))
	select_subtitle.add_theme_color_override("font_color", Color("#D8C6F2"))

	AnimeUITheme.style_pastel_button(speed_down_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	AnimeUITheme.style_pastel_button(speed_up_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	speed_val_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	AnimeUITheme.style_pastel_button(lang_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	AnimeUITheme.style_pastel_button(mute_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	AnimeUITheme.style_pastel_button(pause_btn, AnimeUITheme.PEACH, AnimeUITheme.PEACH_DEEP)
	AnimeUITheme.style_pastel_button(back_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if SoundManager.is_muted else "sound_on")

	left_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#22183B", 0.94), AnimeUITheme.SKY, 18, 2, 10))
	right_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#22183B", 0.94), AnimeUITheme.SAKURA, 18, 2, 10))
	center_frame.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1A1230", 0.96), AnimeUITheme.LAVENDER, 18, 3, 12))
	song_time_lbl.add_theme_color_override("font_color", Color("#C9DEFF"))

	pause_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#24173B", 0.98), AnimeUITheme.SKY, 22, 3, 18))
	pause_title_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	pause_song_lbl.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
	pause_speed_title_lbl.add_theme_color_override("font_color", Color("#E9DEFF"))
	pause_speed_val_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	AnimeUITheme.style_pastel_button(pause_speed_down_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	AnimeUITheme.style_pastel_button(pause_speed_up_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	AnimeUITheme.style_pastel_button(resume_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	AnimeUITheme.style_pastel_button(restart_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	AnimeUITheme.style_pastel_button(give_up_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)

	result_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#24173B", 0.96), AnimeUITheme.SAKURA, 22, 3, 18))
	result_quote_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#19102A", 0.94), AnimeUITheme.LAVENDER, 12, 2, 0))
	AnimeUITheme.style_pastel_button(result_return_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)


func _get_rank_track(story: Dictionary, rank: int) -> Dictionary:
	var tracks: Array = story.get("rank_tracks", [])
	var idx := clampi(rank - 1, 0, maxi(0, tracks.size() - 1))
	if not tracks.is_empty() and tracks[idx] is Dictionary:
		return tracks[idx]
	return {
		"rank": rank,
		"title": str(story.get("music_title", "Rhythm Track")),
		"bpm": int(story.get("bpm", 116)),
		"bars": 56,
		"bgm_id": SoundManager.get_hangout_track_id(str(story.get("id", "raka")), rank),
		"difficulty_label": str(story.get("difficulty_label", "RANK %d" % rank)),
		"drop_beats": []
	}


func _input(event: InputEvent) -> void:
	if _is_transitioning or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if _phase == "rhythm" and event.keycode == KEY_ESCAPE:
		_toggle_song_pause()
		get_viewport().set_input_as_handled()
		return
	if _phase in ["select", "countdown", "rhythm"]:
		if event.keycode in [KEY_MINUS, KEY_KP_SUBTRACT, KEY_BRACKETLEFT, KEY_F3]:
			_change_rhythm_speed(-1)
			get_viewport().set_input_as_handled()
		elif event.keycode in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_BRACKETRIGHT, KEY_F4]:
			_change_rhythm_speed(1)
			get_viewport().set_input_as_handled()


func _change_rhythm_speed(delta_step: int) -> void:
	var prev := GameState.rhythm_scroll_speed
	var next_spd := GameState.step_rhythm_scroll_speed(delta_step)
	_refresh_speed_labels()
	highway.set_speed_multiplier(next_spd, _phase == "rhythm" or _phase == "countdown")
	if not is_equal_approx(prev, next_spd):
		SoundManager.play_sfx("key_click", -8.0, 1.25 if delta_step > 0 else 0.90)
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()


func _refresh_speed_labels() -> void:
	var spd := GameState.rhythm_scroll_speed
	speed_val_lbl.text = StoryData.tr_ui("hangout_speed_short", "SPD %.2fx") % spd
	pause_speed_title_lbl.text = StoryData.tr_ui("hangout_speed_label", "Note Speed")
	pause_speed_val_lbl.text = "%.2fx" % spd
	var min_spd := GameState.RHYTHM_SPEED_STEPS[0]
	var max_spd := GameState.RHYTHM_SPEED_STEPS[GameState.RHYTHM_SPEED_STEPS.size() - 1]
	speed_down_btn.disabled = spd <= min_spd + 0.001
	pause_speed_down_btn.disabled = spd <= min_spd + 0.001
	speed_up_btn.disabled = spd >= max_spd - 0.001
	pause_speed_up_btn.disabled = spd >= max_spd - 0.001


func _refresh_all_labels() -> void:
	lang_btn.text = StoryData.current_lang.to_upper()
	title_label.text = StoryData.tr_ui("hangout_title", "DAILY HANGOUT & SOCIAL LINKS")
	clock_label.text = StoryData.tr_ui("hud_day", "Day %d/%d | %02d:%02d") % [
		GameState.current_day, GameState.MAX_DAYS, GameState.hour, GameState.minute
	]
	pause_btn.text = StoryData.tr_ui("hangout_pause_btn", "Pause (ESC)")
	pause_title_lbl.text = StoryData.tr_ui("hangout_paused_title", "SONG PAUSED")
	resume_btn.text = StoryData.tr_ui("hangout_resume_btn", "Resume Song")
	restart_btn.text = StoryData.tr_ui("hangout_restart_btn", "Restart Song")
	give_up_btn.text = StoryData.tr_ui("hangout_giveup_btn", "Give Up (Back to Desk)")
	back_btn.text = StoryData.tr_ui("hangout_back", "<- Back to Desk")
	AnimeUITheme.set_label_icon_text(select_subtitle, StoryData.tr_ui("hangout_subtitle", "Choose 1 confidant to spend time with today (60m, -8 {icon:stat_energy}) • Complete the rhythm game to raise Rank toward MAX!"))
	score_title_lbl.text = StoryData.tr_ui("hangout_score", "SCORE")
	combo_title_lbl.text = StoryData.tr_ui("hangout_combo", "COMBO")
	acc_title_lbl.text = StoryData.tr_ui("hangout_acc", "ACCURACY")
	rhythm_hint_lbl.text = StoryData.tr_ui("hangout_rhythm_hint", "Tap D / F / J / K (or Arrows / Click) • HOLD ribbons • [-/+] Speed • ESC Pause")
	_refresh_speed_labels()

	if _active_confidant != "":
		_active_story = StoryData.get_story("story_hangouts", _active_confidant)
		_active_track = _get_rank_track(_active_story, _active_rank)

	if _phase == "select":
		_rebuild_confidant_cards()
	elif _phase == "rhythm" or _phase == "countdown" or _phase == "intro_vn":
		_populate_rhythm_stage_labels(false)
	elif _phase == "result" and not _last_outcome.is_empty():
		_populate_result_card(_last_outcome, false)
	_refresh_skin_badge()


func _show_select_phase() -> void:
	_phase = "select"
	_is_song_paused = false
	_active_skin = {}
	if pixel_backdrop != null:
		pixel_backdrop.clear_skin()
	_apply_styles()
	pause_overlay.visible = false
	pause_btn.visible = false
	select_view.visible = true
	rhythm_view.visible = false
	result_view.visible = false
	back_btn.visible = true
	back_btn.disabled = false
	accent_wash.color = Color(0.0, 0.0, 0.0, 0.0)
	_rebuild_confidant_cards()


func _apply_stage_skin(cid: String) -> void:
	var skin := RhythmSkinConfig.get_skin(cid)
	_active_skin = skin
	var bpm := float(_active_track.get("bpm", _active_story.get("bpm", 116)))

	if pixel_backdrop != null:
		pixel_backdrop.set_skin(cid, bpm)
	if highway != null:
		highway.apply_skin(skin)

	var p_bg: Color = skin.get("panel_bg", Color("#22183B", 0.82))
	var p_border: Color = skin.get("panel_border", AnimeUITheme.SKY)
	var p_border_alt: Color = skin.get("panel_border_alt", AnimeUITheme.SAKURA)
	var f_bg: Color = skin.get("frame_bg", Color("#1A1230", 0.76))
	var f_border: Color = skin.get("frame_border", AnimeUITheme.LAVENDER)
	var t_bg: Color = skin.get("topbar_bg", Color("#202847", 0.90))
	var t_border: Color = skin.get("topbar_border", p_border)
	var title_c: Color = skin.get("title_color", Color("#FFD6EA"))
	var sub_c: Color = skin.get("subtitle_color", Color("#C9DEFF"))

	var bar_sb := RhythmSkinConfig.make_pixel_panel_style(t_bg, t_border, 3, 4)
	bar_sb.content_margin_left = 20
	bar_sb.content_margin_right = 20
	bar_sb.content_margin_top = 11
	bar_sb.content_margin_bottom = 11
	top_bar.add_theme_stylebox_override("panel", bar_sb)
	title_label.add_theme_color_override("font_color", title_c)
	clock_label.add_theme_color_override("font_color", sub_c)

	_apply_rhythm_panel_borders(false)
	pause_card.add_theme_stylebox_override("panel", RhythmSkinConfig.make_pixel_panel_style(Color(p_bg.r, p_bg.g, p_bg.b, 0.96), p_border, 3, 8))
	result_card.add_theme_stylebox_override("panel", RhythmSkinConfig.make_pixel_panel_style(Color(p_bg.r, p_bg.g, p_bg.b, 0.94), p_border_alt, 3, 8))

	var prog_bg := StyleBoxFlat.new()
	prog_bg.bg_color = skin.get("progress_bg", Color("#100B1C", 0.92))
	prog_bg.border_color = f_border
	prog_bg.set_border_width_all(1)
	prog_bg.set_corner_radius_all(1)
	song_progress.add_theme_stylebox_override("background", prog_bg)

	var prog_fill := StyleBoxFlat.new()
	prog_fill.bg_color = skin.get("progress_fill", p_border)
	prog_fill.set_corner_radius_all(1)
	song_progress.add_theme_stylebox_override("fill", prog_fill)

	rhythm_hint_lbl.add_theme_color_override("font_color", sub_c)
	song_time_lbl.add_theme_color_override("font_color", title_c)
	_refresh_skin_badge()


func _refresh_skin_badge() -> void:
	if stage_skin_badge == null or _active_skin.is_empty():
		return
	var sname := RhythmSkinConfig.get_skin_display_name(_active_skin, StoryData.current_lang)
	stage_skin_badge.text = StoryData.tr_ui("hangout_skin_badge", "STAGE: %s") % sname
	stage_skin_badge.add_theme_color_override("font_color", _active_skin.get("panel_border_alt", Color("#FFE066")))


func _rebuild_confidant_cards() -> void:
	for child in confidant_grid.get_children():
		child.queue_free()

	for cid in GameState.get_available_confidants():
		var data: Dictionary = StoryData.get_story("story_hangouts", cid)
		var card := _create_confidant_card(cid, data)
		confidant_grid.add_child(card)


func _create_confidant_card(cid: String, data: Dictionary) -> PanelContainer:
	var accent := Color(data.get("accent", "#FF85B8"))
	var rank := GameState.get_confidant_rank(cid)
	var xp := GameState.get_confidant_xp(cid)
	var bond := GameState.get_confidant_bond(cid)
	var tier := GameState.get_confidant_rank_tier(cid)
	var border_col := Color("#FFE066") if tier == "MAX" else (Color("#FF5C77") if tier == "LOW" else accent)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 248)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var is_secret := bool(data.get("secret", false))
	var card_bg := Color("#230D1B", 0.96) if is_secret else Color("#24193D", 0.95)
	card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(card_bg, border_col, 18, 3 if is_secret else 2, 12 if is_secret else 10))

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# Top row: ChibiAvatar + Identity + Rank Badge
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 14)
	vbox.add_child(top_row)

	var avatar = ChibiAvatarScript.new()
	avatar.custom_minimum_size = Vector2(78, 78)
	avatar.set_character(str(data.get("speaker", data.get("name", cid))), "love" if tier == "MAX" else "happy", border_col)
	top_row.add_child(avatar)

	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 3)
	top_row.add_child(info_vbox)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	info_vbox.add_child(name_row)

	var name_lbl := Label.new()
	name_lbl.text = str(data.get("name", cid.capitalize()))
	name_lbl.add_theme_font_size_override("font_size", 18)
	name_lbl.add_theme_color_override("font_color", border_col.lightened(0.18))
	name_row.add_child(name_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(spacer)

	var rank_badge := Label.new()
	if tier == "MAX":
		rank_badge.text = StoryData.tr_ui("hangout_rank_max", "RANK MAX")
		rank_badge.add_theme_color_override("font_color", Color("#FFE066"))
	elif tier == "LOW":
		rank_badge.text = StoryData.tr_ui("hangout_rank_low", "RANK 1 [LOW]")
		rank_badge.add_theme_color_override("font_color", Color("#FF5C77"))
	else:
		rank_badge.text = StoryData.tr_ui("hangout_rank_label", "RANK %d / %d") % [rank, GameState.CONFIDANT_MAX_RANK]
		rank_badge.add_theme_color_override("font_color", accent.lightened(0.22))
	rank_badge.add_theme_font_size_override("font_size", 13)
	name_row.add_child(rank_badge)

	var rank_track := _get_rank_track(data, rank)
	var arcana_lbl := Label.new()
	var secret_prefix := ("[%s] " % StoryData.tr_ui("hangout_secret_badge", "SECRET CONFIDANT")) if is_secret else ""
	arcana_lbl.text = "%s%s %s • %s" % [secret_prefix, str(data.get("arcana_numeral", "")), str(data.get("arcana_name", "")), str(rank_track.get("difficulty_label", ""))]
	arcana_lbl.add_theme_font_size_override("font_size", 12)
	arcana_lbl.add_theme_color_override("font_color", Color("#FF85A1") if is_secret else Color("#C9DEFF"))
	info_vbox.add_child(arcana_lbl)

	var venue_lbl := Label.new()
	venue_lbl.text = "%s — ~2m: %s" % [str(data.get("venue", "")), str(rank_track.get("title", ""))]
	venue_lbl.add_theme_font_size_override("font_size", 12)
	venue_lbl.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
	venue_lbl.clip_text = true
	venue_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	info_vbox.add_child(venue_lbl)

	# Stars + Bond row
	var star_row := HBoxContainer.new()
	star_row.add_theme_constant_override("separation", 4)
	info_vbox.add_child(star_row)
	for i in range(GameState.CONFIDANT_MAX_RANK):
		var st := TextureRect.new()
		st.custom_minimum_size = Vector2(16, 16)
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.texture = AnimeUITheme.get_icon("star_filled" if i < rank else "star_empty")
		star_row.add_child(st)

	var bond_lbl := Label.new()
	bond_lbl.text = "   Bond: %d/100" % bond
	bond_lbl.add_theme_font_size_override("font_size", 12)
	bond_lbl.add_theme_color_override("font_color", Color("#FF5C77") if bond < 30 else AnimeUITheme.CREAM_TEXT)
	star_row.add_child(bond_lbl)

	# XP Progress Bar
	var xp_bar := ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(0, 12)
	xp_bar.max_value = 400.0
	xp_bar.value = clampf(float(xp), 0.0, 400.0)
	xp_bar.show_percentage = false
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = border_col
	fill_sb.set_corner_radius_all(6)
	xp_bar.add_theme_stylebox_override("fill", fill_sb)
	vbox.add_child(xp_bar)

	# Perk description
	var perk_lbl := Label.new()
	perk_lbl.add_theme_font_size_override("font_size", 12)
	perk_lbl.add_theme_color_override("font_color", Color("#FFE066") if tier == "MAX" else Color("#D8C6F2"))
	perk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	AnimeUITheme.set_label_icon_text(perk_lbl, str(data.get("perk_desc", "")), 14)
	vbox.add_child(perk_lbl)

	# Boss Battle Assist preview box
	var assist_info: Dictionary = GameState.get_confidant_battle_assist(cid, rank)
	var assist_box := PanelContainer.new()
	var a_sb := StyleBoxFlat.new()
	a_sb.bg_color = Color("#1A1330", 0.92)
	a_sb.border_color = Color(accent, 0.7)
	a_sb.border_width_left = 3
	a_sb.border_width_top = 1
	a_sb.border_width_right = 1
	a_sb.border_width_bottom = 1
	a_sb.set_corner_radius_all(8)
	a_sb.content_margin_left = 10
	a_sb.content_margin_right = 10
	a_sb.content_margin_top = 6
	a_sb.content_margin_bottom = 6
	assist_box.add_theme_stylebox_override("panel", a_sb)
	var a_vbox := VBoxContainer.new()
	a_vbox.add_theme_constant_override("separation", 2)
	assist_box.add_child(a_vbox)
	var a_hdr := HBoxContainer.new()
	a_hdr.add_theme_constant_override("separation", 6)
	var a_icon := TextureRect.new()
	a_icon.texture = AnimeUITheme.get_icon("sword_code")
	a_icon.custom_minimum_size = Vector2(14, 14)
	a_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	a_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	a_hdr.add_child(a_icon)
	var a_title := Label.new()
	var hdr_prefix := "Bantuan Battle" if StoryData.current_lang == "id" else "Battle Assist"
	a_title.text = "%s: %s" % [hdr_prefix, assist_info["title"]]
	a_title.add_theme_font_size_override("font_size", 11)
	a_title.add_theme_color_override("font_color", accent.lightened(0.25))
	a_hdr.add_child(a_title)
	a_vbox.add_child(a_hdr)
	var a_desc := Label.new()
	var scale_note := ""
	if bool(assist_info.get("scales", false)):
		scale_note = " (+15%%/Rank)" if StoryData.current_lang == "en" else " (+15%%/Rank)"
	a_desc.text = "%s%s" % [assist_info["desc"], scale_note]
	a_desc.add_theme_font_size_override("font_size", 11)
	a_desc.add_theme_color_override("font_color", Color("#E4DCF8"))
	a_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a_vbox.add_child(a_desc)
	vbox.add_child(assist_box)

	# Hangout CTA button
	var btn := Button.new()
	btn.icon = AnimeUITheme.get_icon("hangout")
	AnimeUITheme.style_pastel_button(btn, accent, accent.darkened(0.28))
	AnimeUITheme.set_button_icon_text(btn, StoryData.tr_ui("hangout_start_btn", "Hang Out! (60m, -8 {icon:stat_energy})"))
	btn.pressed.connect(func() -> void: _on_confidant_selected(cid))
	vbox.add_child(btn)

	return card


func _on_confidant_selected(cid: String) -> void:
	if _is_transitioning:
		return
	SoundManager.play_sfx("ui_click")

	# Persona-style First Encounter Arcana Awakening scene!
	if not bool(GameState.confidant_encountered.get(cid, false)):
		_is_transitioning = true
		GameState.pending_arcana_event = {
			"mode": "first_encounter",
			"confidant_id": cid,
			"return_scene": "res://scenes/hangout_scene.tscn"
		}
		_fade_to_scene(ARCANA_SCENE)
		return

	_begin_confidant_hangout(cid)


func _begin_confidant_hangout(cid: String) -> void:
	_active_confidant = cid
	_active_rank = GameState.get_confidant_rank(cid)
	_active_story = StoryData.get_story("story_hangouts", cid)
	_active_track = _get_rank_track(_active_story, _active_rank)
	var accent := Color(_active_story.get("accent", "#FF85B8"))
	accent_wash.color = Color(accent.r, accent.g, accent.b, 0.04)
	_apply_stage_skin(cid)

	_phase = "intro_vn"
	_is_song_paused = false
	pause_overlay.visible = false
	pause_btn.visible = false
	select_view.visible = false
	rhythm_view.visible = true
	result_view.visible = false
	back_btn.visible = false
	countdown_label.visible = false

	_populate_rhythm_stage_labels(true)

	var intro_lines: Array = _active_story.get("intro_lines", [])
	if intro_lines.is_empty():
		_start_rhythm_countdown()
	else:
		var sp: String = _active_story.get("speaker", _active_story.get("name", cid))
		GameState.trigger_custom_monologue(intro_lines, "sparkle", str(_active_story.get("accent", "#FF85B8")), sp, true)


func _populate_rhythm_stage_labels(reset_counters: bool = true) -> void:
	var accent := Color(_active_story.get("accent", "#FF85B8"))
	var sp: String = _active_story.get("speaker", _active_story.get("name", _active_confidant))
	mc_avatar.set_character("MC", "focused", AnimeUITheme.SKY)
	conf_avatar.set_character(sp, "happy", accent)

	var track_title := str(_active_track.get("title", _active_story.get("music_title", "")))
	var diff_tag := str(_active_track.get("difficulty_label", ""))
	song_title_lbl.text = "%s — %s  [%s]" % [str(_active_story.get("name", "")), track_title, diff_tag]
	song_title_lbl.add_theme_color_override("font_color", accent.lightened(0.22))
	pause_song_lbl.text = song_title_lbl.text
	conf_stage_name.text = str(_active_story.get("name", ""))
	conf_stage_name.add_theme_color_override("font_color", accent.lightened(0.18))
	conf_stage_arcana.text = "%s %s" % [str(_active_story.get("arcana_numeral", "")), str(_active_story.get("arcana_name", ""))]
	conf_stage_arcana.add_theme_color_override("font_color", Color("#C9DEFF"))
	conf_stage_venue.text = str(_active_story.get("venue", ""))
	conf_stage_venue.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
	conf_stage_bond.text = "Bond: %d/100" % GameState.get_confidant_bond(_active_confidant)
	_refresh_skin_badge()

	for child in conf_stage_stars.get_children():
		child.queue_free()
	var rank := GameState.get_confidant_rank(_active_confidant)
	for i in range(GameState.CONFIDANT_MAX_RANK):
		var st := TextureRect.new()
		st.custom_minimum_size = Vector2(18, 18)
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.texture = AnimeUITheme.get_icon("star_filled" if i < rank else "star_empty")
		conf_stage_stars.add_child(st)

	if reset_counters:
		score_val_lbl.text = "0"
		combo_val_lbl.text = "0x"
		acc_val_lbl.text = "100%"
		grade_preview_lbl.text = "%s: S" % StoryData.tr_ui("hangout_grade", "GRADE")
		grade_preview_lbl.add_theme_color_override("font_color", Color("#FFE066"))
		song_progress.value = 0.0
		song_time_lbl.text = "0:00 / 2:00"
		_on_frenzy_changed(false, 0, 0)
	else:
		_refresh_frenzy_badge_text(highway.is_frenzy_active(), highway.get_frenzy_tier())


func _on_vn_finished() -> void:
	if _phase == "intro_vn" and is_inside_tree():
		_start_rhythm_countdown()


func _start_rhythm_countdown() -> void:
	_phase = "countdown"
	_is_song_paused = false
	pause_overlay.visible = false
	pause_btn.visible = false
	_countdown_token += 1
	var my_token := _countdown_token
	_populate_rhythm_stage_labels(true)

	# Release UI button focus so keyboard keys go cleanly to RhythmHighway
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()

	SoundManager.stop_bgm(0.25)
	rhythm_audio.stop()
	highway.stop_song()
	countdown_label.visible = true

	for step_text in ["3", "2", "1", "GO!"]:
		if not is_inside_tree() or _countdown_token != my_token:
			return
		countdown_label.text = step_text
		countdown_label.add_theme_color_override("font_color", Color("#FFE066") if step_text == "GO!" else Color("#FFF5FA"))
		SoundManager.play_sfx("key_click", -6.0, 1.35 if step_text == "GO!" else 0.95)
		await get_tree().create_timer(0.46).timeout

	if not is_inside_tree() or _countdown_token != my_token:
		return
	countdown_label.visible = false
	_phase = "rhythm"
	pause_btn.visible = true

	# Start unique per-rank 2-minute OGG track
	var bgm_id: String = str(_active_track.get("bgm_id", SoundManager.get_hangout_track_id(_active_confidant, _active_rank)))
	var stream := SoundManager.get_bgm_stream(bgm_id, false)
	if stream != null:
		rhythm_audio.stream = stream
		rhythm_audio.stream_paused = false
		rhythm_audio.volume_db = -80.0 if SoundManager.is_muted else RHYTHM_BGM_VOLUME_DB
		rhythm_audio.play()

	var bpm: float = float(_active_track.get("bpm", 116))
	var bars: int = int(_active_track.get("bars", 56))
	var drop_beats: Array = _active_track.get("drop_beats", [])
	var accent := Color(_active_story.get("accent", "#7CD8FF"))
	highway.start_song(_active_confidant, _active_rank, bpm, bars, accent, rhythm_audio, drop_beats)


func _toggle_song_pause() -> void:
	if _phase != "rhythm" or _is_transitioning:
		return
	if _is_song_paused:
		_resume_song()
	else:
		_is_song_paused = true
		rhythm_audio.stream_paused = true
		highway.set_paused(true)
		if pixel_backdrop != null:
			pixel_backdrop.set_paused(true)
		pause_overlay.visible = true
		SoundManager.play_sfx("ui_click")


func _resume_song() -> void:
	if not _is_song_paused:
		return
	_is_song_paused = false
	pause_overlay.visible = false
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()
	SoundManager.play_sfx("ui_click")
	rhythm_audio.stream_paused = false
	highway.set_paused(false)
	if pixel_backdrop != null:
		pixel_backdrop.set_paused(false)


func _restart_song() -> void:
	SoundManager.play_sfx("ui_click")
	_is_song_paused = false
	pause_overlay.visible = false
	rhythm_audio.stop()
	highway.stop_song()
	_start_rhythm_countdown()


func _give_up_song() -> void:
	if _is_transitioning:
		return
	SoundManager.play_sfx("ui_click")
	_is_transitioning = true
	_is_song_paused = false
	pause_overlay.visible = false
	_countdown_token += 1
	rhythm_audio.stop()
	highway.stop_song()
	_fade_to_scene(DESKTOP_SCENE)


func _on_judgment(kind: String, combo: int, score: int, accuracy: float) -> void:
	score_val_lbl.text = str(score)
	combo_val_lbl.text = ("%dx (2X)" % combo) if highway.is_frenzy_active() else ("%dx" % combo)
	acc_val_lbl.text = "%d%%" % int(round(accuracy * 100.0))

	var grade_info := GameState.calculate_hangout_grade(accuracy)
	var g: String = grade_info["grade"]
	grade_preview_lbl.text = "%s: %s" % [StoryData.tr_ui("hangout_grade", "GRADE"), g]
	grade_preview_lbl.add_theme_color_override("font_color", _grade_color(g))

	# Live chibi avatar reactions
	var accent := Color(_active_story.get("accent", "#FF85B8"))
	if kind == "MISS" or kind == "HOLD_BREAK":
		mc_avatar.set_mood("dizzy", AnimeUITheme.SKY)
		conf_avatar.set_mood("worried", accent)
	elif combo >= 10:
		mc_avatar.set_mood("sparkle", AnimeUITheme.SKY)
		conf_avatar.set_mood("love", accent)
	elif kind != "HOLD_TICK":
		mc_avatar.set_mood("happy", AnimeUITheme.SKY)
		conf_avatar.set_mood("sparkle", accent)


func _refresh_frenzy_badge_text(active: bool, tier: int) -> void:
	if frenzy_badge_lbl == null:
		return
	if not active or tier <= 0:
		frenzy_badge_lbl.text = StoryData.tr_ui("hangout_frenzy_idle", "STREAK 100 -> 2X")
	elif tier == 1:
		frenzy_badge_lbl.text = StoryData.tr_ui("hangout_frenzy_active", "FRENZY 2X SCORE!")
	else:
		frenzy_badge_lbl.text = StoryData.tr_ui("hangout_frenzy_tier_badge", "FRENZY %d+ • 2X!") % (tier * 100)


func _apply_rhythm_panel_borders(frenzy_active: bool) -> void:
	if _active_skin.is_empty():
		return
	var p_bg: Color = _active_skin.get("panel_bg", Color("#22183B", 0.82))
	var f_bg: Color = _active_skin.get("frame_bg", Color("#1A1230", 0.76))
	var frenzy_border := Color("#FFE066")
	var p_border: Color = frenzy_border if frenzy_active else _active_skin.get("panel_border", AnimeUITheme.SKY)
	var p_border_alt: Color = frenzy_border if frenzy_active else _active_skin.get("panel_border_alt", AnimeUITheme.SAKURA)
	var f_border: Color = frenzy_border if frenzy_active else _active_skin.get("frame_border", AnimeUITheme.LAVENDER)
	left_panel.add_theme_stylebox_override("panel", RhythmSkinConfig.make_pixel_panel_style(p_bg, p_border, 3, 6))
	right_panel.add_theme_stylebox_override("panel", RhythmSkinConfig.make_pixel_panel_style(p_bg, p_border_alt, 3, 6))
	center_frame.add_theme_stylebox_override("panel", RhythmSkinConfig.make_pixel_panel_style(f_bg, f_border, 3, 6))


func _on_frenzy_changed(active: bool, tier: int, _milestone_combo: int) -> void:
	_refresh_frenzy_badge_text(active, tier)
	var accent := Color(_active_story.get("accent", "#FF85B8"))
	_apply_rhythm_panel_borders(active)
	if active:
		var fcol: Color = highway.get_frenzy_color()
		score_val_lbl.add_theme_color_override("font_color", Color("#FFE066"))
		combo_val_lbl.add_theme_color_override("font_color", fcol)
		frenzy_badge_lbl.add_theme_color_override("font_color", fcol)
		frenzy_badge_lbl.pivot_offset = frenzy_badge_lbl.size * 0.5
		frenzy_badge_lbl.scale = Vector2(1.22, 1.22)
		var tw := create_tween()
		tw.tween_property(frenzy_badge_lbl, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		mc_avatar.set_mood("sparkle", Color("#FFE066"))
		conf_avatar.set_mood("love", accent)
	else:
		score_val_lbl.remove_theme_color_override("font_color")
		combo_val_lbl.remove_theme_color_override("font_color")
		frenzy_badge_lbl.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
		frenzy_badge_lbl.scale = Vector2.ONE
		accent_wash.color = Color(accent.r, accent.g, accent.b, 0.04)


func _format_mmss(sec: float) -> String:
	var s := maxi(0, int(sec))
	return "%d:%02d" % [s / 60, s % 60]


func _on_song_progress(progress: float, elapsed_s: float, total_s: float) -> void:
	song_progress.value = progress * 100.0
	song_time_lbl.text = "%s / %s" % [_format_mmss(elapsed_s), _format_mmss(total_s)]


func _on_rhythm_finished(summary: Dictionary) -> void:
	_phase = "result"
	_is_song_paused = false
	pause_overlay.visible = false
	pause_btn.visible = false
	if rhythm_audio.playing:
		var fade_audio := create_tween()
		fade_audio.tween_property(rhythm_audio, "volume_db", -50.0, 0.35)
		fade_audio.tween_callback(rhythm_audio.stop)

	var acc: float = float(summary.get("accuracy", 0.0))
	var score: int = int(summary.get("score", 0))
	var max_combo: int = int(summary.get("max_combo", 0))
	_last_outcome = GameState.record_hangout_result(_active_confidant, acc, score, max_combo)
	_last_outcome["perfect"] = summary.get("perfect", 0)
	_last_outcome["good"] = summary.get("good", 0)
	_last_outcome["miss"] = summary.get("miss", 0)
	_last_outcome["hold_perfect"] = summary.get("hold_perfect", 0)
	_last_outcome["hold_break"] = summary.get("hold_break", 0)

	rhythm_view.visible = false
	result_view.visible = true
	_populate_result_card(_last_outcome, true)

	if _last_outcome["grade"] in ["S", "A"]:
		SoundManager.play_sfx("deploy_success", -3.0, 1.05)
	elif _last_outcome["grade"] == "D":
		SoundManager.play_sfx("deploy_bug", -4.0, 0.92)
	else:
		SoundManager.play_sfx("message_chime", -4.0, 1.0)


func _populate_result_card(outcome: Dictionary, animate: bool) -> void:
	var accent := Color(_active_story.get("accent", "#FF85B8"))
	var grade: String = outcome.get("grade", "B")
	var gcol := _grade_color(grade)
	var old_rank: int = int(outcome.get("old_rank", 2))
	var new_rank: int = int(outcome.get("new_rank", 2))
	var old_xp: int = int(outcome.get("old_xp", 120))
	var new_xp: int = int(outcome.get("new_xp", 120))
	var xp_delta: int = int(outcome.get("xp_delta", 0))
	var bond_delta: int = int(outcome.get("bond_delta", 0))
	var sanity_delta: int = int(round(float(outcome.get("sanity_delta", 0.0))))
	var tier: String = outcome.get("tier", "mid")

	result_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#24173B", 0.96), gcol, 22, 3, 18))
	result_title.text = "%s — %s" % [StoryData.tr_ui("hangout_result_title", "HANGOUT COMPLETE"), str(_active_story.get("name", ""))]
	result_title.add_theme_color_override("font_color", accent.lightened(0.22))

	var sp: String = _active_story.get("speaker", _active_story.get("name", _active_confidant))
	var mood_str := "love" if tier == "high" else ("dizzy" if tier == "low" else "happy")
	result_avatar.set_character(sp, mood_str, gcol)

	result_grade_lbl.text = "%s %s" % [StoryData.tr_ui("hangout_grade", "GRADE"), grade]
	result_grade_lbl.add_theme_color_override("font_color", gcol)

	if new_rank >= GameState.CONFIDANT_MAX_RANK:
		result_status_lbl.text = StoryData.tr_ui("hangout_status_max", "MAX RANK REACHED!")
		result_status_lbl.add_theme_color_override("font_color", Color("#FFE066"))
	elif new_rank > old_rank:
		result_status_lbl.text = StoryData.tr_ui("hangout_status_up", "SOCIAL LINK RANK UP!")
		result_status_lbl.add_theme_color_override("font_color", AnimeUITheme.MINT)
	elif new_rank < old_rank:
		result_status_lbl.text = StoryData.tr_ui("hangout_status_down", "RANK DROPPED!")
		result_status_lbl.add_theme_color_override("font_color", Color("#FF5C77"))
	elif new_rank <= 1 and (tier == "low" or int(outcome.get("new_bond", 50)) < 35):
		result_status_lbl.text = StoryData.tr_ui("hangout_status_low", "LOW RANK — BOND AT RISK!")
		result_status_lbl.add_theme_color_override("font_color", Color("#FF5C77"))
	else:
		result_status_lbl.text = StoryData.tr_ui("hangout_status_steady", "SOCIAL LINK PROGRESS!")
		result_status_lbl.add_theme_color_override("font_color", AnimeUITheme.SKY)

	result_quote_lbl.text = "\"%s\"" % str(_active_story.get("result_" + tier, ""))
	result_stats_lbl.text = "%s: %d  |  %s: %d%%  |  %s: %dx  |  P:%d  G:%d  M:%d  H:%d/%d" % [
		StoryData.tr_ui("hangout_score", "SCORE"), int(outcome.get("score", 0)),
		StoryData.tr_ui("hangout_acc", "ACCURACY"), int(round(float(outcome.get("accuracy", 0.0)) * 100.0)),
		StoryData.tr_ui("hangout_combo", "COMBO"), int(outcome.get("max_combo", 0)),
		int(outcome.get("perfect", 0)), int(outcome.get("good", 0)), int(outcome.get("miss", 0)),
		int(outcome.get("hold_perfect", 0)), int(outcome.get("hold_perfect", 0)) + int(outcome.get("hold_break", 0))
	]

	for child in result_stars_row.get_children():
		child.queue_free()
	for i in range(GameState.CONFIDANT_MAX_RANK):
		var st := TextureRect.new()
		st.custom_minimum_size = Vector2(24, 24)
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.texture = AnimeUITheme.get_icon("star_filled" if i < new_rank else "star_empty")
		result_stars_row.add_child(st)

	var is_low_rank := new_rank <= 1 and (tier == "low" or int(outcome.get("new_bond", 50)) < 35)
	var rank_tag := StoryData.tr_ui("hangout_rank_max", "RANK MAX") if new_rank >= GameState.CONFIDANT_MAX_RANK else (StoryData.tr_ui("hangout_rank_low", "RANK 1 [LOW]") if is_low_rank else (StoryData.tr_ui("hangout_rank_label", "RANK %d / %d") % [new_rank, GameState.CONFIDANT_MAX_RANK]))
	var xp_sign := "+" if xp_delta >= 0 else ""
	result_rank_lbl.text = "Rank %d -> %d (%s)   [%s%d XP]" % [old_rank, new_rank, rank_tag, xp_sign, xp_delta]
	result_rank_lbl.add_theme_color_override("font_color", gcol)

	result_xp_bar.max_value = 400.0
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = gcol
	fill_sb.set_corner_radius_all(8)
	result_xp_bar.add_theme_stylebox_override("fill", fill_sb)
	if animate:
		result_xp_bar.value = clampf(float(old_xp), 0.0, 400.0)
		var bar_tw := create_tween()
		bar_tw.tween_property(result_xp_bar, "value", clampf(float(new_xp), 0.0, 400.0), 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		result_xp_bar.value = clampf(float(new_xp), 0.0, 400.0)

	var bond_sign := "+" if bond_delta >= 0 else ""
	var san_sign := "+" if sanity_delta >= 0 else ""
	result_deltas_lbl.text = "Bond: %s%d (%d/100)   |   Sanity: %s%d   |   Energy: -%d   |   Time: +%dm" % [
		bond_sign, bond_delta, int(outcome.get("new_bond", 50)),
		san_sign, sanity_delta,
		int(GameState.HANGOUT_ENERGY_COST), GameState.HANGOUT_TIME_COST
	]
	result_deltas_lbl.add_theme_color_override("font_color", Color("#D8C6F2"))

	if bool(outcome.get("newly_maxed", false)):
		result_return_btn.text = StoryData.tr_ui("hangout_continue_max_btn", "Awaken MAX Rank! ->")
		AnimeUITheme.style_pastel_button(result_return_btn, Color("#FFE066"), Color("#B88B1D"))
	else:
		result_return_btn.text = StoryData.tr_ui("hangout_return_btn", "Return to Desk ->")
		AnimeUITheme.style_pastel_button(result_return_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)


func _grade_color(g: String) -> Color:
	match g:
		"S":
			return Color("#FFE066")
		"A":
			return AnimeUITheme.MINT
		"B":
			return AnimeUITheme.SKY
		"C":
			return AnimeUITheme.PEACH
	return Color("#FF5C77")


func _on_lang_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	StoryData.toggle_language()


func _on_mute_pressed() -> void:
	var muted := SoundManager.toggle_mute()
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if muted else "sound_on")
	if rhythm_audio != null and rhythm_audio.playing:
		rhythm_audio.volume_db = -80.0 if muted else RHYTHM_BGM_VOLUME_DB
	if not muted:
		SoundManager.play_sfx("ui_click")


func _on_back_pressed() -> void:
	if _phase != "select" or _is_transitioning:
		return
	SoundManager.play_sfx("ui_click")
	_is_transitioning = true
	_fade_to_scene(DESKTOP_SCENE)


func _on_result_return_pressed() -> void:
	if _is_transitioning:
		return
	SoundManager.play_sfx("ui_click")
	_is_transitioning = true

	# Trigger Persona-style MAX Confidant ceremony if player just hit Rank 5 MAX!
	if bool(_last_outcome.get("newly_maxed", false)):
		GameState.pending_arcana_event = {
			"mode": "rank_max",
			"confidant_id": _active_confidant,
			"return_scene": DESKTOP_SCENE
		}
		_fade_to_scene(ARCANA_SCENE)
		return

	_fade_to_scene(DESKTOP_SCENE)


func _fade_to_scene(scene_path: String) -> void:
	fade_overlay.visible = true
	fade_overlay.color = Color(0.05, 0.03, 0.10, 0.0)
	var tw := create_tween()
	tw.tween_property(fade_overlay, "color:a", 1.0, 0.35)
	tw.tween_callback(func() -> void:
		if is_inside_tree():
			get_tree().change_scene_to_file(scene_path)
	)
