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
    local front = hs.application.frontmostApplication()
    local frontPID = front and front:pid()
    -- Looking up the element can be slow, so do it after letting the click go
    hs.timer.doAfter(0, function()
        local element = hs.axuielement.systemElementAtPosition(point)
        local pid = element and element:pid()
        local app = pid and pid ~= frontPID and hs.application.applicationForPID(pid)
        local role = app and apps[app:bundleID()]
        if not (role and inRole(element, role)) then
            return
        end
        -- Click as soon as the app is in front, or give up after half a second
        local tries = 0
        local timer
        timer = hs.timer.doEvery(0.005, function()
            tries = tries + 1
            if app:isFrontmost() then
                timer:stop()
                -- Not hs.eventtap.leftClick, which holds the button for 200 ms
                local types = hs.eventtap.event.types
                hs.eventtap.event.newMouseEvent(types.leftMouseDown, point):post()
                hs.eventtap.event.newMouseEvent(types.leftMouseUp, point):post()
            elseif tries >= 100 then
                timer:stop()
            end
        end)
    end)
    return false
end)
ClickThrough:start()
