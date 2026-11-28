extends Node

# --- SIGNALS ---
signal stats_changed
signal time_ticked(day: int, hour: int, minute: int)
signal live_tick_processed
signal day_ended(day: int)
signal client_interruption_triggered(event_data: Dictionary)
signal client_ping_resolved(accepted: bool, event_data: Dictionary)
signal ambient_message_received(sender: String, message: String)
signal vn_monologue_requested(payload: Dictionary)
signal vn_monologue_finished
signal game_over_triggered(reason_id: String)
signal game_finished(ending_id: String)

# --- CONSTANTS ---
const MAX_DAYS := 7
const RENT_DUE := 800
const SECONDS_PER_5_MINS := 1.0 # 1 real second = 5 in-game minutes
const MOM_QUEST_AMOUNT := 200
const MOM_QUEST_DEADLINE_DAY := 4
const PARTNER_CAT_AMOUNT := 2000
const PARTNER_CAT_DEADLINE_DAY := 4
const VIP_BOUNTY_TARGET := 2
const VIP_BOUNTY_REWARD := 500
const VIP_BOUNTY_DEADLINE_DAY := 6
const LANDLORD_DEAL_COST := 150
const LANDLORD_RENT_DISCOUNT := 200
const LANDLORD_DEAL_DEADLINE_DAY := 7
const MAX_CPU_RAM_LEVEL := 3
const CPU_RAM_COSTS := [120, 180, 240]
const NETPLIK_DAILY_COST := 20
const GOTEK_DAILY_COST := 15
const AI_SUB_DAILY_COST := 45
const COFFEE_COST := 10

# --- CALENDAR & FLOW STATE ---
var current_day: int = 1
var hour: int = 8
var minute: int = 30
var is_paused: bool = true
var tutorial_step: int = 0 # 0=Intro, 1=GigTut, 2=MomTut, 3=LiveGameplay
var day1_tutorial_stage: String = "work" # work -> laundry -> eat -> text_partner -> sleep -> done

# --- SURVIVAL METERS (0.0 to 100.0) ---
var cash: int = 250
var energy: float = 85.0
var hunger: float = 80.0
var hygiene: float = 90.0
var sanity: float = 85.0

# --- RELATIONSHIPS (0 to 100) ---
var client_trust: int = 60
var partner_bond: int = 65
var friend_bond: int = 60
var mom_bond: int = 70

# --- GIG & LEDGER TRACKING ---
var daily_income_earned: int = 0
var daily_expenses_spent: int = 0
var active_gig_number: int = 1
var active_gig_payout: int = 450
var active_gig_scope_multiplier: float = 1.0
var active_gig_is_dark: bool = false
var active_gig_deployed: bool = false
var active_gig_type: String = "backend"
var active_gig_client_id: String = "Pak Hendra (PT KilatPay)"
var active_gig_client_en: String = "Hendra (KilatPay)"
var dark_gigs_completed: int = 0
var _last_gig_board_id: String = ""
var _last_dark_board_id: String = ""
var _last_partner_reply_id: String = ""
var _used_pings_this_gig: Array[String] = []

const NORMAL_GIG_BOARDS := ["gig_search_board", "gig_search_startup", "gig_search_agency", "gig_search_indie"]
const DARK_GIG_BOARDS := ["gig_dark_board", "gig_dark_fuzzer", "gig_dark_scraper"]
const GIG_TYPE_PINGS := {
	"backend": ["ping_backend_ratelimit", "ping_backend_webhook"],
	"frontend": ["ping_frontend_darkmode", "ping_frontend_mobile"],
	"data": ["ping_data_csv", "ping_data_anomaly"],
	"database": ["ping_db_index", "ping_db_audit"],
	"systems": ["ping_sys_batch", "ping_sys_memory"],
	"gamedev": ["ping_game_lighting", "ping_game_emotes"],
	"mobile": ["ping_mobile_push", "ping_mobile_offline"],
	"ios": ["ping_ios_darkmode", "ping_ios_sync"],
	"darknet": ["ping_dark_obfuscate"]
}
var story_flags: Dictionary = {}
var mom_quest_status: String = "none" # none, active, completed, failed
var partner_cat_quest_status: String = "none" # none, active, completed, failed
var vip_bounty_quest_status: String = "none" # none, active, completed, failed
var vip_clean_gigs_progress: int = 0
var landlord_quest_status: String = "none" # none, active, completed, failed
var rent_discount: int = 0
var cpu_ram_level: int = 0
var has_netplik_sub: bool = false
var has_gotek_sub: bool = false
var has_ai_sub: bool = false
var pending_ending: String = ""
var game_over_reason: String = ""
var is_vn_active: bool = false
var last_monologue: String = ""
var _last_monologue_by_action: Dictionary = {}
var _low_warnings_latched: Dictionary = {}

var _time_accumulator: float = 0.0


func _process(delta: float) -> void:
	if is_paused or current_day > MAX_DAYS or pending_ending != "" or game_over_reason != "":
		return

	_time_accumulator += delta
	if _time_accumulator >= SECONDS_PER_5_MINS:
		_time_accumulator -= SECONDS_PER_5_MINS
		if has_netplik_sub:
			sanity = clampf(sanity + 1.0, 0.0, 100.0)
			stats_changed.emit()
		advance_minutes(5)
		live_tick_processed.emit()


