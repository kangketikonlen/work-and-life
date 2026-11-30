extends Control

signal boss_battle_requested(bug_count: int)

const AnimeUITheme := preload("res://scripts/anime_ui_theme.gd")

@onready var main_panel: PanelContainer = $MainPanel
@onready var window_dots: TextureRect = $MainPanel/Margin/VBox/TopBar/WindowDots
@onready var title_bar: Label = $MainPanel/Margin/VBox/TopBar/TitleBar
@onready var view_banner: PanelContainer = $MainPanel/Margin/VBox/ViewBanner
@onready var file_tab_label: Label = $MainPanel/Margin/VBox/ViewBanner/BannerRow/FileTabLabel
@onready var mode_badge_label: Label = $MainPanel/Margin/VBox/ViewBanner/BannerRow/ModeBadgeLabel
@onready var code_output: RichTextLabel = $MainPanel/Margin/VBox/CodeScroll/CodeOutput
@onready var status_label: Label = $MainPanel/Margin/VBox/TopBar/StatusLabel
@onready var gig_progress: ProgressBar = $MainPanel/Margin/VBox/BottomBar/GigProgress
@onready var submit_btn: Button = $MainPanel/Margin/VBox/BottomBar/SubmitBtn
@onready var key_sfx: AudioStreamPlayer = $MainPanel/Margin/VBox/KeySFX

