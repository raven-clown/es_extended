--@ What the hands do: the weapon that is held, and getting a member of the own side up

local Here, Screen, Keys, Window = BattleHere, BattleScreen, BattleKeys, BattleWindow

local features <const>, settings <const> = Screen.features, Screen.settings
local PHASE <const> = Here.PHASE
local UNARMED <const> = joaat("WEAPON_UNARMED")
--@ ms between two looks at the hand, and between two messages about it
local LOOK <const>, CALM <const> = 100, 250

local watching = false

--@ The server gets every weapon that is raised, so it knows whose was first
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        local told, sent = nil, 0
        while true do
            local match = Here.match()
            if not match or match.phase ~= PHASE.intro and match.phase ~= PHASE.fight or not Here.standing() then
                break
            end
            local hash = GetSelectedPedWeapon(PlayerPedId())
            if hash ~= told and GetGameTimer() - sent >= CALM and (told or hash ~= UNARMED) then
                told, sent = hash, GetGameTimer()
                TriggerServerEvent("raven_battleworld:hand", hash)
            end
            Wait(LOOK)
        end
        watching = false
    end)
end

RegisterNetEvent("raven_battleworld:hand", function(code, reason, tell)
    local match, ped = Here.match(), PlayerPedId()
    if not match then
        return
    end
    if settings.weapons.code(GetSelectedPedWeapon(ped)) == code then
        SetCurrentPedWeapon(ped, UNARMED, true)
    end
    if tell then
        local weapon = settings.weapons.list[code]
        Screen.send("hand", { code = code, reason = reason, limit = match.limits and match.limits[code] or 0, label = weapon and Config.FrameworkWeaponLabel(weapon.name) or Config.Locale.ui.weapon_other })
    end
end)

--@ Before weapons of a kit come or go
RegisterNetEvent("raven_battleworld:empty", function()
    SetCurrentPedWeapon(PlayerPedId(), UNARMED, true)
end)

--@ Who lies next to the player, and who is being got up
local target, saving, looking, pressed = nil, nil, false, false

local function lying()
    local match = Here.match()
    local at, best, far = GetEntityCoords(PlayerPedId()), nil, settings.revive.distance
    for _, person in pairs(match.people) do
        if person.out and not person.gone and person.side == match.side and person.place ~= match.place then
            local player = GetPlayerFromServerId(person.id or -1)
            local ped = player ~= -1 and GetPlayerPed(player) or 0
            if ped ~= 0 then
                local away = #(at - GetEntityCoords(ped))
                if away <= far then
                    best, far = person, away
                end
            end
        end
    end
    return best
end

local function friendDown()
    local match = Here.match()
    for _, person in pairs(match.people) do
        if person.out and not person.gone and person.side == match.side and person.place ~= match.place then
            return true
        end
    end
    return false
end

local function show(person)
    if person ~= target then
        target = person
        Screen.send("lying", person and { place = person.place, key = Keys.label("use") } or false)
    end
end

--@ Only while somebody of the own side lies somewhere
local function search()
    if looking or not features.revive then
        return
    end
    looking = true
    CreateThread(function()
        while Here.fighting() and Here.standing() and Here.match().revives > 0 and friendDown() do
            show(not saving and lying() or nil)
            Wait(200)
        end
        show(nil)
        looking = false
    end)
end

local function anim(on)
    local clip = type((Config.Revive or {}).anim) == "table" and Config.Revive.anim or nil
    local ped = PlayerPedId()
    if not clip then
        return
    end
    if not on then
        StopAnimTask(ped, clip.dict, clip.clip, 3.0)
        return
    end
    RequestAnimDict(clip.dict)
    local limit = GetGameTimer() + 2000
    while not HasAnimDictLoaded(clip.dict) and GetGameTimer() < limit do
        Wait(20)
    end
    if saving then
        TaskPlayAnim(ped, clip.dict, clip.clip, 4.0, -4.0, -1, clip.flag or 1, 0.0, false, false, false)
    end
    RemoveAnimDict(clip.dict)
end

if features.revive then
    Keys.on("use", function(down)
        pressed = down
        if down and target and Here.fighting() and Here.standing() then
            Window.ask("revive", target.place)
        elseif not down and saving then
            Window.ask("let")
        end
    end)

    RegisterNetEvent("raven_battleworld:saving", function(place, seconds)
        local was = saving
        saving = place > 0 and place or nil
        Screen.send("saving", saving and { place = place, seconds = seconds } or false)
        if saving or was then
            anim(saving ~= nil)
        end
        --@ The key came up before the server had answered
        if saving and not pressed then
            Window.ask("let")
        end
    end)
end

Here.listen(function(what, match)
    if what == "leave" then
        saving = nil
        return
    end
    if match.phase == PHASE.intro or match.phase == PHASE.fight then
        watch()
    end
    if Here.fighting() then
        search()
    elseif saving then
        saving = nil
        anim(false)
        Screen.send("saving", false)
    end
end)
