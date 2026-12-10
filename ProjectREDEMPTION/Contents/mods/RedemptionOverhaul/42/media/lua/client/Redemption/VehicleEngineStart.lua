require "Redemption/RedemptionConfig"
require "Redemption/OccupationTiers"
require "TimedActions/ISHotwireVehicle"

local C = Redemption.Config
local Tiers = Redemption.OccupationTiers

local _getDuration = ISHotwireVehicle.getDuration

function ISHotwireVehicle:getDuration()
    if not C.AUTO_ENGINE_START_ENABLED then
        return _getDuration(self)
    end
    if self.character and self.character:isTimedActionInstant() then
        return 1
    end
    return Tiers.hotwireTicks(self.character)
end

return true