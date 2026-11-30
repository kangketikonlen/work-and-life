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
signal level_up_achieved(new_level: int)
signal mastery_level_up(lang_id: String, new_level: int)

# --- CONSTANTS ---
# --- BALANCING MULTIPLIERS ---
# Tweak these to tune the economy. 1.0 = default, 1.5 = +50%, 0.75 = -25%.
# All derived prices below (and every price shown in UI/story text) follow these automatically.
const GIG_CASH_MULTIPLIER := 0.10 # Cash earned from projects/gigs (normal + darknet)
const SIDEQUEST_COST_MULTIPLIER := 1.0 # Cash required by side quests (Mom, Partner's cat, Landlord deal)
const UPGRADE_COST_MULTIPLIER := 1.0 # CPU & RAM upgrade prices
const SHOP_COST_MULTIPLIER := 1.0 # Subscriptions (Netplik/GoTek/AI) + daily buys (meal, coffee, laundry)
const LEARN_COST_MULTIPLIER := 1.0 # Programming language course tuition costs
const ODD_JOB_CASH_MULTIPLIER := 1.0 # Global cash multiplier for Goofy Odd Jobs
const TIME_TICK_MULTIPLIER := 0.75 # Time tick speed (1.0 = default, 0.5 = half speed / slower, 2.0 = 2x faster)

# --- BASE PRICES (before multipliers) ---
const STARTING_CASH := 250
const BASE_INITIAL_GIG_PAYOUT := 450
const BASE_ODD_JOB_PAYOUT := 95 # Base cash value for Odd Jobs (each job scales from this via payout_mult)
const BASE_MOM_QUEST_AMOUNT := 150
const BASE_PARTNER_CAT_AMOUNT := 150
const BASE_LANDLORD_DEAL_COST := 150
const BASE_CPU_RAM_COSTS := [120, 180, 240]
const BASE_NETPLIK_DAILY_COST := 20
const BASE_GOTEK_DAILY_COST := 15
const BASE_AI_SUB_DAILY_COST := 45
const BASE_COFFEE_COST := 10
const BASE_MEAL_COST := 25
const BASE_GOTEK_MEAL_COST := 20
const BASE_LAUNDRY_COST := 20

# --- GIG CONTRACTS (base payouts, GIG_CASH_MULTIPLIER is applied on payout) ---
const DARK_GIG_CONTRACTS := {
	"start_dark_gig": {"payout": 750, "scope": 1.0, "label": "Auto-Bot", "file": "gacha_scalper_bot.py"},
	"start_dark_fuzzer": {"payout": 820, "scope": 1.20, "label": "Firewall Probe", "file": "vault_fuzzer_sim.c"},
	"start_dark_scraper": {"payout": 690, "scope": 1.0, "label": "Stealth Scraper", "file": "phantom_scraper.rb"}
}
const NORMAL_GIG_CONTRACTS := {
	# Tier 1: SQL ($55 course — default learned)
	"start_sql_standard": {"lang": "sql", "variant": "standard", "payout": 290, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "DB / Pipeline Cleanup", "tag_id": "Beresin DB / Pipeline", "types": ["database"], "trust": 4},
	"start_sql_rush": {"lang": "sql", "variant": "rush", "payout": 350, "scope": 1.25, "mono": "search_gig_rush", "tag_en": "Urgent Query Migration", "tag_id": "Migrasi Query Kilat", "types": ["database"], "sanity": -6.0},
	# Tier 2: Go ($60 course)
	"start_go_standard": {"lang": "go", "variant": "standard", "payout": 340, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "Backend API Feature", "tag_id": "Fitur API Backend", "types": ["backend"], "trust": 5},
	"start_go_rush": {"lang": "go", "variant": "rush", "payout": 420, "scope": 1.30, "mono": "search_gig_rush", "tag_en": "Flash-Sale API Sprint", "tag_id": "Sprint API Flash Sale", "types": ["backend"], "sanity": -8.0},
	# Tier 3: GDScript ($65 course)
	"start_gdscript_standard": {"lang": "gdscript", "variant": "standard", "payout": 350, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "Cozy Indie Game Task", "tag_id": "Proyek Game Indie Santai", "types": ["gamedev"], "sanity": 8.0},
	"start_gdscript_rush": {"lang": "gdscript", "variant": "rush", "payout": 430, "scope": 1.25, "mono": "search_gig_rush", "tag_en": "Game Jam Prototype", "tag_id": "Prototipe Game Jam", "types": ["gamedev"], "sanity": -6.0},
	# Tier 4: Python ($75 course)
	"start_python_standard": {"lang": "python", "variant": "standard", "payout": 380, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "Analytics Worker", "tag_id": "Worker Analitik Data", "types": ["data"], "trust": 4},
	"start_python_rush": {"lang": "python", "variant": "rush", "payout": 460, "scope": 1.30, "mono": "search_gig_rush", "tag_en": "ETL Pipeline Crunch", "tag_id": "Kejar Tayang Pipeline ETL", "types": ["data"], "sanity": -8.0},
	# Tier 5: TypeScript / React ($85 course)
	"start_typescript_standard": {"lang": "typescript", "variant": "standard", "payout": 410, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "Web Storefront UI", "tag_id": "UI Web Toko Online", "types": ["frontend"], "trust": 4},
	"start_typescript_rush": {"lang": "typescript", "variant": "rush", "payout": 500, "scope": 1.25, "mono": "search_gig_rush", "tag_en": "Startup App MVP", "tag_id": "Sprint MVP App/UI", "types": ["frontend"], "sanity": -8.0},
	# Tier 6: Kotlin ($95 course)
	"start_kotlin_standard": {"lang": "kotlin", "variant": "standard", "payout": 450, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "Android App Module", "tag_id": "Modul Aplikasi Android", "types": ["mobile"], "trust": 5},
	"start_kotlin_rush": {"lang": "kotlin", "variant": "rush", "payout": 540, "scope": 1.30, "mono": "search_gig_rush", "tag_en": "Courier Tracker Release", "tag_id": "Rilis Kilat Tracker Kurir", "types": ["mobile"], "energy": -10.0},
	# Tier 7: Swift ($105 course)
	"start_swift_standard": {"lang": "swift", "variant": "standard", "payout": 480, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "iOS Widget Retainer", "tag_id": "Retainer Widget iOS", "types": ["ios"], "trust": 6},
	"start_swift_rush": {"lang": "swift", "variant": "rush", "payout": 575, "scope": 1.30, "mono": "search_gig_rush", "tag_en": "App Store Hotfix Sprint", "tag_id": "Hotfix Kilat App Store", "types": ["ios"], "sanity": -10.0},
	# Tier 8: Rust ($120 course)
	"start_rust_standard": {"lang": "rust", "variant": "standard", "payout": 540, "scope": 1.0, "mono": "search_gig_standard", "tag_en": "High-Perf Engine Module", "tag_id": "Modul Engine Performa Tinggi", "types": ["systems"], "trust": 6},
	"start_rust_rush": {"lang": "rust", "variant": "rush", "payout": 620, "scope": 1.35, "mono": "search_gig_rush", "tag_en": "Emergency Systems Patch", "tag_id": "Tambal Darurat Sistem", "types": ["systems"], "energy": -10.0, "sanity": -6.0},
}

# --- EFFECTIVE PRICES (derived, do not edit directly) ---
const MOM_QUEST_AMOUNT := int(round(BASE_MOM_QUEST_AMOUNT * SIDEQUEST_COST_MULTIPLIER))
const PARTNER_CAT_AMOUNT := int(round(BASE_PARTNER_CAT_AMOUNT * SIDEQUEST_COST_MULTIPLIER))
const LANDLORD_DEAL_COST := int(round(BASE_LANDLORD_DEAL_COST * SIDEQUEST_COST_MULTIPLIER))
const CPU_RAM_COSTS := [
	int(round(BASE_CPU_RAM_COSTS[0] * UPGRADE_COST_MULTIPLIER)),
	int(round(BASE_CPU_RAM_COSTS[1] * UPGRADE_COST_MULTIPLIER)),
	int(round(BASE_CPU_RAM_COSTS[2] * UPGRADE_COST_MULTIPLIER))
]
const NETPLIK_DAILY_COST := int(round(BASE_NETPLIK_DAILY_COST * SHOP_COST_MULTIPLIER))
const GOTEK_DAILY_COST := int(round(BASE_GOTEK_DAILY_COST * SHOP_COST_MULTIPLIER))
const AI_SUB_DAILY_COST := int(round(BASE_AI_SUB_DAILY_COST * SHOP_COST_MULTIPLIER))
const COFFEE_COST := int(round(BASE_COFFEE_COST * SHOP_COST_MULTIPLIER))
const MEAL_COST := int(round(BASE_MEAL_COST * SHOP_COST_MULTIPLIER))
const GOTEK_MEAL_COST := int(round(BASE_GOTEK_MEAL_COST * SHOP_COST_MULTIPLIER))
const GOTEK_MEAL_DISCOUNT := MEAL_COST - GOTEK_MEAL_COST
const LAUNDRY_COST := int(round(BASE_LAUNDRY_COST * SHOP_COST_MULTIPLIER))

const MAX_DAYS := 7
const RENT_DUE := 800
const WEEKLY_RENT_STEP := 300 # Rent increases each week in Endless Career mode
const MAX_LANGUAGE_MASTERY := 5
const LANGUAGE_MASTERY_THRESHOLDS := [0, 100, 250, 450, 700]
const MAX_SKILL_TIER := 5
const COURSE_TIER_REQ_COUNT := 2 # Courses needed in Tier N-1 to unlock Tier N
const SHOP_COOLDOWN_MINS := 120 # 2h cooldown between Shop & Subs purchases
const EAT_COOLDOWN_MINS := 120 # 2h cooldown between Eat Meal purchases
const COFFEE_COOLDOWN_MINS := 90 # 1.5h cooldown between Coffee purchases
const LAUNDRY_COOLDOWN_MINS := 180 # 3h cooldown between Laundry purchases
const TEXT_PARTNER_COOLDOWN_MINS := 90 # 1.5h cooldown between Text Partner actions
const MAX_DARK_GIGS_PER_DAY := 1
const MAX_ODD_JOBS_PER_DAY := 2

