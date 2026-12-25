GangRewards = {}

--@ What the places win, what was won, and handing it over. A reward is marked as taken first, and waits again when it can not be handed
--@ over

local Rewards = GangRewards
local State, Views, Ranking, Rankings, Goods, Cars = GangState, GangViews, GangRanking, GangRankings, GangGoods, GangCars
local book, kinds = State.book, State.kinds
local PEOPLE <const> = Ranking.PEOPLE
local DAY <const> = 86400
--@ Things one list of prizes can have together
local THINGS <const> = Ranking.TOGETHER

local function problem(text, ...)
    State.problems[#State.problems + 1] = text:format(...)
end

local garage <const> = type(Config.Prizes) == "table" and Config.Prizes.garage or nil
local peoples = Ranking.prizes(Config.Prizes.people, problem, "Config.Prizes.people", garage)
--@ nil: only admins set prizes
local limits = Ranking.limits(Config.Prizes.council, problem)
Rewards.limits = limits

--@ Set in the game: { [type] = prizes }
local set = {}
--@ { [reward id] = reward }, what nobody took yet
local waiting = {}
--@ Rewards somebody took or takes now, so reading does not bring them back. Marked ones wait, but
--@ may stand in the database as taken
local gone, marked = {}, {}
--@ The last reading failed, and when it was. While the database is down not every look asks it again
local late, asked = false, 0
--@ Readings are counted: the newest one, and the newest one that failed
local reading, failed = 0, 0
local AGAIN_MS <const> = 5000

function Rewards.on(type)
    if type == PEOPLE then
        return State.on("prizes") and State.on("rankPeople")
    end
    return kinds.of[type] ~= nil and State.on("prizes", { type = type })
end

---@return table[] prizes, boolean mine Whether they were set in the game
function Rewards.of(type)
    if set[type] then
        return set[type], true
    end
    return type == PEOPLE and peoples or kinds.of[type] and kinds.of[type].prizes or {}, false
end

---@return table[] goods What this place wins now
function Rewards.wins(type, id, place)
    if not Rewards.on(type) or type ~= PEOPLE and not State.on("prizes", book.gangs[id]) then
        return {}
    end
    local out = {}
    for _, good in ipairs(Ranking.wins(Rewards.of(type), place)) do
        out[#out + 1] = not GangStores.missing(good) and good or nil
    end
    return out
end

---@param more table { month, place, who, by, reason }
function Rewards.entry(type, holder, good, now, more)
    local days = Config.Prizes.days
    return {
        type = type, holder = holder, kind = good.kind, name = good.name, count = good.count, ammo = good.ammo, vehicle = good.type, garage = good.garage, label = good.label,
        at = now, till = days > 0 and now + math.floor(days * DAY) or 0, month = more.month, place = more.place, who = more.who, by = more.by, reason = more.reason,
    }
end

local function read(row)
    return {
        id = row.id, type = row.type, holder = row.holder, month = row.month > 0 and row.month or nil, place = row.place, at = row.at, till = row.till, reason = row.reason,
        thing = { kind = row.kind, name = row.name, count = row.count, ammo = row.ammo, type = row.vehicle, garage = row.garage, label = row.label },
    }
end

local function heard(type, holder)
    Views.rank(type)
    if type ~= PEOPLE then
        return State.tell("market", holder, "rewards")
    end
    local someone = Rankings.live(PEOPLE, holder)
    local person = someone and State.personOf(someone.identifier)
    State.tell("market", false, "rewards", person and person.source or nil)
end

--@ Adds what waits in the database to what is known. Rewards are taken while it answers, so nothing is ever dropped here
---@return boolean read false when it has to be done again, which the clock does, or somebody who looks
function Rewards.read()
    if not State.on("prizes") then
        return true
    end
    reading = reading + 1
    local mine = reading
    asked = GetGameTimer()
    local ok, rows = pcall(Config.DatabaseLoadRewards, os.time())
    if not ok then
        late, failed = true, math.max(failed, mine)
        Console.error("ranking", "the rewards could not be read: %s", tostring(rows))
        return false
    end
    local new = {}
    for _, row in ipairs(rows) do
        if not waiting[row.id] and not gone[row.id] then
            waiting[row.id] = read(row)
            new[row.type] = new[row.type] or {}
            new[row.type][row.holder] = true
        end
    end
    if not late then
        return true
    end
    --@ Pages and shops that are open showed the rewards without these
    for type, holders in pairs(new) do
        for holder in pairs(holders) do
            heard(type, holder)
        end
    end
    --@ One that began before the failed one can miss what was saved in between
    late = mine < failed
    for _, kind in ipairs(kinds.list) do
        Views.rank(kind.name)
    end
    Views.rank(PEOPLE)
    return true
end

function Rewards.load()
    if not State.on("prizes") then
        return
    end
    for _, row in ipairs(Config.DatabaseLoadPrizes()) do
        set[row.type] = Ranking.prizes(Ranking.unwrap(State.decode(row.list)), function(text, ...)
            Console.warning("config", text, ...)
        end, ("the prizes of %s in the database"):format(row.type), garage)
    end
end

local function show(good)
    return { kind = good.kind, name = good.name, count = good.count, ammo = good.ammo, type = good.type, label = good.label }
end

---@param council table|nil { admin } What somebody who can set them needs as well
---@return table page { type, prizes = { { from, to, goods } }, set, limits }
function Rewards.prizes(type, council)
    if not Rewards.on(type) then
        return nil, "cannot"
    end
    local list, mine = Rewards.of(type)
    local out = { type = type, prizes = {}, set = mine or nil, limits = council and not council.admin and limits or nil }
    for i, entry in ipairs(list) do
        local goods = {}
        for _, good in ipairs(entry.goods) do
            if not GangStores.missing(good) then
                goods[#goods + 1] = show(good)
                goods[#goods].garage = council and good.garage or nil
            end
        end
        out.prizes[i] = { from = entry.from, to = entry.to, goods = goods }
    end
    return out
end

--@ Everything a type won, for everybody
---@param full boolean With the names of who gave one by hand
function Rewards.page(type, before, full)
    if not Rewards.on(type) then
        return nil, "cannot"
    end
    local size, now = Config.Ranking.page, os.time()
    if not before then
        return Views.first(type, full and "rewards_full" or "rewards", function()
            return Rewards.page(type, 0, full)
        end)
    end
    local rows, out = Config.DatabaseRewards(type, before > 0 and before or nil, size + 1), {}
    for i = 1, math.min(size, #rows) do
        local row = rows[i]
        local line = read(row)
        out[i] = {
            id = line.id, at = line.at, month = line.month, place = line.place, reason = line.reason, thing = show(line.thing), who = row.who,
            by = full and row.by_name or nil, taken = row.taken, taker = row.taken_name, over = not row.taken and line.till > 0 and line.till <= now or nil,
            holder = { id = row.holder, name = row.winner or "-", tag = row.tag, color = row.color, shape = row.shape },
        }
    end
    return { rows = out, more = #rows > size and rows[size].id }
end

---@return table[] rows { id, thing, month, place, why, at, till }, what waits for this holder
function Rewards.waiting(type, holder)
    if late and GetGameTimer() - asked > AGAIN_MS then
        Rewards.read()
    end
    local out, now = {}, os.time()
    for id, reward in pairs(waiting) do
        if reward.till > 0 and reward.till <= now then
            waiting[id] = nil
        elseif holder and reward.type == type and reward.holder == holder then
            out[#out + 1] = {
                id = id, thing = show(reward.thing), month = reward.month, board = type, place = reward.place, why = reward.reason,
                at = reward.at, till = reward.till > 0 and reward.till or nil,
            }
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

--@ The holder a player takes rewards for: a gang they are in, or themselves
---@param gang table|nil
---@return string type, integer|nil holder
function Rewards.holder(identifier, gang)
    if gang then
        return gang.type, gang.id
    end
    local someone = Rankings.citizen(identifier)
    return PEOPLE, someone and someone.id
end

---@return string|nil why The prizes can not be this
local function wrong(goods)
    local things = {}
    for _, good in ipairs(goods) do
        if good.kind == Goods.VEHICLE then
            if good.name:find("[^%w_%-]") then
                return "unknown_thing"
            end
        else
            things[#things + 1] = good
        end
    end
    return next(Config.FrameworkUnknown(things)) and "unknown_thing" or nil
end

---@param given table[]|false As in Rewards.prizes, false goes back to the ones of the config
function Rewards.set(actor, type, given)
    if not Rewards.on(type) then
        return nil, "cannot"
    end
    local list
    if given ~= false then
        local bad, all = false, {}
        list = Ranking.prizes(Ranking.unwrap(given), function(text)
            bad = bad or text ~= Goods.OWN_TYPE
        end, "prizes", garage)
        for _, entry in ipairs(list) do
            if not actor.admin and not Ranking.within(entry.goods, limits or {}) then
                return nil, "over_limit"
            end
            table.move(entry.goods, 1, #entry.goods, #all + 1, all)
        end
        if bad or #all > THINGS then
            return nil, "bad_prizes"
        end
        local why = wrong(all)
        if why then
            return nil, why
        end
    end
    return Rankings.inTurn(function()
        local why = actor.may()
        if why then
            return nil, why
        end
        --@ A month that is over still ends with the prizes it had
        if not Rankings.roll(true) then
            return nil, "month_open"
        end
        if not Config.DatabaseSetPrizes(Rankings.entry(actor, type, 0, Ranking.PRIZES), list and json.encode(list) or nil) then
            return nil, "failed"
        end
        set[type] = list
        Config.FrameworkLog("prizes", "Prizes changed", ("%s: %s, %s"):format(actor.name, type == PEOPLE and "citizens" or type, list and ("%d entries"):format(#list) or "back to the config"), actor.identifier)
        Views.rank(type)
        return true
    end)
end

--@ One apart from the places
---@param find fun(): integer|nil, string|nil As in Rankings.add
---@param given table[] goods
function Rewards.give(actor, type, find, given, reason)
    if not Rewards.on(type) then
        return nil, "cannot"
    end
    local why
    reason, why = Rankings.reason(actor, reason)
    if why then
        return nil, why
    end
    local words, bad = {}, false
    for i, good in ipairs(given) do
        words[i] = Goods.wrap(good)
    end
    local goods = Goods.prizes(words, function(text)
        bad = bad or text ~= Goods.OWN_TYPE
    end, "reward", garage)
    if bad or #goods == 0 or #goods > Ranking.THINGS then
        return nil, "bad_prizes"
    end
    why = wrong(goods)
    if why then
        return nil, why
    end
    return Rankings.inTurn(function()
        local no = actor.may()
        if no then
            return nil, no
        end
        local id
        id, no = find()
        if not id or not Rankings.live(type, id) then
            return nil, no or type == PEOPLE and "in_gang" or "no_gang"
        end
        --@ It can be disbanded while this is saved
        local gang, now = type ~= PEOPLE and book.gangs[id], os.time()
        if not actor.admin then
            local day = os.date("*t", now)
            local had = {}
            for i, row in ipairs(Config.DatabaseGiven(type, id, os.time({ year = day.year, month = day.month, day = 1, hour = 0 }))) do
                had[i] = { kind = row.kind, count = math.tointeger(tonumber(row.count)) or 0 }
            end
            if not Ranking.within(goods, limits or {}, Goods.sums(had)) then
                return nil, "over_limit"
            end
        end
        local rows = {}
        for i, good in ipairs(goods) do
            rows[i] = Rewards.entry(type, id, good, now, { who = Rankings.whoOf(actor), by = actor.name, reason = reason })
        end
        if not Config.DatabaseAddRewards(rows) then
            return nil, "failed"
        end
        if not Rewards.read() then
            GangClock.plan()
        end
        for _, good in ipairs(goods) do
            if gang then
                State.write("reward", gang, actor, { thing = Goods.pack(good.kind, good.name, good.kind == Goods.VEHICLE and "" or good.count), title = "Reward given", log = "prizes", reason = reason })
            else
                Config.FrameworkLog("prizes", "Reward given", ("%s: %d %s for %s, %s"):format(actor.name, good.count, good.name, Rankings.face(PEOPLE, id).name, reason), actor.identifier)
            end
        end
        heard(type, id)
        return true
    end)
end

--@ The player left or changed the character while they waited
local function elsewhere(actor)
    return (State.person(actor.source) or {}).identifier ~= actor.identifier and "offline" or nil
end

local function deliver(actor, gang, good)
    if gang then
        return GangShops.deliver(actor, gang, good, "gang", "gang prize")
    end
    local plate = Config.GarageNew(actor.identifier, good.name, { type = good.type, garage = good.garage, reason = "ranking prize" })
    return plate and { plate = plate } or nil
end

--@ It was not handed over, so it is free again
---@return boolean saved
local function leave(id)
    local ok, saved = pcall(Config.DatabaseLeaveReward, id)
    marked[id] = not (ok and saved) or nil
    return not marked[id]
end

---@return integer|nil at When the clock has to look again
function Rewards.look()
    if next(marked) then
        State.inTurn(function()
            local ids = {}
            for id in pairs(marked) do
                ids[#ids + 1] = id
            end
            for _, id in ipairs(ids) do
                leave(id)
            end
        end)
    end
    if late then
        Rewards.read()
    end
    return (late or next(marked)) and os.time() + 60 or nil
end

---@param gang table|nil Nothing for a citizen, who takes what is theirs
---@return table|nil done { plate }
function Rewards.take(actor, gang, id)
    local type, holder = Rewards.holder(actor.identifier, gang)
    local reward
    return State.change(function()
        reward = waiting[id]
        if not reward or reward.type ~= type or reward.holder ~= holder or reward.till > 0 and reward.till <= os.time() then
            return "reward_gone"
        end
        local why = gang and book.gangs[gang.id] ~= gang and "no_gang" or actor.may and actor.may() or elsewhere(actor)
        if why then
            return why
        end
        local good = reward.thing
        if good.kind ~= Goods.VEHICLE then
            return Config.FrameworkHolds(actor.source, good, good.count)
        elseif not gang then
            return not State.runs(Config.Garage.resource) and "no_garage" or nil
        end
        local cars = Cars.on(gang) and Config.GarageCount(gang.id)
        return not cars and "no_garage" or cars >= Cars.room(gang) and "cars_full" or nil
    end, nil, function()
        local good = reward.thing
        --@ The clock comes back by itself for one that was marked before
        local before = marked[id]
        local heardBack, saved = pcall(Config.DatabaseTakeReward, id, os.time(), actor.identifier, actor.name, before)
        marked[id] = before or not heardBack or nil
        if not heardBack then
            Console.error("ranking", "the reward %d could not be marked as taken: %s", id, tostring(saved))
            if not before then
                GangClock.plan()
            end
        end
        if not saved or not heardBack then
            if marked[id] then
                return nil, "failed"
            end
            waiting[id], gone[id] = nil, true
            return nil, "reward_gone"
        end
        waiting[id], gone[id] = nil, true
        --@ They can leave while it is saved. A vehicle still finds its garage
        local left = good.kind ~= Goods.VEHICLE and elsewhere(actor)
        local ok, done = true, nil
        if not left then
            ok, done = pcall(function()
                if good.kind == Goods.VEHICLE then
                    return deliver(actor, gang, good)
                end
                return Config.FrameworkHand(actor.source, good, good.count, "Ranking prize") and {} or nil
            end)
        end
        if not ok then
            Console.error("ranking", "%s could not be handed to %s: %s", good.name, actor.name, tostring(done))
        end
        if not ok or not done then
            waiting[id], gone[id] = reward, nil
            if not leave(id) then
                Console.error("ranking", "the reward %d of %s waits again, but that could not be saved", id, actor.name)
                if not before then
                    GangClock.plan()
                end
            end
            return nil, left or "not_handed"
        end
        marked[id] = nil
        if gang then
            State.write("reward_take", gang, actor, { thing = Goods.pack(good.kind, good.name, done.plate or good.count), title = "Reward taken", log = "prizes" })
        else
            Config.FrameworkLog("prizes", "Reward taken", ("%s: %d %s"):format(actor.name, good.count, good.name), actor.identifier)
        end
        heard(type, holder)
        State.tell("reward", gang and State.info(gang) or nil, show(good), actor.identifier)
        return { plate = done.plate }
    end)
end

return Rewards
