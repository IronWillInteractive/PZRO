--- Project REDEMPTION — centralized toggles and TODO_IRONWILL constants.
Redemption = Redemption or {}
Redemption.Config = Redemption.Config or {}

local C = Redemption.Config

C.MOD_ID = "RedemptionOverhaul"

--- Arcade combat (Phase 2)
C.WEAPON_DAMAGE_ENABLED = true
C.WEAPON_DAMAGE_MULTIPLIER = 2.5

--- Zombie sprinters (Phase 2) — TODO_IRONWILL: confirm final %
C.SPRINTER_PERCENTAGE = 4

--- Trait web (Phase 1) — TODO_IRONWILL: confirm all values before balancing
C.TRAIT_WEB_ENABLED = false
C.TRAIT_POOL_POINTS = nil -- e.g. 12 when confirmed
C.TRAIT_LINKED_PAIRS = {
    -- { positive = "Strong", negative = "Athletic" }, -- example shape only
}

--- Meal heal (Phase 3/8) — TODO_IRONWILL: confirm formula
C.MEAL_HEAL_BASE = nil          -- draft: 3
C.MEAL_HEAL_HUNGER_SCALE = nil  -- draft: 1.25
C.MEAL_HEAL_COOKED_MULT = nil   -- draft: 2.2
C.SMITHTIER_HEAL_MULT = nil

--- Movement (Phase 5) — TODO_IRONWILL
C.MOVEMENT_BUFF_ENABLED = false
C.MOVEMENT_BASE_MULT = nil
C.MOVEMENT_PEAK_MULT = nil
C.MARCH_MOMENTUM_ENABLED = false

--- Vehicles (Phase 6)
C.AUTO_ENGINE_START_ENABLED = true
C.HOTWIRE_BASE_TICKS = 200
C.HOTWIRE_ELECTRICITY_TICK_REDUCTION = 3

--- Starter economy (Phase 9) — TODO_IRONWILL: item types/counts
C.STARTER_ECONOMY_ENABLED = false

--- Ammo arcade (Phase 7) — TODO_IRONWILL
C.AMMO_BOX_YIELD_MULT = nil
C.AMMO_EXTRA_MAG_COUNT = nil

function C.isTruthy(v)
    return v == true or v == 1 or v == "true"
end

return C