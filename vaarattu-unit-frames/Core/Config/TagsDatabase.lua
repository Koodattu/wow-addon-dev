local _, UUF = ...
local oUF = UUF.oUF
oUF.Tags = oUF.Tags or {}

function UUFG:AddTag(tagString, tagEvents, tagMethod, tagType, tagDescription)
    -- tagString: The string used to call the tag, e.g., "curhp:abbr"
    -- tagEvents: A space-separated string of events that will trigger an update of the tag
    -- tagMethod: A function that takes a unit as an argument and returns the tag's value
    -- tagType: "Health", "Power", "Name", "Misc"
    -- tagDescription: A short description of what the tag does.
    -- tagType, tagDescription are used for the configuration UI. Please provide them. Prefix of your AddOn Name is also advised.
    -- EG: UUFG:AddTag("BCDM: Health", "UNIT_HEALTH UNIT_MAXHEALTH", function(unit) return UnitHealth(unit) or 0 end, "Health", "Show Health")

    if not tagString or not tagEvents or not tagMethod or not tagType or not tagDescription then return end

    oUF.Tags.Methods[tagString] = tagMethod
    oUF.Tags.Events[tagString] = (oUF.Tags.Events[tagString] and (oUF.Tags.Events[tagString] .. " ") or "") .. tagEvents

    local tagDatabase = UUF:FetchTagData(tagType)
    if not tagDatabase then return end

    tagDatabase[1][tagString] = tagDescription

    for _, existing in ipairs(tagDatabase[2]) do
        if existing == tagString then return end
    end

    table.insert(tagDatabase[2], tagString)
end

