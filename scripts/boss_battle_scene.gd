extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")
const ChibiAvatarScript := preload("res://scripts/chibi_avatar.gd")
const DESKTOP_SCENE := "res://scenes/desktop_main.tscn"

# --- BATTLE STATE ---
var _boss_data: Dictionary = {}
var _boss_max_hp: int = 100
var _boss_hp: int = 100
var _boss_atk: int = 12
var _boss_shield: int = 2
var _boss_max_shield: int = 2
var _boss_stunned: int = 0
var _boss_vuln: int = 0
var _boss_intent: Dictionary = {}
var _boss_intents_pool: Array = []
var _prior_losses: int = 0
var _max_losses: int = 3

var _player_hp: float = 80.0 # Energy
var _player_mp: float = 80.0 # Sanity
var _player_guard: bool = false
var _player_barrier: bool = false
var _player_overdrive: int = 0
var _player_haste: bool = false
var _player_counter: bool = false
var _player_atk_buff: int = 0
var _player_fatigued: int = 0
var _assists_left: int = 2
var _used_assists: Array[String] = []

var _turn: int = 1
var _is_player_turn: bool = true
var _battle_over: bool = false
var _active_tab: String = "lang" # "lang" | "tree" | "assist"
var _final_outcome: Dictionary = {}

# --- UI NODES ---
var _boss_name_lbl: Label
var _boss_sub_lbl: Label
var _loss_pill: PanelContainer
var _loss_lbl: Label
var _boss_hp_bar: ProgressBar
var _boss_hp_lbl: Label
var _boss_status_lbl: Label
var _intent_lbl: Label
var _turn_lbl: Label
var _mc_avatar: Control
var _boss_visual: Control
var _mc_hp_bar: ProgressBar
var _mc_hp_lbl: Label
var _mc_mp_bar: ProgressBar
var _mc_mp_lbl: Label
var _mc_buff_lbl: Label
var _combat_log: RichTextLabel
var _float_layer: Control
var _core_row: HBoxContainer
var _tab_lang_btn: Button
var _tab_tree_btn: Button
var _tab_assist_btn: Button
var _skill_grid: GridContainer
var _result_overlay: ColorRect
var _result_title: Label
var _result_body: RichTextLabel
var _return_btn: Button


class BossVisual extends Control:
	var visual_kind: String = "hydra"
	var accent: Color = Color("#FF4D6D")
	var shield_count: int = 0
	var flash_alpha: float = 0.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		if flash_alpha > 0.0:
			flash_alpha = maxf(0.0, flash_alpha - delta * 3.5)
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5 + Vector2(0.0, sin(_t * 2.8) * 5.0)
		var base_col := accent.lerp(Color.WHITE, flash_alpha)
		var dark_col := Color("#1C102B").lerp(Color.WHITE, flash_alpha * 0.6)

		draw_circle(c, 58.0 + sin(_t * 4.0) * 3.5, Color(accent, 0.14))
		if shield_count > 0:
			draw_arc(c, 66.0, 0.0, TAU, 36, Color("#7CD8FF", 0.80), 3.0)

		match visual_kind:
			"sentinel":
				var rect := Rect2(c - Vector2(38, 38), Vector2(76, 76))
				draw_rect(rect, dark_col, true)
				draw_rect(rect, base_col, false, 4.0)
				draw_rect(Rect2(c - Vector2(24, 10), Vector2(48, 14)), base_col, true)
			"dragon":
				var horns_l := PackedVector2Array([c + Vector2(-36, -12), c + Vector2(-54, -48), c + Vector2(-16, -28)])
				var horns_r := PackedVector2Array([c + Vector2(36, -12), c + Vector2(54, -48), c + Vector2(16, -28)])
				draw_colored_polygon(horns_l, base_col)
				draw_colored_polygon(horns_r, base_col)
				draw_circle(c, 40.0, dark_col)
				draw_arc(c, 40.0, 0.0, TAU, 28, base_col, 4.0)
			"phantom":
				var cloak := PackedVector2Array([
					c + Vector2(0, -46), c + Vector2(40, -8), c + Vector2(46, 40),
					c + Vector2(16, 28), c + Vector2(0, 44), c + Vector2(-16, 28),
					c + Vector2(-46, 40), c + Vector2(-40, -8)
				])
				draw_colored_polygon(cloak, dark_col)
				draw_polyline(cloak, base_col, 3.5, true)
			"leviathan":
				var fin_l := PackedVector2Array([c + Vector2(-36, 0), c + Vector2(-58, -18), c + Vector2(-48, 22)])
				var fin_r := PackedVector2Array([c + Vector2(36, 0), c + Vector2(58, -18), c + Vector2(48, 22)])
				draw_colored_polygon(fin_l, base_col)
				draw_colored_polygon(fin_r, base_col)
				draw_circle(c, 42.0, dark_col)
				draw_arc(c, 42.0, 0.0, TAU, 32, base_col, 4.0)
			_:
				draw_line(c + Vector2(-22, -32), c + Vector2(-42, -54), base_col, 4.0)
				draw_line(c + Vector2(22, -32), c + Vector2(42, -54), base_col, 4.0)
				draw_circle(c + Vector2(-42, -54), 5.5, base_col)
				draw_circle(c + Vector2(42, -54), 5.5, base_col)
				draw_circle(c, 42.0, dark_col)
				draw_arc(c, 42.0, 0.0, TAU, 32, base_col, 4.0)

		var eye_col := Color("#FFF5FA") if flash_alpha < 0.3 else Color("#FFE066")
		draw_rect(Rect2(c + Vector2(-20, -9), Vector2(12, 9)), eye_col, true)
		draw_rect(Rect2(c + Vector2(8, -9), Vector2(12, 9)), eye_col, true)
		draw_line(c + Vector2(-16, 16), c + Vector2(-5, 11), base_col, 3.0)
		draw_line(c + Vector2(-5, 11), c + Vector2(5, 18), base_col, 3.0)
		draw_line(c + Vector2(5, 18), c + Vector2(16, 11), base_col, 3.0)


func _ready() -> void:
	theme = AnimeUITheme.build_theme()
	GameState.is_boss_battle_mode = true
	GameState.is_paused = true

	_boss_data = GameState.pending_boss_battle.duplicate(true)
	if _boss_data.is_empty():
		_boss_data = GameState.prepare_boss_battle(0)

	_boss_max_hp = int(_boss_data.get("max_hp", 100))
	_boss_hp = _boss_max_hp
	_boss_atk = int(_boss_data.get("atk", 12))
	_boss_max_shield = int(_boss_data.get("shield", 2))
	_boss_shield = _boss_max_shield
	_boss_intents_pool = _boss_data.get("intents", [])
	_prior_losses = int(_boss_data.get("loss_count", GameState.active_gig_boss_losses))
	_max_losses = int(_boss_data.get("max_losses", GameState.MAX_BOSS_LOSS_STREAK))

	_player_hp = clampf(GameState.energy, 25.0, 100.0)
	_player_mp = clampf(GameState.sanity, 25.0, 100.0)
	if GameState.has_skill("vip_network"):
		_assists_left = 3
	if GameState.has_skill("proxy_swarm"):
		_player_barrier = true

	_build_ui()
	_roll_next_intent()
	_refresh_ui()
	_log_entry((
		"[color=#ff85b8][b]BOSS ENCOUNTER![/b][/color] [b]%s[/b] blocks your deploy! Pick any card below — exact damage & effects are shown on each card."
		if StoryData.current_lang == "en"
		else "[color=#ff85b8][b]BOSS MUNCUL![/b][/color] [b]%s[/b] menghadang deploy! Pilih kartu di bawah — efek & damage tertulis jelas di tiap kartu."
	) % _get_boss_name())
	SoundManager.play_bgm("darknet", 0.4)


