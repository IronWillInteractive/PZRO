require "Redemption/RedemptionConfig"
require "Redemption/TraitWeb"
require "Redemption/AbilityStats"
require "Redemption/RedemptionArcade"
require "Redemption/OccupationTiers"
require "Redemption/RecipeSmithPZ"

Redemption = Redemption or {}

function Redemption.init()
    Redemption.Arcade.register()
    Redemption.AbilityStats.register()
end

Events.OnGameBoot.Add(Redemption.init)

return Redemption