func reset_game() -> void:
	current_day = 1
	hour = 8
	minute = 30
	is_paused = true
	tutorial_step = 0
	day1_tutorial_stage = "work"

	cash = 250
	energy = 85.0
	hunger = 80.0
	hygiene = 90.0
	sanity = 85.0

	client_trust = 60
	partner_bond = 65
	friend_bond = 60
	mom_bond = 70

	daily_income_earned = 0
	daily_expenses_spent = 0
	active_gig_number = 1
	active_gig_payout = 450
	active_gig_scope_multiplier = 1.0
	active_gig_is_dark = false
	active_gig_deployed = false
	active_gig_type = "backend"
	active_gig_client_id = "Pak Hendra (PT KilatPay)"
	active_gig_client_en = "Hendra (KilatPay)"
	dark_gigs_completed = 0
	_last_gig_board_id = ""
	_last_dark_board_id = ""
	_last_partner_reply_id = ""
	_used_pings_this_gig.clear()
	story_flags.clear()
	mom_quest_status = "none"
	partner_cat_quest_status = "none"
	vip_bounty_quest_status = "none"
	vip_clean_gigs_progress = 0
	landlord_quest_status = "none"
	rent_discount = 0
	cpu_ram_level = 0
	has_netplik_sub = false
	has_gotek_sub = false
	has_ai_sub = false
	pending_ending = ""
	game_over_reason = ""
	is_vn_active = false
	last_monologue = ""
	_last_monologue_by_action.clear()
	_low_warnings_latched.clear()
	_time_accumulator = 0.0
	stats_changed.emit()


func trigger_action_monologue(action_id: String) -> String:
	var prev_key: String = _last_monologue_by_action.get(action_id, "")
	var data := StoryData.get_random_monologue(action_id, prev_key)
	var lines: Array = data.get("lines", [])
	if lines.is_empty():
		return ""
	_last_monologue_by_action[action_id] = data.get("key", "")
	var color: String = data.get("color", "#f8f8f2")
	var joined := " ".join(PackedStringArray(lines.map(func(x): return str(x))))
	var formatted := "[color=%s]// MC: \"%s\"[/color]" % [color, joined]
	last_monologue = formatted
	is_vn_active = true
	is_paused = true
	vn_monologue_requested.emit({
		"speaker": data.get("speaker", "MC"),
		"mood": data.get("mood", ""),
		"color": color,
		"lines": lines
	})
	stats_changed.emit()
	return formatted


func trigger_custom_monologue(lines: Array, mood: String = "", color: String = "#8be9fd", speaker: String = "MC", clear_queue: bool = false) -> void:
	var clean_lines: Array[String] = []
	for line in lines:
		var s := str(line).strip_edges()
		if s != "":
			clean_lines.append(s)
	if clean_lines.is_empty():
		return
	last_monologue = "[color=%s]// %s: \"%s\"[/color]" % [color, speaker, " ".join(PackedStringArray(clean_lines))]
	is_vn_active = true
	is_paused = true
	vn_monologue_requested.emit({
		"speaker": speaker,
		"mood": mood,
		"color": color,
		"lines": clean_lines,
		"clear_queue": clear_queue
	})
	stats_changed.emit()


func finish_vn_monologue() -> void:
	is_vn_active = false
	is_paused = tutorial_step < 3 or pending_ending != "" or game_over_reason != ""
	vn_monologue_finished.emit()
	stats_changed.emit()


func set_active_gig_client(id_label: String, en_label: String, gig_type: String = "backend") -> void:
	active_gig_client_id = id_label
	active_gig_client_en = en_label
	active_gig_type = gig_type


func get_active_client_label() -> String:
	return active_gig_client_id if StoryData.current_lang == "id" else active_gig_client_en


func _pick_non_repeating(pool: Array, last_id: String) -> String:
	var candidates: Array = []
	for item in pool:
		if item != last_id:
			candidates.append(item)
	if candidates.is_empty():
		candidates = pool
	return candidates[randi() % candidates.size()]


func start_new_gig(payout: int = 450, scope_mult: float = 1.0, is_dark: bool = false) -> void:
	active_gig_number += 1
	active_gig_payout = payout
	active_gig_scope_multiplier = scope_mult
	active_gig_is_dark = is_dark
	active_gig_deployed = false
	_used_pings_this_gig.clear()
	stats_changed.emit()


func search_new_gig() -> void:
	if is_paused or tutorial_step < 3 or is_day1_tutorial_active() or not active_gig_deployed:
		return

	var day_before := current_day
	energy = clampf(energy - 6.0, 0.0, 100.0)
	if check_game_over():
		return
	advance_minutes(30)
	stats_changed.emit()

	# If searching crossed midnight, let the day end cleanly instead of popping a gig offer
	if current_day != day_before or pending_ending != "" or game_over_reason != "" or is_vn_active:
		return

	is_paused = true
	var pick_id := _pick_non_repeating(NORMAL_GIG_BOARDS, _last_gig_board_id)
	_last_gig_board_id = pick_id
	var event_data = StoryData.get_story("story_client_pings", pick_id)
	client_interruption_triggered.emit(event_data)