const SKILL_TREE: Dictionary = {
	# Branch 1: 10x Engineer
	"clean_syntax": {
		"id": "clean_syntax", "branch": "engineer", "tier": 1, "req": "", "active": false,
		"name_en": "Clean Syntax", "name_id": "Sintaks Rapi",
		"desc_en": "-25% IDE typo chance & +15% Code Strike DMG in Boss Battles.",
		"desc_id": "-25% peluang typo IDE & +15% DMG Code Strike di Boss Battle."
	},
	"rubber_duck_lint": {
		"id": "rubber_duck_lint", "branch": "engineer", "tier": 2, "req": "clean_syntax", "active": true, "mp": 14,
		"name_en": "Rubber Duck Lint", "name_id": "Lint Bebek Karet",
		"desc_en": "Active (14 MP): Cleanse debuffs + heavy crit strike. Passive: Fixing bugs costs 0 Energy.",
		"desc_id": "Aktif (14 MP): Bersihkan debuff + crit keras. Pasif: Benerin bug 0 Tenaga."
	},
	"flow_overdrive": {
		"id": "flow_overdrive", "branch": "engineer", "tier": 3, "req": "rubber_duck_lint", "active": true, "mp": 20,
		"name_en": "Flow Overdrive", "name_id": "Flow Overdrive",
		"desc_en": "Active (20 MP): 2x skill damage for 2 turns. Passive: +2 chars/keystroke.",
		"desc_id": "Aktif (20 MP): 2x damage skill selama 2 giliran. Pasif: +2 karakter/ketikan."
	},
	"jit_compiler": {
		"id": "jit_compiler", "branch": "engineer", "tier": 4, "req": "flow_overdrive", "active": false,
		"name_en": "JIT Compiler", "name_id": "Kompiler JIT",
		"desc_en": "+20% Language Mastery XP gained & Code Strike breaks 2 Boss Shields.",
		"desc_id": "+20% XP Mastery Bahasa & Code Strike pecahkan 2 Shield Boss."
	},
	"architect_zen": {
		"id": "architect_zen", "branch": "engineer", "tier": 5, "req": "jit_compiler", "active": true, "mp": 24,
		"name_en": "10x Architect Zen", "name_id": "Zen Arsitek 10x",
		"desc_en": "Active (24 MP): Massive nuke + shatter ALL Shields + +15 HP. Passive: +2 chars/key & -30% typing Energy drain.",
		"desc_id": "Aktif (24 MP): Nuke masif + pecahkan SEMUA Shield + +15 HP. Pasif: +2 kar/ketik & -30% Tenaga ngetik."
	},
	# Branch 2: Smooth Negotiator
	"rate_haggle": {
		"id": "rate_haggle", "branch": "negotiator", "tier": 1, "req": "", "active": false,
		"name_en": "Rate Haggle", "name_id": "Nego Tarif",
		"desc_en": "+12% cash payout on all normal freelance gigs.",
		"desc_id": "+12% bayaran cuan untuk semua proyek freelance normal."
	},
	"scope_freeze": {
		"id": "scope_freeze", "branch": "negotiator", "tier": 2, "req": "rate_haggle", "active": true, "mp": 16,
		"name_en": "Scope Freeze", "name_id": "Bekukan Scope",
		"desc_en": "Active (16 MP): Stun Boss for 1 turn & negate its next attack. Passive: +25% Confidant XP.",
		"desc_id": "Aktif (16 MP): Stun Boss 1 giliran & gagalkan serangan. Pasif: +25% XP Confidant."
	},
	"retainer_magnet": {
		"id": "retainer_magnet", "branch": "negotiator", "tier": 3, "req": "scope_freeze", "active": false,
		"name_en": "Retainer Magnet", "name_id": "Magnet Retainer",
		"desc_en": "+20% all gig payouts & -20% daily subscription renewal costs.",
		"desc_id": "+20% semua bayaran proyek & -20% biaya langganan harian."
	},
	"vip_network": {
		"id": "vip_network", "branch": "negotiator", "tier": 4, "req": "retainer_magnet", "active": false,
		"name_en": "VIP Network", "name_id": "Jaringan VIP",
		"desc_en": "+1 extra Confidant Assist per Boss Battle (3 total) & -15% Course tuition costs.",
		"desc_id": "+1 Bantuan Confidant ekstra di Boss Battle (total 3) & -15% biaya kursus."
	},
	"executive_partner": {
		"id": "executive_partner", "branch": "negotiator", "tier": 5, "req": "vip_network", "active": true, "mp": 20,
		"name_en": "Executive Partner", "name_id": "Mitra Eksekutif",
		"desc_en": "Active (20 MP): 40 DMG + +25 HP + +20 MP + instant bonus cash. Passive: +25% all gig payouts.",
		"desc_id": "Aktif (20 MP): 40 DMG + +25 HP + +20 MP + bonus cuan instan. Pasif: +25% semua bayaran proyek."
	},
	# Branch 3: Shadow Outlaw
	"vpn_ghost": {
		"id": "vpn_ghost", "branch": "outlaw", "tier": 1, "req": "", "active": false,
		"name_en": "VPN Ghost", "name_id": "Hantu VPN",
		"desc_en": "-35% Sanity & Client Trust penalties on Darknet gigs.",
		"desc_id": "-35% penalti Waras & Klien saat ambil proyek Darknet."
	},
	"zero_day_exploit": {
		"id": "zero_day_exploit", "branch": "outlaw", "tier": 2, "req": "vpn_ghost", "active": true, "mp": 18,
		"name_en": "Zero-Day Exploit", "name_id": "Eksploit Zero-Day",
		"desc_en": "Active (18 MP): Piercing dark strike ignoring shields. Passive: +15% Darknet payout.",
		"desc_id": "Aktif (18 MP): Serangan gelap tembus shield. Pasif: +15% bayaran Darknet."
	},
	"root_access": {
		"id": "root_access", "branch": "outlaw", "tier": 3, "req": "zero_day_exploit", "active": true, "mp": 22,
		"name_en": "Root Access", "name_id": "Akses Root",
		"desc_en": "Active (22 MP): Drain Boss HP to restore Energy & Sanity. Passive: +25% Boss Bounty cash.",
		"desc_id": "Aktif (22 MP): Sedot HP Boss jadi Tenaga & Waras. Pasif: +25% bonus cuan Boss."
	},
	"proxy_swarm": {
		"id": "proxy_swarm", "branch": "outlaw", "tier": 4, "req": "root_access", "active": false,
		"name_en": "Proxy Swarm", "name_id": "Gerombolan Proxy",
		"desc_en": "+30% Odd Job & Darknet payouts & Start every Boss Battle with Barrier active.",
		"desc_id": "+30% bayaran Serabutan & Darknet & Mulai tiap Boss Battle dengan Barrier aktif."
	},
	"cyber_singularity": {
		"id": "cyber_singularity", "branch": "outlaw", "tier": 5, "req": "proxy_swarm", "active": true, "mp": 26,
		"name_en": "Cyber Singularity", "name_id": "Singularitas Siber",
		"desc_en": "Active (26 MP): Massive piercing dark nuke + Stun 1t + Vulnerable 2t. Passive: -35% Boss DMG on Darknet & +35% Darknet pay.",
		"desc_id": "Aktif (26 MP): Nuke gelap tembus masif + Stun 1t + Rentan 2t. Pasif: -35% DMG Boss Darknet & +35% cuan Darknet."
	},
}

const LANGUAGE_COMBAT_SKILLS: Dictionary = {
	"sql": {"name": "ROLLBACK;", "mp": 10, "base_dmg": 20, "kind": "cleanse_heal", "desc_en": "Steady hit + cleanse debuffs & +10 HP", "desc_id": "Hit stabil + hapus debuff & +10 HP"},
	"go": {"name": "go func() Barrage", "mp": 12, "base_dmg": 10, "hits": 3, "kind": "multihit", "desc_en": "3 rapid goroutine hits (shreds shields)", "desc_id": "3 serangan goroutine cepat (hancurkan shield)"},
	"gdscript": {"name": "Tween Burst", "mp": 8, "base_dmg": 22, "kind": "mp_refund", "desc_en": "Smooth burst + restores +14 MP", "desc_id": "Ledakan halus + pulihkan +14 MP"},
	"python": {"name": "import hotfix", "mp": 13, "base_dmg": 26, "kind": "high_crit", "desc_en": "50% crit chance for 1.8x DMG", "desc_id": "50% peluang crit 1.8x DMG"},
	"typescript": {"name": "Strict Typecheck", "mp": 14, "base_dmg": 24, "kind": "break_vuln", "desc_en": "Shatters shield + Vulnerable (+35% DMG, 2t)", "desc_id": "Pecahkan shield + Rentan (+35% DMG, 2t)"},
	"kotlin": {"name": "Coroutine Rush", "mp": 15, "base_dmg": 30, "kind": "haste", "desc_en": "Heavy strike + Haste (+40% next attack)", "desc_id": "Serangan berat + Haste (+40% serangan berikutnya)"},
	"swift": {"name": "Memory Guard", "mp": 14, "base_dmg": 24, "kind": "shield_self", "desc_en": "Hit + Barrier blocking next boss attack", "desc_id": "Serang + Barrier tahan serangan boss berikutnya"},
	"rust": {"name": "Borrow Checker", "mp": 18, "base_dmg": 40, "kind": "pierce_nuke", "desc_en": "Massive armor-piercing nuke + Counter", "desc_id": "Nuke tembus armor besar + Counter"},
}

