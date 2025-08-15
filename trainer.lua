-- HotKey Trainer Module - Real-time version with full key tracking
local M = {}
local COMM_FILE = os.getenv("HOME") .. "/hotkey-trainer/captured_keys.txt"
local trainer_active = false
local file_handle = nil

-- Track previous modifier states to detect changes
local prev_flags = {
    cmd = false,
    shift = false,
    alt = false,
    ctrl = false,
    capslock = false,
    fn = false
}

-- Toggle trainer mode with Cmd+Shift+-
hs.hotkey.bind({"cmd", "shift"}, "-", function()
    trainer_active = not trainer_active
    
    if trainer_active then
        -- Create directory if it doesn't exist
        os.execute("mkdir -p ~/hotkey-trainer")
        
        -- Clear the file for a fresh start
        file_handle = io.open(COMM_FILE, "w")
        file_handle:write("")
        file_handle:close()
        
        -- Open for appending with no buffering
        file_handle = io.open(COMM_FILE, "a")
        file_handle:setvbuf("no")  -- No buffering - instant writes
        
        hs.alert.show("🔴 Trainer ON - Keys blocked")
    else
        if file_handle then
            file_handle:close()
            file_handle = nil
        end
        
        -- Delete the capture file when trainer stops
        os.remove(COMM_FILE)
        
        hs.alert.show("🟢 Trainer OFF - Keys normal")
    end
end)

-- Helper function to get key name from keyCode
local function getKeyName(keyCode, char)
    -- Map special keys by keyCode
    local keyMap = {
        [48] = "tab",
        [49] = "space",
        [36] = "return",
        [51] = "delete",
        [53] = "escape",
        [123] = "left",
        [124] = "right",
        [125] = "down",
        [126] = "up",
        [115] = "home",
        [119] = "end",
        [116] = "pageup",
        [121] = "pagedown",
        [117] = "forwarddelete",
        [122] = "f1",
        [120] = "f2",
        [99] = "f3",
        [118] = "f4",
        [96] = "f5",
        [97] = "f6",
        [98] = "f7",
        [100] = "f8",
        [101] = "f9",
        [109] = "f10",
        [103] = "f11",
        [111] = "f12",
        [179] = "globe",  -- Globe/fn key on newer Macs
        -- Letter keys
        [0] = "a",
        [11] = "b",
        [8] = "c",
        [2] = "d",
        [14] = "e",
        [3] = "f",
        [5] = "g",
        [4] = "h",
        [34] = "i",
        [38] = "j",
        [40] = "k",
        [37] = "l",
        [46] = "m",
        [45] = "n",
        [31] = "o",
        [35] = "p",
        [12] = "q",
        [15] = "r",
        [1] = "s",
        [17] = "t",
        [32] = "u",
        [9] = "v",
        [13] = "w",
        [7] = "x",
        [16] = "y",
        [6] = "z"
    }
    
    -- First check if it's a special key
    if keyMap[keyCode] then
        return keyMap[keyCode]
    end
    
    -- If we have a character, use it
    if char and char ~= "" then
        return char
    end
    
    -- Try to use Hammerspoon's built-in keycode map as fallback
    local name = hs.keycodes.map[keyCode]
    if name then
        return string.lower(name)
    end
    
    -- If still no match, return the keyCode for debugging
    return "key" .. keyCode
end

