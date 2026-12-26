--@ Pictures of the characters for the score bar. The game keeps about thirty of them, so only small matches have them

local Here, Screen = BattleHere, BattleScreen

local bar <const> = Screen.features.bar
local PHASE <const> = Here.PHASE
--@ People on one side the bar has pictures for
local MOST <const> = 8

if not bar or not bar.faces then
    return
end

--@ { [place] = handle }
local shots, busy = {}, false

local function clear()
    for _, handle in pairs(shots) do
        UnregisterPedheadshot(handle)
    end
    shots = {}
end

local function shoot(person)
    local player = person.place == Here.match().place and PlayerId() or GetPlayerFromServerId(person.id or -1)
    local ped = player ~= -1 and GetPlayerPed(player) or 0
    if ped == 0 or IsEntityDead(ped) then
        return
    end
    local handle = RegisterPedheadshotTransparent(ped)
    local limit = GetGameTimer() + 3000
    while not IsPedheadshotReady(handle) and GetGameTimer() < limit do
        Wait(50)
    end
    if not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle) then
        UnregisterPedheadshot(handle)
        return
    end
    return handle
end

--@ Everybody without a picture. Whoever is not here yet gets one in the next base
local function take()
    if busy or Here.match().size > MOST then
        return
    end
    busy = true
    CreateThread(function()
        --@ After everybody was brought to the arena
        Wait(2500)
        local match = Here.match()
        for _, person in pairs(match and match.people or {}) do
            if Here.match() ~= match then
                break
            end
            if not shots[person.place] and not person.gone then
                local handle = shoot(person)
                if handle and Here.match() == match then
                    shots[person.place] = handle
                    Screen.send("face", { place = person.place, url = ("https://nui-img/%s/%s"):format(GetPedheadshotTxdString(handle), GetPedheadshotTxdString(handle)) })
                elseif handle then
                    UnregisterPedheadshot(handle)
                end
            end
        end
        busy = false
    end)
end

Here.listen(function(what, match)
    if what == "phase" and (match.phase == PHASE.base or match.phase == PHASE.intro) then
        take()
    elseif what == "leave" then
        clear()
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        clear()
    end
end)
