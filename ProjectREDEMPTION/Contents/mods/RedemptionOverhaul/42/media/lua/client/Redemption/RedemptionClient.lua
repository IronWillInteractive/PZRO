require "Redemption/RedemptionArcade"
require "Redemption/OccupationTiers"
require "TimedActions/ISEatFoodAction"
require "Redemption/VehicleEngineStart"

local Arcade = Redemption.Arcade

local _eatComplete = ISEatFoodAction.complete
function ISEatFoodAction:complete()
    local ok = _eatComplete(self)
    if self.character and self.item then
        Arcade.applyMealHeal(self.character, self.item)
    end
    return ok
end

return true