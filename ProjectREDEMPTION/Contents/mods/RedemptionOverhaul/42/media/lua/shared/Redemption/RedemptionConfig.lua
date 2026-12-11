--- Project REDEMPTION — arcade defaults (IronWill can retune in one place).
Redemption = Redemption or {}
Redemption.Config = Redemption.Config or {}

local C = Redemption.Config

C.MOD_ID = "RedemptionOverhaul"

--- Arcade combat (Phase 2)
C.WEAPON_DAMAGE_ENABLED = true
C.WEAPON_DAMAGE_MULTIPLIER = 2.5

--- Zombie sprinters — rare but present (synced to sandbox on game start in RedemptionArcade)
C.SPRINTER_PERCENTAGE = 4

--- Trait web (Phase 1): shared pool + linked-axis auto trade-offs
C.TRAIT_WEB_ENABLED = true
C.TRAIT_POOL_POINTS = 14 -- Total positive budget across custom picks (replayability modal default band)

--- Linked axes: raising poleA spend auto-reduces poleB allowance (strength/muscle ↔ speed/agility).
C.TRAIT_LINKED_AXES = {
    {
        id = "power_agility",
        poleA = { "strong", "stout" },
        poleB = { "athletic", "gymnast", "jogger" },
        tradeRatio = 1.0,
    },
}

C.TRAIT_LINKED_PAIRS = C.TRAIT_LINKED_AXES

--- Meal heal (Phase 3/8) — RECIPE_SMITH draft numbers
C.MEAL_HEAL_BASE = 3
C.MEAL_HEAL_HUNGER_SCALE = 1.25
C.MEAL_HEAL_COOKED_MULT = 2.2
C.SMITHTIER_HEAL_MULT = 1.35

--- Movement (Phase 5): modData multipliers applied on client tick
C.MOVEMENT_BUFF_ENABLED = true
C.MOVEMENT_BASE_MULT = 1.08
C.MOVEMENT_PEAK_MULT = 1.15
C.MARCH_MOMENTUM_ENABLED = true
C.MARCH_MOMENTUM_MAX_STACKS = 8
C.MARCH_MOMENTUM_STACK_EVERY_TILES = 120
C.MEAL_SPEED_BUFF_HOURS = 2

--- Mood on quality meals (Phase 8)
C.MEAL_MOOD_BOREDOM = -8
C.MEAL_MOOD_STRESS = -6
C.MEAL_MOOD_UNHAPPY = -4

--- Vehicles (Phase 6)
C.AUTO_ENGINE_START_ENABLED = true
C.HOTWIRE_BASE_TICKS = 200
C.HOTWIRE_ELECTRICITY_TICK_REDUCTION = 3

--- Starter economy (Phase 9)
C.STARTER_ECONOMY_ENABLED = true

--- Ammo arcade (Phase 7)
C.AMMO_BOX_YIELD_MULT = 2.0
C.AMMO_EXTRA_MAG_COUNT = 2

function C.isTruthy(v)
    return v == true or v == 1 or v == "true"
end

return C