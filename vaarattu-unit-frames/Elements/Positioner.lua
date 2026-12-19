local _, UUF = ...

function UUF:CreatePositionController()
    local ECDM

    if C_AddOns.IsAddOnLoaded("SkironCooldownManager") then
        ECDM = _G["SCM_GroupAnchor_1"]
    elseif C_AddOns.IsAddOnLoaded("Coolinator") then
        ECDM = _G["CoolinatorPrimaryGroupAnchor"]
    else
        ECDM = _G["EssentialCooldownViewer"]
    end

    if ECDM and ECDM:IsShown() then
        local CDMAnchor = CreateFrame("Frame", "UUF_CDMAnchor", UIParent)
        CDMAnchor:SetAllPoints(ECDM)
        CDMAnchor:SetSize(ECDM:GetWidth() or 300, ECDM:GetHeight() or 48)
    end
end

function UUF:AnchorMainFrame(frame, layout, useViewer)
    local point, relativePoint, x, y = unpack(layout)
    local viewer = useViewer and _G["UUF_CDMAnchor"]
    -- Opposing edges place the frame outside UIParent when the viewer is missing.
    if not viewer and ((point == "RIGHT" and relativePoint == "LEFT" and (useViewer or x <= 0))
        or (point == "LEFT" and relativePoint == "RIGHT" and (useViewer or x >= 0))) then
        relativePoint = "CENTER"
    end
    frame:SetPoint(point, viewer or UIParent, relativePoint, x, y)
end
