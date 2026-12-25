MedicKeys = {}

--@ The keys of the screen. They are commands, so every player can put them on other keys in the settings of the game, and they work while
--@ every control is off

local Keys = MedicKeys

local ORDER <const> = { "call", "gang", "move", "leave", "respawn", "vote", "back", "next" }
local listener = function() end

---@param run fun(name: string, down: boolean)
function Keys.listen(run)
    listener = run
end

local function command(name)
    return "raven_ambulance_" .. name
end

for _, name in ipairs(ORDER) do
    RegisterCommand("+" .. command(name), function()
        listener(name, true)
    end, false)
    RegisterCommand("-" .. command(name), function()
        listener(name, false)
    end, false)
    RegisterKeyMapping("+" .. command(name), Config.Locale["key_" .. name], "keyboard", tostring((Config.Keys or {})[name] or ""))
end

local cards <const> = type((Config.Dispatch or {}).keys) == "table" and Config.Dispatch.keys or {}

--@ A key of the cards of a medic, see Config.Dispatch.keys
---@param text string what the settings of the game call it
function Keys.add(name, text, run)
    RegisterCommand("+" .. command(name), function()
        if not IsPauseMenuActive() then
            run()
        end
    end, false)
    RegisterCommand("-" .. command(name), function()
    end, false)
    RegisterKeyMapping("+" .. command(name), text, "keyboard", tostring(cards[name] or ""))
end

--@ What is written on the key the player really uses
---@return string
function Keys.label(name)
    local text = GetControlInstructionalButton(0, joaat("+" .. command(name)) | 0x80000000, true)
    local letter = type(text) == "string" and text:match("^t_(.+)$")
    return letter or tostring((Config.Keys or {})[name] or cards[name] or "")
end

return Keys
