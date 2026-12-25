MarketDesk = {}

--@ The popups. The server looks at distance, right, price and room again with every request, the client only shows what it was told

local Desk, Places, Goods, Cart, Shop, Orders, Stock, Wire = MarketDesk, MarketPlaces, MarketGoods, MarketCart, MarketShop, MarketOrders, MarketStock, MarketWire

local book <const> = Stock.book
local features <const> = book.features
local SLACK <const> = tonumber(Config.DistanceSlack) or 2.0
--@ Answers that are kept, so a request that is sent twice is not done twice
local ANSWERS <const> = 8
local NAMES_MOST <const> = 60

--@ { [playerId] = { place, gang, far, answers, order } }. far: a script opened it, so it is open from anywhere
local sessions, soon = {}, {}

local function odd(playerId, what, value)
    Config.FrameworkFlag(playerId, ("%s: %s"):format(what, tostring(value)))
end

local function reply(playerId, name, ...)
    TriggerClientEvent("raven_market:" .. name, playerId, ...)
end

local function near(playerId, place)
    local ped = GetPlayerPed(playerId)
    if not ped or ped == 0 then
        return false
    end
    local at = GetEntityCoords(ped)
    for _, coords in ipairs(place.points) do
        if Places.reaches(place, #(at - vector3(coords.x, coords.y, coords.z)), SLACK) then
            return true
        end
    end
    return false
end

--@ Whether a player may use a place now
---@return table|nil player
---@return table|string|nil gangs The gangs that count here, or why not as a key of config.locale.lua
local function enter(playerId, place, far)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return nil, "offline"
    elseif not Config.UseWhileDead and RavenHooks.ask("IsDead", false, playerId) then
        return nil, "dead"
    elseif not far and not near(playerId, place) then
        return nil, "too_far"
    end
    local popup = place.popup
    local gangs = nil
    if popup ~= "shop" or place.gangs or place.types then
        gangs = Config.GangsOf(playerId)
        if not gangs then
            return nil, "gangs_off"
        end
    end
    local why = Places.refuses(place, { job = player.job, grade = player.grade, duty = player.duty, gangs = gangs })
    if why then
        return nil, why == "not_your_gang" and #gangs == 0 and "no_gang" or why
    elseif popup == "shop" then
        return player
    end
    local alone, out = Places.alone(place), {}
    if #gangs == 0 and not alone then
        return nil, "no_gang"
    end
    for _, gang in ipairs(gangs) do
        if Places.takes(place, gang) and (gang.on or {})[popup == "gangshop" and "shop" or popup] then
            out[#out + 1] = gang
        end
    end
    if alone then
        out[#out + 1] = { id = Wire.ALONE, name = player.name(), may = { rewards = true } }
    end
    if #out == 0 then
        return nil, popup .. "_off"
    end
    return player, out
end

local function gangOf(gangs, id)
    for _, gang in ipairs(gangs or {}) do
        if gang.id == id then
            return gang
        end
    end
end

--@ What is sent

local function gangRows(gangs, popup)
    local out = {}
    for i, gang in ipairs(gangs) do
        out[i] = Wire.gangs.pack({
            id = gang.id, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape, logo = gang.logo, tier = gang.tier, level = gang.shop, tickets = gang.tickets,
            may = (gang.may or {})[popup] == true,
        })
    end
    return out
end

local function welfareOf(playerId, gang)
    local page = Config.GangWelfare(playerId, gang.id)
    if not page then
        return nil
    end
    local names = {}
    if features.welfare.names then
        for i, name in ipairs(page.names or {}) do
            if i > #page.names - NAMES_MOST then
                names[#names + 1] = Wire.names.pack(name)
            end
        end
    end
    local out = {
        signs = page.signs or 0, mine = page.mine == true, why = page.why, till = page.till, days = page.days, names = names, store = Wire.store.packAll(page.store or {}), levels = {},
    }
    for i, level in ipairs(page.levels or {}) do
        out.levels[i] = { level.signs, level.open == true, level.low == true, level.tier or false, {} }
        for n, good in ipairs(level.goods or {}) do
            out.levels[i][5][n] = { good.kind, good.name, good.count, good.label }
        end
    end
    return out
end

--@ The gang system knows no number for somebody without a gang
local function idOf(gang)
    return gang.id ~= Wire.ALONE and gang.id or nil
end

local function rewardsOf(playerId, gang)
    local rows = Config.GangRewards(playerId, idOf(gang))
    if not rows then
        return nil
    end
    local out, boards = {}, #rows > 0 and Config.GangTypes() or {}
    for i, row in ipairs(rows) do
        local thing = row.thing or {}
        out[i] = Wire.rewards.pack({
            id = row.id, kind = thing.kind, name = thing.name, count = thing.count, ammo = thing.ammo, label = thing.label, month = row.month, board = boards[row.board] or row.board, place = row.place,
            why = row.why, at = row.at, till = row.till,
        })
    end
    return out
end

--@ What a popup shows of the gang that is looked at
local function pageOf(playerId, place, gang)
    if place.popup == "welfare" then
        return welfareOf(playerId, gang)
    elseif place.popup == "rewards" then
        return rewardsOf(playerId, gang)
    end
    return true
end

local function balances(player)
    return player.money(book.money.cash) or 0, player.money(book.money.bank) or 0
end

--@ Opening

---@param far boolean|nil true from anywhere, for scripts
---@return boolean done, string|nil why
function Desk.open(playerId, place, far)
    local player, gangs = enter(playerId, place, far)
    if not player then
        return false, gangs
    end
    local allowed, why = RavenHooks.allow("WillOpen", playerId, place.name, place.popup)
    if not allowed then
        return false, why or "refused"
    end
    local session = { place = place, far = far == true, answers = {}, order = {} }
    if place.popup == "shop" then
        --@ The hook can have waited, and nobody closes a popup of somebody who left
        player = Config.FrameworkPlayer(playerId)
        if not player then
            return false, "offline"
        end
        session.cash, session.bank = balances(player)
        sessions[playerId] = session
        reply(playerId, "window", place.index, { session.cash, session.bank, Stock.missing(place.shop) })
        return true
    end
    local first, page = gangs[1], pageOf(playerId, place, gangs[1])
    if not page then
        return false, "gangs_off"
    end
    --@ Rewards open where something waits
    for i = 2, place.popup == "rewards" and #page == 0 and #gangs or 0 do
        local other = pageOf(playerId, place, gangs[i])
        if other and #other > 0 then
            first, page = gangs[i], other
            break
        end
    end
    if not Config.FrameworkPlayer(playerId) then
        return false, "offline"
    end
    session.gang = first.id
    sessions[playerId] = session
    reply(playerId, "window", place.index, { gangRows(gangs, place.popup), session.gang, page, place.shop and Stock.missing(place.shop) or nil })
    return true
end

---@return boolean closed
function Desk.close(playerId, tell)
    if not sessions[playerId] then
        return false
    end
    sessions[playerId] = nil
    if tell then
        reply(playerId, "shut")
    end
    return true
end

---@return boolean may, string|nil why
function Desk.may(playerId, place)
    local player, why = enter(playerId, place, true)
    return player ~= nil, not player and why or nil
end

---@return string|nil name of the place
function Desk.at(playerId)
    return sessions[playerId] and sessions[playerId].place.name
end

--@ The gang popup as it is now. Several changes in a moment go out once
local function refresh(playerId)
    if soon[playerId] then
        return
    end
    soon[playerId] = true
    CreateThread(function()
        Wait(100)
        soon[playerId] = nil
        local session = sessions[playerId]
        if not session or not session.gang then
            return
        end
        local player, gangs = enter(playerId, session.place, session.far)
        if sessions[playerId] ~= session or not player and gangs == "gangs_off" then
            return
        end
        local gang = player and (gangOf(gangs, session.gang) or gangs[1])
        if not gang then
            return Desk.close(playerId, true)
        end
        session.gang = gang.id
        local page = pageOf(playerId, session.place, gang)
        if page and sessions[playerId] == session then
            reply(playerId, "gangs", gangRows(gangs, session.place.popup), session.gang, page)
        end
    end)
end

--@ Something of a gang changed, or without one something of a player
---@param gangId integer|nil
---@param who integer|nil
function Desk.gang(gangId, who)
    if not gangId then
        if who and sessions[who] and sessions[who].gang == Wire.ALONE then
            refresh(who)
        end
        return
    end
    for playerId, session in pairs(sessions) do
        if session.gang and session.gang == gangId then
            refresh(playerId)
        end
    end
end

--@ Money of a player changed. Nobody without a shop open costs more than this look
function Desk.money(playerId)
    local session = sessions[playerId]
    if not session or session.gang or soon[playerId] then
        return
    end
    soon[playerId] = true
    CreateThread(function()
        Wait(50)
        soon[playerId] = nil
        local player = Config.FrameworkPlayer(playerId)
        if not player or sessions[playerId] ~= session then
            return
        end
        local cash, bank = balances(player)
        if cash ~= session.cash or bank ~= session.bank then
            session.cash, session.bank = cash, bank
            reply(playerId, "money", cash, bank)
        end
    end)
end

--@ Another job, or on duty or not
function Desk.job(playerId)
    local session = sessions[playerId]
    if not session or not session.place.jobs and not session.place.duty and not (session.place.shop and session.place.shop.jobs) then
        return
    end
    local player, why = enter(playerId, session.place, true)
    if not player and why ~= "gangs_off" then
        Desk.close(playerId, true)
    end
end

function Desk.leave(playerId)
    sessions[playerId], soon[playerId] = nil, nil
end

--@ Buying, also for scripts

---@param raw integer[] n, times, n, times, see MarketCart
---@return boolean done, string|nil why, any extra
function Desk.cart(playerId, place, raw, way, far)
    local lines = place.popup == "shop" and Cart.read(raw, place.shop)
    if not lines then
        return false, "no_goods"
    elseif #lines > 1 and not features.shop.cart then
        return false, "not_here"
    end
    local player, why = enter(playerId, place, far)
    if not player then
        return false, why
    end
    return Shop.buy(playerId, place, lines, way, function()
        local here, no = enter(playerId, place, far)
        return not here and no or nil
    end)
end

---@param how table { way, gang, to }
---@return boolean done, string|nil why, any extra
function Desk.buy(playerId, place, n, times, how, far)
    if place.popup == "shop" then
        return Desk.cart(playerId, place, { n, times }, how.way, far)
    end
    local good = place.shop and place.shop.byN[n]
    if not good then
        return false, "no_goods"
    end
    local player, gangs = enter(playerId, place, far)
    if not player then
        return false, gangs
    end
    local gang = gangOf(gangs, how.gang) or how.gang == nil and gangs[1]
    if not gang then
        return false, "not_your_gang"
    end
    return Orders.buy(playerId, player, gang, place, good, times, how.to, function()
        local here, now = enter(playerId, place, far)
        if not here then
            return nil, now
        end
        local same = gangOf(now, gang.id)
        return same, not same and "not_your_gang" or nil
    end)
end

--@ Requests

local does = {}

function does.buy(playerId, session, raw, way)
    if session.place.popup ~= "shop" or not Cart.read(raw, session.place.shop) then
        odd(playerId, "goods", type(raw) == "table" and raw[1] or raw)
        return false, "no_goods"
    end
    return Desk.cart(playerId, session.place, raw, way, session.far)
end

function does.gangbuy(playerId, session, n, times, to)
    if session.place.popup ~= "gangshop" or math.type(n) ~= "integer" or not session.place.shop.byN[n] then
        odd(playerId, "goods", n)
        return false, "no_goods"
    end
    local done, why = Desk.buy(playerId, session.place, n, times, { gang = session.gang, to = to }, session.far)
    refresh(playerId)
    return done, why
end

--@ What all requests of the gang popups need
---@return table|nil gang, string|nil why
local function member(playerId, session, popup)
    if session.place.popup ~= popup then
        return nil, "refused"
    end
    local player, gangs = enter(playerId, session.place, session.far)
    if not player then
        return nil, gangs
    end
    local gang = gangOf(gangs, session.gang)
    if not gang then
        return nil, "not_your_gang"
    end
    return gang, player
end

function does.sign(playerId, session)
    local gang, player = member(playerId, session, "welfare")
    if not gang then
        return false, player
    elseif not features.welfare.sign then
        return false, "not_here"
    end
    local allowed, why = RavenHooks.allow("WillSign", playerId, gang.id)
    if not allowed then
        return false, why or "refused"
    end
    local done
    done, why = Config.GangSign(playerId, gang.id)
    refresh(playerId)
    if not done then
        return false, why
    end
    Config.FrameworkLog("Welfare signed", ("%s signed for %s"):format(player.name(), gang.name or gang.id), playerId, nil, { gang = gang.id })
    TriggerEvent("raven_market:signed", playerId, gang.id)
    RavenHooks.run("Signed", playerId, gang.id)
    return true
end

function does.take(playerId, session, kind, name, count)
    if math.type(kind) ~= "integer" or kind < Goods.ITEM or kind > Goods.WEAPON or type(name) ~= "string" or not RavenThings.whole(count, 1) or math.type(count) ~= "integer" then
        odd(playerId, "welfare", name)
        return false, "bad_amount"
    end
    local gang, player = member(playerId, session, "welfare")
    if not gang then
        return false, player
    elseif not features.welfare.take then
        return false, "not_here"
    elseif not (gang.may or {}).welfare then
        return false, "no_right"
    elseif Config.FrameworkLocked(playerId) then
        return false, "locked"
    end
    local thing = { kind = Goods.KINDS[kind], name = name, count = count }
    local allowed, why = RavenHooks.allow("WillTake", playerId, gang.id, thing)
    if not allowed then
        return false, why or "refused"
    end
    local done
    done, why = Config.GangTake(playerId, gang.id, kind, name, count)
    refresh(playerId)
    if not done then
        return false, why
    end
    Config.FrameworkLog("Welfare taken", ("%s took %d %s"):format(player.name(), count, name), playerId, { { name = "Gang", value = tostring(gang.name or gang.id) } },
        { gang = gang.id, thing = name, count = count })
    TriggerEvent("raven_market:taken", playerId, gang.id, thing)
    RavenHooks.run("Taken", playerId, gang.id, thing)
    return true
end

function does.reward(playerId, session, id)
    if math.type(id) ~= "integer" then
        odd(playerId, "reward", id)
        return false, "refused"
    end
    local gang, player = member(playerId, session, "rewards")
    if not gang then
        return false, player
    elseif not (gang.may or {}).rewards then
        return false, "no_right"
    elseif Config.FrameworkLocked(playerId) then
        return false, "locked"
    end
    local gangId = idOf(gang)
    local allowed, why = RavenHooks.allow("WillReward", playerId, gangId or false, id)
    if not allowed then
        return false, why or "refused"
    end
    local done
    done, why = Config.GangReward(playerId, gangId, id)
    refresh(playerId)
    if not done then
        return false, (why == "no_space" or why == "have_weapon" or why == "not_handed") and "reward_waits" or why
    end
    Config.FrameworkLog("Reward taken", ("%s took reward %d"):format(player.name(), id), playerId, gangId and { { name = "Gang", value = tostring(gang.name or gangId) } } or nil,
        { gang = gangId, reward = id })
    TriggerEvent("raven_market:rewarded", playerId, gangId or false, id)
    RavenHooks.run("Rewarded", playerId, gangId or false, id)
    return true
end

--@ Another of their gangs
function does.gang(playerId, session, id)
    local player, gangs = enter(playerId, session.place, session.far)
    if not player or not session.gang then
        return false, player and "refused" or gangs
    end
    local gang = gangOf(gangs, id)
    if not gang then
        return false, "not_your_gang"
    end
    local page = pageOf(playerId, session.place, gang)
    if not page then
        return false, "gangs_off"
    end
    session.gang = gang.id
    reply(playerId, "gangs", gangRows(gangs, session.place.popup), gang.id, page)
    return true
end

--@ Not a mistake of the player: it is still on its way, or it stays where it is
local WAITS <const> = { order_waits = true, reward_waits = true }

Config.FrameworkEvent("raven_market:open", function(playerId, index)
    local place = math.type(index) == "integer" and book.places[index]
    if not place then
        return odd(playerId, "open", index)
    end
    local ok, done, why = pcall(Desk.open, playerId, place)
    if not ok then
        Console.error("popups", "%s for %d: %s", place.name, playerId, tostring(done))
        done, why = false, "refused"
    end
    if not done then
        reply(playerId, "denied")
        Config.FrameworkNotify(playerId, why, "error")
    end
end)

Config.FrameworkEvent("raven_market:close", function(playerId)
    sessions[playerId] = nil
end, true)

Config.FrameworkEvent("raven_market:do", function(playerId, request, what, ...)
    local name = math.type(what) == "integer" and Wire.DO[what]
    if math.type(request) ~= "integer" or not name then
        return odd(playerId, "do", what)
    end
    local session = sessions[playerId]
    if not session then
        return reply(playerId, "shut")
    end
    local before = session.answers[request]
    if before == true then
        return
    elseif before then
        return reply(playerId, "answer", request, table.unpack(before, 1, before.n))
    end
    session.answers[request] = true
    session.order[#session.order + 1] = request
    if #session.order > ANSWERS then
        session.answers[table.remove(session.order, 1)] = nil
    end
    local result = table.pack(pcall(does[name], playerId, session, ...))
    local done, why, extra = result[2], result[3], result[4]
    if not result[1] then
        Console.error("popups", "%s for %d: %s", name, playerId, tostring(done))
        done, why, extra = false, "database", nil
    end
    local answer = done and table.pack(true) or table.pack(false, Config.FrameworkMessage(why or "refused", WAITS[why] and "info" or "error", extra))
    if session.answers[request] then
        session.answers[request] = answer
    end
    if sessions[playerId] == session then
        return reply(playerId, "answer", request, table.unpack(answer, 1, answer.n))
    end
    --@ The popup is gone, the player still wants to know
    if not done then
        Config.FrameworkNotify(playerId, why or "refused", WAITS[why] and "info" or "error", extra)
    end
end)

return Desk
