# DEADLINE & KOSAN *(Deadline & Rent)*

A 2D desktop life-simulator & visual novel built with **Godot 4.7 (`GL Compatibility`)** where you play as a freshly laid-off software developer trying to survive **7 days as a freelancer**—balancing rent, health, sanity, family, love, goofy non-technical clients, and tempting Darknet contracts.

## Features
- **Illustrated Layoff Prologue**: Dedicated opening visual novel scene (`OpeningScene`) with custom artwork, rain-and-piano BGM, and live language/skip controls.
- **Multi-Language Interactive IDE**: Mash keys to code across **8 normal freelance stacks** (Go, React TSX, Python, PostgreSQL, Rust WASM, Godot GDScript, Kotlin Android, Swift iOS) and **4 fictional Darknet contracts**, each with its own unique client and syntax-themed editor.
- **Tech-Blind Goofy Client Requests**: Context-aware mid-gig scope-creep pings matched strictly to your current project domain—spoken in hilarious non-technical client language.
- **Survival, Bonds & Side Quests (Days 1–7)**:
  - Track **Energy, Hunger, Hygiene, Sanity**, and **Partner, Client, and Mom** bonds via custom SVG HUD icons with live tooltips.
  - Manage a guided Day 1 tutorial, **12 non-repeating random events** across Days 2–7, flirty/spicy partner chatlog replies, **Shop & Daily Subscriptions** (CPU/RAM upgrades, Netplik, GoTek, AI Copilot), and **4 major Side Quests** (Day 2 Mom's meds, Day 3 Partner's Cat ER surgery, Day 5 Client VIP Bounty, Day 6 Ibu Kos Rent Deal).
- **12 Dedicated Endings & Game Overs**: 6 Week-Complete Endings and 6 multi-character VN Game Over scenes with custom illustrations and CRT monitor glitch/shutdown animations for critical stat failures.
- **Full Audio Engine (`SoundManager`)**: 6 looping BGM tracks (Main Menu, Opening, Gameplay, Darknet, Good Ending, Bad Ending) + 11 SFX with crossfading and mute toggle.
- **Bilingual Live Toggle (`ID` default / `EN`) + Compact Rupiah (`Rp` `k`/`m`/`b`)**: Play in casual Indonesian (with automatic `Rp` currency formatting) or switch live to English (`$`) at any time.

## Controls & Shortcuts
| Input | Action |
|---|---|
| **Any letter/symbol key** | Code inside the IDE |
| **`Backspace` / `Delete`** | Fix one red `#ERR` bug segment in the IDE |
| **`Space` / `Enter` / Left Click** | Complete typewriter text or advance VN dialogue |
| **Top HUD `ID`/`EN` button** | Switch Bahasa Indonesia (`Rp`) ↔ English (`$`) live |
| **Top HUD Speaker button** | Mute / unmute music & SFX |
| **`F9`** or **`Ctrl+Shift+C`** | Toggle the Dev Cheat Console (modify stats, jump days, trigger endings) |

## Running Locally
1. Install **Godot 4.7+** (GL Compatibility renderer).
2. Clone this repository:
   ```bash
   git clone -b stable https://github.com/kangketikonlen/work-and-life.git
   ```
3. Open `project.godot` in the Godot Editor and press **F5** (or run `godot --path .`).

## Documentation
- [Gameplay & Side Quests Guide](docs/GAMEPLAY.md)
- [All 12 Endings & Game Overs](docs/ENDINGS.md)
- [Project Architecture & Localization Guide](docs/ARCHITECTURE.md)
