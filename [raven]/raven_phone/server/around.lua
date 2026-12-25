PhoneAround = {}

--@ What people next to a phone hear of it: that it rings, the others of a call on speaker, and music.
--@ The game of the owner says who is near, here it is checked where everybody really is

local Around, Calls, People, Use, Music = PhoneAround, PhoneCalls, PhonePeople, PhoneUse, PhoneMusic
local A <const>, S <const>, M <const> = Config.Around, Config.Calls.speaker, Config.Music.speaker
--@ A player walks a little while the message is on its way
local SLACK <const> = 6.0
local KINDS <const> = { call = "calls", alarm = "alarms", ping = "notices" }

--@ { [playerId] = { [kind] = { ids = { [playerId] = true }, detail } } }
local loud = {}
--@ Whose voice goes to whom: { [talker] = { [holder] = ids } }, and what each talker was told last
local voices, told = {}, {}

local tones = {}
for _, list in ipairs({ "rings", "pings" }) do
    tones[list] = {}
    for _, tone in ipairs(Config.Tones[list]) do
        tones[list][tone.name] = true
    end
end

---@return boolean near Both are in the same world and not further apart than this
function Around.within(playerId, id, range)
    local me, ped = GetPlayerPed(playerId), GetPlayerPed(id)
    return me ~= 0 and ped ~= 0 and GetPlayerRoutingBucket(id) == GetPlayerRoutingBucket(playerId) and #(GetEntityCoords(ped) - GetEntityCoords(me)) <= range
end

---@param text string "12,40,7"
local function near(playerId, text, range, most)
    local out, count = {}, 0
    for word in text:gmatch("%d+") do
        local id = math.tointeger(tonumber(word))
        if count >= most then
            break
        end
        if id and id ~= playerId and not out[id] and People.known(id) then
            if Around.within(playerId, id, range + SLACK) then
                out[id], count = true, count + 1
            end
        end
    end
    return out
end

--@ Without the slack, for what players hand to each other
---@return table<integer, true> ids
function Around.near(playerId, text, range, most)
    return near(playerId, text, range - SLACK, most)
end

--@ Who is in the call hears it anyway
local function outside(person, ids)
    local out = {}
    for id in pairs(ids) do
        local other = People.known(id)
        if not other or other.channel ~= person.channel then
            out[id] = true
        end
    end
    return out
end

