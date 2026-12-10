require "Redemption/RedemptionConfig"
require "Redemption/OccupationTiers"

Redemption.Arcade = Redemption.Arcade or {}

local Arcade = Redemption.Arcade
local C = Redemption.Config

function Arcade.enabled()
    return C.WEAPON_DAMAGE_ENABLED or C.STARTER_ECONOMY_ENABLED
end

--- Phase 2B: scale melee/ranged hit damage via OnWeaponHitXp `damage` param.
local function onWeaponHitXp(owner, weapon, hitObject, damage)
    if not C.WEAPON_DAMAGE_ENABLED or not C.WEAPON_DAMAGE_MULTIPLIER then return end
    if not owner or not hitObject or not damage or damage <= 0 then return end
    if not instanceof(hitObject, "IsoZombie") then return end
    local mult = C.WEAPON_DAMAGE_MULTIPLIER
    if mult <= 1 then return end
    local extra = damage * (mult - 1.0)
    local hp = hitObject:getHealth()
    if hp and hp > 0 then
        hitObject:setHealth(math.max(0, hp - extra))
    end
end

function Arcade.computeMealHeal(item)
    if not item then return 0 end
    if item.isBurnt and item:isBurnt() then return 0 end
    if item.isRotten and item:isRotten() then return 0 end
    if C.MEAL_HEAL_BASE == nil then return 0 end -- TODO_IRONWILL: set constants in RedemptionConfig
    local hunger = 0
    if item.getHungerChange then hunger = math.abs(item:getHungerChange() or 0) end
    local heal = C.MEAL_HEAL_BASE + hunger * (C.MEAL_HEAL_HUNGER_SCALE or 0)
    if item.isCooked and item:isCooked() and C.MEAL_HEAL_COOKED_MULT then
        heal = heal * C.MEAL_HEAL_COOKED_MULT
    end
    local md = item:getModData()
    if md and md.SmithTier and md.SmithTier >= 2 and C.SMITHTIER_HEAL_MULT then
        heal = heal * C.SMITHTIER_HEAL_MULT
    end
    return heal
end

function Arcade.applyMealHeal(character, item)
    local heal = Arcade.computeMealHeal(item)
    if heal <= 0 or not character or not character.getBodyDamage then return end
    local bd = character:getBodyDamage()
    if bd and bd.AddGeneralHealth then
        bd:AddGeneralHealth(heal)
    end
    -- TODO_IRONWILL (Phase 8): boredom / stress / comfort deltas on quality meals
end

--- Phase 9 starter spawn — TODO_IRONWILL item list
function Arcade.grantStarterEconomy(player)
    if not C.STARTER_ECONOMY_ENABLED or not player then return end
    local inv = player:getInventory()
    if not inv then return end
    -- inv:AddItem("Base.Money") etc. when IronWill confirms types
end

function Arcade.register()
    Events.OnWeaponHitXp.Add(onWeaponHitXp)
end

return Arcade