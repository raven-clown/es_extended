GameshopTill = {}

--@ Takes the money: orders, slips, gift links and what the staff decides. An order is paid in the database first and handed over after
--@ that, and every transfer counts once because its number can be there only once

local Till, Topup, Purse, Prizes, Counters, Rules = GameshopTill, GameshopTopup, GameshopPurse, GameshopPrizes, RavenCounters, GameshopRules
local OPEN <const>, CHECKING <const>, PAID <const>, REVIEW <const>, REFUSED <const>, OVER <const> = 1, 2, 3, 4, 5, 6
local NAMES <const> = { "open", "checking", "paid", "review", "refused", "cancelled" }
local HOUR_MS <const> = 3600000
--@ Well before the counters of a player are let go
local ASK_MS <const> = 30000
local NOTE_MOST <const> = 250
local PROOF_MOST <const> = 500
local SEEN <const> = "the slip service saw it before, this shop did not"

Till.status = { open = OPEN, checking = CHECKING, paid = PAID, review = REVIEW, refused = REFUSED, over = OVER }

--@ main.lua and store.lua fill these in
Till.off = {}
Till.changed = function(identifier, order) end
Till.counted = function(identifier) end
Till.decided = function(identifier) end

local topup
local ready = false
--@ The order a player has not finished, false when there is none
local current = {}
--@ Something of this player is on its way to the database or to a slip service
local busy = {}
--@ Players who left while they were busy
local gone = {}
local giving, given = {}, {}
--@ Nobody knows whether the database handed these over: { [order] = { order, add } }
local unsure = {}
--@ Money of gift links that is not written to its order yet: { [order] = hundredths }
local redeemed = {}
--@ Slips and gift links of a player, and their new orders: { count, over }
local checks, starts = {}, {}

local function call(fn, ...)
    local answer = table.pack(pcall(fn, ...))
    if not answer[1] then
        return nil, tostring(answer[2])
    end
    return table.unpack(answer, 2, answer.n)
end

local function cut(text, most)
    text = text ~= nil and tostring(text) or nil
    return text and text:sub(1, most) or nil
end

