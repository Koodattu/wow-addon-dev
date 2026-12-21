local secret = {}
local function noop() end
local db = {
    Portrait = {Enabled = true, Style = "3D", Layout = {}},
    Indicators = {Target = {Enabled = true, Style = "Border", Colour = {1, 0, 0, 1}}},
    HealthBar = {DispelHighlight = {Enabled = true}},
}
local addon = {db = {profile = {Units = {targettarget = db}, General = {Range = {Enabled = true}}}}}
function addon:IsSecretValue(value) return value == secret end
function addon:GetNormalizedUnit(unit) return unit end
function addon:GetUnitDB() return db end
function addon:FetchFrameName() return "Test" end
function CreateFrame()
    return setmetatable({CreateTexture = CreateFrame, GetFrameLevel = function() return 1 end},
        {__index = function() return noop end})
end
function UnitClass() return "Mage", "MAGE" end
C_SpellBook = {}
for _, element in ipairs({"Portrait", "Indicators/TargetGlow", "Range", "DispelHighlight"}) do
    assert(loadfile("vaarattu-unit-frames/Elements/" .. element .. ".lua"))("VaarattuUnitFrames", addon)
end

local unit = "targettarget"
local frame = {__unit = unit, Container = CreateFrame(), RegisterEvent = noop}
local comparison = secret
function UnitIsUnit() return comparison end
function UnitGUID() return secret end
function UnitIsVisible() return true end
function UnitIsConnected() return true end
local displayed
function SetPortraitTexture(_, token) displayed = token end
local portrait = addon:CreateUnitPortrait(frame, unit)
portrait.Override(frame, "UNIT_PORTRAIT_UPDATE", "focus")
assert(not displayed, "a restricted comparison should not replace the portrait")
portrait.Override(frame, "UNIT_PORTRAIT_UPDATE", unit)
assert(displayed == unit)
comparison = true
portrait.Override(frame, "UNIT_PORTRAIT_UPDATE", "focus")
assert(displayed == "focus")

-- oUF probes the styled frame for its own TargetIndicator when spawning it.
local enableTarget
local ouf = {}
function ouf:AddElement(name, _, enable)
    if name == "TargetIndicator" then enableTarget = enable end
end
assert(loadfile("vaarattu-unit-frames/Libraries/oUF/elements/targetindicator.lua"))("VaarattuUnitFrames", {oUF = ouf})
local function checkOwnership(styledFrame)
    assert(not enableTarget(styledFrame, unit), "oUF claimed Vaarattu's " .. db.Indicators.Target.Style .. " indicator")
end
db.Indicators.Target.Style = "Glow"
local fresh = {__unit = unit, Container = CreateFrame(), RegisterEvent = noop}
addon:CreateUnitTargetGlowIndicator(fresh, unit)
checkOwnership(fresh)

db.Indicators.Target.Style = "Border"
function frame.Container:SetBackdropBorderColor(r) self.red = r end
addon:CreateUnitTargetGlowIndicator(frame, unit)
checkOwnership(frame)
addon:UpdateTargetGlowIndicator(frame, unit)
assert(frame.Container.red == 1)
comparison = secret
addon:UpdateTargetGlowIndicator(frame, unit)
assert(frame.Container.red == 0, "a restricted comparison should clear the border")

db.Indicators.Target.Style = "Glow"
addon:UpdateUnitTargetGlowIndicator(frame, unit)
checkOwnership(frame)
local glow = frame.TargetIndicatorFrame
function glow:SetAlphaFromBoolean(value, yes, no)
    assert(yes == 1 and no == 0)
    self.condition = value
end
addon:RegisterTargetGlowIndicatorFrame(frame, unit)
assert(glow.condition == secret, "pass the restricted comparison directly to the alpha setter")
db.Indicators.Target.Style = "Border"
addon:UpdateUnitTargetGlowIndicator(frame, unit)
checkOwnership(frame)

function UnitExists() return true end
function UnitIsDeadOrGhost() return false end
function UnitCanAttack() return false end
function UnitIsPlayer() return false end
function UnitInParty() return true end
function UnitInRaid() return secret end
local distance, checked = true, secret
function UnitInRange() return distance, checked end
function frame:SetAlpha(alpha) self.alpha = alpha end
function frame:SetAlphaFromBoolean(value) self.condition = value end
addon:UpdateRangeAlpha(frame, unit)
assert(frame.alpha == 1)
distance, checked = secret, true
addon:UpdateRangeAlpha(frame, unit)
assert(frame.condition == secret)

C_Secrets = {ShouldAurasBeSecret = function() return false end}
function UnitIsFriend() return false end
addon.LD = {GetMyDispelTypes = function() error("unexpected dispel lookup for hostile unit") end}
frame.DispelHighlight = {Hide = function(self) self.hidden = true end}
addon:UpdateUnitDispelState(frame, unit)
assert(frame.DispelHighlight.hidden)
print("Restricted unit comparison, portrait, range and dispel checks passed")
