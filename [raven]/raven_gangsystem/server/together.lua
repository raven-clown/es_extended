GangTogethers = {}

--@ What members who are here share: the map, a radio channel and the tag above the head. Each player is compared with what they have
--@ now, whenever something about their gangs changed. The other resources forget by themselves who left the server

local Together = GangTogethers
local State, Look = GangState, GangTogether
local book = State.book
local channels = Look.channels(Config.Radio.first, Config.Radio.last)

--@ { [player id] = { map = { [gang id] = true }, radio = { [gang id] = channel }, tag, color } }
local has = {}
--@ { [gang id] = { tag, color, count } }, the squads that exist on the map
local squads = {}
local told = {}

local function once(key, text, ...)
    if not told[key] then
        told[key] = true
        Console.warning("together", text, ...)
    end
end

---@return integer|nil channel
function Together.channel(gang)
    if not State.on("radio", gang) or not Config.TogetherOn("Radio") then
        return nil
    end
    local channel = channels.of(gang.id)
    if not channel then
        once("radio", "every channel from %d to %d is taken, %s and gangs after it have no radio. Set more in config/config.together.lua", Config.Radio.first, Config.Radio.last, gang.name)
    end
    return channel
end

--@ A squad keeps the label it was made with, so another tag or colour makes a new one and everybody goes over
local function squadOf(gang)
    local squad = squads[gang.id]
    if squad and squad.tag == gang.tag and squad.color == gang.color then
        return squad
    end
    if not Config.MapCreate(gang.id, gang.tag, Look.blip(gang.color)) then
        squads[gang.id] = nil
        once("map", "no squad could be made for %s. %s needs %s in config/squads", gang.name, Config.Map.resource, tostring(Config.Map.like))
        return nil
    end
    local new = { tag = gang.tag, color = gang.color, count = 0 }
    squads[gang.id] = new
    for playerId, mine in pairs(has) do
        if mine.map[gang.id] then
            mine.map[gang.id] = Config.MapAdd(gang.id, playerId) or nil
            new.count = new.count + (mine.map[gang.id] and 1 or 0)
        end
    end
    return new
end

local function offMap(gangId)
    local squad = squads[gangId]
    if squad then
        squad.count = squad.count - 1
        if squad.count <= 0 then
            squads[gangId] = nil
            Config.MapRemove(gangId)
        end
    end
end

local function map(playerId, mine, gangs)
    for gangId in pairs(mine.map) do
        if not gangs[gangId] or not State.on("map", gangs[gangId]) then
            mine.map[gangId] = nil
            Config.MapTake(gangId, playerId)
            offMap(gangId)
        end
    end
    for gangId, gang in pairs(gangs) do
        if State.on("map", gang) then
            local squad = squadOf(gang)
            if squad and not mine.map[gangId] and Config.MapAdd(gangId, playerId) then
                mine.map[gangId] = true
                squad.count = squad.count + 1
            end
        end
    end
end

local function radio(playerId, mine, gangs)
    for gangId, channel in pairs(mine.radio) do
        if not gangs[gangId] or not State.on("radio", gangs[gangId]) then
            mine.radio[gangId] = nil
            Config.RadioTake(playerId, channel)
        end
    end
    for gangId, gang in pairs(gangs) do
        local channel = not mine.radio[gangId] and Together.channel(gang)
        if channel and Config.RadioAllow(playerId, channel) then
            mine.radio[gangId] = channel
        end
    end
end

--@ Somebody in several gangs shows the first one
local function names(playerId, mine, list)
    local tag, color
    for _, member in ipairs(list) do
        local gang = book.gangs[member.gang]
        if not tag and State.on("names", gang) then
            tag, color = gang.tag, "#" .. gang.color
        end
    end
    if (tag ~= mine.tag or color ~= mine.color) and Config.NamesSet(playerId, tag, color) then
        mine.tag, mine.color = tag, color
    end
end

local function used()
    return State.on("map") or State.on("radio") or State.on("names")
end

local function settle(person)
    local mine = has[person.source]
    if not mine then
        mine = { map = {}, radio = {} }
        has[person.source] = mine
    end
    local list, gangs = book:of(person.identifier), {}
    for _, member in ipairs(list) do
        gangs[member.gang] = book.gangs[member.gang]
    end
    if Config.TogetherOn("Map") then
        map(person.source, mine, gangs)
    end
    if Config.TogetherOn("Radio") then
        radio(person.source, mine, gangs)
    end
    if Config.TogetherOn("Names") then
        names(person.source, mine, list)
    end
end

--@ What changed about the gangs of this player, and only that. Nothing here waits, and a mistake in the config stays here
function Together.settle(person)
    if not used() or not State.ready or State.here[person.source] ~= person then
        return
    end
    local ok, err = pcall(settle, person)
    if not ok then
        once("settle", "the map, the radio or the names of the gangs do not work: %s", tostring(err))
    end
end

function Together.left(playerId)
    local mine = has[playerId]
    has[playerId] = nil
    for gangId in pairs(mine and mine.map or {}) do
        Config.MapTake(gangId, playerId)
        offMap(gangId)
    end
    for _, channel in pairs(mine and mine.radio or {}) do
        Config.RadioTake(playerId, channel)
    end
    if mine and mine.tag then
        Config.NamesSet(playerId)
    end
end

--@ From the window
function Together.join(person, gang)
    local mine = has[person.source]
    local channel = mine and mine.radio[gang.id]
    if not channel or not State.on("radio", gang) then
        return nil, "no_radio"
    end
    if not Config.RadioJoin(person.source, channel) then
        return nil, "no_radio"
    end
    return true
end

--@ The number is free for another gang
function Together.drop(gangId)
    channels.free(gangId)
end

local PARTS <const> = { "Map", "Radio", "Names" }

local function forget(part)
    if part == "Map" then
        squads = {}
    end
    for _, mine in pairs(has) do
        if part == "Map" then
            mine.map = {}
        elseif part == "Radio" then
            mine.radio = {}
        else
            mine.tag, mine.color = nil, nil
        end
    end
end

function Together.start()
    if not used() then
        return
    end
    if Config.Radio.last < Config.Radio.first then
        Console.warning("config", "Config.Radio.last has to be higher than Config.Radio.first, no gang has a radio")
    end
    --@ In the order they were founded, so a gang has the same channel after every restart
    local ids = {}
    for id, gang in pairs(book.gangs) do
        if State.on("radio", gang) then
            ids[#ids + 1] = id
        end
    end
    table.sort(ids)
    for _, id in ipairs(ids) do
        channels.of(id)
    end
    AddEventHandler("onServerResourceStart", function(name)
        local back = false
        for _, part in ipairs(PARTS) do
            if Config[part].resource == name then
                forget(part)
                back = true
            end
        end
        if back then
            for _, person in pairs(State.here) do
                Together.settle(person)
            end
        end
    end)
end

return Together
