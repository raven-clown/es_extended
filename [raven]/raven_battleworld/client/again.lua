BattleAgain = {}

--@ The best moment of a match, played again with copies of the people. The server sends where everybody was, the page shows the bar around it

local Again, Here, Screen, Copies, Play = BattleAgain, BattleHere, BattleScreen, BattleCopies, BattlePlay

local settings <const> = Screen.settings.memory.play
--@ ms the way of everybody can take to arrive
local PATIENCE <const> = 1200
--@ ms before and after a kill in which they swing, and before somebody is up in which they help
local SWING <const>, AFTER <const>, HELP <const> = 350, 450, 2000
--@ Meters a second from which somebody walks and runs
local WALK <const>, RUN <const> = 0.5, 3.6

--@ ms around a deed in which it says better who lies on the ground than the steps, which are a little apart
local CLOSE <const> = 400

local cam, actors, loaded, focus = nil, {}, {}, false

RegisterNetEvent("raven_battleworld:play", function(play)
    local match = settings and Here.match()
    if match then
        match.play = play
        Screen.send("play", { who = play.who, round = play.round, span = play.span, length = play.length, deeds = play.deeds, clutch = play.clutch })
    end
end)

function Again.stop()
    if cam then
        RenderScriptCams(false, false, 0, true, false)
        DestroyCam(cam, false)
        cam = nil
    end
    if focus then
        ClearFocus()
        focus = false
    end
    for _, dict in ipairs(loaded) do
        RemoveAnimDict(dict)
    end
    loaded = {}
    for _, actor in ipairs(actors) do
        DeleteEntity(actor.ped)
    end
    actors = {}
end

