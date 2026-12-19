local onEvent
function CreateFrame()
    return {
        RegisterEvent = function() end,
        SetScript = function(_, _, callback) onEvent = callback end,
    }
end
function UnitCanAttack() return true end
C_CurveUtil = {
    EvaluateColorValueFromBoolean = function(value, yes, no)
        if value then return yes end
        return no
    end,
}
local cooldown, spell = nil, 2139
C_Spell = {GetSpellCooldown = function() return cooldown end}
local style = {Foreground = {0, 1, 0, 1}, InterruptCooldownColour = {1, 0, 0, 1}}
local bar = {
    UUFCastActive = true, UUFNotInterruptible = false,
    IsShown = function() return true end,
    SetStatusBarColor = function(self, r, g) self.red, self.green = r, g end,
}
local addon = {
    db = {profile = {Units = {target = {CastBar = style}}}},
    TARGET = {__unit = "target", Castbar = bar},
}
C_StringUtil = {CreateNumericRuleFormatter = function() return {} end}
C_AddOns = {GetAddOnMetadata = function() return "Vaarattu" end}
function LibStub() return {Register = function() end} end
function UnitClassBase() return "MAGE" end
C_SpellBook = {IsSpellKnownOrInSpellBook = function(id) return id == spell end}
Enum = {SpellBookSpellBank = {Pet = 1}}
assert(loadfile("vaarattu-unit-frames/Elements/CastBar.lua"))("VaarattuUnitFrames", addon)
assert(loadfile("vaarattu-unit-frames/Core/Globals.lua"))("VaarattuUnitFrames", addon)

local function check(event, red, green)
    onEvent(nil, event)
    assert(bar.red == red and bar.green == green, event .. " produced the wrong cast colour")
end
check("SPELL_UPDATE_COOLDOWN", 0, 1)
cooldown = {isEnabled = true, isActive = true, isOnGCD = true}
check("SPELL_UPDATE_COOLDOWN", 0, 1)
cooldown.isOnGCD = false
check("SPELL_UPDATE_COOLDOWN", 1, 0)
-- Outside the cooldown event Blizzard does not guarantee isOnGCD.
cooldown.isOnGCD = true
check("SPELLS_CHANGED", 1, 0)
bar.UUFNotInterruptible = true
check("SPELLS_CHANGED", 0, 1)
bar.UUFNotInterruptible = false
spell = nil
check("SPELLS_CHANGED", 0, 1)
-- oUF keeps failed casts visible for the configured hold time.
local function noop() end
local widget = {GetFrameLevel = function() return 1 end}
function widget:CreateTexture() return self end
function widget:CreateFontString() return self end
function CreateFrame(_, name)
    if name:match("_CastBar$") then return setmetatable(bar, {__index = widget}) end
    return widget
end
setmetatable(widget, {__index = function() return noop end})
addon.Media = {}
addon.db.profile.General = {Fonts = {Shadow = {}}}
addon.db.profile.Units.target.Frame = {}
local label = {Layout = {"CENTER"}, Colour = {}}
style.Enabled, style.Height, style.Layout = true, 20, {}
style.Background, style.NotInterruptibleColour, style.Icon = {}, {}, {}
style.InterruptedFailedColour = {0.5, 0.5, 0.5, 1}
style.Text = {SpellName = label, Duration = label}
addon:CreateUnitCastBar(addon.TARGET, "target")
for _, callback in ipairs({"PostCastFail", "PostCastInterrupted"}) do
    bar:PostCastStart("target", 1, false, "Fireball")
    assert(bar.UUFCastActive)
    bar[callback](bar, "target", 1)
    check("SPELL_UPDATE_COOLDOWN", 0.5, 0.5)
    bar:PostCastInterruptible("target", 1, true)
    assert(bar.red == 0.5 and bar.green == 0.5)
end
print("Interrupt, failed cast and global cooldown regression checks passed")
