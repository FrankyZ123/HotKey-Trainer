-- HotKey Trainer Module - Improved version with better performance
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
    fn = false
}

-- Key mapping for better readability
local KEY_MAP = {
    -- Special keys
    [48] = "tab", [49] = "space", [36] = "return", [51] = "delete",
    [53] = "escape", [123] = "left", [124] = "right", [125] = "down",
    [126] = "up", [115] = "home", [119] = "end", [116] = "pageup",
    [121] = "pagedown", [117] = "forwarddelete",
    -- Function keys
    [122] = "f1", [120] = "f2", [99] = "f3", [118] = "f4",
    [96] = "f5", [97] = "f6", [98] = "f7", [100] = "f8",
    [101] = "f9", [109] = "f10", [103] = "f11", [111] = "f12",
    -- Letters (QWERTY layout)
    [0] = "a", [11] = "b", [8] = "c", [2] = "d", [14] = "e",
    [3] = "f", [5] = "g", [4] = "h", [34] = "i", [38] = "j",
    [40] = "k", [37] = "l", [46] = "m", [45] = "n", [31] = "o",
    [35] = "p", [12] = "q", [15] = "r", [1] = "s", [17] = "t",
    [32] = "u", [9] = "v", [13] = "w", [7] = "x", [16] = "y", [6] = "z",
    -- Numbers
    [18] = "1", [19] = "2", [20] = "3", [21] = "4", [23] = "5",
    [22] = "6", [26] = "7", [28] = "8", [25] = "9", [29] = "0",
    -- Punctuation
    [27] = "-", [24] = "=", [33] = "[", [30] = "]", [42] = "\\",
    [41] = ";", [39] = "'", [43] = ",", [47] = ".", [44] = "/"
}

-- Modifier key codes
local MODIFIER_KEYS = {
    [63] = true,  -- fn
    [55] = true, [54] = true,  -- cmd (left and right)
    [56] = true, [60] = true,  -- shift
    [57] = true,  -- capslock
    [58] = true, [61] = true,  -- alt
    [59] = true, [62] = true   -- ctrl
}

-- Toggle trainer mode with Cmd+Shift+-
hs.hotkey.bind({"cmd", "shift"}, "-", function()
    trainer_active = not trainer_active
    
    if trainer_active then
        -- Create directory if it doesn't exist
        os.execute("mkdir -p ~/hotkey-trainer")
        
        -- Open for writing with no buffering
        file_handle = io.open(COMM_FILE, "w")
        if file_handle then
            file_handle:setvbuf("no")  -- No buffering - instant writes
        end
        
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
    -- First check our mapping
    if KEY_MAP[keyCode] then
        return KEY_MAP[keyCode]
    end
    
    -- If we have a character, use it
    if char and char ~= "" then
        return char:lower()
    end
    
    -- Fallback to keycode
    return "key" .. keyCode
end

-- Build modifier string for output
local function buildModifierString(flags)
    local parts = {}
    if flags.cmd then table.insert(parts, "cmd") end
    if flags.shift then table.insert(parts, "shift") end
    if flags.alt then table.insert(parts, "alt") end
    if flags.ctrl then table.insert(parts, "ctrl") end
    if flags.fn then table.insert(parts, "fn") end
    return table.concat(parts, "+")
end

-- Main key capture
local keyDownTap = hs.eventtap.new({
    hs.eventtap.event.types.keyDown,
    hs.eventtap.event.types.keyUp,
    hs.eventtap.event.types.systemDefined
}, function(e)
    local keyCode = e:getKeyCode()
    
    -- Always allow toggle combo through (- key is keyCode 27)
    if e:getFlags().cmd and e:getFlags().shift and keyCode == 27 then
        return false
    end
    
    -- Pass through if trainer is off
    if not trainer_active then 
        return false
    end
    
    -- Only process keyDown events for logging
    if e:getType() ~= hs.eventtap.event.types.keyDown then
        return true  -- Block keyUp but don't log
    end
    
    -- Skip pure modifier keys (handled by flagsChanged)
    if MODIFIER_KEYS[keyCode] then
        return true
    end
    
    -- Build and write output
    if file_handle then
        local flags = e:getFlags()
        local keyName = getKeyName(keyCode, e:getCharacters())
        local modifiers = buildModifierString(flags)
        
        local output = modifiers ~= "" and (modifiers .. "+" .. keyName) or keyName
        file_handle:write(output .. "\n")
        file_handle:flush()
    end
    
    return true  -- Block the key
end)

-- Capture modifier key presses when pressed alone
local flagsChangedTap = hs.eventtap.new({hs.eventtap.event.types.flagsChanged}, function(e)
    local keyCode = e:getKeyCode()
    local flags = e:getFlags()
    
    -- Allow toggle combo through
    if flags.cmd and flags.shift and keyCode == 27 then
        return false
    end
    
    if not trainer_active then 
        return false
    end
    
    if not file_handle then
        return true
    end
    
    local output = nil
    
    -- Check each modifier key for state change
    if keyCode == 56 or keyCode == 60 then  -- Shift
        if flags.shift ~= prev_flags.shift then
            output = flags.shift and "shift\n" or nil
            prev_flags.shift = flags.shift
        end
    elseif keyCode == 57 then  -- Capslock
        if flags.capslock ~= prev_flags.capslock then
            output = "capslock\n"
            prev_flags.capslock = flags.capslock
        end
    elseif keyCode == 55 or keyCode == 54 then  -- Command
        if flags.cmd ~= prev_flags.cmd then
            output = flags.cmd and "cmd\n" or nil
            prev_flags.cmd = flags.cmd
        end
    elseif keyCode == 58 or keyCode == 61 then  -- Alt
        if flags.alt ~= prev_flags.alt then
            output = flags.alt and "alt\n" or nil
            prev_flags.alt = flags.alt
        end
    elseif keyCode == 59 or keyCode == 62 then  -- Control
        if flags.ctrl ~= prev_flags.ctrl then
            output = flags.ctrl and "ctrl\n" or nil
            prev_flags.ctrl = flags.ctrl
        end
    elseif keyCode == 63 then  -- Function
        if flags.fn ~= prev_flags.fn then
            output = flags.fn and "fn\n" or nil
            prev_flags.fn = flags.fn
        end
    end
    
    -- Write if we detected a press (not release)
    if output then
        file_handle:write(output)
        file_handle:flush()
    end
    
    return true  -- Block modifier keys when training
end)

-- Start event taps
keyDownTap:start()
flagsChangedTap:start()

-- Cleanup function
local function cleanup()
    if file_handle then
        file_handle:close()
        file_handle = nil
    end
    if keyDownTap then keyDownTap:stop() end
    if flagsChangedTap then flagsChangedTap:stop() end
end

-- Set up cleanup on reload
if _G.hotkeyTrainerCleanup then
    _G.hotkeyTrainerCleanup()
end
_G.hotkeyTrainerCleanup = cleanup

hs.alert.show("HotKey Trainer Ready (⌘⇧- to toggle)")
return M