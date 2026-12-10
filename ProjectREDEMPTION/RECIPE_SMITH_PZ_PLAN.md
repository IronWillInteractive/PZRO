# Recipe Smith PZ — living design (Redemption Overhaul)

> Edit freely. **No code in this file.** Implementation target: `42/media/lua/shared/Redemption/RecipeSmithPZ.lua` (+ small script/recipe assets later).

---

## Overview

Recipe Smith PZ extends Project Zomboid **Build 42** food crafting with **realistic base-ingredient combinations** (eggs, cheese, vegetables, etc.), **risk/reward cooking** (overcook or bad combos → burnt, gross, or poisonous results), and **meal-based health restoration** that plugs into the existing Redemption arcade eat hook (`RedemptionArcade.applyMealHeal`). The module should feel like deliberate kitchen play—not a loot sponge—and stay toggleable via sandbox when Redemption arcade config lands.

**Design principle — fully data-driven:** every craftable Smith meal is **one recipe data entry** (one row in a master list). The runtime reads fields only; **adding a new dish later = adding one data row**, not new Lua branches. See **Data schema** below for required fields and examples.

---

## Core mechanics

### Ingredient combinations (examples — edit/add rows)

- **Omelet (skillet):** `egg` ×2 + optional `cheese` / `pepper` / `mushroom` → `Redemption.OmeletSmith` (or reuse `Base.EggOmelette` pipeline)
- **Grilled cheese:** multi-step chain — see **Example: Grilled cheese** and **Ingredient catalog** below
- **Stir-fry base:** `pan` + `oil`? +任意 `FoodType` tags → evolved-style bowl (stretch goal)
- **Bad combo:** e.g. `egg` + `bleach` / `cleaning liquid` / rotten meat → **poison** flag (sandbox `EnablePoisoning` aware)
- **Rule ideas:**
  - [ ] Valid combos live only in the **Smith recipe data table** (one entry per recipe); engine code stays generic
  - [ ] Optional code-gen or script stubs from data → B42 `craftRecipe` (TBD); no hand-written per-recipe logic
  - [ ] Minimum Cooking skill gates (optional per recipe)
  - [ ] Ingredient tags: `base:egg`, `FoodType = Cheese`, etc. (vanilla tag system)

### Overcooking & failure outcomes

- **Undercooked:** vanilla `DangerousUncooked` / not `isCooked()` → existing warnings; no heal
- **Burnt:** `item:isBurnt()` → no BOTW heal (already skipped in `RedemptionArcade.computeMealHeal`)
- **Rotten:** `isRotten()` → same
- **Smith-specific “ruined meal”:** custom item or reskin with `cantEat` / high unhappy / `poisonPower` (TBD)
- **Triggers to research/hook:**
  - [ ] Heat-based burn (stove/oven/campfire timers — largely **Java**; may need post-cook Lua scan or custom timed action)
  - [ ] `OnCreate` recipe callback to set age/cooked/burnt/poison on output `Food` instances
  - [ ] Failed craft → output `Base.???` placeholder with negative mood

### Meal healing values (BOTW layer)

Existing hook (do **not** duplicate logic in Recipe Smith—**emit compatible Food items**):

| Outcome | Suggested heal behavior (via `RedemptionArcade`) |
|--------|---------------------------------------------------|
| Cooked smith meal | Base `3 + hunger×1.25`, ×`2.2` if cooked |
| Premium combo (cheese omelet) | Add modData `SmithTier=2` → optional multiplier in future `computeMealHeal` branch |
| Burnt / rotten | Heal `0` |
| Poisonous | Vanilla poison + heal `0` |

- [ ] Define per-recipe `SmithHealBonus` in recipe table (optional later tweak)

### Smith recipe template (use for all meals)

- [ ] **Heating source** — campfire, stove, oven, or other heat; player must place heat + container in valid setup
- [ ] **Container** — pan or pot on heat (forged variants optional)
- [ ] **Fat base** — butter and/or cooking oil in the container; **required** so food does not stick; missing fat → fail or stick/burn risk (TBD)
- [ ] **Prepared intermediates** — e.g. buttered bread, whisked eggs; **first-class craftable items** that later recipes consume (not implicit UI-only steps)
- [ ] **Final assembly** — add proteins, dairy, veg, etc. on heat with timed action
- [ ] **Overcook risk** — timer/skill/heat band → success meal vs burnt / inedible / ruined variant