const MAX_BOSS_LOSS_STREAK := 3 # Losing 3 boss battles in a row on a project cancels it
const SECONDS_PER_5_MINS := 1.0 # 1 real second = 5 in-game minutes
const MOM_QUEST_DEADLINE_DAY := 4
const PARTNER_CAT_DEADLINE_DAY := 4
const VIP_BOUNTY_TARGET := 2
const VIP_BOUNTY_REWARD := 500
const VIP_BOUNTY_DEADLINE_DAY := 6
const LANDLORD_RENT_DISCOUNT := 200
const LANDLORD_DEAL_DEADLINE_DAY := 7
const MAX_CPU_RAM_LEVEL := 3
const PROGRAMMING_COURSES: Array[Dictionary] = [
	# Tier 1 — Starter Stack (open from Day 1; cheapest auto-learned by default)
	{"id": "sql", "tier": 1, "name": "SQL", "short": "SQL", "ext": ".sql", "gig_type": "database", "accent": "#50FA7B", "tag_en": "Database & Pipelines", "tag_id": "Database & Pipeline", "base_cash": 45, "energy_cost": 10.0, "time_cost": 40},
	{"id": "gdscript", "tier": 1, "name": "GDScript", "short": "GDScript", "ext": ".gd", "gig_type": "gamedev", "accent": "#7CD8FF", "tag_en": "Indie Game Dev", "tag_id": "Indie Game Dev", "base_cash": 68, "energy_cost": 12.0, "time_cost": 45},
	{"id": "go", "tier": 1, "name": "Go", "short": "Go", "ext": ".go", "gig_type": "backend", "accent": "#00ADD8", "tag_en": "Backend & REST APIs", "tag_id": "Backend & REST API", "base_cash": 115, "energy_cost": 12.0, "time_cost": 45},
	# Tier 2 — Pro Stack (requires 2 Tier 1 courses learned)
	{"id": "python", "tier": 2, "name": "Python", "short": "Python", "ext": ".py", "gig_type": "data", "accent": "#FFD43B", "tag_en": "Data & Automation", "tag_id": "Data & Otomasi", "base_cash": 175, "energy_cost": 13.0, "time_cost": 50},
	{"id": "typescript", "tier": 2, "name": "TypeScript / React", "short": "TS/React", "ext": ".tsx", "gig_type": "frontend", "accent": "#61DAFB", "tag_en": "Frontend & Web UI", "tag_id": "Frontend & Web UI", "base_cash": 240, "energy_cost": 14.0, "time_cost": 55},
	{"id": "kotlin", "tier": 2, "name": "Kotlin", "short": "Kotlin", "ext": ".kt", "gig_type": "mobile", "accent": "#C59BFF", "tag_en": "Android Mobile Apps", "tag_id": "Aplikasi Android", "base_cash": 335, "energy_cost": 15.0, "time_cost": 60},
	# Tier 3 — Elite Stack (requires 2 Tier 2 courses learned)
	{"id": "swift", "tier": 3, "name": "Swift", "short": "Swift", "ext": ".swift", "gig_type": "ios", "accent": "#FF85B8", "tag_en": "iOS & Native Widgets", "tag_id": "iOS & Widget Native", "base_cash": 470, "energy_cost": 16.0, "time_cost": 65},
	{"id": "rust", "tier": 3, "name": "Rust", "short": "Rust", "ext": ".rs", "gig_type": "systems", "accent": "#FF7940", "tag_en": "Systems & Performance", "tag_id": "Sistem & Performa", "base_cash": 640, "energy_cost": 18.0, "time_cost": 75},
]
const CONFIDANT_IDS := ["mom", "raka", "girlfriend", "client", "hacker"]
const BASE_CONFIDANT_IDS := ["mom", "raka", "girlfriend", "client"]
const CONFIDANT_MAX_RANK := 5
const CONFIDANT_RANK_THRESHOLDS := [0, 100, 200, 300, 400] # Rank 1..5 (400+ = MAX)
const CONFIDANT_MAX_XP := 450
const HANGOUT_TIME_COST := 60
const HANGOUT_ENERGY_COST := 8.0

# --- CALENDAR & FLOW STATE ---
var current_week: int = 1
var career_day: int = 1
var current_day: int = 1
var hour: int = 8
var minute: int = 30
var is_paused: bool = true
var is_hangout_mode: bool = false
var is_boss_battle_mode: bool = false
var is_deploy_pending: bool = false
var is_popup_active: bool = false
var weekly_rent_ready: bool = false
var tutorial_step: int = 0 # 0=Intro, 1=GigTut, 2=MomTut, 3=LiveGameplay
var day1_tutorial_stage: String = "work" # work -> laundry -> eat -> text_partner -> sleep -> done

# --- SURVIVAL METERS (0.0 to 100.0) ---
var cash: int = STARTING_CASH
var energy: float = 85.0
var hunger: float = 80.0
var hygiene: float = 90.0
var sanity: float = 85.0

# --- RELATIONSHIPS (0 to 100) ---
var client_trust: int = 60
var partner_bond: int = 65
var friend_bond: int = 60
var mom_bond: int = 70
var hacker_bond: int = 55
var hacker_unlocked: bool = false

# --- SOCIAL LINK CONFIDANTS & HANGOUT STATE ---
const RHYTHM_SPEED_STEPS: Array[float] = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0]
var rhythm_scroll_speed: float = 1.0
var confidant_xp: Dictionary = {"mom": 0, "raka": 0, "girlfriend": 0, "client": 0, "hacker": 0}
var confidant_encountered: Dictionary = {"mom": false, "raka": false, "girlfriend": false, "client": false, "hacker": false}
var confidant_maxed_seen: Dictionary = {"mom": false, "raka": false, "girlfriend": false, "client": false, "hacker": false}
var hangout_used_today: bool = false
var pending_hangout_confidant: String = ""
var pending_arcana_event: Dictionary = {}
var pending_hangout_outcome: Dictionary = {}

# --- DESKTOP SNAPSHOT PERSISTENCE (DesktopMain <-> HangoutScene) ---
var desktop_ide_snapshot: Dictionary = {}
var desktop_chat_log: Array[String] = []
var desktop_story_snapshot: Dictionary = {}

# --- GIG & LEDGER TRACKING ---
var daily_income_earned: int = 0
var daily_expenses_spent: int = 0
var active_gig_number: int = 1
var active_gig_payout: int = BASE_INITIAL_GIG_PAYOUT
var active_gig_scope_multiplier: float = 1.0
var active_gig_is_dark: bool = false
var active_gig_is_rush: bool = false
var active_gig_language: String = "sql"
var active_gig_deployed: bool = false
var active_gig_type: String = "backend"
var active_gig_client_id: String = "Pak Hendra (PT KilatPay)"
var active_gig_client_en: String = "Hendra (KilatPay)"
var dark_gigs_completed: int = 0
var _last_gig_board_id: String = ""
var _last_dark_board_id: String = ""
var _last_odd_job_pair: String = ""
var _last_partner_reply_id: String = ""
var _used_pings_this_gig: Array[String] = []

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
var learned_languages: Array[String] = []

# --- COOLDOWNS & DAILY LIMITS ---
var action_cooldowns: Dictionary = {} # key -> remaining in-game minutes ("shop", "eat", "drink_coffee", "laundry", "text_partner")
var dark_gigs_today: int = 0
var odd_jobs_today: int = 0

# --- RPG PROGRESSION (LEVEL, SKILL TREE, MASTERY, BOSS BATTLES) ---
var dev_level: int = 1
var dev_xp: int = 0
var skill_points: int = 0
var unlocked_skills: Array[String] = []
var language_mastery_xp: Dictionary = {}
var bosses_defeated: int = 0
var active_gig_boss_losses: int = 0
var _last_boss_id: String = ""
var pending_boss_battle: Dictionary = {}
var pending_boss_outcome: Dictionary = {}
var pending_ending: String = ""
var game_over_reason: String = ""
var is_vn_active: bool = false
var last_monologue: String = ""
var _last_monologue_by_action: Dictionary = {}
var _low_warnings_latched: Dictionary = {}

var _time_accumulator: float = 0.0


func _process(delta: float) -> void:
	if is_paused or is_hangout_mode or is_boss_battle_mode or weekly_rent_ready or current_day > MAX_DAYS or pending_ending != "" or game_over_reason != "":
		return

	_time_accumulator += delta * maxf(0.01, TIME_TICK_MULTIPLIER)
	if _time_accumulator >= SECONDS_PER_5_MINS:
		_time_accumulator -= SECONDS_PER_5_MINS
		if has_netplik_sub:
			sanity = clampf(sanity + 1.0, 0.0, 100.0)
			stats_changed.emit()
		advance_minutes(5)
		live_tick_processed.emit()


func _ready() -> void:
	_ensure_default_learned_language()
	_init_language_mastery_map()


func _init_language_mastery_map() -> void:
	for c in PROGRAMMING_COURSES:
		var cid: String = c["id"]
		if not language_mastery_xp.has(cid):
			language_mastery_xp[cid] = 0


func _ensure_default_learned_language() -> void:
	var default_lang := get_default_learned_language()
	if default_lang != "" and not learned_languages.has(default_lang):
		learned_languages.insert(0, default_lang)
	if active_gig_language == "":
		active_gig_language = default_lang


func reset_game() -> void:
	current_week = 1
	career_day = 1
	current_day = 1
	hour = 8
	minute = 30
	is_paused = true
	is_hangout_mode = false
	is_boss_battle_mode = false
	is_deploy_pending = false
	is_popup_active = false
	weekly_rent_ready = false
	tutorial_step = 0
	day1_tutorial_stage = "work"

	cash = STARTING_CASH
	energy = 85.0
	hunger = 80.0
	hygiene = 90.0
	sanity = 85.0

	client_trust = 60
	partner_bond = 65
	friend_bond = 60
	mom_bond = 70
	hacker_bond = 55
	hacker_unlocked = false

	confidant_xp = {"mom": 0, "raka": 0, "girlfriend": 0, "client": 0, "hacker": 0}
	confidant_encountered = {"mom": false, "raka": false, "girlfriend": false, "client": false, "hacker": false}
	confidant_maxed_seen = {"mom": false, "raka": false, "girlfriend": false, "client": false, "hacker": false}
	hangout_used_today = false
	pending_hangout_confidant = ""
	pending_arcana_event.clear()
	pending_hangout_outcome.clear()
	desktop_ide_snapshot.clear()
	desktop_chat_log.clear()
	desktop_story_snapshot.clear()

	daily_income_earned = 0
	daily_expenses_spent = 0
	active_gig_number = 1
	active_gig_payout = BASE_INITIAL_GIG_PAYOUT
	active_gig_scope_multiplier = 1.0
	active_gig_is_dark = false
	active_gig_is_rush = false
	active_gig_language = get_default_learned_language()
	active_gig_deployed = false
	active_gig_type = "backend"
	active_gig_client_id = "Pak Hendra (PT KilatPay)"
	active_gig_client_en = "Hendra (KilatPay)"
	dark_gigs_completed = 0
	_last_gig_board_id = ""
	_last_dark_board_id = ""
	_last_odd_job_pair = ""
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
	action_cooldowns.clear()
	dark_gigs_today = 0
	odd_jobs_today = 0
	learned_languages.clear()
	_ensure_default_learned_language()
	dev_level = 1
	dev_xp = 0
	skill_points = 0
	unlocked_skills.clear()
	language_mastery_xp.clear()
	_init_language_mastery_map()
	bosses_defeated = 0
	active_gig_boss_losses = 0
	_last_boss_id = ""
	pending_boss_battle.clear()
	pending_boss_outcome.clear()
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
	is_paused = is_hangout_mode or is_popup_active or is_deploy_pending or tutorial_step < 3 or pending_ending != "" or game_over_reason != ""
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


func start_new_gig(payout: int = BASE_INITIAL_GIG_PAYOUT, scope_mult: float = 1.0, is_dark: bool = false, lang_id: String = "", is_rush: bool = false) -> void:
	active_gig_number += 1
	active_gig_payout = payout
	active_gig_scope_multiplier = scope_mult
	active_gig_is_dark = is_dark
	active_gig_is_rush = is_rush or scope_mult > 1.05
	if lang_id != "":
		active_gig_language = lang_id
	active_gig_deployed = false
	active_gig_boss_losses = 0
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
	var event_data := build_learned_gig_board_event()
	client_interruption_triggered.emit(event_data)


