require "Redemption/RedemptionConfig"
require "Redemption/RedemptionArcade"

Redemption.Sandbox = Redemption.Sandbox or {}
local RS = Redemption.Sandbox
local Arcade = Redemption.Arcade

RS.PRESET_ID = "Redemption"

function RS.loadPreset(name)
    name = name or RS.PRESET_ID
    local opts = getSandboxOptions and getSandboxOptions() or nil
    if not opts then return false end
    opts:resetToDefault()
    local ok, err = pcall(function()
        opts:loadGameFile(name)
        opts:toLua()
    end)
    if not ok then
        print("Redemption.Sandbox.loadPreset failed: " .. tostring(err))
        return false
    end
    if Arcade and Arcade.syncSandboxFromConfig then
        Arcade.syncSandboxFromConfig()
    end
    return true
end

return RS