const GIG_TEMPLATES := [
	{
		"filename": "invoice_server.go",
		"gig_type": "backend",
		"client_id": "Pak Hendra (PT KilatPay)",
		"client_en": "Hendra (KilatPay)",
		"mode_badge": "[GO BACKEND API]",
		"accent": "#C59BFF",
		"editor_bg": "#1F1534",
		"editor_border": "#5E448A",
		"line_numbers": false,
		"preview_prefix": "",
		"base_code": """package main

import (
	"fmt"
	"net/http"
	"time"
)

func handleInvoice(w http.ResponseWriter, r *http.Request) {
	client := r.URL.Query().Get("client_id")
	if client == "" {
		http.Error(w, "missing client_id", http.StatusBadRequest)
		return
	}
	fmt.Fprintf(w, "Invoice approved at %s", time.Now().Format(time.RFC3339))
}

func main() {
	http.HandleFunc("/pay", handleInvoice)
	fmt.Println("Server listening on :8080")
	http.ListenAndServe(":8080", nil)
}
""",
		"scope_1": """

// Added scope: API rate-limiter middleware
func withRateLimit(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-RateLimit-Remaining", "59")
		next(w, r)
	}
}
""",
		"scope_2": """

// Added scope: HMAC webhook signature verifier
func verifyWebhookSig(sig string, expected string) bool {
	return sig != "" && sig == expected
}
"""
	},
	{
		"filename": "SakuraShop.tsx",
		"gig_type": "frontend",
		"client_id": "Kak Sinta (KopiSenja Store)",
		"client_en": "Sinta (Senja Merch)",
		"mode_badge": "[REACT UI + LIVE PREVIEW]",
		"accent": "#7CD8FF",
		"editor_bg": "#142238",
		"editor_border": "#3E6B99",
		"line_numbers": true,
		"preview_prefix": "[color=#7cd8ff]LIVE PREVIEW :: SakuraShop Component (Hot Reload Active)[/color]\n[color=#5e7ea6]------------------------------------------------------------[/color]\n",
		"base_code": """import React, { useState } from "react";

type CartItem = { id: string; title: string; price: number };

export function SakuraShop({ items }: { items: CartItem[] }) {
  const [cart, setCart] = useState<CartItem[]>([]);
  const total = cart.reduce((sum, item) => sum + item.price, 0);

  return (
	<section className="sakura-card rounded-2xl p-6">
      <h1>Sakura Merch Store</h1>
      <p>Items in bag: {cart.length} | Total: ${total}</p>
      <button onClick={() => setCart([...cart, items[0]])}>
        Add Limited Figure
      </button>
    </section>
  );
}
""",
		"scope_1": """

// Added scope: Dark Mode toggle hook
export function useDarkMode() {
  const [dark, setDark] = useState(true);
  return { dark, toggle: () => setDark((v) => !v) };
}
""",
		"scope_2": """

// Added scope: responsive mobile cart drawer
export function MobileCartDrawer({ count }: { count: number }) {
  return <aside className="fixed bottom-0 inset-x-0 p-4">Bag ({count})</aside>;
}
"""
	},
	{
		"filename": "analytics_worker.py",
		"gig_type": "data",
		"client_id": "Mas Dimas (DataNusa)",
		"client_en": "Dimas (DataNusa)",
		"mode_badge": "[PYTHON DATA PIPELINE]",
		"accent": "#66E6B8",
		"editor_bg": "#132927",
		"editor_border": "#377A6C",
		"line_numbers": true,
		"preview_prefix": "[color=#66e6b8]PY-TERMINAL :: worker_env (3.12) :: Streaming Metrics[/color]\n[color=#4b8779]============================================================[/color]\n",
		"base_code": """from dataclasses import dataclass
from datetime import datetime

@dataclass
class SalesRecord:
    sku: str
    revenue: float

def summarize_daily(records: list[SalesRecord]) -> dict:
    total = sum(r.revenue for r in records)
    return {
		"count": len(records),
		"gross_usd": round(total, 2),
		"generated_at": datetime.utcnow().isoformat(),
    }

if __name__ == "__main__":
	print(summarize_daily([SalesRecord("SAKURA-01", 49.5)]))
""",
		"scope_1": """

# Added scope: daily CSV report serializer
def to_csv(records: list[SalesRecord]) -> str:
	lines = ["sku,revenue"] + [f"{r.sku},{r.revenue:.2f}" for r in records]
	return "\\n".join(lines)
""",
		"scope_2": """

# Added scope: revenue spike anomaly detector
def detect_revenue_spikes(records: list[SalesRecord], limit: float = 500.0) -> list[str]:
    return [r.sku for r in records if r.revenue >= limit]
"""
	},
	{
		"filename": "order_sync.sql",
		"gig_type": "database",
		"client_id": "Ko Alvin (GudangMart)",
		"client_en": "Alvin (WarehouseMart)",
		"mode_badge": "[DATABASE MIGRATION]",
		"accent": "#FFB478",
		"editor_bg": "#2B1E1B",
		"editor_border": "#8F5D47",
		"line_numbers": true,
		"preview_prefix": "[color=#ffb478]DB-CONSOLE :: postgres://prod-replica :: Transaction Ready[/color]\n[color=#8c624e]~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~[/color]\n",
		"base_code": """BEGIN;

CREATE TABLE IF NOT EXISTS freelance_invoices (
    id SERIAL PRIMARY KEY,
    client_code TEXT NOT NULL,
    amount_usd INTEGER NOT NULL,
    paid_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO freelance_invoices (client_code, amount_usd)
VALUES ('HENDRA_PAY', 450), ('MAYA_SHOP', 220);

SELECT client_code, SUM(amount_usd) AS total_billed
FROM freelance_invoices
GROUP BY client_code;

COMMIT;
""",
		"scope_1": """

-- Added scope: composite index for faster client invoice joins
CREATE INDEX IF NOT EXISTS idx_invoices_client_paid ON freelance_invoices (client_code, paid_at DESC);
""",
		"scope_2": """

-- Added scope: finance audit log view for safe rollback tracking
CREATE OR REPLACE VIEW v_invoice_audit AS
SELECT id, client_code, amount_usd, paid_at FROM freelance_invoices ORDER BY paid_at DESC;
"""
	},
	{
		"filename": "image_compressor.rs",
		"gig_type": "systems",
		"client_id": "Mba Clara (PixelCraft)",
		"client_en": "Clara (PixelCraft)",
		"mode_badge": "[RUST WASM ENGINE]",
		"accent": "#FF9B71",
		"editor_bg": "#26181A",
		"editor_border": "#9C5546",
		"line_numbers": true,
		"preview_prefix": "[color=#ff9b71]CARGO-WASM :: target=wasm32-unknown :: Optimizing Pixels[/color]\n[color=#8c5548]------------------------------------------------------------[/color]\n",
		"base_code": """pub struct Pixel { pub r: u8, pub g: u8, pub b: u8 }

pub fn downscale_palette(pixels: &[Pixel], step: u8) -> Vec<Pixel> {
    let q = step.max(1);
    pixels.iter().map(|p| Pixel {
        r: (p.r / q) * q,
        g: (p.g / q) * q,
        b: (p.b / q) * q,
    }).collect()
}

pub fn estimate_kb(count: usize) -> usize {
    (count * 3) / 1024
}
""",
		"scope_1": """

// Added scope: batch sprite compression loop
pub fn compress_batch(frames: &[Vec<Pixel>], step: u8) -> Vec<Vec<Pixel>> {
    frames.iter().map(|f| downscale_palette(f, step)).collect()
}
""",
		"scope_2": """

// Added scope: 4K PNG memory buffer guard
pub fn clamp_buffer_kb(count: usize, max_kb: usize) -> usize {
    estimate_kb(count).min(max_kb)
}
"""
	},
	{
		"filename": "cafe_npc_ai.gd",
		"gig_type": "gamedev",
		"client_id": "Bang Reza (Nusantara Indie)",
		"client_en": "Reza (Indie Game Lab)",
		"mode_badge": "[GODOT GDSCRIPT INDIE]",
		"accent": "#FF85B8",
		"editor_bg": "#241630",
		"editor_border": "#8F4B78",
		"line_numbers": true,
		"preview_prefix": "[color=#ff85b8]GODOT 4 :: SakuraCafe.tscn :: NPC Behavior Tree[/color]\n[color=#824c70]............................................................[/color]\n",
		"base_code": """extends CharacterBody2D

@export var move_speed: float = 95.0
var mood: String = "cozy"
var target_seat: Vector2 = Vector2(240, 180)

func _physics_process(_delta: float) -> void:
	var dir := (target_seat - global_position)
	if dir.length() > 6.0:
		velocity = dir.normalized() * move_speed
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		mood = "sipping_latte"
""",
		"scope_1": """

# Added scope: evening dark theme lighting
func apply_night_ambiance(tint: CanvasModulate) -> void:
	tint.color = Color("#4a3668")
""",
		"scope_2": """

# Added scope: NPC coffee emote bubble trigger
func trigger_emote_bubble(icon_id: String = "latte") -> String:
	return "%s:%s" % [mood, icon_id]
"""
	},
	{
		"filename": "DeliveryTracker.kt",
		"gig_type": "mobile",
		"client_id": "Pak Bagas (AnterCepat)",
		"client_en": "Bagas (SwiftLogistics)",
		"mode_badge": "[KOTLIN ANDROID APP]",
		"accent": "#9BB1FF",
		"editor_bg": "#161B33",
		"editor_border": "#4F609E",
		"line_numbers": true,
		"preview_prefix": "[color=#9bb1ff]ANDROID STUDIO :: Pixel_8_API35 :: Compose Live[/color]\n[color=#536296]============================================================[/color]\n",
		"base_code": """data class Parcel(val code: String, val etaMinutes: Int, val courier: String)

class DeliveryViewModel {
    private val active = mutableListOf<Parcel>()

    fun track(parcel: Parcel): String {
        active.add(parcel)
		return "Courier ${parcel.courier} arriving in ${parcel.etaMinutes}m"
    }

    fun pendingCount(): Int = active.size
}
""",
		"scope_1": """

// Added scope: live ETA push notification alert
fun buildEtaPush(p: Parcel): String = "PUSH: ${p.courier} arrives in ${p.etaMinutes} min"
""",
		"scope_2": """

// Added scope: offline parcel queue cache
fun cacheOfflineQueue(list: List<Parcel>): Int = list.count { it.etaMinutes > 0 }
"""
	},
	{
		"filename": "HabitWidget.swift",
		"gig_type": "ios",
		"client_id": "Teh Nabila (SehatApp)",
		"client_en": "Nabila (WellnessApp)",
		"mode_badge": "[SWIFT iOS WIDGETKIT]",
		"accent": "#FFE082",
		"editor_bg": "#262018",
		"editor_border": "#8F7744",
		"line_numbers": true,
		"preview_prefix": "[color=#ffe082]XCODE PREVIEW :: iOS 19 LockScreen Widget[/color]\n[color=#877248]------------------------------------------------------------[/color]\n",
		"base_code": """import SwiftUI

struct HabitEntry {
    let title: String
    let streakDays: Int
    let hydrated: Bool
}

struct HabitCardView: View {
    let entry: HabitEntry
    var body: some View {
        VStack(alignment: .leading) {
            Text(entry.title).font(.headline)
			Text("Streak: \\(entry.streakDays) days")
        }
    }
}
""",
		"scope_1": """

// Added scope: dark mode adaptive accent
func widgetTint(dark: Bool) -> String { dark ? "#FF85B8" : "#6B4EFF" }
""",
		"scope_2": """

// Added scope: CSV habit backup
func habitCSV(_ e: HabitEntry) -> String { "\\(e.title),\\(e.streakDays),\\(e.hydrated)" }
"""
	}
]

