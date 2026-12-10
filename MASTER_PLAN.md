# Project REDEMPTION — Master implementation plan (Build 42)

**Audience:** Iron Will Interactive — approve or reject **one phase at a time**.  
**Baseline (“before”):** Vanilla **Apocalypse** preset (`Version = 6`) from the B42 install:  
`Steam/.../ProjectZomboid/media/lua/shared/Sandbox/Apocalypse.lua`.  
The mod currently ships a **byte-identical** copy at `Contents/mods/RedemptionOverhaul/42/media/lua/shared/Sandbox/Apocalypse.lua` (numbers below are vanilla; green compare column on `index.html` is the **target**, not live sandbox yet).

**Mod root (all paths below are relative to):**  
`ProjectREDEMPTION/Contents/mods/RedemptionOverhaul/42/`

**B42 feasibility (Dec 2026 cross-check — summary):**

| Mechanism | Supported approach |
|-----------|-------------------|
| Sandbox tuning | Dedicated preset `media/lua/shared/Sandbox/Redemption.lua` + optional `media/sandbox-options.txt` → `SandboxVars.RedemptionOverhaul.*` |
| Hit damage scaling | `Events.OnHitZombie` (and/or weapon/instance modifiers) — **not** `OnWeaponHitXp` (XP only) |
| Eat / meal effects | Hook `ISEatFoodAction:complete` or `Events.OnEat` + shared `RedemptionArcade.lua` |
| Recipes B42 | `craftRecipe` in `media/scripts/**/*.txt` (+ Lua `RecipeSmithPZ` data driver) |
| Vehicles / hotwire | `ISHotwireVehicle`, `ISVehicleMenu`, on-enter seat client events; sandbox `VehicleEasyUse` |
| Loot | Sandbox `*LootNew` + `LootFactor` keys; optional distribution Lua merges |
| Traits / CC | Vanilla `CharacterCreationProfession.lua` + `CharacterTraitDefinition` / professions — **custom trait web UI is non-trivial** (custom screen or controlled overrides) |
| Lighting | Sandbox `NightDarkness`, `NightLength`, fog/rain sliders — **interior/street “readability” may need asset/shader work beyond Lua** |
| Movement speed | Mixed: moodles, traits, `MultiplierConfig`, possible modData modifiers — **exact walk/run multipliers need engine-safe hooks (confirm in test)** |

**Already in repo (not a phase deliverable):** `MainScreen.lua` logo, `mod.info`, `poster.png`, installer, `index.html` compare/matrix (**JS only**), legal/docs.  
**Partial / misleading today:** `OCCUPATION_PROFILES` on the site; README claims arcade Apocalypse tuning — **file is still vanilla**.

---

## How to use this document

1. Read the phase **status** line.  
2. Confirm each row’s **Redemption target** (edit targets in this file if marketing numbers change).  
3. Check **pending-IronWill** rows — do not implement until confirmed.  
4. Mark: `[ ] Phase N approved by IronWill — date ______`

Status codes: **planned** · **partial** (doc/UI or wrong file) · **pending-IronWill**

---

## Phase 1 — Trait web, point budget & abilities overhaul

**Goal:** Shared trait budget with linked trade-offs (e.g. strength/muscle ↔ speed/agility), synergy unlocks on a graph, and action-driven ability growth beyond flat vanilla perks.

