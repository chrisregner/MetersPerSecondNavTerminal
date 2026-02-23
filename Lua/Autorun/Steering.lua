LuaUserData.RegisterType("Barotrauma.GUIFrame")
LuaUserData.RegisterType("Barotrauma.GUILayoutGroup")
LuaUserData.RegisterType("Barotrauma.GUITextBlock")

local SteeringDescriptor = LuaUserData.RegisterType("Barotrauma.Items.Components.Steering")
LuaUserData.MakeFieldAccessible(SteeringDescriptor, "statusContainer")

local function toTable(enumerable)
    local tbl = {}
    if enumerable == nil then return tbl end

    for item in enumerable do
        table.insert(tbl, item)
    end

    return tbl
end

Hook.Patch("Barotrauma.Items.Components.Steering", "CreateGUI", function(instance, ptable)
    local statusContainer = instance.statusContainer
    if not statusContainer then return end

    local statusChildren = toTable(statusContainer.Children)
    local paddedStatusContainer = statusChildren[1] 
    if not paddedStatusContainer then return end

    local paddedChildren = toTable(paddedStatusContainer.Children)

    for i, frame in ipairs(paddedChildren) do
        -- FIX: Capture 'i' in a local variable so the TextGetter uses the correct row
        local rowIndex = i 

        local frameChildren = toTable(frame.Children)
        local layoutGroup = frameChildren[1]

        if layoutGroup then
            local groupChildren = toTable(layoutGroup.Children)

            local centerLabelFrame = groupChildren[2]
            local centerLabel = centerLabelFrame and toTable(centerLabelFrame.Children)[1]

            local rightFrame = groupChildren[3]
            local digitalFrame = rightFrame and toTable(rightFrame.Children)[1]
            local digitalText = digitalFrame and toTable(digitalFrame.Children)[1]

            if rowIndex == 1 or rowIndex == 2 then
                if centerLabel then
                    centerLabel.Text = "m/s"
                end

                if digitalText then
                    digitalText.TextGetter = function()
                        local controlledSub = instance.ControlledSub
                        if controlledSub == nil then return "0.0" end

                        local vel = controlledSub.Velocity
                        local val = 0

                        if rowIndex == 1 then -- Descent (Vertical)
                            -- The original code does: (vel.Y * 0.01) * 100 * 3.6
                            -- To get m/s, we just do: vel.Y
                            val = -vel.Y 
                        elseif rowIndex == 2 then -- Horizontal Velocity
                            val = vel.X
                            if controlledSub.FlippedX then val = -val end
                        end

                        return string.format("%.1f", val)
                    end
                end
            end
        end
    end
end, Hook.HookMethodType.After)
