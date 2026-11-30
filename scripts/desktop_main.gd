extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")
const HANGOUT_SCENE := "res://scenes/hangout_scene.tscn"
const BOSS_BATTLE_SCENE := "res://scenes/boss_battle_scene.tscn"

@onready var main_layout: VBoxContainer = $MainLayout
@onready var top_hud: PanelContainer = $MainLayout/TopHUD
@onready var shop_panel: PanelContainer = $MainLayout/WorkspaceSplit/LeftColumn/ShopPanel
@onready var shop_title: Label = $MainLayout/WorkspaceSplit/LeftColumn/ShopPanel/ShopVBox/ShopTitle
@onready var cpu_ram_btn: Button = $MainLayout/WorkspaceSplit/LeftColumn/ShopPanel/ShopVBox/CpuRamBtn
@onready var netplik_btn: Button = $MainLayout/WorkspaceSplit/LeftColumn/ShopPanel/ShopVBox/NetplikBtn
@onready var gotek_btn: Button = $MainLayout/WorkspaceSplit/LeftColumn/ShopPanel/ShopVBox/GotekBtn
@onready var ai_sub_btn: Button = $MainLayout/WorkspaceSplit/LeftColumn/ShopPanel/ShopVBox/AiSubBtn
@onready var life_dock: PanelContainer = $MainLayout/WorkspaceSplit/LifeDock
@onready var dock_title: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/DockTitle
@onready var clock_label: Label = $MainLayout/TopHUD/HUDRow/ClockLabel
@onready var cash_label: Label = $MainLayout/TopHUD/HUDRow/CashLabel
@onready var energy_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/StatsGroup/EnergyBadge
@onready var energy_icon: TextureRect = $MainLayout/TopHUD/HUDRow/StatsGroup/EnergyBadge/Icon
@onready var energy_val: Label = $MainLayout/TopHUD/HUDRow/StatsGroup/EnergyBadge/Val
@onready var hunger_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/StatsGroup/HungerBadge
@onready var hunger_icon: TextureRect = $MainLayout/TopHUD/HUDRow/StatsGroup/HungerBadge/Icon
@onready var hunger_val: Label = $MainLayout/TopHUD/HUDRow/StatsGroup/HungerBadge/Val
@onready var hygiene_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/StatsGroup/HygieneBadge
@onready var hygiene_icon: TextureRect = $MainLayout/TopHUD/HUDRow/StatsGroup/HygieneBadge/Icon
@onready var hygiene_val: Label = $MainLayout/TopHUD/HUDRow/StatsGroup/HygieneBadge/Val
@onready var sanity_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/StatsGroup/SanityBadge
@onready var sanity_icon: TextureRect = $MainLayout/TopHUD/HUDRow/StatsGroup/SanityBadge/Icon
@onready var sanity_val: Label = $MainLayout/TopHUD/HUDRow/StatsGroup/SanityBadge/Val
@onready var partner_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/BondsGroup/PartnerBadge
@onready var partner_icon: TextureRect = $MainLayout/TopHUD/HUDRow/BondsGroup/PartnerBadge/Icon
@onready var partner_val: Label = $MainLayout/TopHUD/HUDRow/BondsGroup/PartnerBadge/Val
@onready var client_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/BondsGroup/ClientBadge
@onready var client_icon: TextureRect = $MainLayout/TopHUD/HUDRow/BondsGroup/ClientBadge/Icon
@onready var client_val: Label = $MainLayout/TopHUD/HUDRow/BondsGroup/ClientBadge/Val
@onready var mom_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/BondsGroup/MomBadge
@onready var mom_icon: TextureRect = $MainLayout/TopHUD/HUDRow/BondsGroup/MomBadge/Icon
@onready var mom_val: Label = $MainLayout/TopHUD/HUDRow/BondsGroup/MomBadge/Val
@onready var friend_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/BondsGroup/FriendBadge
@onready var friend_icon: TextureRect = $MainLayout/TopHUD/HUDRow/BondsGroup/FriendBadge/Icon
@onready var friend_val: Label = $MainLayout/TopHUD/HUDRow/BondsGroup/FriendBadge/Val
@onready var hacker_badge: HBoxContainer = $MainLayout/TopHUD/HUDRow/BondsGroup/HackerBadge
@onready var hacker_icon: TextureRect = $MainLayout/TopHUD/HUDRow/BondsGroup/HackerBadge/Icon
@onready var hacker_val: Label = $MainLayout/TopHUD/HUDRow/BondsGroup/HackerBadge/Val
@onready var skills_btn: Button = $MainLayout/TopHUD/HUDRow/SkillsBtn
@onready var learn_btn: Button = $MainLayout/TopHUD/HUDRow/LearnBtn
@onready var quest_btn: Button = $MainLayout/TopHUD/HUDRow/QuestBtn
@onready var quest_alert_dot: PanelContainer = $MainLayout/TopHUD/HUDRow/QuestBtn/AlertDot
@onready var quest_dot_label: Label = $MainLayout/TopHUD/HUDRow/QuestBtn/AlertDot/DotLabel

@onready var eat_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/EatBtn
@onready var coffee_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/CoffeeBtn
@onready var laundry_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/LaundryBtn
@onready var partner_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/PartnerBtn
@onready var hangout_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/HangoutBtn
@onready var sleep_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/SleepBtn
@onready var gig_board_sep: HSeparator = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/GigBoardSep
@onready var gig_board_title: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/GigBoardTitle
@onready var find_gig_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/FindGigBtn
@onready var odd_job_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/OddJobBtn
@onready var dark_gig_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/DarkGigBtn

@onready var quest_modal: ColorRect = $QuestModal
@onready var quest_panel: PanelContainer = $QuestModal/QuestCenter/QuestPanel
@onready var quest_header_icon: TextureRect = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestHeader/QuestHeaderIcon
@onready var quest_modal_title: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestHeader/QuestModalTitle
@onready var quest_close_btn: Button = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestHeader/QuestCloseBtn
@onready var quest_modal_subtitle: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestModalSubtitle
@onready var quest_scroll: ScrollContainer = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll
@onready var quest_list: VBoxContainer = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList
@onready var quest_empty_label: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/QuestEmptyLabel
@onready var side_quest_card: PanelContainer = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/SideQuestCard
@onready var quest_title: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/SideQuestCard/QuestMargin/QuestVBox/QuestTitle
@onready var quest_desc: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/SideQuestCard/QuestMargin/QuestVBox/QuestDesc
@onready var send_mom_btn: Button = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/SideQuestCard/QuestMargin/QuestVBox/SendMomBtn
@onready var partner_quest_card: PanelContainer = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/PartnerQuestCard
@onready var cat_title: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/PartnerQuestCard/CatMargin/CatVBox/CatTitle
@onready var cat_desc: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/PartnerQuestCard/CatMargin/CatVBox/CatDesc
@onready var send_cat_btn: Button = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/PartnerQuestCard/CatMargin/CatVBox/SendCatBtn
@onready var vip_quest_card: PanelContainer = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/VipQuestCard
@onready var vip_title: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/VipQuestCard/VipMargin/VipVBox/VipTitle
@onready var vip_desc: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/VipQuestCard/VipMargin/VipVBox/VipDesc
@onready var landlord_quest_card: PanelContainer = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/LandlordQuestCard
@onready var landlord_title: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/LandlordTitle
@onready var landlord_desc: Label = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/LandlordDesc
@onready var fix_shop_btn: Button = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/LandlordBtns/FixShopBtn
@onready var pay_landlord_btn: Button = $QuestModal/QuestCenter/QuestPanel/QuestPanelMargin/QuestModalVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/LandlordBtns/PayLandlordBtn
@onready var learn_modal: ColorRect = $LearnModal
@onready var learn_panel: PanelContainer = $LearnModal/LearnCenter/LearnPanel
@onready var learn_header_icon: TextureRect = $LearnModal/LearnCenter/LearnPanel/LearnPanelMargin/LearnModalVBox/LearnHeader/LearnHeaderIcon
@onready var learn_modal_title: Label = $LearnModal/LearnCenter/LearnPanel/LearnPanelMargin/LearnModalVBox/LearnHeader/LearnModalTitle
@onready var learn_close_btn: Button = $LearnModal/LearnCenter/LearnPanel/LearnPanelMargin/LearnModalVBox/LearnHeader/LearnCloseBtn
@onready var learn_modal_subtitle: Label = $LearnModal/LearnCenter/LearnPanel/LearnPanelMargin/LearnModalVBox/LearnModalSubtitle
@onready var learn_list: VBoxContainer = $LearnModal/LearnCenter/LearnPanel/LearnPanelMargin/LearnModalVBox/LearnScroll/LearnList
@onready var skills_modal: ColorRect = $SkillsModal
@onready var skills_panel: PanelContainer = $SkillsModal/SkillsCenter/SkillsPanel
@onready var skills_header_icon: TextureRect = $SkillsModal/SkillsCenter/SkillsPanel/SkillsPanelMargin/SkillsModalVBox/SkillsHeader/SkillsHeaderIcon
@onready var skills_modal_title: Label = $SkillsModal/SkillsCenter/SkillsPanel/SkillsPanelMargin/SkillsModalVBox/SkillsHeader/SkillsModalTitle
@onready var skills_close_btn: Button = $SkillsModal/SkillsCenter/SkillsPanel/SkillsPanelMargin/SkillsModalVBox/SkillsHeader/SkillsCloseBtn
@onready var skills_modal_subtitle: Label = $SkillsModal/SkillsCenter/SkillsPanel/SkillsPanelMargin/SkillsModalVBox/SkillsModalSubtitle
@onready var skills_columns: HBoxContainer = $SkillsModal/SkillsCenter/SkillsPanel/SkillsPanelMargin/SkillsModalVBox/SkillsScroll/SkillsColumns
@onready var hint_label: Label = $MainLayout/BottomBar/HintLabel

