MarketShop = {}

--@ Shops for money. Money and goods are in the same row of the player and are saved together, so taking the one and giving the other
--@ without a wait in between is all it needs: a crash keeps both or none

local Shop, Goods, Price, Hands, Stock = MarketShop, MarketGoods, MarketPrice, MarketHands, MarketStock
local accounts <const> = Stock.book.money

---@param place table of the book
---@param way integer Price.CASH or Price.BANK
---@return boolean done, string|nil why, any extra
function Shop.buy(playerId, place, good, times, way)
    local account = way == Price.CASH and place.pay.cash and accounts.cash or way == Price.BANK and place.pay.bank and accounts.bank or nil
    if not account then
        return false, "no_pay"
    elseif not Stock.has(good) then
        return false, "no_goods"
    end
    times = Goods.times(good, times)
    if not times then
        return false, "bad_amount"
    end
    local count = good.count * times
    local total, tax = Price.total(good, times, way, place.tax)
    local what = {
        popup = "shop", place = place.name, shop = place.shop.name, kind = Goods.KINDS[good.kind], name = good.name, count = count, price = total, tax = tax, account = account,
    }
    local allowed, why = RavenHooks.allow("WillBuy", playerId, what)
    if not allowed then
        return false, why or "refused"
    elseif Config.FrameworkLocked(playerId) then
        return false, "locked"
    end

    --@ From here on nothing waits
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    elseif good.jobs and not RavenThings.jobOk(good.jobs, player.job, player.grade) then
        return false, "not_for_job"
    end
    local have = player.money(account)
    if not have then
        return false, "no_pay"
    end
    local missing = Price.missing(have, total)
    if missing > 0 then
        return false, way == Price.CASH and "no_cash" or "no_bank", missing
    end
    why = player.fits(good, count)
    if why then
        return false, why
    end
    local reason = ("Shop %s: %d %s"):format(place.shop.name, count, good.name)
    if not Hands.pay(player, account, total, reason) then
        return false, "failed"
    end
    if not Hands.give(player, good, count, reason) then
        Hands.back(player, account, total, reason)
        return false, "not_handed"
    end

    Config.FrameworkLog("Bought", ("%s bought %d %s"):format(player.name(), count, good.name), playerId, {
        { name = "Shop", value = place.shop.label },
        { name = "Price", value = Config.Currency .. total },
        { name = "Paid from", value = account },
    }, { shop = place.shop.name, place = place.name, thing = good.name, kind = what.kind, count = count, price = total, tax = tax, account = account })
    TriggerEvent("raven_market:bought", playerId, what)
    RavenHooks.run("Bought", playerId, what)
    return true
end

return Shop