### Example: Grilled cheese (multi-step chain)

1. **Heating source** — place **pan** or **pot** over **fire** / stove / other heat (same template as other skillet meals)
2. **Fat base** — add **butter** and/or **cooking oil** to the hot pan (prevents sticking; insufficient fat → [ ] stick penalty or auto-fail)
3. **Bread stage (pick one path):**
   - **Path A:** use **buttered bread** (prepared intermediate) in the pan
   - **Path B:** use **normal bread** + extra **butter** in pan (e.g. **two sticks**) to butter while heating
4. **Cheese** — place **cheese** on top of bread; press/melt on heat
5. **Result** — **grilled cheese** (cooked sandwich); **overcook** → **burnt / inedible grilled cheese** (no heal, high unhappiness, optional `isBurnt`)

---

## Ingredient catalog (recipe chains)

Each row is one **Smith chain** (edit/add rows). Quantities use **`item xN`**. **Output** / **Variant outputs** use **`= N item`** for the produced result. **Prepared outputs** (e.g. buttered bread) feed later rows.

| Base ingredient | Other ingredients / supporting items | Output | Variant outputs |
|-----------------|--------------------------------------|--------|-----------------|
| bread x2 | butter x1, knife x1 (or board x1) | = 2 buttered bread | = 2 pan-buttered bread (bread x2, butter x2, hot pan x1, fat base) |
| bread x1 | — | = 1 bread (vanilla pass-through) | = 1 stale bread (TBD) |
| pan x1 | fire x1 or stove x1 or heat source x1 | = 1 hot pan setup | craft blocked (no heat / no container) |
| hot pan x1 | butter x1 or cooking oil x1 | = 1 fat-coated pan state | stick/burn fail (butter x0, oil x0) |
| butter x1 | — | = 1 fat portion (spread or pan) | — |
| cooking oil x1 | — | = 1 fat portion (pan) | — |
| buttered bread x2 | cheese x1, hot fat-coated pan x1, heat x1 | = 1 grilled cheese | = 1 burnt grilled cheese |
| bread x2 | cheese x1, butter x2, butter x1 or oil x1, hot pan x1, heat x1 | = 1 grilled cheese | = 1 burnt grilled cheese; under-butter stick (TBD) |
| cheese x1 | — | = 1 cheese portion (melt/topping) | — |
| egg x2 | mixing utensil x1, milk x1 (optional) | = 1 omelet mix (intermediate) | — |
| egg x2 | pan x1, butter x1 or oil x1, heat x1 | = 1 omelet | = 1 burnt omelet |
| egg x2 | cheese x1, pan x1, butter x1 or oil x1, heat x1 | = 1 cheese omelet | = 1 burnt cheese omelet |
| raw chicken x1 | pan x1, butter x1 or oil x1, heat x1, salt x1 (optional) | = 1 cooked chicken (intermediate) | = 1 burnt chicken; = 1 unsafe raw chicken (undercook TBD) |
| raw steak x1 | pan x1, butter x1 or oil x1, heat x1 | = 1 cooked steak | = 1 burnt steak (doneness TBD) |
| raw fish x1 | pan x1, butter x1 or oil x1, heat x1 | = 1 cooked fish | = 1 burnt fish |
| bacon x2 | pan x1, heat x1 (extra fat x0 optional) | = 2 crispy bacon | = 2 burnt bacon |
| bell pepper x1, onion x1 | pan x1, butter x1 or oil x1, heat x1 | = 1 sautéed veg mix | = 1 burnt veg mix |
| potato x2 | pot x1, water x1, heat x1 OR pan x1, oil x1, heat x1 | = 2 boiled potato OR = 2 fried potato (TBD) | = 2 burnt potato; unsafe raw (TBD) |
| rice x1 or pasta x1 | pot x1, water x1, heat x1 | = 1 boiled starch | = 1 burnt pot mush (TBD) |
| salt x1, pepper x1 | dish in progress x1 | = 1 seasoned dish (heal tier +TBD) | — |
| rotten food x1 or bleach x1 | any inputs | = 1 poison slop | sandbox poisoning rules |
| veg mix x2, protein x1 | pan x1, oil x1, heat x1 | = 1 stir-fry (TBD) | = 1 burnt stir-fry |
| veg x2, protein x1 | pot x1, water x1, heat x1 | = 1 soup (stretch TBD) | = 1 scorched inedible soup |