func _get_boss_name() -> String:
	if _boss_data.has("name"):
		return str(_boss_data["name"])
	return str(_boss_data.get("name_id" if StoryData.current_lang == "id" else "name_en", "Bug Boss"))


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#120C22")
	add_child(bg)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 20)
	root_margin.add_theme_constant_override("margin_top", 14)
	root_margin.add_theme_constant_override("margin_right", 20)
	root_margin.add_theme_constant_override("margin_bottom", 14)
	add_child(root_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	root_margin.add_child(vbox)

	# --- TOP BOSS HEADER ---
	var boss_panel := PanelContainer.new()
	var boss_accent := Color(str(_boss_data.get("color", "#FF4D6D")))
	boss_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#201435", 0.98), boss_accent, 16, 2, 10))
	vbox.add_child(boss_panel)

	var bm := MarginContainer.new()
	bm.add_theme_constant_override("margin_left", 18)
	bm.add_theme_constant_override("margin_top", 10)
	bm.add_theme_constant_override("margin_right", 18)
	bm.add_theme_constant_override("margin_bottom", 10)
	boss_panel.add_child(bm)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 6)
	bm.add_child(bv)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	bv.add_child(top_row)

	var boss_icon := TextureRect.new()
	boss_icon.texture = AnimeUITheme.get_icon("boss")
	boss_icon.custom_minimum_size = Vector2(24, 24)
	boss_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top_row.add_child(boss_icon)

	var name_col := VBoxContainer.new()
	name_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_col.add_theme_constant_override("separation", 1)
	top_row.add_child(name_col)

	_boss_name_lbl = Label.new()
	_boss_name_lbl.add_theme_font_size_override("font_size", 18)
	_boss_name_lbl.add_theme_color_override("font_color", boss_accent.lightened(0.28))
	name_col.add_child(_boss_name_lbl)

	_boss_sub_lbl = Label.new()
	_boss_sub_lbl.add_theme_font_size_override("font_size", 12)
	_boss_sub_lbl.add_theme_color_override("font_color", Color("#C9B8E6"))
	name_col.add_child(_boss_sub_lbl)

	_loss_pill = PanelContainer.new()
	var loss_sb := StyleBoxFlat.new()
	loss_sb.bg_color = Color("#4B1B2D", 0.95)
	loss_sb.border_color = Color("#FF5C77")
	loss_sb.set_border_width_all(2)
	loss_sb.set_corner_radius_all(8)
	loss_sb.content_margin_left = 10
	loss_sb.content_margin_right = 10
	loss_sb.content_margin_top = 4
	loss_sb.content_margin_bottom = 4
	_loss_pill.add_theme_stylebox_override("panel", loss_sb)
	_loss_lbl = Label.new()
	_loss_lbl.add_theme_font_size_override("font_size", 12)
	_loss_lbl.add_theme_color_override("font_color", Color("#FFD6DF"))
	_loss_pill.add_child(_loss_lbl)
	top_row.add_child(_loss_pill)

	_turn_lbl = Label.new()
	_turn_lbl.add_theme_font_size_override("font_size", 14)
	_turn_lbl.add_theme_color_override("font_color", Color("#FFE082"))
	top_row.add_child(_turn_lbl)

	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override("separation", 10)
	bv.add_child(hp_row)

	_boss_hp_bar = ProgressBar.new()
	_boss_hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boss_hp_bar.custom_minimum_size = Vector2(0, 18)
	_boss_hp_bar.show_percentage = false
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = boss_accent
	hp_fill.set_corner_radius_all(8)
	_boss_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	hp_row.add_child(_boss_hp_bar)

	_boss_hp_lbl = Label.new()
	_boss_hp_lbl.custom_minimum_size = Vector2(120, 0)
	_boss_hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_boss_hp_lbl.add_theme_font_size_override("font_size", 14)
	_boss_hp_lbl.add_theme_color_override("font_color", Color("#FFF5FA"))
	hp_row.add_child(_boss_hp_lbl)

	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 12)
	bv.add_child(status_row)

	_boss_status_lbl = Label.new()
	_boss_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boss_status_lbl.add_theme_font_size_override("font_size", 12)
	_boss_status_lbl.add_theme_color_override("font_color", Color("#9BE0FF"))
	status_row.add_child(_boss_status_lbl)

	var intent_pill := PanelContainer.new()
	var intent_sb := StyleBoxFlat.new()
	intent_sb.bg_color = Color("#3A2416", 0.96)
	intent_sb.border_color = Color("#FFB478")
	intent_sb.set_border_width_all(2)
	intent_sb.set_corner_radius_all(8)
	intent_sb.content_margin_left = 10
	intent_sb.content_margin_right = 10
	intent_sb.content_margin_top = 4
	intent_sb.content_margin_bottom = 4
	intent_pill.add_theme_stylebox_override("panel", intent_sb)
	_intent_lbl = Label.new()
	_intent_lbl.add_theme_font_size_override("font_size", 13)
	_intent_lbl.add_theme_color_override("font_color", Color("#FFE0B8"))
	intent_pill.add_child(_intent_lbl)
	status_row.add_child(intent_pill)

	# --- CENTER ARENA (MC + COMBAT LOG + BOSS) ---
	var arena := HBoxContainer.new()
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena.add_theme_constant_override("separation", 14)
	vbox.add_child(arena)

	# Left: MC Card
	var mc_panel := PanelContainer.new()
	mc_panel.custom_minimum_size = Vector2(250, 0)
	mc_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1C1536", 0.96), AnimeUITheme.SKY, 16, 2, 8))
	arena.add_child(mc_panel)

	var mcm := MarginContainer.new()
	mcm.add_theme_constant_override("margin_left", 14)
	mcm.add_theme_constant_override("margin_top", 10)
	mcm.add_theme_constant_override("margin_right", 14)
	mcm.add_theme_constant_override("margin_bottom", 10)
	mc_panel.add_child(mcm)

	var mcv := VBoxContainer.new()
	mcv.add_theme_constant_override("separation", 6)
	mcm.add_child(mcv)

	var avatar_box := CenterContainer.new()
	avatar_box.custom_minimum_size = Vector2(0, 94)
	_mc_avatar = ChibiAvatarScript.new()
	_mc_avatar.custom_minimum_size = Vector2(90, 90)
	avatar_box.add_child(_mc_avatar)
	mcv.add_child(avatar_box)
	_mc_avatar.set_character("MC", "focused", AnimeUITheme.SKY)

	var mc_title := Label.new()
	mc_title.text = "MC • Lv.%d %s" % [GameState.dev_level, GameState.get_career_rank_title()]
	mc_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mc_title.add_theme_font_size_override("font_size", 13)
	mc_title.add_theme_color_override("font_color", Color("#D8F3FF"))
	mcv.add_child(mc_title)

	_mc_hp_lbl = Label.new()
	_mc_hp_lbl.add_theme_font_size_override("font_size", 13)
	_mc_hp_lbl.add_theme_color_override("font_color", Color("#FFE680"))
	mcv.add_child(_mc_hp_lbl)
	_mc_hp_bar = ProgressBar.new()
	_mc_hp_bar.custom_minimum_size = Vector2(0, 12)
	_mc_hp_bar.show_percentage = false
	var mc_hp_fill := StyleBoxFlat.new()
	mc_hp_fill.bg_color = Color("#FFE066")
	mc_hp_fill.set_corner_radius_all(6)
	_mc_hp_bar.add_theme_stylebox_override("fill", mc_hp_fill)
	mcv.add_child(_mc_hp_bar)

	_mc_mp_lbl = Label.new()
	_mc_mp_lbl.add_theme_font_size_override("font_size", 13)
	_mc_mp_lbl.add_theme_color_override("font_color", Color("#D2B5FF"))
	mcv.add_child(_mc_mp_lbl)
	_mc_mp_bar = ProgressBar.new()
	_mc_mp_bar.custom_minimum_size = Vector2(0, 12)
	_mc_mp_bar.show_percentage = false
	var mc_mp_fill := StyleBoxFlat.new()
	mc_mp_fill.bg_color = AnimeUITheme.LAVENDER
	mc_mp_fill.set_corner_radius_all(6)
	_mc_mp_bar.add_theme_stylebox_override("fill", mc_mp_fill)
	mcv.add_child(_mc_mp_bar)

	_mc_buff_lbl = Label.new()
	_mc_buff_lbl.add_theme_font_size_override("font_size", 12)
	_mc_buff_lbl.add_theme_color_override("font_color", AnimeUITheme.MINT)
	_mc_buff_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mcv.add_child(_mc_buff_lbl)

	# Center: Combat Log
	var log_panel := PanelContainer.new()
	log_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#17112B", 0.96), Color("#5E4B8B"), 16, 2, 6))
	arena.add_child(log_panel)

	var lm := MarginContainer.new()
	lm.add_theme_constant_override("margin_left", 14)
	lm.add_theme_constant_override("margin_top", 10)
	lm.add_theme_constant_override("margin_right", 14)
	lm.add_theme_constant_override("margin_bottom", 10)
	log_panel.add_child(lm)

	_combat_log = RichTextLabel.new()
	_combat_log.bbcode_enabled = true
	_combat_log.scroll_following = true
	_combat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_combat_log.add_theme_font_size_override("normal_font_size", 13)
	_combat_log.add_theme_font_size_override("bold_font_size", 13)
	lm.add_child(_combat_log)

	# Right: Boss Visual Stage
	var boss_stage := PanelContainer.new()
	boss_stage.custom_minimum_size = Vector2(230, 0)
	boss_stage.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#22102E", 0.96), boss_accent, 16, 2, 8))
	arena.add_child(boss_stage)

	var bv_inst := BossVisual.new()
	bv_inst.visual_kind = str(_boss_data.get("visual", "hydra"))
	bv_inst.accent = boss_accent
	bv_inst.shield_count = _boss_shield
	bv_inst.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bv_inst.size_flags_vertical = Control.SIZE_EXPAND_FILL
	boss_stage.add_child(bv_inst)
	_boss_visual = bv_inst

	# --- BOTTOM TACTICAL ACTION DECK ---
	var deck_panel := PanelContainer.new()
	deck_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1C1335", 0.98), AnimeUITheme.SAKURA, 16, 2, 10))
	vbox.add_child(deck_panel)

	var dm := MarginContainer.new()
	dm.add_theme_constant_override("margin_left", 14)
	dm.add_theme_constant_override("margin_top", 10)
	dm.add_theme_constant_override("margin_right", 14)
	dm.add_theme_constant_override("margin_bottom", 12)
	deck_panel.add_child(dm)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 8)
	dm.add_child(dv)

	_core_row = HBoxContainer.new()
	_core_row.add_theme_constant_override("separation", 10)
	dv.add_child(_core_row)

	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	dv.add_child(tab_row)

	_tab_lang_btn = Button.new()
	_tab_lang_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_lang_btn.pressed.connect(func() -> void: _switch_tab("lang"))
	tab_row.add_child(_tab_lang_btn)

	_tab_tree_btn = Button.new()
	_tab_tree_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_tree_btn.pressed.connect(func() -> void: _switch_tab("tree"))
	tab_row.add_child(_tab_tree_btn)

	_tab_assist_btn = Button.new()
	_tab_assist_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_assist_btn.pressed.connect(func() -> void: _switch_tab("assist"))
	tab_row.add_child(_tab_assist_btn)

	var skill_scroll := ScrollContainer.new()
	skill_scroll.custom_minimum_size = Vector2(0, 194)
	skill_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dv.add_child(skill_scroll)

	_skill_grid = GridContainer.new()
	_skill_grid.columns = 2
	_skill_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skill_grid.add_theme_constant_override("h_separation", 10)
	_skill_grid.add_theme_constant_override("v_separation", 8)
	skill_scroll.add_child(_skill_grid)

	# Floating combat popup layer
	_float_layer = Control.new()
	_float_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_float_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_float_layer)

	# --- RESULT OVERLAY ---
	_result_overlay = ColorRect.new()
	_result_overlay.visible = false
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.color = Color(0.05, 0.03, 0.12, 0.82)
	add_child(_result_overlay)

	var r_center := CenterContainer.new()
	r_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(r_center)

	var r_panel := PanelContainer.new()
	r_panel.custom_minimum_size = Vector2(540, 340)
	r_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#24183D", 0.98), AnimeUITheme.MINT, 22, 3, 18))
	r_center.add_child(r_panel)

	var rm := MarginContainer.new()
	rm.add_theme_constant_override("margin_left", 24)
	rm.add_theme_constant_override("margin_top", 20)
	rm.add_theme_constant_override("margin_right", 24)
	rm.add_theme_constant_override("margin_bottom", 20)
	r_panel.add_child(rm)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 14)
	rm.add_child(rv)

	_result_title = Label.new()
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title.add_theme_font_size_override("font_size", 22)
	rv.add_child(_result_title)

	_result_body = RichTextLabel.new()
	_result_body.bbcode_enabled = true
	_result_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(_result_body)

	_return_btn = Button.new()
	AnimeUITheme.style_pastel_button(_return_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	_return_btn.text = StoryData.tr_ui("boss_return_btn", "Return to Desk ->")
	_return_btn.pressed.connect(_on_return_pressed)
	rv.add_child(_return_btn)


## Builds a high-contrast dark RPG Skill Card button with clear Tag, Title, Cost, and visible Effect line.
func _make_skill_card(
	tag_text: String,
	title_text: String,
	cost_text: String,
	effect_text: String,
	accent: Color,
	is_disabled: bool,
	on_pressed: Callable,
	min_h: int = 74
) -> Button:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, min_h)
	btn.disabled = is_disabled
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not is_disabled else Control.CURSOR_ARROW

	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color("#1F1738", 0.98)
	normal_sb.border_color = accent
	normal_sb.border_width_left = 5
	normal_sb.border_width_top = 2
	normal_sb.border_width_right = 2
	normal_sb.border_width_bottom = 3
	normal_sb.set_corner_radius_all(10)

	var hover_sb := normal_sb.duplicate()
	hover_sb.bg_color = Color("#2C214E", 0.98)
	hover_sb.border_color = accent.lightened(0.25)

	var pressed_sb := normal_sb.duplicate()
	pressed_sb.bg_color = Color("#17102B", 0.98)

	var disabled_sb := normal_sb.duplicate()
	disabled_sb.bg_color = Color("#161124", 0.85)
	disabled_sb.border_color = Color("#44395E")

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("disabled", disabled_sb)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_bottom", 8)
	btn.add_child(m)

	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 4)
	m.add_child(v)

	var hdr := HBoxContainer.new()
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_theme_constant_override("separation", 8)
	v.add_child(hdr)

	var tag_lbl := Label.new()
	tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_lbl.text = tag_text
	tag_lbl.add_theme_font_size_override("font_size", 11)
	tag_lbl.add_theme_color_override("font_color", Color("#7C7099") if is_disabled else accent.lightened(0.2))
	hdr.add_child(tag_lbl)

	var title_lbl := Label.new()
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.text = title_text
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", Color("#8E82A8") if is_disabled else Color("#FFF5FA"))
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hdr.add_child(title_lbl)

	var cost_lbl := Label.new()
	cost_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_lbl.text = cost_text
	cost_lbl.add_theme_font_size_override("font_size", 12)
	cost_lbl.add_theme_color_override("font_color", Color("#7C7099") if is_disabled else (AnimeUITheme.MINT if cost_text == "FREE" or cost_text == "GRATIS" else Color("#D8B8FF")))
	hdr.add_child(cost_lbl)

	var desc_lbl := Label.new()
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_lbl.text = effect_text
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", Color("#746A8E") if is_disabled else Color("#DDD3F5"))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(desc_lbl)

	btn.pressed.connect(on_pressed)
	return btn


