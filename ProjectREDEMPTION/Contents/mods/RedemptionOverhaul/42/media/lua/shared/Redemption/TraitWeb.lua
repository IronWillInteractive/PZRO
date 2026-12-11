require "Redemption/RedemptionConfig"

Redemption.TraitWeb = Redemption.TraitWeb or {}

local TraitWeb = Redemption.TraitWeb
local Config = Redemption.Config

--- Overrides when web enabled; falls back to vanilla trait:getCost() when nil.
TraitWeb.TRAIT_COSTS = {
    strong = 4,
    stout = 3,
    athletic = 4,
    gymnast = 2,
    jogger = 2,
    feeble = -3,
    weak = -2,
    emaciated = -2,
    outofshape = -1,
    unfit = -1,
    obese = -2,
    overweight = -1,
}

TraitWeb.SYNERGY_EDGES = {
    { trait = "Cook2", requiresAny = { "Herbalist", "Herbalist2", "Gardener" } },
    { trait = "Burglar", requiresAny = { "Inventive", "Inventive_prof" } },
}

TraitWeb.poolRemaining = TraitWeb.poolRemaining or { spent = 0 }

function TraitWeb.isEnabled()
    return Config.TRAIT_WEB_ENABLED == true and Config.TRAIT_POOL_POINTS ~= nil
end

function TraitWeb.traitKey(trait)
    if not trait or not trait.getType then return nil end
    local t = trait:getType()
    if not t then return nil end
    local name = t.getName and t:getName() or nil
    if name then return string.lower(name) end
    return nil
end

function TraitWeb.getCost(trait)
    local key = TraitWeb.traitKey(trait)
    if key and TraitWeb.TRAIT_COSTS[key] ~= nil then
        return TraitWeb.TRAIT_COSTS[key]
    end
    if trait and trait.getCost then
        return trait:getCost()
    end
    return 0
end

function TraitWeb.resetPoolFromSelection(screen)
    TraitWeb.poolRemaining.spent = 0
    if not screen or not screen.listboxTraitSelected then return end
    for i = 1, screen.listboxTraitSelected:size() do
        local trait = screen.listboxTraitSelected.items[i].item
        if trait and not trait:isFree() then
            local c = TraitWeb.getCost(trait)
            if c > 0 then
                TraitWeb.poolRemaining.spent = TraitWeb.poolRemaining.spent + c
            end
        end
    end
end

function TraitWeb.poolFree()
    return Config.TRAIT_POOL_POINTS - (TraitWeb.poolRemaining.spent or 0)
end

function TraitWeb.getAxisState(desc)
    local md = desc and desc:getModData() or {}
    md.RedemptionTraitAxes = md.RedemptionTraitAxes or {}
    return md.RedemptionTraitAxes
end

function TraitWeb.whichPole(axis, traitKey)
    if not axis or not traitKey then return nil end
    for _, k in ipairs(axis.poleA or {}) do
        if k == traitKey then return "A", "B" end
    end
    for _, k in ipairs(axis.poleB or {}) do
        if k == traitKey then return "B", "A" end
    end
    return nil
end

function TraitWeb.sumPoleCost(screen, traitKeys)
    local sum = 0
    if not screen or not screen.listboxTraitSelected then return 0 end
    for i = 1, screen.listboxTraitSelected:size() do
        local trait = screen.listboxTraitSelected.items[i].item
        local key = TraitWeb.traitKey(trait)
        if key then
            for _, want in ipairs(traitKeys) do
                if want == key and not trait:isFree() then
                    sum = sum + math.max(0, TraitWeb.getCost(trait))
                end
            end
        end
    end
    return sum
end