**Roles (for planning — not separate columns):**

- **Fat base:** butter, cooking oil  
- **Prepared intermediate:** buttered bread, whisked eggs, cooked proteins, sautéed veg  
- **Final assembly:** grilled cheese, omelet, cheese omelet, stir-fry, soup  
- **Vanilla inputs to map:** bread, cheese, eggs, meats, vegetables, rice, pasta, salt/pepper — [ ] confirm exact `Base.*` ids in implementation pass  

---

## Data schema

Maps 1:1 to how **`RecipeSmithPZ.lua`** will store recipes: a **list of recipe tables**, **one table per recipe**. The generic engine loads this list; **no per-recipe code paths**.

### Required fields (every recipe entry)

| Field | Type (conceptual) | Notes |
|-------|-------------------|--------|
| `id` | string | Unique key, e.g. `smith_grilled_cheese_a` |
| `displayName` | string | UI / translation key |
| `baseIngredients` | list of `{ item, qty }` | Consumed primary inputs |
| `supportingIngredients` | list of `{ item, qty }` | Fat, utensils, optional extras, heat-proxy items (TBD) |
| `output` | `{ item, qty }` | Success product |
| `variantOutputs` | list of `{ item, qty, trigger }` | Overcook, stick-fail, poison, etc. |
| `heatingSource` | tags or list | e.g. `fire`, `stove`, `oven`, `any_heat` |
| `container` | tags or list | e.g. `pan`, `pot`, `forged_pan` |
| `fatRequired` | bool + min `{ butter qty }` or `{ oil qty }` | Anti-stick; fail or variant if unmet |
| `overcookRules` | object | Timer band, skill modifier, output → variant mapping |
| `skillMin` | number (optional) | Cooking level gate |
| `smithHealTier` | number (optional) | Passed to `RedemptionArcade` via modData |
| `chainsFrom` | list of recipe `id` (optional) | Prerequisites, e.g. requires `smith_buttered_bread` |
| `notes` | string (optional) | Designer comments |

### Example entry — omelet

| Field | Value |
|-------|--------|
| `id` | `smith_omelet` |
| `displayName` | Smith Omelet |
| `baseIngredients` | egg x2 |
| `supportingIngredients` | pan x1, butter x1 or cooking oil x1, heat x1 |
| `output` | = 1 omelet |
| `variantOutputs` | = 1 burnt omelet (trigger: overcook); = 1 ruined plate (trigger: rotten egg input TBD) |
| `heatingSource` | fire x1, stove x1, any_heat |
| `container` | pan x1 |
| `fatRequired` | yes — butter x1 **or** cooking oil x1 minimum |
| `overcookRules` | [ ] seconds on heat TBD → map success output to burnt variant |
| `skillMin` | 0 (edit) |
| `smithHealTier` | 1 |

### Example entry — cheese omelet

| Field | Value |
|-------|--------|
| `id` | `smith_cheese_omelet` |
| `displayName` | Smith Cheese Omelet |
| `baseIngredients` | egg x2 |
| `supportingIngredients` | cheese x1, pan x1, butter x1 or cooking oil x1, heat x1 |
| `output` | = 1 cheese omelet |
| `variantOutputs` | = 1 burnt cheese omelet (trigger: overcook) |
| `heatingSource` | fire x1, stove x1, any_heat |
| `container` | pan x1 |
| `fatRequired` | yes — butter x1 **or** cooking oil x1 minimum |
| `overcookRules` | same template as `smith_omelet` |
| `smithHealTier` | 2 |

### Example entry — buttered bread (intermediate)

| Field | Value |
|-------|--------|
| `id` | `smith_buttered_bread` |
| `displayName` | Buttered Bread |
| `baseIngredients` | bread x2 |
| `supportingIngredients` | butter x1, knife x1 or board x1 |
| `output` | = 2 buttered bread |
| `variantOutputs` | — |
| `heatingSource` | none (cold prep) |
| `container` | none |
| `fatRequired` | no (butter is ingredient) |

### Example entry — grilled cheese (path A, prepared bread)