func _get_basic_strike_dmg() -> int:
	var dmg := 14 + (GameState.dev_level - 1) * 2 + GameState.cpu_ram_level * 3
	if GameState.has_skill("clean_syntax"):
		dmg = int(round(float(dmg) * 1.15))
	return dmg


func _preview_player_damage(base_dmg: int, ignore_shield: bool = false) -> int:
	var dmg := float(base_dmg)
	if _player_overdrive > 0:
		dmg *= 2.0
	if _player_haste:
		dmg *= 1.4
	if _player_atk_buff > 0:
		dmg *= 1.3
	if _player_fatigued > 0:
		dmg *= 0.78
	if _boss_vuln > 0:
		dmg *= 1.35
	if _boss_shield > 0 and not ignore_shield:
		dmg *= 0.65
	return maxi(1, int(round(dmg)))


func _calc_player_damage(base_dmg: int, ignore_shield: bool = false) -> int:
	var dmg := _preview_player_damage(base_dmg, ignore_shield)
	if _player_haste:
		_player_haste = false
	return dmg


func _roll_next_intent() -> void:
	# Pull custom intents from JSON boss data if present
	if not _boss_intents_pool.is_empty():
		var chosen: Dictionary = {}
		if _boss_shield == 0 and _turn % 3 == 0:
			for it in _boss_intents_pool:
				if str(it.get("type", "")) == "shield":
					chosen = it
					break
		if chosen.is_empty():
			var non_shield: Array = []
			for it in _boss_intents_pool:
				if str(it.get("type", "")) != "shield":
					non_shield.append(it)
			var src: Array = non_shield if not non_shield.is_empty() else _boss_intents_pool
			chosen = src[(_turn + randi() % src.size()) % src.size()]

		var itype: String = str(chosen.get("type", "attack"))
		var name_str: String = str(chosen.get("label", "Boss Strike"))
		if itype == "shield":
			var heal := int(round(float(_boss_max_hp) * float(chosen.get("heal_pct", 0.08))))
			var sg := int(chosen.get("shield_gain", 2))
			_boss_intent = {
				"type": "shield",
				"heal": heal,
				"shield_gain": sg,
				"summary": "%s (+%d Shield, +%d HP)" % [name_str, sg, heal]
			}
		elif itype == "drain":
			var dmg := int(round(float(_boss_atk) * float(chosen.get("mult", 0.8))))
			var mp_d := int(chosen.get("mp_dmg", 10))
			_boss_intent = {
				"type": "drain",
				"dmg": dmg,
				"mp_dmg": mp_d,
				"summary": "%s (-%d HP, -%d MP)" % [name_str, dmg, mp_d]
			}
		elif itype == "heavy":
			var dmg := int(round(float(_boss_atk) * float(chosen.get("mult", 1.25))))
			_boss_intent = {
				"type": "heavy",
				"dmg": dmg,
				"summary": "%s (-%d HP + Fatigue!)" % [name_str, dmg]
			}
		else:
			var dmg := int(round(float(_boss_atk) * float(chosen.get("mult", 1.0))))
			_boss_intent = {
				"type": "attack",
				"dmg": dmg,
				"summary": "%s (-%d HP)" % [name_str, dmg]
			}
		return

	# Safe fallback if a custom JSON boss omits intents
	var dmg := _boss_atk
	_boss_intent = {"type": "attack", "dmg": dmg, "summary": "Crash Slam (-%d HP)" % dmg}


