BattleKeys = {}

--@ Every key is a command, so each player can put it on another one in the settings of the game

local Keys, features = BattleKeys, BattleScreen.features

local listeners = {}

local function command(name)
    return "raven_battle_" .. name
end

--@ Several parts can listen to the same key, each one looks whether it is its turn
---@param name string
---@param run fun(down: boolean)
function Keys.on(name, run)
    listeners[name] = listeners[name] or {}
    listeners[name][#listeners[name] + 1] = run
end

local wanted <const> = { "use", "base" }
if features.table then
    wanted[#wanted + 1] = "table"
end
if features.call or features.reports then
    wanted[#wanted + 1] = "join"
end
if features.chat or features.reports then
    wanted[#wanted + 1] = "chat"
end
if features.ready then
    wanted[#wanted + 1] = "ready"
end
if features.locker then
    wanted[#wanted + 1] = "gang"
end

for _, name in ipairs(wanted) do
    for sign, down in pairs({ ["+"] = true, ["-"] = false }) do
        RegisterCommand(sign .. command(name), function()
            if down and IsPauseMenuActive() then
                return
            end
            for _, run in ipairs(listeners[name] or {}) do
                run(down)
            end
        end, false)
    end
    RegisterKeyMapping("+" .. command(name), Config.Locale["key_" .. name], "keyboard", tostring((Config.Keys or {})[name] or ""))
end

--@ What is written on the key the player really uses
---@return string
function Keys.label(name)
    local text = GetControlInstructionalButton(0, joaat("+" .. command(name)) | 0x80000000, true)
    local letter = type(text) == "string" and text:match("^t_(.+)$")
    return letter or tostring((Config.Keys or {})[name] or "")
end

function Keys.labels()
    local out = {}
    for _, name in ipairs(wanted) do
        out[name] = Keys.label(name)
    end
    return out
end

return Keys