func search_dark_gig() -> void:
	if is_paused or tutorial_step < 3 or is_day1_tutorial_active() or not active_gig_deployed:
		return

	var day_before := current_day
	energy = clampf(energy - 8.0, 0.0, 100.0)
	if check_game_over():
		return
	advance_minutes(20)
	stats_changed.emit()

	if current_day != day_before or pending_ending != "" or game_over_reason != "" or is_vn_active:
		return

	is_paused = true
	var pick_id := _pick_non_repeating(DARK_GIG_BOARDS, _last_dark_board_id)
	_last_dark_board_id = pick_id
	var event_data = StoryData.get_story("story_client_pings", pick_id)
	client_interruption_triggered.emit(event_data)


func get_meal_cost() -> int:
	return 20 if has_gotek_sub else 25


func get_chars_per_keystroke() -> int:
	return 2 + cpu_ram_level


func get_ai_chars_per_tick() -> int:
	return 3 + (cpu_ram_level * 2)


func get_next_cpu_ram_cost() -> int:
	if cpu_ram_level >= MAX_CPU_RAM_LEVEL:
		return 0
	return CPU_RAM_COSTS[cpu_ram_level]


func can_buy_shop_item(item_id: String) -> bool:
	if is_paused or tutorial_step < 3 or is_day1_tutorial_active():
		return false
	match item_id:
		"cpu_ram":
			return cpu_ram_level < MAX_CPU_RAM_LEVEL and cash >= get_next_cpu_ram_cost()
		"netplik":
			return not has_netplik_sub and cash >= NETPLIK_DAILY_COST
		"gotek":
			return not has_gotek_sub and cash >= GOTEK_DAILY_COST
		"ai_sub":
			return not has_ai_sub and cash >= AI_SUB_DAILY_COST
	return false


func buy_shop_item(item_id: String) -> bool:
	if not can_buy_shop_item(item_id):
		return false

	match item_id:
		"cpu_ram":
			var cost := get_next_cpu_ram_cost()
			cash -= cost
			daily_expenses_spent += cost
			cpu_ram_level += 1
			send_ambient_message("SakuraShop", "Upgraded CPU & RAM to Lv.%d! Typing: %d chars/key, AI: %d chars/tick." % [cpu_ram_level, get_chars_per_keystroke(), get_ai_chars_per_tick()])
			trigger_action_monologue("shop_cpu_ram")
		"netplik":
			cash -= NETPLIK_DAILY_COST
			daily_expenses_spent += NETPLIK_DAILY_COST
			has_netplik_sub = true
			send_ambient_message("Netplik", "Netplik Sub active ($%d/day)! Auto +1 Sanity per tick." % NETPLIK_DAILY_COST)
			trigger_action_monologue("shop_netplik")
		"gotek":
			cash -= GOTEK_DAILY_COST
			daily_expenses_spent += GOTEK_DAILY_COST
			has_gotek_sub = true
			send_ambient_message("GoTek", "GoTek Plus active ($%d/day)! All meal orders are now -$5 off ($20)." % GOTEK_DAILY_COST)
			trigger_action_monologue("shop_gotek")
		"ai_sub":
			cash -= AI_SUB_DAILY_COST
			daily_expenses_spent += AI_SUB_DAILY_COST
			has_ai_sub = true
			send_ambient_message("AI Copilot", "AI Sub active ($%d/day)! Auto-coding at %d chars/tick." % [AI_SUB_DAILY_COST, get_ai_chars_per_tick()])
			trigger_action_monologue("shop_ai_sub")
		_:
			return false

	stats_changed.emit()
	return true


func _process_daily_subscriptions() -> void:
	var subs := [
		{"flag": "has_netplik_sub", "name": "Netplik Sub", "cost": NETPLIK_DAILY_COST},
		{"flag": "has_gotek_sub", "name": "GoTek Sub", "cost": GOTEK_DAILY_COST},
		{"flag": "has_ai_sub", "name": "AI Sub", "cost": AI_SUB_DAILY_COST}
	]
	for sub in subs:
		var flag_name: String = sub["flag"]
		if not get(flag_name):
			continue
		var cost: int = sub["cost"]
		if cash >= cost:
			cash -= cost
			daily_expenses_spent += cost
			send_ambient_message("Billing", "Daily renewal: %s (-$%d)." % [sub["name"], cost])
		else:
			set(flag_name, false)
			send_ambient_message("Billing", "%s stopped! Not enough cash for $%d/day renewal." % [sub["name"], cost])


func is_day1_tutorial_active() -> bool:
	return current_day == 1 and day1_tutorial_stage != "done"


func get_effective_rent_due() -> int:
	return maxi(0, RENT_DUE - rent_discount)


func is_action_allowed(action_id: String) -> bool:
	if is_paused or tutorial_step < 3:
		return false
	if action_id == "send_mom_money":
		return mom_quest_status == "active" and cash >= MOM_QUEST_AMOUNT
	if action_id == "send_partner_cat_money":
		return partner_cat_quest_status == "active" and cash >= PARTNER_CAT_AMOUNT
	if action_id == "fix_landlord_shop":
		return landlord_quest_status == "active"
	if action_id == "pay_landlord_deal":
		return landlord_quest_status == "active" and cash >= LANDLORD_DEAL_COST
	if is_day1_tutorial_active():
		return action_id == day1_tutorial_stage
	return true


