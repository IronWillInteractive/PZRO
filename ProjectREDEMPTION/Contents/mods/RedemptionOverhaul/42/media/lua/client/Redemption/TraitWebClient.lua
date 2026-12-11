require "Redemption/TraitWeb"

if not CharacterCreationProfession then
    require "OptionScreens/CharacterCreationProfession"
end

local TW = Redemption.TraitWeb

local _addTrait = CharacterCreationProfession.addTrait
function CharacterCreationProfession:addTrait(trait)
    if TW.isEnabled() and not TW.beforeAddTrait(self, trait) then
        return
    end
    _addTrait(self, trait)
    if TW.isEnabled() then
        TW.afterAddTrait(self, trait)
    end
end

local _removeTrait = CharacterCreationProfession.removeTrait
function CharacterCreationProfession:removeTrait(index)
    local trait = self.listboxTraitSelected:getItem(index).item
    _removeTrait(self, index)
    if TW.isEnabled() and trait then
        TW.afterRemoveTrait(self, trait)
    end
end

local _onSelectProf = CharacterCreationProfession.onSelectProf
function CharacterCreationProfession:onSelectProf(characterProfessionDefinition)
    _onSelectProf(self, characterProfessionDefinition)
    if TW.isEnabled() and Redemption.Config.TRAIT_POOL_POINTS then
        TW.resetPoolFromSelection(self)
        self.pointToSpend = TW.poolFree()
    end
end

return true