func build_learned_gig_board_event() -> Dictionary:
	_ensure_default_learned_language()
	var std_flags: Array[String] = []
	var rush_flags: Array[String] = []
	for flag in NORMAL_GIG_CONTRACTS.keys():
		var cfg: Dictionary = NORMAL_GIG_CONTRACTS[flag]
		if learned_languages.has(cfg["lang"]):
			if cfg.get("variant", "standard") == "rush":
				rush_flags.append(flag)
			else:
				std_flags.append(flag)

	var accept_flag: String = ""
	var decline_flag: String = ""
	if learned_languages.size() <= 1:
		accept_flag = std_flags[0] if not std_flags.is_empty() else ""
		decline_flag = rush_flags[0] if not rush_flags.is_empty() else accept_flag
	else:
		# Build all pairs where Standard and Rush come from two different learned languages
		var pairs: Array = []
		for sf in std_flags:
			var s_lang: String = NORMAL_GIG_CONTRACTS[sf]["lang"]
			for rf in rush_flags:
				var r_lang: String = NORMAL_GIG_CONTRACTS[rf]["lang"]
				if s_lang != r_lang:
					pairs.append([sf, rf])
		var filtered: Array = []
		for p in pairs:
			var key := "%s|%s" % [p[0], p[1]]
			if key != _last_gig_board_id:
				filtered.append(p)
		if filtered.is_empty():
			filtered = pairs
		var chosen: Array = filtered[randi() % filtered.size()]
		accept_flag = chosen[0]
		decline_flag = chosen[1]
		_last_gig_board_id = "%s|%s" % [accept_flag, decline_flag]

	var acc_cfg: Dictionary = NORMAL_GIG_CONTRACTS[accept_flag]
	var dec_cfg: Dictionary = NORMAL_GIG_CONTRACTS[decline_flag]
	var msg_key := "gig_board_msg_single" if learned_languages.size() <= 1 else "gig_board_msg_multi"
	var msg_fallback := (
		"Two contracts matching your learned stack just dropped! Learn more languages to unlock higher-paying gigs:"
		if learned_languages.size() <= 1
		else "Fresh contracts matching your learned languages just dropped! Pick your next client task:"
	)

	var ev := {
		"id": "gig_search_dynamic",
		"sender": StoryData.tr_ui("gig_board_sender", "GigFlow Job Board"),
		"message": StoryData.tr_ui(msg_key, msg_fallback),
		"accept_label": _format_gig_choice_label(acc_cfg),
		"decline_label": _format_gig_choice_label(dec_cfg),
		"accept_flag": accept_flag,
		"decline_flag": decline_flag,
		"closable": true,
		"time_cost": 0,
	}
	if acc_cfg.has("sanity"):
		ev["accept_sanity"] = float(acc_cfg["sanity"])
	if acc_cfg.has("energy"):
		ev["accept_energy"] = float(acc_cfg["energy"])
	if acc_cfg.has("trust"):
		ev["accept_trust"] = int(acc_cfg["trust"])
	if dec_cfg.has("sanity"):
		ev["decline_sanity"] = float(dec_cfg["sanity"])
	if dec_cfg.has("energy"):
		ev["decline_energy"] = float(dec_cfg["energy"])
	if dec_cfg.has("trust"):
		ev["decline_trust"] = int(dec_cfg["trust"])
	return ev


func _format_gig_choice_label(cfg: Dictionary) -> String:
	var course := get_programming_course(cfg["lang"])
	var lang_short: String = course.get("short", str(cfg["lang"]).to_upper())
	var title: String = cfg["tag_id"] if StoryData.current_lang == "id" else cfg["tag_en"]
	var scaled_pay := get_scaled_gig_payout(int(round(float(cfg["payout"]) * get_week_payout_multiplier())))
	var pay_word := "cuan" if StoryData.current_lang == "id" else "payout"
	var details: Array[String] = ["+$%d %s" % [scaled_pay, pay_word]]

	var scope_pct := int(round((float(cfg["scope"]) - 1.0) * 100.0))
	if scope_pct > 0:
		details.append(StoryData.tr_ui("gig_scope_pct", "+%d%% scope") % scope_pct)
	else:
		details.append(StoryData.tr_ui("gig_scope_normal", "normal scope"))

	if cfg.has("trust"):
		var t := int(cfg["trust"])
		details.append("%s%d {icon:bond_client}" % ["+" if t >= 0 else "", t])
	if cfg.has("sanity"):
		var s := int(cfg["sanity"])
		details.append("%s%d {icon:stat_sanity}" % ["+" if s >= 0 else "", s])
	if cfg.has("energy"):
		var e := int(cfg["energy"])
		details.append("%s%d {icon:stat_energy}" % ["+" if e >= 0 else "", e])

	var raw := "[%s] %s (%s)" % [lang_short, title, ", ".join(PackedStringArray(details))]
	return StoryData.localize_currency_in_text(raw)


func search_dark_gig() -> void:
	if is_paused or tutorial_step < 3 or is_day1_tutorial_active() or not active_gig_deployed:
		return
	if dark_gigs_today >= MAX_DARK_GIGS_PER_DAY:
		trigger_limit_bubble("limit_dark_gig")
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
	var event_data: Dictionary = StoryData.get_story("story_client_pings", pick_id)
	event_data["closable"] = true
	client_interruption_triggered.emit(event_data)


## Applies BASE_ODD_JOB_PAYOUT, ODD_JOB_CASH_MULTIPLIER, and Proxy Swarm passive to an odd job entry.
func get_scaled_odd_job_payout(job: Dictionary) -> int:
	var raw_base := float(job.get("base_cash", BASE_ODD_JOB_PAYOUT)) * float(job.get("payout_mult", 1.0))
	if has_skill("proxy_swarm"):
		raw_base *= 1.30
	return maxi(1, int(round(raw_base * ODD_JOB_CASH_MULTIPLIER)))


func get_odd_jobs_roster() -> Array:
	var roster: Array = StoryData.get_all_story("story_odd_jobs")
	if not roster.is_empty():
		return roster
	return [{
		"id": "odd_boba_mascot",
		"title": "Giant Boba Cup Mall Mascot",
		"sender": "BobaBoom Promo",
		"payout_mult": 1.0,
		"hygiene_cost": 26,
		"hunger_cost": 20,
		"energy_cost": 4,
		"time_cost": 60,
		"result_msg": "Danced in a giant foam boba suit for an hour—paid +$%d!"
	}]


func search_odd_job() -> void:
	if is_paused or tutorial_step < 3 or is_day1_tutorial_active() or is_vn_active or is_popup_active or is_deploy_pending:
		return
	if odd_jobs_today >= MAX_ODD_JOBS_PER_DAY:
		trigger_limit_bubble("limit_odd_job")
		return

	is_paused = true
	var event_data := build_odd_job_board_event()
	client_interruption_triggered.emit(event_data)


func build_odd_job_board_event() -> Dictionary:
	var roster := get_odd_jobs_roster()
	var job_a: Dictionary = roster[0]
	var job_b: Dictionary = roster[0]

	if roster.size() >= 2:
		var pairs: Array = []
		for i in range(roster.size()):
			for j in range(i + 1, roster.size()):
				pairs.append([roster[i], roster[j]])
		var filtered: Array = []
		for p in pairs:
			var key := "%s|%s" % [p[0].get("id", ""), p[1].get("id", "")]
			if key != _last_odd_job_pair:
				filtered.append(p)
		if filtered.is_empty():
			filtered = pairs
		var chosen: Array = filtered[randi() % filtered.size()]
		job_a = chosen[0]
		job_b = chosen[1]
		_last_odd_job_pair = "%s|%s" % [job_a.get("id", ""), job_b.get("id", "")]

	var pay_a := get_scaled_odd_job_payout(job_a)
	var pay_b := get_scaled_odd_job_payout(job_b)

	return {
		"id": "odd_job_board",
		"sender": StoryData.tr_ui("odd_job_board_sender", "Goofy Odd Jobs Board"),
		"message": StoryData.tr_ui("odd_job_board_msg", "Need fast cash without touching code? Pick a weird neighborhood hustle! (Drains Hygiene & Hunger, grants 0 XP)"),
		"accept_label": _format_odd_job_choice_label(job_a, pay_a),
		"decline_label": _format_odd_job_choice_label(job_b, pay_b),
		"accept_cash": pay_a,
		"accept_hygiene": -float(job_a.get("hygiene_cost", 24)),
		"accept_hunger": -float(job_a.get("hunger_cost", 20)),
		"accept_energy": -float(job_a.get("energy_cost", 4)),
		"accept_time_cost": int(job_a.get("time_cost", 55)),
		"accept_odd_job_sender": str(job_a.get("sender", "Odd Job")),
		"accept_odd_job_msg": str(job_a.get("result_msg", "Job done! +$%d")),
		"decline_cash": pay_b,
		"decline_hygiene": -float(job_b.get("hygiene_cost", 24)),
		"decline_hunger": -float(job_b.get("hunger_cost", 20)),
		"decline_energy": -float(job_b.get("energy_cost", 4)),
		"decline_time_cost": int(job_b.get("time_cost", 55)),
		"decline_odd_job_sender": str(job_b.get("sender", "Odd Job")),
		"decline_odd_job_msg": str(job_b.get("result_msg", "Job done! +$%d")),
		"closable": true,
		"time_cost": 0,
	}


func _format_odd_job_choice_label(job: Dictionary, scaled_pay: int) -> String:
	var title: String = str(job.get("title", "Odd Job"))
	var hyg := int(job.get("hygiene_cost", 24))
	var hng := int(job.get("hunger_cost", 20))
	var nrg := int(job.get("energy_cost", 4))
	var mins := int(job.get("time_cost", 55))
	var raw := "%s (+$%d, -%d {icon:stat_hygiene}, -%d {icon:stat_hunger}, -%d {icon:stat_energy}, %dm, 0 XP)" % [
		title, scaled_pay, hyg, hng, nrg, mins
	]
	return StoryData.localize_currency_in_text(raw)


func get_meal_cost() -> int:
	return GOTEK_MEAL_COST if has_gotek_sub else MEAL_COST


func get_chars_per_keystroke() -> int:
	var chars := 2 + cpu_ram_level
	if has_skill("flow_overdrive"):
		chars += 2
	if has_skill("architect_zen"):
		chars += 2
	if not active_gig_is_dark and active_gig_language != "":
		var m_lv := get_language_mastery_level(active_gig_language)
		if m_lv >= 5:
			chars += 2
		elif m_lv >= 3:
			chars += 1
	return chars


# --- COOLDOWNS & DAILY LIMIT HELPERS ---

func get_cooldown_remaining(key: String) -> int:
	return maxi(0, int(action_cooldowns.get(key, 0)))


func is_on_cooldown(key: String) -> bool:
	return get_cooldown_remaining(key) > 0


func set_cooldown(key: String, mins: int) -> void:
	if mins > 0:
		action_cooldowns[key] = mins