func _switch_tab(tab_id: String) -> void:
	SoundManager.play_sfx("ui_click")
	_active_tab = tab_id
	_refresh_ui()


func _refresh_ui() -> void:
	var badge_str := StoryData.tr_ui("boss_title_badge", "PRODUCTION BOSS BATTLE")
	_boss_name_lbl.text = "%s — %s (W%d)" % [badge_str, _get_boss_name(), GameState.current_week]
	var sub := str(_boss_data.get("subtitle", ""))
	_boss_sub_lbl.visible = sub != ""
	_boss_sub_lbl.text = sub

	if _prior_losses > 0:
		_loss_pill.visible = true
		if _prior_losses + 1 >= _max_losses:
			_loss_lbl.text = (
				"LOSSES %d/%d — FINAL ATTEMPT!"
				if StoryData.current_lang == "en"
				else "KALAH %d/%d — KESEMPATAN TERAKHIR!"
			) % [_prior_losses, _max_losses]
		else:
			_loss_lbl.text = (
				"LOSSES %d/%d (3 cancels gig)"
				if StoryData.current_lang == "en"
				else "KALAH %d/%d (3x batal)"
			) % [_prior_losses, _max_losses]
	else:
		_loss_pill.visible = false

	_turn_lbl.text = "TURN %d" % _turn
	_boss_hp_bar.max_value = _boss_max_hp
	_boss_hp_bar.value = _boss_hp
	_boss_hp_lbl.text = "%d / %d HP" % [_boss_hp, _boss_max_hp]

	var b_status: Array[String] = []
	if _boss_shield > 0:
		b_status.append(
			("SHIELD %d/%d (Boss takes -35%% DMG)" if StoryData.current_lang == "en" else "SHIELD %d/%d (DMG ke Boss -35%%)")
			% [_boss_shield, _boss_max_shield]
		)
	else:
		b_status.append("SHIELD BROKEN!" if StoryData.current_lang == "en" else "SHIELD PECAH!")
	if _boss_stunned > 0:
		b_status.append("STUNNED")
	if _boss_vuln > 0:
		b_status.append("VULNERABLE +35%% DMG (%dt)" % _boss_vuln)
	_boss_status_lbl.text = "  •  ".join(PackedStringArray(b_status))

	var intent_txt: String = str(_boss_intent.get("summary", "..."))
	if _boss_stunned > 0:
		intent_txt = "STUNNED (Skips turn!)" if StoryData.current_lang == "en" else "TERHENTI (Lewati giliran!)"
	_intent_lbl.text = StoryData.tr_ui("boss_intent_prefix", "NEXT INTENT: %s") % intent_txt

	if _boss_visual != null:
		_boss_visual.shield_count = _boss_shield

	_mc_hp_bar.max_value = 100.0
	_mc_hp_bar.value = _player_hp
	AnimeUITheme.set_label_icon_text(_mc_hp_lbl, "HP {icon:stat_energy}: %d / 100" % int(round(_player_hp)), 14)
	_mc_mp_bar.max_value = 100.0
	_mc_mp_bar.value = _player_mp
	AnimeUITheme.set_label_icon_text(_mc_mp_lbl, "MP {icon:stat_sanity}: %d / 100" % int(round(_player_mp)), 14)

	var buffs: Array[String] = []
	if _player_guard:
		buffs.append("GUARD (-50%% DMG)")
	if _player_barrier:
		buffs.append("BARRIER (Blocks hit)")
	if _player_overdrive > 0:
		buffs.append("OVERDRIVE 2x (%dt)" % _player_overdrive)
	if _player_haste:
		buffs.append("HASTE (+40%% DMG)")
	if _player_counter:
		buffs.append("COUNTER READY")
	if _player_atk_buff > 0:
		buffs.append("ATK+30%% (%dt)" % _player_atk_buff)
	if _player_fatigued > 0:
		buffs.append("FATIGUED -22%% DMG (%dt)" % _player_fatigued)
	_mc_buff_lbl.text = ("Active: " if StoryData.current_lang == "en" else "Efek Aktif: ") + (", ".join(PackedStringArray(buffs)) if not buffs.is_empty() else "-")

	# Rebuild Core Action Cards (live damage preview!)
	for child in _core_row.get_children():
		child.queue_free()
	var can_act := _is_player_turn and not _battle_over
	var free_lbl := "GRATIS" if StoryData.current_lang == "id" else "FREE"
	var live_strike := _preview_player_damage(_get_basic_strike_dmg(), false)
	var strike_sh := 2 if GameState.has_skill("jit_compiler") else 1
	var strike_eff := (
		"Serang %d DMG • Kurangi %d Shield • Pulihkan +6 MP"
		if StoryData.current_lang == "id"
		else "Deal %d DMG • Break %d Shield • Restore +6 MP"
	) % [live_strike, strike_sh]
	_core_row.add_child(_make_skill_card("[CORE]", "Code Strike", free_lbl, strike_eff, AnimeUITheme.MINT, not can_act, _on_basic_strike, 62))

	var guard_eff := (
		"Kurangi DMG Boss -50%% giliran ini • Hapus Lelah • +10 MP"
		if StoryData.current_lang == "id"
		else "Halve incoming Boss DMG this turn • Cleanse Fatigue • +10 MP"
	)
	_core_row.add_child(_make_skill_card("[CORE]", "Refactor Guard", free_lbl, guard_eff, AnimeUITheme.SKY, not can_act, _on_guard, 62))

	_tab_lang_btn.text = StoryData.tr_ui("boss_tab_lang", "LANGUAGE SKILLS")
	_tab_tree_btn.text = StoryData.tr_ui("boss_tab_tree", "TREE ABILITIES")
	_tab_assist_btn.text = StoryData.tr_ui("boss_tab_assist", "CONFIDANT ASSISTS (%d left)") % _assists_left
	AnimeUITheme.style_pastel_button(_tab_lang_btn, AnimeUITheme.SKY if _active_tab == "lang" else Color("#30234E"), AnimeUITheme.SKY_DEEP, AnimeUITheme.DARK_TEXT if _active_tab == "lang" else AnimeUITheme.CREAM_TEXT)
	AnimeUITheme.style_pastel_button(_tab_tree_btn, Color("#FFE066") if _active_tab == "tree" else Color("#30234E"), Color("#C4941A"), AnimeUITheme.DARK_TEXT if _active_tab == "tree" else AnimeUITheme.CREAM_TEXT)
	AnimeUITheme.style_pastel_button(_tab_assist_btn, AnimeUITheme.SAKURA if _active_tab == "assist" else Color("#30234E"), AnimeUITheme.SAKURA_DEEP, AnimeUITheme.DARK_TEXT if _active_tab == "assist" else AnimeUITheme.CREAM_TEXT)

	_refresh_skill_grid()


