local addon = {}
UIParent = {}
assert(loadfile("vaarattu-unit-frames/Elements/Positioner.lua"))("VaarattuUnitFrames", addon)

local player = {"RIGHT", "LEFT", -20, 0}
local target = {"LEFT", "RIGHT", 20, 0}
local frame = {}
function frame:SetPoint(point, parent, relativePoint, x, y)
    self.position = {point, parent, relativePoint, x, y}
end
local function check(layout, useViewer, expectedParent, relativePoint)
    addon:AnchorMainFrame(frame, layout, useViewer)
    local point, parent, relative, x, y = unpack(frame.position)
    assert(parent == expectedParent and relative == relativePoint)
    assert(point == layout[1] and x == layout[3] and y == layout[4])
end
check(player, true, UIParent, "CENTER")
check(target, true, UIParent, "CENTER")
check({"RIGHT", "LEFT", 20, -40}, true, UIParent, "CENTER")
check({"LEFT", "RIGHT", -20, -40}, true, UIParent, "CENTER")
UUF_CDMAnchor = {}
check(player, true, UUF_CDMAnchor, "LEFT")
check(target, true, UUF_CDMAnchor, "RIGHT")
check(player, false, UIParent, "CENTER")
check({"RIGHT", "LEFT", 400, -85}, false, UIParent, "LEFT")
check({"TOP", "TOP", 12, -20}, true, UUF_CDMAnchor, "TOP")
print("Player and target anchor regression checks passed")