| Field | Value |
|-------|--------|
| `id` | `smith_grilled_cheese_a` |
| `displayName` | Grilled Cheese (buttered bread) |
| `baseIngredients` | buttered bread x2 |
| `supportingIngredients` | cheese x1, hot fat-coated pan x1 (butter x1 or oil x1), heat x1 |
| `output` | = 1 grilled cheese |
| `variantOutputs` | = 1 burnt grilled cheese (trigger: overcook) |
| `heatingSource` | fire x1, stove x1, any_heat |
| `container` | pan x1 |
| `fatRequired` | yes — pan must already have fat base |
| `chainsFrom` | `smith_buttered_bread` (or vanilla buttered item TBD) |
| `overcookRules` | [ ] TBD |

### Example entry — grilled cheese (path B, bread + extra butter)

| Field | Value |
|-------|--------|
| `id` | `smith_grilled_cheese_b` |
| `displayName` | Grilled Cheese (butter in pan) |
| `baseIngredients` | bread x2 |
| `supportingIngredients` | cheese x1, butter x2, butter x1 or cooking oil x1 (pan fat), hot pan x1, heat x1 |
| `output` | = 1 grilled cheese |
| `variantOutputs` | = 1 burnt grilled cheese (trigger: overcook); stick-fail variant TBD |
| `heatingSource` | fire x1, stove x1, any_heat |
| `container` | pan x1 |
| `fatRequired` | yes |

- [ ] **Implementation note:** one Lua table per row above; loader validates qty ≥ 1, resolves item ids to `Base.*`, registers generic craft handler once.

---

## PZ hook points (B42 findings)

### Craft pipeline (handcraft / mixing bowl / surface)

| Layer | Path / symbol | Role for Recipe Smith |
|-------|----------------|------------------------|
| Timed action | `media/lua/shared/TimedActions/ISCraftAction.lua` | Player crafts via `RecipeManager.PerformMakeItem(recipe, item, character, containers)` in `complete()` |
| Validation | `RecipeManager.IsRecipeValid(...)` | Gate before craft starts |
| UI (B42) | `client/Entity/ISUI/CraftRecipe/ISHandCraftPanel.lua`, `CraftRecipeManager.queryRecipes` | New recipes appear if registered in scripts + learned |
| Handcraft start | `ISWidgetHandCraftControl:startHandcraft` → `ISEntityUI.HandcraftStartMultiple` | Alternative entry to same craft actions |

**Mod attach options:**

- [ ] Prefer **new `craftRecipe` blocks** in mod `media/scripts/.../recipes_redemption_smith.txt` (B42 style like `PrepareOmelette` in `recipes_cooking.txt`)
- [ ] `OnCreate = RecipeCodeOnCreate.makeOmelette` — **Java** namespace; for custom behavior use **Lua `OnCreate`** only if B42 exposes `RecipeCodeOnCreate` extension in mod Lua (verify; vanilla refs are script strings → likely Java). **Fallback:** post-craft hook wrapping `ISCraftAction:complete()` for Smith recipe IDs only.

### Evolved recipes (stove/pot assembly)

| Layer | Path | Role |
|-------|------|------|
| Add ingredient | `shared/TimedActions/ISAddItemInRecipe.lua` | Builds name/UI for omelet/soup/stew evolved recipes |
| Definitions | `media/scripts/generated/evolvedrecipes.txt` | e.g. `evolvedrecipe Omelette` → `Base.OmeletteRecipe` |
| Food defs | `generated/items/food.txt` | `EvolveRecipe`, `FoodType`, `DangerousUncooked`, icons |

**Mod attach options:**

- [ ] Add **new evolvedrecipe** + `OmeletteRecipe`-style base item for “Smith Skillet”
- [ ] Or avoid evolved system for v1 and use **discrete craftRecipe** outputs only (simpler)

### Vanilla omelet precedent (copy pattern)

- Recipe: `craftRecipe PrepareOmelette` — `recipes_cooking.txt` (~line 842)
  - Inputs: `tags[base:mixingutensil]`, `Pan`/`PanForged`, `tags[base:egg]` ×2
  - Output mapper → `Base.OmeletteRecipe` / `OmeletteRecipeForged`
  - `OnCreate = RecipeCodeOnCreate.makeOmelette` (Java)
- Finished forms: `EggOmelette`, `EggScrambled`, `EggBoiled`, `Egg` (icons/models exist)