const DARK_GIG_TEMPLATES := [
	{
		"filename": "gacha_scalper_bot.py",
		"client_id": "@RajaTicket99 [DARKNET]",
		"client_en": "@AnonReseller [DARKNET]",
		"mode_badge": "[DARKNET // AUTO-BOT]",
		"accent": "#FF4D6D",
		"editor_bg": "#1A0A12",
		"editor_border": "#9E2440",
		"line_numbers": true,
		"preview_prefix": "[color=#ff4d6d]SHADOW-SHELL :: TOR-RELAY #04 :: Client @AnonReseller (AUTO-BOT)[/color]\n[color=#8f2c42]############################################################[/color]\n",
		"base_code": """# FICTIONAL GAME SCRIPT: GachaDrop Queue Auto-Clicker
import time

QUEUE_ENDPOINT = "sim://gachadrop.local/limited-figure"

def run_auto_bot(max_tickets: int = 50) -> list[str]:
    claimed = []
    for slot in range(max_tickets):
		token = f"FAST_CLAIM_{slot:03d}"
        claimed.append(token)
        time.sleep(0.01)
    return claimed

print("Auto-bot queued:", len(run_auto_bot(25)))
""",
		"scope_1": """

# Added dark scope: multi-profile rotation
def rotate_alias(idx: int) -> str:
	return f"ghost_buyer_{idx % 12}"
""",
		"scope_2": """

# Added dark scope: stealth drop report
def dump_loot_log(tokens: list[str]) -> str:
	return ",".join(tokens)
"""
	},
	{
		"filename": "vault_fuzzer_sim.c",
		"client_id": "@KucingHitam_0x [DARKNET]",
		"client_en": "@ZeroCool99 [DARKNET]",
		"mode_badge": "[DARKNET // HACK TOOL]",
		"accent": "#FF3864",
		"editor_bg": "#160914",
		"editor_border": "#A8204B",
		"line_numbers": true,
		"preview_prefix": "[color=#ff3864]ENCRYPTED-TTY :: PROXY-CHAIN :: Client @ZeroCool99 (HACK TOOL)[/color]\n[color=#8c2244]////////////////////////////////////////////////////////////[/color]\n",
		"base_code": """// FICTIONAL GAME SCRIPT: MegaCorp Neon Firewall Probe
#include <stdio.h>

typedef struct { int port; const char *banner; } FakeNode;

int probe_sandbox_gate(FakeNode node) {
	printf("[PROBE] port=%d banner=%s\\n", node.port, node.banner);
    return (node.port == 31337) ? 1 : 0;
}

int main(void) {
	FakeNode target = { 31337, "MEGACORP_SIM_GATE_V9" };
	if (probe_sandbox_gate(target)) puts(">>> ACCESS TOKEN SIMULATED");
    return 0;
}
""",
		"scope_1": """

// Added dark scope: decoy packet noise
void emit_decoy_ping(int count) {
	for (int i = 0; i < count; i++) puts("[NOISE] 0xCAFEBABE");
}
""",
		"scope_2": """

// Added dark scope: wipe terminal trace
void burn_sim_logs(void) { puts("[CLEAN] trace buffer zeroed."); }
"""
	},
	{
		"filename": "glitchcat_payload.asm",
		"client_id": "@NekoPhantom [DARKNET]",
		"client_en": "@NekoPhantom [DARKNET]",
		"mode_badge": "[DARKNET // PRANK VIRUS]",
		"accent": "#FF5C8A",
		"editor_bg": "#1C0B16",
		"editor_border": "#AD2858",
		"line_numbers": true,
		"preview_prefix": "[color=#ff5c8a]OBSIDIAN-ASM :: SANDBOX-VM :: Client @NekoPhantom (GLITCHWARE)[/color]\n[color=#8f2a4f]************************************************************[/color]\n",
		"base_code": """; FICTIONAL GAME SCRIPT: GlitchCat Office Prank Payload
SECTION .data
	meow_msg db "(=^.^=) ALL SPREADSHEETS BELONG TO NEKO!", 10, 0
    rainbow  db 0xFF, 0x85, 0xB8, 0x00

SECTION .text
    global _start
_start:
    mov eax, 0xCA75      ; load neko signature
    mov ebx, rainbow     ; tint corporate UI sakura-pink
    call spawn_ascii_cat ; replace quarterly chart with cat
    ret
""",
		"scope_1": """

; Added dark scope: disco mode screen shake
shake_window:
    xor ecx, ecx
    inc ecx
    ret
""",
		"scope_2": """

; Added dark scope: self-destruct timer
auto_vanish:
    mov eax, 0x0000
    ret
"""
	},
	{
		"filename": "phantom_scraper.rb",
		"client_id": "@MakelarBayangan [DARKNET]",
		"client_en": "@ProxyBroker [DARKNET]",
		"mode_badge": "[DARKNET // STEALTH BOT]",
		"accent": "#E056FD",
		"editor_bg": "#170B21",
		"editor_border": "#8E35B8",
		"line_numbers": true,
		"preview_prefix": "[color=#e056fd]GHOST-RB :: SOCKS5-SIM :: Client @ProxyBroker (SCRAPER)[/color]\n[color=#743096]~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~[/color]\n",
		"base_code": """# FICTIONAL GAME SCRIPT: Unlisted Auction Stealth Scraper
class PhantomScraper
  def initialize(alias_tag)
    @alias_tag = alias_tag
    @loot = []
  end

  def sniff_board(listings)
    listings.select { |l| l[:underpriced] }.each do |deal|
	  @loot << "[#{@alias_tag}] SNIPED #{deal[:sku]} @ $#{deal[:price]}"
    end
  end
end
""",
		"scope_1": """

# Added dark scope: randomized sleep jitter
def stealth_delay = rand(0.2..0.9).round(2)
""",
		"scope_2": """

# Added dark scope: encrypted drop summary
def seal_manifest(items) = items.join(" || ")
"""
	}
]