@onready var day_ledger: PanelContainer = $DayLedger
@onready var ledger_title: Label = $DayLedger/LedgerMargin/LedgerVBox/LedgerTitle
@onready var ledger_body: RichTextLabel = $DayLedger/LedgerMargin/LedgerVBox/LedgerBody
@onready var next_day_btn: Button = $DayLedger/LedgerMargin/LedgerVBox/NextDayBtn
@onready var retire_ending_btn: Button = $DayLedger/LedgerMargin/LedgerVBox/RetireEndingBtn
@onready var intro_overlay: PanelContainer = $IntroOverlay
@onready var intro_continue_btn: Button = $IntroOverlay/CenterMargin/VBox/ContinueBtn
@onready var chat_popup: Control = $ChatPopup
@onready var shutdown_fx = $MonitorShutdownFX
@onready var ide_window = $MainLayout/WorkspaceSplit/IDEWindow
@onready var message_window = $MainLayout/WorkspaceSplit/LeftColumn/MessageWindow
@onready var story_director = $StoryDirector

var _ending_reached: String = ""
var _pending_day_ledger: bool = false
var _is_transitioning_out: bool = false
var _was_paused_before_quest: bool = false
var _was_paused_before_learn: bool = false
var _was_paused_before_skills: bool = false
var _active_quest_count: int = 0
var _quest_pulse_t: float = 0.0


func _ready() -> void:
	GameState.is_hangout_mode = false
	_apply_cute_anime_ui()
	day_ledger.visible = false

	eat_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("eat")
	)
	coffee_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("drink_coffee")
	)
	laundry_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("laundry")
	)
	partner_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("text_partner")
	)
	hangout_btn.pressed.connect(_on_hangout_pressed)
	sleep_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("sleep")
	)
	find_gig_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.search_new_gig()
	)
	odd_job_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.search_odd_job()
	)
	dark_gig_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.search_dark_gig()
	)
	send_mom_btn.pressed.connect(func() -> void:
		_close_quest_modal(false)
		SoundManager.play_sfx("cash")
		GameState.perform_action("send_mom_money")
	)
	send_cat_btn.pressed.connect(func() -> void:
		_close_quest_modal(false)
		SoundManager.play_sfx("cash")
		GameState.perform_action("send_partner_cat_money")
	)
	fix_shop_btn.pressed.connect(func() -> void:
		_close_quest_modal(false)
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("fix_landlord_shop")
	)
	pay_landlord_btn.pressed.connect(func() -> void:
		_close_quest_modal(false)
		SoundManager.play_sfx("cash")
		GameState.perform_action("pay_landlord_deal")
	)
	skills_btn.pressed.connect(_open_skills_modal)
	skills_close_btn.pressed.connect(func() -> void: _close_skills_modal(true))
	skills_modal.gui_input.connect(_on_skills_modal_backdrop_input)
	learn_btn.pressed.connect(_open_learn_modal)
	learn_close_btn.pressed.connect(func() -> void: _close_learn_modal(true))
	learn_modal.gui_input.connect(_on_learn_modal_backdrop_input)
	quest_btn.pressed.connect(_open_quest_modal)
	quest_close_btn.pressed.connect(func() -> void: _close_quest_modal(true))
	quest_modal.gui_input.connect(_on_quest_modal_backdrop_input)
	cpu_ram_btn.pressed.connect(func() -> void:
		if GameState.buy_shop_item("cpu_ram"):
			SoundManager.play_sfx("cash")
	)
	netplik_btn.pressed.connect(func() -> void:
		if GameState.buy_shop_item("netplik"):
			SoundManager.play_sfx("cash")
	)
	gotek_btn.pressed.connect(func() -> void:
		if GameState.buy_shop_item("gotek"):
			SoundManager.play_sfx("cash")
	)
	ai_sub_btn.pressed.connect(func() -> void:
		if GameState.buy_shop_item("ai_sub"):
			SoundManager.play_sfx("cash")
	)
	next_day_btn.pressed.connect(_on_next_day_pressed)
	retire_ending_btn.pressed.connect(_on_retire_ending_pressed)
	if ide_window != null and ide_window.has_signal("boss_battle_requested"):
		ide_window.boss_battle_requested.connect(_on_boss_battle_requested)

	GameState.stats_changed.connect(_refresh_hud)
	GameState.time_ticked.connect(func(_d: int, _h: int, _m: int) -> void: _refresh_hud())
	GameState.day_ended.connect(_on_day_ended)
	GameState.vn_monologue_finished.connect(_on_vn_monologue_finished)
	GameState.game_over_triggered.connect(_on_game_over_triggered)
	GameState.game_finished.connect(_on_game_finished)
	StoryData.language_changed.connect(func(_l: String) -> void: _refresh_hud())

	SoundManager.play_bgm("gameplay", 0.7)
	_refresh_hud()

	# Restore smoothly when returning from HangoutScene / ConfidantArcanaScene / BossBattleScene
	if not GameState.pending_hangout_outcome.is_empty() or not GameState.pending_boss_outcome.is_empty() or not GameState.desktop_story_snapshot.is_empty():
		modulate = Color(0.0, 0.0, 0.0, 1.0)
		var fade_in := create_tween()
		fade_in.tween_property(self, "modulate", Color.WHITE, 0.32)
		call_deferred("_handle_hangout_return")


func save_desktop_snapshots() -> void:
	if ide_window != null and ide_window.has_method("export_snapshot"):
		GameState.desktop_ide_snapshot = ide_window.export_snapshot()
	if message_window != null and message_window.has_method("export_log"):
		GameState.desktop_chat_log = message_window.export_log()
	if story_director != null and story_director.has_method("export_snapshot"):
		GameState.desktop_story_snapshot = story_director.export_snapshot()


func _on_hangout_pressed() -> void:
	if _is_transitioning_out or not GameState.can_hangout_today():
		return
	SoundManager.play_sfx("ui_click")
	_is_transitioning_out = true
	GameState.is_hangout_mode = true
	GameState.is_paused = true
	save_desktop_snapshots()

	shutdown_fx.transition_finished.connect(
		func() -> void:
			if is_inside_tree():
				get_tree().call_deferred("change_scene_to_file", HANGOUT_SCENE),
		CONNECT_ONE_SHOT
	)
	shutdown_fx.play_smooth_fade(0.32)


func _on_boss_battle_requested(bug_count: int) -> void:
	if _is_transitioning_out:
		return
	SoundManager.play_sfx("deploy_bug", -3.0)
	_is_transitioning_out = true
	GameState.prepare_boss_battle(bug_count)
	GameState.is_boss_battle_mode = true
	GameState.is_paused = true
	save_desktop_snapshots()

	shutdown_fx.transition_finished.connect(
		func() -> void:
			if is_inside_tree():
				get_tree().call_deferred("change_scene_to_file", BOSS_BATTLE_SCENE),
		CONNECT_ONE_SHOT
	)
	shutdown_fx.play_smooth_fade(0.32)


func _handle_hangout_return() -> void:
	if not is_inside_tree():
		return
	if not GameState.pending_boss_outcome.is_empty():
		var outcome: Dictionary = GameState.pending_boss_outcome.duplicate(true)
		GameState.pending_boss_outcome.clear()
		if ide_window != null and ide_window.has_method("complete_after_boss_battle"):
			ide_window.complete_after_boss_battle(outcome)
	elif not GameState.pending_hangout_outcome.is_empty():
		GameState.finalize_pending_hangout()
	elif GameState.tutorial_step >= 3 and not GameState.is_vn_active and GameState.pending_ending == "" and GameState.game_over_reason == "":
		GameState.is_paused = false
	_refresh_hud()


func _process(delta: float) -> void:
	var need_pulse := (_active_quest_count > 0 and quest_btn.visible) or GameState.skill_points > 0
	if need_pulse:
		_quest_pulse_t += delta * 5.2
		var pulse := 0.5 + 0.5 * sin(_quest_pulse_t)
		if _active_quest_count > 0 and quest_btn.visible:
			var dot_scale := lerpf(0.92, 1.18, pulse)
			quest_alert_dot.pivot_offset = quest_alert_dot.size * 0.5
			quest_alert_dot.scale = Vector2(dot_scale, dot_scale)
			quest_btn.modulate = Color(1.0, lerpf(0.92, 1.06, pulse), lerpf(0.92, 1.06, pulse), 1.0)
		else:
			quest_btn.modulate = Color.WHITE
			quest_alert_dot.scale = Vector2.ONE
		if GameState.skill_points > 0:
			skills_btn.modulate = Color(1.0, lerpf(0.92, 1.08, pulse), lerpf(0.85, 1.04, pulse), 1.0)
		else:
			skills_btn.modulate = Color.WHITE
	else:
		quest_btn.modulate = Color.WHITE
		quest_alert_dot.scale = Vector2.ONE
		skills_btn.modulate = Color.WHITE


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if skills_modal.visible:
			_close_skills_modal(true)
			get_viewport().set_input_as_handled()
		elif learn_modal.visible:
			_close_learn_modal(true)
			get_viewport().set_input_as_handled()
		elif quest_modal.visible:
			_close_quest_modal(true)
			get_viewport().set_input_as_handled()


func _open_skills_modal() -> void:
	if skills_modal.visible or _is_transitioning_out:
		return
	if learn_modal.visible:
		_close_learn_modal(false)
	if quest_modal.visible:
		_close_quest_modal(false)
	SoundManager.play_sfx("ui_click")
	_was_paused_before_skills = GameState.is_paused
	GameState.is_paused = true
	skills_modal.visible = true
	_refresh_skills_ui()
	skills_panel.pivot_offset = skills_panel.custom_minimum_size * 0.5
	skills_panel.scale = Vector2(0.94, 0.94)
	var tw := create_tween()
	tw.tween_property(skills_panel, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)