| ID | Setting / behavior | Vanilla (B42) | Redemption target | B42 hook / path | Status |
|----|-------------------|-----------------|-------------------|-----------------|--------|
| 1.1 | Trait selection model | Independent positive/negative traits; mutual exclusivity in CC UI | **Single shared point pool**; picking linked trait A reduces linked B automatically | Custom CC flow or modded `media/lua/client/OptionScreens/CharacterCreationProfession.lua` + `media/lua/shared/Redemption/TraitWeb.lua` | planned |
| 1.2 | Shared pool size | `CharacterFreePoints = 0` (+ trait point costs per vanilla defs) | **TBD points** in pool (host option) | `sandbox-options.txt` + `TraitWeb.lua` | pending-IronWill |
| 1.3 | Per-trait costs | Vanilla per-trait point costs in profession defs | **TBD** cost table per trait node | Data: `Redemption/trait_web.json` or Lua table | pending-IronWill |
| 1.4 | Linked pair example | No auto trade-off | Strength/muscle fill **TBD** ↔ speed/agility drain **TBD** (same pool) | `TraitWeb.lua` solver on `onTraitPicked` | pending-IronWill |
| 1.5 | Synergy unlocks | None | Neighbor traits/occupations unlock extra nodes (chef↔farming, etc.) | `TraitWeb.lua` + modData on character | planned |
| 1.6 | Action-driven “ability stats” | XP/perks only | Milestones from fight/drive/cook/scavenge → growth + web trait unlocks | `Redemption/AbilityStats.lua` — `Events.OnWeaponHitXp`, driving, crafting completes | planned |
| 1.7 | Starter occupation choice | Vanilla gates (e.g. Burglar hotwire) | Occupations = **identity**, not hard gates to systems | Phases 6 + 10; CC text only until wired | planned |

**IronWill — confirm:** pool size; per-trait costs; which pairs are hard-linked vs soft-suggested; whether CC is full custom UI or patched vanilla screen.

`[ ] Phase 1 approved by IronWill — date ______`

---

## Phase 2 — Combat overhaul

**Goal:** Arcade TTK (weak zeds + optional player damage buff) plus room for a deeper combat pass (feedback, stamina in fights — **second pass numbers TBD**).

### 2A — Sandbox zombie lore (Apocalypse baseline)

| ID | Setting | Vanilla Apocalypse | Redemption target (`index.html`) | Hook / path | Status |
|----|---------|-------------------|----------------------------------|-------------|--------|
| 2.1 | Zombie speed mode | `ZombieLore.Speed = 4` (**Random**), `SprinterPercentage = 0` → no sprinters in practice | **Speed = 4** (Random) — mostly shamblers / fast shamblers | `Sandbox/Redemption.lua` → `ZombieLore` | planned |
| 2.1b | Random sprinter rate | **0%** sprinters on Apocalypse | **Low single-digit %** — default proposal **4%** sprinters (below Extinction preset **6**); host-tunable | `ZombieLore.SprinterPercentage` + advanced sandbox % if required | pending-IronWill |
| 2.2 | Strength / toughness | `Strength = 2`, `Toughness = 4` | **1** / **1** (weak, fragile) | same | planned |
| 2.3 | Armor factor | `ZombiesArmorFactor = 2.0` | **0.5×** | same | planned |
| 2.4 | Multi-hit melee | `MultiHitZombies = false` | **true** | top-level sandbox key | planned |
| 2.5 | Drag-down | `ZombiesDragDown = true` | **false** | `ZombieLore` | planned |

### 2B — Player weapon damage (arcade toggle)

| ID | Setting | Vanilla | Redemption target | Hook / path | Status |
|----|---------|---------|-------------------|-------------|--------|
| 2.6 | `WeaponDamageMultiplier` | **1.0×** (implicit) | **2.5×** melee + firearms (toggle off = vanilla) | `Redemption/RedemptionArcade.lua` — register **`Events.OnHitZombie`** (fix README: not `OnWeaponHitXp`) | planned |
| 2.7 | Deeper combat pass | Vanilla hit feedback / stamina | **TBD** (root README roadmap) | TBD after playtest | pending-IronWill |

**IronWill — confirm:** 2.5× final; whether firearms and melee use one multiplier; scope of “deeper combat pass” for v1 vs later.

`[ ] Phase 2 approved by IronWill — date ______`

---

## Phase 3 — Cooking overhaul & recipes (Recipe Smith PZ)

**Goal:** Data-driven Smith recipes, risk/reward outcomes, stationary appliance hooks, meal items compatible with arcade eat/heal.