var total_chars_typed: int = 0
var chars_per_keystroke: int = 4
var bug_count: int = 0
var is_completed: bool = false
var is_deployed: bool = false
var _awaiting_deploy_result: bool = false
var _pending_submit_after_vn: bool = false
var has_triggered_midgig_ping: bool = false
var _last_scope_multiplier: float = 1.0
var _normal_gig_counter: int = 0
var _dark_gig_counter: int = 0
var _active_template: Dictionary = GIG_TEMPLATES[0]
var _target_code: String = ""

# Each entry: {"text": String, "err": bool}
var _segments: Array[Dictionary] = []
var _post_deploy_note: String = ""
var _caret_visible: bool = true
var _caret_blink_accum: float = 0.0
var _last_caret_rendered: bool = false
const CARET_BLINK_INTERVAL := 0.52


func _ready() -> void:
	window_dots.texture = AnimeUITheme.get_icon("dots")
	title_bar.add_theme_color_override("font_color", Color("#FFD6EA"))
	status_label.add_theme_color_override("font_color", AnimeUITheme.SKY)
	AnimeUITheme.style_pastel_button(submit_btn, AnimeUITheme.MINT, AnimeUITheme.MINT_DEEP)
	submit_btn.icon = AnimeUITheme.get_icon("deploy")

	code_output.bbcode_enabled = true
	code_output.scroll_following = true
	code_output.mouse_default_cursor_shape = Control.CURSOR_IBEAM
	if not GameState.desktop_ide_snapshot.is_empty():
		import_snapshot(GameState.desktop_ide_snapshot)
	else:
		_apply_template_for_active_gig()
		_rebuild_target_code(true)
		_render_code_output()
		gig_progress.value = 0.0
		submit_btn.disabled = true
	submit_btn.pressed.connect(_on_submit_pressed)
	GameState.live_tick_processed.connect(_on_live_tick_processed)
	GameState.client_ping_resolved.connect(_on_client_ping_resolved)
	GameState.vn_monologue_finished.connect(_on_vn_monologue_finished)
	GameState.day_ended.connect(_on_day_ended)
	StoryData.language_changed.connect(func(_l: String) -> void: _refresh_localized_labels())
	_refresh_localized_labels()
	if not is_deployed:
		_update_status()


func _process(delta: float) -> void:
	var can_blink := not is_completed and not is_deployed and not GameState.is_paused and GameState.tutorial_step >= 2
	if not can_blink:
		if _last_caret_rendered:
			_caret_visible = false
			_render_code_output()
		return
	_caret_blink_accum += delta
	if _caret_blink_accum >= CARET_BLINK_INTERVAL:
		_caret_blink_accum = fmod(_caret_blink_accum, CARET_BLINK_INTERVAL)
		_caret_visible = not _caret_visible
		_render_code_output()
	elif not _last_caret_rendered and _caret_visible:
		_render_code_output()


func export_snapshot() -> Dictionary:
	return {
		"total_chars_typed": total_chars_typed,
		"bug_count": bug_count,
		"is_completed": is_completed,
		"is_deployed": is_deployed,
		"has_triggered_midgig_ping": has_triggered_midgig_ping,
		"_last_scope_multiplier": _last_scope_multiplier,
		"_normal_gig_counter": _normal_gig_counter,
		"_dark_gig_counter": _dark_gig_counter,
		"_active_template": _active_template.duplicate(true),
		"_target_code": _target_code,
		"_segments": _segments.duplicate(true),
		"_post_deploy_note": _post_deploy_note,
		"gig_progress_val": gig_progress.value,
		"status_text": status_label.text
	}


