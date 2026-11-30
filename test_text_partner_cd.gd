extends SceneTree

func _init() -> void:
	call_deferred("_run_checks")

func _run_checks() -> void:
	var GS = Engine.get_singleton("GameState") if Engine.has_singleton("GameState") else null
	if GS == null:
		# Autoload not registered as singleton; find it by node name on root
		GS = root.get_node_or_null("GameState")
	if GS == null:
		# Manually load the script
		var script_res := load("res://autoload/game_state.gd")
		GS = script_res.new()
		root.add_child(GS)
		GS.name = "GameState"

	# --- Setup: ensure we're past tutorial ---
	GS.reset_game()
	GS.day1_tutorial_stage = "done"
	GS.current_day = 2  # Past day 1 so tutorial is inactive
	GS.tutorial_step = 3  # Must be >= 3 for is_action_allowed
	GS.is_paused = false  # Must be false for is_action_allowed
	var initial_bond: int = GS.partner_bond

	# --- Test 1: First text_partner succeeds and sets cooldown ---
	GS.perform_action("text_partner")
	var bond_after_first: int = GS.partner_bond
	assert(bond_after_first > initial_bond, "T1 FAIL: partner_bond must increase after first text_partner (%d -> %d)" % [initial_bond, bond_after_first])
	assert(GS.is_on_cooldown("text_partner"), "T1 FAIL: text_partner must be on cooldown after use")
	var cd_remaining: int = GS.get_cooldown_remaining("text_partner")
	assert(cd_remaining > 0 and cd_remaining <= 90, "T1 FAIL: cooldown remaining should be 0 < %d <= 90" % cd_remaining)
	print("T1 PASS: text_partner succeeded, cooldown=%dm, bond %d -> %d" % [cd_remaining, initial_bond, bond_after_first])

	# --- Test 2: Second text_partner blocked by cooldown ---
	var bond_before_blocked: int = GS.partner_bond
	GS.perform_action("text_partner")
	assert(GS.partner_bond == bond_before_blocked, "T2 FAIL: partner_bond must NOT change while on cooldown (%d -> %d)" % [bond_before_blocked, GS.partner_bond])
	print("T2 PASS: text_partner blocked by cooldown, bond unchanged at %d" % GS.partner_bond)

	# --- Test 3: Tick cooldown to expiry, then text succeeds ---
	GS._tick_cooldowns(cd_remaining)
	assert(not GS.is_on_cooldown("text_partner"), "T3 FAIL: cooldown should have expired after ticking %d minutes" % cd_remaining)
	GS.is_paused = false  # Ensure not paused after advance
	var bond_before_retry: int = GS.partner_bond
	GS.perform_action("text_partner")
	assert(GS.partner_bond > bond_before_retry, "T3 FAIL: partner_bond must increase after cooldown expired (%d -> %d)" % [bond_before_retry, GS.partner_bond])
	print("T3 PASS: cooldown expired, text_partner succeeded, bond %d -> %d" % [bond_before_retry, GS.partner_bond])

	# --- Test 4: Day 1 tutorial bypass (no cooldown set) ---
	GS.reset_game()
	GS.day1_tutorial_stage = "text_partner"
	GS.current_day = 1  # Day 1 -> tutorial active
	GS.tutorial_step = 3  # Must be >= 3 for is_action_allowed
	GS.is_paused = false  # Must be false for is_action_allowed
	GS.action_cooldowns.clear()
	var bond_tut_before: int = GS.partner_bond
	GS.perform_action("text_partner")
	assert(GS.partner_bond > bond_tut_before, "T4 FAIL: partner_bond must increase during tutorial (%d -> %d)" % [bond_tut_before, GS.partner_bond])
	assert(not GS.is_on_cooldown("text_partner"), "T4 FAIL: cooldown must NOT be set during Day 1 tutorial")
	print("T4 PASS: Day 1 tutorial bypass works, no cooldown set, bond %d -> %d" % [bond_tut_before, GS.partner_bond])

	# --- Test 5: Monologue data exists ---
	var en_json := JSON.new()
	var en_file := FileAccess.open("res://data/story_monologues.json", FileAccess.READ)
	assert(en_file != null, "T5 FAIL: Cannot open EN monologues")
	en_json.parse(en_file.get_as_text())
	en_file.close()
	var en_data: Array = en_json.data
	var found_en := false
	for entry in en_data:
		if entry["id"] == "limit_text_partner":
			found_en = true
			assert(entry["speaker"] == "Partner", "T5 FAIL: EN speaker should be 'Partner'")
			assert(entry["variants"].size() >= 2, "T5 FAIL: EN should have at least 2 variants")
			break
	assert(found_en, "T5 FAIL: 'limit_text_partner' not found in EN monologues")

	var id_json := JSON.new()
	var id_file := FileAccess.open("res://data/id/story_monologues.json", FileAccess.READ)
	assert(id_file != null, "T5 FAIL: Cannot open ID monologues")
	id_json.parse(id_file.get_as_text())
	id_file.close()
	var id_data: Array = id_json.data
	var found_id := false
	for entry in id_data:
		if entry["id"] == "limit_text_partner":
			found_id = true
			assert(entry["speaker"] == "Ayang", "T5 FAIL: ID speaker should be 'Ayang'")
			assert(entry["variants"].size() >= 2, "T5 FAIL: ID should have at least 2 variants")
			break
	assert(found_id, "T5 FAIL: 'limit_text_partner' not found in ID monologues")
	print("T5 PASS: limit_text_partner monologue found in both EN and ID files")

	print("TEXT_PARTNER_CD_VERIFY_PASS all_tests=5")
	quit(0)