func _tick_cooldowns(mins: int) -> void:
	if mins <= 0 or action_cooldowns.is_empty():
		return
	var to_erase: Array[String] = []
	for k in action_cooldowns.keys():
		var rem: int = int(action_cooldowns[k]) - mins
		if rem <= 0:
			to_erase.append(str(k))
		else:
			action_cooldowns[k] = rem
	for k in to_erase:
		action_cooldowns.erase(k)


func get_dark_gigs_remaining_today() -> int:
	return maxi(0, MAX_DARK_GIGS_PER_DAY - dark_gigs_today)


func get_odd_jobs_remaining_today() -> int:
	return maxi(0, MAX_ODD_JOBS_PER_DAY - odd_jobs_today)


func trigger_limit_bubble(limit_id: String) -> void:
	if is_vn_active or is_popup_active or is_deploy_pending or pending_ending != "" or game_over_reason != "":
		return
	trigger_action_monologue(limit_id)


func get_ai_chars_per_tick() -> int:
	return 3 + (cpu_ram_level * 2)


func get_next_cpu_ram_cost() -> int:
	if cpu_ram_level >= MAX_CPU_RAM_LEVEL:
		return 0
	return CPU_RAM_COSTS[cpu_ram_level]


func get_sorted_programming_courses() -> Array[Dictionary]:
	var sorted: Array[Dictionary] = []
	for c in PROGRAMMING_COURSES:
		sorted.append(c)
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ta := int(a.get("tier", 1))
		var tb := int(b.get("tier", 1))
		if ta != tb:
			return ta < tb
		return int(a["base_cash"]) < int(b["base_cash"])
	)
	return sorted


func get_learned_count_in_tier(tier: int) -> int:
	var count := 0
	for c in PROGRAMMING_COURSES:
		if int(c.get("tier", 1)) == tier and is_language_learned(str(c["id"])):
			count += 1
	return count


func is_course_tier_unlocked(tier: int) -> bool:
	if tier <= 1:
		return true
	return get_learned_count_in_tier(tier - 1) >= COURSE_TIER_REQ_COUNT


func get_course_lock_reason(course_id: String) -> String:
	var c := get_programming_course(course_id)
	if c.is_empty():
		return ""
	var tier := int(c.get("tier", 1))
	if is_course_tier_unlocked(tier):
		return ""
	var have := get_learned_count_in_tier(tier - 1)
	return StoryData.tr_ui("learn_tier_locked", "LOCKED — Learn %d Tier %d courses first (%d/%d)") % [
		COURSE_TIER_REQ_COUNT, tier - 1, have, COURSE_TIER_REQ_COUNT
	]


func get_default_learned_language() -> String:
	var sorted := get_sorted_programming_courses()
	if sorted.is_empty():
		return ""
	return str(sorted[0]["id"])


func get_learned_gig_types() -> Array[String]:
	_ensure_default_learned_language()
	var types: Array[String] = []
	for cid in learned_languages:
		var c := get_programming_course(cid)
		if not c.is_empty() and c.has("gig_type"):
			var gt := str(c["gig_type"])
			if not types.has(gt):
				types.append(gt)
	return types


func get_course_gig_payout_range(course_id: String) -> Vector2i:
	var min_pay := -1
	var max_pay := -1
	for cfg in NORMAL_GIG_CONTRACTS.values():
		if cfg["lang"] == course_id:
			var p := get_scaled_gig_payout(int(round(float(cfg["payout"]) * get_week_payout_multiplier())))
			if min_pay < 0 or p < min_pay:
				min_pay = p
			if max_pay < 0 or p > max_pay:
				max_pay = p
	return Vector2i(maxi(0, min_pay), maxi(0, max_pay))


func get_programming_course(course_id: String) -> Dictionary:
	for c in PROGRAMMING_COURSES:
		if c["id"] == course_id:
			return c
	return {}


func get_course_cost(course_id: String) -> int:
	var c := get_programming_course(course_id)
	if c.is_empty():
		return 0
	var raw := float(c["base_cash"]) * LEARN_COST_MULTIPLIER
	if has_skill("vip_network"):
		raw *= 0.85
	return maxi(1, int(round(raw)))


func is_language_learned(course_id: String) -> bool:
	return learned_languages.has(course_id)


func can_learn_language(course_id: String, ignore_pause: bool = false) -> bool:
	if tutorial_step < 3 or is_day1_tutorial_active() or is_vn_active or is_popup_active or is_deploy_pending:
		return false
	if is_paused and not ignore_pause:
		return false
	if is_language_learned(course_id):
		return false
	var c := get_programming_course(course_id)
	if c.is_empty():
		return false
	if not is_course_tier_unlocked(int(c.get("tier", 1))):
		return false
	return cash >= get_course_cost(course_id) and energy >= float(c["energy_cost"])


func learn_language(course_id: String) -> bool:
	if not can_learn_language(course_id, false):
		return false
	var c := get_programming_course(course_id)
	var cost := get_course_cost(course_id)
	var energy_cost := float(c["energy_cost"])
	var time_cost := int(c["time_cost"])
	cash -= cost
	daily_expenses_spent += cost
	energy = clampf(energy - energy_cost, 0.0, 100.0)
	learned_languages.append(course_id)
	_init_language_mastery_map()
	var sender := "CodeAcademy" if StoryData.current_lang == "en" else "KelasKoding"
	var msg := StoryData.tr_ui("learn_msg_done", "Course complete! Learned %s (-$%d, %dm).") % [c["name"], cost, time_cost]
	send_ambient_message(sender, msg)
	grant_dev_xp(45)
	advance_minutes(time_cost)
	stats_changed.emit()
	return true


# --- RPG PROGRESSION: LEVEL, SKILL TREE, LANGUAGE MASTERY, BOSS BATTLES ---

func get_career_rank_title() -> String:
	if StoryData.current_lang == "id":
		if dev_level >= 12:
			return "Legenda Indie"
		elif dev_level >= 9:
			return "Arsitek Staff"
		elif dev_level >= 6:
			return "Dev Senior"
		elif dev_level >= 3:
			return "Kontraktor Mid"
		return "Freelancer Junior"
	if dev_level >= 12:
		return "Indie Legend"
	elif dev_level >= 9:
		return "Staff Architect"
	elif dev_level >= 6:
		return "Senior Dev"
	elif dev_level >= 3:
		return "Mid Contractor"
	return "Junior Freelancer"


func get_xp_for_next_level() -> int:
	return 100 + (dev_level - 1) * 45


func grant_dev_xp(amount: int) -> bool:
	if amount <= 0:
		return false
	dev_xp += amount
	var leveled := false
	while dev_xp >= get_xp_for_next_level():
		dev_xp -= get_xp_for_next_level()
		dev_level += 1
		skill_points += 1
		leveled = true
		level_up_achieved.emit(dev_level)
		var sender := "Career RPG" if StoryData.current_lang == "en" else "Level Naik!"
		var msg := (
			"LEVEL UP! You reached Lv.%d (%s)! +1 Skill Point (SP: %d)."
			if StoryData.current_lang == "en"
			else "LEVEL UP! Naik ke Lv.%d (%s)! +1 Skill Point (SP: %d)."
		) % [dev_level, get_career_rank_title(), skill_points]
		send_ambient_message(sender, msg)
	stats_changed.emit()
	return leveled


func has_skill(skill_id: String) -> bool:
	return unlocked_skills.has(skill_id)


func can_unlock_skill(skill_id: String) -> bool:
	if not SKILL_TREE.has(skill_id) or has_skill(skill_id) or skill_points <= 0:
		return false
	if int(SKILL_TREE[skill_id].get("tier", 1)) > MAX_SKILL_TIER:
		return false
	var req: String = str(SKILL_TREE[skill_id].get("req", ""))
	if req != "" and not has_skill(req):
		return false
	return true


func unlock_skill(skill_id: String) -> bool:
	if not can_unlock_skill(skill_id):
		return false
	skill_points -= 1
	unlocked_skills.append(skill_id)
	var sk: Dictionary = SKILL_TREE[skill_id]
	var sk_name: String = sk["name_id"] if StoryData.current_lang == "id" else sk["name_en"]
	send_ambient_message(
		"Skill Tree",
		("Unlocked skill: %s!" if StoryData.current_lang == "en" else "Skill terbuka: %s!") % sk_name
	)
	stats_changed.emit()
	return true


func get_active_tree_skills() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sid in unlocked_skills:
		if SKILL_TREE.has(sid) and bool(SKILL_TREE[sid].get("active", false)):
			out.append(SKILL_TREE[sid])
	return out


func get_language_mastery_xp(lang_id: String) -> int:
	return int(language_mastery_xp.get(lang_id, 0))


func get_language_mastery_level(lang_id: String) -> int:
	var xp := get_language_mastery_xp(lang_id)
	var lv := 1
	for i in range(LANGUAGE_MASTERY_THRESHOLDS.size()):
		if xp >= LANGUAGE_MASTERY_THRESHOLDS[i]:
			lv = i + 1
	return clampi(lv, 1, MAX_LANGUAGE_MASTERY)


func get_language_mastery_progress(lang_id: String) -> Dictionary:
	var xp := get_language_mastery_xp(lang_id)
	var lv := get_language_mastery_level(lang_id)
	if lv >= MAX_LANGUAGE_MASTERY:
		var cap: int = LANGUAGE_MASTERY_THRESHOLDS[MAX_LANGUAGE_MASTERY - 1]
		return {"level": lv, "xp": xp, "cur": cap, "need": cap, "ratio": 1.0}
	var floor_xp: int = LANGUAGE_MASTERY_THRESHOLDS[lv - 1]
	var next_xp: int = LANGUAGE_MASTERY_THRESHOLDS[lv]
	var span := maxi(1, next_xp - floor_xp)
	return {
		"level": lv,
		"xp": xp,
		"cur": xp - floor_xp,
		"need": span,
		"ratio": clampf(float(xp - floor_xp) / float(span), 0.0, 1.0)
	}


func grant_language_mastery_xp(lang_id: String, amount: int) -> bool:
	if lang_id == "" or amount <= 0 or not is_language_learned(lang_id):
		return false
	_init_language_mastery_map()
	var old_lv := get_language_mastery_level(lang_id)
	var final_amt := int(round(float(amount) * (1.20 if has_skill("jit_compiler") else 1.0)))
	var cap: int = LANGUAGE_MASTERY_THRESHOLDS[MAX_LANGUAGE_MASTERY - 1]
	language_mastery_xp[lang_id] = mini(cap, get_language_mastery_xp(lang_id) + final_amt)
	var new_lv := get_language_mastery_level(lang_id)
	if new_lv > old_lv:
		mastery_level_up.emit(lang_id, new_lv)
		var c := get_programming_course(lang_id)
		var cname: String = c.get("name", lang_id.to_upper())
		send_ambient_message(
			"Mastery" if StoryData.current_lang == "en" else "Mastery Bahasa",
			("%s Mastery reached Lv.%d! (+%d%% payout, stronger combat skill)" if StoryData.current_lang == "en" else "Mastery %s naik ke Lv.%d! (+%d%% cuan, skill tempur makin sakit)") % [cname, new_lv, (new_lv - 1) * 5]
		)
	stats_changed.emit()
	return new_lv > old_lv


