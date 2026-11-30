extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/Margin/VBox/Header/Title
@onready var close_btn: Button = $Panel/Margin/VBox/Header/CloseBtn
@onready var command_input: LineEdit = $Panel/Margin/VBox/InputRow/CommandInput
@onready var run_btn: Button = $Panel/Margin/VBox/InputRow/RunBtn
@onready var output_label: Label = $Panel/Margin/VBox/OutputLabel

@onready var cash_btn: Button = $Panel/Margin/VBox/QuickGrid/CashBtn
@onready var max_btn: Button = $Panel/Margin/VBox/QuickGrid/MaxBtn
@onready var skip_tut_btn: Button = $Panel/Margin/VBox/QuickGrid/SkipTutBtn
@onready var day7_btn: Button = $Panel/Margin/VBox/QuickGrid/Day7Btn
@onready var dark_gigs_btn: Button = $Panel/Margin/VBox/QuickGrid/DarkGigsBtn
@onready var end_day_btn: Button = $Panel/Margin/VBox/QuickGrid/EndDayBtn

@onready var go_hunger_btn: Button = $Panel/Margin/VBox/GameOverGrid/GoHungerBtn
@onready var go_energy_btn: Button = $Panel/Margin/VBox/GameOverGrid/GoEnergyBtn
@onready var go_sanity_btn: Button = $Panel/Margin/VBox/GameOverGrid/GoSanityBtn
@onready var go_partner_btn: Button = $Panel/Margin/VBox/GameOverGrid/GoPartnerBtn
@onready var go_client_btn: Button = $Panel/Margin/VBox/GameOverGrid/GoClientBtn
@onready var go_mom_btn: Button = $Panel/Margin/VBox/GameOverGrid/GoMomBtn

@onready var end_balanced_btn: Button = $Panel/Margin/VBox/EndingGrid/EndBalancedBtn
@onready var end_burnout_btn: Button = $Panel/Margin/VBox/EndingGrid/EndBurnoutBtn
@onready var end_romantic_btn: Button = $Panel/Margin/VBox/EndingGrid/EndRomanticBtn
@onready var end_chaotic_btn: Button = $Panel/Margin/VBox/EndingGrid/EndChaoticBtn
@onready var end_outlaw_btn: Button = $Panel/Margin/VBox/EndingGrid/EndOutlawBtn
@onready var end_evicted_btn: Button = $Panel/Margin/VBox/EndingGrid/EndEvictedBtn

var _was_paused_before: bool = false


