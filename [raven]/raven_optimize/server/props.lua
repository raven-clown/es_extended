local KEY <const> = "opt"
local OWN <const> = GetCurrentResourceName()
local GAP <const> = math.max(50, tonumber(Config.SendGap) or 250)
local CHEAT_MS <const> = 60000
local REPAIR_MS <const> = 1000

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

--@ What others see of a state, as text
local function sign(value)
    local parts = {}
    for i = 1, 2 do
        local keys = {}
        for _, prop in ipairs((catalog.list(type(value) == "table" and value[i]))) do
            keys[#keys + 1] = prop.key
        end
        parts[i] = table.concat(keys, ";")
    end
    return table.concat(parts, "|")
end

local function cheat(playerId, entry, what)
    local now = GetGameTimer()
    if not entry.told or now - entry.told > CHEAT_MS then
        entry.told = now
        --@ A config from before has no FrameworkFlag
        if not Config.FrameworkFlag or not Config.FrameworkFlag(playerId, what) then
            Console.cheat("props", "%s (%d) %s", GetPlayerName(playerId), playerId, what)
        end
    end
end

local function publish(playerId, entry)
    local value = { entry.mine, entry.slots.packed() }
    local now = sign(value)
    if now == entry.sent then
        return
    end
    entry.sent, entry.at = now, GetGameTimer()
    Player(playerId).state:set(KEY, now ~= "|" and value, true)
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
        return cheat(playerId, entry, "sent props that are not allowed")
    end
    for i = 1, #list do
        list[i] = list[i].packed
    end
    entry.mine = list
    changed(playerId, entry)
end)

--@ Without sv_stateBagStrictMode a client can write its own state. What the server set comes back
AddStateBagChangeHandler(KEY, nil, function(bagName, _, value)
    local playerId = tonumber(bagName:match("^player:(%d+)$"))
    local entry = playerId and players[playerId]
    if not entry and not value or entry and (entry.repairing or sign(value) == entry.sent) then
        return
    end
    entry = entry or playerId and entryOf(playerId)
    if not entry then
        return
    end
    entry.repairing = true
    cheat(playerId, entry, "wrote the state of their props")
    SetTimeout(REPAIR_MS, function()
        entry.repairing = false
        if players[playerId] == entry and sign(Player(playerId).state[KEY]) ~= entry.sent then
            entry.sent = nil
            publish(playerId, entry)
        end
    end)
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
            entry.sent = "|"
            Player(playerId).state:set(KEY, false, true)
        elseif entry.slots.drop(resource) then
            changed(playerId, entry)
        end
    end
end)

Console.loaded(catalog.named, "props")
