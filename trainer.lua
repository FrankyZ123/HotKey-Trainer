-- HotKey Trainer Module - Real-time version
local M = {}
local COMM_FILE = os.getenv("HOME") .. "/hotkey-trainer/captured_keys.txt"
local trainer_active = false
local file_handle = nil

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

-- Capture keys only when trainer is active
hs.eventtap.new({hs.eventtap.event.types.keyDown}, function(e)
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
    
    -- FIX: Replace whitespace characters with readable names
    if keyCode == 48 then
        char = "tab"
    elseif keyCode == 49 then
        char = "space"
    elseif keyCode == 36 then
        char = "return"
    end
    
    -- Build combo
    local output = ""
    if flags.cmd then output = output .. "cmd+" end
    if flags.shift then output = output .. "shift+" end
    if flags.alt then output = output .. "alt+" end
    if flags.ctrl then output = output .. "ctrl+" end
    output = output .. char .. "\n"
    
    -- Write immediately with open file handle
    if file_handle then
        file_handle:write(output)
        file_handle:flush()  -- Force immediate write
    end
    
    return true  -- Block other keys when training
end):start()

hs.alert.show("HotKey Trainer Module Loaded")
return M