func _ready() -> void:
	visible = false
	panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#25183C", 0.98), AnimeUITheme.LAVENDER, 18, 3, 16))
	title_label.add_theme_color_override("font_color", Color("#FFD6EA"))
	output_label.add_theme_color_override("font_color", AnimeUITheme.MINT)

	AnimeUITheme.style_pastel_button(close_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)
	AnimeUITheme.style_pastel_button(run_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)

	for btn in [cash_btn, max_btn, skip_tut_btn, day7_btn, dark_gigs_btn, end_day_btn]:
		AnimeUITheme.style_pastel_button(btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	for btn in [go_hunger_btn, go_energy_btn, go_sanity_btn, go_partner_btn, go_client_btn, go_mom_btn]:
		AnimeUITheme.style_pastel_button(btn, Color("#FF6B8A"), Color("#A62646"), Color("#FFF5FA"))
	for btn in [end_balanced_btn, end_burnout_btn, end_romantic_btn, end_chaotic_btn, end_outlaw_btn, end_evicted_btn]:
		AnimeUITheme.style_pastel_button(btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)

	close_btn.pressed.connect(close_console)
	run_btn.pressed.connect(_on_run_pressed)
	command_input.text_submitted.connect(func(_t: String) -> void: _on_run_pressed())

	cash_btn.pressed.connect(func() -> void: execute_command("cash +500"))
	max_btn.pressed.connect(func() -> void: execute_command("max"))
	skip_tut_btn.pressed.connect(func() -> void: execute_command("skip_tut"))
	day7_btn.pressed.connect(func() -> void: execute_command("day 7"))
	dark_gigs_btn.pressed.connect(func() -> void: execute_command("dark +2"))
	end_day_btn.pressed.connect(func() -> void: execute_command("end_day"))

	go_hunger_btn.pressed.connect(func() -> void: execute_command("gameover hunger"))
	go_energy_btn.pressed.connect(func() -> void: execute_command("gameover energy"))
	go_sanity_btn.pressed.connect(func() -> void: execute_command("gameover sanity"))
	go_partner_btn.pressed.connect(func() -> void: execute_command("gameover partner"))
	go_client_btn.pressed.connect(func() -> void: execute_command("gameover client"))
	go_mom_btn.pressed.connect(func() -> void: execute_command("gameover mom"))

	end_balanced_btn.pressed.connect(func() -> void: execute_command("ending balanced"))
	end_burnout_btn.pressed.connect(func() -> void: execute_command("ending burnout"))
	end_romantic_btn.pressed.connect(func() -> void: execute_command("ending romantic"))
	end_chaotic_btn.pressed.connect(func() -> void: execute_command("ending chaotic"))
	end_outlaw_btn.pressed.connect(func() -> void: execute_command("ending outlaw"))
	end_evicted_btn.pressed.connect(func() -> void: execute_command("ending evicted"))


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var is_toggle: bool = (
			event.keycode == KEY_F9
			or (event.keycode == KEY_C and event.ctrl_pressed and event.shift_pressed)
		)
		if is_toggle:
			if visible:
				close_console()
			else:
				open_console()
			get_viewport().set_input_as_handled()
		elif visible and event.keycode == KEY_ESCAPE:
			close_console()
			get_viewport().set_input_as_handled()


func open_console() -> void:
	_was_paused_before = GameState.is_paused
	GameState.is_paused = true
	visible = true
	command_input.grab_focus()


func close_console() -> void:
	visible = false
	command_input.release_focus()
	if GameState.game_over_reason == "" and GameState.pending_ending == "" and not GameState.is_vn_active:
		GameState.is_paused = _was_paused_before
	GameState.stats_changed.emit()


func _on_run_pressed() -> void:
	var cmd := command_input.text.strip_edges()
	command_input.clear()
	if cmd != "":
		execute_command(cmd)


func _ensure_live_state() -> void:
	GameState.tutorial_step = 3
	GameState.day1_tutorial_stage = "done"
	var desktop := get_parent()
	if desktop != null:
		var intro = desktop.get_node_or_null("IntroOverlay")
		if intro != null:
			intro.visible = false
		var chat = desktop.get_node_or_null("ChatPopup")
		if chat != null:
			chat.visible = false


func execute_command(raw_cmd: String) -> String:
	var parts := raw_cmd.strip_edges().to_lower().split(" ", false)
	if parts.is_empty():
		return ""

	var cmd := parts[0]
	var arg := parts[1] if parts.size() > 1 else ""
	var msg := ""

	match cmd:
		"help":
			msg = "Commands: cash/energy/hunger/hygiene/sanity/partner/client/mom/raka/day/hour/dark <val|+val>, rank <mom|raka|girlfriend|client> <1-5>, hangout, arcana <mom|raka|girlfriend|client> <first|max>, max, skip_tut, end_day, gameover <...>, ending <...>"
		"cash":
			GameState.cash = _apply_int(GameState.cash, arg, 0, 999999)
			msg = "Cash set to $%d" % GameState.cash
		"energy":
			_ensure_live_state()
			GameState.energy = _apply_float(GameState.energy, arg, 0.0, 100.0)
			msg = "Energy set to %.0f" % GameState.energy
			if GameState.energy <= 0.0:
				close_console()
				GameState.check_game_over()
		"hunger":
			_ensure_live_state()
			GameState.hunger = _apply_float(GameState.hunger, arg, 0.0, 100.0)
			msg = "Hunger set to %.0f" % GameState.hunger
			if GameState.hunger <= 0.0:
				close_console()
				GameState.check_game_over()
		"hygiene":
			GameState.hygiene = _apply_float(GameState.hygiene, arg, 0.0, 100.0)
			msg = "Hygiene set to %.0f" % GameState.hygiene
		"sanity":
			_ensure_live_state()
			GameState.sanity = _apply_float(GameState.sanity, arg, 0.0, 100.0)
			msg = "Sanity set to %.0f" % GameState.sanity
			if GameState.sanity <= 0.0:
				close_console()
				GameState.check_game_over()
		"partner":
			_ensure_live_state()
			GameState.partner_bond = _apply_int(GameState.partner_bond, arg, 0, 100)
			msg = "Partner Bond set to %d" % GameState.partner_bond
			if GameState.partner_bond <= 0:
				close_console()
				GameState.check_game_over()
		"client":
			_ensure_live_state()
			GameState.client_trust = _apply_int(GameState.client_trust, arg, 0, 100)
			msg = "Client Trust set to %d" % GameState.client_trust
			if GameState.client_trust <= 0:
				close_console()
				GameState.check_game_over()
		"mom":
			_ensure_live_state()
			GameState.mom_bond = _apply_int(GameState.mom_bond, arg, 0, 100)
			msg = "Mom Bond set to %d" % GameState.mom_bond
			if GameState.mom_bond <= 0:
				close_console()
				GameState.check_game_over()
		"raka", "friend":
			_ensure_live_state()
			GameState.friend_bond = _apply_int(GameState.friend_bond, arg, 0, 100)
			msg = "Raka Bond set to %d" % GameState.friend_bond
		"hacker":
			_ensure_live_state()
			GameState.hacker_unlocked = true
			GameState.hacker_bond = _apply_int(GameState.hacker_bond, arg, 0, 100)
			msg = "Secret Hacker unlocked & Bond set to %d" % GameState.hacker_bond
		"unlock_hacker":
			_ensure_live_state()
			GameState.dark_gigs_completed = maxi(2, GameState.dark_gigs_completed)
			close_console()
			GameState.trigger_secret_hacker_event()
			msg = "Triggered Secret Hacker unlock event!"
		"rank":
			var target_cid := arg
			var rank_arg := parts[2] if parts.size() > 2 else "5"
			if target_cid in GameState.CONFIDANT_IDS:
				if target_cid == "hacker":
					GameState.hacker_unlocked = true
				GameState.set_confidant_rank(target_cid, int(rank_arg))
				msg = "%s Social Link Rank set to %d/%d (%s)" % [target_cid.capitalize(), GameState.get_confidant_rank(target_cid), GameState.CONFIDANT_MAX_RANK, GameState.get_confidant_rank_tier(target_cid)]
			else:
				msg = "Use: rank <mom|raka|girlfriend|client|hacker> <1-5>"
		"hangout":
			_ensure_live_state()
			GameState.hangout_used_today = false
			msg = "Daily hangout unlocked! Click 'Hang Out' in the Life Dock."
		"arcana":
			var a_cid := arg if arg in GameState.CONFIDANT_IDS else "raka"
			var a_mode := "rank_max" if (parts.size() > 2 and parts[2] == "max") else "first_encounter"
			_ensure_live_state()
			var desktop := get_parent()
			if desktop != null and desktop.has_method("save_desktop_snapshots"):
				desktop.save_desktop_snapshots()
			GameState.pending_arcana_event = {
				"mode": a_mode,
				"confidant_id": a_cid,
				"return_scene": "res://scenes/desktop_main.tscn"
			}
			close_console()
			get_tree().call_deferred("change_scene_to_file", "res://scenes/confidant_arcana_scene.tscn")
			msg = "Launched %s Arcana scene (%s)!" % [a_cid, a_mode]
		"day":
			_ensure_live_state()
			GameState.current_day = _apply_int(GameState.current_day, arg, 1, GameState.MAX_DAYS)
			GameState.time_ticked.emit(GameState.current_day, GameState.hour, GameState.minute)
			msg = "Day set to %d/%d" % [GameState.current_day, GameState.MAX_DAYS]
		"hour":
			GameState.hour = _apply_int(GameState.hour, arg, 0, 23)
			GameState.time_ticked.emit(GameState.current_day, GameState.hour, GameState.minute)
			msg = "Time set to %02d:%02d" % [GameState.hour, GameState.minute]
		"dark":
			_ensure_live_state()
			GameState.dark_gigs_completed = _apply_int(GameState.dark_gigs_completed, arg, 0, 99)
			msg = "Dark Gigs Completed set to %d" % GameState.dark_gigs_completed
			if GameState.dark_gigs_completed >= 2 and not GameState.hacker_unlocked and not GameState.story_flags.get("hacker_event_fired", false):
				close_console()
				GameState.trigger_secret_hacker_event()
				msg += " -> Triggered Secret Hacker event!"
		"max":
			GameState.energy = 100.0
			GameState.hunger = 100.0
			GameState.hygiene = 100.0
			GameState.sanity = 100.0
			GameState.partner_bond = 100
			GameState.client_trust = 100
			GameState.mom_bond = 100
			GameState.friend_bond = 100
			for cid in GameState.CONFIDANT_IDS:
				GameState.set_confidant_rank(cid, GameState.CONFIDANT_MAX_RANK)
			msg = "All survival stats, bonds & Social Links maxed!"
		"skip_tut":
			_ensure_live_state()
			GameState.current_day = maxi(2, GameState.current_day)
			_was_paused_before = false
			close_console()
			GameState.is_paused = false
			msg = "Skipped tutorial -> Day %d live!" % GameState.current_day
		"end_day":
			_ensure_live_state()
			close_console()
			GameState.advance_to_next_morning()
			msg = "Ended current day."
		"gameover":
			msg = _trigger_gameover_cheat(arg)
		"ending":
			msg = _trigger_ending_cheat(arg)
		_:
			msg = "Unknown cheat '%s'. Type 'help' for valid commands." % cmd

	GameState.stats_changed.emit()
	output_label.text = msg
	return msg


func _trigger_gameover_cheat(target: String) -> String:
	_ensure_live_state()
	# Keep other stats healthy so only the requested Game Over fires
	GameState.hunger = 80.0
	GameState.energy = 80.0
	GameState.sanity = 80.0
	GameState.partner_bond = 70
	GameState.client_trust = 70
	GameState.mom_bond = 70

	match target:
		"hunger":
			GameState.hunger = 0.0
		"energy":
			GameState.energy = 0.0
		"sanity":
			GameState.sanity = 0.0
		"partner":
			GameState.partner_bond = 0
		"client":
			GameState.client_trust = 0
		"mom":
			GameState.mom_bond = 0
		_:
			return "Unknown gameover '%s'. Use: hunger, energy, sanity, partner, client, mom" % target

	close_console()
	GameState.check_game_over()
	return "Triggered GAMEOVER_%s!" % target.to_upper()


func _trigger_ending_cheat(target: String) -> String:
	_ensure_live_state()
	GameState.current_day = GameState.MAX_DAYS
	GameState.hunger = 80.0
	GameState.energy = 80.0
	GameState.hygiene = 80.0
	GameState.mom_bond = 75
	GameState.mom_quest_status = "none"

	match target:
		"balanced", "balanced_pro":
			GameState.cash = 1000
			GameState.dark_gigs_completed = 0
			GameState.client_trust = 85
			GameState.partner_bond = 85
			GameState.sanity = 75.0
		"burnout", "burnout_hustler":
			GameState.cash = 950
			GameState.dark_gigs_completed = 0
			GameState.client_trust = 65
			GameState.partner_bond = 50
			GameState.sanity = 10.0
		"romantic", "broke_romantic":
			GameState.cash = 400
			GameState.dark_gigs_completed = 0
			GameState.client_trust = 60
			GameState.partner_bond = 90
			GameState.sanity = 65.0
		"chaotic", "chaotic_survivor":
			GameState.cash = 850
			GameState.dark_gigs_completed = 0
			GameState.client_trust = 55
			GameState.partner_bond = 55
			GameState.sanity = 40.0
		"outlaw", "cyber_outlaw":
			GameState.cash = 1500
			GameState.dark_gigs_completed = 2
			GameState.hacker_unlocked = true
			GameState.hacker_bond = 100
			GameState.set_confidant_rank("hacker", GameState.CONFIDANT_MAX_RANK)
			GameState.client_trust = 40
			GameState.partner_bond = 55
			GameState.sanity = 45.0
		"evicted":
			GameState.cash = 300
			GameState.dark_gigs_completed = 0
			GameState.client_trust = 45
			GameState.partner_bond = 50
			GameState.sanity = 40.0
		_:
			return "Unknown ending '%s'. Use: balanced, burnout, romantic, chaotic, outlaw, evicted" % target

	close_console()
	GameState.advance_to_next_morning()
	var desktop := get_parent()
	if desktop != null and desktop.has_method("_show_ending_screen") and GameState.pending_ending != "":
		desktop.day_ledger.visible = false
		desktop._show_ending_screen(GameState.pending_ending)
	return "Triggered %s!" % GameState.pending_ending


func _apply_int(current: int, arg: String, min_v: int, max_v: int) -> int:
	if arg == "":
		return current
	if arg.begins_with("+") or arg.begins_with("-"):
		return clampi(current + int(arg), min_v, max_v)
	return clampi(int(arg), min_v, max_v)


func _apply_float(current: float, arg: String, min_v: float, max_v: float) -> float:
	if arg == "":
		return current
	if arg.begins_with("+") or arg.begins_with("-"):
		return clampf(current + float(arg), min_v, max_v)
	return clampf(float(arg), min_v, max_v)