func send_ambient_message(sender: String, message: String) -> void:
	ambient_message_received.emit(sender, StoryData.localize_currency_in_text(message))


func _emit_spicy_partner_reply() -> void:
	var replies: Array = StoryData.get_all_story("story_partner_replies")
	if replies.is_empty():
		return
	var candidates: Array = []
	for item in replies:
		if item is Dictionary and item.get("id", "") != _last_partner_reply_id:
			candidates.append(item)
	if candidates.is_empty():
		candidates = replies
	var chosen: Dictionary = candidates[randi() % candidates.size()]
	_last_partner_reply_id = chosen.get("id", "")
	send_ambient_message(chosen.get("sender", "Ayang"), chosen.get("message", ""))


func trigger_mom_call_event() -> void:
	if story_flags.get("d2_mom_call_fired", false):
		return
	story_flags["d2_mom_call_fired"] = true
	is_paused = true
	var event_data = StoryData.get_story("story_events", "evt_d2_mom_call")
	client_interruption_triggered.emit(event_data)


func trigger_partner_cat_event() -> void:
	if story_flags.get("d3_partner_cat_fired", false):
		return
	story_flags["d3_partner_cat_fired"] = true
	is_paused = true
	var event_data = StoryData.get_story("story_events", "evt_d3_partner_cat")
	client_interruption_triggered.emit(event_data)


func trigger_vip_bounty_event() -> void:
	if story_flags.get("d5_vip_bounty_fired", false):
		return
	story_flags["d5_vip_bounty_fired"] = true
	is_paused = true
	var event_data = StoryData.get_story("story_events", "evt_d5_vip_bounty")
	client_interruption_triggered.emit(event_data)


func trigger_landlord_deal_event() -> void:
	if story_flags.get("d6_landlord_deal_fired", false):
		return
	story_flags["d6_landlord_deal_fired"] = true
	is_paused = true
	var event_data = StoryData.get_story("story_events", "evt_d6_landlord_deal")
	client_interruption_triggered.emit(event_data)


func notify_gig_deployed() -> void:
	active_gig_deployed = true
	if is_day1_tutorial_active() and day1_tutorial_stage == "work":
		day1_tutorial_stage = "laundry"
		trigger_action_monologue("tut_want_laundry")
	stats_changed.emit()


func advance_minutes(mins: int) -> void:
	if mins <= 0:
		return

	# Hold Day 1 at midnight (00:00) during the sleep tutorial until the player clicks Sleep
	if is_day1_tutorial_active() and day1_tutorial_stage == "sleep":
		hour = 0
		minute = 0
		time_ticked.emit(current_day, hour, minute)
		return

	minute += mins
	while minute >= 60:
		minute -= 60
		hour += 1
		_apply_hourly_decay()

	# Prevent accidental midnight pass-out while player is still in the Day 1 guided tutorial
	if is_day1_tutorial_active() and hour >= 23:
		hour = 22
		minute = 55
		time_ticked.emit(current_day, hour, minute)
		return

	if hour >= 24:
		hour = 0
		trigger_action_monologue("pass_out")
		advance_to_next_morning()
		return

	time_ticked.emit(current_day, hour, minute)


func _apply_hourly_decay() -> void:
	energy = clampf(energy - 3.5, 0.0, 100.0)
	hunger = clampf(hunger - 4.5, 0.0, 100.0)
	hygiene = clampf(hygiene - 1.5, 0.0, 100.0)

	var sanity_drain := 1.0
	if hunger < 25.0:
		sanity_drain += 2.5
	if hygiene < 30.0:
		sanity_drain += 1.5
	if energy < 20.0:
		sanity_drain += 2.0

	sanity = clampf(sanity - sanity_drain, 0.0, 100.0)
	stats_changed.emit()
	if check_game_over():
		return
	if not is_paused:
		check_low_warnings()


func check_game_over() -> bool:
	if game_over_reason != "" or pending_ending != "" or tutorial_step < 3:
		return game_over_reason != ""

	var reason := ""
	if hunger <= 0.0:
		reason = "GAMEOVER_HUNGER"
	elif energy <= 0.0:
		reason = "GAMEOVER_ENERGY"
	elif sanity <= 0.0:
		reason = "GAMEOVER_SANITY"
	elif partner_bond <= 0:
		reason = "GAMEOVER_PARTNER"
	elif client_trust <= 0:
		reason = "GAMEOVER_CLIENT"
	elif mom_bond <= 0:
		reason = "GAMEOVER_MOM"

	if reason == "":
		return false

	game_over_reason = reason
	is_paused = true
	is_vn_active = false
	stats_changed.emit()
	game_over_triggered.emit(reason)
	return true


