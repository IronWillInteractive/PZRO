require "Redemption/RedemptionConfig"
require "Redemption/OccupationTiers"

Redemption.AbilityStats = Redemption.AbilityStats or {}

local AbilityStats = Redemption.AbilityStats
local PILLARS = { "combat", "scavenge", "vehicles", "craft", "engine" }

function AbilityStats.ensure(player)
    if not player then return end
    local md = player:getModData()
    md.RedemptionAbilities = md.RedemptionAbilities or {
        combat = 0, scavenge = 0, vehicles = 0, craft = 0, engine = 0,
    }
    return md.RedemptionAbilities
end

function AbilityStats.addPillarXp(player, pillar, amount)
    if not player or not pillar or not amount or amount <= 0 then return end
    local stats = AbilityStats.ensure(player)
    if not stats or not stats[pillar] then return end
    stats[pillar] = stats[pillar] + amount
    local milestone = math.floor(stats[pillar] / 100)
    if milestone > (stats[pillar .. "_tier"] or 0) then
        stats[pillar .. "_tier"] = milestone
        -- TODO_IRONWILL: unlock web traits / notify player at tier thresholds
    end
end

local function onWeaponHitXp(owner, weapon, hitObject, damage)
    if not owner or not instanceof(owner, "IsoPlayer") then return end
    local mult = Redemption.OccupationTiers.pillarMultiplier(owner, "combat")
    AbilityStats.addPillarXp(owner, "combat", (damage or 1) * 2 * mult)
end

function AbilityStats.register()
    Events.OnWeaponHitXp.Add(onWeaponHitXp)
end

return AbilityStats