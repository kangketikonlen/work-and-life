# Architecture & Developer Guide

## Directory Layout
```text
work-and-life/
├── autoload/
│   ├── game_state.gd       # Global stats, clock, quests, shop, pings, endings
│   ├── story_data.gd       # Bilingual JSON loader ("id"/"en") & IDR (k/m/b) currency formatter
│   └── sound_manager.gd    # Crossfading looping BGM + 8-channel SFX pool
├── assets/
│   ├── audio/
│   │   ├── bgms/           # 6 looping BGM WAVs (menu, opening, gameplay, darknet, endings)
│   │   ├── sfxs/           # 18 SFX WAVs (UI, typing, mechanical keys, deploy, phone, chime)
│   │   └── songs/          # 25 unique ~2-min OGG rhythm tracks (bgm_hangout_<cid>_r<1..5>.ogg)
│   ├── endings/            # 12 unique 16:9 illustrations for all endings & game overs
│   └── opening/            # 3 custom 1280x720 prologue illustrations
├── data/
│   ├── *.json              # English story, events, pings, monologues, hangouts, partner replies, UI labels
│   └── id/*.json           # Casual Bahasa Indonesia translations (1:1 ID parity)
├── scenes/
│   ├── main_menu.tscn      # Title screen with live ID/EN toggle
│   ├── opening_scene.tscn  # Dedicated multi-art layoff prologue
│   ├── desktop_main.tscn   # Main 3-column gameplay desktop + TopHUD + CheatConsole + ShutdownFX
│   ├── hangout_scene.tscn  # Dedicated daily Confidant Hangout & 4-lane rhythm game scene
│   ├── confidant_arcana_scene.tscn # Persona-style First Encounter Awakening & Rank MAX ceremony scene
│   ├── ide_window.tscn     # Multi-stack code typing IDE
│   ├── message_window.tscn # Docked chatlog
│   ├── chat_popup.tscn     # Interactive incoming message / call choice popup
│   ├── vn_dialogue_box.tscn# Bottom-anchored typewriter VN monologue box
│   ├── cheat_console.tscn  # F9 / Ctrl+Shift+C developer console
│   └── endings/*.tscn      # 12 dedicated ending & game-over scenes
└── scripts/                # GDScript controllers, procedural theme/SVG icons, chibi portrait renderer
```

---

## Core Autoloads
1. **`GameState` (`autoload/game_state.gd`):** Single source of truth for time (`1 real sec = 5 in-game mins`), survival meters, bonds, active gig context (`active_gig_type`, `active_gig_client_id/en`), all 4 side quests, shop/subscriptions, and game-over/ending evaluation.
2. **`StoryData` (`autoload/story_data.gd`):** Loads all 11 JSON categories for `"id"` (default) and `"en"`, emits `language_changed`, provides `tr_ui()`, `get_story()`, `format_money()`, and `localize_currency_in_text()` (automatically converting `$` figures to compact `Rp...k`/`m`/`b` when in Indonesian).
3. **`SoundManager` (`autoload/sound_manager.gd`):** Dual-player crossfading BGM engine + round-robin 8-player SFX pool with direct WAV fallback loading (`AudioStreamWAV.load_from_file`).

---

## Extending Content
- **Add a new gig stack:** Append an entry with `filename`, `gig_type`, `client_id`, `client_en`, `base_code`, `scope_1`, and `scope_2` to `GIG_TEMPLATES` in `scripts/ide_window.gd`, and add matching domain pings in `GameState.GIG_TYPE_PINGS` + `data/{,id/}story_client_pings.json`.
- **Add a new random event:** Add matching JSON entries to `data/story_events.json` and `data/id/story_events.json`, then add the event ID to `StoryDirector.RANDOM_EVENTS` in `scripts/story_director.gd`.
- **No raw emojis in UI text:** Use `AnimeUITheme.get_icon("<name>")` in `scripts/anime_ui_theme.gd` to rasterize crisp SVG icons in memory so fonts render cleanly on every OS.
