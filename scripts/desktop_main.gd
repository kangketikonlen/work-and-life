extends Control

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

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
@onready var lang_btn: Button = $MainLayout/TopHUD/HUDRow/LangBtn
@onready var mute_btn: Button = $MainLayout/TopHUD/HUDRow/MuteBtn

@onready var eat_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/EatBtn
@onready var coffee_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/CoffeeBtn
@onready var laundry_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/LaundryBtn
@onready var partner_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/PartnerBtn
@onready var sleep_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/SleepBtn
@onready var gig_board_sep: HSeparator = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/GigBoardSep
@onready var gig_board_title: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/GigBoardTitle
@onready var find_gig_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/FindGigBtn
@onready var dark_gig_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/DarkGigBtn
@onready var quest_scroll: ScrollContainer = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll
@onready var side_quest_card: PanelContainer = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/SideQuestCard
@onready var quest_title: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/SideQuestCard/QuestMargin/QuestVBox/QuestTitle
@onready var quest_desc: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/SideQuestCard/QuestMargin/QuestVBox/QuestDesc
@onready var send_mom_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/SideQuestCard/QuestMargin/QuestVBox/SendMomBtn
@onready var partner_quest_card: PanelContainer = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/PartnerQuestCard
@onready var cat_title: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/PartnerQuestCard/CatMargin/CatVBox/CatTitle
@onready var cat_desc: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/PartnerQuestCard/CatMargin/CatVBox/CatDesc
@onready var send_cat_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/PartnerQuestCard/CatMargin/CatVBox/SendCatBtn
@onready var vip_quest_card: PanelContainer = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/VipQuestCard
@onready var vip_title: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/VipQuestCard/VipMargin/VipVBox/VipTitle
@onready var vip_desc: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/VipQuestCard/VipMargin/VipVBox/VipDesc
@onready var landlord_quest_card: PanelContainer = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/LandlordQuestCard
@onready var landlord_title: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/LandlordTitle
@onready var landlord_desc: Label = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/LandlordDesc
@onready var fix_shop_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/FixShopBtn
@onready var pay_landlord_btn: Button = $MainLayout/WorkspaceSplit/LifeDock/DockVBox/QuestScroll/QuestList/LandlordQuestCard/LandlordMargin/LandlordVBox/PayLandlordBtn
@onready var hint_label: Label = $MainLayout/BottomBar/HintLabel

@onready var day_ledger: PanelContainer = $DayLedger
@onready var ledger_title: Label = $DayLedger/LedgerMargin/LedgerVBox/LedgerTitle
@onready var ledger_body: RichTextLabel = $DayLedger/LedgerMargin/LedgerVBox/LedgerBody
@onready var next_day_btn: Button = $DayLedger/LedgerMargin/LedgerVBox/NextDayBtn
@onready var intro_overlay: PanelContainer = $IntroOverlay
@onready var intro_continue_btn: Button = $IntroOverlay/CenterMargin/VBox/ContinueBtn
@onready var chat_popup: Control = $ChatPopup
@onready var shutdown_fx = $MonitorShutdownFX

var _ending_reached: String = ""
var _pending_day_ledger: bool = false
var _is_transitioning_out: bool = false


func _ready() -> void:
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
	sleep_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("sleep")
	)
	find_gig_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.search_new_gig()
	)
	dark_gig_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.search_dark_gig()
	)
	send_mom_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("cash")
		GameState.perform_action("send_mom_money")
	)
	send_cat_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("cash")
		GameState.perform_action("send_partner_cat_money")
	)
	fix_shop_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("ui_click")
		GameState.perform_action("fix_landlord_shop")
	)
	pay_landlord_btn.pressed.connect(func() -> void:
		SoundManager.play_sfx("cash")
		GameState.perform_action("pay_landlord_deal")
	)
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
	lang_btn.pressed.connect(_on_lang_toggled)
	mute_btn.pressed.connect(_on_mute_toggled)
	next_day_btn.pressed.connect(_on_next_day_pressed)

	GameState.stats_changed.connect(_refresh_hud)
	GameState.time_ticked.connect(func(_d: int, _h: int, _m: int) -> void: _refresh_hud())
	GameState.day_ended.connect(_on_day_ended)
	GameState.vn_monologue_finished.connect(_on_vn_monologue_finished)
	GameState.game_over_triggered.connect(_on_game_over_triggered)
	GameState.game_finished.connect(_on_game_finished)
	StoryData.language_changed.connect(func(_l: String) -> void: _refresh_hud())

	SoundManager.play_bgm("gameplay", 0.7)
	_refresh_hud()


