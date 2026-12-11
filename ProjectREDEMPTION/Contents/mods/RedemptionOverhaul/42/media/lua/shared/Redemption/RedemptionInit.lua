require "Redemption/RedemptionConfig"
require "Redemption/TraitWeb"
require "Redemption/AbilityStats"
require "Redemption/RedemptionArcade"
require "Redemption/OccupationTiers"
require "Redemption/RecipeSmithPZ"

Redemption = Redemption or {}

function Redemption.onNewGame(playerObj)
    if Redemption.Arcade and Redemption.Arcade.grantStarterEconomy then
        Redemption.Arcade.grantStarterEconomy(playerObj)
    end
end

function Redemption.init()
    Redemption.Arcade.register()
    Redemption.AbilityStats.register()
    Events.OnNewGame.Add(Redemption.onNewGame)
end

Events.OnGameBoot.Add(Redemption.init)

return Redemption