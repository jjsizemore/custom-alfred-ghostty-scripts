-- Set this property to true to always open in a new window
property open_in_new_window : false

-- Set this property to false to reuse current tab
property open_in_new_tab : true

-- Set this property to true if Ghostty is configured to launch without opening a new window
property ghostty_opens_quietly : false

-- Handlers
on new_window()
    tell application "Ghostty" to new window
end new_window

on new_tab()
    tell application "Ghostty"
        -- Ensure a window exists to attach the tab to
        if (count of windows) > 0 then
            new tab in front window
        else
            new window
        end if
    end tell
end new_tab

on call_forward()
    tell application "Ghostty" to activate
end call_forward

on is_running()
    application "Ghostty" is running
end is_running

on has_windows()
    if not is_running() then return false
    
    tell application "Ghostty"
        if (count of windows) is 0 then return false
    end tell
    
    return true
end has_windows

on send_text(custom_text)
    tell application "Ghostty"
        -- Ghostty requires targeting the specific terminal object
        set activeTerm to focused terminal of selected tab of front window
        input text (custom_text & return) to activeTerm
    end tell
end send_text

-- Main
on alfred_script(query)
    if has_windows() then
        if open_in_new_window then
            new_window()
        else if open_in_new_tab then
            new_tab()
        else
            -- Reuse current tab
        end if
    else
        -- Prevent duplicate windows if launched from a closed state
        if is_running() or ghostty_opens_quietly then
            new_window()
        else
            call_forward()
        end if
    end if

    -- Wait for the window/terminal to be ready before sending text
    repeat 500 times
        if has_windows() then
            send_text(query)
            call_forward()
            exit repeat
        end if
        
        delay 0.01
    end repeat
end alfred_script