-- Click-through: a click on a background window of these apps both brings it
-- to the front and lands where you clicked, as on Windows. macOS uses up the
-- first click to activate the window, so this clicks again once it's in front.
-- Only clicks on the content area are repeated, since the toolbar's buttons
-- already take the first click. Each app maps to its content's AX role.
-- Hammerspoon needs Accessibility access, in System Settings > Privacy & Security
local apps = {
    ["com.mitchellh.ghostty"] = "AXTextArea", -- the terminal, e.g. a tmux pane
    ["com.apple.Safari"] = "AXWebArea", -- the page, e.g. a YouTube video
}

-- Whether element is, or is inside, an element with role, in the same window
local function inRole(element, role)
    while element do
        local r = element:attributeValue("AXRole")
        if r == role then
            return true
        end
        if r == "AXWindow" then
            return false
        end
        element = element:attributeValue("AXParent")
    end
    return false
end

-- Global, or garbage collection stops the tap
ClickThrough = hs.eventtap.new({ hs.eventtap.event.types.leftMouseDown }, function(event)
    local point = event:location()
    local element = hs.axuielement.systemElementAtPosition(point)
    local app = element and hs.application.applicationForPID(element:pid())
    local role = app and apps[app:bundleID()]
    if role and not app:isFrontmost() and inRole(element, role) then
        hs.timer.doAfter(0.05, function()
            hs.eventtap.leftClick(point)
        end)
    end
    return false
end)
ClickThrough:start()