func import_snapshot(snap: Dictionary) -> void:
	total_chars_typed = int(snap.get("total_chars_typed", 0))
	bug_count = int(snap.get("bug_count", 0))
	is_completed = bool(snap.get("is_completed", false))
	is_deployed = bool(snap.get("is_deployed", false))
	_awaiting_deploy_result = false
	_pending_submit_after_vn = false
	has_triggered_midgig_ping = bool(snap.get("has_triggered_midgig_ping", false))
	_last_scope_multiplier = float(snap.get("_last_scope_multiplier", 1.0))
	_normal_gig_counter = int(snap.get("_normal_gig_counter", 0))
	_dark_gig_counter = int(snap.get("_dark_gig_counter", 0))
	var saved_tpl = snap.get("_active_template", {})
	if saved_tpl is Dictionary and not saved_tpl.is_empty():
		_active_template = saved_tpl.duplicate(true)
	_apply_active_template_styles()
	_target_code = str(snap.get("_target_code", ""))
	if _target_code == "":
		_rebuild_target_code(true)
	_segments.clear()
	for seg in snap.get("_segments", []):
		if seg is Dictionary:
			_segments.append(seg.duplicate(true))
	_post_deploy_note = str(snap.get("_post_deploy_note", ""))
	gig_progress.value = float(snap.get("gig_progress_val", 0.0))
	submit_btn.disabled = is_deployed or not is_completed
	_render_code_output()
	if is_deployed and str(snap.get("status_text", "")) != "":
		status_label.text = str(snap.get("status_text", ""))


func _refresh_localized_labels() -> void:
	submit_btn.text = StoryData.tr_ui("ide_deploy", "Deploy Build")
	if GameState.active_gig_is_dark:
		title_bar.text = StoryData.tr_ui("ide_dark_title", "DARKNET GIG #%02d") % GameState.active_gig_number
	else:
		title_bar.text = StoryData.tr_ui("ide_gig_title", "Freelance Gig #%02d") % GameState.active_gig_number
	file_tab_label.text = "%s | %s" % [_active_template.get("filename", ""), GameState.get_active_client_label()]
	if not is_deployed and not _awaiting_deploy_result:
		_update_status()


func _on_live_tick_processed() -> void:
	if not GameState.has_ai_sub:
		return
	if is_deployed or is_completed or GameState.is_paused or GameState.tutorial_step < 3:
		return
	_type_next_chunk(true)


func _apply_template_for_active_gig(preferred_types: Array = [], preferred_file: String = "") -> void:
	if GameState.active_gig_is_dark:
		var chosen_dark: Dictionary = {}
		if preferred_file != "":
			for tpl in DARK_GIG_TEMPLATES:
				if tpl.get("filename", "") == preferred_file:
					chosen_dark = tpl
					break
		if chosen_dark.is_empty():
			var dark_idx := _dark_gig_counter % DARK_GIG_TEMPLATES.size()
			_dark_gig_counter += 1
			chosen_dark = DARK_GIG_TEMPLATES[dark_idx]
		_active_template = chosen_dark
	else:
		var learned_types: Array[String] = GameState.get_learned_gig_types()
		var learned_pool: Array = []
		for tpl in GIG_TEMPLATES:
			if tpl.get("gig_type", "") in learned_types:
				learned_pool.append(tpl)
		if learned_pool.is_empty():
			learned_pool = GIG_TEMPLATES

		var chosen_normal: Dictionary = {}
		if not preferred_types.is_empty():
			var matches: Array = []
			for tpl in learned_pool:
				if tpl.get("gig_type", "") in preferred_types and tpl.get("filename", "") != _active_template.get("filename", ""):
					matches.append(tpl)
			if matches.is_empty():
				for tpl in learned_pool:
					if tpl.get("gig_type", "") in preferred_types:
						matches.append(tpl)
			if not matches.is_empty():
				chosen_normal = matches[_normal_gig_counter % matches.size()]
				_normal_gig_counter += 1
		if chosen_normal.is_empty():
			var idx := _normal_gig_counter % learned_pool.size()
			_normal_gig_counter += 1
			chosen_normal = learned_pool[idx]
		_active_template = chosen_normal

	_apply_active_template_styles()


func _apply_active_template_styles() -> void:
	var accent := Color(_active_template["accent"])
	var editor_bg := Color(_active_template["editor_bg"])
	var editor_border := Color(_active_template["editor_border"])

	var frame_bg := Color("#26101B", 0.96) if GameState.active_gig_is_dark else Color("#30214B", 0.94)
	main_panel.add_theme_stylebox_override("panel", AnimeUITheme.make_panel_style(frame_bg, accent, 18, 2, 10))
	var banner_sb := AnimeUITheme.make_panel_style(editor_bg.lightened(0.08), editor_border, 10, 1, 0)
	banner_sb.content_margin_left = 12
	banner_sb.content_margin_right = 12
	banner_sb.content_margin_top = 5
	banner_sb.content_margin_bottom = 5
	view_banner.add_theme_stylebox_override("panel", banner_sb)

	var code_sb := AnimeUITheme.make_panel_style(Color(editor_bg, 0.97), editor_border, 12, 2, 0)
	code_sb.content_margin_left = 18
	code_sb.content_margin_right = 18
	code_sb.content_margin_top = 14
	code_sb.content_margin_bottom = 14
	code_output.add_theme_stylebox_override("normal", code_sb)

	GameState.set_active_gig_client(
		_active_template.get("client_id", "Klien"),
		_active_template.get("client_en", "Client"),
		"darknet" if GameState.active_gig_is_dark else _active_template.get("gig_type", "backend")
	)
	if not GameState.active_gig_is_dark:
		GameState.active_gig_language = GameState.get_language_for_gig_type(_active_template.get("gig_type", "database"))
	file_tab_label.text = "%s | %s" % [_active_template["filename"], GameState.get_active_client_label()]
	file_tab_label.add_theme_color_override("font_color", accent)
	mode_badge_label.text = _active_template["mode_badge"]
	mode_badge_label.add_theme_color_override("font_color", accent.lightened(0.25))
	if GameState.active_gig_is_dark:
		title_bar.text = StoryData.tr_ui("ide_dark_title", "DARKNET GIG #%02d") % GameState.active_gig_number
		title_bar.add_theme_color_override("font_color", Color("#FF6B8A"))
	else:
		title_bar.text = StoryData.tr_ui("ide_gig_title", "Freelance Gig #%02d") % GameState.active_gig_number
		title_bar.add_theme_color_override("font_color", Color("#FFD6EA"))


