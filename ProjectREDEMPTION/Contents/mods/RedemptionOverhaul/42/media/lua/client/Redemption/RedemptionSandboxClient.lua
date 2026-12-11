require "Redemption/RedemptionSandbox"

if not SandboxOptionsScreen then
    require "OptionScreens/SandboxOptions"
end
if not MainScreen then
    require "OptionScreens/MainScreen"
end

local RS = Redemption.Sandbox
local presetAdded = false

local function redemptionPresetLabel()
    local t = getText("UI_NewGame_Redemption")
    if t and t ~= "" and t ~= "UI_NewGame_Redemption" then
        return t
    end
    return "Redemption"
end

local function ensureRedemptionInPresetList(screen)
    if presetAdded or not screen or not screen.addPresetToList then return end
    for i, preset in ipairs(screen.presets or {}) do
        if preset.name == RS.PRESET_ID then
            presetAdded = true
            return
        end
    end
    screen:addPresetToList(RS.PRESET_ID, redemptionPresetLabel(), false)
    presetAdded = true
end

local _loadPresets = SandboxOptionsScreen.loadPresets
function SandboxOptionsScreen:loadPresets()
    _loadPresets(self)
    ensureRedemptionInPresetList(self)
end

local _onPresetChange = SandboxOptionsScreen.onPresetChange
function SandboxOptionsScreen:onPresetChange()
    _onPresetChange(self)
end

local _setDefaultSandboxVars = MainScreen.setDefaultSandboxVars
function MainScreen:setDefaultSandboxVars()
    if RS.loadPreset(RS.PRESET_ID) then
        return
    end
    _setDefaultSandboxVars(self)
end

return true