func _on_lang_toggled() -> void:
	SoundManager.play_sfx("ui_click")
	StoryData.toggle_language()


func _on_mute_toggled() -> void:
	var muted := SoundManager.toggle_mute()
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if muted else "sound_on")
	if not muted:
		SoundManager.play_sfx("ui_click")


func _on_game_over_triggered(reason_id: String) -> void:
	if not is_inside_tree() or _is_transitioning_out:
		return
	_is_transitioning_out = true
	chat_popup.visible = false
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
	hud_style.content_margin_left = 14
	hud_style.content_margin_right = 14
	hud_style.content_margin_top = 8
	hud_style.content_margin_bottom = 8
	top_hud.add_theme_stylebox_override("panel", hud_style)

	var dock_style := AnimeUITheme.make_panel_style(Color("#202847", 0.94), AnimeUITheme.LAVENDER, 18, 2, 10)
	dock_style.content_margin_left = 12
	dock_style.content_margin_right = 12
	dock_style.content_margin_top = 12
	dock_style.content_margin_bottom = 12
	life_dock.add_theme_stylebox_override("panel", dock_style)

	var shop_style := AnimeUITheme.make_panel_style(Color("#202847", 0.94), AnimeUITheme.PEACH, 18, 2, 10)
	shop_style.content_margin_left = 10
	shop_style.content_margin_right = 10
	shop_style.content_margin_top = 10
	shop_style.content_margin_bottom = 10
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
	for badge in [energy_badge, hunger_badge, hygiene_badge, sanity_badge, partner_badge, client_badge, mom_badge]:
		badge.mouse_default_cursor_shape = Control.CURSOR_HELP

	AnimeUITheme.style_pastel_button(eat_btn, AnimeUITheme.PEACH, AnimeUITheme.PEACH_DEEP)
	eat_btn.icon = AnimeUITheme.get_icon("eat")
	AnimeUITheme.style_pastel_button(coffee_btn, Color("#FFD996"), Color("#C48F47"))
	coffee_btn.icon = AnimeUITheme.get_icon("coffee")
	AnimeUITheme.style_pastel_button(laundry_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	laundry_btn.icon = AnimeUITheme.get_icon("laundry")
	AnimeUITheme.style_pastel_button(partner_btn, AnimeUITheme.SAKURA, AnimeUITheme.SAKURA_DEEP)
	partner_btn.icon = AnimeUITheme.get_icon("partner")
	AnimeUITheme.style_pastel_button(sleep_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	sleep_btn.icon = AnimeUITheme.get_icon("sleep")

	gig_board_title.add_theme_color_override("font_color", Color("#C9F0FF"))
	AnimeUITheme.style_pastel_button(find_gig_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	find_gig_btn.icon = AnimeUITheme.get_icon("search")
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
	AnimeUITheme.style_pastel_button(lang_btn, AnimeUITheme.SKY, AnimeUITheme.SKY_DEEP)
	AnimeUITheme.style_pastel_button(mute_btn, AnimeUITheme.LAVENDER, AnimeUITheme.LAVENDER_DEEP)
	mute_btn.icon = AnimeUITheme.get_icon("sound_off" if SoundManager.is_muted else "sound_on")


func _on_vn_monologue_finished() -> void:
	if _pending_day_ledger:
		_pending_day_ledger = false
		GameState.is_paused = true
		day_ledger.visible = true
		_refresh_hud()


func _refresh_hud() -> void:
	lang_btn.text = StoryData.current_lang.to_upper()
	dock_title.text = StoryData.tr_ui("dock_title", "LIFE & CHORES")
	shop_title.text = StoryData.tr_ui("shop_title", "SHOP & SUBS")
	gig_board_title.text = StoryData.tr_ui("gig_board_title", "GIG BOARD")
	find_gig_btn.text = StoryData.tr_ui("btn_find_gig", "Search New Gig (30m)")
	dark_gig_btn.text = StoryData.tr_ui("btn_dark_gig", "Darknet Gig (20m)")
	intro_continue_btn.text = StoryData.tr_ui("intro_continue", "Continue ->")

	clock_label.text = StoryData.tr_ui("hud_day", "Day %d/%d | %02d:%02d") % [
		GameState.current_day,
		GameState.MAX_DAYS,
		GameState.hour,
		GameState.minute
	]
	cash_label.text = StoryData.localize_currency_in_text(
		StoryData.tr_ui("hud_cash", "Cash: $%d / Rent: $%d") % [GameState.cash, GameState.get_effective_rent_due()]
	)
	_update_hud_badge(energy_badge, energy_val, int(GameState.energy), Color("#FFE680"), StoryData.tr_ui("tip_energy", "Energy: %d/100"))
	_update_hud_badge(hunger_badge, hunger_val, int(GameState.hunger), Color("#FFC28A"), StoryData.tr_ui("tip_hunger", "Hunger: %d/100"))
	_update_hud_badge(hygiene_badge, hygiene_val, int(GameState.hygiene), Color("#8CE0FF"), StoryData.tr_ui("tip_hygiene", "Hygiene: %d/100"))
	_update_hud_badge(sanity_badge, sanity_val, int(GameState.sanity), Color("#D2B5FF"), StoryData.tr_ui("tip_sanity", "Sanity: %d/100"))
	_update_hud_badge(partner_badge, partner_val, GameState.partner_bond, Color("#FF99C4"), StoryData.tr_ui("tip_partner", "Partner Bond: %d/100"))
	_update_hud_badge(client_badge, client_val, GameState.client_trust, Color("#7EF0C7"), StoryData.tr_ui("tip_client", "Client Trust: %d/100"))
	_update_hud_badge(mom_badge, mom_val, GameState.mom_bond, Color("#FFE09E"), StoryData.tr_ui("tip_mom", "Mom Bond: %d/100"))

	var meal_cost := GameState.get_meal_cost()
	eat_btn.text = StoryData.localize_currency_in_text(StoryData.tr_ui("btn_eat", "Eat Meal (-$%d, +40 Hng)") % meal_cost)
	eat_btn.disabled = not GameState.is_action_allowed("eat") or GameState.cash < meal_cost
	coffee_btn.text = StoryData.localize_currency_in_text(StoryData.tr_ui("btn_coffee", "Drink Coffee (-$%d, +25 Nrg)") % GameState.COFFEE_COST)
	coffee_btn.disabled = not GameState.is_action_allowed("drink_coffee") or GameState.cash < GameState.COFFEE_COST
	laundry_btn.text = StoryData.localize_currency_in_text(StoryData.tr_ui("btn_laundry", "Do Laundry (-$20, +45 Hyg)"))
	laundry_btn.disabled = not GameState.is_action_allowed("laundry") or GameState.cash < 20
	partner_btn.text = StoryData.tr_ui("btn_partner", "Text Partner (+12 Bond, +14 San)")
	partner_btn.disabled = not GameState.is_action_allowed("text_partner")
	sleep_btn.text = StoryData.tr_ui("btn_sleep", "Sleep Until 08:00 (End Day)")
	sleep_btn.disabled = not GameState.is_action_allowed("sleep")
	_refresh_shop_ui()

	var show_gig_board := not GameState.is_day1_tutorial_active()
	gig_board_sep.visible = show_gig_board
	gig_board_title.visible = show_gig_board
	find_gig_btn.visible = show_gig_board
	dark_gig_btn.visible = show_gig_board
	var can_search_gig := show_gig_board and GameState.active_gig_deployed and not GameState.is_paused and GameState.tutorial_step >= 3
	find_gig_btn.disabled = not can_search_gig
	dark_gig_btn.disabled = not can_search_gig

	if not _is_transitioning_out and GameState.game_over_reason == "" and GameState.pending_ending == "":
		var desired_bgm := "darknet" if (GameState.active_gig_is_dark and not GameState.active_gig_deployed) else "gameplay"
		if SoundManager.current_bgm_id != desired_bgm:
			SoundManager.play_bgm(desired_bgm, 0.7)

	_refresh_side_quest_ui()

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


func _update_hud_badge(badge: HBoxContainer, val_lbl: Label, amount: int, normal_col: Color, tip_fmt: String) -> void:
	val_lbl.text = str(amount)
	var warn := amount < 30
	val_lbl.add_theme_color_override("font_color", Color("#FF5C77") if warn else normal_col)
	badge.tooltip_text = tip_fmt % amount


func _refresh_shop_ui() -> void:
	if GameState.cpu_ram_level >= GameState.MAX_CPU_RAM_LEVEL:
		cpu_ram_btn.text = StoryData.tr_ui("shop_cpu_max", "CPU & RAM [MAX Lv.%d]") % GameState.MAX_CPU_RAM_LEVEL
	else:
		cpu_ram_btn.text = StoryData.localize_currency_in_text(StoryData.tr_ui("shop_cpu_next", "CPU & RAM Lv.%d ($%d)") % [GameState.cpu_ram_level + 1, GameState.get_next_cpu_ram_cost()])
	cpu_ram_btn.disabled = not GameState.can_buy_shop_item("cpu_ram")

	netplik_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("shop_netplik_on") if GameState.has_netplik_sub else StoryData.tr_ui("shop_netplik_buy")) % GameState.NETPLIK_DAILY_COST)
	netplik_btn.disabled = not GameState.can_buy_shop_item("netplik")

	gotek_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("shop_gotek_on") if GameState.has_gotek_sub else StoryData.tr_ui("shop_gotek_buy")) % GameState.GOTEK_DAILY_COST)
	gotek_btn.disabled = not GameState.can_buy_shop_item("gotek")

	ai_sub_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("shop_ai_on") if GameState.has_ai_sub else StoryData.tr_ui("shop_ai_buy")) % GameState.AI_SUB_DAILY_COST)
	ai_sub_btn.disabled = not GameState.can_buy_shop_item("ai_sub")