| ID | Setting / behavior | Vanilla | Redemption target | Hook / path | Status |
|----|-------------------|---------|-------------------|-------------|--------|
| 3.1 | Recipe set | Vanilla `craftRecipe` / cooking scripts | Smith catalog: omelet, grilled cheese, stir-fry stretch, bad combos → poison/burnt | `media/scripts/redemption/recipes_smith.txt` + `shared/Redemption/RecipeSmithPZ.lua` | planned |
| 3.2 | Appliance hooks | Stove/oven/campfire vanilla timed actions | Post-cook scan or `OnCreate` on outputs for burnt/undercooked Smith rules | Recipe callbacks + `RecipeSmithPZ.lua` | planned |
| 3.3 | Cooking skill gates | Per-recipe vanilla | Optional min Cooking per data row | Recipe data fields | pending-IronWill |
| 3.4 | Mood on failed craft | Vanilla unhappy on bad food | Failed Smith craft → **TBD** boredom/stress/unhappy | Item stats + eat hook | pending-IronWill |
| 3.5 | Meal heal formula (arcade) | Eat → hunger/thirst only | Draft: `3 + hunger×1.25`, ×**2.2** if cooked; burnt/rotten **0** | `RedemptionArcade.computeMealHeal` (see `RECIPE_SMITH_PZ_PLAN.md`) | pending-IronWill |
| 3.6 | Premium tier meals | — | `modData SmithTier=2` → **TBD** extra multiplier | `computeMealHeal` branch | pending-IronWill |

**IronWill — confirm:** heal formula; SmithTier multipliers; which appliances v1 must support.

`[ ] Phase 3 approved by IronWill — date ______`

---

## Phase 4 — Lighting overhaul

**Goal:** Brighter reads at night (interiors, streets, fights) without flat daylight (root README).

| ID | Setting | Vanilla Apocalypse | Redemption target | Hook / path | Status |
|----|---------|-------------------|-------------------|-------------|--------|
| 4.1 | Night darkness slider | `NightDarkness = 3` (mid) | **TBD** (lower = brighter; compare does not fix a number) | `Sandbox/Redemption.lua` | pending-IronWill |
| 4.2 | Night length | `NightLength = 3` | **TBD** | same | pending-IronWill |
| 4.3 | Fog / rain intensity | `MaxFogIntensity = 1`, `Rain = 3` | **TBD** | same | pending-IronWill |
| 4.4 | Map needs light | `Map.NeedsLight = true` | **TBD** (easier map read?) | same | pending-IronWill |
| 4.5 | Interior / street art pass | Vanilla tiles/lighting | Custom brightness / fixtures | **May require mapping or engine limits** — research spike | planned |

**IronWill — confirm:** target `NightDarkness` index (1–5); whether v1 is sandbox-only or includes map/lighting assets.

`[ ] Phase 4 approved by IronWill — date ______`

---

## Phase 5 — Movement speed & march momentum

**Goal:** Snappier baseline movement; meals spike peak speed; long walks stack “march” momentum (`index.html` survival/movement tables).

| ID | Setting | Vanilla | Redemption target | Hook / path | Status |
|----|---------|---------|-------------------|-------------|--------|
| 5.1 | Baseline walk/run feel | Apocalypse `MultiplierConfig` all **1.0**; vanilla trait speeds | Compare **~4/5** “snappier out of the gate” | `MultiplierConfig` and/or `RedemptionArcade` move modData; moodles | pending-IronWill |
| 5.2 | Peak speed (food buff) | Meal buffs limited | Up to **~5/5** while buff lasts | Timed buff on eat in `RedemptionArcade.lua` | pending-IronWill |
| 5.3 | March momentum | None | Extended walking ramps speed (road trips) | Client tick: distance walked → stacked modifier **TBD cap** | planned |
| 5.4 | Per-trait speed deltas | Traits (e.g. Athletic) | Web traits add **TBD** % per tier | Phase 1 trait data + move modifiers | pending-IronWill |
| 5.5 | Per-occupation speed deltas | Occupation XP only | Pillars bias effective speed **TBD** | Phase 10 multipliers | pending-IronWill |

**IronWill — confirm:** numeric multipliers or target % for 4/5 and 5/5; march stack rate and cap; PvP/multiplayer policy.

