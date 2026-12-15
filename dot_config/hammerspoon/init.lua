-- No menu bar icon. Open Hammerspoon again to get its console and preferences
hs.menuIcon(false)

-- Click-through: a click on an unfocused window of these apps, even when
-- another window of the same app has focus, both focuses it and lands where you
-- clicked, as on Windows. macOS uses up the first press to focus the window, so
-- this presses again once it has focus, and releases only if you've already let
-- go, so that a drag, e.g. on a slider or across text, carries on. Only presses
-- on the content area are repeated, since the toolbar's buttons already take the
-- first click. Each app maps to its content's AX role.
-- Hammerspoon needs Accessibility access, in System Settings > Privacy & Security
local apps = {
    ["com.mitchellh.ghostty"] = "AXTextArea", -- the terminal, e.g. a tmux pane
    ["com.apple.Safari"] = "AXWebArea", -- the page, e.g. a YouTube video
    ["com.google.Chrome"] = "AXWebArea",
}

-- The window that element is in, if it is, or is inside, an element with role
local function windowOfRole(element, role)
    local found = false
    while element do
        local r = element:attributeValue("AXRole")
        if r == "AXWindow" then
            return found and element or nil
        end
        found = found or r == role
        element = element:attributeValue("AXParent")
    end
end

-- Global, or garbage collection stops the tap
ClickThrough = hs.eventtap.new({ hs.eventtap.event.types.leftMouseDown }, function(event)
    local point = event:location()
    local front = hs.application.frontmostApplication()
    local frontPID = front and front:pid()
    -- Looked up before letting the click go, since the click changes it. The
    -- timeout keeps an app that hangs from holding up the click
    local frontElement = front and hs.axuielement.applicationElement(front)
    local focused = frontElement and frontElement:setTimeout(0.1):attributeValue("AXFocusedWindow")
    -- Looking up the element can be slow, so do it after letting the click go
    hs.timer.doAfter(0, function()
        local element = hs.axuielement.systemElementAtPosition(point)
        local pid = element and element:pid()
        local app = pid and hs.application.applicationForPID(pid)
        local role = app and apps[app:bundleID()]
        local window = role and windowOfRole(element, role)
        -- If the lookup failed, the window may have had focus: don't click twice
        if not window or (pid == frontPID and (not focused or window == focused)) then
            return
        end
        local appElement = hs.axuielement.applicationElement(app)
        -- Click as soon as the window has focus, or give up after half a second
        local tries = 0
        local timer
        timer = hs.timer.doEvery(0.005, function()
            tries = tries + 1
            if app:isFrontmost() and appElement:attributeValue("AXFocusedWindow") == window then
                timer:stop()
                -- Not hs.eventtap.leftClick, which holds the button for 200 ms
                local types = hs.eventtap.event.types
                hs.eventtap.event.newMouseEvent(types.leftMouseDown, point):post()
                -- Checked after pressing, so that letting go in between can't
                -- leave the button down in the app
                if not hs.mouse.getButtons().left then
                    hs.eventtap.event.newMouseEvent(types.leftMouseUp, point):post()
                end
            elseif tries >= 100 then
                timer:stop()
            end
        end)
    end)
    return false
end)
ClickThrough:start()