func check_low_warnings() -> void:
	if tutorial_step < 3 or is_day1_tutorial_active() or pending_ending != "" or game_over_reason != "" or is_vn_active:
		return

	var checks := [
		{"key": "low_energy", "low": energy < 25.0, "recovered": energy >= 45.0},
		{"key": "low_hunger", "low": hunger < 25.0, "recovered": hunger >= 45.0},
		{"key": "low_hygiene", "low": hygiene < 30.0, "recovered": hygiene >= 50.0},
		{"key": "low_sanity", "low": sanity < 25.0, "recovered": sanity >= 45.0},
		{"key": "low_partner", "low": partner_bond < 40, "recovered": partner_bond >= 55},
		{"key": "low_client", "low": client_trust < 40, "recovered": client_trust >= 55},
		{"key": "low_mom", "low": mom_bond < 45, "recovered": mom_bond >= 60}
	]

	# First clear any latches whose stat recovered
	for item in checks:
		if item["recovered"] and _low_warnings_latched.has(item["key"]):
			_low_warnings_latched.erase(item["key"])

	# Fire at most one unlatched warning per check to avoid popup spam
	for item in checks:
		var key: String = item["key"]
		if item["low"] and not _low_warnings_latched.get(key, false):
			_low_warnings_latched[key] = true
			trigger_action_monologue(key)
			return


func get_fatigue_typo_chance() -> float:
	var fatigue_factor := ((60.0 - energy) + (50.0 - sanity)) / 200.0
	return clampf(fatigue_factor, 0.03, 0.45)


func perform_action(action_id: String) -> void:
	if not is_action_allowed(action_id):
		return

	var in_day1_tut := is_day1_tutorial_active()

	match action_id:
		"eat":
			var meal_cost := get_meal_cost()
			if cash >= meal_cost:
				cash -= meal_cost
				daily_expenses_spent += meal_cost
				hunger = clampf(hunger + 40.0, 0.0, 100.0)
				energy = clampf(energy + 10.0, 0.0, 100.0)
				trigger_action_monologue("eat")
				if in_day1_tut and day1_tutorial_stage == "eat":
					day1_tutorial_stage = "text_partner"
					trigger_action_monologue("tut_want_text")
				advance_minutes(30)
		"drink_coffee":
			if cash >= COFFEE_COST:
				cash -= COFFEE_COST
				daily_expenses_spent += COFFEE_COST
				energy = clampf(energy + 25.0, 0.0, 100.0)
				trigger_action_monologue("drink_coffee")
				advance_minutes(10)
		"laundry":
			if cash >= 20:
				cash -= 20
				daily_expenses_spent += 20
				hygiene = clampf(hygiene + 45.0, 0.0, 100.0)
				sanity = clampf(sanity + 8.0, 0.0, 100.0)
				trigger_action_monologue("laundry")
				if in_day1_tut and day1_tutorial_stage == "laundry":
					day1_tutorial_stage = "eat"
					trigger_action_monologue("tut_want_eat")
				advance_minutes(60)
		"text_partner":
			partner_bond = clampi(partner_bond + 12, 0, 100)
			sanity = clampf(sanity + 14.0, 0.0, 100.0)
			_emit_spicy_partner_reply()
			trigger_action_monologue("text_partner")
			if in_day1_tut and day1_tutorial_stage == "text_partner":
				day1_tutorial_stage = "sleep"
				hour = 0
				minute = 0
				time_ticked.emit(current_day, hour, minute)
				trigger_action_monologue("tut_want_sleep")
			else:
				advance_minutes(20)
		"send_mom_money":
			if mom_quest_status == "active" and cash >= MOM_QUEST_AMOUNT:
				cash -= MOM_QUEST_AMOUNT
				daily_expenses_spent += MOM_QUEST_AMOUNT
				mom_quest_status = "completed"
				mom_bond = clampi(mom_bond + 20, 0, 100)
				sanity = clampf(sanity + 12.0, 0.0, 100.0)
				story_flags["sent_mom_money"] = true
				send_ambient_message("Emak" if StoryData.current_lang == "id" else "Mom", "Thank you so much sweetheart! Picking up your sister's medicine right now. Love you!")
				trigger_action_monologue("mom_quest_complete")
				advance_minutes(10)
		"send_partner_cat_money":
			if partner_cat_quest_status == "active" and cash >= PARTNER_CAT_AMOUNT:
				cash -= PARTNER_CAT_AMOUNT
				daily_expenses_spent += PARTNER_CAT_AMOUNT
				partner_cat_quest_status = "completed"
				partner_bond = clampi(partner_bond + 28, 0, 100)
				sanity = clampf(sanity + 18.0, 0.0, 100.0)
				story_flags["saved_partner_cat"] = true
				var p_sender := "Ayang" if StoryData.current_lang == "id" else "Partner"
				send_ambient_message(p_sender, StoryData.tr_ui("cat_msg_done", "Thank you so much babe!! The vet started her surgery right away—you saved her life!"))
				trigger_action_monologue("partner_cat_quest_complete")
				advance_minutes(10)
		"fix_landlord_shop":
			if landlord_quest_status == "active":
				energy = clampf(energy - 20.0, 0.0, 100.0)
				if check_game_over():
					return
				landlord_quest_status = "completed"
				rent_discount = LANDLORD_RENT_DISCOUNT
				sanity = clampf(sanity + 12.0, 0.0, 100.0)
				story_flags["completed_landlord_deal"] = true
				var l_sender := "Ibu Kos" if StoryData.current_lang == "id" else "Landlord"
				send_ambient_message(l_sender, StoryData.tr_ui("landlord_msg_fix", "My daughter's shop works again! -$%d off Sunday's rent!") % LANDLORD_RENT_DISCOUNT)
				trigger_action_monologue("landlord_quest_complete")
				advance_minutes(90)
		"pay_landlord_deal":
			if landlord_quest_status == "active" and cash >= LANDLORD_DEAL_COST:
				cash -= LANDLORD_DEAL_COST
				daily_expenses_spent += LANDLORD_DEAL_COST
				landlord_quest_status = "completed"
				rent_discount = LANDLORD_RENT_DISCOUNT
				sanity = clampf(sanity + 10.0, 0.0, 100.0)
				story_flags["completed_landlord_deal"] = true
				var l_sender := "Ibu Kos" if StoryData.current_lang == "id" else "Landlord"
				send_ambient_message(l_sender, StoryData.tr_ui("landlord_msg_pay", "Got your $%d! Sunday's rent is now -$%d cheaper!") % [LANDLORD_DEAL_COST, LANDLORD_RENT_DISCOUNT])
				trigger_action_monologue("landlord_quest_complete")
				advance_minutes(10)
		"sleep":
			# On Day 2, ensure Mom's late-day call triggers before ending the day if player sleeps early
			if current_day == 2 and not story_flags.get("d2_mom_call_fired", false):
				if hour < 21:
					hour = 21
					minute = 30
					time_ticked.emit(current_day, hour, minute)
				trigger_mom_call_event()
				stats_changed.emit()
				return
			# On Day 3, ensure Partner's cat ER call triggers before ending the day if player sleeps early
			if current_day == 3 and not story_flags.get("d3_partner_cat_fired", false):
				if hour < 21:
					hour = 21
					minute = 30
					time_ticked.emit(current_day, hour, minute)
				trigger_partner_cat_event()
				stats_changed.emit()
				return
			# On Day 5, ensure VIP Bounty offer fires if player sleeps early
			if current_day == 5 and not story_flags.get("d5_vip_bounty_fired", false):
				trigger_vip_bounty_event()
				stats_changed.emit()
				return
			# On Day 6, ensure Ibu Kos rent deal fires if player sleeps early
			if current_day == 6 and not story_flags.get("d6_landlord_deal_fired", false):
				trigger_landlord_deal_event()
				stats_changed.emit()
				return
			energy = clampf(energy + 65.0, 0.0, 100.0)
			sanity = clampf(sanity + 15.0, 0.0, 100.0)
			if in_day1_tut and day1_tutorial_stage == "sleep":
				day1_tutorial_stage = "done"
			trigger_action_monologue("sleep")
			advance_to_next_morning()

	stats_changed.emit()


