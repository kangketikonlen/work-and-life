extends Node

## StoryData
## Loads and caches all story JSON files for both Bahasa Indonesia ("id", default)
## and English ("en"), providing live language switching and lookup helpers.

signal language_changed(lang: String)

var current_lang: String = "id" # Default: Bahasa Indonesia
var _cache: Dictionary = {"en": {}, "id": {}}
var _initialized: bool = false
var _usd_regex: RegEx = null
var _token_regex: RegEx = null

const IDR_RATE := 10000 # $1 = Rp10k -> $25 = Rp250k, $250 = Rp2.5m, $800 = Rp8m, $2000 = Rp20m

const STORY_FILES := [
	"story_intro",
	"story_tutorials",
	"story_events",
	"story_client_pings",
	"story_deploy_narration",
	"story_monologues",
	"story_random_messages",
	"story_partner_replies",
	"story_endings",
	"story_game_overs",
	"story_ui_labels",
	"story_hangouts",
	"story_bosses",
	"story_odd_jobs"
]


func _ready() -> void:
	_initialize()


func _initialize() -> void:
	if _initialized:
		return

	for category in STORY_FILES:
		_load_category("en", "res://data/en/%s.json" % category, category)
		_load_category("id", "res://data/id/%s.json" % category, category)

	_initialized = true