local function clips()
    local raw, out = type(Config.Play) == "table" and Config.Play.anims or nil, {}
    for _, name in ipairs({ "idle", "walk", "run", "swing", "aim", "help", "down" }) do
        local clip = type(raw) == "table" and raw[name] or nil
        if Copies.load(clip) then
            out[name], loaded[#loaded + 1] = clip, clip.dict
        end
    end
    return out
end

--@ Whether somebody lies on the ground at a time
---@param down boolean what the steps say
local function isDown(play, place, ms, down)
    for _, deed in ipairs(play.deeds) do
        if deed[3] == place and math.abs(ms - deed[1]) < CLOSE then
            down = (ms >= deed[1]) == (deed[2] == Play.KIND.kill)
        end
    end
    return down
end

--@ What the one it is about does with their hands
local function busy(play, ms)
    for _, deed in ipairs(play.deeds) do
        if deed[2] == Play.KIND.revive then
            if ms >= deed[1] - HELP and ms <= deed[1] then
                return "help"
            end
        elseif ms >= deed[1] - SWING and ms <= deed[1] + AFTER then
            return Screen.settings.weapons.kind(deed[4]) == 2 and "aim" or "swing"
        end
    end
end

local function weaponAt(play, ms)
    local last = nil
    for _, deed in ipairs(play.deeds) do
        if deed[2] == Play.KIND.kill then
            last = deed
            if ms <= deed[1] + AFTER then
                break
            end
        end
    end
    return last and last[4] or nil
end

local function move(play, actor, clip, ms)
    local x, y, z, h, speed, lies = Play.at(play.steps, actor.way, play, ms)
    if actor.hidden and x then
        actor.hidden = false
        SetEntityVisible(actor.ped, true, false)
    end
    local down = isDown(play, actor.place, ms, lies or not x and actor.does == "down")
    if x and not (down and actor.does == "down") then
        actor.x, actor.y, actor.z, actor.h = x, y, z, h
        SetEntityCoordsNoOffset(actor.ped, x, y, z, false, false, false)
        SetEntityHeading(actor.ped, h)
    end
    local does = down and "down" or actor.place == play.who and busy(play, ms) or (speed or 0) >= RUN and "run" or (speed or 0) >= WALK and "walk" or "idle"
    if does ~= actor.does then
        actor.does = does
        if clip[does] then
            Copies.pose(actor.ped, clip[does])
        end
    end
    if actor.place == play.who then
        local weapon = weaponAt(play, ms)
        if weapon ~= actor.weapon then
            actor.weapon = weapon
            Copies.arm(actor.ped, weapon)
        end
    end
end

--@ How much of the way to the camera is free of walls, 0 to 1
local function free(x, y, z, toX, toY, toZ)
    local probe = StartExpensiveSynchronousShapeTestLosProbe(x, y, z, toX, toY, toZ, 1, 0, 4)
    local _, hit, at = GetShapeTestResult(probe)
    if hit ~= 1 and hit ~= true then
        return 1.0
    end
    local long = math.sqrt((toX - x) ^ 2 + (toY - y) ^ 2 + (toZ - z) ^ 2)
    return math.max(0.15, math.sqrt((at.x - x) ^ 2 + (at.y - y) ^ 2 + (at.z - z) ^ 2) / math.max(0.1, long) - 0.08)
end

local function open(fov)
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamFov(cam, fov)
    RenderScriptCams(true, false, 0, true, false)
end

--@ In front of one copy, looking where nothing is in the way
local function stand(play, mine)
    local turn, best = 0, 0
    for h = 0, 270, 90 do
        local way = free(play.x, play.y, play.z + 0.4, play.x - math.sin(math.rad(h)) * 3.2, play.y + math.cos(math.rad(h)) * 3.2, play.z + 0.5)
        if way > best then
            turn, best = h, way
        end
    end
    local ped = Copies.of(mine, play.who, play.x, play.y, play.z, turn + 0.0)
    if not ped then
        return false
    end
    actors[1] = { ped = ped, place = play.who }
    open(40.0)
    SetCamCoord(cam, play.x - math.sin(math.rad(turn)) * 3.2 * best, play.y + math.cos(math.rad(turn)) * 3.2 * best, play.z + 0.5)
    PointCamAtCoord(cam, play.x, play.y, play.z + 0.3)
    CreateThread(function()
        Copies.cheer(ped, 1)
    end)
    return true
end

--@ Behind the back of the one it is about. The camera turns slowly after them and comes closer in front of a wall
local function follow(state, hero, now)
    local part = math.min(1, (now - state.at) / 1000 * 3)
    state.at = now
    state.h = state.h + ((hero.h - state.h + 540) % 360 - 180) * part
    local turn, z = math.rad(state.h), hero.z + 0.6
    local x, y = hero.x + math.sin(turn) * settings.back, hero.y - math.cos(turn) * settings.back
    local way = free(hero.x, hero.y, z, x, y, hero.z + settings.up)
    state.way = way < state.way and way or state.way + (way - state.way) * part
    SetCamCoord(cam, hero.x + (x - hero.x) * state.way, hero.y + (y - hero.y) * state.way, z + (hero.z + settings.up - z) * state.way)
    PointCamAtCoord(cam, hero.x, hero.y, z)
end

--@ Runs until the page shows something else
---@param alive fun(): boolean
function Again.begin(alive)
    local match, limit = Here.match(), GetGameTimer() + PATIENCE
    while alive() and not match.play and GetGameTimer() < limit do
        Wait(50)
    end
    local play = match.play
    if not play or not alive() then
        return
    end
    focus = true
    SetFocusPosAndVel(play.x + 0.0, play.y + 0.0, play.z + 0.0, 0.0, 0.0, 0.0)
    if not play.again then
        if stand(play, match) then
            Screen.send("playing")
        else
            Again.stop()
            Screen.send("skip")
        end
        return
    end
    local clip = clips()
    if not alive() then
        Again.stop()
        return
    end
    local hero = nil
    for _, entry in ipairs(play.people) do
        local x, y, z, h = Play.at(play.steps, entry[2], play, 0)
        local ped = Copies.of(match, entry[1], x or play.x, y or play.y, z or play.z, h or 0.0)
        if ped then
            SetEntityCollision(ped, false, false)
            --@ Not there yet
            SetEntityVisible(ped, x ~= nil, false)
            actors[#actors + 1] = { ped = ped, place = entry[1], way = entry[2], hidden = not x, x = x or play.x, y = y or play.y, z = z or play.z, h = h or 0.0 }
            hero = entry[1] == play.who and actors[#actors] or hero
        end
    end
    --@ They left the server in the meantime
    if not hero then
        Again.stop()
        Screen.send("skip")
        return
    end
    open(50.0)
    local began = GetGameTimer()
    local state = { at = began, h = hero.h, way = 1.0 }
    Screen.send("playing")
    while alive() do
        local now = GetGameTimer()
        for _, actor in ipairs(actors) do
            move(play, actor, clip, math.min(now - began, play.length))
        end
        follow(state, hero, now)
        Wait(0)
    end
end

return Again
