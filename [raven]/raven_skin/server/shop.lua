SkinShop = {}

--@ Works out what a change is, what it costs and who may have it. The client only says how the character should look

local Shop, Parts, Stock, Closet, Wire = SkinShop, SkinParts, SkinStock, SkinCloset, SkinWire
local accounts <const> = { [Wire.CASH] = Config.Pay.cash, [Wire.BANK] = Config.Pay.bank }

--@ Shops that change the sex have every piece looked at again, the same number is something else there
---@return table|nil found { changes, parts, price }, string|nil why, any extra
function Shop.read(player, shop, wanted)
    local skin = Config.FrameworkSkin(player.source)
    if not skin then
        return nil, "offline"
    end
    local changes, parts = Parts.changes(skin, wanted)
    if #parts == 0 then
        return nil, "nothing_changed"
    end
    local after = {}
    for key, value in pairs(skin) do
        after[key] = value
    end
    for key, value in pairs(changes) do
        after[key] = value
    end
    local found = Stock.refuses(player, Parts.sex(after), after, changes.sex == nil and parts or nil)
    if found then
        return nil, "piece_locked", found.part.name
    end
    return { changes = changes, parts = parts, price = SkinBook.price(shop, parts) }
end

local function names(parts)
    local out = {}
    for i, part in ipairs(parts) do
        out[i] = part.name
    end
    return out
end

---@param shop table of the book
---@param wanted table<string, integer>
---@param way integer Wire.CASH or Wire.BANK
---@param again fun(): string|nil Why the player can not use this shop any more
---@return boolean done, string|nil why, any extra
function Shop.buy(playerId, shop, wanted, way, again)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    end
    local found, why, extra = Shop.read(player, shop, wanted)
    if not found then
        return false, why, extra
    end
    local account = found.price > 0 and (way == Wire.CASH and shop.pay.cash and accounts[way] or way == Wire.BANK and shop.pay.bank and accounts[way]) or nil
    if found.price > 0 and not account then
        return false, "no_pay"
    end
    local what = { shop = shop.name, parts = names(found.parts), changes = found.changes, price = found.price, account = account }
    local allowed
    allowed, why = RavenHooks.allow("WillBuy", playerId, what)
    if not allowed then
        return false, why or "refused"
    end
    local done
    done, why, extra = Closet.turn(player.identifier, function()
        --@ The hook, or a purchase before this one, took its time
        local no = again()
        if no then
            return false, no
        elseif Config.FrameworkLocked(playerId) then
            return false, "locked"
        end
        player = Config.FrameworkPlayer(playerId)
        if not player then
            return false, "offline"
        end
        local now, reason, more = Shop.read(player, shop, wanted)
        if not now then
            return false, reason, more
        elseif now.price ~= what.price then
            return false, "price_changed"
        end
        what.changes, what.parts = now.changes, names(now.parts)
        if now.price == 0 then
            return Closet.wear(player, now.changes)
        end
        local have = player.money(account)
        if not have then
            return false, "no_pay"
        elseif have < now.price then
            return false, way == Wire.CASH and "no_cash" or "no_bank", now.price - have
        end
        return Closet.buy(player, account, now.price, now.changes, ("Shop %s: %s"):format(shop.name, table.concat(what.parts, ", ")))
    end)
    if not done then
        return false, why, extra
    end
    local list = table.concat(what.parts, ", ")
    Config.FrameworkLog("Clothes bought", ("%s changed %s"):format(player.name(), list), playerId, {
        { name = "Shop", value = shop.name },
        { name = "Price", value = Config.Currency .. what.price },
        { name = "Paid from", value = account or "free" },
    }, { shop = shop.name, parts = list, price = what.price, account = account })
    TriggerEvent("raven_skin:bought", playerId, what)
    RavenHooks.run("Bought", playerId, what)
    return true
end

--@ The first look of a character. It is written even when nothing was changed, or the character would count as new again
---@return boolean done, string|nil why, any extra
function Shop.create(playerId, wanted, again)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    end
    local done, why, extra = Closet.turn(player.identifier, function()
        local skin = Config.FrameworkSkin(playerId)
        if not skin then
            return false, "offline"
        end
        local found, no, more = Shop.read(player, nil, wanted)
        if not found and no ~= "nothing_changed" then
            return false, no, more
        end
        return Closet.wear(player, found and found.changes or { sex = Parts.sex(skin) })
    end)
    if not done then
        return false, why, extra
    end
    Config.FrameworkLog("Character created", (again and "%s made their character again" or "%s made a character"):format(player.name()), playerId)
    TriggerEvent("raven_skin:created", playerId, again == true)
    RavenHooks.run("Created", playerId, again == true)
    return true
end

return Shop