--@ Tells a talker who hears them out of the phones of others, when that is something new
local function reach(talker)
    local all, ids = {}, {}
    for _, listeners in pairs(voices[talker] or {}) do
        for id in pairs(listeners) do
            if id ~= talker and not all[id] then
                all[id] = true
                ids[#ids + 1] = id
            end
        end
    end
    table.sort(ids)
    local text = table.concat(ids, ",")
    if text ~= (told[talker] or "") then
        told[talker] = text ~= "" and text or nil
        TriggerClientEvent("raven_phone:reach", talker, ids)
    end
    if voices[talker] and next(voices[talker]) == nil then
        voices[talker] = nil
    end
end

local function speak(holder, before, talkers, ids)
    local touched = {}
    for _, talker in ipairs(before or {}) do
        if voices[talker] then
            voices[talker][holder] = nil
        end
        touched[talker] = true
    end
    for _, talker in ipairs(talkers or {}) do
        voices[talker] = voices[talker] or {}
        voices[talker][holder] = ids
        touched[talker] = true
    end
    for talker in pairs(touched) do
        reach(talker)
    end
end

--@ Music is told with how far it is by now
local function detail_(detail)
    return detail.since and { detail[1], detail[2], (GetGameTimer() - detail.since) / 1000 } or detail
end

--@ ids = nil: it is quiet again
local function set(playerId, kind, ids, detail, changed)
    local mine = loud[playerId] or {}
    local was = mine[kind]
    if ids and next(ids) == nil then
        ids = nil
    end
    for id in pairs(was and was.ids or {}) do
        if not (ids and ids[id]) then
            TriggerClientEvent("raven_phone:near", id, playerId, kind, false)
        end
    end
    for id in pairs(ids or {}) do
        if changed or not (was and was.ids[id]) then
            TriggerClientEvent("raven_phone:near", id, playerId, kind, detail_(detail))
        end
    end
    mine[kind] = ids and { ids = ids, detail = detail, key = was and was.key or {} } or nil
    loud[playerId] = next(mine) and mine or nil
    if kind == "speaker" then
        speak(playerId, was and was.detail, ids and detail, ids)
    end
    return mine[kind], was == nil
end

--@ Something in a call of this player is different now
function Around.changed(person)
    local mine = loud[person.source]
    if not mine then
        return
    end
    if mine.call and not Calls.rings(person) then
        set(person.source, "call")
    end
    if mine.speaker then
        local talkers = Calls.speaker(person)
        if not talkers then
            set(person.source, "speaker")
        else
            set(person.source, "speaker", outside(person, mine.speaker.ids), talkers, table.concat(talkers, ",") ~= table.concat(mine.speaker.detail, ","))
        end
    end
end

function Around.gone(playerId)
    for kind in pairs(loud[playerId] or {}) do
        set(playerId, kind)
    end
    voices[playerId], told[playerId] = nil, nil
end

---@param text string The ids of who is near, "" when it is quiet again
---@param tone string|nil A name of Config.Tones, or the number of a song
---@param at number|nil Seconds into the song
function Around.say(playerId, kind, text, tone, volume, at)
    if type(text) ~= "string" then
        return
    end
    local person = People.known(playerId)
    if text == "" or not person then
        if loud[playerId] and loud[playerId][kind] then
            set(playerId, kind)
        end
        return
    end
    if kind == "speaker" then
        local talkers = S.enable and Calls.speaker(person)
        if talkers then
            set(playerId, kind, outside(person, near(playerId, text, S.range, S.most)), talkers)
        end
        return
    end
    if kind == "music" then
        volume, at = tonumber(volume), tonumber(at)
        --@ Only songs somebody found on a phone, so nobody plays anything else to the street
        if not Config.Features.musicSpeaker or not volume or volume ~= volume or not at or at ~= at or at < 0 or at > 86400 or not Music.knows(tone) or not Use.carries(playerId) then
            return
        end
        volume = math.floor(math.max(0, math.min(100, volume)))
        local detail, was = { tone, volume, since = GetGameTimer() - at * 1000 }, loud[playerId] and loud[playerId].music
        local before = was and was.detail
        local changed = not before or before[1] ~= tone or before[2] ~= volume or math.abs(before.since - detail.since) > 1500
        set(playerId, kind, near(playerId, text, M.range, M.most), changed and detail or before, changed)
        return
    end
    if not A.enable or not KINDS[kind] or not A[KINDS[kind]] or type(tone) ~= "string" or not tones[kind == "ping" and "pings" or "rings"][tone] then
        return
    end
    volume = tonumber(volume)
    if not volume or volume ~= volume then
        return
    end
    if kind == "call" and not Calls.rings(person) or not Use.carries(playerId) then
        return
    end
    local detail = { tone, math.floor(math.max(0, math.min(100, volume))) }
    local ids = near(playerId, text, A.range, A.most)
    if kind == "ping" then
        for id in pairs(ids) do
            TriggerClientEvent("raven_phone:near", id, playerId, kind, detail)
        end
        return
    end
    local entry, new = set(playerId, kind, ids, detail)
    if entry and new then
        --@ A game that never says it is over does not ring for ever
        local key = entry.key
        SetTimeout((kind == "call" and Config.Calls.ring or Config.Alarm.ring) * 1000 + 5000, function()
            local now = loud[playerId] and loud[playerId][kind]
            if now and now.key == key then
                set(playerId, kind)
            end
        end)
    end
end

return Around
