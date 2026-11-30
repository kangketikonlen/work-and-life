extends Node

@onready var intro_overlay: PanelContainer = $"../IntroOverlay"
@onready var intro_text: RichTextLabel = $"../IntroOverlay/CenterMargin/VBox/IntroText"
@onready var continue_btn: Button = $"../IntroOverlay/CenterMargin/VBox/ContinueBtn"
@onready var life_dock: Control = $"../MainLayout/WorkspaceSplit/LifeDock"

var _fired_events: Dictionary = {}
var _used_random_msgs: Array[String] = []
var _used_random_events: Array[String] = []

const RANDOM_EVENTS := [
	"evt_d2_rand_wifi",
	"evt_d2_rand_quickfix",
	"evt_d2_rand_neighbor",
	"evt_rand_power_outage",
	"evt_rand_ojol_promo",
	"evt_rand_old_coworker",
	"evt_rand_partner_surprise",
	"evt_rand_mom_carepackage",
	"evt_rand_laptop_overheat",
	"evt_rand_freelance_scam",
	"evt_rand_rainy_laundry",
	"evt_rand_midnight_karaoke"
]
const AMBIENT_MSG_HOURS := [9, 13, 18]


func _ready() -> void:
	continue_btn.pressed.connect(_on_intro_continue)
	GameState.time_ticked.connect(_on_time_ticked)
	GameState.stats_changed.connect(_on_stats_changed)
	GameState.vn_monologue_finished.connect(_on_vn_monologue_finished)

	intro_overlay.visible = false
	if GameState.tutorial_step >= 3:
		life_dock.modulate.a = 1.0
		if not GameState.desktop_story_snapshot.is_empty():
			var snap := GameState.desktop_story_snapshot
			_fired_events = snap.get("_fired_events", {}).duplicate(true)
			_used_random_msgs.clear()
			for m in snap.get("_used_random_msgs", []):
				_used_random_msgs.append(str(m))
			_used_random_events.clear()
			for ev in snap.get("_used_random_events", []):
				_used_random_events.append(str(ev))
		return

	life_dock.modulate.a = 0.35
	call_deferred("_trigger_gig_tutorial")


func export_snapshot() -> Dictionary:
	return {
		"_fired_events": _fired_events.duplicate(true),
		"_used_random_msgs": _used_random_msgs.duplicate(),
		"_used_random_events": _used_random_events.duplicate()
	}


func _on_stats_changed() -> void:
	if GameState.tutorial_step >= 2:
		life_dock.modulate.a = 1.0


func _on_intro_continue() -> void:
	intro_overlay.visible = false
	_trigger_gig_tutorial()


func _trigger_gig_tutorial() -> void:
	GameState.tutorial_step = 1
	GameState.is_paused = true
	var event_data = StoryData.get_story("story_tutorials", "tut_gig_welcome")
	GameState.client_interruption_triggered.emit(event_data)
	_wait_for_gig_tutorial_done()


func _wait_for_gig_tutorial_done() -> void:
	while GameState.tutorial_step < 2:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.4).timeout
	if not is_inside_tree():
		return
	_trigger_relationship_tutorial()


func _trigger_relationship_tutorial() -> void:
	life_dock.modulate.a = 1.0
	GameState.is_paused = true
	var event_data = StoryData.get_story("story_tutorials", "tut_relationship_welcome")
	GameState.client_interruption_triggered.emit(event_data)


func _on_vn_monologue_finished() -> void:
	if not is_inside_tree():
		return
	if GameState.dark_gigs_completed >= 2 and not GameState.story_flags.get("hacker_event_fired", false) and not GameState.hacker_unlocked:
		if GameState.is_deploy_pending or GameState.is_popup_active:
			return
		if GameState.pending_ending == "" and GameState.game_over_reason == "":
			await get_tree().create_timer(0.35).timeout
			if is_inside_tree() and not GameState.is_vn_active and not GameState.is_deploy_pending and not GameState.is_popup_active:
				GameState.trigger_secret_hacker_event()