`[ ] Phase 5 approved by IronWill — date ______`

---

## Phase 6 — Hotwire tiers & vehicle QoL

**Goal:** On-seat auto-start (optional), skip hotwire minigame when enabled, engine delay scaled by occupation tier.

| ID | Setting | Vanilla | Redemption target | Hook / path | Status |
|----|---------|---------|-------------------|-------------|--------|
| 6.1 | Hotwire skill gate | Burglar / hotwire action ~**1.2 s** class delay | Auto-start when sandbox toggle on; skip lockpick/hotwire checks | Client: seat enter + `ISHotwireVehicle` / custom timed action | planned |
| 6.2 | Tier **Instant** | Same delay for all | **~0.05×** base (~**0.06 s** if base 1.2 s) — Burglar, Mechanic | `Redemption/OccupationTiers.lua` | planned |
| 6.3 | Tier **Fast** | — | **~0.15×** (~**0.18 s**) — Electrician, Engineer, Repairman | same | planned |
| 6.4 | Tier **Standard** | — | **1.0×** (~**1.2 s**) — most jobs | same | planned |
| 6.5 | Tier **Slow** | — | **~1.25×** (~**1.5 s**) — Unemployed (optional flavor) | same | planned |
| 6.6 | Doors / easy use | `VehicleEasyUse = false` | **true** (easier starts & QoL) | `Sandbox/Redemption.lua` + menu hooks | planned |
| 6.7 | Base delay constant | ~1.2 s (vanilla hotwire beat) | Host-adjustable **TBD** default 1.2 s | `sandbox-options.txt` | pending-IronWill |

**Note:** Site lists tiers; **in-game wiring is absent** (vanilla `ISHotwireVehicle` only).

**IronWill — confirm:** exact occupation → tier map for all professions; whether Slow tier ships in v1.

`[ ] Phase 6 approved by IronWill — date ______`

---

## Phase 7 — Loot abundance & ammo arcade

**Goal:** Match compare-table loot; ammo **~3–4× effective** with box yields and spare mags per `ProjectREDEMPTION/README.md`.

### 7A — Sandbox `*LootNew` (Apocalypse → Redemption)

| ID | Key | Vanilla | Redemption target | Hook / path | Status |
|----|-----|---------|-------------------|-------------|--------|
| 7.1 | `FoodLootNew` | **0.8** | **1.4** | `Sandbox/Redemption.lua` | planned |
| 7.2 | `CannedFoodLootNew` | **0.6** | **1.0** (compare: baseline second pass) | same | planned |
| 7.3 | `AmmoLootNew` | **0.6** | **2.4** (before arcade rolls) | same | planned |
| 7.4 | `RangedWeaponLootNew` | **1.2** | **1.6** | same | planned |
| 7.5 | `WeaponLootNew` | **0.6** | **1.0** | same | planned |
| 7.6 | `OtherLootNew` | **0.8** | **1.4** | same | planned |
| 7.7 | Abundant roll bias | `AbundantLootFactor = 3.0` (unchanged) | **TBD** tilt toward abundant tables | `defines.lua` or arcade loot pass | pending-IronWill |

### 7B — Arcade ammo (on top of sandbox)

| ID | Setting | Vanilla | Redemption target | Hook / path | Status |
|----|---------|---------|-------------------|-------------|--------|
| 7.8 | Effective ammo multiplier | 1× | **~3–4×** combined (sandbox + rolls) | `RedemptionArcade.lua` on container loot / open box | planned |
| 7.9 | Ammo box yield | Vanilla 20/25/50 per open | **TBD** multiple of vanilla counts | Hook open-box recipes / `OnCreate` | pending-IronWill |
| 7.10 | Extra full magazines | Vanilla stacks | **~50** full mags per compatible gun where possible | Distribution or spawn bonus **TBD** | pending-IronWill |

**IronWill — confirm:** 7.7 bias; box yield multiples; magazine policy (balance / MP).

`[ ] Phase 7 approved by IronWill — date ______`

---

## Phase 8 — Health & mood

