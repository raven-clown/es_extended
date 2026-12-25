--@ For other scripts. A place is the name out of config.places.lua. Exports that change something answer true, or false and a key of
--@ config.locale.lua that says why not

local Desk, Places, Goods, Price, Stock = MarketDesk, MarketPlaces, MarketGoods, MarketPrice, MarketStock
local book <const> = Stock.book

local WAYS <const> = { cash = Price.CASH, bank = Price.BANK }
local TO <const> = { gang = Goods.GANG, buyer = Goods.BUYER }

--@ Opens the popup of a place from anywhere. Job, duty and gang still count
---@param place string
---@return boolean opened, string|nil why
exports("open", function(player, place)
    local found = book.byName[place]
    if not found then
        return false, "not_here"
    end
    return Desk.open(tonumber(player), found, true)
end)

---@return boolean closed
exports("close", function(player)
    return Desk.close(tonumber(player), true)
end)

---@return string|false place
exports("isOpen", function(player)
    return Desk.at(tonumber(player)) or false
end)

---@return table[] places { { name, popup, goods, label, points }, ... }
exports("getPlaces", function()
    local out = {}
    for i, place in ipairs(book.list) do
        out[i] = { name = place.name, popup = place.popup, goods = place.shop and place.shop.name, label = place.label, points = place.points }
    end
    return out
end)

--@ What a place sells. n is what buy takes
---@param place string
---@return table[]|nil goods { { n, kind, name, label, count, price, max, category, level, to }, ... }, nil when it sells nothing
exports("getGoods", function(place)
    local found = book.byName[place]
    if not found or not found.shop then
        return nil
    end
    local out = {}
    for _, good in ipairs(found.shop.goods) do
        if Stock.has(good) then
            out[#out + 1] = {
                n = good.n, kind = Goods.KINDS[good.kind], name = good.name, label = good.label, count = good.count, price = good.price, max = good.max, category = good.category,
                level = good.level, to = good.to,
            }
        end
    end
    return out
end)

--@ Buys for a player who is here, from anywhere. Everything else counts as if they did it themself
---@param place string
---@param n integer of getGoods
---@param times integer|nil 1 when left out
---@param options table|nil { pay = "cash" or "bank", gang = the id of a gang, to = "gang" or "buyer" for a vehicle }
---@return boolean bought, string|nil why
exports("buy", function(player, place, n, times, options)
    local found = book.byName[place]
    options = type(options) == "table" and options or {}
    if not found then
        return false, "not_here"
    end
    local done, why = Desk.buy(tonumber(player), found, n, times or 1, { way = WAYS[options.pay or "cash"], gang = options.gang, to = TO[options.to] }, true)
    return done, why
end)

--@ Several goods of a shop for money at once, all of them or nothing
---@param place string
---@param goods table[] { { n = 1, times = 2 }, ... }, every n once
---@param pay string|nil "cash" or "bank", cash when left out
---@return boolean bought, string|nil why
exports("buyCart", function(player, place, goods, pay)
    local found, lines = book.byName[place], {}
    if not found or found.popup ~= "shop" then
        return false, "not_here"
    end
    for i, line in ipairs(type(goods) == "table" and goods or {}) do
        lines[i] = { n = type(line) == "table" and line.n or false, times = type(line) == "table" and line.times or 1 }
    end
    local done, why = Desk.cart(tonumber(player), found, MarketCart.pack(lines), WAYS[pay or "cash"], true)
    return done, why
end)

--@ Whether a player could use a place now, without the distance
---@return boolean may, string|nil why
exports("mayUse", function(player, place)
    local found = book.byName[place]
    if not found then
        return false, "not_here"
    end
    return Desk.may(tonumber(player), found)
end)