func get_language_combat_skill(lang_id: String) -> Dictionary:
	return LANGUAGE_COMBAT_SKILLS.get(lang_id, LANGUAGE_COMBAT_SKILLS["sql"])


## Single source of truth for each Confidant's Boss Battle Assist (used in Hangout menu & BossBattleScene).
func get_confidant_battle_assist(cid: String, rank_override: int = -1) -> Dictionary:
	var rank: int = rank_override if rank_override > 0 else get_confidant_rank(cid)
	var scale := 1.0 + float(rank - 1) * 0.15
	var is_id := StoryData.current_lang == "id"
	match cid:
		"mom":
			var heal := int(round(22.0 * scale))
			return {
				"name": "Emak" if is_id else "Mom",
				"title": "Bekal Hangat" if is_id else "Warm Bento",
				"desc": ("Pulihkan +%d HP & hapus Lelah" if is_id else "Restore +%d HP & cleanse Fatigue") % heal,
				"color": Color("#FFD180"),
				"power": heal,
				"scales": true,
			}
		"raka":
			var mp_gain := int(round(20.0 * scale))
			return {
				"name": "Raka",
				"title": "Playlist Hype" if is_id else "Hype Playlist",
				"desc": ("Pulihkan +%d MP & +30% ATK (2 giliran)" if is_id else "Restore +%d MP & +30% ATK for 2 turns") % mp_gain,
				"color": Color("#7CD8FF"),
				"power": mp_gain,
				"scales": true,
			}
		"girlfriend":
			var mp_gain := int(round(16.0 * scale))
			return {
				"name": "Ayang" if is_id else "Partner",
				"title": "Pelindung Hati" if is_id else "Heart Barrier",
				"desc": ("Blokir total serangan Boss berikutnya & +%d MP" if is_id else "Block next Boss hit completely & restore +%d MP") % mp_gain,
				"color": Color("#FF85B8"),
				"power": mp_gain,
				"scales": true,
			}
		"client":
			return {
				"name": "Pak Hendra" if is_id else "Client",
				"title": "Perpanjang Deadline" if is_id else "Deadline Freeze",
				"desc": "STUN Boss 1 giliran & kurangi 1 Shield" if is_id else "STUN Boss for 1 turn & strip 1 Shield",
				"color": Color("#66E6B8"),
				"power": 1,
				"scales": false,
			}
		_:
			var dmg := int(round(36.0 * scale))
			return {
				"name": "NekoPhantom",
				"title": "Shadow Overclock",
				"desc": ("Serang %d DMG tembus Shield (-2 Shield)" if is_id else "Deal %d Pierce DMG ignoring Shield (-2 Shields)") % dmg,
				"color": Color("#FF4D6D"),
				"power": dmg,
				"scales": true,
			}


func get_language_for_gig_type(gtype: String) -> String:
	for c in PROGRAMMING_COURSES:
		if c.get("gig_type", "") == gtype:
			return str(c["id"])
	return get_default_learned_language()


func get_week_payout_multiplier() -> float:
	return 1.0 + float(maxi(0, current_week - 1)) * 0.15


func should_trigger_boss_battle(bug_count: int) -> bool:
	if is_day1_tutorial_active() or tutorial_step < 3:
		return false
	return active_gig_is_dark or active_gig_is_rush or bug_count >= 3


func get_boss_roster() -> Array:
	var roster: Array = StoryData.get_all_story("story_bosses")
	if not roster.is_empty():
		return roster
	return [{
		"id": "spaghetti_hydra",
		"name": "Legacy Spaghetti Hydra",
		"subtitle": "Production anomaly",
		"pools": ["any"],
		"visual": "hydra",
		"color": "#FF7940",
		"base_hp": 80,
		"base_atk": 10,
		"shield": 1,
		"bounty": 120,
		"intents": []
	}]


func prepare_boss_battle(bug_count: int) -> Dictionary:
	var roster := get_boss_roster()
	var target_pool := "darknet" if active_gig_is_dark else ("buggy" if bug_count >= 3 else "rush")
	var matches: Array = []
	for entry in roster:
		if not (entry is Dictionary):
			continue
		var pools: Array = entry.get("pools", ["any"])
		if pools.has(target_pool) or pools.has("any"):
			matches.append(entry)
	if matches.is_empty():
		matches = roster

	var non_repeating: Array = []
	for entry in matches:
		if str(entry.get("id", "")) != _last_boss_id:
			non_repeating.append(entry)
	if not non_repeating.is_empty():
		matches = non_repeating

	var tpl: Dictionary = matches[randi() % matches.size()]
	_last_boss_id = str(tpl.get("id", ""))

	var scale := 1.0 + float(current_week - 1) * 0.20 + float(dev_level - 1) * 0.05 + (0.12 if active_gig_is_dark else 0.0)
	var max_hp := int(round(float(tpl.get("base_hp", 85)) * scale)) + bug_count * 6
	var atk := int(round(float(tpl.get("base_atk", 10)) * (1.0 + float(current_week - 1) * 0.14 + float(dev_level - 1) * 0.03)))
	var bounty_raw := int(round(float(tpl.get("bounty", 120)) * get_week_payout_multiplier()))
	if has_skill("root_access"):
		bounty_raw = int(round(float(bounty_raw) * 1.25))
	var bounty_cash := get_scaled_gig_payout(bounty_raw)
	pending_boss_battle = {
		"boss_id": str(tpl.get("id", "spaghetti_hydra")),
		"name": str(tpl.get("name", "Bug Boss")),
		"subtitle": str(tpl.get("subtitle", "")),
		"visual": str(tpl.get("visual", "hydra")),
		"color": str(tpl.get("color", "#FF4D6D")),
		"intents": tpl.get("intents", []).duplicate(true),
		"max_hp": max_hp,
		"atk": atk,
		"shield": int(tpl.get("shield", 1)) + (1 if bug_count >= 3 else 0),
		"bounty_cash": bounty_cash,
		"bug_count": bug_count,
		"is_dark": active_gig_is_dark,
		"lang_id": active_gig_language,
		"loss_count": active_gig_boss_losses,
		"max_losses": MAX_BOSS_LOSS_STREAK,
		"dev_xp_reward": 65 + current_week * 15 + (25 if active_gig_is_dark else 0),
		"mastery_xp_reward": 55 + (20 if bug_count == 0 else 0),
	}
	return pending_boss_battle


func apply_boss_battle_result(outcome: Dictionary) -> void:
	pending_boss_outcome = outcome.duplicate(true)
	var won: bool = bool(outcome.get("victory", false))
	energy = clampf(float(outcome.get("final_hp", energy)), 12.0 if won else 8.0, 100.0)
	sanity = clampf(float(outcome.get("final_mp", sanity)), 10.0 if won else 6.0, 100.0)
	if won:
		active_gig_boss_losses = 0
		bosses_defeated += 1
		var bounty := int(outcome.get("bounty_cash", 0))
		if bounty > 0:
			cash += bounty
			daily_income_earned += bounty
		grant_dev_xp(int(outcome.get("dev_xp_reward", 60)))
		if not active_gig_is_dark and active_gig_language != "":
			grant_language_mastery_xp(active_gig_language, int(outcome.get("mastery_xp_reward", 50)))
	else:
		active_gig_boss_losses += 1
		grant_dev_xp(20)
		client_trust = clampi(client_trust - 8, 0, 100)
		pending_boss_outcome["losses_after"] = active_gig_boss_losses
		if active_gig_boss_losses >= MAX_BOSS_LOSS_STREAK:
			pending_boss_outcome["project_cancelled"] = true
			active_gig_boss_losses = 0
			active_gig_deployed = true
			send_ambient_message(
				get_active_client_label(),
				StoryData.tr_ui("boss_cancel_chat", "3 failed deployments in a row — contract cancelled ($0 payout). Look for a fresh gig when you're ready.")
			)
		else:
			pending_boss_outcome["project_cancelled"] = false
	stats_changed.emit()


func start_next_week() -> bool:
	var rent_due := get_effective_rent_due()
	if cash < rent_due:
		return false
	cash -= rent_due
	daily_expenses_spent += rent_due
	weekly_rent_ready = false
	current_week += 1
	career_day += 1
	current_day = 1
	hour = 8
	minute = 0
	daily_income_earned = 0
	daily_expenses_spent = 0
	hangout_used_today = false
	action_cooldowns.clear()
	dark_gigs_today = 0
	odd_jobs_today = 0
	rent_discount = 0
	# Refresh repeating weekly quests for Week 2+
	if vip_bounty_quest_status != "active":
		vip_bounty_quest_status = "none"
		vip_clean_gigs_progress = 0
		story_flags.erase("d5_vip_bounty_fired")
	if landlord_quest_status != "active":
		landlord_quest_status = "none"
		story_flags.erase("d6_landlord_deal_fired")
	_low_warnings_latched.clear()
	_process_daily_subscriptions()
	send_ambient_message(
		"Ibu Kos" if StoryData.current_lang == "id" else "Landlord",
		("Rent paid (-$%d)! Welcome to Week %d — next Sunday's rent is $%d." if StoryData.current_lang == "en" else "Uang kos lunas (-$%d)! Selamat datang di Minggu %d — kos Minggu depan $%d.") % [rent_due, current_week, get_effective_rent_due()]
	)
	is_paused = false
	time_ticked.emit(current_day, hour, minute)
	stats_changed.emit()
	return true


func retire_and_evaluate_ending() -> void:
	weekly_rent_ready = false
	_evaluate_ending()


func can_buy_shop_item(item_id: String, ignore_cooldown: bool = false) -> bool:
	if is_paused or tutorial_step < 3 or is_day1_tutorial_active():
		return false
	if not ignore_cooldown and is_on_cooldown("shop"):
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
	if is_on_cooldown("shop") and can_buy_shop_item(item_id, true):
		trigger_limit_bubble("limit_shop")
		return false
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
			send_ambient_message("GoTek", "GoTek Plus active ($%d/day)! All meal orders are now -$%d off ($%d)." % [GOTEK_DAILY_COST, GOTEK_MEAL_DISCOUNT, GOTEK_MEAL_COST])
			trigger_action_monologue("shop_gotek")
		"ai_sub":
			cash -= AI_SUB_DAILY_COST
			daily_expenses_spent += AI_SUB_DAILY_COST
			has_ai_sub = true
			send_ambient_message("AI Copilot", "AI Sub active ($%d/day)! Auto-coding at %d chars/tick." % [AI_SUB_DAILY_COST, get_ai_chars_per_tick()])
			trigger_action_monologue("shop_ai_sub")
		_:
			return false

	set_cooldown("shop", SHOP_COOLDOWN_MINS)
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
		if has_skill("retainer_magnet"):
			cost = maxi(1, int(round(float(cost) * 0.80)))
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
	return maxi(0, RENT_DUE + (current_week - 1) * WEEKLY_RENT_STEP - rent_discount)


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


