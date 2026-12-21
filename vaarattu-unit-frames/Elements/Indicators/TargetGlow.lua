local _, UUF = ...
UUF.TargetHighlightEvtFrames = {}

local unitIsTargetEvtFrame = CreateFrame("Frame")
unitIsTargetEvtFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
unitIsTargetEvtFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
unitIsTargetEvtFrame:RegisterEvent("UNIT_TARGET")
unitIsTargetEvtFrame:SetScript("OnEvent", function(_, event, eventUnit)
	local changedUnit = eventUnit and eventUnit .. "target"
	for frame, unit in pairs(UUF.TargetHighlightEvtFrames) do
		local unitChanged = event == "PLAYER_TARGET_CHANGED" or (event == "PLAYER_FOCUS_CHANGED" and (unit == "focus" or unit == "focustarget")) or unit == changedUnit
		if unitChanged and UUF:GetUnitDB(frame, unit).Indicators.Target.Enabled then UUF:UpdateTargetGlowIndicator(frame, unit) end
	end
end)

-- oUF auto-enables its own TargetIndicator when that field is present.
function UUF:CreateUnitTargetGlowIndicator(unitFrame, unit)
    local TargetIndicatorDB = UUF:GetUnitDB(unitFrame, unit).Indicators.Target
    if TargetIndicatorDB then
        if TargetIndicatorDB.Style == "Border" then
            unitFrame.UUFTargetIndicator = unitFrame.Container
        else
            unitFrame.TargetIndicatorFrame = CreateFrame("Frame", UUF:FetchFrameName(unit).."_TargetIndicator", unitFrame.Container, "BackdropTemplate")
            unitFrame.UUFTargetIndicator = unitFrame.TargetIndicatorFrame
            unitFrame.TargetIndicatorFrame:SetFrameLevel(unitFrame.Container:GetFrameLevel() + 3)
            unitFrame.TargetIndicatorFrame:SetBackdropColor(0, 0, 0, 0)
            unitFrame.UUFTargetIndicator:SetBackdrop({ edgeFile = "Interface\\AddOns\\VaarattuUnitFrames\\Media\\Textures\\Glow.tga", edgeSize = 3, insets = {left = -3, right = -3, top = -3, bottom = -3} })
            unitFrame.UUFTargetIndicator:SetPoint("TOPLEFT", unitFrame.Container, "TOPLEFT", -3, 3)
            unitFrame.UUFTargetIndicator:SetPoint("BOTTOMRIGHT", unitFrame.Container, "BOTTOMRIGHT", 3, -3)
            unitFrame.UUFTargetIndicator:SetBackdropBorderColor(TargetIndicatorDB.Colour[1], TargetIndicatorDB.Colour[2], TargetIndicatorDB.Colour[3], TargetIndicatorDB.Colour[4])
            unitFrame.UUFTargetIndicator:SetAlpha(0)
        end
    end
end

function UUF:UpdateUnitTargetGlowIndicator(unitFrame, unit)
    local TargetIndicatorDB = UUF:GetUnitDB(unitFrame, unit).Indicators.Target
    if unitFrame and TargetIndicatorDB then
        if unitFrame.UUFTargetIndicator and unitFrame.UUFTargetIndicator ~= unitFrame.Container then unitFrame.UUFTargetIndicator:SetAlpha(0) end
        if TargetIndicatorDB.Style == "Border" then
            unitFrame.UUFTargetIndicator = unitFrame.Container
            unitFrame.Container:SetBackdropBorderColor(0, 0, 0, 1)
            UUF:UpdateTargetGlowIndicator(unitFrame, unit)
            return
        end

        if not unitFrame.TargetIndicatorFrame then
            unitFrame.TargetIndicatorFrame = CreateFrame("Frame", UUF:FetchFrameName(unit).."_TargetIndicator", unitFrame.Container, "BackdropTemplate")
            unitFrame.TargetIndicatorFrame:SetFrameLevel(unitFrame.Container:GetFrameLevel() + 3)
        end
        unitFrame.UUFTargetIndicator = unitFrame.TargetIndicatorFrame
        unitFrame.UUFTargetIndicator:ClearAllPoints()
        unitFrame.UUFTargetIndicator:SetBackdropColor(0, 0, 0, 0)
        unitFrame.UUFTargetIndicator:SetBackdrop({ edgeFile = "Interface\\AddOns\\VaarattuUnitFrames\\Media\\Textures\\Glow.tga", edgeSize = 3, insets = {left = -3, right = -3, top = -3, bottom = -3} })
        unitFrame.UUFTargetIndicator:SetPoint("TOPLEFT", unitFrame.Container, "TOPLEFT", -3, 3)
        unitFrame.UUFTargetIndicator:SetPoint("BOTTOMRIGHT", unitFrame.Container, "BOTTOMRIGHT", 3, -3)
        unitFrame.UUFTargetIndicator:SetBackdropBorderColor(TargetIndicatorDB.Colour[1], TargetIndicatorDB.Colour[2], TargetIndicatorDB.Colour[3], TargetIndicatorDB.Colour[4])
        UUF:UpdateTargetGlowIndicator(unitFrame, unit)
    end
end

function UUF:UpdateTargetGlowIndicator(unitFrame, unit)
    if unitFrame and unitFrame.UUFTargetIndicator then
        local TargetIndicatorDB = UUF:GetUnitDB(unitFrame, unit).Indicators.Target
        if TargetIndicatorDB.Style == "Border" then
            local isTarget = TargetIndicatorDB.Enabled and UnitIsUnit("target", unit == "partyplayer" and "player" or unit)
            if UUF:IsSecretValue(isTarget) then isTarget = false end
            unitFrame.Container:SetBackdropBorderColor(isTarget and TargetIndicatorDB.Colour[1] or 0, isTarget and TargetIndicatorDB.Colour[2] or 0, isTarget and TargetIndicatorDB.Colour[3] or 0, isTarget and (TargetIndicatorDB.Colour[4] or 1) or 1)
        else
            unitFrame.Container:SetBackdropBorderColor(0, 0, 0, 1)
            if TargetIndicatorDB.Enabled then
                unitFrame.UUFTargetIndicator:SetAlphaFromBoolean(UnitIsUnit("target", unit == "partyplayer" and "player" or unit), 1, 0)
            else
                unitFrame.UUFTargetIndicator:SetAlpha(0)
            end
        end
    end
end

function UUF:RegisterTargetGlowIndicatorFrame(frameName, unit)
	if not unit or not frameName then return end
	local unitFrame = type(frameName) == "table" and frameName or _G[frameName]
	local DB = UUF:GetUnitDB(unitFrame, unit)
	if not unitFrame or not DB or not DB.Indicators.Target then return end
	if DB.Indicators.Target.Enabled then
		UUF.TargetHighlightEvtFrames[unitFrame] = unit
		UUF:UpdateTargetGlowIndicator(unitFrame, unit)
	else
		UUF.TargetHighlightEvtFrames[unitFrame] = nil
		if unitFrame.UUFTargetIndicator == unitFrame.Container then unitFrame.Container:SetBackdropBorderColor(0, 0, 0, 1) elseif unitFrame.UUFTargetIndicator then unitFrame.UUFTargetIndicator:SetAlpha(0) end
	end
end

function UUF:UnregisterTargetGlowIndicatorFrame(unitFrame)
	if unitFrame then UUF.TargetHighlightEvtFrames[unitFrame] = nil end
end
