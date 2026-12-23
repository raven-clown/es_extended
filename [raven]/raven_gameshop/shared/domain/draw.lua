GameshopRules = {}

--@ What can come out of a set, how likely it is, and what does come out. No natives and no framework, so all of it is tested.
--@ The client uses the same numbers to show the chances
--@
--@ state = {
--@     left = { [prize id] = how many the server still has },   only prizes with a stock
--@     owned = { [weapon name] = true },                        what the player carries
--@     had = { [name of once] = true },                          what the player can not win again
--@     closed = { [prize id] = true },                          not offered right now
--@     off = { [prize id] = percent },                          what is off the price
--@     uses = { [prize id] = how often it can still come },     only prizes with a limit
--@     points = openings since the last guaranteed prize,
--@     lock = prize id or nil,                                   the one the player wants from the guarantee
--@ }

local Things = RavenThings
local Rules = GameshopRules

Rules.jobOk, Rules.fits, Rules.isOpen, Rules.seen = Things.jobOk, Things.fits, Things.open, Things.seen

--@ The player has the only one they can get
local function had(prize, state)
    return prize.once ~= nil and state.had ~= nil and state.had[prize.once.name] == true
end

Rules.had = had

--@ Whether the prize can come out right now
function Rules.available(prize, state)
    if prize.stock and (state.left[prize.id] or 0) < 1 then
        return false
    end
    if state.closed and state.closed[prize.id] or state.uses and (state.uses[prize.id] or 1) < 1 then
        return false
    end
    if had(prize, state) then
        --@ Nobody pays for something they have only to get points back
        return prize.once.count > 0 and not state.strict
    end
    if prize.kind == "weapon" and state.owned[prize.name] and not prize.instead then
        return false
    end
    if prize.list then
        for _, inner in ipairs(prize.list.prizes) do
            if inner.weight > 0 and Rules.available(inner, state) then
                return true
            end
        end
        return false
    end
    return true
end

local function isTarget(guarantee, state, prize)
    if state.lock and guarantee.choose then
        return prize.id == state.lock
    end
    return guarantee.of[prize.id] == true
end

