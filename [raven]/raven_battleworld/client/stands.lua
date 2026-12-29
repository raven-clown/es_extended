BattleSeat = {}

--@ Watching a match from outside. The own body stays where it is. The server sends what happened a while ago, here copies of the people
--@ do it again, and the camera goes behind one of them

local Seat, Here, Screen, Window, Copies, Lens = BattleSeat, BattleHere, BattleScreen, BattleWindow, BattleCopies, BattleLens
local Tape, Wire, Play = BattleTape, BattleWire, BattlePlay

if not Screen.features.spectate then
    return
end

local settings <const>, weapons <const> = Screen.settings.spectate, Screen.settings.weapons
local PHASE <const>, TAPE <const> = Here.PHASE, Wire.TAPE
--@ ms everything is shown after it arrived, so a slow message does not stop anybody
local SLACK <const> = 400
--@ ms between two looks at the names, and one hit lasts
local LOOK <const>, HIT <const> = 33, 450
--@ Meters a second from which somebody walks and runs
local WALK <const>, RUN <const> = 0.5, 3.6
--@ ms without the mouse until the camera goes behind the back again
local REST <const> = 2500
--@ ms the first people have to be there before the screen is shown
local PATIENCE <const> = 3000
--@ Controls of the game. Stays usable: pause menu and talking. Then look left and right, up and down, the wheel, both buttons, names, leave
local OPEN <const> = { 199, 200, 249 }
local LR <const>, UD <const>, NEARER <const>, FARTHER <const>, NEXT <const>, LAST <const>, NAMES <const>, LEAVE <const> = 1, 2, 241, 242, 24, 25, 74, { 73, 177 }

--@ { middle, delay, ahead = server clock minus ours, queue = rows not shown yet, first, trails, actors, looks = { [place] = look or false }, hands,
--@   follow = place, x, y, z = what the camera looks at, h, pitch, far, way, names, moved, hop = when it goes on to somebody else, health }
local seat = nil
local cam, focus, dark = nil, nil, false

---@return boolean
function Seat.on()
    return seat ~= nil
end

local function drop(place)
    local actor = seat.actors[place]
    if actor then
        seat.actors[place] = nil
        DeleteEntity(actor.ped)
    end
end

--@ Everything of the game is as before
local function clear()
    if not seat then
        return
    end
    for place in pairs(seat.actors) do
        drop(place)
    end
    for _, dict in ipairs(seat.loaded) do
        RemoveAnimDict(dict)
    end
    seat = nil
    if cam then
        RenderScriptCams(false, false, 0, true, false)
        DestroyCam(cam, false)
        cam = nil
    end
    if focus then
        ClearFocus()
        focus = nil
    end
    FreezeEntityPosition(PlayerPedId(), false)
    RavenHooks.run("Spectating", false)
end

local function follow(place)
    if seat.follow ~= place then
        seat.follow, seat.hop = place, nil
        Screen.send("follow", place or 0)
    end
end

--@ Whether the camera can go behind somebody
local function there(place)
    local person, actor = Here.stands().people[place], seat.actors[place]
    return person and not person.gone and not person.out and actor and actor.x and not actor.hidden or false
end

