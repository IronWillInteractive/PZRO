require "Redemption/RedemptionConfig"
require "Redemption/RedemptionArcade"
require "Redemption/OccupationTiers"
require "Redemption/TraitWebClient"
require "TimedActions/ISEatFoodAction"
require "Redemption/VehicleEngineStart"
require "Redemption/RedemptionSandboxClient"

local Arcade = Redemption.Arcade
local C = Redemption.Config

--- Meal defaults live in RedemptionConfig; mirrored here for designers checking client hooks.
if C.MEAL_HEAL_BASE == nil then
    C.MEAL_HEAL_BASE = 3
    C.MEAL_HEAL_HUNGER_SCALE = 1.25
    C.MEAL_HEAL_COOKED_MULT = 2.2
end

local _eatComplete = ISEatFoodAction.complete
function ISEatFoodAction:complete()
    local ok = _eatComplete(self)
    if self.character and self.item then
        Arcade.applyMealHeal(self.character, self.item)
    end
    return ok
end

local lastX, lastY
local function onPlayerUpdate(player)
    if not player or not player:isLocalPlayer() then return end
    if not C.MOVEMENT_BUFF_ENABLED then return end
    local md = player:getModData()
    local mult = C.MOVEMENT_BASE_MULT or 1.0
    if md.RedemptionPeakSpeedUntil and getGameTime():getWorldAgeHours() < md.RedemptionPeakSpeedUntil then
        mult = math.max(mult, C.MOVEMENT_PEAK_MULT or mult)
    end
    if C.MARCH_MOMENTUM_ENABLED and player:isPlayerMoving() and not player:isRunning() and not player:isSprinting() then
        local x, y = player:getX(), player:getY()
        if lastX and (math.abs(x - lastX) + math.abs(y - lastY)) > 0.2 then
            md.RedemptionMarchTiles = (md.RedemptionMarchTiles or 0) + 1
            local every = C.MARCH_MOMENTUM_STACK_EVERY_TILES or 120
            local cap = C.MARCH_MOMENTUM_MAX_STACKS or 8
            if md.RedemptionMarchTiles >= every then
                md.RedemptionMarchTiles = 0
                md.RedemptionMarchStacks = math.min(cap, (md.RedemptionMarchStacks or 0) + 1)
            end
        end
        lastX, lastY = x, y
        mult = mult + (md.RedemptionMarchStacks or 0) * 0.01
    end
    md.RedemptionMoveMult = mult
end

Events.OnPlayerUpdate.Add(onPlayerUpdate)

local starterWeaponPasses = 0
local function ensureLocalStarterWeapon(player)
    if starterWeaponPasses > 120 or not player or not player:isLocalPlayer() then return end
    starterWeaponPasses = starterWeaponPasses + 1
    if Arcade.ensureMeleeWeaponEquipped then
        Arcade.ensureMeleeWeaponEquipped(player)
    end
end
Events.OnPlayerUpdate.Add(ensureLocalStarterWeapon)

return true