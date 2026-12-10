# Redemption Overhaul

[![Redemption Overhaul](https://img.shields.io/badge/Mod-Redemption%20Overhaul-8B0000?style=flat-square)](https://github.com/)
[![Iron Will Interactive *](https://img.shields.io/badge/Iron%20Will%20Interactive-%2A-FF6B35?style=flat-square)](https://github.com/)
[![Project Zomboid](https://img.shields.io/badge/Project%20Zomboid-42-5C8A4E?style=flat-square&logo=steam)](https://projectzomboid.com/)
[![Build target](https://img.shields.io/badge/versionMin-42.0.0-blue?style=flat-square)](Contents/mods/RedemptionOverhaul/42/mod.info)
[![Workshop](https://img.shields.io/badge/Workshop-private-lightgrey?style=flat-square)](workshop.txt)

**Redemption Overhaul** by **Iron Will Interactive \*** is a quality-of-life and arcade-feel overhaul for **Project Zomboid Build 42**: lighter survival pressure, richer loot, faster combat pacing, player-friendly vehicles, and custom branding (logo and title media). Sandbox toggles are intended to let hosts dial features up or down without ripping out the whole pack.

## Table of contents

- [Arcade survival layer](#arcade-survival-layer)
- [Trait and occupation redesign (concept)](#trait-and-occupation-redesign-concept)
- [Ammo abundance and reserve magazines](#ammo-abundance-and-reserve-magazines)
- [Weapon damage multipliers](#weapon-damage-multipliers)
- [Auto-hotwire and occupation speed tiers](#auto-hotwire-and-occupation-speed-tiers)
- [Logo and title media](#logo-and-title-media)
- [Install and paths](#install-and-paths)
- [Credits](#credits)

## Arcade survival layer

Redemption targets **fun survival** instead of grim attrition:

- **Fast TTK zombies** — weaker sandbox zombie lore (low toughness/strength/armor, mostly shamblers with a **low random sprinter %**, multi-hit melee, no drag-down) so fights end quickly.
- **Rich loot** — higher `*LootNew` sandbox multipliers and global loot modifiers in `defines.lua` so food, tools, cookware, and ammo categories spawn more often.
- **BOTW-style meal healing** — eating (especially cooked meals) restores general health via `Redemption/RedemptionArcade.lua`, on top of normal hunger/thirst.
- **Starter economy** — new characters receive cash bundles, loose money, a cooking kit, and a duffel; vanilla starter kit remains enabled in the default Apocalypse preset shipped with the mod.
- **Slower needs drain / faster recovery** — sandbox `StatsDecrease`, `EndRegen`, and related globals tuned for a lighter day-to-day loop.

Hooks and presets live under `Contents/mods/RedemptionOverhaul/42/media/lua/` (not documented here file-by-file to avoid stale paths in clones).

## Trait and occupation redesign (concept)

Redemption is building a **trait web**: occupations and traits are not isolated buffs but nodes in a graph (foraging, combat, vehicles, crafting). Planned direction:

- Occupations grant **role identity** (loot bias, crafting access, vehicle affinity) rather than only XP bonuses.
- **Synergy traits** unlock when connected “neighbor” traits are taken (locksmith ↔ burglar-adjacent roles, chef ↔ farming, etc.).
- **Occupation multipliers** feed other systems (e.g. auto-hotwire speed tiers below) so the same sandbox toggle can scale per profession.

Design docs and tables will live in this README and sandbox `RedemptionArcade` keys as the system lands.

## Ammo abundance and reserve magazines

**Design targets** (toggleable via sandbox / `RedemptionArcade` when wired):

| Setting | Default intent |
|--------|----------------|
| Ammo loot multiplier | ~3–4× effective spawn rate for ammo categories on top of sandbox `AmmoLootNew` |
| Ammo box yield multiplier | Opening a box grants extra rounds (multiples of vanilla 20/25/50 counts) |
| Extra magazine count | ~50 full backup magazines per compatible gun where the engine allows; otherwise max practical stack per weapon type |

Vanilla boxes (e.g. `OpenBoxOfBullets20` / `50`) remain the base recipes; the arcade layer boosts output or duplicate rolls instead of replacing game scripts.

## Weapon damage multipliers

**Design targets:**

| Setting | Default intent |
|--------|----------------|
| `WeaponDamageMultiplier` | **2.5×** melee and firearm hit damage vs vanilla (host-adjustable) |
| Toggle | Off = vanilla damage; On = applies extra hit damage via `Events.OnWeaponHitXp` (uses hit `damage` param) |

Keeps TTK low even when sandbox zombie toughness is raised for special servers.

## Auto-hotwire and occupation speed tiers

Replaces “everyone is a Burglar” with **one-key / on-entry start**:

1. Player enters driver seat (or presses the normal engine keybind).
2. Mod skips lockpick/hotwire minigame and trait checks when the sandbox toggle is on.
3. **Delay before engine start** depends on occupation tier (multiplier on a ~1.2 s base beat):

| Tier | Example occupations | Delay factor |
|------|----------------------|--------------|
| Instant | Burglar, Mechanics | ~0.05× (near-instant) |
| Fast | Electrician, Engineer, Repairman | ~0.15× |
| Standard | Most other professions | 1.0× |
| Slow | Unemployed / low-skill flavor roles | ~1.25× (optional) |

Doors may still need smashing unless `VehicleEasyUse` / unlock helpers are enabled separately.

## Logo and title media

| Asset | Status |
|-------|--------|
| Menu logo | Custom `RedemptionOverhaul_Logo.png` wired in `MainScreen.lua` |
| Title background `.bik` | **Vanilla 1080p60 BIKi** in mod folder for stability; custom BIK must be Bink 1 @ 1920×1080 @ 60 fps before swap |
| Poster | `42/poster.png` for Steam workshop listing |
| Playlist notes | `title_background_playlist.txt` (rotation plan; optional merge) |

Do not overwrite the Steam install `title_screen_background.bik`; ship overrides only inside this mod’s `media/videos/`.

## Install and paths

```text
C:\Users\herre\Zomboid\Workshop\RedemptionOverhaul\
├── README.md                 ← this file
├── workshop.txt              ← Steam workshop metadata
└── Contents\mods\RedemptionOverhaul\42\
    ├── mod.info
    ├── poster.png
    └── media\                  ← assets + lua (large tree)
```

Enable **Redemption Overhaul** (`id=RedemptionOverhaul`) in the PZ mod list for **Build 42+**.

## Credits

- **Redemption Overhaul** / **Project Redemption**
- **Iron Will Interactive \***
- Built for **Project Zomboid Build 42** (`versionMin=42.0.0`)

game content © respective owners.