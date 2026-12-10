require "Redemption/RedemptionConfig"

Redemption.TraitWeb = Redemption.TraitWeb or {}

local TraitWeb = Redemption.TraitWeb
local Config = Redemption.Config

--- Graph nodes: requires neighbor trait ids (vanilla CharacterTrait names) when enabled.
TraitWeb.SYNERGY_EDGES = {
    -- chef ↔ farming (example stubs — expand in data when IronWill locks design)
    { trait = "Cook2", requiresAny = { "Herbalist", "Herbalist2" } },
    { trait = "Burglar", requiresAny = { "Inventive" } },
}

TraitWeb.poolRemaining = TraitWeb.poolRemaining or {}

function TraitWeb.isEnabled()
    return Config.TRAIT_WEB_ENABLED == true and Config.TRAIT_POOL_POINTS ~= nil
end

function TraitWeb.resetPool()
    local cap = Config.TRAIT_POOL_POINTS
    if cap == nil then return end
    TraitWeb.poolRemaining = { total = cap, spent = 0 }
end

--- Linked trade-off: spending on `traitId` refunds or drains paired traits in modData.
function TraitWeb.applyLinkedTrade(desc, traitId, cost)
    if not desc or not traitId then return false end
    local pairs = Config.TRAIT_LINKED_PAIRS
    if type(pairs) ~= "table" then return true end
    for _, pair in ipairs(pairs) do
        if pair.positive == traitId and pair.negative then
            desc:getModData().RedemptionTraitWeb = desc:getModData().RedemptionTraitWeb or {}
            desc:getModData().RedemptionTraitWeb[pair.negative] = true
        elseif pair.negative == traitId and pair.positive then
            desc:getModData().RedemptionTraitWeb = desc:getModData().RedemptionTraitWeb or {}
            desc:getModData().RedemptionTraitWeb[pair.positive] = nil
        end
    end
    return true
end

function TraitWeb.canAfford(cost)
    if not TraitWeb.isEnabled() then return true end
    if cost == nil then return true end
    TraitWeb.resetPool()
    local rem = Config.TRAIT_POOL_POINTS - (TraitWeb.poolRemaining.spent or 0)
    return rem >= cost
end

function TraitWeb.spend(cost)
    if not TraitWeb.isEnabled() or cost == nil then return end
    TraitWeb.poolRemaining.spent = (TraitWeb.poolRemaining.spent or 0) + cost
end

function TraitWeb.synergyUnlocked(desc, traitId)
    if not desc then return true end
    for _, edge in ipairs(TraitWeb.SYNERGY_EDGES) do
        if edge.trait == traitId and edge.requiresAny then
            for _, req in ipairs(edge.requiresAny) do
                if desc:hasTrait(req) then return true end
            end
            return false
        end
    end
    return true
end

--- Called when character creation finalizes (wire from client patch when CC UI lands).
function TraitWeb.onCharacterCreated(desc)
    if not desc or not TraitWeb.isEnabled() then return end
    desc:getModData().RedemptionTraitWebVersion = 1
end

return TraitWeb