func _get_language_skill_live_effect(lang_id: String, sk: Dictionary, m_lv: int) -> String:
	var mastery_mult := 1.0 + float(m_lv - 1) * 0.15
	var base := int(round(float(sk["base_dmg"]) * mastery_mult))
	var kind: String = str(sk.get("kind", ""))
	var is_id := StoryData.current_lang == "id"
	match kind:
		"cleanse_heal":
			var dmg := _preview_player_damage(base, false)
			var heal := int(10.0 + float(m_lv - 1) * 2.0)
			return ("Serang %d DMG • Hapus Lelah • Pulihkan +%d HP" if is_id else "Deal %d DMG • Cleanse Fatigue • Heal +%d HP") % [dmg, heal]
		"multihit":
			var hits := int(sk.get("hits", 3))
			var hit_dmg := _preview_player_damage(base, false)
			return ("Serang %d×%d DMG (%d total) • Pecahkan %d Shield" if is_id else "Hit %d×%d DMG (%d total) • Shreds %d Shields") % [hits, hit_dmg, hits * hit_dmg, hits]
		"mp_refund":
			var dmg := _preview_player_damage(base, false)
			return ("Serang %d DMG • Pulihkan +14 MP (net +6 MP)" if is_id else "Deal %d DMG • Restore +14 MP (net +6 MP)") % dmg
		"high_crit":
			var norm := _preview_player_damage(base, false)
			var crit := _preview_player_damage(int(round(float(base) * 1.8)), false)
			return ("Serang %d DMG • 50%% peluang CRIT %d DMG" if is_id else "Deal %d DMG • 50%% CRIT chance for %d DMG") % [norm, crit]
		"break_vuln":
			var dmg := _preview_player_damage(base, false)
			return ("Serang %d DMG • Hancurkan SEMUA Shield • Boss Rentan (+35%% DMG, 2t)" if is_id else "Deal %d DMG • Break ALL Shields • Vulnerable (+35%% DMG, 2t)") % dmg
		"haste":
			var dmg := _preview_player_damage(base, false)
			return ("Serang %d DMG • Haste (+40%% DMG serangan berikutnya)" if is_id else "Deal %d DMG • Gain Haste (+40%% next attack DMG)") % dmg
		"shield_self":
			var dmg := _preview_player_damage(base, false)
			return ("Serang %d DMG • Pasang Barrier (tahan total 1 serangan Boss)" if is_id else "Deal %d DMG • Barrier blocks next Boss hit completely") % dmg
		"pierce_nuke":
			var dmg := _preview_player_damage(base, true)
			return ("Nuke %d DMG tembus Shield (-2 Shield) • Siapkan Counter" if is_id else "Pierce %d DMG ignoring Shield (-2 Shield) • Counter ready") % dmg
	return str(sk.get("desc_id" if is_id else "desc_en", ""))


func _get_tree_skill_live_effect(sid: String) -> String:
	var is_id := StoryData.current_lang == "id"
	match sid:
		"rubber_duck_lint":
			var dmg := _preview_player_damage(34 + GameState.dev_level * 2, false)
			return ("Hapus semua debuff • Crit keras %d DMG (-1 Shield)" if is_id else "Cleanse all debuffs • Heavy crit %d DMG (-1 Shield)") % dmg
		"flow_overdrive":
			return "Lipatgandakan 2x damage semua serangan selama 2 giliran" if is_id else "Double (2x) all attack & skill damage for 2 turns"
		"scope_freeze":
			var dmg := _preview_player_damage(18, false)
			return ("Serang %d DMG • STUN Boss 1 giliran (gagalkan serangan Boss)" if is_id else "Deal %d DMG • STUN Boss for 1 turn (skips next attack)") % dmg
		"zero_day_exploit":
			var dmg := _preview_player_damage(42 + GameState.dev_level * 3, true)
			return ("Serang %d DMG tembus Shield (-2 Shield)" if is_id else "Deal %d DMG ignoring Shield (-2 Shields)") % dmg
		"root_access":
			var dmg := _preview_player_damage(36 + GameState.dev_level * 2, true)
			return ("Sedot %d DMG tembus Shield • Pulihkan +20 HP & +18 MP" if is_id else "Drain %d Pierce DMG • Restore +20 HP & +18 MP") % dmg
		"architect_zen":
			var dmg := _preview_player_damage(65 + GameState.dev_level * 4, true)
			return ("Nuke %d DMG • Hancurkan SEMUA Shield • Pulihkan +15 HP" if is_id else "Deal %d DMG • Shatter ALL Shields • Heal +15 HP") % dmg
		"executive_partner":
			var dmg := _preview_player_damage(40, false)
			var bonus_pay := GameState.get_scaled_gig_payout(40)
			return StoryData.localize_currency_in_text(
				("Serang %d DMG • +25 HP & +20 MP • Cuan instan +$%d" if is_id else "Deal %d DMG • +25 HP & +20 MP • Instant +$%d cash") % [dmg, bonus_pay]
			)
		"cyber_singularity":
			var dmg := _preview_player_damage(75 + GameState.dev_level * 4, true)
			return ("Nuke gelap %d DMG tembus Shield • STUN 1t & Rentan 2t" if is_id else "Pierce %d Dark DMG • STUN 1t & Vulnerable (+35%% DMG, 2t)") % dmg
	return ""


func _refresh_skill_grid() -> void:
	for child in _skill_grid.get_children():
		child.queue_free()

	var can_act := _is_player_turn and not _battle_over
	if _active_tab == "lang":
		for cid in GameState.learned_languages:
			var course: Dictionary = GameState.get_programming_course(cid)
			var sk: Dictionary = GameState.get_language_combat_skill(cid)
			var m_lv: int = GameState.get_language_mastery_level(cid)
			var mp_cost: int = int(sk["mp"])
			var accent := Color(str(course.get("accent", "#7CD8FF")))
			var tag := "[%s Lv.%d]" % [course.get("short", cid.to_upper()), m_lv]
			var eff := _get_language_skill_live_effect(cid, sk, m_lv)
			var dis := (not can_act) or _player_mp < float(mp_cost)
			_skill_grid.add_child(_make_skill_card(tag, str(sk["name"]), "-%d MP" % mp_cost, eff, accent, dis, func() -> void: _on_language_skill(cid)))
	elif _active_tab == "tree":
		var actives: Array[Dictionary] = GameState.get_active_tree_skills()
		if actives.is_empty():
			var empty_lbl := Label.new()
			empty_lbl.text = (
				"No active Skill Tree abilities unlocked yet.\nLevel up & unlock Tier 2/3 skills in the Skills menu!"
				if StoryData.current_lang == "en"
				else "Belum ada skill aktif terbuka.\nNaik level & buka skill Tier 2/3 di menu Skill!"
			)
			empty_lbl.add_theme_font_size_override("font_size", 13)
			empty_lbl.add_theme_color_override("font_color", Color("#C9B8E6"))
			_skill_grid.add_child(empty_lbl)
			return
		for sk in actives:
			var sid: String = sk["id"]
			var mp_cost: int = int(sk.get("mp", 15))
			var sk_name: String = sk["name_id"] if StoryData.current_lang == "id" else sk["name_en"]
			var eff := _get_tree_skill_live_effect(sid)
			var dis := (not can_act) or _player_mp < float(mp_cost)
			_skill_grid.add_child(_make_skill_card("[TREE T%d]" % int(sk["tier"]), sk_name, "-%d MP" % mp_cost, eff, Color("#FFE066"), dis, func() -> void: _on_tree_skill(sid)))
	else:
		for cid in GameState.get_available_confidants():
			var rank: int = GameState.get_confidant_rank(cid)
			var info := _get_assist_info(cid, rank)
			var used := _used_assists.has(cid)
			var cost_lbl := ("TERPAKAI" if StoryData.current_lang == "id" else "USED") if used else ("GRATIS" if StoryData.current_lang == "id" else "FREE")
			var dis := (not can_act) or _assists_left <= 0 or used
			_skill_grid.add_child(_make_skill_card("[%s Rk.%d]" % [info["name"], rank], info["title"], cost_lbl, info["desc"], info["color"], dis, func() -> void: _on_confidant_assist(cid)))