-- Capture regular key presses AND system keys
local keyDownTap = hs.eventtap.new({
    hs.eventtap.event.types.keyDown,
    hs.eventtap.event.types.systemDefined,
    hs.eventtap.event.types.NSSystemDefined
}, function(e)
    if not trainer_active then 
        return false 
    end
    
    local flags = e:getFlags()
    local keyCode = e:getKeyCode()
    
    -- Let the toggle combo through
    if flags.cmd and flags.shift and keyCode == 27 then
        return false
    end
    
    local char = e:getCharacters() or ""
    local keyName = getKeyName(keyCode, char)
    
    -- Skip pure modifier key presses (they're handled by flagsChanged)
    -- Also skip mouse events and the globe key (handled elsewhere)
    if keyName == "key63" or  -- fn key
       keyName == "key55" or keyName == "key54" or  -- cmd (left and right)
       keyName == "key56" or keyName == "key60" or  -- shift
       keyName == "key57" or  -- capslock
       keyName == "key58" or keyName == "key61" or  -- alt
       keyName == "key59" or keyName == "key62" or  -- ctrl
       keyName == "globe" or  -- globe/fn key
       keyCode == 179 or  -- globe key by code
       (keyCode == 0 and char == "") then  -- phantom 'a' from mouse events
        return true
    end
    
    -- Skip mouse events (they shouldn't generate key events anyway)
    if not keyName or keyName == "" then
        return true
    end
    
    -- Build combo for keys with modifiers
    local output = ""
    if flags.cmd then output = output .. "cmd+" end
    if flags.shift then output = output .. "shift+" end
    if flags.alt then output = output .. "alt+" end
    if flags.ctrl then output = output .. "ctrl+" end
    if flags.fn then output = output .. "fn+" end
    output = output .. keyName .. "\n"
    
    -- Write immediately with open file handle
    if file_handle then
        file_handle:write(output)
        file_handle:flush()  -- Force immediate write
    end
    
    return true  -- Block other keys when training
end)

-- Capture modifier key presses (shift, capslock, etc when pressed alone)
local flagsChangedTap = hs.eventtap.new({hs.eventtap.event.types.flagsChanged}, function(e)
    if not trainer_active then 
        return false 
    end
    
    local flags = e:getFlags()
    local keyCode = e:getKeyCode()
    
    -- Let the toggle combo through
    if flags.cmd and flags.shift and keyCode == 27 then
        return false
    end
    
    local output = nil
    
    -- Check for shift key press/release (left shift = 56, right shift = 60)
    if keyCode == 56 or keyCode == 60 then
        if flags.shift and not prev_flags.shift then
            output = "shift\n"
        end
        prev_flags.shift = flags.shift
    end
    
    -- Check for capslock key press (keyCode 57)
    if keyCode == 57 then
        -- Capslock toggles, so we check if state changed
        if flags.capslock ~= prev_flags.capslock then
            output = "capslock\n"
        end
        prev_flags.capslock = flags.capslock
    end
    
    -- Check for other modifier keys when pressed alone
    if keyCode == 55 or keyCode == 54 then  -- Command keys (left = 55, right = 54)
        if flags.cmd and not prev_flags.cmd then
            output = "cmd\n"
        end
        prev_flags.cmd = flags.cmd
    end
    
    -- Special handling for right command on some keyboards (might be alt-gr)
    if keyCode == 61 and flags.cmd and not flags.alt then
        if not prev_flags.cmd then
            output = "cmd\n"
        end
        prev_flags.cmd = flags.cmd
    end
    
    if keyCode == 58 or keyCode == 61 then  -- Alt/Option keys
        if flags.alt and not prev_flags.alt then
            output = "alt\n"
        end
        prev_flags.alt = flags.alt
    end
    
    if keyCode == 59 or keyCode == 62 then  -- Control keys
        if flags.ctrl and not prev_flags.ctrl then
            output = "ctrl\n"
        end
        prev_flags.ctrl = flags.ctrl
    end
    
    -- Check for Function key (fn) - keyCode 63
    if keyCode == 63 then
        if flags.fn and not prev_flags.fn then
            output = "fn\n"
        end
        prev_flags.fn = flags.fn
    end
    
    -- Write to file if we detected a modifier press
    if output and file_handle then
        file_handle:write(output)
        file_handle:flush()
    end
    
    return true  -- Block modifier keys when training
end)

-- Start both event taps
keyDownTap:start()
flagsChangedTap:start()

hs.alert.show("HotKey Trainer Module Loaded (with Arrow key support)")
return M