---@param only function|nil The guarantee asks for some of them. A weight of 0 is as likely as the rarest of these then
---@return table entries { { prize, weight }, ... }, number total
local function weigh(set, prizes, state, skip, only)
    local out, total, least = {}, 0, only and 0 or nil
    for i = 1, least and #prizes or 0 do
        if prizes[i].weight > 0 and only(prizes[i]) then
            least = least == 0 and prizes[i].weight or math.min(least, prizes[i].weight)
        end
    end
    for i = 1, #prizes do
        local prize = prizes[i]
        local weight = set and set.pool and state.left[prize.id] or prize.weight
        weight = weight == 0 and least and (least > 0 and least or 1) or weight
        if weight > 0 and not (skip and skip[prize.id]) and (not only or only(prize)) and Rules.available(prize, state) then
            out[#out + 1] = { prize = prize, weight = weight }
            total = total + weight
        end
    end
    return out, total
end

--@ From the opening guarantee.soft.from on the prizes of the guarantee get more likely with every opening
local function soften(set, state, entries, total)
    local guarantee = set.guarantee
    local step = guarantee and guarantee.soft and (state.points or 0) + 2 - guarantee.soft.from or 0
    if step < 1 then
        return total
    end
    local wanted = 0
    for i = 1, #entries do
        if isTarget(guarantee, state, entries[i].prize) then
            wanted = wanted + entries[i].weight
        end
    end
    if wanted <= 0 or wanted >= total then
        return total
    end
    local share = math.min(1, wanted / total + guarantee.soft.add * step / 100)
    local sum = 0
    for i = 1, #entries do
        local entry = entries[i]
        if isTarget(guarantee, state, entry.prize) then
            entry.weight = entry.weight / wanted * share
        else
            entry.weight = entry.weight / (total - wanted) * (1 - share)
        end
        sum = sum + entry.weight
    end
    return sum
end

--@ What the next draw of a set can bring
---@param skip table|nil { [prize id] = true } already came out of this one
---@return table entries { { prize, weight }, ... }, number total
function Rules.odds(set, state, skip)
    local entries, total = weigh(set, set.prizes, state, skip)
    return entries, soften(set, state, entries, total)
end

--@ { [prize id] = percent } for the window. A set of the kind all has the chance of each prize
function Rules.chances(set, state)
    local out = {}
    state.strict = set.kind == "pick"
    if set.kind == "random" then
        local entries, total = Rules.odds(set, state)
        for i = 1, #entries do
            out[entries[i].prize.id] = entries[i].weight / total * 100
        end
        return out
    end
    for _, prize in ipairs(set.prizes) do
        if Rules.available(prize, state) then
            out[prize.id] = prize.chance or 100
        end
    end
    return out
end

local function roll(entries, total, random)
    if #entries == 0 then
        return nil
    end
    local at = random() * total
    for i = 1, #entries do
        at = at - entries[i].weight
        if at < 0 then
            return entries[i].prize
        end
    end
    --@ Adding decimals can miss the end by a hair
    return entries[#entries].prize
end

local function amount(prize, random)
    if prize.most <= prize.count then
        return prize.count
    end
    return math.min(prize.most, prize.count + math.floor(random() * (prize.most - prize.count + 1)))
end

--@ Takes the prize out of the state and goes into lists until something real comes out
---@param ticket boolean|nil It comes out of a pool, so it is gone even when the player only gets points for it
---@return table result { top = the prize of the set, prize = what the player gets, count, points = true when count is points instead }
local function settle(top, state, random, ticket)
    local prize = top
    while prize.list do
        local entries, total = weigh(nil, prize.list.prizes, state)
        prize = roll(entries, total, random)
        if not prize then
            return nil
        end
    end
    local again = had(prize, state)
    if prize.stock and (ticket or not again) then
        state.left[prize.id] = state.left[prize.id] - 1
    end
    if again then
        return { top = top, prize = prize, count = prize.once.count, points = true }
    end
    if state.uses and state.uses[prize.id] then
        state.uses[prize.id] = state.uses[prize.id] - 1
        state.spent = state.spent or {}
        state.spent[prize.id] = (state.spent[prize.id] or 0) + 1
    end
    if prize.once then
        state.had = state.had or {}
        state.had[prize.once.name] = true
        if not prize.once.held then
            state.won = state.won or {}
            state.won[#state.won + 1] = prize.once.name
        end
    end
    if prize.kind == "weapon" then
        if state.owned[prize.name] then
            prize = prize.instead
        else
            state.owned[prize.name] = true
        end
    end
    return { top = top, prize = prize, count = amount(prize, random) }
end

--@ Prizes that always come, each with a chance of its own
local function each(prizes, state, random, out)
    for i = 1, #prizes do
        local prize = prizes[i]
        if Rules.available(prize, state) and (not prize.chance or random() * 100 < prize.chance) then
            out[#out + 1] = settle(prize, state, random)
        end
    end
end

--@ How many things are left in a pool
local function leftIn(set, state)
    local sum = 0
    for _, prize in ipairs(set.prizes) do
        sum = sum + (state.left[prize.id] or 0)
    end
    return sum
end

Rules.leftIn = leftIn

local function refill(set, state)
    for _, prize in ipairs(set.prizes) do
        state.left[prize.id] = prize.stock
    end
    state.refilled = true
end

local function drawOne(set, state, random, out)
    local guarantee, skip, hit, used = set.guarantee, {}, false, false
    local sure = guarantee ~= nil and (state.points or 0) + 1 >= guarantee.after
    for i = 1, set.rolls do
        local prize
        if sure and i == 1 then
            local entries, total = weigh(set, set.prizes, state, nil, function(entry)
                return isTarget(guarantee, state, entry)
            end)
            --@ The one the player wants can be gone, then any of the others is as good
            if #entries == 0 then
                entries, total = weigh(set, set.prizes, state, nil, function(entry)
                    return guarantee.of[entry.id] == true
                end)
            end
            prize = roll(entries, total, random)
        end
        local guaranteed = prize ~= nil
        if not prize then
            local entries, total = Rules.odds(set, state, set.unique and skip or nil)
            prize = roll(entries, total, random)
        end
        if not prize then
            break
        end
        skip[prize.id], used = true, used or guaranteed
        hit = hit or guarantee ~= nil and (guaranteed or isTarget(guarantee, state, prize))
        local result = settle(prize, state, random, set.pool ~= nil)
        if result then
            result.guaranteed = guaranteed or nil
            out[#out + 1] = result
        end
        if set.pool and leftIn(set, state) == 0 then
            if set.pool.last then
                local last = settle(set.pool.last, state, random)
                last.last = true
                out[#out + 1] = last
            end
            if not set.pool.refill then
                break
            end
            refill(set, state)
        end
    end
    if guarantee and #out > 0 then
        local points = (state.points or 0) + 1
        if guarantee.reset then
            state.points = hit and 0 or points
        else
            --@ Luck does not count, the guarantee comes every time that many were opened
            state.points = used and math.max(0, points - guarantee.after) or points
        end
    end
end

--@ All that was chosen, or nothing when one of them is gone
local function choose(set, state, random, picks, out)
    local before = {}
    for _, key in ipairs({ "left", "owned", "had", "won", "uses", "spent" }) do
        before[key] = {}
        for id, value in pairs(state[key] or {}) do
            before[key][id] = value
        end
    end
    for i = 1, #picks do
        local prize = set.prizes[picks[i]]
        local result = Rules.available(prize, state) and settle(prize, state, random)
        if not result then
            for key, value in pairs(before) do
                state[key] = value
            end
            return false
        end
        out[#out + 1] = result
    end
    return true
end

--@ Opens a set count times. The state is changed, so give it one of its own
---@param picks table|nil Places of the prizes the player chose, only for the kind pick
---@return table results, integer opened How many had something in them, fewer than count when the server ran out
function Rules.open(set, state, count, random, picks)
    local results, opened = {}, 0
    state.strict = set.kind == "pick"
    for _ = 1, count do
        local out = {}
        if set.kind == "all" then
            each(set.prizes, state, random, out)
        elseif set.kind == "pick" then
            if not choose(set, state, random, picks, out) then
                break
            end
        else
            drawOne(set, state, random, out)
        end
        --@ A set of the kind all may hold nothing but chances. It is empty only when nothing in it is left
        if #out == 0 and (set.kind ~= "all" or not next(Rules.chances(set, state))) then
            break
        end
        each(set.always, state, random, out)
        for i = 1, #out do
            out[i].box = opened + 1
            results[#results + 1] = out[i]
        end
        opened = opened + 1
    end
    return results, opened
end

--@ Everything that could come out, to see whether there is room before anything is drawn. Things that come together are in one list,
--@ every other thing that could come instead makes a list of its own
---@return table lists { { { kind, name, count }, ... }, ... }
function Rules.worst(set, state, count, picks)
    local sure, maybe = {}, {}
    state.strict = set.kind == "pick"
    local function add(prize, times, into)
        if had(prize, state) then
            return
        end
        if prize.once then
            times = math.min(times, 1)
        end
        times = math.min(times, state.uses and state.uses[prize.id] or times)
        if prize.stock then
            times = math.min(times, state.left[prize.id] or 0)
        end
        if times < 1 or not Rules.available(prize, state) then
            return
        end
        if prize.kind == "weapon" and state.owned[prize.name] then
            prize = prize.instead
        end
        if prize.list then
            for _, inner in ipairs(prize.list.prizes) do
                if inner.weight > 0 then
                    add(inner, times, maybe)
                end
            end
        elseif prize.kind == "item" then
            into[#into + 1] = { kind = "item", name = prize.name, count = prize.most * times }
        end
    end
    if set.kind == "pick" then
        for _, place in ipairs(picks) do
            add(set.prizes[place], count, sure)
        end
    else
        for _, prize in ipairs(set.prizes) do
            add(prize, set.kind == "random" and count * set.rolls or count, set.kind == "random" and maybe or sure)
        end
    end
    for _, prize in ipairs(set.always) do
        add(prize, count, sure)
    end
    if set.pool and set.pool.last then
        add(set.pool.last, count, maybe)
    end
    if #maybe == 0 then
        return { sure }
    end
    local out = {}
    for i, thing in ipairs(maybe) do
        out[i] = { thing, table.unpack(sure) }
    end
    return out
end

--@ The places a player sent, or nil when they are not what the set wants
function Rules.picks(set, raw)
    if set.kind ~= "pick" then
        return {}
    end
    if type(raw) ~= "table" or #raw ~= set.pick then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, #raw do
        local place = math.type(raw[i]) == "integer" and raw[i] or nil
        if not place or not set.prizes[place] or seen[place] then
            return nil
        end
        seen[place], out[i] = true, place
    end
    return out
end

--@ Results as numbers in one flat list: place of the prize in the set (0 for an extra), id of what it is, count, flags
Rules.GUARANTEED, Rules.LAST, Rules.POINTS = 1, 2, 4
local WIDTH <const> = 4

function Rules.pack(results)
    local out = {}
    for i = 1, #results do
        local row = results[i]
        out[#out + 1] = row.top.id
        out[#out + 1] = row.prize.id
        out[#out + 1] = row.count
        out[#out + 1] = (row.guaranteed and Rules.GUARANTEED or 0) + (row.last and Rules.LAST or 0) + (row.points and Rules.POINTS or 0)
    end
    return out
end

function Rules.unpack(book, flat)
    local out = {}
    for i = 1, #flat, WIDTH do
        local top, prize, flags = book.prizes[flat[i]], book.prizes[flat[i + 1]], flat[i + 3]
        if top and prize then
            out[#out + 1] = {
                top = top, prize = prize, count = flat[i + 2],
                guaranteed = flags & Rules.GUARANTEED ~= 0, last = flags & Rules.LAST ~= 0, points = flags & Rules.POINTS ~= 0,
            }
        end
    end
    return out
end

--@ The same things in one, a player with ten times three breads reads one line
function Rules.merge(results)
    local out, at = {}, {}
    for i = 1, #results do
        local row = results[i]
        local prize = row.points and { kind = "custom", name = row.prize.once.custom } or row.prize
        if prize.kind ~= "nothing" then
            local key = prize.kind ~= "vehicle" and prize.kind ~= "weapon" and prize.kind .. ":" .. prize.name or nil
            if key and at[key] then
                at[key].count = at[key].count + row.count
            else
                local thing = { kind = prize.kind, name = prize.name, label = prize.label, count = row.count, ammo = prize.ammo, vehicle = prize.vehicle }
                out[#out + 1] = thing
                if key then
                    at[key] = thing
                end
            end
        end
    end
    return out
end

--@ Several costs as one
---@param parts table { { cost, off = percent or nil }, ... }, half a point is a whole one
function Rules.bill(parts)
    local out, at = {}, {}
    for _, part in ipairs(parts) do
        local less = part.off or 0
        for _, thing in ipairs(part.cost) do
            local id, count = thing.kind .. ":" .. thing.name, (thing.count * (100 - less) + 99) // 100
            if at[id] then
                at[id].count = at[id].count + count
            else
                at[id] = { kind = thing.kind, name = thing.name, label = thing.label, count = count }
                out[#out + 1] = at[id]
            end
        end
    end
    return out
end

--@ cost times count
function Rules.price(cost, count)
    local out = {}
    for i = 1, #cost do
        out[i] = { kind = cost[i].kind, name = cost[i].name, label = cost[i].label, count = cost[i].count * count }
    end
    return out
end

--@ How many the player can pay for, up to most
function Rules.afford(cost, held, most)
    for i = 1, #cost do
        most = math.min(most, held(cost[i].kind, cost[i].name) // cost[i].count)
    end
    return math.max(0, most)
end

return Rules