func _close_skills_modal(play_sound: bool = true) -> void:
	if not skills_modal.visible:
		return
	if play_sound:
		SoundManager.play_sfx("ui_click")
	skills_modal.visible = false
	if not _was_paused_before_skills and not GameState.is_vn_active and not GameState.is_popup_active and not GameState.is_deploy_pending and not GameState.weekly_rent_ready and GameState.tutorial_step >= 3 and GameState.pending_ending == "" and GameState.game_over_reason == "":
		GameState.is_paused = false
	_refresh_hud()


func _on_skills_modal_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var panel_rect := Rect2(skills_panel.global_position, skills_panel.size)
		if not panel_rect.has_point(event.global_position):
			_close_skills_modal(true)


func _on_unlock_skill_pressed(skill_id: String) -> void:
	if GameState.unlock_skill(skill_id):
		SoundManager.play_sfx("deploy_success", -4.0)
		_refresh_skills_ui()
		_refresh_hud()


func _open_learn_modal() -> void:
	if learn_modal.visible or _is_transitioning_out:
		return
	if skills_modal.visible:
		_close_skills_modal(false)
	if quest_modal.visible:
		_close_quest_modal(false)
	SoundManager.play_sfx("ui_click")
	_was_paused_before_learn = GameState.is_paused
	GameState.is_paused = true
	learn_modal.visible = true
	_refresh_learn_ui()
	learn_panel.pivot_offset = learn_panel.custom_minimum_size * 0.5
	learn_panel.scale = Vector2(0.94, 0.94)
	var tw := create_tween()
	tw.tween_property(learn_panel, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)


func _close_learn_modal(play_sound: bool = true) -> void:
	if not learn_modal.visible:
		return
	if play_sound:
		SoundManager.play_sfx("ui_click")
	learn_modal.visible = false
	if not _was_paused_before_learn and not GameState.is_vn_active and not GameState.is_popup_active and not GameState.is_deploy_pending and GameState.tutorial_step >= 3 and GameState.pending_ending == "" and GameState.game_over_reason == "":
		GameState.is_paused = false
	_refresh_hud()


func _on_learn_modal_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var panel_rect := Rect2(learn_panel.global_position, learn_panel.size)
		if not panel_rect.has_point(event.global_position):
			_close_learn_modal(true)


func _on_learn_course_pressed(course_id: String) -> void:
	_close_learn_modal(false)
	if GameState.learn_language(course_id):
		SoundManager.play_sfx("cash")


func _open_quest_modal() -> void:
	if quest_modal.visible or _is_transitioning_out:
		return
	if skills_modal.visible:
		_close_skills_modal(false)
	if learn_modal.visible:
		_close_learn_modal(false)
	SoundManager.play_sfx("ui_click")
	_was_paused_before_quest = GameState.is_paused
	GameState.is_paused = true
	quest_modal.visible = true
	_refresh_side_quest_ui()
	quest_panel.pivot_offset = quest_panel.custom_minimum_size * 0.5
	quest_panel.scale = Vector2(0.94, 0.94)
	var tw := create_tween()
	tw.tween_property(quest_panel, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)


func _close_quest_modal(play_sound: bool = true) -> void:
	if not quest_modal.visible:
		return
	if play_sound:
		SoundManager.play_sfx("ui_click")
	quest_modal.visible = false
	if not _was_paused_before_quest and not GameState.is_vn_active and not GameState.is_popup_active and not GameState.is_deploy_pending and GameState.tutorial_step >= 3 and GameState.pending_ending == "" and GameState.game_over_reason == "":
		GameState.is_paused = false
	_refresh_hud()


func _on_quest_modal_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var panel_rect := Rect2(quest_panel.global_position, quest_panel.size)
		if not panel_rect.has_point(event.global_position):
			_close_quest_modal(true)


func _can_trigger_quest_action(action_id: String) -> bool:
	if GameState.tutorial_step < 3 or GameState.is_vn_active or GameState.is_popup_active or GameState.is_deploy_pending:
		return false
	if GameState.is_paused and not (quest_modal.visible and not _was_paused_before_quest):
		return false
	match action_id:
		"send_mom_money":
			return GameState.mom_quest_status == "active" and GameState.cash >= GameState.MOM_QUEST_AMOUNT
		"send_partner_cat_money":
			return GameState.partner_cat_quest_status == "active" and GameState.cash >= GameState.PARTNER_CAT_AMOUNT
		"fix_landlord_shop":
			return GameState.landlord_quest_status == "active"
		"pay_landlord_deal":
			return GameState.landlord_quest_status == "active" and GameState.cash >= GameState.LANDLORD_DEAL_COST
	return false


func _on_game_over_triggered(reason_id: String) -> void:
	if not is_inside_tree() or _is_transitioning_out:
		return
	_is_transitioning_out = true
	chat_popup.visible = false
	quest_modal.visible = false
	day_ledger.visible = false
	_pending_day_ledger = false

	var data: Dictionary = StoryData.get_story("story_game_overs", reason_id)
	var scene_path: String = data.get("scene_path", "res://scenes/game_over.tscn")
	var use_crt_shutdown := reason_id in ["GAMEOVER_HUNGER", "GAMEOVER_ENERGY", "GAMEOVER_SANITY"]

	shutdown_fx.transition_finished.connect(
		func() -> void:
			if is_inside_tree():
				get_tree().call_deferred("change_scene_to_file", scene_path),
		CONNECT_ONE_SHOT
	)

	if use_crt_shutdown:
		SoundManager.stop_bgm(0.25)
		SoundManager.play_sfx("glitch_shutdown", -2.0)
		shutdown_fx.play_monitor_shutdown(reason_id, main_layout)
	else:
		shutdown_fx.play_smooth_fade(0.45)


