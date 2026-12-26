BattleScene = {}

--@ What the game does behind the big screens: sounds, the slow moment at the end of a round, and the line of the winners. The page says
--@ which screen is up

local Scene, Here, Screen = BattleScene, BattleHere, BattleScreen

local features <const>, settings <const> = Screen.features, Screen.settings
local PHASE <const> = Here.PHASE
--@ ms into the winner until both badges meet, the page has the same one
local CLASH <const> = 520
--@ Stays usable: pause menu and talking
local OPEN <const> = { 199, 200, 249 }
local JUMP <const> = 22
--@ Where people of the line stand, in meters to the right and behind the best one
local SPOTS <const> = { { 0, 0 }, { -1.05, 0.55 }, { 1.05, 0.55 }, { -2.05, 1.0 }, { 2.05, 1.0 }, { -3.0, 1.4 }, { 3.0, 1.4 }, { -3.9, 1.8 }, { 3.9, 1.8 } }

--@ The big screen that is up
local stage = nil
local cam, peds = nil, {}

---@param name string from Config.Sounds
function Scene.sound(name)
    local sound = features.sounds and type(Config.Sounds) == "table" and Config.Sounds[name]
    if type(sound) == "table" then
        PlaySoundFrontend(-1, sound[1], sound[2], true)
    end
end

local function clear()
    if cam then
        RenderScriptCams(false, false, 0, true, false)
        DestroyCam(cam, false)
        cam = nil
    end
    for _, ped in ipairs(peds) do
        DeleteEntity(ped)
    end
    peds = {}
end

local function pose(ped, index)
    local list = type((Config.Victory or {}).anims) == "table" and Config.Victory.anims or {}
    local clip = #list > 0 and list[(index - 1) % #list + 1] or nil
    if not clip then
        return
    end
    RequestAnimDict(clip.dict)
    local limit = GetGameTimer() + 1500
    while not HasAnimDictLoaded(clip.dict) and GetGameTimer() < limit do
        Wait(20)
    end
    if DoesEntityExist(ped) then
        TaskPlayAnim(ped, clip.dict, clip.clip, 4.0, -4.0, -1, 1, 0.0, false, false, false)
    end
    RemoveAnimDict(clip.dict)
end

--@ Copies of the people the page names, best one first, in front of a camera
---@param places integer[]
local function lineUp(places)
    clear()
    local match = Here.match()
    if not match or not match.final then
        return
    end
    local arena, mine = Here.arena(), stage
    local at = arena.victory or arena.bases[match.final.winner == 2 and 2 or 1]
    local turn = math.rad(at.h)
    local fx, fy = -math.sin(turn), math.cos(turn)
    local far = 3.4 + math.max(0, #places - 3) * 0.35
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, at.x + fx * far, at.y + fy * far, at.z + 0.45)
    PointCamAtCoord(cam, at.x, at.y, at.z + 0.42)
    SetCamFov(cam, 46.0)
    RenderScriptCams(true, false, 0, true, false)
    local spots = {}
    for i, place in ipairs(places) do
        local person, spot = match.people[place], SPOTS[i]
        if not person or not spot then
            break
        end
        --@ Seen from the camera the right side is the left one of the people
        local x, y = at.x - fy * spot[1] - fx * spot[2], at.y + fx * spot[1] - fy * spot[2]
        spots[#spots + 1] = { place = place, x = x, y = y }
        local player = place == match.place and PlayerId() or GetPlayerFromServerId(person.id or -1)
        local source = player ~= -1 and GetPlayerPed(player) or 0
        if source ~= 0 then
            local ped = ClonePed(source, false, false, true)
            peds[#peds + 1] = ped
            SetEntityCoordsNoOffset(ped, x, y, at.z, false, false, false)
            SetEntityHeading(ped, at.h)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            ClearPedBloodDamage(ped)
            CreateThread(function()
                pose(ped, i)
            end)
        end
    end
    --@ The camera has to be there before the screen knows where they are
    Wait(60)
    if stage ~= mine then
        return
    end
    local out = {}
    for i, spot in ipairs(spots) do
        local seen, x = GetScreenCoordFromWorldCoord(spot.x, spot.y, at.z)
        out[i] = { place = spot.place, x = seen and x or false }
    end
    Screen.send("line", out)
end

--@ Everything that runs every frame, only while a big screen is up
local function run(mine)
    CreateThread(function()
        while stage == mine do
            HideHudAndRadarThisFrame()
            if mine.last then
                DisableAllControlActions(0)
                for _, control in ipairs(OPEN) do
                    EnableControlAction(0, control, true)
                end
                if IsDisabledControlJustPressed(0, JUMP) then
                    Screen.send("skip")
                end
            end
            if mine.name == "victory" then
                for _, player in ipairs(GetActivePlayers()) do
                    SetEntityLocallyInvisible(GetPlayerPed(player))
                end
            end
            Wait(0)
        end
    end)
end

local function to(name, places)
    local before = stage
    stage = nil
    clear()
    if name then
        stage = { name = name, last = name == "winner" or name == "victory" or name == "summary" }
        run(stage)
        if name == "winner" then
            SetTimeout(CLASH, function()
                if stage and stage.name == "winner" then
                    Scene.sound("clash")
                end
            end)
        elseif name == "victory" and type(places) == "table" then
            CreateThread(function()
                lineUp(places)
            end)
        end
    end
    if (before ~= nil) ~= (stage ~= nil) then
        RavenHooks.run("BigScreen", stage ~= nil)
    end
end

RegisterNUICallback("stage", function(data, done)
    done({ ok = true })
    to(Here.match() and type(data.name) == "string" and data.name or nil, data.places)
end)

local function count(match, phase)
    CreateThread(function()
        local last = nil
        while Here.match() == match and match.phase == phase do
            local left = math.ceil(Here.left())
            if left ~= last and left >= 1 and left <= 3 then
                last = left
                Scene.sound("count")
            end
            Wait(50)
        end
        if Here.match() == match and match.phase == PHASE.fight and phase == PHASE.intro then
            Scene.sound("go")
        end
    end)
end

local before, slowed = 0, false

Here.listen(function(what, match)
    if what == "leave" then
        before = 0
        to(nil)
    elseif what == "phase" and match.phase ~= before then
        before = match.phase
        if before == PHASE.intro and features.sounds then
            count(match, before)
        elseif before == PHASE.result then
            local won = match.last
            Scene.sound(won == 0 and "over" or won == match.side and "win" or "lose")
            if features.slow then
                slowed = true
                SetTimeScale(0.4)
                SetTimeout(900, function()
                    slowed = false
                    SetTimeScale(1.0)
                end)
            end
        end
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    if slowed or stage then
        SetTimeScale(1.0)
    end
    if stage then
        clear()
    end
end)

return Scene