func trigger_secret_hacker_event() -> bool:
	if dark_gigs_completed < 2 or story_flags.get("hacker_event_fired", false) or hacker_unlocked:
		return false
	if tutorial_step < 3 or pending_ending != "" or game_over_reason != "" or is_deploy_pending or is_popup_active:
		return false
	story_flags["hacker_event_fired"] = true
	is_paused = true
	SoundManager.play_sfx("phone_ring", -4.0, 0.85)
	var event_data = StoryData.get_story("story_events", "evt_hacker_unlock")
	client_interruption_triggered.emit(event_data)
	return true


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
	_tick_cooldowns(mins)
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
	# energy = clampf(energy - 3.5, 0.0, 100.0)
	var hunger_drain := 3.8 if get_confidant_rank("mom") >= CONFIDANT_MAX_RANK else 4.5
	hunger = clampf(hunger - hunger_drain, 0.0, 100.0)
	hygiene = clampf(hygiene - 1.5, 0.0, 100.0)

	var sanity_drain := 0.5 if get_confidant_rank("raka") >= CONFIDANT_MAX_RANK else 1.0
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
	if is_hangout_mode or tutorial_step < 3 or is_day1_tutorial_active() or pending_ending != "" or game_over_reason != "" or is_vn_active:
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
	var chance := clampf(fatigue_factor, 0.03, 0.45)
	if has_skill("clean_syntax"):
		chance *= 0.75
	if not active_gig_is_dark and active_gig_language != "":
		var m_lv := get_language_mastery_level(active_gig_language)
		chance *= maxf(0.50, 1.0 - float(m_lv - 1) * 0.10)
	return clampf(chance, 0.015, 0.45)


func perform_action(action_id: String) -> void:
	if not is_action_allowed(action_id):
		return

	var in_day1_tut := is_day1_tutorial_active()

	match action_id:
		"eat":
			if not in_day1_tut and is_on_cooldown("eat"):
				trigger_limit_bubble("limit_eat")
				return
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
				if not in_day1_tut:
					set_cooldown("eat", EAT_COOLDOWN_MINS)
		"drink_coffee":
			if not in_day1_tut and is_on_cooldown("drink_coffee"):
				trigger_limit_bubble("limit_coffee")
				return
			if cash >= COFFEE_COST:
				cash -= COFFEE_COST
				daily_expenses_spent += COFFEE_COST
				energy = clampf(energy + 25.0, 0.0, 100.0)
				trigger_action_monologue("drink_coffee")
				advance_minutes(10)
				if not in_day1_tut:
					set_cooldown("drink_coffee", COFFEE_COOLDOWN_MINS)
		"laundry":
			if not in_day1_tut and is_on_cooldown("laundry"):
				trigger_limit_bubble("limit_laundry")
				return
			if cash >= LAUNDRY_COST:
				cash -= LAUNDRY_COST
				daily_expenses_spent += LAUNDRY_COST
				hygiene = clampf(hygiene + 45.0, 0.0, 100.0)
				sanity = clampf(sanity + 8.0, 0.0, 100.0)
				trigger_action_monologue("laundry")
				if in_day1_tut and day1_tutorial_stage == "laundry":
					day1_tutorial_stage = "eat"
					trigger_action_monologue("tut_want_eat")
				advance_minutes(60)
				if not in_day1_tut:
					set_cooldown("laundry", LAUNDRY_COOLDOWN_MINS)
		"text_partner":
			if not in_day1_tut and is_on_cooldown("text_partner"):
				trigger_limit_bubble("limit_text_partner")
				return
			var gf_max := get_confidant_rank("girlfriend") >= CONFIDANT_MAX_RANK
			partner_bond = clampi(partner_bond + (16 if gf_max else 12), 0, 100)
			sanity = clampf(sanity + (18.0 if gf_max else 14.0), 0.0, 100.0)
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
				if not in_day1_tut:
					set_cooldown("text_partner", TEXT_PARTNER_COOLDOWN_MINS)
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
	is_deploy_pending = true

	if active_gig_is_dark:
		dark_gigs_completed += 1
		if bug_count <= 0:
			var earned_dark := payout_active_gig(0)
			stats_changed.emit()
			await get_tree().create_timer(randf_range(0.9, 1.4)).timeout
			if not is_inside_tree():
				is_deploy_pending = false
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
				is_deploy_pending = false
				return
			await get_tree().create_timer(randf_range(0.9, 1.4)).timeout
			if not is_inside_tree():
				is_deploy_pending = false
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


## Applies the global GIG_CASH_MULTIPLIER to a raw gig payout amount.
static func get_scaled_gig_payout(amount: int) -> int:
	return int(round(float(amount) * GIG_CASH_MULTIPLIER))


## Money tokens usable in story/UI JSON text as {$token_name}. Resolved by StoryData at load
## time so every displayed price follows the balancing multipliers above.
## Special per-entry token {$gig_bonus} uses the entry's own "accept_gig_payout" (scaled).
static func get_money_tokens() -> Dictionary:
	var tokens := {
		"starting_cash": STARTING_CASH,
		"initial_gig": get_scaled_gig_payout(BASE_INITIAL_GIG_PAYOUT),
		"rent": RENT_DUE,
		"rent_discounted": RENT_DUE - LANDLORD_RENT_DISCOUNT,
		"landlord_discount": LANDLORD_RENT_DISCOUNT,
		"vip_bounty": VIP_BOUNTY_REWARD,
		"mom_quest": MOM_QUEST_AMOUNT,
		"cat_quest": PARTNER_CAT_AMOUNT,
		"landlord_deal": LANDLORD_DEAL_COST,
		"landlord_net_saving": maxi(0, LANDLORD_RENT_DISCOUNT - LANDLORD_DEAL_COST),
		"meal": MEAL_COST,
		"gotek_meal": GOTEK_MEAL_COST,
		"gotek_discount": GOTEK_MEAL_DISCOUNT,
		"laundry": LAUNDRY_COST,
		"coffee": COFFEE_COST,
		"netplik": NETPLIK_DAILY_COST,
		"gotek": GOTEK_DAILY_COST,
		"ai_sub": AI_SUB_DAILY_COST,
	}
	for i in range(CPU_RAM_COSTS.size()):
		tokens["cpu_ram_%d" % (i + 1)] = CPU_RAM_COSTS[i]
	for flag in NORMAL_GIG_CONTRACTS.keys():
		tokens["gig:" + flag] = get_scaled_gig_payout(NORMAL_GIG_CONTRACTS[flag]["payout"])
	for flag in DARK_GIG_CONTRACTS.keys():
		tokens["gig:" + flag] = get_scaled_gig_payout(DARK_GIG_CONTRACTS[flag]["payout"])
	return tokens


func payout_active_gig(bug_penalty: int = 0) -> int:
	var base_payout := int(round(float(active_gig_payout) * get_week_payout_multiplier()))
	if active_gig_is_dark:
		var hacker_rank := get_confidant_rank("hacker")
		if hacker_unlocked and hacker_rank >= CONFIDANT_MAX_RANK:
			base_payout = int(round(float(base_payout) * 1.30))
		elif hacker_unlocked and hacker_rank >= 4:
			base_payout = int(round(float(base_payout) * 1.15))
		if has_skill("zero_day_exploit"):
			base_payout = int(round(float(base_payout) * 1.15))
		if has_skill("proxy_swarm"):
			base_payout = int(round(float(base_payout) * 1.30))
		if has_skill("cyber_singularity"):
			base_payout = int(round(float(base_payout) * 1.35))
	else:
		var client_rank := get_confidant_rank("client")
		if client_rank >= CONFIDANT_MAX_RANK:
			base_payout = int(round(float(base_payout) * 1.20))
		elif client_rank >= 4:
			base_payout = int(round(float(base_payout) * 1.10))
		if active_gig_language != "":
			var m_lv := get_language_mastery_level(active_gig_language)
			if m_lv > 1:
				base_payout = int(round(float(base_payout) * (1.0 + float(m_lv - 1) * 0.05)))
		if has_skill("rate_haggle"):
			base_payout = int(round(float(base_payout) * 1.12))
	if has_skill("retainer_magnet"):
		base_payout = int(round(float(base_payout) * 1.20))
	if has_skill("executive_partner"):
		base_payout = int(round(float(base_payout) * 1.25))
	base_payout = get_scaled_gig_payout(base_payout)
	var min_payout := mini(base_payout, maxi(1, get_scaled_gig_payout(50))) if base_payout > 0 else 0
	var final_payout := maxi(min_payout, base_payout - bug_penalty)
	cash += final_payout
	daily_income_earned += final_payout
	var dev_xp_gain := 40 + (15 if bug_penalty == 0 else 0) + (20 if active_gig_is_dark else 0)
	grant_dev_xp(dev_xp_gain)
	if not active_gig_is_dark and active_gig_language != "":
		var m_xp := 40 + (15 if bug_penalty == 0 else 0)
		grant_language_mastery_xp(active_gig_language, m_xp)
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
	if str(event.get("id", "")).begins_with("outcome_"):
		is_deploy_pending = false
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
	var flag_to_set: String = event.get(prefix + "flag", "")
	var dark_heat_shield := (
		hacker_unlocked
		and get_confidant_rank("hacker") >= CONFIDANT_MAX_RANK
		and flag_to_set.begins_with("start_dark_")
	)
	var san_delta: float = float(event.get(prefix + "sanity", 0.0))
	if dark_heat_shield and san_delta < 0.0:
		san_delta *= 0.5
	if flag_to_set.begins_with("start_dark_") and has_skill("vpn_ghost") and san_delta < 0.0:
		san_delta *= 0.65
	var trust_delta: int = int(event.get(prefix + "trust", 0))
	if dark_heat_shield and trust_delta < 0:
		trust_delta = int(round(float(trust_delta) * 0.5))
	if flag_to_set.begins_with("start_dark_") and has_skill("vpn_ghost") and trust_delta < 0:
		trust_delta = int(round(float(trust_delta) * 0.65))

	sanity = clampf(sanity + san_delta, 0.0, 100.0)
	energy = clampf(energy + event.get(prefix + "energy", 0.0), 0.0, 100.0)
	hunger = clampf(hunger + event.get(prefix + "hunger", 0.0), 0.0, 100.0)
	hygiene = clampf(hygiene + event.get(prefix + "hygiene", 0.0), 0.0, 100.0)

	client_trust = clampi(client_trust + trust_delta, 0, 100)
	partner_bond = clampi(partner_bond + event.get(prefix + "partner", 0), 0, 100)
	friend_bond = clampi(friend_bond + event.get(prefix + "friend", 0), 0, 100)
	mom_bond = clampi(mom_bond + event.get(prefix + "mom", 0), 0, 100)
	hacker_bond = clampi(hacker_bond + event.get(prefix + "hacker", 0), 0, 100)

	# Goofy Odd Job completion message & cash SFX (intentionally grants 0 Dev/Mastery XP)
	if event.has(prefix + "odd_job_msg"):
		odd_jobs_today += 1
		SoundManager.play_sfx("cash", -3.0)
		var oj_sender: String = str(event.get(prefix + "odd_job_sender", "Odd Job"))
		var oj_tpl: String = str(event.get(prefix + "odd_job_msg", "+$%d"))
		var oj_msg := (oj_tpl % cash_delta) if oj_tpl.contains("%d") else oj_tpl
		send_ambient_message(oj_sender, oj_msg)

	if flag_to_set != "":
		if flag_to_set.begins_with("start_dark_"):
			dark_gigs_today += 1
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
		elif flag_to_set == "unlock_hacker_confidant":
			hacker_unlocked = true
			if accepted:
				confidant_xp["hacker"] = maxi(get_confidant_xp("hacker"), 25)
			send_ambient_message(
				"NekoPhantom [SHADOWBOARD]",
				StoryData.tr_ui("hacker_unlock_msg", "Encrypted channel verified. Secret Confidant unlocked in your Daily Hangout menu — bring your best rhythm.")
			)
			trigger_action_monologue("hacker_unlock")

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

	# Keep paused if tutorial isn't finished, VN monologue is active, popup is queued, or time_cost crossed midnight / ended the game
	if tutorial_step < 3 or is_vn_active or is_popup_active or current_day != day_before or pending_ending != "" or game_over_reason != "":
		is_paused = true
	else:
		is_paused = false
	stats_changed.emit()