func _apply_cute_anime_ui() -> void:
	theme = AnimeUITheme.build_theme()

	var hud_style := AnimeUITheme.make_panel_style(Color("#202847", 0.95), AnimeUITheme.SKY, 16, 2, 6)
	hud_style.content_margin_left = 20
	hud_style.content_margin_right = 20
	hud_style.content_margin_top = 11
	hud_style.content_margin_bottom = 11
	top_hud.add_theme_stylebox_override("panel", hud_style)

	var dock_style := AnimeUITheme.make_panel_style(Color("#202847", 0.94), AnimeUITheme.LAVENDER, 18, 2, 10)
	dock_style.content_margin_left = 16
	dock_style.content_margin_right = 16
	dock_style.content_margin_top = 16
	dock_style.content_margin_bottom = 16
	life_dock.add_theme_stylebox_override("panel", dock_style)

	var shop_style := AnimeUITheme.make_panel_style(Color("#202847", 0.94), AnimeUITheme.PEACH, 18, 2, 10)
	shop_style.content_margin_left = 14
	shop_style.content_margin_right = 14
	shop_style.content_margin_top = 14
	shop_style.content_margin_bottom = 14
	shop_panel.add_theme_stylebox_override("panel", shop_style)
	shop_title.add_theme_color_override("font_color", Color("#FFDAB8"))

	AnimeUITheme.style_pastel_button(cpu_ram_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	cpu_ram_btn.icon = AnimeUITheme.get_icon("chip")
	AnimeUITheme.style_pastel_button(netplik_btn, AnimeUITheme.SAKURA, AnimeUITheme.SAKURA_DEEP)
	netplik_btn.icon = AnimeUITheme.get_icon("tv")
	AnimeUITheme.style_pastel_button(gotek_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	gotek_btn.icon = AnimeUITheme.get_icon("scooter")
	AnimeUITheme.style_pastel_button(ai_sub_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	ai_sub_btn.icon = AnimeUITheme.get_icon("bot")

	dock_title.add_theme_color_override("font_color", Color("#BFE9FF"))
	clock_label.add_theme_color_override("font_color", Color("#C9DEFF"))
	cash_label.add_theme_color_override("font_color", AnimeUITheme.MINT)
	hint_label.add_theme_color_override("font_color", Color("#C9D6FF"))

	# TopHUD stat & bond icons
	energy_icon.texture = AnimeUITheme.get_icon("stat_energy")
	hunger_icon.texture = AnimeUITheme.get_icon("stat_hunger")
	hygiene_icon.texture = AnimeUITheme.get_icon("stat_hygiene")
	sanity_icon.texture = AnimeUITheme.get_icon("stat_sanity")
	partner_icon.texture = AnimeUITheme.get_icon("bond_partner")
	client_icon.texture = AnimeUITheme.get_icon("bond_client")
	mom_icon.texture = AnimeUITheme.get_icon("bond_mom")
	friend_icon.texture = AnimeUITheme.get_icon("bond_raka")
	hacker_icon.texture = AnimeUITheme.get_icon("bond_hacker")
	for badge in [energy_badge, hunger_badge, hygiene_badge, sanity_badge, partner_badge, client_badge, mom_badge, friend_badge, hacker_badge]:
		badge.mouse_default_cursor_shape = Control.CURSOR_HELP

	AnimeUITheme.style_pastel_button(eat_btn, AnimeUITheme.PEACH, AnimeUITheme.PEACH_DEEP)
	eat_btn.icon = AnimeUITheme.get_icon("eat")
	AnimeUITheme.style_pastel_button(coffee_btn, Color("#FFD996"), Color("#C48F47"))
	coffee_btn.icon = AnimeUITheme.get_icon("coffee")
	AnimeUITheme.style_pastel_button(laundry_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	laundry_btn.icon = AnimeUITheme.get_icon("laundry")
	AnimeUITheme.style_pastel_button(partner_btn, AnimeUITheme.SAKURA, AnimeUITheme.SAKURA_DEEP)
	partner_btn.icon = AnimeUITheme.get_icon("partner")
	AnimeUITheme.style_pastel_button(hangout_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	hangout_btn.icon = AnimeUITheme.get_icon("hangout")
	AnimeUITheme.style_pastel_button(sleep_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	sleep_btn.icon = AnimeUITheme.get_icon("sleep")

	gig_board_title.add_theme_color_override("font_color", Color("#C9F0FF"))
	AnimeUITheme.style_pastel_button(find_gig_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	find_gig_btn.icon = AnimeUITheme.get_icon("search")
	AnimeUITheme.style_pastel_button(odd_job_btn, AnimeUITheme.PEACH, AnimeUITheme.PEACH_DEEP)
	odd_job_btn.icon = AnimeUITheme.get_icon("odd_job")
	AnimeUITheme.style_pastel_button(dark_gig_btn, Color("#FF4D6D"), Color("#991B36"), Color("#FFF5FA"))
	dark_gig_btn.icon = AnimeUITheme.get_icon("dark")

	side_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3D234A", 0.96), AnimeUITheme.PEACH, 12, 2, 0))
	quest_title.add_theme_color_override("font_color", Color("#FFE0B8"))
	quest_desc.add_theme_color_override("font_color", AnimeUITheme.CREAM_TEXT)
	AnimeUITheme.style_pastel_button(send_mom_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	send_mom_btn.icon = AnimeUITheme.get_icon("bond_mom")

	partner_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3D2042", 0.96), AnimeUITheme.SAKURA, 12, 2, 0))
	cat_title.add_theme_color_override("font_color", Color("#FFD1E8"))
	cat_desc.add_theme_color_override("font_color", AnimeUITheme.CREAM_TEXT)
	AnimeUITheme.style_pastel_button(send_cat_btn, AnimeUITheme.SAKURA, AnimeUITheme.SAKURA_DEEP)
	send_cat_btn.icon = AnimeUITheme.get_icon("bond_partner")

	vip_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1A2D4A", 0.96), AnimeUITheme.SKY, 12, 2, 0))
	vip_title.add_theme_color_override("font_color", Color("#BCEBFF"))
	vip_desc.add_theme_color_override("font_color", AnimeUITheme.CREAM_TEXT)

	landlord_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3A2C1D", 0.96), AnimeUITheme.PEACH, 12, 2, 0))
	landlord_title.add_theme_color_override("font_color", Color("#FFE5A8"))
	landlord_desc.add_theme_color_override("font_color", AnimeUITheme.CREAM_TEXT)
	AnimeUITheme.style_pastel_button(fix_shop_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	fix_shop_btn.icon = AnimeUITheme.get_icon("deploy")
	AnimeUITheme.style_pastel_button(pay_landlord_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	pay_landlord_btn.icon = AnimeUITheme.get_icon("bond_mom")

	day_ledger.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#2D1F47", 0.98), AnimeUITheme.SAKURA, 20, 3, 14))
	ledger_title.add_theme_color_override("font_color", Color("#FFD6EA"))
	ledger_title.add_theme_font_size_override("font_size", 20)
	AnimeUITheme.style_pastel_button(next_day_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)

	intro_overlay.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#23173A", 0.96), AnimeUITheme.SAKURA, 0, 0, 0))
	AnimeUITheme.style_pastel_button(intro_continue_btn, AnimeUITheme.SAKURA, AnimeUITheme.SAKURA_DEEP)
	AnimeUITheme.style_pastel_button(skills_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	skills_btn.icon = AnimeUITheme.get_icon("skills")
	skills_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#24183D", 0.98), Color("#FFE066"), 22, 3, 18))
	skills_header_icon.texture = AnimeUITheme.get_icon("skills")
	skills_modal_title.add_theme_color_override("font_color", Color("#FFE082"))
	skills_modal_subtitle.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
	AnimeUITheme.style_pastel_button(skills_close_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)
	AnimeUITheme.style_pastel_button(retire_ending_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)

	AnimeUITheme.style_pastel_button(learn_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	learn_btn.icon = AnimeUITheme.get_icon("learn")
	learn_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#24183D", 0.98), AnimeUITheme.SKY, 22, 3, 18))
	learn_header_icon.texture = AnimeUITheme.get_icon("learn")
	learn_modal_title.add_theme_color_override("font_color", Color("#A8E6FF"))
	learn_modal_subtitle.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
	AnimeUITheme.style_pastel_button(learn_close_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)

	AnimeUITheme.style_pastel_button(quest_btn, Color("#FFE066"), Color("#C4941A"))
	quest_btn.icon = AnimeUITheme.get_icon("quest_log")
	var dot_sb := StyleBoxFlat.new()
	dot_sb.bg_color = Color("#FF3B6B")
	dot_sb.border_color = Color("#FFF5FA")
	dot_sb.set_border_width_all(2)
	dot_sb.set_corner_radius_all(10)
	quest_alert_dot.add_theme_stylebox_override("panel", dot_sb)
	quest_dot_label.add_theme_color_override("font_color", Color("#FFF5FA"))

	quest_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#24183D", 0.98), AnimeUITheme.PEACH, 22, 3, 18))
	quest_header_icon.texture = AnimeUITheme.get_icon("quest_log")
	quest_modal_title.add_theme_color_override("font_color", Color("#FFE082"))
	quest_modal_subtitle.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
	quest_empty_label.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
	AnimeUITheme.style_pastel_button(quest_close_btn, AnimeUITheme.ROSE_SOFT, AnimeUITheme.SAKURA_DEEP)


func _on_vn_monologue_finished() -> void:
	if _pending_day_ledger:
		_pending_day_ledger = false
		GameState.is_paused = true
		day_ledger.visible = true
		_refresh_hud()


func _refresh_hud() -> void:
	dock_title.text = StoryData.tr_ui("dock_title", "LIFE & CHORES")
	shop_title.text = StoryData.tr_ui("shop_title", "SHOP & SUBS")
	gig_board_title.text = StoryData.tr_ui("gig_board_title", "GIG BOARD")
	find_gig_btn.text = StoryData.tr_ui("btn_find_gig", "Search New Gig (30m)")
	odd_job_btn.text = StoryData.tr_ui("btn_odd_job", "Odd Jobs (Quick Cash)")
	dark_gig_btn.text = StoryData.tr_ui("btn_dark_gig", "Darknet Gig (20m)")
	intro_continue_btn.text = StoryData.tr_ui("intro_continue", "Continue ->")

	clock_label.text = StoryData.tr_ui("hud_week_day", "W%d D%d/%d | %02d:%02d") % [
		GameState.current_week,
		GameState.current_day,
		GameState.MAX_DAYS,
		GameState.hour,
		GameState.minute
	]
	clock_label.tooltip_text = "Lv.%d %s • XP %d/%d • Bosses: %d" % [
		GameState.dev_level, GameState.get_career_rank_title(),
		GameState.dev_xp, GameState.get_xp_for_next_level(), GameState.bosses_defeated
	]
	cash_label.text = StoryData.localize_currency_in_text(
		StoryData.tr_ui("hud_cash", "Cash: $%d / Rent: $%d") % [GameState.cash, GameState.get_effective_rent_due()]
	)
	_update_hud_badge(energy_badge, energy_val, int(GameState.energy), Color("#FFE680"), StoryData.tr_ui("tip_energy", "Energy: %d/100"))
	_update_hud_badge(hunger_badge, hunger_val, int(GameState.hunger), Color("#FFC28A"), StoryData.tr_ui("tip_hunger", "Hunger: %d/100"))
	_update_hud_badge(hygiene_badge, hygiene_val, int(GameState.hygiene), Color("#8CE0FF"), StoryData.tr_ui("tip_hygiene", "Hygiene: %d/100"))
	_update_hud_badge(sanity_badge, sanity_val, int(GameState.sanity), Color("#D2B5FF"), StoryData.tr_ui("tip_sanity", "Sanity: %d/100"))
	_update_hud_badge(partner_badge, partner_val, GameState.partner_bond, Color("#FF99C4"), _bond_tip("girlfriend", StoryData.tr_ui("tip_partner", "Partner Bond: %d/100")))
	_update_hud_badge(client_badge, client_val, GameState.client_trust, Color("#7EF0C7"), _bond_tip("client", StoryData.tr_ui("tip_client", "Client Trust: %d/100")))
	_update_hud_badge(mom_badge, mom_val, GameState.mom_bond, Color("#FFE09E"), _bond_tip("mom", StoryData.tr_ui("tip_mom", "Mom Bond: %d/100")))
	_update_hud_badge(friend_badge, friend_val, GameState.friend_bond, Color("#7CD8FF"), _bond_tip("raka", StoryData.tr_ui("tip_raka", "Raka Bond: %d/100")))
	hacker_badge.visible = GameState.hacker_unlocked
	if GameState.hacker_unlocked:
		_update_hud_badge(hacker_badge, hacker_val, GameState.hacker_bond, Color("#FF4D6D"), _bond_tip("hacker", StoryData.tr_ui("tip_hacker", "NekoPhantom Bond: %d/100")))

	var meal_cost := GameState.get_meal_cost()
	var eat_cd := 0 if GameState.is_day1_tutorial_active() else GameState.get_cooldown_remaining("eat")
	var eat_txt := StoryData.localize_currency_in_text(StoryData.tr_ui("btn_eat", "Eat Meal (-$%d, +40 {icon:stat_hunger})") % meal_cost)
	if eat_cd > 0:
		eat_txt += " [%dm CD]" % eat_cd
	AnimeUITheme.set_button_icon_text(eat_btn, eat_txt)
	eat_btn.disabled = not GameState.is_action_allowed("eat") or (eat_cd == 0 and GameState.cash < meal_cost)
	eat_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if eat_cd > 0 else Color.WHITE

	var coffee_cd := 0 if GameState.is_day1_tutorial_active() else GameState.get_cooldown_remaining("drink_coffee")
	var coffee_txt := StoryData.localize_currency_in_text(StoryData.tr_ui("btn_coffee", "Drink Coffee (-$%d, +25 {icon:stat_energy})") % GameState.COFFEE_COST)
	if coffee_cd > 0:
		coffee_txt += " [%dm CD]" % coffee_cd
	AnimeUITheme.set_button_icon_text(coffee_btn, coffee_txt)
	coffee_btn.disabled = not GameState.is_action_allowed("drink_coffee") or (coffee_cd == 0 and GameState.cash < GameState.COFFEE_COST)
	coffee_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if coffee_cd > 0 else Color.WHITE

	var laundry_cd := 0 if GameState.is_day1_tutorial_active() else GameState.get_cooldown_remaining("laundry")
	var laundry_txt := StoryData.localize_currency_in_text(StoryData.tr_ui("btn_laundry", "Do Laundry (-$%d, +45 {icon:stat_hygiene})") % GameState.LAUNDRY_COST)
	if laundry_cd > 0:
		laundry_txt += " [%dm CD]" % laundry_cd
	AnimeUITheme.set_button_icon_text(laundry_btn, laundry_txt)
	laundry_btn.disabled = not GameState.is_action_allowed("laundry") or (laundry_cd == 0 and GameState.cash < GameState.LAUNDRY_COST)
	laundry_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if laundry_cd > 0 else Color.WHITE

	var partner_cd := 0 if GameState.is_day1_tutorial_active() else GameState.get_cooldown_remaining("text_partner")
	var partner_txt := StoryData.tr_ui("btn_partner", "Text Partner (+12 {icon:bond_partner}, +14 {icon:stat_sanity})")
	if partner_cd > 0:
		partner_txt += " [%dm CD]" % partner_cd
	AnimeUITheme.set_button_icon_text(partner_btn, partner_txt)
	partner_btn.disabled = not GameState.is_action_allowed("text_partner")
	partner_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if partner_cd > 0 else Color.WHITE
	hangout_btn.text = StoryData.tr_ui("btn_hangout_done", "Hung Out Today (Done)") if GameState.hangout_used_today else StoryData.tr_ui("btn_hangout", "Hang Out (1/Day, 60m)")
	hangout_btn.disabled = not GameState.can_hangout_today()
	sleep_btn.text = StoryData.tr_ui("btn_sleep", "Sleep Until 08:00 (End Day)")
	sleep_btn.disabled = not GameState.is_action_allowed("sleep")
	_refresh_shop_ui()

	var show_gig_board := not GameState.is_day1_tutorial_active()
	gig_board_sep.visible = show_gig_board
	gig_board_title.visible = show_gig_board
	find_gig_btn.visible = show_gig_board
	odd_job_btn.visible = show_gig_board
	dark_gig_btn.visible = show_gig_board
	var can_search_gig := show_gig_board and GameState.active_gig_deployed and not GameState.is_paused and GameState.tutorial_step >= 3
	var can_odd_job := show_gig_board and not GameState.is_paused and GameState.tutorial_step >= 3
	var odd_rem := GameState.get_odd_jobs_remaining_today()
	var dark_rem := GameState.get_dark_gigs_remaining_today()
	odd_job_btn.text = "%s (%d/%d)" % [StoryData.tr_ui("btn_odd_job", "Odd Jobs (Quick Cash)"), odd_rem, GameState.MAX_ODD_JOBS_PER_DAY]
	dark_gig_btn.text = "%s (%d/%d)" % [StoryData.tr_ui("btn_dark_gig", "Darknet Gig (20m)"), dark_rem, GameState.MAX_DARK_GIGS_PER_DAY]
	find_gig_btn.disabled = not can_search_gig
	odd_job_btn.disabled = not can_odd_job
	odd_job_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if odd_rem <= 0 else Color.WHITE
	dark_gig_btn.disabled = not can_search_gig
	dark_gig_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if dark_rem <= 0 else Color.WHITE

	if not _is_transitioning_out and GameState.game_over_reason == "" and GameState.pending_ending == "":
		var desired_bgm := "darknet" if (GameState.active_gig_is_dark and not GameState.active_gig_deployed) else "gameplay"
		if SoundManager.current_bgm_id != desired_bgm:
			SoundManager.play_bgm(desired_bgm, 0.7)

	_refresh_side_quest_ui()
	_refresh_skills_button()
	if skills_modal.visible:
		_refresh_skills_ui()
	_refresh_learn_button()
	if learn_modal.visible:
		_refresh_learn_ui()

	if GameState.is_day1_tutorial_active():
		match GameState.day1_tutorial_stage:
			"work":
				hint_label.text = StoryData.tr_ui("hint_d1_work")
			"laundry":
				hint_label.text = StoryData.tr_ui("hint_d1_laundry")
			"eat":
				hint_label.text = StoryData.tr_ui("hint_d1_eat")
			"text_partner":
				hint_label.text = StoryData.tr_ui("hint_d1_partner")
			"sleep":
				hint_label.text = StoryData.tr_ui("hint_d1_sleep")
	else:
		hint_label.text = StoryData.tr_ui("hint_default")


func _bond_tip(confidant_id: String, base_fmt: String) -> String:
	var rank := GameState.get_confidant_rank(confidant_id)
	var tier := GameState.get_confidant_rank_tier(confidant_id)
	var rank_str := "RANK MAX" if tier == "MAX" else ("RANK 1 [LOW]" if tier == "LOW" else "Rank %d/%d" % [rank, GameState.CONFIDANT_MAX_RANK])
	return "%s • Social Link: %s" % [base_fmt, rank_str]


func _update_hud_badge(badge: HBoxContainer, val_lbl: Label, amount: int, normal_col: Color, tip_fmt: String) -> void:
	val_lbl.text = str(amount)
	var warn := amount < 30
	val_lbl.add_theme_color_override("font_color", Color("#FF5C77") if warn else normal_col)
	badge.tooltip_text = tip_fmt % amount


func _refresh_shop_ui() -> void:
	var shop_cd := GameState.get_cooldown_remaining("shop")
	var cd_suffix := (" [%dm CD]" % shop_cd) if shop_cd > 0 else ""

	var cpu_buyable := GameState.can_buy_shop_item("cpu_ram", true)
	if GameState.cpu_ram_level >= GameState.MAX_CPU_RAM_LEVEL:
		cpu_ram_btn.text = StoryData.tr_ui("shop_cpu_max", "CPU & RAM [MAX Lv.%d]") % GameState.MAX_CPU_RAM_LEVEL
	else:
		cpu_ram_btn.text = StoryData.localize_currency_in_text(StoryData.tr_ui("shop_cpu_next", "CPU & RAM Lv.%d ($%d)") % [GameState.cpu_ram_level + 1, GameState.get_next_cpu_ram_cost()]) + (cd_suffix if cpu_buyable else "")
	cpu_ram_btn.disabled = not cpu_buyable
	cpu_ram_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if (cpu_buyable and shop_cd > 0) else Color.WHITE

	var net_buyable := GameState.can_buy_shop_item("netplik", true)
	var net_txt := StoryData.localize_currency_in_text((StoryData.tr_ui("shop_netplik_on") if GameState.has_netplik_sub else StoryData.tr_ui("shop_netplik_buy")) % GameState.NETPLIK_DAILY_COST)
	if net_buyable and shop_cd > 0:
		net_txt += cd_suffix
	AnimeUITheme.set_button_icon_text(netplik_btn, net_txt)
	netplik_btn.disabled = not net_buyable
	netplik_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if (net_buyable and shop_cd > 0) else Color.WHITE

	var gotek_buyable := GameState.can_buy_shop_item("gotek", true)
	gotek_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("shop_gotek_on") if GameState.has_gotek_sub else StoryData.tr_ui("shop_gotek_buy")) % GameState.GOTEK_DAILY_COST) + (cd_suffix if gotek_buyable else "")
	gotek_btn.disabled = not gotek_buyable
	gotek_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if (gotek_buyable and shop_cd > 0) else Color.WHITE

	var ai_buyable := GameState.can_buy_shop_item("ai_sub", true)
	ai_sub_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("shop_ai_on") if GameState.has_ai_sub else StoryData.tr_ui("shop_ai_buy")) % GameState.AI_SUB_DAILY_COST) + (cd_suffix if ai_buyable else "")
	ai_sub_btn.disabled = not ai_buyable
	ai_sub_btn.modulate = Color(0.76, 0.72, 0.86, 0.92) if (ai_buyable and shop_cd > 0) else Color.WHITE


func _refresh_side_quest_ui() -> void:
	quest_modal_title.text = StoryData.tr_ui("quest_modal_title", "SIDE QUEST JOURNAL")
	quest_modal_subtitle.text = StoryData.tr_ui("quest_modal_subtitle", "Track urgent favors, VIP bounties & rent deals before their deadlines!")
	quest_close_btn.text = StoryData.tr_ui("quest_modal_close", "Close")
	quest_empty_label.text = StoryData.tr_ui("quest_empty", "No side quests right now.")

	match GameState.mom_quest_status:
		"none":
			side_quest_card.visible = false
		"active":
			side_quest_card.visible = true
			side_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3D234A", 0.96), AnimeUITheme.PEACH, 14, 2, 6))
			quest_title.add_theme_color_override("font_color", Color("#FFE0B8"))
			var days_left := GameState.MOM_QUEST_DEADLINE_DAY - GameState.current_day
			if days_left <= 0:
				quest_title.text = StoryData.tr_ui("quest_due_tonight")
			else:
				quest_title.text = StoryData.tr_ui("quest_due_days") % [GameState.MOM_QUEST_DEADLINE_DAY, days_left]
			quest_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("quest_desc") % GameState.MOM_QUEST_AMOUNT)
			send_mom_btn.visible = true
			send_mom_btn.disabled = not _can_trigger_quest_action("send_mom_money")
			send_mom_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("quest_send") if GameState.cash >= GameState.MOM_QUEST_AMOUNT else StoryData.tr_ui("quest_need")) % GameState.MOM_QUEST_AMOUNT)
		"completed":
			side_quest_card.visible = true
			side_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 14, 2, 0))
			quest_title.text = StoryData.tr_ui("quest_done_title")
			quest_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			quest_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("quest_done_desc") % GameState.MOM_QUEST_AMOUNT)
			send_mom_btn.visible = false
		"failed":
			side_quest_card.visible = true
			side_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 14, 2, 0))
			quest_title.text = StoryData.tr_ui("quest_fail_title")
			quest_title.add_theme_color_override("font_color", Color("#FF8888"))
			quest_desc.text = StoryData.tr_ui("quest_fail_desc") % GameState.MOM_QUEST_DEADLINE_DAY
			send_mom_btn.visible = false

	match GameState.partner_cat_quest_status:
		"none":
			partner_quest_card.visible = false
		"active":
			partner_quest_card.visible = true
			partner_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3D2042", 0.96), AnimeUITheme.SAKURA, 14, 2, 6))
			cat_title.add_theme_color_override("font_color", Color("#FFD1E8"))
			var cat_days_left := GameState.PARTNER_CAT_DEADLINE_DAY - GameState.current_day
			if cat_days_left <= 0:
				cat_title.text = StoryData.tr_ui("cat_quest_due_tonight")
			else:
				cat_title.text = StoryData.tr_ui("cat_quest_due_days") % [GameState.PARTNER_CAT_DEADLINE_DAY, cat_days_left]
			cat_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("cat_quest_desc") % GameState.PARTNER_CAT_AMOUNT)
			send_cat_btn.visible = true
			send_cat_btn.disabled = not _can_trigger_quest_action("send_partner_cat_money")
			send_cat_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("cat_quest_send") if GameState.cash >= GameState.PARTNER_CAT_AMOUNT else StoryData.tr_ui("cat_quest_need")) % GameState.PARTNER_CAT_AMOUNT)
		"completed":
			partner_quest_card.visible = true
			partner_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 14, 2, 0))
			cat_title.text = StoryData.tr_ui("cat_quest_done_title")
			cat_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			cat_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("cat_quest_done_desc") % GameState.PARTNER_CAT_AMOUNT)
			send_cat_btn.visible = false
		"failed":
			partner_quest_card.visible = true
			partner_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 14, 2, 0))
			cat_title.text = StoryData.tr_ui("cat_quest_fail_title")
			cat_title.add_theme_color_override("font_color", Color("#FF8888"))
			cat_desc.text = StoryData.tr_ui("cat_quest_fail_desc") % GameState.PARTNER_CAT_DEADLINE_DAY
			send_cat_btn.visible = false

	match GameState.vip_bounty_quest_status:
		"none":
			vip_quest_card.visible = false
		"active":
			vip_quest_card.visible = true
			vip_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1A2D4A", 0.96), AnimeUITheme.SKY, 14, 2, 6))
			vip_title.add_theme_color_override("font_color", Color("#BCEBFF"))
			var vip_days := GameState.VIP_BOUNTY_DEADLINE_DAY - GameState.current_day
			if vip_days <= 0:
				vip_title.text = StoryData.tr_ui("vip_quest_due_tonight")
			else:
				vip_title.text = StoryData.tr_ui("vip_quest_due_days") % [GameState.VIP_BOUNTY_DEADLINE_DAY, vip_days]
			AnimeUITheme.set_label_icon_text(vip_desc, StoryData.localize_currency_in_text(StoryData.tr_ui("vip_quest_desc") % [GameState.VIP_BOUNTY_REWARD, GameState.vip_clean_gigs_progress, GameState.VIP_BOUNTY_TARGET]))
		"completed":
			vip_quest_card.visible = true
			vip_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 14, 2, 0))
			vip_title.text = StoryData.tr_ui("vip_quest_done_title")
			vip_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			AnimeUITheme.set_label_icon_text(vip_desc, StoryData.localize_currency_in_text(StoryData.tr_ui("vip_quest_done_desc") % GameState.VIP_BOUNTY_REWARD))
		"failed":
			vip_quest_card.visible = true
			vip_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 14, 2, 0))
			vip_title.text = StoryData.tr_ui("vip_quest_fail_title")
			vip_title.add_theme_color_override("font_color", Color("#FF8888"))
			AnimeUITheme.set_label_icon_text(vip_desc, StoryData.tr_ui("vip_quest_fail_desc") % [GameState.VIP_BOUNTY_DEADLINE_DAY, GameState.vip_clean_gigs_progress])

	match GameState.landlord_quest_status:
		"none":
			landlord_quest_card.visible = false
		"active":
			landlord_quest_card.visible = true
			landlord_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3A2C1D", 0.96), AnimeUITheme.PEACH, 14, 2, 6))
			landlord_title.add_theme_color_override("font_color", Color("#FFE5A8"))
			var l_days := GameState.LANDLORD_DEAL_DEADLINE_DAY - GameState.current_day
			if l_days <= 0:
				landlord_title.text = StoryData.tr_ui("landlord_quest_due_tonight")
			else:
				landlord_title.text = StoryData.tr_ui("landlord_quest_due_days") % [GameState.LANDLORD_DEAL_DEADLINE_DAY, l_days]
			landlord_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("landlord_quest_desc") % [GameState.LANDLORD_DEAL_COST, GameState.LANDLORD_RENT_DISCOUNT])
			fix_shop_btn.visible = true
			fix_shop_btn.disabled = not _can_trigger_quest_action("fix_landlord_shop")
			AnimeUITheme.set_button_icon_text(fix_shop_btn, StoryData.tr_ui("landlord_fix_btn"))
			pay_landlord_btn.visible = true
			pay_landlord_btn.disabled = not _can_trigger_quest_action("pay_landlord_deal")
			pay_landlord_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("landlord_pay_btn") if GameState.cash >= GameState.LANDLORD_DEAL_COST else StoryData.tr_ui("landlord_need_btn")) % GameState.LANDLORD_DEAL_COST)
		"completed":
			landlord_quest_card.visible = true
			landlord_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 14, 2, 0))
			landlord_title.text = StoryData.tr_ui("landlord_quest_done_title")
			landlord_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			landlord_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("landlord_quest_done_desc") % [GameState.LANDLORD_RENT_DISCOUNT, GameState.get_effective_rent_due()])
			fix_shop_btn.visible = false
			pay_landlord_btn.visible = false
		"failed":
			landlord_quest_card.visible = true
			landlord_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 14, 2, 0))
			landlord_title.text = StoryData.tr_ui("landlord_quest_fail_title")
			landlord_title.add_theme_color_override("font_color", Color("#FF8888"))
			landlord_desc.text = StoryData.tr_ui("landlord_quest_fail_desc")
			fix_shop_btn.visible = false
			pay_landlord_btn.visible = false

	# Sort active quests to the top, completed/failed below
	var quest_entries := [
		{"card": side_quest_card, "status": GameState.mom_quest_status},
		{"card": partner_quest_card, "status": GameState.partner_cat_quest_status},
		{"card": vip_quest_card, "status": GameState.vip_bounty_quest_status},
		{"card": landlord_quest_card, "status": GameState.landlord_quest_status}
	]
	var active_count := 0
	var total_visible := 0
	var active_cards: Array[Control] = []
	var archive_cards: Array[Control] = []
	for entry in quest_entries:
		var st: String = entry["status"]
		if st == "active":
			active_count += 1
			total_visible += 1
			active_cards.append(entry["card"])
		elif st != "none":
			total_visible += 1
			archive_cards.append(entry["card"])

	var order_idx := 1 # Index 0 is QuestEmptyLabel
	for c in active_cards:
		quest_list.move_child(c, order_idx)
		order_idx += 1
	for c in archive_cards:
		quest_list.move_child(c, order_idx)
		order_idx += 1

	quest_empty_label.visible = total_visible == 0
	_active_quest_count = active_count

	# TopHUD Quest Notification Button with pulsing '!' alert badge
	quest_btn.visible = total_visible > 0
	if active_count > 0:
		quest_btn.text = StoryData.tr_ui("quest_btn_active", "Quests (%d!)") % active_count
		AnimeUITheme.style_pastel_button(quest_btn, Color("#FFE066"), Color("#C4941A"))
		quest_alert_dot.visible = true
		quest_dot_label.text = "!"
	elif total_visible > 0:
		quest_btn.text = StoryData.tr_ui("quest_btn_log", "Quests")
		AnimeUITheme.style_pastel_button(quest_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
		quest_alert_dot.visible = false


func _refresh_learn_button() -> void:
	var learned_count := GameState.learned_languages.size()
	var total_count := GameState.PROGRAMMING_COURSES.size()
	learn_btn.text = StoryData.tr_ui("learn_btn", "Learn (%d/%d)") % [learned_count, total_count]
	learn_btn.tooltip_text = StoryData.tr_ui("learn_btn_tooltip", "Learn Programming Languages")


func _refresh_learn_ui() -> void:
	var learned_count := GameState.learned_languages.size()
	var total_count := GameState.PROGRAMMING_COURSES.size()
	learn_modal_title.text = StoryData.tr_ui("learn_modal_title", "PROGRAMMING LANGUAGE COURSES")
	learn_modal_subtitle.text = StoryData.tr_ui("learn_modal_subtitle", "Spend cash, energy & time to study programming languages (%d/%d learned).") % [learned_count, total_count]
	learn_close_btn.text = StoryData.tr_ui("quest_modal_close", "Close")

	for child in learn_list.get_children():
		child.queue_free()

	var allow_while_modal := learn_modal.visible and not _was_paused_before_learn
	var tier_headers := {
		1: {"key": "learn_tier_1", "fallback": "TIER 1 — STARTER STACK", "color": AnimeUITheme.MINT},
		2: {"key": "learn_tier_2", "fallback": "TIER 2 — PRO STACK", "color": AnimeUITheme.SKY},
		3: {"key": "learn_tier_3", "fallback": "TIER 3 — ELITE STACK", "color": Color("#FFE066")},
	}
	var last_tier := 0
	for course in GameState.get_sorted_programming_courses():
		var cid: String = course["id"]
		var c_tier: int = int(course.get("tier", 1))
		var tier_unlocked: bool = GameState.is_course_tier_unlocked(c_tier)
		if c_tier != last_tier:
			last_tier = c_tier
			var th: Dictionary = tier_headers.get(c_tier, tier_headers[1])
			var hdr_row := HBoxContainer.new()
			hdr_row.add_theme_constant_override("separation", 10)
			var t_lbl := Label.new()
			t_lbl.text = StoryData.tr_ui(th["key"], th["fallback"])
			t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			t_lbl.add_theme_font_size_override("font_size", 13)
			t_lbl.add_theme_color_override("font_color", th["color"] if tier_unlocked else Color("#8F7CAE"))
			hdr_row.add_child(t_lbl)
			var gate_lbl := Label.new()
			gate_lbl.add_theme_font_size_override("font_size", 11)
			if tier_unlocked:
				gate_lbl.text = StoryData.tr_ui("learn_tier_open", "UNLOCKED")
				gate_lbl.add_theme_color_override("font_color", AnimeUITheme.MINT)
			else:
				var have := GameState.get_learned_count_in_tier(c_tier - 1)
				gate_lbl.text = StoryData.tr_ui("learn_tier_locked", "LOCKED — Learn %d Tier %d courses first (%d/%d)") % [
					GameState.COURSE_TIER_REQ_COUNT, c_tier - 1, have, GameState.COURSE_TIER_REQ_COUNT
				]
				gate_lbl.add_theme_color_override("font_color", Color("#FF85B8"))
			hdr_row.add_child(gate_lbl)
			learn_list.add_child(hdr_row)

		var accent := Color(course["accent"])
		var is_learned := GameState.is_language_learned(cid)
		var cost := GameState.get_course_cost(cid)
		var energy_cost := int(course["energy_cost"])
		var time_cost := int(course["time_cost"])

		var card := PanelContainer.new()
		var bg := Color("#1F3834", 0.96) if is_learned else (Color("#2E204A", 0.96) if tier_unlocked else Color("#1D162E", 0.85))
		var border := AnimeUITheme.MINT if is_learned else (accent if tier_unlocked else Color("#4C3F68"))
		card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(bg, border, 14, 2, 4))

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 16)
		margin.add_theme_constant_override("margin_top", 12)
		margin.add_theme_constant_override("margin_right", 16)
		margin.add_theme_constant_override("margin_bottom", 12)
		card.add_child(margin)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		margin.add_child(row)

		# File extension pill badge
		var pill := PanelContainer.new()
		pill.custom_minimum_size = Vector2(64, 38)
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var pill_sb := StyleBoxFlat.new()
		pill_sb.bg_color = Color(accent, 0.20)
		pill_sb.border_color = accent
		pill_sb.set_border_width_all(2)
		pill_sb.set_corner_radius_all(10)
		pill_sb.content_margin_left = 8
		pill_sb.content_margin_right = 8
		pill.add_theme_stylebox_override("panel", pill_sb)
		var ext_lbl := Label.new()
		ext_lbl.text = course["ext"]
		ext_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ext_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ext_lbl.add_theme_font_size_override("font_size", 13)
		ext_lbl.add_theme_color_override("font_color", accent.lightened(0.25))
		pill.add_child(ext_lbl)
		row.add_child(pill)

		# Course info
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info.add_theme_constant_override("separation", 2)
		var name_lbl := Label.new()
		name_lbl.text = course["name"]
		name_lbl.add_theme_font_size_override("font_size", 15)
		name_lbl.add_theme_color_override("font_color", AnimeUITheme.MINT if is_learned else AnimeUITheme.CREAM_TEXT)
		info.add_child(name_lbl)
		var tag_lbl := Label.new()
		var base_tag: String = course["tag_id"] if StoryData.current_lang == "id" else course["tag_en"]
		var pay_range: Vector2i = GameState.get_course_gig_payout_range(cid)
		var pay_hint := StoryData.localize_currency_in_text(
			StoryData.tr_ui("learn_unlock_gigs", "Gigs: $%d–$%d") % [pay_range.x, pay_range.y]
		)
		tag_lbl.text = "%s • %s" % [base_tag, pay_hint]
		tag_lbl.add_theme_font_size_override("font_size", 12)
		tag_lbl.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
		info.add_child(tag_lbl)

		if is_learned:
			var m_prog: Dictionary = GameState.get_language_mastery_progress(cid)
			var m_lv: int = int(m_prog["level"])
			var pay_pct: int = (m_lv - 1) * 5
			var bug_pct: int = (m_lv - 1) * 10
			var c_skill: Dictionary = GameState.get_language_combat_skill(cid)
			var m_lbl := Label.new()
			if m_lv >= GameState.MAX_LANGUAGE_MASTERY:
				m_lbl.text = StoryData.tr_ui("learn_mastery_max", "Mastery MAX (Lv.5) • +%d%% Pay • -%d%% Bugs • Skill: %s") % [pay_pct, bug_pct, c_skill["name"]]
			else:
				m_lbl.text = StoryData.tr_ui("learn_mastery_label", "Mastery Lv.%d/5 • +%d%% Pay • -%d%% Bugs • Skill: %s") % [m_lv, pay_pct, bug_pct, c_skill["name"]]
			m_lbl.add_theme_font_size_override("font_size", 11)
			m_lbl.add_theme_color_override("font_color", Color("#FFE082") if m_lv >= GameState.MAX_LANGUAGE_MASTERY else accent.lightened(0.22))
			info.add_child(m_lbl)

			var m_bar := ProgressBar.new()
			m_bar.custom_minimum_size = Vector2(0, 8)
			m_bar.max_value = 100.0
			m_bar.value = float(m_prog["ratio"]) * 100.0
			m_bar.show_percentage = false
			var bar_fill := StyleBoxFlat.new()
			bar_fill.bg_color = Color("#FFE066") if m_lv >= GameState.MAX_LANGUAGE_MASTERY else accent
			bar_fill.set_corner_radius_all(4)
			m_bar.add_theme_stylebox_override("fill", bar_fill)
			info.add_child(m_bar)

		row.add_child(info)

		# Right action: LEARNED badge or Learn button
		if is_learned:
			var done_pill := PanelContainer.new()
			done_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var done_sb := StyleBoxFlat.new()
			done_sb.bg_color = Color("#1B4D3E", 0.95)
			done_sb.border_color = AnimeUITheme.MINT
			done_sb.set_border_width_all(2)
			done_sb.set_corner_radius_all(10)
			done_sb.content_margin_left = 14
			done_sb.content_margin_right = 14
			done_sb.content_margin_top = 8
			done_sb.content_margin_bottom = 8
			done_pill.add_theme_stylebox_override("panel", done_sb)
			var done_lbl := Label.new()
			done_lbl.text = StoryData.tr_ui("learn_badge_done", "LEARNED")
			done_lbl.add_theme_font_size_override("font_size", 13)
			done_lbl.add_theme_color_override("font_color", AnimeUITheme.MINT)
			done_pill.add_child(done_lbl)
			row.add_child(done_pill)
		else:
			var take_btn := Button.new()
			take_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			if not tier_unlocked:
				AnimeUITheme.style_pastel_button(take_btn, Color("#3D2E59"), Color("#2A1F40"))
				take_btn.text = StoryData.tr_ui("learn_btn_locked_tier", "Locked (Tier %d)") % c_tier
				take_btn.tooltip_text = GameState.get_course_lock_reason(cid)
				take_btn.disabled = true
			else:
				AnimeUITheme.style_pastel_button(take_btn, accent, accent.darkened(0.28))
				var btn_txt := StoryData.localize_currency_in_text(
					StoryData.tr_ui("learn_btn_take", "Learn (-$%d, -%d {icon:stat_energy}, %dm)") % [cost, energy_cost, time_cost]
				)
				AnimeUITheme.set_button_icon_text(take_btn, btn_txt, 14)
				take_btn.disabled = not GameState.can_learn_language(cid, allow_while_modal)
				take_btn.pressed.connect(func() -> void: _on_learn_course_pressed(cid))
			row.add_child(take_btn)

		learn_list.add_child(card)


