PhoneAround = {}

--@ What is loud here is told to the people next to this player, and what is loud next to them is heard here

local Around = PhoneAround
local A <const>, S <const> = Config.Around, Config.Calls.speaker
local FOLLOW_MS <const> = 200

--@ Set by client/main.lua: to the page of the phone
function Around.send()
end

--@ { [kind] = { range, most, sent, args } }
local mine, telling = {}, false
--@ { [server id] = { [kind] = detail } }
local heard, listening = {}, false
--@ What the page and the voice resource were told last
local played, voices = {}, {}
local reached, reaching = {}, false

local function near(range, most)
    local me, at = PlayerId(), GetEntityCoords(PlayerPedId())
    local list = {}
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= me then
            local far = #(GetEntityCoords(GetPlayerPed(player)) - at)
            if far <= range then
                list[#list + 1] = { far, GetPlayerServerId(player) }
            end
        end
    end
    table.sort(list, function(a, b)
        return a[1] < b[1]
    end)
    local ids = {}
    for i = 1, math.min(#list, most) do
        ids[i] = list[i][2]
    end
    table.sort(ids)
    return table.concat(ids, ",")
end

Around.near = near

local function tell(kind, one)
    local ids = near(one.range, one.most)
    if ids ~= one.sent then
        one.sent = ids
        TriggerServerEvent("raven_phone:around", kind, ids, table.unpack(one.args, 1, 2))
    end
end

---@param kind string "call", "alarm" or "speaker"
function Around.start(kind, range, most, ...)
    if mine[kind] then
        Around.stop(kind)
    end
    mine[kind] = { range = range, most = most, sent = "", args = { ... } }
    tell(kind, mine[kind])
    if telling then
        return
    end
    telling = true
    CreateThread(function()
        while next(mine) do
            Wait(A.look)
            for name, one in pairs(mine) do
                tell(name, one)
            end
        end
        telling = false
    end)
end

function Around.stop(kind)
    local one = mine[kind]
    mine[kind] = nil
    if one and one.sent ~= "" then
        TriggerServerEvent("raven_phone:around", kind, "")
    end
end

--@ Once, for a notification
function Around.once(range, most, ...)
    local ids = near(range, most)
    if ids ~= "" then
        TriggerServerEvent("raven_phone:around", "ping", ids, ...)
    end
end

function Around.has(kind)
    return mine[kind] ~= nil
end

--@ 1 next to it and 0 at the end of the range, and from which side it comes
local function level(id, range)
    local player = GetPlayerFromServerId(id)
    if player == -1 then
        return 0.0, 0.0
    end
    local way = GetEntityCoords(GetPlayerPed(player)) - GetEntityCoords(PlayerPedId())
    local far = #way
    if far >= range then
        return 0.0, 0.0
    end
    local turn = math.rad(GetGameplayCamRot(2).z)
    local side = far > 0.5 and (way.x * math.cos(turn) + way.y * math.sin(turn)) / far or 0.0
    return (1.0 - far / range) ^ 1.4, side * 0.7
end

local function follow()
    local voice, rings = {}, {}
    for id, kinds in pairs(heard) do
        for kind, detail in pairs(kinds) do
            if kind == "speaker" then
                local loud = level(id, S.range) * S.volume
                for _, talker in ipairs(detail) do
                    voice[talker] = math.max(voice[talker] or 0.0, loud)
                end
            else
                local loud, side = level(id, A.range)
                rings[#rings + 1] = { key = id .. kind, loud = loud * A.volume, side = side, detail = detail }
            end
        end
    end
    --@ Of many phones only the nearest ones play
    table.sort(rings, function(a, b)
        return a.loud > b.loud
    end)
    local now = {}
    for i, ring in ipairs(rings) do
        if i <= A.heard and ring.loud > 0.01 then
            now[ring.key] = true
            local was = played[ring.key]
            if not was or math.abs(was[1] - ring.loud) > 0.02 or math.abs(was[2] - ring.side) > 0.08 then
                played[ring.key] = { ring.loud, ring.side }
                Around.send("near", { id = ring.key, level = ring.loud, side = ring.side, tone = ring.detail[1], volume = ring.detail[2] })
            end
        end
    end
    for key in pairs(played) do
        if not now[key] then
            played[key] = nil
            Around.send("near", { id = key, level = 0 })
        end
    end
    for id, loud in pairs(voice) do
        if loud > 0.01 then
            voices[id] = true
            Config.VoiceHear(id, loud)
        else
            voice[id] = nil
        end
    end
    for id in pairs(voices) do
        if not voice[id] then
            voices[id] = nil
            Config.VoiceHear(id)
        end
    end
end

local function listen()
    if listening then
        return
    end
    listening = true
    CreateThread(function()
        while next(heard) do
            follow()
            Wait(FOLLOW_MS)
        end
        follow()
        listening = false
    end)
end

RegisterNetEvent("raven_phone:near", function(id, kind, detail)
    if kind == "ping" then
        local loud, side = level(id, A.range)
        if loud > 0.01 then
            Around.send("near", { id = id .. kind, once = true, level = loud * A.volume, side = side, tone = detail[1], volume = detail[2] })
        end
        return
    end
    local kinds = heard[id] or {}
    kinds[kind] = detail or nil
    heard[id] = next(kinds) and kinds or nil
    if heard[id] then
        listen()
    end
end)

--@ Who is next to a phone on speaker this voice comes out of. The voice resource forgets them, so they are told again and again
RegisterNetEvent("raven_phone:reach", function(ids)
    local gone = {}
    for _, id in ipairs(reached) do
        gone[id] = true
    end
    for _, id in ipairs(ids) do
        gone[id] = nil
    end
    reached = ids
    Config.VoiceReach(ids, gone)
    if reaching or #ids == 0 then
        return
    end
    reaching = true
    CreateThread(function()
        while #reached > 0 do
            Config.VoiceReach(reached, {})
            Wait(1000)
        end
        reaching = false
    end)
end)

--@ Everything is put back, for a restart of the resource
function Around.reset()
    mine, heard = {}, {}
    follow()
    local gone = {}
    for _, id in ipairs(reached) do
        gone[id] = true
    end
    reached = {}
    Config.VoiceReach({}, gone)
end

return Around