func _get_assist_info(cid: String, rank: int) -> Dictionary:
	var info: Dictionary = GameState.get_confidant_battle_assist(cid, rank)
	if cid == "hacker":
		var is_id := StoryData.current_lang == "id"
		var live_dmg := _preview_player_damage(int(info["power"]), true)
		info["desc"] = ("Serang %d DMG tembus Shield (-2 Shield)" if is_id else "Deal %d Pierce DMG ignoring Shield (-2 Shields)") % live_dmg
	return info


func _on_basic_strike() -> void:
	if not _is_player_turn or _battle_over:
		return
	SoundManager.play_sfx("bug_fix", -4.0)
	var dmg := _calc_player_damage(_get_basic_strike_dmg(), false)
	var sh_break := 2 if GameState.has_skill("jit_compiler") else 1
	_apply_damage_to_boss(dmg, sh_break)
	_player_mp = clampf(_player_mp + 6.0, 0.0, 100.0)
	_log_entry("[color=#66e6b8]MC[/color] uses [b]Code Strike[/b] -> [color=#ffe066]-%d HP[/color] (+6 {icon:stat_sanity})." % dmg)
	_end_player_turn()


func _on_guard() -> void:
	if not _is_player_turn or _battle_over:
		return
	SoundManager.play_sfx("ui_click")
	_player_guard = true
	_player_fatigued = 0
	_player_mp = clampf(_player_mp + 10.0, 0.0, 100.0)
	_spawn_float_text("GUARD! +10 MP", Color("#7CD8FF"), false)
	_log_entry("[color=#7cd8ff]MC[/color] enters [b]Refactor Guard[/b] (-50%% incoming DMG, cleansed Fatigue, +10 {icon:stat_sanity}).")
	_end_player_turn()


func _on_language_skill(lang_id: String) -> void:
	if not _is_player_turn or _battle_over:
		return
	var sk: Dictionary = GameState.get_language_combat_skill(lang_id)
	var mp_cost := float(sk["mp"])
	if _player_mp < mp_cost:
		return
	_player_mp = clampf(_player_mp - mp_cost, 0.0, 100.0)
	var m_lv: int = GameState.get_language_mastery_level(lang_id)
	var mastery_mult := 1.0 + float(m_lv - 1) * 0.15
	var base := int(round(float(sk["base_dmg"]) * mastery_mult))
	var kind: String = str(sk.get("kind", ""))

	SoundManager.play_sfx("deploy_success", -5.0)
	match kind:
		"cleanse_heal":
			var dmg := _calc_player_damage(base, false)
			_apply_damage_to_boss(dmg, 1)
			_player_fatigued = 0
			var heal := 10.0 + float(m_lv - 1) * 2.0
			_player_hp = clampf(_player_hp + heal, 0.0, 100.0)
			_spawn_float_text("+%d HP" % int(heal), Color("#66E6B8"), false)
			_log_entry("[color=#50fa7b][SQL Lv.%d][/color] [b]%s[/b] -> -%d HP, cleansed & +%d {icon:stat_energy}!" % [m_lv, sk["name"], dmg, int(heal)])
		"multihit":
			var hits: int = int(sk.get("hits", 3))
			var total := 0
			for _h in range(hits):
				var hit_dmg := _calc_player_damage(base, false)
				total += hit_dmg
				_apply_damage_to_boss(hit_dmg, 1)
			_log_entry("[color=#00add8][Go Lv.%d][/color] [b]%s[/b] (%dx hits!) -> [color=#ffe066]-%d HP[/color]!" % [m_lv, sk["name"], hits, total])
		"mp_refund":
			var dmg := _calc_player_damage(base, false)
			_apply_damage_to_boss(dmg, 1)
			_player_mp = clampf(_player_mp + 14.0, 0.0, 100.0)
			_log_entry("[color=#7cd8ff][GDScript Lv.%d][/color] [b]%s[/b] -> -%d HP & +14 {icon:stat_sanity}!" % [m_lv, sk["name"], dmg])
		"high_crit":
			var is_crit := randf() < 0.50
			var raw := int(round(float(base) * (1.8 if is_crit else 1.0)))
			var dmg := _calc_player_damage(raw, false)
			_apply_damage_to_boss(dmg, 1, is_crit)
			_log_entry("[color=#ffd43b][Python Lv.%d][/color] [b]%s[/b] %s-> -%d HP!" % [m_lv, sk["name"], "[CRIT!] " if is_crit else "", dmg])
		"break_vuln":
			var dmg := _calc_player_damage(base, false)
			_boss_shield = 0
			_boss_vuln = maxi(_boss_vuln, 2)
			_apply_damage_to_boss(dmg, 0)
			_spawn_float_text("SHIELD BREAK!", Color("#61DAFB"), true)
			_log_entry("[color=#61dafb][TS Lv.%d][/color] [b]%s[/b] -> -%d HP, shattered Shield & applied VULNERABLE!" % [m_lv, sk["name"], dmg])
		"haste":
			var dmg := _calc_player_damage(base, false)
			_apply_damage_to_boss(dmg, 1)
			_player_haste = true
			_log_entry("[color=#c59bff][Kotlin Lv.%d][/color] [b]%s[/b] -> -%d HP & gained HASTE (+40%% next attack)!" % [m_lv, sk["name"], dmg])
		"shield_self":
			var dmg := _calc_player_damage(base, false)
			_apply_damage_to_boss(dmg, 1)
			_player_barrier = true
			_spawn_float_text("BARRIER!", Color("#FF85B8"), false)
			_log_entry("[color=#ff85b8][Swift Lv.%d][/color] [b]%s[/b] -> -%d HP & raised Memory Barrier!" % [m_lv, sk["name"], dmg])
		"pierce_nuke":
			var dmg := _calc_player_damage(base, true)
			_apply_damage_to_boss(dmg, 2, true)
			_player_counter = true
			_log_entry("[color=#ff7940][Rust Lv.%d][/color] [b]%s[/b] -> [color=#ffe066]-%d PIERCE HP[/color] & Counter ready!" % [m_lv, sk["name"], dmg])

	_end_player_turn()


