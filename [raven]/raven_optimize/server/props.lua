local KEY <const> = "opt"
local OWN <const> = GetCurrentResourceName()
local GAP <const> = math.max(50, tonumber(Config.SendGap) or 250)
local CHEAT_MS <const> = 60000

local catalog = OptimizeProps.new({
    named = Config.Props or {},
    models = Config.Models or {},
    most = Config.MostProps,
    offset = Config.MostOffset,
    hash = joaat,
})

for _, name in ipairs(catalog.problems) do
    Console.error("props", "Config.Props.%s needs a model, and a bone, pos and rot that are numbers", name)
end

--@ [playerId] = { mine = what the client asked for, slots = what server scripts put on, sent = as text }
local players = {}

local function text(list)
    local keys = {}
    for i = 1, #list do
        keys[i] = catalog.open(list[i]).key
    end
    return table.concat(keys, ";")
end

local function publish(playerId, entry)
    local theirs = entry.slots.packed()
    local now = ("%s|%s"):format(text(entry.mine), text(theirs))
    if now == entry.sent then
        return
    end
    entry.sent, entry.at = now, GetGameTimer()
    Player(playerId).state:set(KEY, now ~= "|" and { entry.mine, theirs }, true)
end

--@ The first change goes out at once, the ones that follow quickly are sent together
local function changed(playerId, entry)
    if entry.waiting then
        return
    end
    local left = (entry.at or -GAP) + GAP - GetGameTimer()
    if left <= 0 then
        return publish(playerId, entry)
    end
    entry.waiting = true
    SetTimeout(left, function()
        entry.waiting = false
        if players[playerId] == entry then
            publish(playerId, entry)
        end
    end)
end

local function entryOf(playerId)
    local entry = players[playerId]
    if not entry and GetPlayerName(playerId) then
        entry = { mine = {}, slots = OptimizeProps.slots(Config.MostProps), sent = "|" }
        players[playerId] = entry
    end
    return entry
end

RegisterNetEvent("raven_optimize:props", function(value)
    local playerId = source
    local entry = Config.ShareProps and entryOf(playerId)
    if not entry then
        return
    end
    local list, clean = catalog.list(value)
    if not clean then
        --@ The client checks the same lists before it sends
        local now = GetGameTimer()
        if not entry.told or now - entry.told > CHEAT_MS then
            entry.told = now
            Console.cheat("props", "%s (%d) sent props that are not allowed", GetPlayerName(playerId), playerId)
        end
        return
    end
    for i = 1, #list do
        list[i] = list[i].packed
    end
    entry.mine = list
    changed(playerId, entry)
end)

---@param playerId integer
---@param slot string a name for this place, the same one again puts something else there
---@param what string|table a name from Config.Props, or { model, bone, pos, rot }
---@return boolean ok, string? why "off", "offline", "unknown", "wrong", "model", "offset" or "full"
exports("attach", function(playerId, slot, what)
    if not Config.ShareProps then
        return false, "off"
    end
    playerId = tonumber(playerId)
    local packed, why = catalog.pack(what)
    if not packed then
        return false, why
    end
    local entry = playerId and entryOf(playerId)
    if not entry then
        return false, "offline"
    end
    if not entry.slots.set(GetInvokingResource() or OWN, slot, packed) then
        return false, "full"
    end
    changed(playerId, entry)
    return true
end)

---@return boolean ok false when there was nothing in the slot
exports("detach", function(playerId, slot)
    playerId = tonumber(playerId)
    local entry = players[playerId]
    if not entry or not entry.slots.clear(GetInvokingResource() or OWN, slot) then
        return false
    end
    changed(playerId, entry)
    return true
end)

AddEventHandler("playerDropped", function()
    players[source] = nil
end)

AddEventHandler("onResourceStop", function(resource)
    for playerId, entry in pairs(players) do
        if resource == OWN then
            Player(playerId).state:set(KEY, false, true)
        elseif entry.slots.drop(resource) then
            changed(playerId, entry)
        end
    end
end)

Console.loaded(catalog.named, "props")