func _refresh_side_quest_ui() -> void:
	match GameState.mom_quest_status:
		"none":
			side_quest_card.visible = false
		"active":
			side_quest_card.visible = true
			side_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3D234A", 0.96), AnimeUITheme.PEACH, 12, 2, 0))
			quest_title.add_theme_color_override("font_color", Color("#FFE0B8"))
			var days_left := GameState.MOM_QUEST_DEADLINE_DAY - GameState.current_day
			if days_left <= 0:
				quest_title.text = StoryData.tr_ui("quest_due_tonight")
			else:
				quest_title.text = StoryData.tr_ui("quest_due_days") % [GameState.MOM_QUEST_DEADLINE_DAY, days_left]
			quest_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("quest_desc") % GameState.MOM_QUEST_AMOUNT)
			send_mom_btn.visible = true
			send_mom_btn.disabled = not GameState.is_action_allowed("send_mom_money")
			send_mom_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("quest_send") if GameState.cash >= GameState.MOM_QUEST_AMOUNT else StoryData.tr_ui("quest_need")) % GameState.MOM_QUEST_AMOUNT)
		"completed":
			side_quest_card.visible = true
			side_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 12, 2, 0))
			quest_title.text = StoryData.tr_ui("quest_done_title")
			quest_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			quest_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("quest_done_desc") % GameState.MOM_QUEST_AMOUNT)
			send_mom_btn.visible = false
		"failed":
			side_quest_card.visible = true
			side_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 12, 2, 0))
			quest_title.text = StoryData.tr_ui("quest_fail_title")
			quest_title.add_theme_color_override("font_color", Color("#FF8888"))
			quest_desc.text = StoryData.tr_ui("quest_fail_desc") % GameState.MOM_QUEST_DEADLINE_DAY
			send_mom_btn.visible = false

	match GameState.partner_cat_quest_status:
		"none":
			partner_quest_card.visible = false
		"active":
			partner_quest_card.visible = true
			partner_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3D2042", 0.96), AnimeUITheme.SAKURA, 12, 2, 0))
			cat_title.add_theme_color_override("font_color", Color("#FFD1E8"))
			var cat_days_left := GameState.PARTNER_CAT_DEADLINE_DAY - GameState.current_day
			if cat_days_left <= 0:
				cat_title.text = StoryData.tr_ui("cat_quest_due_tonight")
			else:
				cat_title.text = StoryData.tr_ui("cat_quest_due_days") % [GameState.PARTNER_CAT_DEADLINE_DAY, cat_days_left]
			cat_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("cat_quest_desc") % GameState.PARTNER_CAT_AMOUNT)
			send_cat_btn.visible = true
			send_cat_btn.disabled = not GameState.is_action_allowed("send_partner_cat_money")
			send_cat_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("cat_quest_send") if GameState.cash >= GameState.PARTNER_CAT_AMOUNT else StoryData.tr_ui("cat_quest_need")) % GameState.PARTNER_CAT_AMOUNT)
		"completed":
			partner_quest_card.visible = true
			partner_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 12, 2, 0))
			cat_title.text = StoryData.tr_ui("cat_quest_done_title")
			cat_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			cat_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("cat_quest_done_desc") % GameState.PARTNER_CAT_AMOUNT)
			send_cat_btn.visible = false
		"failed":
			partner_quest_card.visible = true
			partner_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 12, 2, 0))
			cat_title.text = StoryData.tr_ui("cat_quest_fail_title")
			cat_title.add_theme_color_override("font_color", Color("#FF8888"))
			cat_desc.text = StoryData.tr_ui("cat_quest_fail_desc") % GameState.PARTNER_CAT_DEADLINE_DAY
			send_cat_btn.visible = false

	match GameState.vip_bounty_quest_status:
		"none":
			vip_quest_card.visible = false
		"active":
			vip_quest_card.visible = true
			vip_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1A2D4A", 0.96), AnimeUITheme.SKY, 12, 2, 0))
			vip_title.add_theme_color_override("font_color", Color("#BCEBFF"))
			var vip_days := GameState.VIP_BOUNTY_DEADLINE_DAY - GameState.current_day
			if vip_days <= 0:
				vip_title.text = StoryData.tr_ui("vip_quest_due_tonight")
			else:
				vip_title.text = StoryData.tr_ui("vip_quest_due_days") % [GameState.VIP_BOUNTY_DEADLINE_DAY, vip_days]
			vip_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("vip_quest_desc") % [GameState.VIP_BOUNTY_REWARD, GameState.vip_clean_gigs_progress, GameState.VIP_BOUNTY_TARGET])
		"completed":
			vip_quest_card.visible = true
			vip_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 12, 2, 0))
			vip_title.text = StoryData.tr_ui("vip_quest_done_title")
			vip_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			vip_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("vip_quest_done_desc") % GameState.VIP_BOUNTY_REWARD)
		"failed":
			vip_quest_card.visible = true
			vip_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 12, 2, 0))
			vip_title.text = StoryData.tr_ui("vip_quest_fail_title")
			vip_title.add_theme_color_override("font_color", Color("#FF8888"))
			vip_desc.text = StoryData.tr_ui("vip_quest_fail_desc") % [GameState.VIP_BOUNTY_DEADLINE_DAY, GameState.vip_clean_gigs_progress]

	match GameState.landlord_quest_status:
		"none":
			landlord_quest_card.visible = false
		"active":
			landlord_quest_card.visible = true
			landlord_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3A2C1D", 0.96), AnimeUITheme.PEACH, 12, 2, 0))
			landlord_title.add_theme_color_override("font_color", Color("#FFE5A8"))
			var l_days := GameState.LANDLORD_DEAL_DEADLINE_DAY - GameState.current_day
			if l_days <= 0:
				landlord_title.text = StoryData.tr_ui("landlord_quest_due_tonight")
			else:
				landlord_title.text = StoryData.tr_ui("landlord_quest_due_days") % [GameState.LANDLORD_DEAL_DEADLINE_DAY, l_days]
			landlord_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("landlord_quest_desc") % [GameState.LANDLORD_DEAL_COST, GameState.LANDLORD_RENT_DISCOUNT])
			fix_shop_btn.visible = true
			fix_shop_btn.disabled = not GameState.is_action_allowed("fix_landlord_shop")
			fix_shop_btn.text = StoryData.tr_ui("landlord_fix_btn")
			pay_landlord_btn.visible = true
			pay_landlord_btn.disabled = not GameState.is_action_allowed("pay_landlord_deal")
			pay_landlord_btn.text = StoryData.localize_currency_in_text((StoryData.tr_ui("landlord_pay_btn") if GameState.cash >= GameState.LANDLORD_DEAL_COST else StoryData.tr_ui("landlord_need_btn")) % GameState.LANDLORD_DEAL_COST)
		"completed":
			landlord_quest_card.visible = true
			landlord_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#1F3834", 0.96), AnimeUITheme.MINT, 12, 2, 0))
			landlord_title.text = StoryData.tr_ui("landlord_quest_done_title")
			landlord_title.add_theme_color_override("font_color", AnimeUITheme.MINT)
			landlord_desc.text = StoryData.localize_currency_in_text(StoryData.tr_ui("landlord_quest_done_desc") % [GameState.LANDLORD_RENT_DISCOUNT, GameState.get_effective_rent_due()])
			fix_shop_btn.visible = false
			pay_landlord_btn.visible = false
		"failed":
			landlord_quest_card.visible = true
			landlord_quest_card.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(Color("#3B1D2A", 0.96), Color("#FF5555"), 12, 2, 0))
			landlord_title.text = StoryData.tr_ui("landlord_quest_fail_title")
			landlord_title.add_theme_color_override("font_color", Color("#FF8888"))
			landlord_desc.text = StoryData.tr_ui("landlord_quest_fail_desc")
			fix_shop_btn.visible = false
			pay_landlord_btn.visible = false

	quest_scroll.visible = side_quest_card.visible or partner_quest_card.visible or vip_quest_card.visible or landlord_quest_card.visible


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
	ledger_body.append_text((StoryData.tr_ui("hud_stats") % [
		int(GameState.energy), int(GameState.hunger), int(GameState.hygiene), int(GameState.sanity)
	]) + "\n")
	ledger_body.append_text(StoryData.tr_ui("hud_bonds") % [
		GameState.partner_bond, GameState.client_trust, GameState.mom_bond
	])
	if GameState.mom_quest_status == "active":
		ledger_body.append_text("\n\n[color=#ff85b8][b]%s[/b][/color]" % (StoryData.tr_ui("quest_desc") % GameState.MOM_QUEST_AMOUNT))
	elif GameState.mom_quest_status == "completed":
		ledger_body.append_text("\n\n[color=#66e6b8][b]%s[/b][/color]" % StoryData.tr_ui("quest_done_title"))
	elif GameState.mom_quest_status == "failed":
		ledger_body.append_text("\n\n[color=#ff5555][b]%s[/b][/color]" % StoryData.tr_ui("quest_fail_title"))

	next_day_btn.text = StoryData.tr_ui("ledger_final") if day_num >= GameState.MAX_DAYS else StoryData.tr_ui("ledger_next_day") % (day_num + 1)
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
	if _ending_reached != "":
		_show_ending_screen(_ending_reached)
		return

	GameState.is_paused = false
	_refresh_hud()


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
