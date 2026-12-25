GangWelfares = {}

--@ Members sign once in a round. Every level with enough signatures puts its things into the store of the gang, and whoever has the
--@ right hands them out from there

local Welfares = GangWelfares
local State, Views, Kinds, Goods, Welfare, Stores = GangState, GangViews, GangKinds, GangGoods, GangWelfare, GangStores
local book = State.book
local DAY <const> = 86400
local NAMES_MOST <const> = 60

--@ Who signed: { [identifier] = { { round, gang, type, name, at, till }, ... } }, and the same by gang and round
local signed, byGang = {}, {}

local function may(actor)
    return actor.may and actor.may() or nil
end

local function alive(gang)
    return book.gangs[gang.id] ~= gang and "no_gang" or nil
end

local function elsewhere(actor)
    return (State.person(actor.source) or {}).identifier ~= actor.identifier and "offline" or nil
end

local function remember(claim)
    signed[claim.identifier] = signed[claim.identifier] or {}
    table.insert(signed[claim.identifier], claim)
    byGang[claim.gang] = byGang[claim.gang] or {}
    byGang[claim.gang][claim.round] = byGang[claim.gang][claim.round] or {}
    table.insert(byGang[claim.gang][claim.round], claim)
end

local function signsOf(gang, round)
    return byGang[gang.id] and byGang[gang.id][round] or {}
end

local function planOf(gang)
    return State.on("welfare", gang) and State.kind(gang).welfare or nil
end

--@ How many levels its tier reaches
local function mostOf(gang)
    return Kinds.tier(State.kind(gang), gang.tier).welfare
end

--@ The switch is on, and there is something to sign for or to take
function Welfares.on(gang)
    return planOf(gang) ~= nil or State.on("welfare", gang) and #Stores.rows(gang) > 0
end

function Welfares.load()
    if not State.on("welfare") then
        return
    end
    for _, row in ipairs(Config.DatabaseLoadClaims(os.time())) do
        remember({ round = tonumber(row.round), identifier = row.identifier, gang = row.gang, type = row.type, name = row.name, at = row.at, till = tonumber(row.till) })
    end
end