--@ The next one who stands, one side after the other
---@param by integer 1 or -1
local function turn(by)
    local list, at = {}, 0
    for place, person in pairs(Here.stands().people) do
        if there(place) or place == seat.follow then
            list[#list + 1] = { place = place, side = person.side }
        end
    end
    table.sort(list, function(a, b)
        if a.side ~= b.side then
            return a.side < b.side
        end
        return a.place < b.place
    end)
    for i, one in ipairs(list) do
        if one.place == seat.follow then
            at = i
        end
    end
    if #list > 0 then
        local one = list[(at + by - 1) % #list + 1]
        follow(there(one.place) and one.place or nil)
    end
end

--@ A row of the tape that is due
---@param age integer ms
local function show(row, age)
    local code = row[2]
    if code == TAPE.look then
        seat.looks[row[3]] = row[4] or false
        --@ They stood there in the usual clothes
        local actor = seat.actors[row[3]]
        if actor and actor.bare then
            drop(row[3])
        end
    elseif code == TAPE.hit then
        local actor = seat.actors[row[3]]
        if actor and age < HIT then
            actor.busy = GetGameTimer() + HIT
        end
    else
        Here.take(Wire.TAPES[code], age, table.unpack(row, 3, row.n))
        if code == TAPE.kill and settings.on and seat and row[3][2] == seat.follow then
            seat.hop, seat.killer = GetGameTimer() + settings.on, row[3][1]
        end
    end
end

---@param rows table[] as they came
---@param clock integer what time of the match it was on the server
local function hear(rows, clock)
    local ahead = clock - GetGameTimer()
    --@ The fastest message knows best. Both clocks drift a little
    seat.ahead = seat.ahead and math.max(seat.ahead - 2, ahead) or ahead
    for _, row in ipairs(rows) do
        local at = clock - row[1]
        if row[2] == TAPE.way then
            for i = 3, #row do
                local frame = row[i]
                for k = 2, #frame, 5 do
                    local place, h = frame[k], frame[k + 4]
                    seat.trails[place] = seat.trails[place] or Tape.trail()
                    seat.trails[place].add(at + frame[1], seat.middle.x + frame[k + 1] / 100, seat.middle.y + frame[k + 2] / 100, seat.middle.z + frame[k + 3] / 100, h % Play.DOWN + 0.0, h >= Play.DOWN)
                end
            end
        else
            row.at, row.n = at, 7
            seat.queue[#seat.queue + 1] = row
        end
    end
end

local function due(clock)
    local queue, i = seat.queue, 1
    while queue[i] and queue[i].at <= clock do
        show(queue[i], clock - queue[i].at)
        i = i + 1
    end
    if i > 1 then
        seat.queue = table.move(queue, i, #queue, 1, {})
    end
end

local function hide(actor, on)
    if actor.hidden ~= on then
        actor.hidden = on
        SetEntityVisible(actor.ped, not on, false)
    end
end

local function step(place, actor, clock)
    local x, y, z, h, speed, down = seat.trails[place].at(clock)
    hide(actor, x == nil)
    if not x then
        return
    end
    actor.x, actor.y, actor.z, actor.h = x, y, z, h
    if not (down and actor.does == "down") then
        SetEntityCoordsNoOffset(actor.ped, x, y, z, false, false, false)
        SetEntityHeading(actor.ped, h)
    end
    local hand = seat.hands[place] or 0
    local busy = actor.busy and actor.busy > GetGameTimer() and (weapons.kind(hand) == 2 and "aim" or "swing")
    local does = down and "down" or busy or speed >= RUN and "run" or speed >= WALK and "walk" or "idle"
    if does ~= actor.does then
        actor.does = does
        if seat.clips[does] then
            Copies.pose(actor.ped, seat.clips[does])
        end
    end
    if hand ~= actor.hand then
        actor.hand = hand
        Copies.arm(actor.ped, hand)
    end
end

--@ One new copy after the other, each one can take a moment
local function dress(mine)
    CreateThread(function()
        mine.clips = Copies.clips(mine.loaded)
        while seat == mine do
            local match, made = Here.stands(), false
            for place, trail in pairs(mine.trails) do
                local person = match and match.people[place]
                local x, y, z, h = trail.at(mine.clock or 0)
                if person and x and not mine.actors[place] then
                    local look = mine.looks[place]
                    local ped = Config.FrameworkCopy(look or nil, x, y, z, h)
                    if ped and seat == mine then
                        Copies.still(ped, x, y, z, h)
                        SetEntityCollision(ped, false, false)
                        mine.actors[place] = { ped = ped, x = x, y = y, z = z, h = h, bare = look == nil, hidden = false, hand = 0 }
                        made = true
                    elseif ped then
                        DeleteEntity(ped)
                    end
                    break
                end
            end
            Wait(made and 0 or 150)
        end
    end)
end

local function pressed(control)
    return IsDisabledControlJustPressed(0, control)
end

--@ What the player does with the mouse and the keys
local function steer(now)
    DisableAllControlActions(0)
    for _, control in ipairs(OPEN) do
        EnableControlAction(0, control, true)
    end
    if IsPauseMenuActive() then
        return
    end
    local aside, above = GetDisabledControlNormal(0, LR), GetDisabledControlNormal(0, UD)
    if math.abs(aside) + math.abs(above) > 0.002 then
        seat.moved = now
        seat.h = (seat.h - aside * 8.0) % 360
        seat.pitch = math.max(-25.0, math.min(75.0, seat.pitch + above * 6.0))
    end
    if pressed(NEARER) then
        seat.far = math.max(settings.camera.near, seat.far * 0.85)
    elseif pressed(FARTHER) then
        seat.far = math.min(settings.camera.far, seat.far * 1.18)
    elseif pressed(NEXT) then
        turn(1)
    elseif pressed(LAST) then
        turn(-1)
    elseif pressed(NAMES) then
        seat.names = not seat.names
    elseif (pressed(LEAVE[1]) or pressed(LEAVE[2])) and not (seat.asked and now - seat.asked < 1500) then
        seat.asked = now
        Window.ask("rise")
    end
end

--@ Behind the back of whoever is followed, over the whole arena when nobody is
local function look(seconds, now)
    local actor, camera = seat.follow and seat.actors[seat.follow], settings.camera
    local part = 1 - math.exp(-12 * seconds)
    local arena = Here.arena()
    local far, x, y, z = seat.far, arena.x, arena.y, arena.z + 1.0
    if actor then
        x, y, z = actor.x, actor.y, actor.z + camera.up
        if now - seat.moved > REST and actor.does ~= "down" then
            seat.h = (seat.h + ((actor.h - seat.h + 540) % 360 - 180) * (1 - math.exp(-2.5 * seconds))) % 360
        end
    else
        far = arena.radius * 0.8
    end
    if not seat.x or (seat.x - x) ^ 2 + (seat.y - y) ^ 2 > 60 ^ 2 then
        seat.x, seat.y, seat.z = x, y, z
    end
    seat.x, seat.y, seat.z = seat.x + (x - seat.x) * part, seat.y + (y - seat.y) * part, seat.z + (z - seat.z) * part
    seat.reach = seat.reach + (far - seat.reach) * part
    local h, pitch = math.rad(seat.h), math.rad(actor and seat.pitch or math.max(35, seat.pitch))
    local toX, toY = seat.x + math.sin(h) * math.cos(pitch) * seat.reach, seat.y - math.cos(h) * math.cos(pitch) * seat.reach
    local toZ = seat.z + math.sin(pitch) * seat.reach
    local way = actor and Lens.free(seat.x, seat.y, seat.z, toX, toY, toZ) or 1.0
    seat.way = way < seat.way and way or seat.way + (way - seat.way) * part
    SetCamCoord(cam, seat.x + (toX - seat.x) * seat.way, seat.y + (toY - seat.y) * seat.way, seat.z + (toZ - seat.z) * seat.way)
    PointCamAtCoord(cam, seat.x, seat.y, seat.z)
    if not focus or (focus.x - seat.x) ^ 2 + (focus.y - seat.y) ^ 2 > 30 ^ 2 then
        focus = { x = seat.x, y = seat.y }
        SetFocusPosAndVel(seat.x, seat.y, seat.z, 0.0, 0.0, 0.0)
    end
end

--@ On to whoever did it, or to the next one who still stands
local function hop(now)
    if seat.hop and now >= seat.hop then
        local killer = seat.killer
        if killer and killer ~= 0 and killer ~= seat.follow and there(killer) then
            follow(killer)
        else
            turn(1)
        end
        seat.hop = nil
    elseif not seat.follow or not seat.actors[seat.follow] or Here.stands().people[seat.follow].gone then
        for place in pairs(Here.stands().people) do
            if there(place) then
                follow(place)
                return
            end
        end
        follow(nil)
    end
end

local function names(mine)
    CreateThread(function()
        local sent = false
        while seat == mine do
            local out = {}
            if mine.names and cam then
                local eye = GetCamCoord(cam)
                for place, actor in pairs(mine.actors) do
                    if not actor.hidden then
                        Lens.name(out, place, vector3(actor.x, actor.y, actor.z), eye, settings.names)
                    end
                end
            end
            if #out > 0 or sent then
                sent = #out > 0
                Screen.send("names", out)
            end
            Wait(LOOK)
        end
    end)
end

local function run(mine)
    CreateThread(function()
        local last = GetGameTimer()
        while seat == mine do
            local now = GetGameTimer()
            mine.clock = now + mine.ahead - SLACK
            due(mine.clock)
            if seat ~= mine or not Here.stands() then
                break
            end
            for place, actor in pairs(mine.actors) do
                if Here.stands().people[place].gone then
                    drop(place)
                else
                    step(place, actor, mine.clock)
                end
            end
            HideHudAndRadarThisFrame()
            steer(now)
            hop(now)
            look(math.min(0.1, (now - last) / 1000), now)
            last = now
            local ped = PlayerPedId()
            FreezeEntityPosition(ped, true)
            --@ Somebody is at their body
            local health = GetEntityHealth(ped)
            if health < mine.health and not mine.hurt then
                mine.hurt = true
                Window.ask("rise")
            end
            mine.health = health
            if dark and (mine.follow or now - mine.since > PATIENCE) then
                dark = false
                DoScreenFadeIn(300)
            end
            Wait(0)
        end
    end)
end

RegisterNetEvent("raven_battleworld:seat", function(rows, middle, delay, clock)
    clear()
    local mine = {
        middle = { x = middle[1], y = middle[2], z = middle[3] }, queue = {}, trails = {}, actors = {}, looks = {}, hands = {}, loaded = {}, clips = {}, h = 0.0, pitch = 12.0,
        far = settings.camera.usual, reach = settings.camera.usual, way = 1.0, names = true, moved = 0, since = GetGameTimer(), health = GetEntityHealth(PlayerPedId()),
    }
    seat = mine
    RavenHooks.run("Spectating", true)
    --@ The first one of them is the match itself
    hear(rows, clock)
    due(clock)
    if seat ~= mine or not Here.stands() then
        clear()
        return
    end
    Screen.send("seat", { delay = delay })
    dark = true
    DoScreenFadeOut(150)
    Wait(170)
    if seat ~= mine then
        return
    end
    mine.since = GetGameTimer()
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamFov(cam, 55.0)
    RenderScriptCams(true, false, 0, true, false)
    dress(mine)
    run(mine)
    names(mine)
end)

RegisterNetEvent("raven_battleworld:tape", function(rows, clock)
    if seat then
        hear(rows, clock)
    end
end)

RegisterNetEvent("raven_battleworld:looks", function(looks)
    for _, one in ipairs(seat and looks or {}) do
        show({ 0, TAPE.look, one[1], one[2] }, 0)
    end
end)

RegisterNetEvent("raven_battleworld:unseat", function()
    if Here.stands() then
        Here.leave()
    end
end)

Here.sit(function(what, match, value)
    if not seat then
        return
    elseif what == "leave" then
        clear()
        dark = true
        DoScreenFadeOut(0)
        SetTimeout(200, function()
            --@ A match brings its own way to the arena
            if dark and not seat and not Here.match() then
                DoScreenFadeIn(300)
            end
            dark = false
        end)
    elseif what == "hands" then
        for _, one in ipairs(value) do
            seat.hands[one[1]] = one[2]
        end
    elseif what == "phase" and (match.phase == PHASE.base or match.phase == PHASE.intro) then
        seat.hop = nil
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and (seat or dark) then
        clear()
        DoScreenFadeIn(0)
    end
end)

return Seat