oUF.Tags.SharedEvents.PLAYER_ROLES_ASSIGNED = true
local healthEvents = "UNIT_HEALTH UNIT_MAXHEALTH UNIT_CONNECTION"
local healerEvents = "UNIT_POWER_UPDATE UNIT_MAXPOWER PLAYER_ROLES_ASSIGNED GROUP_ROSTER_UPDATE"
local Tags = {
    ["perhp"] = healthEvents,
    ["perhp-with-sign"] = healthEvents,
    ["curhp:abbr"] = healthEvents,
    ["curhpperhp"] = healthEvents,
    ["curhpperhp:abbr"] = healthEvents,
    ["absorbs"] = "UNIT_ABSORB_AMOUNT_CHANGED",
    ["absorbs:abbr"] = "UNIT_ABSORB_AMOUNT_CHANGED",
    ["absorbs:truncate"] = "UNIT_ABSORB_AMOUNT_CHANGED",
    ["maxhp:abbr"] = healthEvents,
    ["maxhp:abbr:colour"] = healthEvents,

    ["curpp:colour"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
    ["curpp:abbr"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
    ["curpp:abbr:colour"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
	["curpp:manapercent"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
	["curpp:manapercent:healer"] = healerEvents,
	["curpp:manapercent:healer:colour"] = healerEvents,
	["curpp:manapercent-with-sign:healer"] = healerEvents,
	["curpp:manapercent-with-sign:healer:colour"] = healerEvents,
	["curpp:manapercent:abbr"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
    ["curpp:manapercent-with-sign"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
    ["curpp:manapercent-with-sign:abbr"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",

    ["maxpp:abbr"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
    ["maxpp:colour"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
    ["maxpp:abbr:colour"] = "UNIT_POWER_UPDATE UNIT_MAXPOWER",

    ["name"] = "UNIT_CONNECTION GROUP_ROSTER_UPDATE",
    ["name:colour"] = "UNIT_CLASSIFICATION_CHANGED UNIT_CONNECTION UNIT_FACTION UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE",
    ["name:target"] = "UNIT_CONNECTION UNIT_NAME_UPDATE UNIT_TARGET GROUP_ROSTER_UPDATE",
    ["name:target:colour"] = "UNIT_CONNECTION UNIT_NAME_UPDATE UNIT_TARGET GROUP_ROSTER_UPDATE",

    ["reactioncolour"] = "UNIT_FACTION UNIT_NAME_UPDATE",
}

for i = 1, 25 do
    Tags["name:short:" .. i] = "UNIT_CONNECTION UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE"
end

for i = 1, 25 do
    Tags["name:short:" .. i .. ":colour"] = "UNIT_CONNECTION UNIT_NAME_UPDATE GROUP_ROSTER_UPDATE"
end

for i = 1, 25 do
    Tags["name:target:short:" .. i] = "UNIT_CONNECTION UNIT_NAME_UPDATE UNIT_TARGET GROUP_ROSTER_UPDATE"
end

for i = 1, 25 do
    Tags["name:target:short:" .. i .. ":colour"] = "UNIT_CONNECTION UNIT_NAME_UPDATE UNIT_TARGET GROUP_ROSTER_UPDATE"
end

for i = 1, 3 do
    Tags["perhp" .. ":" .. i] = healthEvents
    Tags["perhp-with-sign" .. ":" .. i] = healthEvents
    Tags["curhpperhp" .. ":" .. i] = healthEvents
    Tags["curhpperhp:abbr" .. ":" .. i] = healthEvents
    Tags["perpp" .. ":" .. i] = "UNIT_POWER_UPDATE UNIT_MAXPOWER"
    Tags["curpp:manapercent" .. ":" .. i] = "UNIT_POWER_UPDATE UNIT_MAXPOWER"
    Tags["curpp:manapercent:abbr" .. ":" .. i] = "UNIT_POWER_UPDATE UNIT_MAXPOWER"
    Tags["curpp:manapercent-with-sign" .. ":" .. i] = "UNIT_POWER_UPDATE UNIT_MAXPOWER"
    Tags["curpp:manapercent-with-sign:abbr" .. ":" .. i] = "UNIT_POWER_UPDATE UNIT_MAXPOWER"
end

UUF.SEPARATOR_TAGS = {
{
    ["||"] = "|",
    ["-"] = "-",
    ["/"] = "/",
    [" "] = "Space",
    ["[]"] = "[]",
    ["()"] = "()",
    ["•"] = "•",
},
{
    "||",
    "-",
    "/",
    "[]",
    "()",
    "•",
    " ",
}
}

UUF.TOT_SEPARATOR_TAGS = {
    {
        ["»"] = "»",
        ["-"] = "-",
        [">"] = ">",
        [">>"] = ">>",
        ["•"] = "•",
    },
    {
        "»",
        "-",
        ">",
        ">>",
        "•",
    }
}

local abbrevData = {
   breakpointData = {
      {
         breakpoint = 1e12,
         abbreviation = "B",
         significandDivisor = 1e10,
         fractionDivisor = 100,
         abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e11,
         abbreviation = "B",
         significandDivisor = 1e9,
         fractionDivisor = 1,
         abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e10,
         abbreviation = "B",
         significandDivisor = 1e8,
         fractionDivisor = 10,
         abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e9,
         abbreviation = "B",
         significandDivisor = 1e7,
         fractionDivisor = 100,
         abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e8,
         abbreviation = "M",
         significandDivisor = 1e6,
         fractionDivisor = 1,
         abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e7,
         abbreviation = "M",
         significandDivisor = 1e5,
         fractionDivisor = 10,
        abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e6,
         abbreviation = "M",
         significandDivisor = 1e4,
         fractionDivisor = 100,
         abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e5,
         abbreviation = "K",
         significandDivisor = 1000,
         fractionDivisor = 1,
         abbreviationIsGlobal = false,
      },
      {
         breakpoint = 1e4,
         abbreviation = "K",
         significandDivisor = 100,
         fractionDivisor = 10,
         abbreviationIsGlobal = false,
      },
   },
}

local function AbbreviateValue(value)
    local useCustomAbbreviations = UUF.db.profile.General.UseCustomAbbreviations
    if useCustomAbbreviations then
        return AbbreviateNumbers(value, abbrevData)
    else
        return AbbreviateLargeNumbers(value)
    end
end

for tagString, tagEvents in pairs(Tags) do
    oUF.Tags.Events[tagString] = (oUF.Tags.Events[tagString] and (oUF.Tags.Events[tagString] .. " ") or "") .. tagEvents
end

local function FetchUnitPowerColour(unit)
    local powerType = UnitPowerType(unit)
    local powerColour = powerType and UUF.db.profile.General.Colours.Power[powerType]
    if powerColour then
        local powerColourR, powerColourG, powerColourB = unpack(powerColour)
        return powerColourR, powerColourG, powerColourB
    end
    return 1, 1, 1
end

local function HealthStatus(unit)
    if not unit or not UnitExists(unit) then return "" end
    if UnitIsDead(unit) then return DEAD end
    if UnitIsGhost(unit) then return "Ghost" end
    if not UnitIsConnected(unit) then return "Offline" end
end

local function HealthPercentTag(format)
    return function(unit)
        local status = HealthStatus(unit)
        if status then return status end
        local percent = UnitHealthPercent(unit, false, CurveConstants.ScaleTo100)
        return string.format(format, percent)
    end
end

local function CombinedHealthTag(precision, abbreviate)
    local percentFormat = "%." .. precision .. "f%%"
    return function(unit)
        local status = HealthStatus(unit)
        if status then return status end
        local health = UnitHealth(unit)
        if abbreviate then health = AbbreviateValue(health) end
        local percent = UnitHealthPercent(unit, false, CurveConstants.ScaleTo100)
        if UUF.SEPARATOR == "[]" then
            return string.format("%s [" .. percentFormat .. "]", health, percent)
        elseif UUF.SEPARATOR == "()" then
            return string.format("%s (" .. percentFormat .. ")", health, percent)
        elseif UUF.SEPARATOR == " " then
            return string.format("%s " .. percentFormat, health, percent)
        end
        return string.format("%s %s " .. percentFormat, health, UUF.SEPARATOR, percent)
    end
end

oUF.Tags.Methods["perhp"] = HealthPercentTag("%.0f")
oUF.Tags.Methods["perhp-with-sign"] = HealthPercentTag("%.0f%%")
oUF.Tags.Methods["curhpperhp"] = CombinedHealthTag(0)
oUF.Tags.Methods["curhpperhp:abbr"] = CombinedHealthTag(0, true)

oUF.Tags.Methods["curhp:abbr"] = function(unit)
    local status = HealthStatus(unit)
    if status then return status end
    return string.format("%s", AbbreviateValue(UnitHealth(unit)))
end

oUF.Tags.Methods["absorbs"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local absorbAmount = UnitGetTotalAbsorbs(unit)
    return string.format("%s", absorbAmount)
end

oUF.Tags.Methods["absorbs:abbr"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local absorbAmount = UnitGetTotalAbsorbs(unit)
    return string.format("%s", AbbreviateValue(absorbAmount))
end

oUF.Tags.Methods["absorbs:truncate"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local absorbAmount = UnitGetTotalAbsorbs(unit)
    return string.format("%s", C_StringUtil.TruncateWhenZero(absorbAmount))
end

oUF.Tags.Methods["curpp:colour"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local powerColourR, powerColourG, powerColourB = FetchUnitPowerColour(unit)
    local unitPower = UnitPower(unit)
    return string.format("|cff%02x%02x%02x%s|r", powerColourR * 255, powerColourG * 255, powerColourB * 255, unitPower)
end

oUF.Tags.Methods["maxpp:colour"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local powerColourR, powerColourG, powerColourB = FetchUnitPowerColour(unit)
    local unitPowerMax = UnitPowerMax(unit)
    return string.format("|cff%02x%02x%02x%s|r", powerColourR * 255, powerColourG * 255, powerColourB * 255, unitPowerMax)
end

oUF.Tags.Methods["curpp:abbr"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local unitPower = UnitPower(unit)
    return string.format("%s", AbbreviateValue(unitPower))
end

-- Power amounts can be secret. Select the format by power type or role only.
local function ManaPercentTag(format, abbreviate)
    return function(unit)
        if not unit or not UnitExists(unit) then return "" end
        if UnitPowerType(unit) == Enum.PowerType.Mana then
            local percent = UnitPowerPercent(unit, Enum.PowerType.Mana, true, CurveConstants.ScaleTo100)
            return string.format(format, percent)
        end
        local power = UnitPower(unit)
        if abbreviate then return string.format("%s", AbbreviateValue(power)) end
        return string.format("%s", power)
    end
end

local function RegisterManaTags(suffix, format)
    oUF.Tags.Methods["curpp:manapercent" .. suffix] = ManaPercentTag(format)
    oUF.Tags.Methods["curpp:manapercent-with-sign" .. suffix] = ManaPercentTag(format .. "%%")
    oUF.Tags.Methods["curpp:manapercent:abbr" .. suffix] = ManaPercentTag(format, true)
    oUF.Tags.Methods["curpp:manapercent-with-sign:abbr" .. suffix] = ManaPercentTag(format .. "%%", true)
end

RegisterManaTags("", "%.0f")

local function HealerManaTag(format, coloured)
    return function(unit)
        if not unit or not UnitExists(unit) then return "" end
        local role = UnitGroupRolesAssigned(unit)
        if UUF:IsSecretValue(role) or role ~= "HEALER" then return "" end
        local percent = UnitPowerPercent(unit, Enum.PowerType.Mana, true, CurveConstants.ScaleTo100)
        if not coloured then return string.format(format, percent) end
        local colour = UUF.db.profile.General.Colours.Power[Enum.PowerType.Mana]
        if not colour then return "" end
        return string.format(format, colour[1] * 255, colour[2] * 255, colour[3] * 255, percent)
    end
end

oUF.Tags.Methods["curpp:manapercent:healer"] = HealerManaTag("%.0f")
oUF.Tags.Methods["curpp:manapercent:healer:colour"] = HealerManaTag("|cff%02x%02x%02x%.0f|r", true)
oUF.Tags.Methods["curpp:manapercent-with-sign:healer"] = HealerManaTag("%.0f%%")
oUF.Tags.Methods["curpp:manapercent-with-sign:healer:colour"] = HealerManaTag("|cff%02x%02x%02x%.0f%%|r", true)

oUF.Tags.Methods["maxpp:abbr"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local unitPowerMax = UnitPowerMax(unit)
    return string.format("%s", AbbreviateValue(unitPowerMax))
end

oUF.Tags.Methods["curpp:abbr:colour"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local powerColourR, powerColourG, powerColourB = FetchUnitPowerColour(unit)
    local unitPower = UnitPower(unit)
    return string.format("|cff%02x%02x%02x%s|r", powerColourR * 255, powerColourG * 255, powerColourB * 255, AbbreviateValue(unitPower))
end

oUF.Tags.Methods["maxpp:abbr:colour"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local powerColourR, powerColourG, powerColourB = FetchUnitPowerColour(unit)
    local unitPowerMax = UnitPowerMax(unit)
    return string.format("|cff%02x%02x%02x%s|r", powerColourR * 255, powerColourG * 255, powerColourB * 255, AbbreviateValue(unitPowerMax))
end

oUF.Tags.Methods["maxhp:abbr"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local unitMaxHealth = UnitHealthMax(unit)
    return string.format("%s", AbbreviateValue(unitMaxHealth))
end

oUF.Tags.Methods["maxhp:abbr:colour"] = function(unit)
    if not unit or not UnitExists(unit) then return "" end
    local classColourR, classColourG, classColourB = UUF:GetUnitColour(unit)
    local unitMaxHealth = UnitHealthMax(unit)
    return string.format("|cff%02x%02x%02x%s|r", classColourR * 255, classColourG * 255, classColourB * 255, AbbreviateValue(unitMaxHealth))
end

oUF.Tags.Methods["name:colour"] = function(unit)
    local classColourR, classColourG, classColourB = UUF:GetUnitColour(unit)
    local unitName = UnitName(unit)
	if UUF:IsSecretValue(unitName) then return unitName end
    if not unitName then return "" end
    return string.format("|cff%02x%02x%02x%s|r", classColourR * 255, classColourG * 255, classColourB * 255, unitName)
end

oUF.Tags.Methods["name:target"] = function(unit)
    local targetUnit = unit and (unit .. "target")
    local arrowSeperator = UUF.TOT_SEPARATOR
    if not targetUnit or not UnitExists(targetUnit) then return "" end
	local unitName = UnitName(targetUnit)
	if UUF:IsSecretValue(unitName) then return unitName end
    if not unitName then return "" end
	return string.format(" %s %s", arrowSeperator, unitName)
end

oUF.Tags.Methods["name:target:colour"] = function(unit)
    local targetUnit = unit and (unit .. "target")
    local arrowSeperator = UUF.TOT_SEPARATOR
    if not targetUnit or not UnitExists(targetUnit) then return "" end
    local classColourR, classColourG, classColourB = UUF:GetUnitColour(targetUnit)
    local unitName = UnitName(targetUnit)
	if UUF:IsSecretValue(unitName) then return unitName end
    if not unitName then return "" end
    return string.format(" %s |cff%02x%02x%02x%s|r", arrowSeperator, classColourR * 255, classColourG * 255, classColourB * 255, unitName)
end

oUF.Tags.Methods["resetcolor"] = function(unit)
    return "|r"
end

oUF.Tags.Methods["reactioncolour"] = function(unit)
    local unitReaction = UnitReaction(unit, "player")
    local reactionColour = unitReaction and UUF.db.profile.General.Colours.Reaction[unitReaction]
    if reactionColour then
        local reactionColourR, reactionColourG, reactionColourB = unpack(reactionColour)
        return string.format("|cff%02x%02x%02x", reactionColourR * 255, reactionColourG * 255, reactionColourB * 255)
    end
    return "|cFFFFFFFF"
end

local function ShortenUnitName(unit, maxChars)
    if not unit or not UnitExists(unit) then return "" end
    local unitName = UnitName(unit)
    if UUF:IsSecretValue(unitName) then return unitName end
    if not unitName then return "" end
    if maxChars and maxChars > 0 then
        unitName = string.format("%." .. maxChars .. "s", unitName)
    end
    return UUF:CleanTruncateUTF8String(unitName)
end

for i = 1, 25 do
    oUF.Tags.Methods["name:short:" .. i] = function(unit) return ShortenUnitName(unit, i) end
end

for i = 1, 25 do
    oUF.Tags.Methods["name:short:" .. i .. ":colour"] = function(unit)
        local classColourR, classColourG, classColourB = UUF:GetUnitColour(unit)
        local shortenedName = ShortenUnitName(unit, i)
		if UUF:IsSecretValue(shortenedName) then return shortenedName end
        return string.format("|cff%02x%02x%02x%s|r", classColourR * 255, classColourG * 255, classColourB * 255, shortenedName)
    end
end

for i = 1, 25 do
    oUF.Tags.Methods["name:target:short:" .. i] = function(unit)
        local targetUnit = unit and (unit .. "target")
        if not targetUnit or not UnitExists(targetUnit) then return "" end
        local shortenedName = ShortenUnitName(targetUnit, i)
        local arrowSeperator = UUF.TOT_SEPARATOR
		if UUF:IsSecretValue(shortenedName) then return shortenedName end
        return string.format(" %s %s", arrowSeperator, shortenedName)
    end
end

for i = 1, 25 do
    oUF.Tags.Methods["name:target:short:" .. i .. ":colour"] = function(unit)
        local targetUnit = unit and (unit .. "target")
        if not targetUnit or not UnitExists(targetUnit) then return "" end
        local classColourR, classColourG, classColourB = UUF:GetUnitColour(targetUnit)
        local shortenedName = ShortenUnitName(targetUnit, i)
        local arrowSeperator = UUF.TOT_SEPARATOR
		if UUF:IsSecretValue(shortenedName) then return shortenedName end
        return string.format(" %s |cff%02x%02x%02x%s|r", arrowSeperator, classColourR * 255, classColourG * 255, classColourB * 255, shortenedName)
    end
end

for i = 1, 3 do
    local precision = i

    oUF.Tags.Methods["perhp:" .. precision] = HealthPercentTag("%." .. precision .. "f")
    oUF.Tags.Methods["perhp-with-sign:" .. precision] = HealthPercentTag("%." .. precision .. "f%%")

    oUF.Tags.Methods["curhpperhp:" .. precision] = CombinedHealthTag(precision)
    oUF.Tags.Methods["curhpperhp:abbr:" .. precision] = CombinedHealthTag(precision, true)

    oUF.Tags.Methods["perpp" .. ":" .. precision] = function(unit)
        if not unit or not UnitExists(unit) then return "" end
        local unitPowerPercent = UnitPowerPercent(unit, nil, true, CurveConstants.ScaleTo100)
        return string.format("%." .. precision .. "f", unitPowerPercent)
    end

    RegisterManaTags(":" .. precision, "%." .. precision .. "f")
end

local HealthTags = {
    {
        ["curhp"] = "Current Health",
        ["curhp:abbr"] = "Current Health with Abbreviation",
        ["perhp"] = "Percentage Health",
        ["curhpperhp"] = "Current Health and Percentage",
        ["curhpperhp:abbr"] = "Current Health and Percentage with Abbreviation",
        ["maxhp:abbr"] = "Maximum Health with Abbreviation",
        ["absorbs"] = "Total Absorbs",
        ["absorbs:abbr"] = "Total Absorbs with Abbreviation",
        ["absorbs:truncate"] = "Total Absorbs but will hide when at zero.",
        ["missinghp"] = "Missing Health",
        ["perhp:2"] = "Percentage Health with Decimal Precision (1 - 3)",
        ["curhpperhp:2"] = "Current Health and Percentage with Decimal Precision (1 - 3)",
        ["curhpperhp:abbr:2"] = "Current Health and Percentage with Abbreviation and Decimal Precision (1 - 3)",
    },
    {
        "curhp",
        "curhp:abbr",
        "perhp",
        "curhpperhp",
        "curhpperhp:abbr",
        "maxhp:abbr",
        "absorbs",
        "absorbs:abbr",
        "absorbs:truncate",
        "missinghp",
        "perhp:2",
        "curhpperhp:2",
        "curhpperhp:abbr:2",
    }

}

local PowerTags = {
    {
        ["perpp"] = "Percentage Power",
        ["curpp"] = "Current Power",
        ["curpp:colour"] = "Current Power with Colour",
        ["curpp:abbr"] = "Current Power with Abbreviation",
        ["curpp:abbr:colour"] = "Current Power with Abbreviation and Colour",
        ["maxpp"] = "Maximum Power",
        ["maxpp:abbr"] = "Maximum Power with Abbreviation",
        ["maxpp:colour"] = "Maximum Power with Colour",
        ["maxpp:abbr:colour"] = "Maximum Power with Abbreviation and Colour",
        ["missingpp"] = "Missing Power",
		["curpp:manapercent"] = "Current Power but Mana as Percentage",
		["curpp:manapercent:healer"] = "Mana Percentage for Healers",
		["curpp:manapercent-with-sign:healer"] = "Mana Percentage for Healers with % Sign",
		["curpp:manapercent-with-sign:healer:colour"] = "Mana Percentage for Healers with % Sign and Mana Colour",
		["curpp:manapercent:abbr"] = "Current Power but Mana as Percentage with Abbreviation",
        ["curpp:manapercent-with-sign"] = "Current Power but Mana as Percentage with % Sign",
        ["curpp:manapercent-with-sign:abbr"] = "Current Power but Mana as Percentage with % Sign and Abbreviation",
        ["perpp:2"] = "Percentage Power with Decimal Precision (1 - 3)",
        ["curpp:manapercent:2"] = "Current Power but Mana as Percentage with Decimal Precision (1 - 3)",
        ["curpp:manapercent:abbr:2"] = "Current Power but Mana as Percentage with Abbreviation and Decimal Precision (1 - 3)",
        ["curpp:manapercent-with-sign:2"] = "Current Power but Mana as Percentage with % Sign and Decimal Precision (1 - 3)",
        ["curpp:manapercent-with-sign:abbr:2"] = "Current Power but Mana as Percentage with % Sign, Abbreviation and Decimal Precision (1 - 3)",
    },
    {
        "perpp",
        "curpp",
        "curpp:colour",
        "curpp:abbr",
        "curpp:abbr:colour",
		"curpp:manapercent",
		"curpp:manapercent:healer",
		"curpp:manapercent:healer:colour",
		"curpp:manapercent:abbr",
        "curpp:manapercent-with-sign",
        "curpp:manapercent-with-sign:abbr",
        "perpp:2",
        "curpp:manapercent:2",
        "curpp:manapercent:abbr:2",
        "curpp:manapercent-with-sign:2",
        "curpp:manapercent-with-sign:abbr:2",
        "maxpp",
        "maxpp:abbr",
        "maxpp:colour",
        "maxpp:abbr:colour",
        "missingpp",
    }
}

local NameTags = {
    {
        ["name"] = "Unit Name",
        ["name:colour"] = "Unit Name with Colour",
        ["name:short:10"] = "Unit Name Shortened (1 - 25 Chars)",
        ["name:short:10:colour"] = "Unit Name Shortened (1 - 25 Chars) with Colour",
        ["name:target"] = "Target Unit Name",
        ["name:target:colour"] = "Target Unit Name with Colour",
        ["name:target:short:10"] = "Target Unit Name Shortened (1 - 25 Chars)",
        ["name:target:short:10:colour"] = "Target Unit Name Shortened (1 - 25 Chars) with Colour",
    },
    {
        "name",
        "name:colour",
        "name:short:10",
        "name:short:10:colour",
        "name:target",
        "name:target:colour",
        "name:target:short:10",
        "name:target:short:10:colour",
    }
}

local MiscTags = {
    {
        ["classification"] = "Unit Classification",
        ["shortclassification"] = "Unit Classification with Abbreviation",
        ["creature"] = "Creature Type",
        ["group"] = "Group Number",
        ["level"] = "Unit Level",
        ["powercolor"] = "Unit Power Colour - Prefix",
        ["raidcolor"] = "Unit Class Colour - Prefix",
        ["reactioncolour"] = "Unit Reaction Colour - Prefix",
        ["class"] = "Unit Class",
        ["resetcolor"] = "Resets Colour Prefix",
    },
    {
        "classification",
        "shortclassification",
        "creature",
        "group",
        "level",
        "powercolor",
        "raidcolor",
        "reactioncolour",
        "class",
        "resetcolor",
    }
}

function UUF:FetchTagData(queriedDB)
    if queriedDB == "Health" then
        return HealthTags
    elseif queriedDB == "Power" then
        return PowerTags
    elseif queriedDB == "Name" then
        return NameTags
    elseif queriedDB == "Misc" then
        return MiscTags
    end
end

function UUFG:GetTags()
    return oUF.Tags
end
