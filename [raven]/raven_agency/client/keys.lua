AgencyKeys = {}

--@ The keys are commands, so every player can put them on other keys in the settings of the game

local Keys = AgencyKeys

--@ { [name] = { command, usual } }
local known = {}

---@param name string
---@param text string what the settings of the game call it
---@param usual string the key it has until the player changes it
function Keys.add(name, text, usual, run)
    local command = "raven_agency_" .. name
    known[name] = { command = command, usual = usual }
    RegisterCommand("+" .. command, function()
        if not IsPauseMenuActive() then
            run()
        end
    end, false)
    RegisterCommand("-" .. command, function()
    end, false)
    RegisterKeyMapping("+" .. command, text, "keyboard", usual)
end

--@ What is written on the key the player really uses
---@return string
function Keys.label(name)
    local key = known[name]
    if not key then
        return ""
    end
    local text = GetControlInstructionalButton(0, joaat("+" .. key.command) | 0x80000000, true)
    return type(text) == "string" and text:match("^t_(.+)$") or key.usual
end

return Keys
