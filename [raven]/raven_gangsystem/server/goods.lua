GangStores = {}

--@ What a gang has: its tickets, and what is in its welfare store. It is saved before anything is handed out, so nothing goes out twice

local Stores = GangStores
local State, Goods = GangState, GangGoods
local TICKETS <const>, LEVEL <const> = 0, 9

--@ { [gang id] = { [kind] = { [name] = count } } }, kind is the one of the table in the database
local known = {}
--@ { [thing of the config] = true }, the server does not have it
local unknown, told = {}, {}
local loaded = false

local function problem(text, ...)
    State.problems[#State.problems + 1] = text:format(...)
end

--@ What members can hand in, a line for each entry of Config.Tickets.trade
Stores.trades = Goods.trades(Config.Tickets.trade, problem, "Config.Tickets.trade")

function Stores.count(gang, kind, name)
    local lines = known[gang.id] and known[gang.id][kind]
    return lines and lines[name] or 0
end

---@return boolean loaded false when nothing on this server uses them, so what a gang has is not known
function Stores.loaded()
    return loaded
end

function Stores.tickets(gang)
    local lines = known[gang.id] and known[gang.id][TICKETS]
    return lines and lines[""] or math.min(Config.Tickets.start, Config.Tickets.most)
end

--@ The level its welfare reached in this round
function Stores.level(gang, round)
    return Stores.count(gang, LEVEL, tostring(round))
end

---@return table[] rows { kind, name, count } of the welfare store
function Stores.rows(gang)
    local out = {}
    for kind, lines in pairs(known[gang.id] or {}) do
        for name, count in pairs(kind ~= TICKETS and kind ~= LEVEL and lines or {}) do
            out[#out + 1] = { kind = kind, name = name, count = count }
        end
    end
    table.sort(out, function(a, b)
        return a.kind < b.kind or a.kind == b.kind and a.name < b.name
    end)
    return out
end

--@ Lines for save and back
function Stores.ticketLine(gang, change)
    return { TICKETS, "", Stores.tickets(gang) + change }
end

function Stores.goodsLine(gang, kind, name, change)
    local count = Stores.count(gang, kind, name) + change
    return { kind, name, count > 0 and count or false }
end

--@ The level of this round takes the place of the ones before it. The one of a single time stays, as its signatures do
function Stores.levelLines(gang, round, level)
    local out, once = { { LEVEL, tostring(round), level } }, tostring((GangWelfare.round("once")))
    for name in pairs(known[gang.id] and known[gang.id][LEVEL] or {}) do
        if name ~= tostring(round) and name ~= once then
            out[#out + 1] = { LEVEL, name, false }
        end
    end
    return out
end

local function apply(gangId, lines)
    local all = known[gangId] or {}
    known[gangId] = all
    for _, line in ipairs(lines) do
        all[line[1]] = all[line[1]] or {}
        all[line[1]][line[2]] = line[3] or nil
    end
end

--@ Never throws, who calls has things in the hand that have to go back
local function write(gang, lines, claim, paid)
    local ok, done = pcall(Config.DatabaseStore, gang.id, lines, claim, paid)
    if not ok then
        Console.error("goods", "%s", tostring(done))
    end
    return ok and done == true
end

--@ For a resource that shows them in a window of its own
local function tell(gang, lines, claim)
    local tickets, welfare = false, claim ~= nil
    for _, line in ipairs(lines) do
        tickets, welfare = tickets or line[1] == TICKETS, welfare or line[1] ~= TICKETS
    end
    if tickets then
        State.tell("market", gang.id, "tickets")
    end
    if welfare then
        State.tell("market", gang.id, "welfare")
    end
end

---@param claim table|nil As in Config.DatabaseStore
---@param paid table|nil The same
---@return boolean saved Without it nothing changed
function Stores.save(gang, lines, claim, paid)
    if not write(gang, lines, claim, paid) then
        return false
    end
    apply(gang.id, lines)
    tell(gang, lines, claim)
    return true
end

--@ What could not be handed out goes back, also when the database does not answer now: the next change writes the whole number
function Stores.back(gang, line)
    apply(gang.id, { line })
    tell(gang, { line })
    if not write(gang, { line }) then
        Console.error("goods", "%s (%s) got something back that could not be saved: %s %s", gang.name, gang.tag, line[2] ~= "" and line[2] or "tickets", tostring(line[3] or 0))
    end
end

function Stores.missing(thing)
    return unknown[thing] == true
end

--@ Names in the config the server does not know, told once
local function check()
    if not Config.FrameworkReady() then
        return
    end
    local things = {}
    local function add(list)
        for _, thing in ipairs(list) do
            if thing.kind ~= Goods.VEHICLE then
                things[#things + 1] = thing
            end
        end
    end
    if State.on("tickets") then
        add(Stores.trades)
    end
    for _, kind in ipairs(State.kinds.list) do
        if State.on("shop") then
            add(kind.shop)
        end
        for _, level in ipairs(State.on("welfare") and kind.welfare and kind.welfare.levels or {}) do
            add(level.goods)
        end
        for _, entry in ipairs(GangRewards.on(kind.name) and GangRewards.of(kind.name) or {}) do
            add(entry.goods)
        end
    end
    for _, entry in ipairs(GangRewards.on(GangRanking.PEOPLE) and GangRewards.of(GangRanking.PEOPLE) or {}) do
        add(entry.goods)
    end
    unknown = Config.FrameworkUnknown(things)
    local names = {}
    for thing in pairs(unknown) do
        if not told[thing.name] then
            told[thing.name] = true
            names[#names + 1] = thing.name
        end
    end
    if #names > 0 then
        table.sort(names)
        Console.warning("config", "the shop, the welfare and the prizes leave out what the server does not know: %s", table.concat(names, ", "))
    end
end

function Stores.load()
    local kept = State.on("tickets") or State.on("welfare")
    if not kept and not State.on("prizes") then
        return
    end
    for _, row in ipairs(kept and Config.DatabaseLoadStore() or {}) do
        apply(row.gang, { { tonumber(row.kind), row.name, tonumber(row.count) } })
    end
    loaded = kept
    check()
    for _, event in ipairs(Config.EventRoute.itemsChanged or {}) do
        AddEventHandler(event, check)
    end
end

function Stores.drop(gang)
    known[gang.id] = nil
    Config.DatabaseDropStore(gang.id)
end

return Stores