func _load_category(lang: String, path: String, category: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var content = file.get_as_text()
		file.close()
		var json := JSON.new()
		var parse_err := json.parse(content)
		if parse_err != OK:
			push_error("StoryData: Failed to parse %s (line %d): %s" % [path, json.get_error_line(), json.get_error_message()])
		else:
			var parsed = _resolve_money_tokens(json.data, GameState.get_money_tokens())
			if lang == "id":
				parsed = _convert_data_usd_to_idr(parsed)
			_cache[lang][category] = parsed
	else:
		push_error("StoryData: Could not open %s" % path)


func _ensure_usd_regex() -> void:
	if _usd_regex == null:
		_usd_regex = RegEx.new()
		_usd_regex.compile("\\$(\\d{1,3}(?:[.,]\\d{3})+|\\d+)")


func _ensure_token_regex() -> void:
	if _token_regex == null:
		_token_regex = RegEx.new()
		_token_regex.compile("\\{\\$([a-zA-Z0-9_:]+)\\}")


func _resolve_money_tokens_in_str(text: String, tokens: Dictionary, gig_bonus: int = -1, format_localized: bool = false) -> String:
	if not text.contains("{$"):
		return text
	_ensure_token_regex()
	var matches := _token_regex.search_all(text)
	if matches.is_empty():
		return text
	var result := ""
	var last_end := 0
	for m in matches:
		result += text.substr(last_end, m.get_start() - last_end)
		var key: String = m.get_string(1)
		var resolved_val := -1
		var found := false
		if key == "gig_bonus" and gig_bonus >= 0:
			resolved_val = gig_bonus
			found = true
		elif tokens.has(key):
			resolved_val = int(tokens[key])
			found = true
		if found:
			result += format_money(resolved_val) if format_localized else ("$%d" % resolved_val)
		else:
			# Leave unknown/runtime-only tokens intact for later resolution
			result += m.get_string(0)
		last_end = m.get_end()
	result += text.substr(last_end)
	return result


func _resolve_money_tokens(val, tokens: Dictionary, gig_bonus: int = -1):
	if val is String:
		return _resolve_money_tokens_in_str(val, tokens, gig_bonus, false)
	elif val is Array:
		var out: Array = []
		for item in val:
			out.append(_resolve_money_tokens(item, tokens, gig_bonus))
		return out
	elif val is Dictionary:
		var entry_bonus := gig_bonus
		if val.has("accept_gig_payout"):
			entry_bonus = GameState.get_scaled_gig_payout(int(val["accept_gig_payout"]))
		var out: Dictionary = {}
		for k in val.keys():
			out[k] = _resolve_money_tokens(val[k], tokens, entry_bonus)
		return out
	return val


func format_idr_compact(idr: int) -> String:
	var sign_str := "-" if idr < 0 else ""
	var abs_idr := absi(idr)
	if abs_idr >= 1000000000:
		return "%sRp%sb" % [sign_str, _trim_decimal(float(abs_idr) / 1000000000.0)]
	elif abs_idr >= 1000000:
		return "%sRp%sm" % [sign_str, _trim_decimal(float(abs_idr) / 1000000.0)]
	elif abs_idr >= 1000:
		return "%sRp%sk" % [sign_str, _trim_decimal(float(abs_idr) / 1000.0)]
	return "%sRp%d" % [sign_str, abs_idr]


func _trim_decimal(val: float) -> String:
	var s := "%.2f" % val
	while s.contains(".") and (s.ends_with("0") or s.ends_with(".")):
		s = s.substr(0, s.length() - 1)
	return s


func format_money(usd_amount: int) -> String:
	var sign_str := "-" if usd_amount < 0 else ""
	var abs_usd := absi(usd_amount)
	if current_lang != "id":
		return "%s$%d" % [sign_str, abs_usd]
	return "%s%s" % [sign_str, format_idr_compact(abs_usd * IDR_RATE)]


func _convert_usd_str_to_idr(text: String) -> String:
	if not text.contains("$"):
		return text
	_ensure_usd_regex()
	var matches := _usd_regex.search_all(text)
	if matches.is_empty():
		return text
	var result := ""
	var last_end := 0
	for m in matches:
		result += text.substr(last_end, m.get_start() - last_end)
		var raw_num: String = m.get_string(1).replace(".", "").replace(",", "")
		var usd_val: int = int(raw_num)
		result += format_idr_compact(usd_val * IDR_RATE)
		last_end = m.get_end()
	result += text.substr(last_end)
	return result


func localize_currency_in_text(text: String) -> String:
	if current_lang != "id":
		return text
	return _convert_usd_str_to_idr(text)


func _convert_data_usd_to_idr(val):
	if val is String:
		return _convert_usd_str_to_idr(val)
	elif val is Array:
		var out: Array = []
		for item in val:
			out.append(_convert_data_usd_to_idr(item))
		return out
	elif val is Dictionary:
		var out: Dictionary = {}
		for k in val.keys():
			out[k] = _convert_data_usd_to_idr(val[k])
		return out
	return val


func set_language(lang: String) -> void:
	if lang not in ["id", "en"]:
		return
	if current_lang == lang:
		return
	current_lang = lang
	language_changed.emit(current_lang)


func toggle_language() -> String:
	set_language("en" if current_lang == "id" else "id")
	return current_lang


func _get_category_array(category: String, lang: String = "") -> Array:
	if not _initialized:
		_initialize()
	var target_lang := lang if lang != "" else current_lang
	var lang_map: Dictionary = _cache.get(target_lang, {})
	if lang_map.has(category) and lang_map[category] is Array:
		return lang_map[category]
	# Fallback to English
	var en_map: Dictionary = _cache.get("en", {})
	if en_map.has(category) and en_map[category] is Array:
		return en_map[category]
	return []


func get_story(category: String, id: String) -> Dictionary:
	var arr := _get_category_array(category)
	for entry in arr:
		if entry is Dictionary and entry.get("id") == id:
			return entry.duplicate(true)

	# Fallback search in English if ID wasn't found in active language
	if current_lang != "en":
		var en_arr := _get_category_array(category, "en")
		for entry in en_arr:
			if entry is Dictionary and entry.get("id") == id:
				return entry.duplicate(true)

	push_error("StoryData: Entry not found: %s/%s" % [category, id])
	return {}


func get_all_story(category: String) -> Array:
	return _get_category_array(category).duplicate(true)


func has_story(category: String, id: String) -> bool:
	var arr := _get_category_array(category)
	for entry in arr:
		if entry is Dictionary and entry.get("id") == id:
			return true
	if current_lang != "en":
		var en_arr := _get_category_array(category, "en")
		for entry in en_arr:
			if entry is Dictionary and entry.get("id") == id:
				return true
	return false


func tr_ui(id: String, fallback: String = "") -> String:
	var arr := _get_category_array("story_ui_labels")
	for entry in arr:
		if entry is Dictionary and entry.get("id") == id:
			return str(entry.get("text", fallback))
	if current_lang != "en":
		var en_arr := _get_category_array("story_ui_labels", "en")
		for entry in en_arr:
			if entry is Dictionary and entry.get("id") == id:
				return str(entry.get("text", fallback))
	return fallback


func get_random_monologue(action_id: String, avoid_key: String = "") -> Dictionary:
	var entry := get_story("story_monologues", action_id)
	var speaker: String = entry.get("speaker", "MC")
	var mood: String = entry.get("mood", "")
	var color: String = entry.get("color", "#f8f8f2")
	var variants: Array = entry.get("variants", [])
	if variants.is_empty():
		return {"speaker": speaker, "mood": mood, "color": color, "lines": [], "key": ""}

	var candidates: Array = []
	for variant in variants:
		var lines_arr: Array = variant if variant is Array else [str(variant)]
		var key := "|".join(PackedStringArray(lines_arr.map(func(x): return str(x))))
		if variants.size() == 1 or key != avoid_key:
			candidates.append({"lines": lines_arr, "key": key})

	var chosen: Dictionary = candidates[randi() % candidates.size()]
	var runtime_tokens := {
		"active_gig_payout": GameState.get_scaled_gig_payout(GameState.active_gig_payout),
		"current_meal_cost": GameState.get_meal_cost(),
	}
	var resolved_lines: Array = []
	for line in chosen["lines"]:
		resolved_lines.append(_resolve_money_tokens_in_str(str(line), runtime_tokens, -1, true))
	var resolved_mood := _resolve_money_tokens_in_str(mood, runtime_tokens, -1, true)
	return {
		"speaker": speaker,
		"mood": resolved_mood,
		"color": color,
		"lines": resolved_lines,
		"key": chosen["key"]
	}