func _on_time_ticked(day: int, hour: int, _minute: int) -> void:
	if GameState.tutorial_step < 3 or GameState.is_paused:
		return

	# Secret Hacker Confidant event once MC completes 2 Dark Projects
	if GameState.dark_gigs_completed >= 2 and not GameState.story_flags.get("hacker_event_fired", false) and not GameState.hacker_unlocked:
		if GameState.trigger_secret_hacker_event():
			return

	# Day 2-7 (and all of Week 2+) random ambient messages in MessageWindow (non-blocking)
	if GameState.current_week > 1 or day >= 2:
		for msg_hour in AMBIENT_MSG_HOURS:
			var key := "w%d_d%d_msg_%d" % [GameState.current_week, day, msg_hour]
			if hour >= msg_hour and not _fired_events.has(key):
				_fired_events[key] = true
				_emit_random_ambient_message()
				break

	# Scheduled Week 1 milestone events (priority over random events)
	if GameState.current_week == 1 and day == 2 and hour >= 14 and not _fired_events.has("d2_scope"):
		_fired_events["d2_scope"] = true
		if not GameState.active_gig_deployed:
			GameState.trigger_random_client_ping()
			return

	# Day 2 near end of day (Week 1): Mom calls asking for $200 for sick sister (side quest until Day 4)
	if GameState.current_week == 1 and day == 2 and hour >= 21 and not GameState.story_flags.get("d2_mom_call_fired", false):
		GameState.trigger_mom_call_event()
		return

	# Day 3 near end of day (Week 1): Partner calls from vet ER asking for $2000 for cat's cancer surgery (deadline Day 4)
	if GameState.current_week == 1 and day == 3 and hour >= 21 and not GameState.story_flags.get("d3_partner_cat_fired", false):
		GameState.trigger_partner_cat_event()
		return

	# Day 5 morning (Every Week): Client VIP Bounty side quest (ship 2 clean 0-bug builds by Day 6 for +$500)
	if day == 5 and (hour >= 10 or (hour == 9 and _minute >= 30)) and not GameState.story_flags.get("d5_vip_bounty_fired", false):
		GameState.trigger_vip_bounty_event()
		return

	# Day 6 afternoon (Every Week): Ibu Kos / Landlord Deal (fix shop or pay $150 -> -$200 Sunday rent discount)
	if day == 6 and hour >= 15 and not GameState.story_flags.get("d6_landlord_deal_fired", false):
		GameState.trigger_landlord_deal_event()
		return

	if GameState.current_week == 1 and day == 4 and hour >= 19 and not _fired_events.has("d4_dinner"):
		_fired_events["d4_dinner"] = true
		GameState.is_paused = true
		var event_data = StoryData.get_story("story_events", "evt_d4_dinner")
		GameState.client_interruption_triggered.emit(event_data)
		return

	if GameState.current_week == 1 and day == 6 and hour >= 21 and not _fired_events.has("d6_friend"):
		_fired_events["d6_friend"] = true
		GameState.is_paused = true
		var event_data = StoryData.get_story("story_events", "evt_d6_friend")
		GameState.client_interruption_triggered.emit(event_data)
		return

	# Daily random choice events across Days 2-7 (and all of Week 2+)
	if GameState.current_week > 1 or day >= 2:
		var am_key := "w%d_d%d_rand_am" % [GameState.current_week, day]
		if hour >= 11 and not _fired_events.has(am_key):
			_fired_events[am_key] = true
			_trigger_random_event()
			return
		var pm_key := "w%d_d%d_rand_pm" % [GameState.current_week, day]
		if day in [3, 5, 7] and hour >= 16 and not _fired_events.has(pm_key):
			_fired_events[pm_key] = true
			_trigger_random_event()
			return


func _trigger_random_event() -> void:
	var candidates: Array[String] = []
	for eid in RANDOM_EVENTS:
		if not _used_random_events.has(eid):
			candidates.append(eid)
	if candidates.is_empty():
		_used_random_events.clear()
		for eid in RANDOM_EVENTS:
			candidates.append(eid)
	var pick_id: String = candidates[randi() % candidates.size()]
	_used_random_events.append(pick_id)
	GameState.is_paused = true
	var event_data = StoryData.get_story("story_events", pick_id)
	GameState.client_interruption_triggered.emit(event_data)


func _emit_random_ambient_message() -> void:
	var all_msgs: Array = StoryData.get_all_story("story_random_messages")
	if all_msgs.is_empty():
		return
	var candidates: Array = []
	for entry in all_msgs:
		if not _used_random_msgs.has(entry.get("id", "")):
			candidates.append(entry)
	if candidates.is_empty():
		_used_random_msgs.clear()
		candidates = all_msgs
	var chosen: Dictionary = candidates[randi() % candidates.size()]
	_used_random_msgs.append(chosen.get("id", ""))
	GameState.send_ambient_message(chosen.get("sender", "Chat"), chosen.get("message", ""))