func _on_tree_skill(skill_id: String) -> void:
	if not _is_player_turn or _battle_over:
		return
	var sk: Dictionary = GameState.SKILL_TREE.get(skill_id, {})
	var mp_cost := float(sk.get("mp", 15))
	if _player_mp < mp_cost:
		return
	_player_mp = clampf(_player_mp - mp_cost, 0.0, 100.0)
	SoundManager.play_sfx("deploy_success", -4.0)

	match skill_id:
		"rubber_duck_lint":
			_player_fatigued = 0
			var dmg := _calc_player_damage(34 + GameState.dev_level * 2, false)
			_apply_damage_to_boss(dmg, 1, true)
			_log_entry("[color=#ffe066][SKILL][/color] [b]Rubber Duck Lint[/b] -> Cleansed debuffs & dealt [b]-%d CRIT HP[/b]!" % dmg)
		"flow_overdrive":
			_player_overdrive = 2
			_spawn_float_text("2x OVERDRIVE!", Color("#FFE066"), false)
			_log_entry("[color=#ffe066][SKILL][/color] [b]Flow Overdrive[/b] -> Next 2 turns deal 2x skill damage!")
		"scope_freeze":
			_boss_stunned = 1
			var dmg := _calc_player_damage(18, false)
			_apply_damage_to_boss(dmg, 1)
			_spawn_float_text("STUNNED!", Color("#7CD8FF"), true)
			_log_entry("[color=#7cd8ff][SKILL][/color] [b]Scope Freeze[/b] -> Boss STUNNED for 1 turn (-%d HP)!" % dmg)
		"zero_day_exploit":
			var dmg := _calc_player_damage(42 + GameState.dev_level * 3, true)
			_apply_damage_to_boss(dmg, 2, true)
			_log_entry("[color=#ff4d6d][SKILL][/color] [b]Zero-Day Exploit[/b] -> Pierced shields for [b]-%d HP[/b]!" % dmg)
		"root_access":
			var dmg := _calc_player_damage(36 + GameState.dev_level * 2, true)
			_apply_damage_to_boss(dmg, 1, true)
			_player_hp = clampf(_player_hp + 20.0, 0.0, 100.0)
			_player_mp = clampf(_player_mp + 18.0, 0.0, 100.0)
			_spawn_float_text("+20 HP / +18 MP", Color("#66E6B8"), false)
			_log_entry("[color=#ff4d6d][SKILL][/color] [b]Root Access[/b] -> Drained [b]-%d HP[/b] (+20 {icon:stat_energy}, +18 {icon:stat_sanity})!" % dmg)
		"architect_zen":
			var dmg := _calc_player_damage(65 + GameState.dev_level * 4, true)
			_boss_shield = 0
			_boss_vuln = maxi(_boss_vuln, 1)
			_apply_damage_to_boss(dmg, 0, true)
			_player_hp = clampf(_player_hp + 15.0, 0.0, 100.0)
			_spawn_float_text("SHIELD SHATTER!", Color("#66E6B8"), true)
			_log_entry("[color=#66e6b8][ULTIMATE][/color] [b]10x Architect Zen[/b] -> [b]-%d HP[/b], shattered ALL Shields & +15 {icon:stat_energy}!" % dmg)
		"executive_partner":
			var dmg := _calc_player_damage(40, false)
			_apply_damage_to_boss(dmg, 1, true)
			_player_hp = clampf(_player_hp + 25.0, 0.0, 100.0)
			_player_mp = clampf(_player_mp + 20.0, 0.0, 100.0)
			var bonus_pay := GameState.get_scaled_gig_payout(40)
			GameState.cash += bonus_pay
			GameState.daily_income_earned += bonus_pay
			SoundManager.play_sfx("cash", -3.0)
			_spawn_float_text("+$%d!" % bonus_pay, Color("#50FA7B"), false)
			_log_entry(StoryData.localize_currency_in_text("[color=#7cd8ff][ULTIMATE][/color] [b]Executive Partner[/b] -> -%d HP, +25 {icon:stat_energy}, +20 {icon:stat_sanity} & +$%d!" % [dmg, bonus_pay]))
		"cyber_singularity":
			var dmg := _calc_player_damage(75 + GameState.dev_level * 4, true)
			_boss_stunned = 1
			_boss_vuln = maxi(_boss_vuln, 2)
			_apply_damage_to_boss(dmg, 2, true)
			_spawn_float_text("SINGULARITY!", Color("#FF4D6D"), true)
			_log_entry("[color=#ff4d6d][ULTIMATE][/color] [b]Cyber Singularity[/b] -> [b]-%d PIERCE HP[/b], STUNNED 1t & VULNERABLE 2t!" % dmg)

	_end_player_turn()


func _on_confidant_assist(cid: String) -> void:
	if not _is_player_turn or _battle_over or _assists_left <= 0 or _used_assists.has(cid):
		return
	var rank: int = GameState.get_confidant_rank(cid)
	var info := _get_assist_info(cid, rank)
	_assists_left -= 1
	_used_assists.append(cid)
	SoundManager.play_sfx("cash", -4.0)

	match cid:
		"mom":
			_player_hp = clampf(_player_hp + float(info["power"]), 0.0, 100.0)
			_player_fatigued = 0
			_spawn_float_text("+%d HP!" % int(info["power"]), Color("#FFD180"), false)
			_log_entry("[color=#ffd180][ASSIST][/color] %s -> +%d {icon:stat_energy} & cleansed!" % [info["name"], int(info["power"])])
		"raka":
			_player_mp = clampf(_player_mp + float(info["power"]), 0.0, 100.0)
			_player_atk_buff = 2
			_spawn_float_text("+%d MP & ATK UP!" % int(info["power"]), AnimeUITheme.SKY, false)
			_log_entry("[color=#7cd8ff][ASSIST][/color] %s -> +%d {icon:stat_sanity} & +30%% ATK (2t)!" % [info["name"], int(info["power"])])
		"girlfriend":
			_player_barrier = true
			_player_mp = clampf(_player_mp + float(info["power"]), 0.0, 100.0)
			_spawn_float_text("HEART BARRIER!", AnimeUITheme.SAKURA, false)
			_log_entry("[color=#ff85b8][ASSIST][/color] %s -> Heart Barrier + +%d {icon:stat_sanity}!" % [info["name"], int(info["power"])])
		"client":
			_boss_stunned = 1
			_boss_shield = maxi(0, _boss_shield - 1)
			_spawn_float_text("DEADLINE FROZEN!", AnimeUITheme.MINT, true)
			_log_entry("[color=#66e6b8][ASSIST][/color] %s -> Boss STUNNED 1t & -1 Shield!" % info["name"])
		"hacker":
			var dmg := _calc_player_damage(int(info["power"]), true)
			_apply_damage_to_boss(dmg, 2, true)
			_log_entry("[color=#ff4d6d][ASSIST][/color] NekoPhantom -> [b]-%d PIERCE HP[/b]!" % dmg)

	_end_player_turn()


func _apply_damage_to_boss(dmg: int, shield_break: int = 1, is_crit: bool = false) -> void:
	_boss_hp = maxi(0, _boss_hp - dmg)
	if shield_break > 0 and _boss_shield > 0:
		_boss_shield = maxi(0, _boss_shield - shield_break)
		if _boss_shield == 0:
			_boss_vuln = maxi(_boss_vuln, 1)
	if _boss_visual != null:
		_boss_visual.flash_alpha = 1.0
	_spawn_float_text("-%d%s" % [dmg, " CRIT!" if is_crit else ""], Color("#FFE066") if is_crit else Color("#FF85B8"), true)


func _end_player_turn() -> void:
	if _boss_hp <= 0:
		_finish_battle(true)
		return
	_is_player_turn = false
	_refresh_ui()
	_execute_boss_turn()


