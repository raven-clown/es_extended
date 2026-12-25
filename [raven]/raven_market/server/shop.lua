MarketShop = {}

--@ Shops for money. Money and goods are in the same row of the player and are saved together, so taking the one and giving the others
--@ without a wait in between is all it needs: a crash keeps the whole cart or nothing of it

local Shop, Goods, Price, Hands, Stock = MarketShop, MarketGoods, MarketPrice, MarketHands, MarketStock
local accounts <const> = Stock.book.money
local REASON_MOST <const> = 120

---@param place table of the book
---@param lines table[] { { good, times }, ... } of MarketCart
---@param way integer Price.CASH or Price.BANK
---@param again fun(): string|nil Why the player can not use this place any more
---@return boolean done, string|nil why, any extra
function Shop.buy(playerId, place, lines, way, again)
    local account = way == Price.CASH and place.pay.cash and accounts.cash or way == Price.BANK and place.pay.bank and accounts.bank or nil
    if not account then
        return false, "no_pay"
    end
    local things, goods, words, sum = {}, {}, {}, 0
    for i, line in ipairs(lines) do
        local good, times = line.good, Goods.times(line.good, line.times)
        if not Stock.has(good) then
            return false, "no_goods"
        elseif not times then
            return false, "bad_amount"
        end
        local count, price = good.count * times, good.price * times
        things[i] = { kind = good.kind, name = good.name, count = count, ammo = good.ammo }
        goods[i] = { kind = Goods.KINDS[good.kind], name = good.name, count = count, price = price }
        words[i] = ("%d %s"):format(count, good.name)
        sum = sum + price
    end
    if #things == 0 then
        return false, "bad_amount"
    end
    local total, tax = Price.total(sum, way, place.tax)
    local what = { popup = "shop", place = place.name, shop = place.shop.name, goods = goods, price = total, tax = tax, account = account }
    local asked = GetGameTimer()
    local allowed, why = RavenHooks.allow("WillBuy", playerId, what)
    if not allowed then
        return false, why or "refused"
    end
    --@ The hook took its time
    why = GetGameTimer() ~= asked and again() or nil
    if why then
        return false, why
    elseif Config.FrameworkLocked(playerId) then
        return false, "locked"
    end

    --@ From here on nothing waits
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    end
    for _, line in ipairs(lines) do
        if line.good.jobs and not RavenThings.jobOk(line.good.jobs, player.job, player.grade) then
            return false, "not_for_job"
        end
    end
    local have = player.money(account)
    if not have then
        return false, "no_pay"
    end
    local missing = Price.missing(have, total)
    if missing > 0 then
        return false, way == Price.CASH and "no_cash" or "no_bank", missing
    end
    why = player.fits(things)
    if why then
        return false, why
    end
    local list = table.concat(words, ", ")
    local reason = ("Shop %s: %s"):format(place.shop.name, list):sub(1, REASON_MOST)
    if not Hands.pay(player, account, total, reason) then
        return false, "failed"
    end
    if not Hands.give(player, things, "Shop " .. place.shop.name) then
        Hands.back(player, account, total, reason)
        return false, "not_handed"
    end

    Config.FrameworkLog("Bought", ("%s bought %s"):format(player.name(), list), playerId, {
        { name = "Shop", value = place.shop.label },
        { name = "Price", value = Config.Currency .. total },
        { name = "Paid from", value = account },
    }, { shop = place.shop.name, place = place.name, goods = list, price = total, tax = tax, account = account })
    TriggerEvent("raven_market:bought", playerId, what)
    RavenHooks.run("Bought", playerId, what)
    return true
end

return Shop
