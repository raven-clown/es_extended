PhoneShops = {}

--@ Shops of players: the code of an account pinned to a place. Where one is, how long and for which account is decided here.
--@ The money goes through the bank like every other payment, nothing is kept here

local Shops = PhoneShops
local Bank, People, Shop, Text, Money = PhoneBank, PhonePeople, PhoneShop, PhoneText, PhoneMoney
local S <const>, F <const> = Config.Shops, Config.Features
--@ Who chose a place or looks at the page for paying walks a little meanwhile
local SLACK <const> = 2.0

local changes = PhoneQuota.new(S.changes, 3600000)
--@ { [id] = shop }, a shop is { id, uid, account, name, price, x, y, z, till }. In the grid it is from the moment somebody pins it
local byId, grid = {}, nil
--@ Payments on their way and those that went through: { [uid:ref] = { at, id, from, amount, note, shop = as it was, paid } }.
--@ One that is sent again is the same payment, whatever became of the shop or of the player meanwhile
local orders = {}
local ORDER_MS <const> = 2 * 3600000

local ASK = {}
Shops.ASK = ASK

function Shops.enabled()
    return F.shops == true and F.transfer and Bank.enabled() and grid ~= nil
end

--@ The database gives large numbers back with a fraction
local function int(value)
    return math.tointeger(tonumber(value))
end

local function live(shop)
    return shop ~= nil and shop.id ~= nil and os.time() < shop.till
end

--@ For hooks and other resources
local function view(shop)
    return {
        id = shop.id, uid = shop.uid, account = shop.account, name = shop.name, price = shop.price, coords = { x = shop.x, y = shop.y, z = shop.z }, till = shop.till,
    }
end

local function forget(shop, why)
    grid.remove(shop)
    if shop.id and byId[shop.id] then
        byId[shop.id] = nil
        RavenHooks.run("ShopGone", view(shop), why)
    end
end

