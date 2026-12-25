--@ Somebody wants to carry this player, and the two keys to answer

HoldQuestion = {}

local Question = HoldQuestion
local living <const>, keys <const> = HoldSetup.features.living, HoldSetup.keys

local open = nil

local function hide()
    open = nil
    Config.Hooks.HideQuestion()
end

local function answer(yes)
    local mine = open
    if not mine or IsPauseMenuActive() then
        return
    end
    hide()
    TriggerServerEvent("raven_hold:answer", mine.id, yes)
end

--@ Called by the server, without an id when the question is over
RegisterNetEvent("raven_hold:question", function(id, index, name)
    local pose = HoldSetup.poses.byIndex[index]
    if open then
        hide()
    end
    if not id or not pose or not living then
        return
    end
    local mine = { id = id, till = GetGameTimer() + living.seconds * 1000 }
    open = mine
    Config.Hooks.ShowQuestion({ name = tostring(name), pose = pose.key, seconds = living.seconds, accept = keys.accept.key, refuse = keys.refuse.key })
    local controls = HoldSetup.blocked.asked
    CreateThread(function()
        while open == mine and GetGameTimer() < mine.till do
            for i = 1, #controls do
                DisableControlAction(0, controls[i], true)
            end
            Wait(#controls > 0 and 0 or 100)
        end
        if open == mine then
            hide()
        end
    end)
end)

if living then
    for name, yes in pairs({ accept = true, refuse = false }) do
        local entry = keys[name]
        RegisterCommand(entry.command, function()
            answer(yes)
        end, false)
        RegisterKeyMapping(entry.command, Config.Locale["key_" .. name], "keyboard", entry.key)
    end
end

function Question.over()
    if open then
        hide()
    end
end