### Eating / healing hook (already in mod)

| Layer | Path | Role |
|-------|------|------|
| Eat action | `ISEatFoodAction:complete()` | Wrapped by `RedemptionArcade.installEatHook()` |
| Heal math | `RedemptionArcade.computeMealHeal` / `applyMealHeal` | Any `Food` output automatically eligible if cooked |

**Mod attach:**

- [ ] Tag smith items with `modData` or `DisplayCategory` for tier bonuses (future)
- [ ] No change required to eat hook if outputs are normal `Food` instances

### XP / events (optional)

- `Events.OnMakeItem` — commented in vanilla `XpUpdate.lua`; prefer `xpAward = Cooking:N` on `craftRecipe`
- `Events.AddXP` — exists; low priority

### What is *not* cleanly exposed in Lua alone

- [ ] **RecipeCodeOnCreate.*** functions (Java) — plan Java-free path first
- [ ] **Burn timer on heat** — likely Java; v1 may skip dynamic overcook and use recipe failure / placeholder “Burnt Smith Meal” item instead

---

## Item / texture strategy

**Phase 1 — reuse vanilla (recommended)**

- Eggs: `Base.Egg`, `EggCarton`, `EggOmelette`, `OmeletteRecipe`, icons `Egg`, `EggOmelette`, models `EggOmlette_Ground`
- Cheese: grep `FoodType = Cheese` items in vanilla (e.g. `Cheese`, `Processedcheese`) — [ ] list favorites here
- Failed meal: reuse `Base.Burnt` / rotten visuals if available — [ ] confirm item id

**Phase 2 — Redemption-specific items (optional)**

| Planned id | Icon strategy | Notes |
|------------|---------------|--------|
| `Redemption.SmithOmeletCheese` | clone `EggOmelette` icon | modData `smithRecipe=omelet_cheese` |
| `Redemption.SmithRuinedPlate` | placeholder: `Icon = Egg` or text-only | [ ] |
| `Redemption.SmithToxicSlop` | reuse poison/spoiled icon | [ ] |

**Phase 3 — custom textures**

- [ ] `media/textures/WorldItems/...` + `media/ui/...` (only when art ready)

**Localization**

- [ ] `media/lua/shared/Translate/EN/ItemName.json` entries for new items
- [ ] `Recipes.json` for craft names

---

## Open questions

1. **v1 scope:** Only discrete `craftRecipe` crafts, or full evolved-recipe skillet UI?
2. **Overcook:** Recipe-time failure only, or hook stove heat (needs Java research)?
3. **Poison:** Always on bad combos, or respect sandbox `EnablePoisoning`?
4. **Multiplayer:** All logic must run server-side in `ISCraftAction:complete()` — confirm Smith hooks only patch server path
5. **Cheese + egg:** extend vanilla `PrepareOmelette` vs new `Redemption_PrepareCheeseOmelette` recipe?
6. **Skill gates:** Cooking level 0 for all smith recipes, or scale with occupation (chef/burger flipper)?
7. **Sandbox toggle:** Single `RedemptionArcade.RecipeSmithEnabled` or per-recipe flags?

---

## Implementation order (after approval)

1. **Schema:** `RecipeSmithPZ.lua` — recipe table only (ids, inputs tags, outputs, fail outputs, heal tier); `require` from `SandboxVars.lua` after `RedemptionArcade`
2. **Scripts:** Minimal `recipes_redemption_smith.txt` with 1–2 recipes mirroring `PrepareOmelette` pattern (egg → omelet; egg+cheese → smith omelet)
3. **Hook (if OnCreate insufficient):** Surgical wrap of `ISCraftAction:complete()` — if recipe name prefix `Redemption_Smith_`, adjust output Food flags (`setCooked(true)`, poison, unhappy)
4. **Items (if needed):** One new Food item cloning omelet stats; vanilla icons
5. **Heal:** Verify eat flow; optional `modData.SmithHealBonus` branch in `RedemptionArcade.computeMealHeal` (small separate PR)
6. **Translate + README** section under Recipe Smith
7. **Playtest SP + MP host:** craft, burn, eat, heal numbers
8. **Phase 2:** evolved recipe / overcook on heat / custom art

---

*Iron Will Interactive \* · Redemption Overhaul · B42*