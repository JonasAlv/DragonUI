-- Copyright (c) 2026 NeticSoul. Licensed under the MIT License; see LICENSE.

local addon = select(2, ...)

-- Blizzard drops state events on empty slots without unchecking, so a paged-out cast stays lit.
hooksecurefunc("ActionButton_Update", function(button)
    button = (type(button) == "table" and button) or this
    local action = button and button.action
    if action and not HasAction(action) then
        button:SetChecked(0)
    end
end)
