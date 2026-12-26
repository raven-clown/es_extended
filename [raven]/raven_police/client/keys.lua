PoliceKeys = {}

--@ The keys are commands, so every player can put them on other keys in the settings of the game

local Keys = PoliceKeys

--@ { [name] = { command, usual } }
local known = {}

---@param name string
---@param text string what the settings of the game call it
---@param command string|nil nothing is registered without one
---@param usual string|nil the key it has until the player changes it
function Keys.add(name, text, command, usual, run)
    if type(command) ~= "string" or command == "" then
        return
    end
    known[name] = { command = command, usual = tostring(usual or "") }
    RegisterCommand(command, function()
        if not IsPauseMenuActive() then
            run()
        end
    end, false)
    RegisterKeyMapping(command, text, "keyboard", known[name].usual)
end

--@ A key that does something as long as it is down
---@param run fun(down: boolean)
function Keys.hold(name, text, usual, run)
    local command = "raven_police_" .. name
    known[name] = { command = "+" .. command, usual = tostring(usual or "") }
    RegisterCommand("+" .. command, function()
        run(true)
    end, false)
    RegisterCommand("-" .. command, function()
        run(false)
    end, false)
    RegisterKeyMapping("+" .. command, text, "keyboard", known[name].usual)
end

local SHORT <const> = { LMENU = "Alt", RMENU = "Alt", LSHIFT = "Shift", RSHIFT = "Shift", LCONTROL = "Ctrl", RCONTROL = "Ctrl" }

--@ What is written on the key the player really uses
---@return string
function Keys.label(name)
    local key = known[name]
    if not key then
        return ""
    end
    local text = GetControlInstructionalButton(0, joaat(key.command) | 0x80000000, true)
    return type(text) == "string" and text:match("^t_(.+)$") or SHORT[key.usual] or key.usual
end

return Keys
