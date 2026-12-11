require "Redemption/RedemptionConfig"
require "Redemption/TraitWeb"
require "Redemption/AbilityStats"
require "Redemption/RedemptionArcade"
require "Redemption/OccupationTiers"
require "Redemption/RecipeSmithPZ"
require "Redemption/RedemptionSandbox"

Redemption = Redemption or {}

function Redemption.onNewGame(playerObj)
    if Redemption.Arcade and Redemption.Arcade.grantStarterEconomy then
        Redemption.Arcade.grantStarterEconomy(playerObj)
    end
end

function Redemption.onCreatePlayer(index, playerObj)
    if index ~= 0 or not playerObj then return end
    if Redemption.Arcade and Redemption.Arcade.grantStarterEconomy then
        Redemption.Arcade.grantStarterEconomy(playerObj)
    end
    if Redemption.Arcade and Redemption.Arcade.ensureMeleeWeaponEquipped then
        Redemption.Arcade.ensureMeleeWeaponEquipped(playerObj)
    end
end

function Redemption.init()
    Redemption.Arcade.register()
    Redemption.AbilityStats.register()
    Events.OnNewGame.Add(Redemption.onNewGame)
    Events.OnCreatePlayer.Add(Redemption.onCreatePlayer)
end

Events.OnGameBoot.Add(Redemption.init)

return Redemption