func _rebuild_target_code(initial: bool = false) -> void:
	var new_target: String = _active_template["base_code"]
	if GameState.active_gig_scope_multiplier > 1.02:
		new_target += _active_template["scope_1"]
	if GameState.active_gig_scope_multiplier > 1.32:
		new_target += _active_template["scope_2"]

	if not initial and new_target.length() > _target_code.length() and is_completed and not is_deployed:
		is_completed = false
		submit_btn.disabled = true

	_target_code = new_target
	_last_scope_multiplier = GameState.active_gig_scope_multiplier


func _input(event: InputEvent) -> void:
	if is_deployed or GameState.tutorial_step < 2 or GameState.is_paused:
		return

	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	var is_del_key: bool = (
		event.keycode in [KEY_DELETE, KEY_BACKSPACE]
		or event.physical_keycode in [KEY_DELETE, KEY_BACKSPACE]
	)

	if is_del_key:
		var focused := get_viewport().gui_get_focus_owner()
		if focused != null:
			focused.release_focus()

		SoundManager.play_typing_sfx("backspace", -4.5)
		if _delete_one_err_segment():
			get_viewport().set_input_as_handled()
		return

	if is_completed or GameState.is_paused:
		return

	if event.keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]:
		return

	_type_next_chunk()
	get_viewport().set_input_as_handled()


func _delete_one_err_segment() -> bool:
	for i in range(_segments.size()):
		if _segments[i].get("err", false):
			var clean_text: String = _segments[i].get("text", "")
			_segments[i] = {"text": clean_text, "err": false}
			bug_count = maxi(0, bug_count - 1)
			SoundManager.play_sfx("bug_fix", -5.0, randf_range(0.96, 1.08))
			if not GameState.has_skill("rubber_duck_lint"):
				GameState.energy = clampf(GameState.energy - 0.5, 0.0, 100.0)
			GameState.stats_changed.emit()
			if GameState.check_game_over():
				return true
			_render_code_output()
			_update_status()
			if is_completed:
				status_label.text = StoryData.tr_ui("ide_ready", "Build Ready! (Bugs: %d)") % bug_count
			return true
	return false


func _type_next_chunk(is_ai: bool = false) -> void:
	if not is_equal_approx(GameState.active_gig_scope_multiplier, _last_scope_multiplier):
		_rebuild_target_code(false)

	var target_len := _target_code.length()
	var remaining := target_len - total_chars_typed
	if remaining <= 0:
		return

	var chunk_size := GameState.get_ai_chars_per_tick() if is_ai else GameState.get_chars_per_keystroke()
	var step := mini(chunk_size, remaining)
	var chunk := _target_code.substr(total_chars_typed, step)
	total_chars_typed += step

	var err_chance := (GameState.get_fatigue_typo_chance() * 0.35) if is_ai else GameState.get_fatigue_typo_chance()
	var is_err := randf() < err_chance
	if is_err:
		bug_count += 1
	_segments.append({"text": chunk, "err": is_err})

	if not is_ai:
		_caret_visible = true
		_caret_blink_accum = 0.0
		if is_err:
			SoundManager.play_sfx("key_err", -5.0, randf_range(0.95, 1.05))
		else:
			var is_space_or_enter := chunk.ends_with("\n") or chunk.ends_with(" ") or chunk.strip_edges() == ""
			SoundManager.play_typing_sfx("space" if is_space_or_enter else "alpha", -4.0)

	if not is_ai:
		var energy_step := 0.105 if GameState.has_skill("architect_zen") else 0.15
		GameState.energy = clampf(GameState.energy - energy_step, 0.0, 100.0)
		if GameState.check_game_over():
			return
		if GameState.energy < 25.0:
			GameState.check_low_warnings()
	GameState.stats_changed.emit()

	var pct := clampf((float(total_chars_typed) / float(target_len)) * 100.0, 0.0, 100.0)
	gig_progress.value = pct
	_update_status()

	if pct >= 45.0 and not has_triggered_midgig_ping and not GameState.active_gig_is_dark:
		has_triggered_midgig_ping = true
		GameState.trigger_random_client_ping()
		if not is_equal_approx(GameState.active_gig_scope_multiplier, _last_scope_multiplier):
			_rebuild_target_code(false)
			pct = clampf((float(total_chars_typed) / float(_target_code.length())) * 100.0, 0.0, 100.0)
			gig_progress.value = pct
			_update_status()

	if total_chars_typed >= _target_code.length():
		is_completed = true
		gig_progress.value = 100.0
		submit_btn.disabled = false
		_render_code_output()
		status_label.text = StoryData.tr_ui("ide_ready", "Build Ready! (Bugs: %d)") % bug_count
	else:
		_render_code_output()


