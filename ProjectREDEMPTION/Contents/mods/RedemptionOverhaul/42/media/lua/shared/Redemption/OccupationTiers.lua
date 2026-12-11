require "Redemption/RedemptionConfig"

Redemption.OccupationTiers = Redemption.OccupationTiers or {}

local Tiers = Redemption.OccupationTiers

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

--- Universal pillar baselines (match landing page matrix); gameplay uses 1 + 0.05*(level-2).
Tiers.PILLAR_DEFAULT = 2
Tiers.OCCUPATION_PILLARS = {
    burglar = { combat = 4, scavenge = 4, vehicles = 5, craft = 2, engine = 5 },
    mechanics = { combat = 2, scavenge = 3, vehicles = 5, craft = 4, engine = 5 },
    electrician = { combat = 2, scavenge = 2, vehicles = 4, craft = 4, engine = 4 },
    engineer = { combat = 2, scavenge = 2, vehicles = 3, craft = 5, engine = 4 },
    repairman = { combat = 2, scavenge = 3, vehicles = 4, craft = 4, engine = 4 },
    chef = { combat = 1, scavenge = 3, vehicles = 2, craft = 5, engine = 3 },
    farmer = { combat = 2, scavenge = 4, vehicles = 3, craft = 4, engine = 3 },
    policeofficer = { combat = 5, scavenge = 2, vehicles = 3, craft = 2, engine = 3 },
    fireofficer = { combat = 4, scavenge = 2, vehicles = 3, craft = 2, engine = 3 },
    nurse = { combat = 1, scavenge = 2, vehicles = 2, craft = 3, engine = 3 },
    unemployed = { combat = 2, scavenge = 2, vehicles = 2, craft = 2, engine = 2 },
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

function Tiers.getPillarLevel(player, pillar)
    local key = Tiers.getProfessionKey(player) or "unemployed"
    local row = Tiers.OCCUPATION_PILLARS[key] or Tiers.OCCUPATION_PILLARS.unemployed
    local base = (row and row[pillar]) or Tiers.PILLAR_DEFAULT
    local md = player:getModData()
    local abilities = md and md.RedemptionAbilities
    if abilities and abilities[pillar] then
        base = math.min(5, base + math.floor(abilities[pillar] / 200))
    end
    return base
end

function Tiers.pillarMultiplier(player, pillar)
    local lvl = Tiers.getPillarLevel(player, pillar)
    return 1.0 + 0.05 * (lvl - Tiers.PILLAR_DEFAULT)
end

function Tiers.getEngineDelayMultiplier(player)
    local key = Tiers.getProfessionKey(player)
    local tierName = (key and Tiers.PROFESSION_TIER[key]) or "standard"
    local mult = Tiers.ENGINE_DELAY_MULT[tierName] or 1.0
    local engineLvl = Tiers.getPillarLevel(player, "engine")
    return mult * (1.0 - 0.03 * (engineLvl - Tiers.PILLAR_DEFAULT))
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