func submit_gig_build(bug_count: int) -> void:
	is_paused = true

	if active_gig_is_dark:
		dark_gigs_completed += 1
		if bug_count <= 0:
			var earned_dark := payout_active_gig(0)
			stats_changed.emit()
			await get_tree().create_timer(randf_range(0.9, 1.4)).timeout
			if not is_inside_tree():
				return
			var dark_clean = StoryData.get_story("story_client_pings", "outcome_dark_clean").duplicate(true)
			dark_clean["sender"] = get_active_client_label()
			dark_clean["message"] = StoryData.localize_currency_in_text(dark_clean["message"] % earned_dark)
			client_interruption_triggered.emit(dark_clean)
		else:
			var dark_penalty := bug_count * 40
			var earned_dark := payout_active_gig(dark_penalty)
			client_trust = clampi(client_trust - 8, 0, 100)
			stats_changed.emit()
			if check_game_over():
				return
			await get_tree().create_timer(randf_range(0.9, 1.4)).timeout
			if not is_inside_tree():
				return
			var dark_bug = StoryData.get_story("story_client_pings", "outcome_dark_bugs").duplicate(true)
			dark_bug["sender"] = get_active_client_label()
			dark_bug["message"] = StoryData.localize_currency_in_text(dark_bug["message"] % [bug_count, dark_penalty, earned_dark])
			client_interruption_triggered.emit(dark_bug)
		return

	if bug_count <= 0:
		var earned := payout_active_gig(0)
		_record_vip_clean_build()
		stats_changed.emit()

		await get_tree().create_timer(randf_range(0.9, 1.5)).timeout
		if not is_inside_tree():
			return

		var event_data = StoryData.get_story("story_client_pings", "outcome_clean_build")
		event_data = event_data.duplicate(true)
		event_data["sender"] = get_active_client_label()
		event_data["message"] = StoryData.localize_currency_in_text(event_data["message"] % earned)
		client_interruption_triggered.emit(event_data)
		return

	# Bugs exist: if before 17:00, offer Revise vs. Pass to Co-worker
	if hour < 17:
		await get_tree().create_timer(randf_range(1.0, 1.7)).timeout
		if not is_inside_tree():
			return

		var event_data = StoryData.get_story("story_client_pings", "outcome_bug_pre17")
		event_data = event_data.duplicate(true)
		event_data["sender"] = "%s [BUG ALERT]" % get_active_client_label()
		event_data["message"] = StoryData.localize_currency_in_text(event_data["message"] % bug_count)
		client_interruption_triggered.emit(event_data)
	else:
		# 17:00 or later: no time left to hand off or revise cleanly
		var penalty := bug_count * 20
		var earned := payout_active_gig(penalty)
		client_trust = clampi(client_trust - 12, 0, 100)
		stats_changed.emit()
		if check_game_over():
			return

		await get_tree().create_timer(randf_range(1.0, 1.7)).timeout
		if not is_inside_tree():
			return

		var event_data = StoryData.get_story("story_client_pings", "outcome_late_bugs")
		event_data = event_data.duplicate(true)
		event_data["sender"] = get_active_client_label()
		event_data["message"] = StoryData.localize_currency_in_text(event_data["message"] % [penalty, bug_count, earned])
		client_interruption_triggered.emit(event_data)