func _render_code_output() -> void:
	code_output.clear()
	var prefix: String = _active_template.get("preview_prefix", "")
	if prefix != "":
		code_output.append_text(prefix)

	var use_line_nums: bool = _active_template.get("line_numbers", false)
	var line_num := 1
	if use_line_nums and not _segments.is_empty():
		code_output.append_text("[color=#6e7da2]%02d | [/color]" % line_num)

	for seg in _segments:
		var txt: String = seg.get("text", "")
		if use_line_nums and txt.contains("\n"):
			var parts := txt.split("\n")
			for p_idx in range(parts.size()):
				var part := parts[p_idx]
				if part != "":
					if seg.get("err", false) and p_idx == parts.size() - 1:
						code_output.append_text("[color=#ff5555]%s#ERR[/color]" % part)
					else:
						code_output.append_text(part)
				if p_idx < parts.size() - 1:
					line_num += 1
					code_output.append_text("\n[color=#6e7da2]%02d | [/color]" % line_num)
		else:
			if seg.get("err", false):
				code_output.append_text("[color=#ff5555]%s#ERR[/color]" % txt)
			else:
				code_output.append_text(txt)

	if total_chars_typed >= _target_code.length():
		_last_caret_rendered = false
		code_output.append_text("\n[color=#8be9fd]// EOF — All required code written.[/color]")
	else:
		var show_caret := _caret_visible and not is_completed and not is_deployed and not GameState.is_paused and GameState.tutorial_step >= 2
		_last_caret_rendered = show_caret
		if show_caret:
			code_output.append_text("[b][color=#ffe066]|[/color][/b]")

	if _post_deploy_note != "":
		code_output.append_text(_post_deploy_note)


func _update_status() -> void:
	if is_completed and not is_deployed:
		status_label.text = StoryData.tr_ui("ide_ready", "Build Ready! (Bugs: %d)") % bug_count
	elif bug_count > 0:
		status_label.text = StoryData.tr_ui("ide_progress_bugs", "Progress: %d%% | Bugs: %d [Del/Bksp to fix]") % [int(gig_progress.value), bug_count]
	else:
		status_label.text = StoryData.tr_ui("ide_progress", "Progress: %d%% | Bugs: 0") % [int(gig_progress.value)]


func _on_submit_pressed() -> void:
	if is_deployed or submit_btn.disabled or _awaiting_deploy_result:
		return
	_awaiting_deploy_result = true
	submit_btn.disabled = true
	SoundManager.play_sfx("ui_click")
	var deploy_thought := GameState.trigger_action_monologue("deploy_start")
	if deploy_thought != "":
		_post_deploy_note = "\n\n" + deploy_thought
		_render_code_output()
		_pending_submit_after_vn = true
		status_label.text = StoryData.tr_ui("ide_deploying", "Deploying build...")
	else:
		status_label.text = StoryData.tr_ui("ide_deploying", "Deploying build...")
		_dispatch_submit()


func _on_vn_monologue_finished() -> void:
	if _pending_submit_after_vn:
		_pending_submit_after_vn = false
		_dispatch_submit()


func _dispatch_submit() -> void:
	if GameState.should_trigger_boss_battle(bug_count):
		boss_battle_requested.emit(bug_count)
	else:
		GameState.submit_gig_build(bug_count)


func complete_after_boss_battle(outcome: Dictionary) -> void:
	var won: bool = bool(outcome.get("victory", false))
	var cancelled: bool = bool(outcome.get("project_cancelled", false))
	if won:
		for i in range(_segments.size()):
			if _segments[i].get("err", false):
				_segments[i]["err"] = false
		bug_count = 0
		_awaiting_deploy_result = true
		submit_btn.disabled = true
		_render_code_output()
		GameState.submit_gig_build(0)
	elif cancelled:
		is_deployed = true
		_awaiting_deploy_result = false
		submit_btn.disabled = true
		_post_deploy_note = (
			"\n\n[color=#ff5555]// PROJECT CANCELLED: 3 failed boss deployments in a row ($0 payout).[/color]"
			if StoryData.current_lang == "en"
			else "\n\n[color=#ff5555]// PROYEK DIBATALKAN: 3x gagal deploy boss berturut-turut (Rp0).[/color]"
		)
		_render_code_output()
		status_label.text = StoryData.tr_ui("ide_cancelled_status", "Project Cancelled (3 Boss Losses) — Find a new gig")
		if GameState.tutorial_step >= 3 and not GameState.is_vn_active and GameState.pending_ending == "" and GameState.game_over_reason == "":
			GameState.is_paused = false
		GameState.stats_changed.emit()
	else:
		_awaiting_deploy_result = false
		submit_btn.disabled = false
		var losses := int(outcome.get("losses_after", GameState.active_gig_boss_losses))
		status_label.text = StoryData.tr_ui("ide_boss_retry_status", "Build Ready! (Boss Defeats: %d/%d)") % [losses, GameState.MAX_BOSS_LOSS_STREAK]
		if GameState.tutorial_step >= 3 and not GameState.is_vn_active and GameState.pending_ending == "" and GameState.game_over_reason == "":
			GameState.is_paused = false
		GameState.stats_changed.emit()


func _reset_for_new_gig(payout: int = GameState.BASE_INITIAL_GIG_PAYOUT, scope_mult: float = 1.0, is_dark: bool = false, preferred_types: Array = [], preferred_file: String = "", lang_id: String = "", is_rush: bool = false) -> void:
	GameState.start_new_gig(payout, scope_mult, is_dark, lang_id, is_rush)
	total_chars_typed = 0
	bug_count = 0
	is_completed = false
	is_deployed = false
	_awaiting_deploy_result = false
	_pending_submit_after_vn = false
	has_triggered_midgig_ping = false
	_segments.clear()
	_post_deploy_note = ""
	_apply_template_for_active_gig(preferred_types, preferred_file)
	_rebuild_target_code(true)
	gig_progress.value = 0.0
	submit_btn.disabled = true
	_render_code_output()
	_update_status()


