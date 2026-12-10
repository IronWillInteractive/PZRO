require "Redemption/RedemptionConfig"

Redemption.OccupationTiers = Redemption.OccupationTiers or {}

local Tiers = Redemption.OccupationTiers

--- Engine-start delay multipliers (Phase 6) on ~200-tick hotwire base.
Tiers.ENGINE_DELAY_MULT = {
    instant = 0.05,
    fast = 0.15,
    standard = 1.0,
    slow = 1.25,
}

Tiers.PROFESSION_TIER = {
    burglar = "instant",
    mechanics = "instant",
    electrician = "fast",
    engineer = "fast",
    repairman = "fast",
    unemployed = "slow",
}

function Tiers.getProfessionKey(player)
    if not player or not player.getDescriptor then return nil end
    local desc = player:getDescriptor()
    if not desc then return nil end
    local prof = desc:getCharacterProfession()
    if not prof then return nil end
    local name = prof:getName()
    if name then return string.lower(name) end
    return nil
end

function Tiers.getEngineDelayMultiplier(player)
    local key = Tiers.getProfessionKey(player)
  local tierName = (key and Tiers.PROFESSION_TIER[key]) or "standard"
    return Tiers.ENGINE_DELAY_MULT[tierName] or 1.0
end

function Tiers.hotwireTicks(player)
    local C = Redemption.Config
    local base = C.HOTWIRE_BASE_TICKS
    local elec = 0
    if player and player.getPerkLevel then
        elec = player:getPerkLevel(Perks.Electricity)
    end
    local raw = base - (elec * (C.HOTWIRE_ELECTRICITY_TICK_REDUCTION or 3))
    if raw < 1 then raw = 1 end
    return math.max(1, math.floor(raw * Tiers.getEngineDelayMultiplier(player)))
end

return Tiers