func _record_vip_clean_build() -> void:
	if vip_bounty_quest_status != "active" or active_gig_is_dark:
		return
	vip_clean_gigs_progress += 1
	if vip_clean_gigs_progress >= VIP_BOUNTY_TARGET:
		vip_bounty_quest_status = "completed"
		cash += VIP_BOUNTY_REWARD
		daily_income_earned += VIP_BOUNTY_REWARD
		client_trust = clampi(client_trust + 20, 0, 100)
		sanity = clampf(sanity + 12.0, 0.0, 100.0)
		story_flags["completed_vip_bounty"] = true
		var sender := "Pak Hendra (VIP GigFlow)" if StoryData.current_lang == "id" else "Hendra (GigFlow VIP)"
		send_ambient_message(sender, StoryData.tr_ui("vip_msg_done", "Two spotless builds! Wired your +$%d VIP bonus!") % VIP_BOUNTY_REWARD)
		trigger_action_monologue("vip_bounty_complete")


func payout_active_gig(bug_penalty: int = 0) -> int:
	var final_payout := maxi(50, active_gig_payout - bug_penalty)
	cash += final_payout
	daily_income_earned += final_payout
	stats_changed.emit()
	return final_payout


func trigger_random_client_ping() -> void:
	if is_paused or tutorial_step < 3:
		return

	var key := "darknet" if active_gig_is_dark else active_gig_type
	var pool: Array = GIG_TYPE_PINGS.get(key, GIG_TYPE_PINGS["backend"])
	var candidates: Array = []
	for pid in pool:
		if not _used_pings_this_gig.has(pid):
			candidates.append(pid)
	if candidates.is_empty():
		candidates = pool
	var pick_id: String = candidates[randi() % candidates.size()]
	_used_pings_this_gig.append(pick_id)

	is_paused = true
	var event_data = StoryData.get_story("story_client_pings", pick_id).duplicate(true)
	event_data["sender"] = get_active_client_label()
	client_interruption_triggered.emit(event_data)


func resolve_client_ping(accepted: bool, event: Dictionary) -> void:
	var prefix := "accept_" if accepted else "decline_"

	var cash_delta: int = event.get(prefix + "cash", 0)
	if cash_delta > 0:
		cash += cash_delta
		daily_income_earned += cash_delta
	elif cash_delta < 0:
		cash += cash_delta
		daily_expenses_spent += absi(cash_delta)

	active_gig_payout += event.get(prefix + "gig_payout", 0)
	active_gig_scope_multiplier += event.get(prefix + "scope", 0.0)
	sanity = clampf(sanity + event.get(prefix + "sanity", 0.0), 0.0, 100.0)
	energy = clampf(energy + event.get(prefix + "energy", 0.0), 0.0, 100.0)
	hunger = clampf(hunger + event.get(prefix + "hunger", 0.0), 0.0, 100.0)
	hygiene = clampf(hygiene + event.get(prefix + "hygiene", 0.0), 0.0, 100.0)

	client_trust = clampi(client_trust + event.get(prefix + "trust", 0), 0, 100)
	partner_bond = clampi(partner_bond + event.get(prefix + "partner", 0), 0, 100)
	friend_bond = clampi(friend_bond + event.get(prefix + "friend", 0), 0, 100)
	mom_bond = clampi(mom_bond + event.get(prefix + "mom", 0), 0, 100)

	var flag_to_set: String = event.get(prefix + "flag", "")
	if flag_to_set != "":
		story_flags[flag_to_set] = true
		if flag_to_set == "mom_quest_started" and mom_quest_status == "none":
			mom_quest_status = "active"
			trigger_action_monologue("mom_quest_start")
		elif flag_to_set == "partner_cat_quest_started" and partner_cat_quest_status == "none":
			partner_cat_quest_status = "active"
			trigger_action_monologue("partner_cat_quest_start")
		elif flag_to_set == "vip_bounty_started" and vip_bounty_quest_status == "none":
			vip_bounty_quest_status = "active"
			vip_clean_gigs_progress = 0
			trigger_action_monologue("vip_bounty_start")
		elif flag_to_set == "landlord_quest_started" and landlord_quest_status == "none":
			landlord_quest_status = "active"
			trigger_action_monologue("landlord_quest_start")

	# Update tutorial_step BEFORE advancing time or emitting signals
	var prev_tutorial_step := tutorial_step
	if event.has("on_closed_step"):
		tutorial_step = event["on_closed_step"]

	# Kick off Day 1 guided tutorial VN intro once onboarding popups finish
	if prev_tutorial_step < 3 and tutorial_step >= 3 and is_day1_tutorial_active() and day1_tutorial_stage == "work":
		trigger_action_monologue("tut_start_work")

	if check_game_over():
		return

	# Notify listeners (e.g., IDEWindow) before time advance could trigger day_ended
	client_ping_resolved.emit(accepted, event)

	var day_before := current_day
	var time_cost: int = event.get(prefix + "time_cost", event.get("time_cost", 15))
	if time_cost > 0:
		advance_minutes(time_cost)

	if check_game_over():
		return

	# Trigger low-stat / low-bond VN warning if this choice pushed any stat into danger
	if current_day == day_before and pending_ending == "":
		check_low_warnings()

	# Keep paused if tutorial isn't finished, VN monologue is active, or time_cost crossed midnight / ended the game
	if tutorial_step < 3 or is_vn_active or current_day != day_before or pending_ending != "" or game_over_reason != "":
		is_paused = true
	else:
		is_paused = false
	stats_changed.emit()