func _refresh_skills_button() -> void:
	if GameState.skill_points > 0:
		var sp_txt := StoryData.tr_ui("skills_btn_sp", "Skills (%d SP!)") % GameState.skill_points
		skills_btn.text = "Lv.%d • %s" % [GameState.dev_level, sp_txt]
		AnimeUITheme.style_pastel_button(skills_btn, Color("#FFE066"), Color("#C4941A"))
	else:
		var base_txt := StoryData.tr_ui("skills_btn", "Skills")
		skills_btn.text = "Lv.%d • %s" % [GameState.dev_level, base_txt]
		AnimeUITheme.style_pastel_button(skills_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	skills_btn.tooltip_text = "%s — %s (XP %d/%d)" % [
		StoryData.tr_ui("skills_btn_tooltip", "Open Developer Skill Tree"),
		GameState.get_career_rank_title(),
		GameState.dev_xp,
		GameState.get_xp_for_next_level()
	]


func _refresh_skills_ui() -> void:
	skills_modal_title.text = StoryData.tr_ui("skills_modal_title", "DEVELOPER SKILL TREE")
	skills_modal_subtitle.text = StoryData.tr_ui("skills_modal_subtitle", "Lv.%d %s • XP %d/%d • Available SP: %d • Bosses Slain: %d") % [
		GameState.dev_level,
		GameState.get_career_rank_title(),
		GameState.dev_xp,
		GameState.get_xp_for_next_level(),
		GameState.skill_points,
		GameState.bosses_defeated
	]
	skills_close_btn.text = StoryData.tr_ui("quest_modal_close", "Close")

	for child in skills_columns.get_children():
		child.queue_free()

	var branches := [
		{"id": "engineer", "title_key": "skills_branch_engineer", "fallback": "10x ENGINEER", "color": AnimeUITheme.MINT, "skills": ["clean_syntax", "rubber_duck_lint", "flow_overdrive", "jit_compiler", "architect_zen"]},
		{"id": "negotiator", "title_key": "skills_branch_negotiator", "fallback": "SMOOTH NEGOTIATOR", "color": AnimeUITheme.SKY, "skills": ["rate_haggle", "scope_freeze", "retainer_magnet", "vip_network", "executive_partner"]},
		{"id": "outlaw", "title_key": "skills_branch_outlaw", "fallback": "SHADOW OUTLAW", "color": Color("#FF4D6D"), "skills": ["vpn_ghost", "zero_day_exploit", "root_access", "proxy_swarm", "cyber_singularity"]},
	]

	for br in branches:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 10)
		skills_columns.add_child(col)

		var br_col: Color = br["color"]
		var hdr := Label.new()
		hdr.text = StoryData.tr_ui(br["title_key"], br["fallback"])
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.add_theme_font_size_override("font_size", 14)
		hdr.add_theme_color_override("font_color", br_col.lightened(0.2))
		col.add_child(hdr)

		for sid in br["skills"]:
			var sk: Dictionary = GameState.SKILL_TREE[sid]
			var is_unlocked := GameState.has_skill(sid)
			var can_unlock := GameState.can_unlock_skill(sid)
			var req_id: String = str(sk.get("req", ""))
			var req_met := (req_id == "" or GameState.has_skill(req_id))

			var card := PanelContainer.new()
			var bg := Color("#1F3834", 0.96) if is_unlocked else (Color("#332352", 0.96) if can_unlock else Color("#24193A", 0.90))
			var border := AnimeUITheme.MINT if is_unlocked else (br_col if can_unlock else Color("#534373"))
			card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(bg, border, 12, 2, 4))
			col.add_child(card)

			var m := MarginContainer.new()
			m.add_theme_constant_override("margin_left", 12)
			m.add_theme_constant_override("margin_top", 10)
			m.add_theme_constant_override("margin_right", 12)
			m.add_theme_constant_override("margin_bottom", 10)
			card.add_child(m)

			var v := VBoxContainer.new()
			v.add_theme_constant_override("separation", 6)
			m.add_child(v)

			var title_lbl := Label.new()
			var sk_name: String = sk["name_id"] if StoryData.current_lang == "id" else sk["name_en"]
			var badge := " [ACTIVE]" if bool(sk.get("active", false)) else " [PASSIVE]"
			title_lbl.text = "T%d • %s%s" % [int(sk["tier"]), sk_name, badge]
			title_lbl.add_theme_font_size_override("font_size", 13)
			title_lbl.add_theme_color_override("font_color", AnimeUITheme.MINT if is_unlocked else AnimeUITheme.CREAM_TEXT)
			title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(title_lbl)

			var desc_lbl := Label.new()
			desc_lbl.text = sk["desc_id"] if StoryData.current_lang == "id" else sk["desc_en"]
			desc_lbl.add_theme_font_size_override("font_size", 11)
			desc_lbl.add_theme_color_override("font_color", AnimeUITheme.MUTED_TEXT)
			desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(desc_lbl)

			var btn := Button.new()
			if is_unlocked:
				btn.text = StoryData.tr_ui("skills_unlocked", "UNLOCKED")
				btn.disabled = true
				AnimeUITheme.style_pastel_button(btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
			elif not req_met:
				btn.text = StoryData.tr_ui("skills_locked_req", "Requires Tier %d") % (int(sk["tier"]) - 1)
				btn.disabled = true
				AnimeUITheme.style_pastel_button(btn, Color("#3D2E59"), Color("#2A1F40"))
			elif GameState.skill_points <= 0:
				btn.text = StoryData.tr_ui("skills_need_sp", "Need 1 SP")
				btn.disabled = true
				AnimeUITheme.style_pastel_button(btn, Color("#3D2E59"), Color("#2A1F40"))
			else:
				btn.text = StoryData.tr_ui("skills_unlock_btn", "Unlock (1 SP)")
				AnimeUITheme.style_pastel_button(btn, br_col, br_col.darkened(0.28))
				btn.pressed.connect(func() -> void: _on_unlock_skill_pressed(sid))
			v.add_child(btn)


func _on_day_ended(day_num: int) -> void:
	GameState.is_paused = true
	var rent_gap := maxi(0, GameState.get_effective_rent_due() - GameState.cash)

	ledger_title.text = StoryData.tr_ui("ledger_title", "DAY %d RECEIPT & LEDGER") % day_num
	ledger_body.clear()

	if GameState.last_monologue != "":
		ledger_body.append_text("%s\n\n" % StoryData.localize_currency_in_text(GameState.last_monologue))
	
	var financials_lbl = StoryData.get_story("story_ui_labels", "lbl_financials")
	ledger_body.append_text(financials_lbl.get("text", "[b]FINANCIALS[/b]\n"))
	ledger_body.append_text(StoryData.localize_currency_in_text(StoryData.tr_ui("ledger_earned", "Earned Today: [color=#50fa7b]+$%d[/color]\n") % GameState.daily_income_earned))
	ledger_body.append_text(StoryData.localize_currency_in_text(StoryData.tr_ui("ledger_spent", "Spent Today:  [color=#ff5555]-$%d[/color]\n") % GameState.daily_expenses_spent))
	ledger_body.append_text(StoryData.localize_currency_in_text(StoryData.tr_ui("ledger_cash", "Current Cash: $%d (Still needed for Rent: $%d)\n\n") % [GameState.cash, rent_gap]))

	var condition_lbl = StoryData.get_story("story_ui_labels", "lbl_condition")
	ledger_body.append_text(condition_lbl.get("text", "[b]CONDITION AT SLEEP[/b]\n"))
	AnimeUITheme.append_rich_with_icons(ledger_body, (StoryData.tr_ui("hud_stats") % [
		int(GameState.energy), int(GameState.hunger), int(GameState.hygiene), int(GameState.sanity)
	]) + "\n", 15, true)
	AnimeUITheme.append_rich_with_icons(ledger_body, StoryData.tr_ui("hud_bonds") % [
		GameState.partner_bond, GameState.client_trust, GameState.mom_bond
	], 15, true)
	AnimeUITheme.append_rich_with_icons(ledger_body, " | {icon:bond_raka} %d" % GameState.friend_bond, 15, true)
	if GameState.hacker_unlocked:
		AnimeUITheme.append_rich_with_icons(ledger_body, " | {icon:bond_hacker} %d" % GameState.hacker_bond, 15, true)
	ledger_body.append_text("\n\n")
	ledger_body.append_text(StoryData.tr_ui("ledger_social_links", "[b]SOCIAL LINKS[/b]\n"))
	var sl_parts: Array[String] = []
	for cid in GameState.get_available_confidants():
		var st := StoryData.get_story("story_hangouts", cid)
		var r := GameState.get_confidant_rank(cid)
		var tier := GameState.get_confidant_rank_tier(cid)
		var tag := "[color=#ffe066]MAX[/color]" if tier == "MAX" else ("[color=#ff5c77]LOW[/color]" if tier == "LOW" else "Lv.%d" % r)
		sl_parts.append("%s: %s" % [str(st.get("name", cid.capitalize())), tag])
	ledger_body.append_text(" | ".join(PackedStringArray(sl_parts)))
	if GameState.mom_quest_status == "active":
		ledger_body.append_text("\n\n[color=#ff85b8][b]%s[/b][/color]" % StoryData.localize_currency_in_text(StoryData.tr_ui("quest_desc") % GameState.MOM_QUEST_AMOUNT))
	elif GameState.mom_quest_status == "completed":
		ledger_body.append_text("\n\n[color=#66e6b8][b]%s[/b][/color]" % StoryData.tr_ui("quest_done_title"))
	elif GameState.mom_quest_status == "failed":
		ledger_body.append_text("\n\n[color=#ff5555][b]%s[/b][/color]" % StoryData.tr_ui("quest_fail_title"))

	if GameState.weekly_rent_ready:
		next_day_btn.text = StoryData.localize_currency_in_text(
			StoryData.tr_ui("ledger_week_next", "Pay $%d Rent -> Start Week %d!") % [GameState.get_effective_rent_due(), GameState.current_week + 1]
		)
		retire_ending_btn.visible = true
		retire_ending_btn.text = StoryData.tr_ui("ledger_retire_ending", "Retire & View Ending")
	else:
		next_day_btn.text = StoryData.tr_ui("ledger_final") if day_num >= GameState.MAX_DAYS else StoryData.tr_ui("ledger_next_day") % (day_num + 1)
		retire_ending_btn.visible = false
	if GameState.is_vn_active:
		_pending_day_ledger = true
		day_ledger.visible = false
	else:
		day_ledger.visible = true
	_refresh_hud()


func _on_game_finished(ending_id: String) -> void:
	_ending_reached = ending_id


func _on_next_day_pressed() -> void:
	day_ledger.visible = false
	if GameState.weekly_rent_ready:
		SoundManager.play_sfx("cash")
		GameState.start_next_week()
		_refresh_hud()
		return
	if _ending_reached != "":
		_show_ending_screen(_ending_reached)
		return

	GameState.is_paused = false
	_refresh_hud()


func _on_retire_ending_pressed() -> void:
	SoundManager.play_sfx("ui_click")
	day_ledger.visible = false
	GameState.retire_and_evaluate_ending()
	if _ending_reached != "":
		_show_ending_screen(_ending_reached)


func _show_ending_screen(ending_id: String) -> void:
	if _is_transitioning_out:
		return
	_is_transitioning_out = true
	GameState.is_paused = true
	var ending_data: Dictionary = StoryData.get_story("story_endings", ending_id)
	var scene_path: String = ending_data.get("scene_path", "")
	if scene_path != "":
		shutdown_fx.transition_finished.connect(
			func() -> void:
				if is_inside_tree():
					get_tree().call_deferred("change_scene_to_file", scene_path),
			CONNECT_ONE_SHOT
		)
		shutdown_fx.play_smooth_fade(0.45)
		return
	_is_transitioning_out = false
	day_ledger.visible = true