---@return string|nil why They can not sign now
local function barred(gang, member)
    local plan = planOf(gang)
    if not plan then
        return "welfare_none"
    end
    local now = os.time()
    local round = Welfare.round(plan.round, now)
    local most = math.min(mostOf(gang), #plan.levels)
    if most == 0 then
        return "welfare_tier"
    elseif Welfare.signed(signed[member.identifier], Config.OnePerType and gang.type or nil, round, now) then
        return "signed_already"
    elseif Stores.level(gang, round) >= most then
        return "welfare_done"
    elseif member.joined + plan.days * DAY > now then
        return "welfare_days"
    end
end

--@ What the levels put into the store, as lines for the database
local function gifts(gang, plan, levels, round)
    local sums, order = {}, {}
    for _, i in ipairs(levels) do
        for _, good in ipairs(plan.levels[i].goods) do
            if not Stores.missing(good) then
                local key = good.kind .. ":" .. good.name
                if not sums[key] then
                    sums[key] = { good.kind, good.name, 0 }
                    order[#order + 1] = sums[key]
                end
                sums[key][3] = sums[key][3] + good.count
            end
        end
    end
    local out = Stores.levelLines(gang, round, levels[#levels])
    for _, sum in ipairs(order) do
        out[#out + 1] = Stores.goodsLine(gang, sum[1], sum[2], sum[3])
    end
    return out
end

local function announce(gang, actor, levels)
    for _, level in ipairs(levels) do
        State.write("welfare_open", gang, actor, { after = tostring(level), title = "Gang welfare", log = "welfare" })
        State.tell("welfare", State.info(gang), level)
    end
    if #levels > 0 and Config.Tell.welfare then
        for _, member in pairs(gang.members) do
            if member.source then
                Config.FrameworkNotify(member.source, "welfare_opened", "success", tostring(levels[#levels]))
            end
        end
    end
end

function Welfares.sign(actor, gang, member)
    return State.change(function()
        return alive(gang) or may(actor) or barred(gang, member)
    end, function()
        return RavenHooks.allow("WillSign", State.info(gang), member.identifier, member.source)
    end, function()
        local plan, now = planOf(gang), os.time()
        local round, till = Welfare.round(plan.round, now)
        local claim = { round = round, slot = State.slot(gang), identifier = member.identifier, gang = gang.id, type = gang.type, name = member.name, at = now, till = till }
        local levels = Welfare.opens(plan, #signsOf(gang, round) + 1, Stores.level(gang, round), mostOf(gang))
        if not Stores.save(gang, #levels > 0 and gifts(gang, plan, levels, round) or {}, claim) then
            return nil, "failed"
        end
        remember(claim)
        announce(gang, actor, levels)
        Views.welfare(gang.id)
        return #levels > 0 and levels[#levels] or true
    end)
end

function Welfares.take(actor, gang, member, kind, name, count)
    if math.type(kind) ~= "integer" or kind < Goods.ITEM or kind > Goods.WEAPON or type(name) ~= "string" then
        return nil, "no_goods"
    end
    if not Goods.whole(count, 1) or kind == Goods.WEAPON and count ~= 1 then
        return nil, "bad_count"
    end
    local thing = { kind = kind, name = name, ammo = Welfare.ammo(State.kind(gang).welfare, name) }
    return State.change(function()
        return alive(gang) or may(actor) or elsewhere(actor)
            or Stores.count(gang, kind, name) < count and "store_few" or Config.FrameworkHolds(actor.source, thing, count)
    end, nil, function()
        if not Stores.save(gang, { Stores.goodsLine(gang, kind, name, -count) }) then
            return nil, "failed"
        end
        --@ They can leave while it is saved
        local left = elsewhere(actor)
        local ok, done = true, nil
        if not left then
            ok, done = pcall(Config.FrameworkHand, actor.source, thing, count, "Gang welfare")
        end
        if not ok then
            Console.error("welfare", "%s could not be handed to %s: %s", name, actor.name, tostring(done))
        end
        if not ok or not done then
            Stores.back(gang, Stores.goodsLine(gang, kind, name, count))
            return nil, left or "not_handed"
        end
        State.write("welfare_take", gang, actor, { thing = Goods.pack(kind, name, count), title = "Gang welfare", log = "welfare" })
        Views.welfare(gang.id)
        return true
    end)
end

--@ The lowest tier that reaches this level
local function firstTier(kind, level)
    for i = #kind.tiers, 1, -1 do
        if kind.tiers[i].welfare >= level then
            return kind.tiers[i].name
        end
    end
end

---@return table page { store, how, till, days, signs, names, mine, why, levels = { { signs, open, low, tier, goods } } }
function Welfares.page(gang, member)
    local out, plan = { store = Stores.rows(gang) }, planOf(gang)
    if not plan then
        return out
    end
    local round, till = Welfare.round(plan.round, os.time())
    local list, level, most = signsOf(gang, round), Stores.level(gang, round), mostOf(gang)
    out.how, out.till, out.days, out.signs, out.names, out.levels = plan.round, till > 0 and till or nil, plan.days > 0 and plan.days or nil, #list, {}, {}
    out.why = barred(gang, member)
    for i, claim in ipairs(list) do
        if i > #list - NAMES_MOST then
            out.names[#out.names + 1] = { name = claim.name, at = claim.at }
        end
        out.mine = out.mine or claim.identifier == member.identifier or nil
    end
    for i, entry in ipairs(plan.levels) do
        local goods = {}
        for _, good in ipairs(entry.goods) do
            if not Stores.missing(good) then
                goods[#goods + 1] = { kind = good.kind, name = good.name, label = good.label, count = good.count }
            end
        end
        out.levels[i] = { signs = entry.signs, open = i <= level or nil, low = i > most and i > level or nil, tier = i > most and firstTier(State.kind(gang), i) or nil, goods = goods }
    end
    return out
end

--@ Why the leader can not disband now
function Welfares.holds(gang)
    return State.on("welfare", gang) and #Stores.rows(gang) > 0 and "welfare_full" or nil
end

function Welfares.drop(gang)
    byGang[gang.id] = nil
end

--@ Rounds that are over
function Welfares.clean()
    local now = os.time()
    local function over(claim)
        return claim.till > 0 and claim.till <= now
    end
    for identifier, list in pairs(signed) do
        for i = #list, 1, -1 do
            if over(list[i]) then
                table.remove(list, i)
            end
        end
        if #list == 0 then
            signed[identifier] = nil
        end
    end
    for _, rounds in pairs(byGang) do
        for round, list in pairs(rounds) do
            if over(list[1]) then
                rounds[round] = nil
            end
        end
    end
    Config.DatabaseCleanClaims(now)
end

return Welfares