func _execute_boss_turn() -> void:
	if _battle_over:
		return
	if _boss_stunned > 0:
		_boss_stunned -= 1
		_log_entry("[color=#7cd8ff]%s[/color] is STUNNED and loses its turn!" % _get_boss_name())
	else:
		var itype: String = str(_boss_intent.get("type", "attack"))
		if itype == "shield":
			var sg := int(_boss_intent.get("shield_gain", 2))
			var heal := int(_boss_intent.get("heal", int(round(float(_boss_max_hp) * 0.08))))
			_boss_shield = mini(_boss_max_shield, _boss_shield + sg)
			_boss_hp = mini(_boss_max_hp, _boss_hp + heal)
			_log_entry("[color=#ff85b8]%s[/color] uses [b]%s[/b]!" % [_get_boss_name(), _boss_intent.get("summary", "Shield Regen")])
		else:
			var raw_dmg: int = int(_boss_intent.get("dmg", _boss_atk))
			if _player_barrier:
				_player_barrier = false
				SoundManager.play_sfx("ui_click")
				_spawn_float_text("BLOCKED!", AnimeUITheme.MINT, false)
				_log_entry("[color=#66e6b8]Barrier[/color] completely blocked %s's attack!" % _get_boss_name())
			else:
				if bool(_boss_data.get("is_dark", false)) and GameState.has_skill("cyber_singularity"):
					raw_dmg = maxi(1, int(round(float(raw_dmg) * 0.65)))
				if _player_guard:
					raw_dmg = maxi(1, int(round(float(raw_dmg) * 0.5)))
				_player_hp = maxf(0.0, _player_hp - float(raw_dmg))
				SoundManager.play_sfx("key_err", -4.0)
				_spawn_float_text("-%d HP" % raw_dmg, Color("#FF5555"), false)
				if itype == "drain":
					var mp_loss := int(_boss_intent.get("mp_dmg", 10))
					if _player_guard:
						mp_loss = int(round(float(mp_loss) * 0.5))
					_player_mp = maxf(0.0, _player_mp - float(mp_loss))
					_log_entry("[color=#ff5555]%s[/color] hits for -%d {icon:stat_energy} and -%d {icon:stat_sanity}!" % [_get_boss_name(), raw_dmg, mp_loss])
				elif itype == "heavy":
					if not _player_guard:
						_player_fatigued = 2
					_log_entry("[color=#ff5555]%s[/color] uses [b]%s[/b] (-%d {icon:stat_energy})!" % [_get_boss_name(), _boss_intent.get("summary", "Heavy Slam"), raw_dmg])
				else:
					_log_entry("[color=#ff5555]%s[/color] strikes for -%d {icon:stat_energy}!" % [_get_boss_name(), raw_dmg])

				if _player_counter:
					_player_counter = false
					var counter_dmg := 22 + GameState.dev_level * 2
					_apply_damage_to_boss(counter_dmg, 1)
					_log_entry("[color=#ff7940]Rust Counter[/color] retaliates for [b]-%d HP[/b]!" % counter_dmg)
					if _boss_hp <= 0:
						_finish_battle(true)
						return

	if _player_hp <= 0.0:
		_finish_battle(false)
		return

	_player_guard = false
	if _player_overdrive > 0:
		_player_overdrive -= 1
	if _player_atk_buff > 0:
		_player_atk_buff -= 1
	if _player_fatigued > 0:
		_player_fatigued -= 1
	if _boss_vuln > 0:
		_boss_vuln -= 1

	_turn += 1
	_roll_next_intent()
	_is_player_turn = true
	_refresh_ui()


func _finish_battle(victory: bool) -> void:
	_battle_over = true
	_is_player_turn = false
	_refresh_ui()

	var losses_after := 0 if victory else (_prior_losses + 1)
	var will_cancel := (not victory) and (losses_after >= _max_losses)

	_final_outcome = {
		"victory": victory,
		"boss_name": _get_boss_name(),
		"bounty_cash": int(_boss_data.get("bounty_cash", 0)) if victory else 0,
		"dev_xp_reward": int(_boss_data.get("dev_xp_reward", 65)) if victory else 20,
		"mastery_xp_reward": int(_boss_data.get("mastery_xp_reward", 55)) if victory else 15,
		"bug_count": int(_boss_data.get("bug_count", 0)),
		"final_hp": _player_hp,
		"final_mp": _player_mp,
		"losses_after": losses_after,
		"project_cancelled": will_cancel,
	}

	if victory:
		_result_title.text = StoryData.tr_ui("boss_victory_title", "BUG BOSS DEFEATED!")
	elif will_cancel:
		_result_title.text = StoryData.tr_ui("boss_cancelled_title", "PROJECT CANCELLED (3 LOSSES)!")
	else:
		_result_title.text = StoryData.tr_ui("boss_defeat_title", "DEPLOYMENT CRASHED...")

	_result_title.add_theme_color_override("font_color", AnimeUITheme.MINT if victory else Color("#FF5555"))
	_result_body.clear()

	if victory:
		SoundManager.play_sfx("deploy_success", -2.0)
		var txt := (
			"[center][b]%s[/b] has been eliminated!\n\n[color=#50fa7b]Boss Bounty: +$%d[/color]\n[color=#ffe066]Developer XP: +%d XP[/color]\n[color=#7cd8ff]Language Mastery: +%d XP[/color]\n\nYour build is ready to deploy cleanly![/center]"
			if StoryData.current_lang == "en"
			else "[center][b]%s[/b] berhasil ditumbangkan!\n\n[color=#50fa7b]Bonus Boss: +$%d[/color]\n[color=#ffe066]XP Developer: +%d XP[/color]\n[color=#7cd8ff]Mastery Bahasa: +%d XP[/color]\n\nBuild kamu siap di-deploy dengan mulus![/center]"
		) % [_get_boss_name(), _final_outcome["bounty_cash"], _final_outcome["dev_xp_reward"], _final_outcome["mastery_xp_reward"]]
		AnimeUITheme.append_rich_with_icons(_result_body, StoryData.localize_currency_in_text(txt), 15, true)
	elif will_cancel:
		SoundManager.play_sfx("deploy_bug", -2.0)
		var txt := (
			"[center][b]%s[/b] defeated you for the 3rd time in a row!\n\n[color=#ff5555][b]The client cancelled this project ($0 payout).[/b][/color]\nYou still gained [color=#ffe066]+20 XP[/color] (-8 {icon:bond_client}).\n\nReturn to your desk to pick a fresh gig![/center]"
			if StoryData.current_lang == "en"
			else "[center][b]%s[/b] mengalahkanmu 3 kali berturut-turut!\n\n[color=#ff5555][b]Klien membatalkan proyek ini (Rp0).[/b][/color]\nKamu tetap dapat [color=#ffe066]+20 XP[/color] (-8 {icon:bond_client}).\n\nKembali ke meja untuk mencari proyek baru![/center]"
		) % _get_boss_name()
		AnimeUITheme.append_rich_with_icons(_result_body, txt, 15, true)
	else:
		SoundManager.play_sfx("deploy_bug", -2.0)
		var warn := (
			"[color=#ffb478]Defeats on this project: %d / %d — %s[/color]"
			% [
				losses_after,
				_max_losses,
				("WARNING: 1 more loss cancels this project!" if losses_after + 1 >= _max_losses else "You can retry from your desk.")
			]
			if StoryData.current_lang == "en"
			else "[color=#ffb478]Kekalahan di proyek ini: %d / %d — %s[/color]"
			% [
				losses_after,
				_max_losses,
				("PERINGATAN: 1 kekalahan lagi membatalkan proyek!" if losses_after + 1 >= _max_losses else "Kamu bisa coba lagi dari meja.")
			]
		)
		var txt := (
			"[center][b]%s[/b] overwhelmed your build!\n\n%s\n\nGained [color=#ffe066]+20 XP[/color] (-8 {icon:bond_client}). Recover energy/sanity, unlock skills, and try again![/center]"
			if StoryData.current_lang == "en"
			else "[center][b]%s[/b] menumbangkan build kamu!\n\n%s\n\nDapat [color=#ffe066]+20 XP[/color] (-8 {icon:bond_client}). Pulihkan tenaga/waras, buka skill, lalu coba lagi![/center]"
		) % [_get_boss_name(), warn]
		AnimeUITheme.append_rich_with_icons(_result_body, txt, 15, true)

	_result_overlay.visible = true


func _on_return_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	GameState.apply_boss_battle_result(_final_outcome)
	GameState.pending_boss_battle.clear()
	GameState.is_boss_battle_mode = false
	get_tree().change_scene_to_file(DESKTOP_SCENE)


func _log_entry(bbcode: String) -> void:
	AnimeUITheme.append_rich_with_icons(_combat_log, bbcode + "\n", 14, true)


func _spawn_float_text(txt: String, col: Color, on_boss: bool) -> void:
	if not is_inside_tree() or _float_layer == null:
		return
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", col)
	var base_pos := Vector2(size.x * (0.76 if on_boss else 0.16), size.y * 0.34)
	lbl.position = base_pos + Vector2(randf_range(-20.0, 20.0), randf_range(-10.0, 10.0))
	_float_layer.add_child(lbl)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 36.0, 0.75)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.75)
	tw.tween_callback(lbl.queue_free)
