local tags = {Methods = {}, Events = {}, SharedEvents = {}}
local addon = {oUF = {Tags = tags}}
UUFG = {}
CurveConstants = {ScaleTo100 = {}}
DEAD = "DEAD"
local state = "online"
function UnitExists() return state ~= "missing" end
function UnitIsDead() return state == "dead" end
function UnitIsGhost() return state == "ghost" end
function UnitIsConnected() return state ~= "offline" end
function UnitHealthPercent(_, _, scale)
    assert(scale == CurveConstants.ScaleTo100)
    return 32.125
end
assert(loadfile("vaarattu-unit-frames/Core/Config/TagsDatabase.lua"))("VaarattuUnitFrames", addon)

assert(tags.SharedEvents.PLAYER_ROLES_ASSIGNED, "role updates carry no unit token")
for name in pairs(tags.Methods) do
    if name:find(":healer") then
        assert(tags.Events[name] and tags.Events[name]:find("PLAYER_ROLES_ASSIGNED"), name)
    elseif name:find("hp") then
        assert(tags.Events[name] and tags.Events[name]:find("UNIT_MAXHEALTH"), name)
        if not name:find("maxhp") then assert(tags.Events[name]:find("UNIT_CONNECTION"), name) end
    end
end

local function check(name, expected)
    local actual = tags.Methods[name]("target")
    assert(actual == expected, name .. " expected " .. expected .. ", got " .. tostring(actual))
end
check("perhp", "32")
check("perhp-with-sign", "32%")
check("perhp:1", "32.1")
check("perhp-with-sign:1", "32.1%")
check("perhp-with-sign:3", "32.125%")
for status, label in pairs({missing = "", dead = DEAD, ghost = "Ghost", offline = "Offline"}) do
    state = status
    check("perhp", label)
    check("perhp-with-sign:2", label)
    check("curhpperhp:1", label)
    check("curhpperhp:abbr:3", label)
end
state = "online"
Enum = {PowerType = {Mana = 0}}
addon.db = {profile = {General = {Colours = {Power = {[0] = {0, 0, 1}}}}}}
function addon:IsSecretValue(value) return value == "restricted" end
local role, powerType = "HEALER", 0
function UnitGroupRolesAssigned() return role end
function UnitPowerType() return powerType end
function UnitPowerPercent() return 75.5 end
function UnitPower()
    assert(powerType ~= 0, "Mana percentage must not require raw unit power")
    return 40
end
function UnitGetTotalAbsorbs() return 0 end
function UnitHealthMax() return 250 end
function UnitPowerMax() return 100 end
function AbbreviateLargeNumbers(n) return tostring(n) end
function UnitHealth() return 1250 end
function UnitName() return "restricted" end
function addon:GetUnitColour() return 1, 0, 0 end
check("name:colour", "restricted")
check("name:target", "restricted")
check("name:target:short:2", "restricted")
function UnitName() return nil end
check("name:target:colour", "")
addon.SEPARATOR = "[]"
check("curhpperhp:1", "1250 [32.1%]")
addon.SEPARATOR = "()"
check("curhpperhp:abbr:3", "1250 (32.125%)")
addon.SEPARATOR = " "
check("curhpperhp", "1250 32%")
addon.SEPARATOR = "/"
check("curhpperhp:abbr", "1250 / 32%")
check("absorbs", "0")
check("absorbs:abbr", "0")
check("maxhp:abbr", "250")
check("maxpp:abbr", "100")
check("curpp:manapercent-with-sign:healer", "76%")
check("curpp:manapercent-with-sign:healer:colour", "|cff0000ff76%|r")
check("curpp:manapercent:2", "75.50")
check("curpp:manapercent-with-sign:abbr:1", "75.5%")
check("curpp:manapercent:healer:colour", "|cff0000ff76|r")
role = "restricted"
check("curpp:manapercent:healer", "")
role, powerType = "DAMAGER", 3
check("curpp:manapercent:healer", "")
check("curpp:manapercent-with-sign:abbr:1", "40")
check("curpp:manapercent", "40")
print("Health, absorb and power tag regression checks passed")