**Goal:** BOTW-style general healing from meals; cooking loop rewards boredom/stress/comfort (`index.html` survival row).

| ID | Setting | Vanilla | Redemption target | Hook / path | Status |
|----|---------|---------|-------------------|-------------|--------|
| 8.1 | Health on eat | Hunger/thirst/calories; medical items for HP | Cooked meals restore **general health** (amount from Phase 3.5) | `RedemptionArcade.applyMealHeal` + eat hook | planned |
| 8.2 | Burnt / rotten meals | Unhappy / poison | **No** arcade heal | `computeMealHeal` guards | planned |
| 8.3 | Mood — cooking reward | Vanilla boredom/unhappy on food | Cooking **TBD** boredom/stress/comfort delta on quality meals | Eat + craft complete events | pending-IronWill |
| 8.4 | Mood — routine / base life | Vanilla moodles | Managed mood → chores “stay fun” ( **TBD** tuning ) | Moodle timers / sandbox `StatsDecrease` synergy | pending-IronWill |
| 8.5 | Injury / fracture | `BoneFracture = true`, `InjurySeverity = 2` | **TBD** arcade vs realistic | Sandbox keys | pending-IronWill |

**IronWill — confirm:** heal numbers (tie Phase 3.5); mood deltas per meal tier; injury sandbox for arcade mode.

`[ ] Phase 8 approved by IronWill — date ______`

---

## Phase 9 — Arcade sandbox layer (preset + `RedemptionArcade`)

**Goal:** Single playable **Redemption** preset matching compare tables; centralized toggles in `RedemptionArcade.lua` + optional `defines.lua` loot globals.

| ID | Setting | Vanilla Apocalypse | Redemption target | Hook / path | Status |
|----|---------|-------------------|-------------------|-------------|--------|
| 9.1 | Preset file | Uses `Apocalypse.lua` name in mod tree | New **`Sandbox/Redemption.lua`** (or retune `Apocalypse.lua` in mod only) | `media/lua/shared/Sandbox/` + menu preset registration | partial (file exists, **values vanilla**) |
| 9.2 | Needs drain | `StatsDecrease = 3` | **1** (slow drain — compare 1/5) | preset | planned |
| 9.3 | Stamina / endurance regen | `EndRegen = 3` | **5** (fast regen — compare 5/5) | preset | planned |
| 9.4 | Zombie config | See Phase 2 | Bundled in preset | preset | planned |
| 9.5 | Loot keys | See Phase 7 | Bundled in preset | preset | planned |
| 9.6 | `VehicleEasyUse` | **false** | **true** | preset | planned |
| 9.7 | Starter kit flag | `StarterKit = false` | README says “starter kit remains **enabled**” — **contradiction** | preset + arcade spawn | pending-IronWill |
| 9.8 | Starter economy | Vanilla spawn | Cash bundles, loose money, cooking kit, duffel (**TBD** item IDs/counts) | `RedemptionArcade.onNewCharacter` | pending-IronWill |
| 9.9 | `defines.lua` loot globals | Vanilla | Bumps per README (“arcade layer”) | `media/lua/shared/Redemption/defines_patches.lua` or safe inject | planned |
| 9.10 | Sandbox toggles | — | Per-feature on/off for hosts | `media/sandbox-options.txt` + `Translate/EN/Sandbox_EN.txt` | planned |
| 9.11 | Module shell | Missing | `shared/Redemption/RedemptionArcade.lua` | new | planned |

**IronWill — confirm:** preset name (keep “Apocalypse” vs “Redemption”); StarterKit true/false; starter item list.

`[ ] Phase 9 approved by IronWill — date ______`

---

## Phase 10 — Occupations as multipliers (universal pillars)

**Goal:** Jobs multiply universal ability pillars (combat, scavenge, vehicles, craft, engine) feeding hotwire, loot bias, and growth — **not** hard skill gates. Landing matrix is **preview only** until Lua reads the same data.

