require "Redemption/RedemptionConfig"
require "Redemption/OccupationTiers"

Redemption.Arcade = Redemption.Arcade or {}

local Arcade = Redemption.Arcade
local C = Redemption.Config

function Arcade.enabled()
    return C.WEAPON_DAMAGE_ENABLED or C.STARTER_ECONOMY_ENABLED
end

--- Keep sandbox sprinter % aligned with config (single source after load).
function Arcade.syncSandboxFromConfig()
    local pct = C.SPRINTER_PERCENTAGE
    if pct == nil then return end
    if SandboxVars and SandboxVars.ZombieLore then
        SandboxVars.ZombieLore.SprinterPercentage = pct
    end
end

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

local function isAmmoItem(item)
    if not item or not item.getFullType then return false end
    local ft = item:getFullType()
    return ft and (string.find(ft, "Bullet", 1, true) or string.find(ft, "Ammo", 1, true) or string.find(ft, "Shotgun", 1, true))
end

local function onFillContainer(roomName, containerType, container)
    local mult = C.AMMO_BOX_YIELD_MULT
    if not mult or mult <= 1 or not container then return end
    local items = container:getItems()
    if not items then return end
    for i = items:size() - 1, 0, -1 do
        local item = items:get(i)
        if isAmmoItem(item) and item.getCount then
            local extra = math.floor(item:getCount() * (mult - 1.0))
            if extra > 0 then
                local dup = container:AddItem(item:getFullType())
                if dup and dup.setCount then dup:setCount(extra) end
            end
        end
    end
end

function Arcade.computeMealHeal(item)
    if not item then return 0 end
    if item.isBurnt and item:isBurnt() then return 0 end
    if item.isRotten and item:isRotten() then return 0 end
    if C.MEAL_HEAL_BASE == nil then return 0 end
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

function Arcade.applyMealMood(character, item)
    if not character or not item or not item.isCooked or not item:isCooked() then return end
    local stats = character:getStats()
    if not stats or not stats.add then return end
    if C.MEAL_MOOD_BOREDOM then stats:add(CharacterStat.BOREDOM, C.MEAL_MOOD_BOREDOM) end
end

function Arcade.applyMealHeal(character, item)
    local heal = Arcade.computeMealHeal(item)
    if heal > 0 and character and character.getBodyDamage then
        local bd = character:getBodyDamage()
        if bd and bd.AddGeneralHealth then
            bd:AddGeneralHealth(heal)
        end
    end
  if heal > 0 and C.MEAL_SPEED_BUFF_HOURS then
        local md = character:getModData()
        md.RedemptionPeakSpeedUntil = getGameTime():getWorldAgeHours() + C.MEAL_SPEED_BUFF_HOURS
    end
    Arcade.applyMealMood(character, item)
end

function Arcade.equipHandWeapon(player, item)
    if not player or not item or not player.setPrimaryHandItem then return false end
    player:setPrimaryHandItem(item)
    return true
end

function Arcade.ensureMeleeWeaponEquipped(player)
    if not player then return end
    local hand = player.getPrimaryHandItem and player:getPrimaryHandItem() or nil
    if hand and instanceof(hand, "HandWeapon") and not hand:isRanged() then return end
    local inv = player:getInventory()
    if not inv then return end
    local items = inv:getItems()
    if items then
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            if it and instanceof(it, "HandWeapon") and not it:isRanged() then
                if Arcade.equipHandWeapon(player, it) then return end
            end
        end
    end
    local knife = inv:AddItem("Base.KitchenKnife")
    if knife then Arcade.equipHandWeapon(player, knife) end
end

function Arcade.grantStarterEconomy(player)
    if not C.STARTER_ECONOMY_ENABLED or not player then return end
    local inv = player:getInventory()
    if not inv then return end
    inv:AddItem("Base.Money")
    inv:AddItem("Base.Money")
    local knife = inv:AddItem("Base.KitchenKnife")
    inv:AddItem("Base.Pot")
    inv:AddItem("Base.Bag_NormalHikingBag")
    if knife then Arcade.equipHandWeapon(player, knife) end
    Arcade.ensureMeleeWeaponEquipped(player)
end

function Arcade.register()
    Events.OnWeaponHitXp.Add(onWeaponHitXp)
    Events.OnFillContainer.Add(onFillContainer)
    Events.OnGameStart.Add(Arcade.syncSandboxFromConfig)
end

return Arcade