--- Auto trade-off: adding pole A spend pulls back pole B budget and removes B traits if over cap.
function TraitWeb.applyLinkedTrade(screen, trait, adding)
    if not TraitWeb.isEnabled() or not screen or not trait then return true end
    local traitKey = TraitWeb.traitKey(trait)
    if not traitKey then return true end
    local cost = math.max(0, TraitWeb.getCost(trait))
    local axes = Config.TRAIT_LINKED_AXES or {}
    local desc = screen.desc
    local axisMd = TraitWeb.getAxisState(desc)

    for _, axis in ipairs(axes) do
        local pole, opposite = TraitWeb.whichPole(axis, traitKey)
        if pole then
            local ratio = axis.tradeRatio or 1.0
            local aKey = axis.id .. "_A"
            local bKey = axis.id .. "_B"
            local delta = adding and cost or -cost
            if pole == "A" then
                axisMd[aKey] = math.max(0, (axisMd[aKey] or 0) + delta)
                if adding then
                    axisMd[bKey] = math.max(0, (axisMd[bKey] or 0) - cost * ratio)
                end
                TraitWeb.trimPoleToBudget(screen, axis.poleB, axisMd[bKey] or 0)
            else
                axisMd[bKey] = math.max(0, (axisMd[bKey] or 0) + delta)
                if adding then
                    axisMd[aKey] = math.max(0, (axisMd[aKey] or 0) - cost * ratio)
                end
                TraitWeb.trimPoleToBudget(screen, axis.poleA, axisMd[aKey] or 0)
            end
        end
    end
    return true
end

function TraitWeb.trimPoleToBudget(screen, poleTraitKeys, budget)
    while TraitWeb.sumPoleCost(screen, poleTraitKeys) > budget + 0.001 do
        local removed = false
        for i = screen.listboxTraitSelected:size(), 1, -1 do
            local trait = screen.listboxTraitSelected.items[i].item
            local key = TraitWeb.traitKey(trait)
            if key then
                for _, want in ipairs(poleTraitKeys) do
                    if want == key and not trait:isFree() then
                        screen:removeTrait(i)
                        removed = true
                        break
                    end
                end
            end
            if removed then break end
        end
        if not removed then break end
    end
end

function TraitWeb.beforeAddTrait(screen, trait)
    if not TraitWeb.isEnabled() then return true end
    if not TraitWeb.synergyUnlocked(screen.desc, TraitWeb.traitKey(trait)) then
        return false
    end
    TraitWeb.resetPoolFromSelection(screen)
    local cost = TraitWeb.getCost(trait)
    if cost > 0 and cost > TraitWeb.poolFree() then
        return false
    end
    return true
end

function TraitWeb.afterAddTrait(screen, trait)
    if not TraitWeb.isEnabled() then return end
    TraitWeb.applyLinkedTrade(screen, trait, true)
    TraitWeb.resetPoolFromSelection(screen)
    if screen.pointToSpend ~= nil then
        screen.pointToSpend = TraitWeb.poolFree()
    end
end

function TraitWeb.afterRemoveTrait(screen, trait)
    if not TraitWeb.isEnabled() then return end
    TraitWeb.applyLinkedTrade(screen, trait, false)
    TraitWeb.resetPoolFromSelection(screen)
    if screen.pointToSpend ~= nil then
        screen.pointToSpend = TraitWeb.poolFree()
    end
end

function TraitWeb.canAfford(cost)
    if not TraitWeb.isEnabled() then return true end
    if cost == nil or cost <= 0 then return true end
    return cost <= TraitWeb.poolFree()
end

function TraitWeb.spend(cost)
    if not TraitWeb.isEnabled() or cost == nil or cost <= 0 then return end
    TraitWeb.poolRemaining.spent = (TraitWeb.poolRemaining.spent or 0) + cost
end

function TraitWeb.synergyUnlocked(desc, traitKey)
    if not desc or not traitKey then return true end
    for _, edge in ipairs(TraitWeb.SYNERGY_EDGES) do
        if edge.trait == traitKey or edge.trait == string.upper(string.sub(traitKey, 1, 1)) .. string.sub(traitKey, 2) then
            for _, req in ipairs(edge.requiresAny or {}) do
                if desc:hasTrait(req) then return true end
            end
            return false
        end
    end
    return true
end

function TraitWeb.onCharacterCreated(desc)
    if not desc or not TraitWeb.isEnabled() then return end
    desc:getModData().RedemptionTraitWebVersion = 2
end

return TraitWeb