func _on_client_ping_resolved(_accepted: bool, _event_data: Dictionary) -> void:
	var dark_contracts: Dictionary = GameState.DARK_GIG_CONTRACTS
	for flag in dark_contracts.keys():
		if GameState.story_flags.get(flag, false):
			GameState.story_flags.erase(flag)
			var cfg: Dictionary = dark_contracts[flag]
			_reset_for_new_gig(cfg["payout"], cfg["scope"], true, [], cfg["file"])
			GameState.send_ambient_message(GameState.get_active_client_label(), "Encrypted %s contract locked: %s ($%d)." % [cfg["label"], _active_template["filename"], GameState.get_scaled_gig_payout(cfg["payout"])])
			GameState.trigger_action_monologue("search_gig_dark")
			return

	var normal_contracts: Dictionary = GameState.NORMAL_GIG_CONTRACTS
	for flag in normal_contracts.keys():
		if GameState.story_flags.get(flag, false):
			GameState.story_flags.erase(flag)
			var cfg: Dictionary = normal_contracts[flag]
			_reset_for_new_gig(cfg["payout"], cfg["scope"], false, cfg["types"], "", str(cfg.get("lang", "")), str(cfg.get("variant", "")) == "rush")
			var tag_label: String = cfg.get("tag_id", cfg.get("tag", "Standard")) if StoryData.current_lang == "id" else cfg.get("tag_en", cfg.get("tag", "Standard"))
			GameState.send_ambient_message(
				GameState.get_active_client_label(),
				"Gig #%02d (%s) — %s ($%d)" % [GameState.active_gig_number, _active_template["filename"], tag_label, GameState.get_scaled_gig_payout(cfg["payout"])]
			)
			GameState.trigger_action_monologue(cfg["mono"])
			return

	if not is_deployed and not is_equal_approx(GameState.active_gig_scope_multiplier, _last_scope_multiplier):
		_rebuild_target_code(false)
		var pct := clampf((float(total_chars_typed) / float(_target_code.length())) * 100.0, 0.0, 100.0)
		gig_progress.value = pct
		_render_code_output()
		_update_status()

	if GameState.story_flags.get("chose_revise_code", false):
		GameState.story_flags.erase("chose_revise_code")
		_awaiting_deploy_result = false
		is_deployed = false
		is_completed = total_chars_typed >= _target_code.length()
		submit_btn.disabled = not is_completed
		var narration = StoryData.get_story("story_deploy_narration", "narration_revise")
		_post_deploy_note = narration.get("text", "")
		GameState.trigger_custom_monologue(
			[StoryData.tr_ui("narration_revise_vn")],
			"Revising Build",
			"#ffb86c"
		)
		_render_code_output()
		if is_completed:
			status_label.text = StoryData.tr_ui("ide_revising", "Revising Build! (Bugs: %d)") % bug_count
		else:
			_update_status()
		return

	if GameState.story_flags.get("passed_to_coworker", false) and not is_deployed:
		GameState.story_flags.erase("passed_to_coworker")
		_awaiting_deploy_result = false
		for i in range(_segments.size()):
			if _segments[i].get("err", false):
				_segments[i]["err"] = false
		bug_count = 0
		var earned := GameState.payout_active_gig(0)
		is_deployed = true
		SoundManager.play_sfx("cash", -4.0)
		var narration = StoryData.get_story("story_deploy_narration", "narration_coworker")
		_post_deploy_note = StoryData.localize_currency_in_text(narration.get("text", "") % earned)
		GameState.trigger_custom_monologue(
			[StoryData.tr_ui("narration_coworker_vn1"), StoryData.localize_currency_in_text(StoryData.tr_ui("narration_coworker_vn2") % earned)],
			"Co-worker Assist",
			"#8be9fd"
		)
		GameState.notify_gig_deployed()
		_render_code_output()
		status_label.text = StoryData.tr_ui("ide_coworker_status", "Shipped via Co-worker (0 Bugs)")
		return

	if _awaiting_deploy_result and not is_deployed and str(_event_data.get("id", "")).begins_with("outcome_"):
		_awaiting_deploy_result = false
		is_deployed = true
		if GameState.active_gig_is_dark:
			if bug_count == 0:
				SoundManager.play_sfx("cash", -3.0)
				_post_deploy_note = "\n\n[color=#ff4d6d]// MC: \"Darknet drop complete. Zero traces left behind.\"[/color]"
				status_label.text = StoryData.tr_ui("ide_dark_clean_status", "Darknet Drop Clean! (0 Bugs)")
				GameState.trigger_action_monologue("deploy_dark_clean")
			else:
				SoundManager.play_sfx("deploy_bug", -3.0)
				_post_deploy_note = "\n\n[color=#ff5555]// MC: \"Left %d bugs in a darknet drop... yikes.\"[/color]" % bug_count
				status_label.text = StoryData.tr_ui("ide_dark_buggy_status", "Darknet Drop with %d Bugs") % bug_count
				GameState.trigger_action_monologue("deploy_dark_buggy")
		elif bug_count == 0:
			SoundManager.play_sfx("deploy_success", -4.0)
			var narration = StoryData.get_story("story_deploy_narration", "narration_clean")
			_post_deploy_note = narration.get("text", "")
			status_label.text = StoryData.tr_ui("ide_clean_status", "Deployed Clean! (0 Bugs)")
			GameState.trigger_custom_monologue(
				[StoryData.tr_ui("narration_clean_vn1"), StoryData.tr_ui("narration_clean_vn2")],
				"Clean Deploy",
				"#50fa7b"
			)
		else:
			SoundManager.play_sfx("deploy_bug", -4.0)
			var narration = StoryData.get_story("story_deploy_narration", "narration_buggy")
			_post_deploy_note = narration.get("text", "") % bug_count
			status_label.text = StoryData.tr_ui("ide_buggy_status", "Deployed with %d Bugs") % bug_count
			GameState.trigger_custom_monologue(
				[StoryData.tr_ui("narration_buggy_vn1") % bug_count, StoryData.tr_ui("narration_buggy_vn2")],
				"Rough Deploy",
				"#ff5555"
			)
		GameState.notify_gig_deployed()
		_render_code_output()


func _on_day_ended(day_num: int) -> void:
	if is_deployed and day_num < GameState.MAX_DAYS:
		_reset_for_new_gig(450, 1.0, false)