| ID | Setting | Vanilla | Redemption target | Hook / path | Status |
|----|---------|---------|-------------------|-------------|--------|
| 10.1 | Pillar model | Per-occupation XP/recipes | Five pillars **1–5** dots; baseline **2** for all in OG copy | `Redemption/occupation_pillars.lua` + data file | partial (`index.html` JS only) |
| 10.2 | Burglar pillars | — | combat **4**, scavenge **4**, vehicles **5**, craft **2**, engine **5** | Export from `OCCUPATION_PROFILES` → Lua | planned |
| 10.3 | Mechanic | — | 2, 3, 5, 4, 5 | same | planned |
| 10.4 | Electrician | — | 2, 2, 4, 4, 4 | same | planned |
| 10.5 | Engineer | — | 2, 2, 3, 5, 4 | same | planned |
| 10.6 | Repairman | — | 2, 3, 4, 4, 4 | same | planned |
| 10.7 | Chef | — | 1, 3, 2, 5, 3 | same | planned |
| 10.8 | Farmer | — | 2, 4, 3, 4, 3 | same | planned |
| 10.9 | Police Officer | — | 5, 2, 3, 2, 3 | same | planned |
| 10.10 | Fire Officer | — | 4, 2, 3, 2, 3 | same | planned |
| 10.11 | Nurse | — | 1, 2, 2, 3, 3 | same | planned |
| 10.12 | Unemployed | — | 2, 2, 2, 2, 2 | same | planned |
| 10.13 | Pillar → gameplay | — | **TBD** formula: e.g. loot roll × `(1 + 0.05×(pillar−2))` | Loot + craft + vehicle handlers | pending-IronWill |
| 10.14 | Remaining vanilla jobs | Vanilla list | **TBD** pillar rows for jobs not in site matrix | data file | pending-IronWill |
| 10.15 | Engine tier link | Burglar-only hotwire | pillar `engine` + Phase 6 tier table | `OccupationTiers.lua` | planned |

**IronWill — confirm:** pillar values for all B42 professions; math tying dots to loot/hotwire/XP; whether dots are cosmetic at launch or fully mechanical.

`[ ] Phase 10 approved by IronWill — date ______`

---

## Appendix A — Out of numbered phases (track separately)

| Item | Status |
|------|--------|
| Custom title `.bik` / playlist rotation | planned (vanilla BIK today) |
| GitHub Pages `ProjectREDEMPTION` index | planned |
| Align committed sandbox with compare column after Phase 9 | planned |
| **Planes** (aspirational) | not feasible until engine spike — root README |
| Marketing vs code drift (`OnWeaponHitXp`, StarterKit wording) | fix in README when phases land |

## Appendix B — IronWill question rollup (no guessing)

1. Trait web: pool size, costs, linked pairs, custom CC vs patched vanilla?  
2. Combat: lock **2.5×** damage; v1 scope of “deeper combat”?  
3. Cooking: heal formula + SmithTier; appliance list for v1?  
4. Lighting: target sandbox indices; asset pass in scope?  
5. Movement: numeric multipliers; march cap; MP rules?  
6. Hotwire: full profession → tier map; include Slow tier?  
7. Loot: abundant-factor bias; ammo box multiples; **50** mag rule literal?  
8. Mood/injury: per-meal mood numbers; fracture severity on arcade?  
9. Arcade preset: **StarterKit** true/false; starter spawn item list?  
10. Occupations: pillars for all jobs; formula from dots to mechanics?

---

## Appendix C — Suggested implementation order (dependency hint)

Does **not** override phase approval order:

1. **Phase 9** (preset shell + `RedemptionArcade.lua`)  
2. **Phases 2, 7, 6** (sandbox + hooks with clear numbers)  
3. **Phases 3, 8** (recipes + eat/heal)  
4. **Phases 5, 10, 1** (movement, occupations, trait web — highest UI/risk)  
5. **Phase 4** (lighting — may parallel art spike)

---

*Last updated: Dec 2026 — cross-checked against PZ B42 Apocalypse baseline, `index.html`, `ProjectREDEMPTION/README.md`, `RECIPE_SMITH_PZ_PLAN.md`, and repo Lua audit.*