func advance_to_next_morning() -> void:
	var ended_day := current_day

	# Check Mom's sister-medicine side quest deadline at end of Day 4
	if ended_day >= MOM_QUEST_DEADLINE_DAY and mom_quest_status == "active":
		mom_quest_status = "failed"
		mom_bond = clampi(mom_bond - 20, 0, 100)
		sanity = clampf(sanity - 15.0, 0.0, 100.0)
		story_flags["failed_mom_quest"] = true
		if check_game_over():
			return
		send_ambient_message("Emak" if StoryData.current_lang == "id" else "Mom", "Don't worry honey, I borrowed from Auntie for your sister's clinic bill. Just focus on your rent...")
		trigger_action_monologue("mom_quest_failed")

	# Check Partner's cat ER cancer-surgery side quest deadline at end of Day 4
	if ended_day >= PARTNER_CAT_DEADLINE_DAY and partner_cat_quest_status == "active":
		partner_cat_quest_status = "failed"
		partner_bond = clampi(partner_bond - 25, 0, 100)
		sanity = clampf(sanity - 18.0, 0.0, 100.0)
		story_flags["failed_partner_cat_quest"] = true
		if check_game_over():
			return
		var p_sender := "Ayang" if StoryData.current_lang == "id" else "Partner"
		send_ambient_message(p_sender, StoryData.tr_ui("cat_msg_fail", "I had to take out an emergency loan at the vet... I just really needed you tonight."))
		trigger_action_monologue("partner_cat_quest_failed")

	# Check Day 5 Client VIP Bounty deadline at end of Day 6
	if ended_day >= VIP_BOUNTY_DEADLINE_DAY and vip_bounty_quest_status == "active":
		vip_bounty_quest_status = "failed"
		client_trust = clampi(client_trust - 12, 0, 100)
		sanity = clampf(sanity - 8.0, 0.0, 100.0)
		story_flags["failed_vip_bounty"] = true
		if check_game_over():
			return
		var vip_sender := "Pak Hendra (VIP GigFlow)" if StoryData.current_lang == "id" else "Hendra (GigFlow VIP)"
		send_ambient_message(vip_sender, StoryData.tr_ui("vip_msg_fail", "Day 6 wrapped without hitting the 2 clean builds. Had to close the VIP bounty slot."))
		trigger_action_monologue("vip_bounty_failed")

	# Check Day 6 Ibu Kos rent deal expiration at end of Day 7
	if ended_day >= LANDLORD_DEAL_DEADLINE_DAY and landlord_quest_status == "active":
		landlord_quest_status = "failed"
		story_flags["failed_landlord_deal"] = true

	day_ended.emit(ended_day)

	if ended_day >= MAX_DAYS:
		_evaluate_ending()
		return

	if ended_day == 1:
		day1_tutorial_stage = "done"

	current_day += 1
	hour = 8
	minute = 0
	daily_income_earned = 0
	daily_expenses_spent = 0
	_low_warnings_latched.clear()
	_process_daily_subscriptions()
	time_ticked.emit(current_day, hour, minute)
	stats_changed.emit()


func _evaluate_ending() -> void:
	var paid_rent := cash >= get_effective_rent_due()
	var ending := ""

	if paid_rent and dark_gigs_completed >= 2:
		ending = "ENDING_CYBER_OUTLAW"
	elif paid_rent and client_trust >= 70 and partner_bond >= 70 and sanity >= 50.0:
		ending = "ENDING_BALANCED_PRO"
	elif paid_rent and sanity < 20.0:
		ending = "ENDING_BURNOUT_HUSTLER"
	elif not paid_rent and partner_bond >= 80:
		ending = "ENDING_BROKE_ROMANTIC"
	elif paid_rent:
		ending = "ENDING_CHAOTIC_SURVIVOR"
	else:
		ending = "ENDING_EVICTED"

	pending_ending = ending
	game_finished.emit(ending)