func dismiss_client_ping() -> void:
	if tutorial_step < 3 or is_vn_active or is_popup_active or pending_ending != "" or game_over_reason != "":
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

	if ended_day >= MAX_DAYS:
		if cash >= get_effective_rent_due():
			weekly_rent_ready = true
			is_paused = true
			day_ended.emit(ended_day)
			stats_changed.emit()
		else:
			day_ended.emit(ended_day)
			_evaluate_ending()
		return

	day_ended.emit(ended_day)

	if ended_day == 1:
		day1_tutorial_stage = "done"

	current_day += 1
	career_day += 1
	hour = 8
	minute = 0
	daily_income_earned = 0
	daily_expenses_spent = 0
	hangout_used_today = false
	action_cooldowns.clear()
	dark_gigs_today = 0
	odd_jobs_today = 0
	_low_warnings_latched.clear()
	_process_daily_subscriptions()
	time_ticked.emit(current_day, hour, minute)
	stats_changed.emit()


# --- SOCIAL LINK / CONFIDANT HANGOUT SYSTEM ---

func set_rhythm_scroll_speed(spd: float) -> float:
	rhythm_scroll_speed = clampf(snappedf(spd, 0.05), RHYTHM_SPEED_STEPS[0], RHYTHM_SPEED_STEPS[RHYTHM_SPEED_STEPS.size() - 1])
	return rhythm_scroll_speed


func step_rhythm_scroll_speed(delta_step: int) -> float:
	var best_idx := 1
	var best_diff := 999.0
	for i in range(RHYTHM_SPEED_STEPS.size()):
		var diff := absf(RHYTHM_SPEED_STEPS[i] - rhythm_scroll_speed)
		if diff < best_diff:
			best_diff = diff
			best_idx = i
	var next_idx := clampi(best_idx + delta_step, 0, RHYTHM_SPEED_STEPS.size() - 1)
	rhythm_scroll_speed = RHYTHM_SPEED_STEPS[next_idx]
	return rhythm_scroll_speed


func get_confidant_xp(confidant_id: String) -> int:
	return int(confidant_xp.get(confidant_id, 0))


func get_confidant_rank(confidant_id: String) -> int:
	var xp := get_confidant_xp(confidant_id)
	var rank := 1
	for i in range(CONFIDANT_RANK_THRESHOLDS.size()):
		if xp >= CONFIDANT_RANK_THRESHOLDS[i]:
			rank = i + 1
	return clampi(rank, 1, CONFIDANT_MAX_RANK)


func set_confidant_rank(confidant_id: String, rank: int) -> void:
	if not confidant_xp.has(confidant_id):
		return
	var clamped := clampi(rank, 1, CONFIDANT_MAX_RANK)
	var base_xp: int = CONFIDANT_RANK_THRESHOLDS[clamped - 1]
	confidant_xp[confidant_id] = base_xp + (20 if clamped < CONFIDANT_MAX_RANK else 50)
	stats_changed.emit()


func get_confidant_rank_tier(confidant_id: String) -> String:
	var r := get_confidant_rank(confidant_id)
	if r >= CONFIDANT_MAX_RANK:
		return "MAX"
	elif r <= 1 and get_confidant_bond(confidant_id) < 35:
		return "LOW"
	elif r <= 1:
		return "START"
	elif r >= 4:
		return "HIGH"
	return "MID"


func get_available_confidants() -> Array[String]:
	var out: Array[String] = ["mom", "raka", "girlfriend", "client"]
	if hacker_unlocked:
		out.append("hacker")
	return out


func get_confidant_bond(confidant_id: String) -> int:
	match confidant_id:
		"mom":
			return mom_bond
		"raka":
			return friend_bond
		"girlfriend":
			return partner_bond
		"client":
			return client_trust
		"hacker":
			return hacker_bond
	return 50


func add_confidant_bond(confidant_id: String, delta: int) -> void:
	match confidant_id:
		"mom":
			mom_bond = clampi(mom_bond + delta, 0, 100)
		"raka":
			friend_bond = clampi(friend_bond + delta, 0, 100)
		"girlfriend":
			partner_bond = clampi(partner_bond + delta, 0, 100)
		"client":
			client_trust = clampi(client_trust + delta, 0, 100)
		"hacker":
			hacker_bond = clampi(hacker_bond + delta, 0, 100)


func can_hangout_today() -> bool:
	return (
		not is_paused
		and tutorial_step >= 3
		and not is_day1_tutorial_active()
		and not hangout_used_today
		and pending_ending == ""
		and game_over_reason == ""
	)


func calculate_hangout_grade(accuracy: float) -> Dictionary:
	var acc := clampf(accuracy, 0.0, 1.0)
	if acc >= 0.90:
		return {"grade": "S", "xp_delta": 160, "bond_delta": 18, "sanity_delta": 12.0, "tier": "high"}
	elif acc >= 0.75:
		return {"grade": "A", "xp_delta": 110, "bond_delta": 12, "sanity_delta": 8.0, "tier": "high"}
	elif acc >= 0.60:
		return {"grade": "B", "xp_delta": 65, "bond_delta": 6, "sanity_delta": 4.0, "tier": "mid"}
	elif acc >= 0.45:
		return {"grade": "C", "xp_delta": 20, "bond_delta": 2, "sanity_delta": 0.0, "tier": "mid"}
	return {"grade": "D", "xp_delta": -85, "bond_delta": -12, "sanity_delta": -8.0, "tier": "low"}


func record_hangout_result(confidant_id: String, accuracy: float, score: int, max_combo: int) -> Dictionary:
	var old_xp := get_confidant_xp(confidant_id)
	var old_rank := get_confidant_rank(confidant_id)
	var old_bond := get_confidant_bond(confidant_id)
	var eval := calculate_hangout_grade(accuracy)

	var raw_xp_delta := int(eval["xp_delta"])
	if raw_xp_delta > 0 and has_skill("scope_freeze"):
		raw_xp_delta = int(round(float(raw_xp_delta) * 1.25))
	var new_xp := clampi(old_xp + raw_xp_delta, 0, CONFIDANT_MAX_XP)
	confidant_xp[confidant_id] = new_xp
	if eval["grade"] in ["S", "A"]:
		grant_dev_xp(30)
	elif eval["grade"] in ["B", "C"]:
		grant_dev_xp(15)
	var new_rank := get_confidant_rank(confidant_id)

	var bond_delta := int(eval["bond_delta"])
	var sanity_delta := float(eval["sanity_delta"])
	add_confidant_bond(confidant_id, bond_delta)
	sanity = clampf(sanity + sanity_delta, 0.0, 100.0)
	energy = clampf(energy - HANGOUT_ENERGY_COST, 0.0, 100.0)

	hangout_used_today = true
	confidant_encountered[confidant_id] = true

	var newly_maxed := (new_rank >= CONFIDANT_MAX_RANK and not bool(confidant_maxed_seen.get(confidant_id, false)))
	var outcome := {
		"confidant_id": confidant_id,
		"grade": eval["grade"],
		"tier": eval["tier"],
		"accuracy": accuracy,
		"score": score,
		"max_combo": max_combo,
		"old_xp": old_xp,
		"new_xp": new_xp,
		"xp_delta": int(eval["xp_delta"]),
		"old_rank": old_rank,
		"new_rank": new_rank,
		"old_bond": old_bond,
		"new_bond": get_confidant_bond(confidant_id),
		"bond_delta": bond_delta,
		"sanity_delta": sanity_delta,
		"newly_maxed": newly_maxed
	}
	pending_hangout_outcome = outcome
	stats_changed.emit()
	return outcome


func finalize_pending_hangout() -> Dictionary:
	if pending_hangout_outcome.is_empty():
		return {}
	var outcome := pending_hangout_outcome.duplicate(true)
	pending_hangout_outcome.clear()

	var cid: String = outcome.get("confidant_id", "raka")
	var tier: String = outcome.get("tier", "mid")
	var story := StoryData.get_story("story_hangouts", cid)
	var sender: String = story.get("name", cid.capitalize())
	var chat_key := "chat_" + tier
	var chat_msg: String = story.get(chat_key, "")
	if chat_msg != "":
		send_ambient_message(sender, chat_msg)

	if check_game_over():
		return outcome

	var day_before := current_day
	advance_minutes(HANGOUT_TIME_COST)
	if check_game_over():
		return outcome

	if current_day == day_before and pending_ending == "" and not is_vn_active:
		check_low_warnings()

	if tutorial_step < 3 or is_vn_active or current_day != day_before or pending_ending != "" or game_over_reason != "":
		is_paused = true
	else:
		is_paused = false
	stats_changed.emit()
	return outcome


func _evaluate_ending() -> void:
	var paid_rent := cash >= get_effective_rent_due()
	var ending := ""

	if paid_rent and hacker_unlocked and get_confidant_rank("hacker") >= CONFIDANT_MAX_RANK and hacker_bond >= 100 and dark_gigs_completed >= 2:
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