local function baht(satang)
    return satang and ("%d.%02d"):format(satang // 100, satang % 100) or "nothing"
end

Till.baht = baht

--@ Numbers of the database can come as texts
local function clean(order)
    if not order then
        return nil
    end
    for _, name in ipairs({ "id", "amount", "received", "points", "bonus", "first", "status", "given", "byhand", "created", "paid" }) do
        order[name] = order[name] ~= nil and math.floor(tonumber(order[name]) or 0) or nil
    end
    return order
end

local function thingsOf(order)
    local list = order.things and call(json.decode, order.things)
    return type(list) == "table" and list or {}
end

--@ Everything about an order in one log, so nobody has to look into the database
local function log(title, order, text, more)
    local fields = {
        { name = "Order", value = ("%d, %s"):format(order.id, NAMES[order.status] or order.status) },
        { name = "Player", value = ("%s (%s)"):format(order.name, order.identifier) },
        { name = "Bought", value = order.package or "own amount" },
        { name = "Way", value = order.channel },
        { name = "Price", value = baht(order.amount) },
        { name = "Received", value = baht(order.received) },
        { name = "Points", value = ("%d and %d bonus"):format(order.points, order.bonus) },
        { name = "Comes with", value = Prizes.describe(thingsOf(order)) },
    }
    local data = {
        order = order.id, status = NAMES[order.status], identifier = order.identifier, package = order.package, channel = order.channel, amount = order.amount,
        received = order.received, points = order.points, bonus = order.bonus, ref = order.ref, sender = order.sender, created = order.created, paid = order.paid,
    }
    for _, name in ipairs({ "ref", "sender", "note" }) do
        if order[name] then
            fields[#fields + 1] = { name = name == "ref" and "Number of the transfer" or name == "sender" and "Sent by" or "Note", value = tostring(order[name]) }
        end
    end
    for name, value in pairs(more or {}) do
        fields[#fields + 1] = { name = name, value = tostring(value) }
        data[name:lower():gsub("%s+", "_")] = value
    end
    Config.FrameworkLog(title, ("%s: %s"):format(order.name, text), order.identifier, fields, data)
end

---@return integer rows 0 when the order is not in that status any more
---@return string|nil problem
local function move(order, from, set)
    set.note, set.proof = set.note and cut(set.note, NOTE_MOST), set.proof and cut(set.proof, PROOF_MOST)
    local rows, problem = call(Config.DatabaseMoveOrder, order.id, from, set)
    if rows == nil then
        --@ The change can be there and only the answer got lost
        local now = set.status ~= from and clean(call(Config.DatabaseOrder, order.id))
        rows, problem = now and now.status == set.status and (not set.ref or now.ref == set.ref) and 1 or 0, problem or "no answer"
    end
    if rows < 1 then
        --@ What is known about it is wrong, so it is read again
        if current[order.identifier] and current[order.identifier].id == order.id then
            current[order.identifier] = nil
        end
        return 0, problem
    end
    if rows > 0 then
        for name, value in pairs(set) do
            order[name] = value or nil
        end
        if current[order.identifier] and current[order.identifier].id == order.id then
            current[order.identifier] = (order.status == OPEN or order.status == CHECKING) and order or false
        end
        Till.changed(order.identifier, order)
    end
    return rows
end

local function dead(order, now)
    return order.status == OPEN and order.created + topup.days * 86400 < now
end

--@ The order a player has not finished. Waits for the database the first time
---@return table|false|nil order nil when the database can not be read
function Till.order(identifier)
    if not ready then
        return nil
    end
    if current[identifier] == nil then
        local ok, found = pcall(Config.DatabaseOpenOrder, identifier)
        if not ok then
            Console.error("topup", "the order of %s could not be read: %s", identifier, tostring(found))
            return nil
        end
        --@ Something may have come in the meantime
        if current[identifier] == nil then
            current[identifier] = clean(found) or false
        end
    end
    local order = current[identifier]
    if order and dead(order, os.time()) then
        move(order, OPEN, { status = OVER })
        return false
    end
    return order
end

function Till.forget(identifier)
    if busy[identifier] then
        gone[identifier] = true
    else
        current[identifier] = nil
    end
end

--@ How often a player can still buy a package
---@return integer|nil left nil without a limit
---@return integer|nil seconds Until it starts over
function Till.left(pack, identifier, job)
    local least, seconds
    for _, limit in ipairs(pack.limits) do
        local entry = Counters.of(RavenLimits.owner(limit, identifier, job))
        if not entry then
            return 0
        end
        local points, since = Counters.get(entry, limit.name)
        local used, _, wait = RavenLimits.used(limit, points, since, os.time())
        if not least or limit.count - used < least then
            least, seconds = math.max(0, limit.count - used), wait
        end
    end
    return least, seconds
end

--@ For the staff: accepting this order goes past the limit of its package
function Till.soldOut(order)
    local pack, player = order.package and topup.package[order.package], Config.FrameworkPlayerOf(order.identifier)
    return pack ~= nil and (Till.left(pack, order.identifier, player and player.job) or 1) < 1
end

local function first(pack, identifier)
    local entry = pack.first > 0 and Counters.of(identifier)
    return entry and Counters.get(entry, "first:" .. pack.name) == 0 or false
end

--@ What a package costs and brings right now
function Till.quote(pack, satang, channel, identifier)
    return Topup.quote(topup, pack, satang, channel, os.time(), pack and first(pack, identifier) or nil, Till.off)
end

--@ Whether a package is there at all for this player
function Till.sells(playerId, pack)
    return not Till.off[pack] and (Rules.isOpen(pack.open, os.time())) and (not pack.require or Config.FrameworkAllowed(playerId, pack.require))
end

local function lock(identifier, run, ...)
    if busy[identifier] then
        return "busy"
    end
    busy[identifier] = true
    local answer = table.pack(pcall(run, ...))
    busy[identifier] = nil
    if gone[identifier] or not answer[1] then
        gone[identifier], current[identifier] = nil, nil
    end
    if not answer[1] then
        Console.error("topup", "%s: %s", identifier, tostring(answer[2]))
        return "try_later"
    end
    return table.unpack(answer, 2, answer.n)
end

--@ One more of something a player can not do all day long
---@return integer|nil minutes Until the next one, nil when it is fine
local function spend(list, identifier, rule, count, minutes)
    rule = type(rule) == "table" and rule or {}
    local most, span = math.tointeger(tonumber(rule.count)) or count, (tonumber(rule.minutes) or minutes) * 60
    local now, mine = os.time(), list[identifier]
    if not mine or now >= mine.over then
        mine = { count = 0, over = now + span }
        list[identifier] = mine
    end
    if mine.count >= most then
        return math.ceil((mine.over - now) / 60)
    end
    mine.count = mine.count + 1
    return nil
end

local function write(player, pack, satang, channel)
    local identifier = player.identifier
    local there = Till.order(identifier)
    if there == nil then
        return "try_later"
    elseif there then
        return "order_there"
    end
    local waits = call(Config.DatabaseOrders, identifier, REVIEW, 100)
    if not waits then
        return "try_later"
    elseif #waits >= (math.tointeger(tonumber(Config.Topup.reviews)) or 3) then
        return "order_reviews"
    end
    if pack then
        local left, seconds = Till.left(pack, identifier, player.job)
        --@ What the staff still looks at may count as well
        for _, wait in ipairs(left and left > 0 and waits or {}) do
            left = left - (wait.package == pack.name and 1 or 0)
            if left < 1 then
                return "order_reviews"
            end
        end
        if left and left < 1 then
            if (seconds or 0) > 0 then
                return "package_again", math.ceil(seconds / 60)
            end
            return "package_over"
        end
    end
    local quote = Till.quote(pack, satang, channel, identifier)
    if quote.amount < channel.least or quote.amount > channel.most then
        return "channel_amount"
    end
    local minutes = spend(starts, identifier, Config.Topup.orders, 10, 60)
    if minutes then
        return "order_tries", minutes
    end
    local rows = {}
    for i, thing in ipairs(quote.things) do
        rows[i] = { prize = thing, count = thing.count }
    end
    local things = Rules.merge(rows)
    local order = {
        identifier = identifier, name = cut(player.name(), 60), package = pack and pack.name, channel = channel.name, amount = quote.amount, points = quote.points,
        bonus = quote.bonus, first = quote.first, things = #things > 0 and json.encode(things) or nil, status = OPEN, given = 0, created = os.time(),
    }
    local id, problem = call(Config.DatabaseAddOrder, order)
    if not id then
        Console.error("topup", "the order of %s could not be saved: %s", identifier, tostring(problem))
        return "try_later"
    end
    order.id = id
    current[identifier] = order
    local names = {}
    for i, promo in ipairs(quote.promos) do
        names[i] = promo.name
    end
    log("Order", order, ("wants to pay %s with %s"):format(baht(order.amount), channel.name), { Promotions = #names > 0 and table.concat(names, ", ") or nil })
    return nil
end

---@param packIndex integer 0 for an amount of their own
---@return string|nil why, any
function Till.create(player, packIndex, satang, channelIndex)
    local pack, channel = topup.packages[packIndex], topup.channels[channelIndex]
    if not topup.enable or not ready then
        return "topup_off"
    end
    if not channel or channel.kind == "link" or not Rules.isOpen(channel.open, os.time()) or channel.kind == "voucher" and Config.VoucherPhone == "" then
        return "channel_off"
    end
    if packIndex ~= 0 and not pack or pack and not Till.sells(player.source, pack) then
        return "package_off"
    end
    if not pack and (not topup.own or math.type(satang) ~= "integer" or satang < topup.own.least or satang > topup.own.most) then
        return "own_amount"
    end
    return lock(player.identifier, write, player, pack, satang, channel)
end

---@return string|nil why
function Till.cancel(identifier)
    return lock(identifier, function()
        local order = Till.order(identifier)
        if not order or move(order, OPEN, { status = OVER }) < 1 then
            return "try_later"
        end
        log("Order cancelled", order, "cancelled the order")
        return nil
    end)
end

--@ Counts a package that is paid. Nothing waits in here once Till.left was asked
---@return function undo
local function count(pack, identifier, job)
    local done = {}
    local function add(entry, name, value, since)
        done[#done + 1] = { entry, name }
        Counters.set(entry, name, value, since)
    end
    for _, limit in ipairs(pack.limits) do
        local entry = Counters.of(RavenLimits.owner(limit, identifier, job))
        if entry then
            local points, since = Counters.get(entry, limit.name)
            local used, from = RavenLimits.used(limit, points, since, os.time())
            add(entry, limit.name, used + 1, from)
        end
    end
    local mine = Counters.of(identifier)
    if mine and Counters.get(mine, "first:" .. pack.name) == 0 then
        add(mine, "first:" .. pack.name, 1, os.time())
    end
    return function()
        for _, one in ipairs(done) do
            local points, since = Counters.get(one[1], one[2])
            Counters.set(one[1], one[2], points - 1, since)
        end
    end
end

--@ The database has it, so it belongs to the player now
---@param add function|nil Adds the points to the ones in memory
local function finish(order, add)
    local identifier, total = order.identifier, order.points + order.bonus
    order.given, given[order.id] = 1, true
    giving[order.id] = nil
    if add then
        add()
    end
    Counters.flush()
    local things = thingsOf(order)
    if #things > 0 then
        local player = Config.FrameworkPlayerOf(identifier)
        local left = {}
        for _, thing in ipairs(things) do
            --@ Points and boxes of the shop need nobody to be here
            if player or thing.kind ~= "custom" or not Purse.add(identifier, thing.name, thing.count) then
                left[#left + 1] = thing
            end
        end
        Counters.flush()
        local rest = Prizes.deliver(player, identifier, left, "Top up " .. order.id, nil, true)
        if #rest > 0 then
            log("Waiting", order, "did not get all of it, it waits for them: " .. Prizes.describe(rest))
        end
    end
    Till.counted(identifier)
    Till.changed(identifier, order)
    RavenHooks.run("ToppedUp", identifier, { id = order.id, package = order.package, channel = order.channel, amount = order.received, points = total, things = things })
    return true
end

--@ Hands over what was paid for. The points are in the database together with the mark that they are given
---@return boolean given
function Till.give(order)
    if giving[order.id] or given[order.id] or order.given == 1 then
        return false
    end
    giving[order.id] = true
    local identifier, total = order.identifier, order.points + order.bonus
    --@ The database first: points a player could spend before that would be there twice when it fails
    local add = total > 0 and Purse.hold(identifier, topup.custom, total) or nil
    local done = false
    unsure[order.id] = nil
    if total == 0 or add then
        done = call(Config.DatabaseGiveOrder, order.id, identifier, "purse:" .. topup.custom, total, os.time()) == true
        if not done then
            local now = clean(call(Config.DatabaseOrder, order.id))
            done = now ~= nil and now.given == 1
            unsure[order.id] = not now and { order, add } or nil
        end
    end
    if not done then
        giving[order.id] = nil
        Console.error("topup", "order %d of %s is paid but could not be handed over, it is tried again", order.id, identifier)
        return false
    end
    return finish(order, add)
end

--@ What an order brings when another amount arrived
---@return table|nil out { points, bonus, things }, nil when it brings nothing
local function worth(order, received)
    local out = { points = order.points, bonus = order.bonus, things = order.things }
    if received < order.amount then
        out.things = nil
    end
    if received ~= order.amount then
        local more = math.floor((received - order.amount) * topup.rate / 100 + 0.000001)
        if not order.package then
            out.points, out.bonus = math.floor(received * topup.rate / 100 + 0.000001), order.bonus * received // order.amount
        elseif received > order.amount then
            out.points = order.points + more
        else
            out.points, out.bonus = math.floor(received * topup.rate / 100 + 0.000001), 0
        end
    end
    if order.first > 0 and out.bonus >= order.first then
        local entry = Counters.of(order.identifier)
        if entry and Counters.get(entry, "first:" .. order.package) > 0 then
            out.bonus = out.bonus - order.first
        end
    end
    return (out.points + out.bonus > 0 or out.things) and out or nil
end

--@ Another order with this number
local function clash(ref, id)
    local ok, other = pcall(Config.DatabaseOrderOf, ref)
    return ok and other and tonumber(other.id) ~= id and other or nil
end

---@param slip table { received, ref, sender, note }
---@return string|nil why
local function pay(order, from, slip, by)
    local player = Config.FrameworkPlayerOf(order.identifier)
    local pack, job = order.package and slip.received >= order.amount and topup.package[order.package] or nil, player and player.job
    --@ Loads the counters. From the second time on nothing waits until the package is counted, so two orders never share the last one
    Counters.of(order.identifier)
    if pack then
        Till.left(pack, order.identifier, job)
    end
    local over = pack ~= nil and not by and (Till.left(pack, order.identifier, job) or 1) < 1
    local out = worth(order, slip.received)
    if not out or over or slip.received ~= order.amount and topup.mismatch == "review" and not by then
        local note = over and "the package was sold as often as it can be meanwhile" or "another amount"
        if move(order, from, { status = REVIEW, ref = slip.ref, received = slip.received, sender = slip.sender, note = note, byhand = slip.byhand }) < 1 then
            return clash(slip.ref, order.id) and "slip_used" or "try_later"
        end
        redeemed[order.id] = nil
        log("Review", order, ("sent %s for a price of %s, the staff decides"):format(baht(slip.received), baht(order.amount)))
        RavenHooks.run("OrderWaits", order.identifier, order)
        return "slip_review"
    end
    local note = slip.note
    if slip.received ~= order.amount then
        note = ("%s, %s was the price"):format(note or "another amount", baht(order.amount))
    end
    local undo = pack and count(pack, order.identifier, job)
    local rows, problem = move(order, from, {
        status = PAID, ref = slip.ref, received = slip.received, points = out.points, bonus = out.bonus, things = out.things or false, sender = slip.sender, note = note, paid = os.time(), byhand = slip.byhand,
    })
    if rows < 1 then
        if undo then
            undo()
        end
        if problem and clash(slip.ref, order.id) then
            return "slip_used"
        end
        Console.error("topup", "order %d of %s could not be paid with %s: %s", order.id, order.identifier, baht(slip.received), problem or "its status changed")
        return "try_later"
    end
    redeemed[order.id] = nil
    --@ The limit has to be there after a crash as well
    Counters.flush()
    --@ A part of the package is not the package, it can be bought again
    if order.package and slip.received < order.amount then
        order.package = nil
    end
    log("Top up", order, ("paid %s with %s and gets %d points"):format(baht(slip.received), order.channel, out.points + out.bonus), { Service = slip.service, Bank = slip.bank, By = by })
    Till.give(order)
    return nil
end

local function used(order, ref)
    local other = clash(ref, order.id)
    if other and other.identifier ~= order.identifier then
        local player = Config.FrameworkFlag and Config.FrameworkPlayerOf(order.identifier)
        local text = ("sent the slip %s, it was used by %s"):format(ref, other.identifier)
        if not player or not Config.FrameworkFlag(player.source, text) then
            Console.cheat("topup", "%s (%s) %s", order.name, order.identifier, text)
        end
    end
    return other ~= nil
end

--@ The order goes back to the player, who can try another one
local function back(order, why, detail, more)
    move(order, CHECKING, { status = OPEN, ref = false, proof = false })
    more = more or {}
    more.Why, more.Detail = why, detail
    log("Slip refused", order, "sent something that does not pay for the order", more)
    return why
end

---@param got table|nil { amount, sender } when a service could read the slip
local function review(order, ref, proof, note, got)
    local twin = proof and call(Config.DatabaseProofOf, proof, order.id)
    if twin then
        note = ("order %d came with the same proof, %s"):format(twin, note)
    end
    local rows, problem = move(order, CHECKING, { status = REVIEW, ref = ref, proof = proof, note = note, received = got and got.amount, sender = got and cut(got.sender, 100) })
    if rows < 1 then
        if problem and ref and clash(ref, order.id) then
            return back(order, "slip_used")
        end
        return "try_later"
    end
    log("Review", order, "waits for the staff", { Proof = proof })
    RavenHooks.run("OrderWaits", order.identifier, order)
    return "slip_review"
end

local function voucher(order, hash)
    if Config.VoucherPhone == "" then
        return "channel_off"
    end
    local ref = "gift:" .. hash
    if used(order, ref) then
        return "gift_used"
    end
    --@ The number is there before the money moves, so one link is never used twice
    local rows = move(order, OPEN, { status = CHECKING, ref = ref, proof = hash })
    if rows < 1 then
        return "try_later"
    end
    local ok, amount, why, detail = pcall(Config.RedeemVoucher, hash)
    if not ok then
        amount, why, detail = nil, "review", tostring(amount)
    end
    if math.type(amount) == "integer" and amount > 0 then
        --@ The link is used up now, so the amount must not get lost
        redeemed[order.id] = amount
        log("Gift link", order, "sent a gift link with " .. baht(amount), { Amount = baht(amount) })
        return pay(order, CHECKING, { received = amount, ref = ref, note = "gift link" })
    elseif why == "review" then
        return review(order, ref, hash, "it is not clear whether the money of the gift link arrived: " .. tostring(detail))
    end
    return back(order, why or "slip_error", detail)
end

local function slip(order, channel, kind, text)
    local number = kind == 1 and Topup.reference(text) or nil
    local ref = number and "slip:" .. number or nil
    if ref and used(order, ref) then
        log("Slip refused", order, "sent a slip that was used before", { Why = "slip_used", Slip = ref })
        return "slip_used"
    end
    if move(order, OPEN, { status = CHECKING }) < 1 then
        return "try_later"
    end
    local service = (Config.SlipServices or {})[Config.SlipService]
    if not service then
        Console.error("topup", "there is no slip service %s in config.payment.server.lua, the staff has to look", tostring(Config.SlipService))
        return review(order, ref, text, "no slip service")
    end
    local ok, got, why, detail = pcall(service, channel, { payload = kind == 1 and text or nil, url = kind == 2 and text or nil })
    if not ok then
        got, why, detail = nil, "slip_error", tostring(got)
    end
    if type(got) ~= "table" then
        if why == "review" then
            return review(order, ref, text, "looked at by the staff")
        elseif why == "slip_used" and Config.SlipShared and ref then
            return review(order, ref, text, SEEN)
        end
        if why == "slip_error" or why == nil then
            Console.warning("topup", "the slip service %s could not look at a slip of %s: %s", Config.SlipService, order.identifier, tostring(detail))
        end
        return back(order, why or "slip_error", detail, { Service = Config.SlipService, Slip = ref })
    end
    local more = { Service = Config.SlipService, Slip = got.ref, Amount = baht(got.amount), Account = got.account or got.proxy, Names = table.concat(got.names or {}, ", "), Bank = got.bank, Sender = got.sender }
    why = Topup.judge(topup, order, channel, got, tonumber(Config.Topup.slack) or 600)
    if why then
        return back(order, why, nil, more)
    end
    ref = "slip:" .. got.ref
    if used(order, ref) then
        return back(order, "slip_used", nil, more)
    end
    --@ An answer that got lost looks the same as a slip that was used in another shop
    if got.used then
        return review(order, ref, text, SEEN, got)
    end
    local sure, twin = pcall(Config.DatabaseByHand, got.amount, got.time - (tonumber(Config.Topup.slack) or 600))
    if not sure then
        return back(order, "try_later", tostring(twin), more)
    elseif twin then
        return review(order, ref, text, ("order %d over the same money was accepted by hand, this may be the same transfer"):format(twin), got)
    end
    why = pay(order, CHECKING, { received = got.amount, ref = ref, sender = cut(got.sender, 100), bank = got.bank, service = Config.SlipService })
    if (why == "slip_used" or why == "try_later") and order.status == CHECKING then
        return back(order, why, nil, more)
    end
    return why
end

--@ kind is 1 for the text of the QR code on a slip, 2 for a link to a picture of it, 3 for a gift link
---@return string|nil why nil when it is paid, "slip_review" when the staff decides
function Till.proof(identifier, kind, text)
    if not topup.enable then
        return "topup_off"
    end
    return lock(identifier, function()
        local order = Till.order(identifier)
        if not order then
            return order == nil and "try_later" or "order_gone"
        end
        local channel = topup.channel[order.channel]
        --@ The database was away the last time. Nothing else can be on its way, the lock is ours
        if order.status == CHECKING then
            if redeemed[order.id] then
                return pay(order, CHECKING, { received = redeemed[order.id], ref = order.ref, note = "gift link" })
            end
            move(order, CHECKING, { status = order.ref and REVIEW or OPEN })
        end
        if order.status == REVIEW then
            return "slip_review"
        elseif order.status ~= OPEN then
            return "busy"
        elseif not channel then
            return "channel_off"
        elseif (channel.kind == "voucher") ~= (kind == 3) or not channel.slip and kind ~= 3 then
            return "slip_bad"
        end
        text = Topup.proof(kind, text)
        if not text then
            return kind == 3 and "gift_bad" or kind == 2 and "slip_link" or "slip_bad"
        end
        local minutes = spend(checks, identifier, Config.Topup.checks, 8, 30)
        if minutes then
            return "slip_tries", minutes
        end
        if kind == 3 then
            return voucher(order, text)
        end
        return slip(order, channel, kind, text)
    end)
end

--@ What the staff, a web shop or another script says about an order that is not finished
---@param satang integer|nil What really arrived
---@return string|nil why
function Till.decide(id, yes, by, satang, ref)
    local order = clean(call(Config.DatabaseOrder, id))
    if not order then
        return "there is no order " .. tostring(id)
    end
    local why = lock(order.identifier, function()
        local mine = current[order.identifier]
        order = mine and mine.id == id and mine or order
        local from = order.status
        --@ One that is checked got stuck, the lock is ours
        if from == PAID or from == OVER and not yes then
            return ("order %d is %s"):format(id, NAMES[from])
        end
        if yes then
            satang = satang or redeemed[id] or order.received
            if not satang and order.ref and order.ref:find("^gift:") then
                return "say how much the gift link brought"
            end
            return pay(order, from, { received = satang or order.amount, ref = ref or order.ref or "staff:" .. id, byhand = (ref or not order.ref or order.byhand == 1) and 1 or 0, sender = order.sender, note = "accepted by " .. by }, by)
        end
        if move(order, from, { status = REFUSED, note = "refused by " .. by }) < 1 then
            return "try_later"
        end
        log("Order refused", order, "did not get what they ordered", { By = by })
        return nil
    end)
    Till.decided(order.identifier)
    return why
end

--@ A package that was paid somewhere else, for example in a web shop
---@param who number|string A player id, or an identifier of somebody who may not be here
---@param ref string|nil The number of the payment there. The same one never counts twice
---@return integer|nil id, string|nil why
function Till.grant(who, packName, ref, by, channel)
    local pack, identifier = topup.package[packName], Purse.identifier(who)
    if not ready or not identifier or not pack or Till.off[pack] then
        return nil, not ready and "try_later" or not identifier and "there is no such player" or "there is no package " .. tostring(packName)
    end
    ref = ref ~= nil and cut("web:" .. tostring(ref), 100) or nil
    if ref and clash(ref) then
        return nil, "this payment was used before"
    end
    local known, there = pcall(Config.DatabaseKnows, identifier)
    if not known or not there then
        return nil, "there is no such player"
    end
    local player = Config.FrameworkPlayerOf(identifier)
    local quote = Till.quote(pack, nil, nil, identifier)
    local rows = {}
    for i, thing in ipairs(quote.things) do
        rows[i] = { prize = thing, count = thing.count }
    end
    local things = Rules.merge(rows)
    --@ Until it is paid it is one for the staff, so a crash in between does not lose it
    local order = {
        identifier = identifier, name = cut(player and player.name() or identifier, 60), package = pack.name, channel = channel or "web", amount = quote.amount, points = quote.points,
        bonus = quote.bonus, first = quote.first, things = #things > 0 and json.encode(things) or nil, status = REVIEW, given = 0, created = os.time(),
    }
    local id = call(Config.DatabaseAddOrder, order)
    if not id then
        return nil, "try_later"
    end
    order.id = id
    local why = pay(order, REVIEW, { received = quote.amount, ref = ref, note = "from " .. by }, by)
    if why then
        move(order, REVIEW, { status = REFUSED, note = why })
        return nil, why
    end
    return id
end

--@ { id, package, channel, amount, points and bonus, status, created }, the newest first
function Till.history(identifier, rows)
    local out = {}
    for i, order in ipairs(ready and call(Config.DatabaseOrders, identifier, nil, rows) or {}) do
        clean(order)
        out[i] = { order.id, order.package or 0, order.channel, order.received or order.amount, order.points + order.bonus, order.status, order.created }
    end
    return out
end

--@ Orders for the staff
function Till.waiting(rows)
    local out = call(Config.DatabaseOrders, nil, REVIEW, rows) or {}
    for _, order in ipairs(out) do
        clean(order)
    end
    return out
end

--@ Asks again whether the database handed something over
local function settle()
    local ids = {}
    for id in pairs(unsure) do
        ids[#ids + 1] = id
    end
    for _, id in ipairs(ids) do
        local now, one = clean(call(Config.DatabaseOrder, id)), unsure[id]
        if now and one then
            unsure[id] = nil
            if now.given == 1 and not given[id] then
                finish(one[1], one[2])
            end
        end
    end
end

local function owed()
    for _, row in ipairs(call(Config.DatabaseOwedOrders) or {}) do
        --@ The ones before it took a while
        local order = clean(call(Config.DatabaseOrder, row.id))
        if order and order.status == PAID and order.given == 0 then
            Till.give(order)
        end
    end
end

local function unwritten()
    local ids = {}
    for id in pairs(redeemed) do
        ids[#ids + 1] = id
    end
    for _, id in ipairs(ids) do
        local order = clean(call(Config.DatabaseOrder, id))
        if order and order.status == CHECKING and redeemed[id] then
            lock(order.identifier, pay, order, CHECKING, { received = redeemed[id], ref = order.ref, note = "gift link" })
        elseif order then
            redeemed[id] = nil
        end
    end
end

local function tidy()
    local now = os.time()
    for _, list in ipairs({ checks, starts }) do
        for identifier, mine in pairs(list) do
            if now >= mine.over then
                list[identifier] = nil
            end
        end
    end
end

function Till.start(book)
    topup = book.topup
    Config.DatabaseReady(function()
        local ok, err = pcall(function()
            Config.DatabaseCreateOrders()
            Config.DatabaseFreeOrders()
        end)
        if not ok then
            return Console.error("topup", "the table could not be made, nobody can top up: %s", tostring(err))
        end
        ready = true
    end)
    CreateThread(function()
        while true do
            Wait(ASK_MS)
            local fine, err = pcall(settle)
            if not fine then
                Console.error("topup", "a hand over could not be finished: %s", tostring(err))
            end
        end
    end)
    CreateThread(function()
        --@ The points need the counters, and things need the list of the items
        while not ready or not next(Prizes.items) or not Counters.of("#server") do
            Wait(500)
        end
        while true do
            call(Config.DatabaseLateOrders, os.time() - topup.days * 86400)
            for _, run in ipairs({ unwritten, owed, tidy }) do
                local fine, err = pcall(run)
                if not fine then
                    Console.error("topup", "the hourly work stopped: %s", tostring(err))
                end
            end
            Wait(HOUR_MS)
        end
    end)
end

--@ Whether somebody waits for a slip service right now
function Till.busy(identifier)
    return busy[identifier] == true
end