local function mine(uid)
    local out = {}
    for _, shop in pairs(byId) do
        if shop.uid == uid and live(shop) then
            out[#out + 1] = shop
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

local function ruleOf(person)
    local job, grade = Config.FrameworkJob(person.source)
    return Shop.rule(S, job, grade or 0, Config.FrameworkGroup(person.source))
end

local function row(shop)
    return { shop.id, shop.name, shop.account, shop.price or false, math.max(0, shop.till - os.time()) }
end

local function own(person, id)
    local shop = byId[math.type(id) == "integer" and id or 0]
    return live(shop) and shop.uid == person.uid and shop or nil
end

--@ What is on the sign, whatever a page sends
---@return table|nil card { name, account, price }, string|nil why
local function read(person, name, number, price)
    name = Text.clean(name, S.name)
    if not name or name == "" then
        return nil, "shop_name"
    end
    if price and not Money.amount(price) then
        return nil, "bank_bad_amount"
    end
    local account, why, bank = Bank.owned(person, number)
    if not account then
        return nil, why
    end
    if bank.typed == false then
        --@ The bank takes no payments to the number of an account
        return nil, "bank_refused"
    end
    return { name = name, account = tostring(account.number), price = price and Money.amount(price) or nil }
end

local function asked(person, card, x, y, z, id)
    local allowed, why = RavenHooks.allow("WillPinShop", person.source, { id = id, name = card.name, account = card.account, price = card.price, coords = { x = x, y = y, z = z } })
    return not allowed and (why or "shop_here") or nil
end

--@ The bank only tells whether somebody stands at a sign, not where it is. So nobody pins there, and nobody pays a shop there either:
--@ one that was pinned towards a sign from just outside of it takes no money from people who are at the sign
local function atSign(person)
    return S.signs and Config.BankReady() and Config.BankShop(person.source) ~= nil
end

--@ Nothing in here waits, so two players can not take the same place at once
---@return string|nil why
local function blocked(person, x, y, z, but)
    local ped = GetPlayerPed(person.source)
    if ped == 0 or Shop.far(GetEntityCoords(ped), x, y, z) > S.reach + SLACK then
        return "shop_far"
    end
    if GetPlayerRoutingBucket(person.source) ~= 0 then
        return "shop_here"
    end
    for _, zone in ipairs(S.closed or {}) do
        if Shop.far(zone, x, y, z) <= zone.radius then
            return "shop_here"
        end
    end
    for _, found in ipairs(grid.near({ x = x, y = y, z = z }, S.apart)) do
        if found[1] ~= but and (found[1].id == nil or live(found[1])) then
            return "shop_close"
        end
    end
    if changes.full(person.uid, GetGameTimer()) then
        return "shop_many"
    end
end

local function log(title, person, shop, by, fields)
    local all = {
        { name = "Number", value = tostring(shop.id) }, { name = "Account", value = shop.account }, { name = "Price", value = tostring(shop.price or "any") },
        { name = "Place", value = ("%.1f, %.1f, %.1f"):format(shop.x, shop.y, shop.z) },
    }
    for _, field in ipairs(fields or {}) do
        all[#all + 1] = field
    end
    Config.FrameworkLog(title, shop.name, by or person.identifier, all, { shop = shop.id, owner = shop.uid, account = shop.account, price = shop.price })
end

--@ Everything for the page of the owner
function ASK.mine(person)
    local most, hours = ruleOf(person)
    local rows = {}
    for i, shop in ipairs(mine(person.uid)) do
        rows[i] = row(shop)
    end
    return { most, hours, rows }
end

---@param price integer|false false: whoever pays types the amount
function ASK.put(person, x, y, z, name, number, price, hours)
    if not Shop.isSpot(x, y, z) then
        return false, "shop_far"
    end
    local card, why = read(person, name, number, price)
    if not card then
        return false, why
    end
    local most, choices = ruleOf(person)
    local known = false
    for _, hour in ipairs(choices) do
        known = known or hour == hours
    end
    if not known then
        return false, "failed"
    end
    if #mine(person.uid) >= most then
        return false, "shop_most", most
    end
    if atSign(person) then
        return false, "shop_sign"
    end
    why = asked(person, card, x, y, z) or blocked(person, x, y, z)
    if why then
        return false, why
    end
    changes.add(person.uid, GetGameTimer())
    local shop = { uid = person.uid, account = card.account, name = card.name, price = card.price, x = x, y = y, z = z, till = os.time() + hours * 3600 }
    grid.add(shop)
    local ok, id = pcall(Config.DatabaseAddShop, shop)
    id = ok and int(id) or nil
    if not id then
        grid.remove(shop)
        return false, "failed"
    end
    shop.id, byId[id] = id, shop
    log("Shop pinned", person, shop, nil, { { name = "Hours", value = tostring(hours) } })
    RavenHooks.run("ShopPinned", person.source, view(shop))
    return row(shop)
end

--@ All or nothing: what the database did not take is not there either
local function save(shop, now)
    local before = {}
    for _, key in ipairs({ "account", "name", "price", "x", "y", "z" }) do
        before[key], shop[key] = shop[key], now[key]
    end
    grid.add(shop)
    local ok, changed = pcall(Config.DatabaseSaveShop, shop)
    if ok and changed then
        return true
    end
    for _, key in ipairs({ "account", "name", "price", "x", "y", "z" }) do
        shop[key] = before[key]
    end
    if byId[shop.id] == shop then
        grid.add(shop)
    end
    return false
end

function ASK.change(person, id, name, number, price)
    local card, why = read(person, name, number, price)
    if not card then
        return false, why
    end
    local shop = own(person, id)
    if not shop then
        return false, "shop_gone"
    end
    why = asked(person, card, shop.x, shop.y, shop.z, id)
    if why then
        return false, why
    end
    if own(person, id) ~= shop then
        return false, "shop_gone"
    end
    if changes.full(person.uid, GetGameTimer()) then
        return false, "shop_many"
    end
    changes.add(person.uid, GetGameTimer())
    local was = ("%s, %s, %s"):format(shop.name, shop.account, shop.price or "any")
    if not save(shop, { account = card.account, name = card.name, price = card.price, x = shop.x, y = shop.y, z = shop.z }) then
        return false, "failed"
    end
    log("Shop changed", person, shop, nil, { { name = "Before", value = was } })
    return row(shop)
end

--@ The time goes on, moving does not start it again
function ASK.move(person, id, x, y, z)
    if not Shop.isSpot(x, y, z) then
        return false, "shop_far"
    end
    if atSign(person) then
        return false, "shop_sign"
    end
    local shop = own(person, id)
    if not shop then
        return false, "shop_gone"
    end
    local why = asked(person, shop, x, y, z, id) or own(person, id) ~= shop and "shop_gone" or blocked(person, x, y, z, shop)
    if why then
        return false, why
    end
    changes.add(person.uid, GetGameTimer())
    local was = ("%.1f, %.1f, %.1f"):format(shop.x, shop.y, shop.z)
    if not save(shop, { account = shop.account, name = shop.name, price = shop.price, x = x, y = y, z = z }) then
        return false, "failed"
    end
    log("Shop changed", person, shop, nil, { { name = "Before", value = was } })
    return row(shop)
end

function ASK.drop(person, id)
    local shop = own(person, id)
    if not shop then
        return false, "shop_gone"
    end
    if not pcall(Config.DatabaseDropShop, id) then
        return false, "failed"
    end
    forget(shop, "owner")
    log("Shop removed", person, shop)
    return true
end

--@ What somebody who scans sees: a dot for each shop around, and the name only of the ones close enough to pay
---@return table[] dots { { id, x, y, z, own, name, price }, ... }
function ASK.scan(person)
    local ped = GetPlayerPed(person.source)
    if ped == 0 or next(byId) == nil or GetPlayerRoutingBucket(person.source) ~= 0 then
        return {}
    end
    local around = grid.near(GetEntityCoords(ped), S.see, S.dots)
    local sign = around[1] and around[1][2] <= S.pay and atSign(person)
    local out = {}
    for _, found in ipairs(around) do
        local shop, far = found[1], found[2]
        if live(shop) then
            local close = far <= S.pay and not sign
            out[#out + 1] = { shop.id, shop.x, shop.y, shop.z, shop.uid == person.uid, close and shop.name or false, close and shop.price or false }
        end
    end
    return out
end

--@ Asked for every look and every payment: is it still there, is the player still there, is it still the price
---@return string|nil account, string|nil why, any extra
function Bank.shop(person, id, amount)
    if Shops.enabled() and atSign(person) then
        return nil, "shop_sign"
    end
    local shop = Shops.enabled() and byId[math.type(id) == "integer" and id or 0]
    if not live(shop or nil) then
        return nil, "shop_gone"
    end
    local ped = GetPlayerPed(person.source)
    if ped == 0 or GetPlayerRoutingBucket(person.source) ~= 0 or Shop.far(GetEntityCoords(ped), shop.x, shop.y, shop.z) > S.pay + SLACK then
        return nil, "shop_away"
    end
    if shop.price and amount and amount ~= shop.price then
        return nil, "shop_price", shop.price
    end
    return shop.account
end

--@ The bank does not know the account any more, so nobody can pay there
function Bank.lost(id)
    local shop = byId[id]
    if not shop then
        return
    end
    if not pcall(Config.DatabaseDropShop, id) then
        Console.error("database", "shop %d has no account any more and could not be deleted", id)
    end
    if byId[id] == shop then
        forget(shop, "account")
        log("Shop removed", nil, shop, "bank")
    end
end

---@param seen string The account the player was shown
---@return table|false value Like Bank.move, string|nil why, any extra
function Bank.order(person, from, id, amount, note, ref, seen)
    local key = ("%d:%s"):format(person.uid, ref)
    local order = orders[key]
    if order and (order.id ~= id or order.from ~= from or order.amount ~= amount) then
        return false, "bank_ref_used"
    end
    if not order then
        local account, why, extra = Bank.shop(person, id, amount)
        if not account then
            return false, why, extra
        end
        if seen ~= account then
            return false, "shop_changed"
        end
        --@ The owner reads in the history which shop it was
        order = { at = GetGameTimer(), id = id, from = from, amount = amount, note = note ~= "" and note or byId[id].name, shop = view(byId[id]) }
        orders[key] = order
    end
    local done, why, extra = Bank.move(person, from, order.shop.account, amount, order.note, ref)
    if done then
        if not order.paid then
            order.paid = true
            RavenHooks.run("ShopPaid", person.source, order.shop, amount, done[2], done[1])
        end
        return done
    end
    if why == "bank_database" then
        order.unsure = true
    elseif not order.paid and not (order.unsure and (why == "bank_not_ready" or why == "bank_not_here")) then
        orders[key] = nil
    end
    if why == "bank_bad_number" then
        Bank.lost(id)
        return false, "shop_gone"
    end
    return false, why, extra
end

---@param playerId integer|nil Only those of a player
function Shops.list(playerId)
    local person = playerId and People.known(playerId)
    if playerId and not person then
        return {}
    end
    local out = {}
    for _, shop in pairs(byId) do
        if live(shop) and (not person or shop.uid == person.uid) then
            out[#out + 1] = view(shop)
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

--@ The one a member of the staff stands at
function Shops.at(playerId)
    local ped = grid and GetPlayerPed(playerId) or 0
    for _, found in ipairs(ped ~= 0 and grid.near(GetEntityCoords(ped), S.pay + SLACK) or {}) do
        if live(found[1]) then
            return found[1].id
        end
    end
end

--@ For the staff, whoever it belongs to
function Shops.remove(id, by)
    local shop = byId[int(id) or 0]
    if not shop or not pcall(Config.DatabaseDropShop, shop.id) then
        return false
    end
    forget(shop, "staff")
    log("Shop removed", nil, shop, by)
    return true
end

function Shops.wiped(person)
    Config.DatabaseWipeShops(person.uid)
    for _, shop in ipairs(grid and mine(person.uid) or {}) do
        forget(shop, "owner")
        log("Shop removed", person, shop)
    end
end

--@ Those of before the last start
function Shops.start()
    if not F.shops then
        return
    end
    local wrong = Shop.problem(S)
    if wrong then
        return Console.error("config", "%s, players can not set up shops", wrong)
    end
    local all = Shop.grid(math.max(S.see, S.apart, S.pay + SLACK))
    for _, r in ipairs(Config.DatabaseShops(os.time())) do
        local shop = {
            id = int(r.id), uid = int(r.uid), account = tostring(r.account), name = r.name, price = Money.amount(int(r.price)), x = r.x + 0.0, y = r.y + 0.0, z = r.z + 0.0, till = int(r.till),
        }
        byId[shop.id] = shop
        all.add(shop)
    end
    grid = all
end

function Shops.tidy()
    changes.tidy(GetGameTimer())
    for key, order in pairs(orders) do
        if GetGameTimer() - order.at > ORDER_MS then
            orders[key] = nil
        end
    end
    local now, over = os.time(), false
    for _, shop in pairs(grid and byId or {}) do
        if now >= shop.till then
            over = true
            forget(shop, "time")
        end
    end
    if over then
        local ok, why = pcall(Config.DatabaseCleanShops, now, 1000)
        if not ok then
            Console.error("database", "shops that are over could not be deleted: %s", tostring(why))
        end
    end
end

for what, run in pairs(ASK) do
    ASK[what] = function(...)
        if not Shops.enabled() then
            return false, "failed"
        end
        return run(...)
    end
end

return Shops
