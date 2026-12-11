require "Redemption/TraitWeb"
require "Redemption/RedemptionConfig"

if not CharacterCreationProfession then
    require "OptionScreens/CharacterCreationProfession"
end

local TW = Redemption.TraitWeb
local C = Redemption.Config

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
    if TW.isEnabled() and C.TRAIT_POOL_POINTS then
        TW.resetPoolFromSelection(self)
        self.pointToSpend = TW.poolFree()
    end
end

local _pointToSpend = CharacterCreationProfession.PointToSpend
function CharacterCreationProfession:PointToSpend()
    if TW.isEnabled() and C.TRAIT_POOL_POINTS then
        return TW.poolFree()
    end
    return _pointToSpend(self)
end

local _render = CharacterCreationProfession.render
function CharacterCreationProfession:render()
    _render(self)
    if not TW.isEnabled() or not C.TRAIT_POOL_POINTS then return end
    local pool = TW.poolFree()
    local cap = C.TRAIT_POOL_POINTS
    local title = "REDEMPTION TRAIT WEB"
    local sub = "Points available: " .. pool .. " / " .. cap .. "  (matches redemption.mod demo)"
    local axes = (C.TRAIT_LINKED_AXES and C.TRAIT_LINKED_AXES[1]) and "Linked: strength muscle trades speed agility" or ""
    local x, y = UI_BORDER_SPACING + 2, UI_BORDER_SPACING + 2
    self:drawText(title, x, y, 1, 0.42, 0.29, 1, UIFont.Medium)
    self:drawText(sub, x, y + 20, 0.95, 0.78, 0.55, 1, UIFont.Small)
    if axes ~= "" then
        self:drawText(axes, x, y + 36, 0.75, 0.75, 0.75, 1, UIFont.Small)
    end
end

return true