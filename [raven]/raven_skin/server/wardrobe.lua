SkinWardrobe = {}

--@ Outfits players keep, the slots for them, and sending one to somebody nearby

local Wardrobe, Parts, Stock, Closet, Wire = SkinWardrobe, SkinParts, SkinStock, SkinCloset, SkinWire
local rules <const> = Stock.book.wardrobe
local NAME_MOST <const> = 30
local accounts <const> = { [Wire.CASH] = Config.Pay.cash, [Wire.BANK] = Config.Pay.bank }

--@ { [identifier] = { outfit, ... } }, read once while the player is here
local kept = {}
--@ { [playerId] = { id, from, outfit } }, one question at a time for each player
local offers, offerId = {}, 0

---@return string|nil name Without control characters and spaces around it, nil when nothing is left or it is too long
function Wardrobe.name(raw)
    if type(raw) ~= "string" then
        return nil
    end
    local name = raw:gsub("%c", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local length = utf8.len(name)
    return length and length > 0 and length <= NAME_MOST and #name <= NAME_MOST * 4 and name or nil
end

---@return table[] outfits
function Wardrobe.list(identifier)
    local list = kept[identifier]
    if not list then
        list = {}
        for i, outfit in ipairs(Config.DatabaseOutfits(identifier)) do
            --@ Only what can be worn, whatever is in the table
            local clothes = {}
            for _, part in ipairs(Parts.outfit) do
                for _, row in ipairs(part.rows) do
                    local value = Parts.value(outfit.clothes, row.key)
                    clothes[row.key] = math.min(row.max, math.max(row.min, value))
                end
            end
            outfit.clothes = clothes
            list[i] = outfit
        end
        --@ Somebody who left while the database answered is not kept in memory
        if Config.FrameworkPlayerOf(identifier) then
            kept[identifier] = kept[identifier] or list
            list = kept[identifier]
        end
    end
    return list
end

local function find(identifier, id)
    for i, outfit in ipairs(Wardrobe.list(identifier)) do
        if outfit.id == id then
            return outfit, i
        end
    end
end

---@return integer slots, integer bought
function Wardrobe.slots(player)
    local bought = math.max(0, math.tointeger(tonumber(player.note().slots)) or 0)
    return math.min(math.max(rules.most, rules.slots), rules.slots + bought), bought
end

---@return table[] rows for the client
function Wardrobe.pack(player)
    local out = {}
    for i, outfit in ipairs(Wardrobe.list(player.identifier)) do
        out[i] = Wire.outfit.pack({ id = outfit.id, name = outfit.name, sex = outfit.sex, data = Parts.pack(outfit.clothes) })
    end
    return out
end

--@ Inside Closet.turn
local function add(player, name, sex, clothes)
    local list = Wardrobe.list(player.identifier)
    if #list >= Wardrobe.slots(player) then
        return false, "no_slot"
    end
    local outfit = { name = name, sex = sex, clothes = clothes }
    outfit.id = Config.DatabaseOutfitAdd(player.identifier, outfit)
    list[#list + 1] = outfit
    return true, outfit
end

---@return boolean done, string|table why_or_outfit
function Wardrobe.keep(playerId, name, sex, clothes)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    end
    return Closet.turn(player.identifier, add, player, name, sex, clothes)
end

--@ Keeps what the player owns and wears, a uniform on top of it is not theirs
---@return boolean done, string|table why_or_outfit
function Wardrobe.save(playerId, raw)
    local name = Wardrobe.name(raw)
    if not name then
        return false, "bad_name"
    end
    local skin = Config.FrameworkSkin(playerId)
    if not skin then
        return false, "offline"
    end
    local allowed, why = RavenHooks.allow("WillSave", playerId, name)
    if not allowed then
        return false, why or "refused"
    end
    return Wardrobe.keep(playerId, name, Parts.sex(skin), Parts.clothes(skin))
end

---@return boolean done, string|nil why
function Wardrobe.rename(playerId, id, raw)
    local player, name = Config.FrameworkPlayer(playerId), Wardrobe.name(raw)
    if not player or not name then
        return false, player and "bad_name" or "offline"
    end
    return Closet.turn(player.identifier, function()
        local outfit = find(player.identifier, id)
        if not outfit then
            return false, "no_outfit"
        end
        Config.DatabaseOutfitName(player.identifier, id, name)
        outfit.name = name
        return true
    end)
end

---@return boolean done, string|nil why
function Wardrobe.delete(playerId, id)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    end
    return Closet.turn(player.identifier, function()
        local outfit = find(player.identifier, id)
        if not outfit then
            return false, "no_outfit"
        end
        Config.DatabaseOutfitDrop(player.identifier, id)
        local _, place = find(player.identifier, id)
        if place then
            table.remove(Wardrobe.list(player.identifier), place)
        end
        return true
    end)
end

---@return table|nil found { part, piece, colour, lock }
function Wardrobe.shut(player, outfit)
    return Stock.refuses(player, outfit.sex, outfit.clothes, Parts.outfit)
end

---@return boolean done, string|nil why, any extra
function Wardrobe.wear(playerId, id)
    local player = Config.FrameworkPlayer(playerId)
    local outfit = player and find(player.identifier, id)
    if not outfit then
        return false, player and "no_outfit" or "offline"
    end
    local allowed, why = RavenHooks.allow("WillWear", playerId, id, outfit.name)
    if not allowed then
        return false, why or "refused"
    end
    local done, extra
    done, why, extra = Closet.turn(player.identifier, function()
        player = Config.FrameworkPlayer(playerId)
        local skin = player and Config.FrameworkSkin(playerId)
        outfit = player and find(player.identifier, id)
        if not skin or not outfit then
            return false, skin and "no_outfit" or "offline"
        elseif outfit.sex ~= Parts.sex(skin) then
            return false, "wrong_sex"
        end
        local found = Wardrobe.shut(player, outfit)
        if found then
            return false, "piece_locked", found.part.name
        end
        return Closet.wear(player, outfit.clothes)
    end)
    if done then
        TriggerEvent("raven_skin:worn", playerId, id)
        RavenHooks.run("Worn", playerId, id, outfit.name)
    end
    return done, why, extra
end

---@param way integer Wire.CASH or Wire.BANK
---@param pay table { cash, bank }
---@return boolean done, string|nil why, any extra
function Wardrobe.buySlot(playerId, way, pay)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    end
    local account = way == Wire.CASH and pay.cash and accounts[way] or way == Wire.BANK and pay.bank and accounts[way] or nil
    if not account then
        return false, "no_pay"
    end
    local slots
    local done, why, extra = Closet.turn(player.identifier, function()
        player = Config.FrameworkPlayer(playerId)
        if not player then
            return false, "offline"
        end
        if Config.FrameworkLocked(playerId) then
            return false, "locked"
        end
        slots = Wardrobe.slots(player)
        if slots >= rules.most then
            return false, "most_slots"
        end
        local have = player.money(account)
        if not have then
            return false, "no_pay"
        elseif have < rules.price then
            return false, way == Wire.CASH and "no_cash" or "no_bank", rules.price - have
        end
        return Closet.slot(player, account, rules.price, "Wardrobe slot")
    end)
    if not done then
        return false, why, extra
    end
    slots = slots + 1
    Config.FrameworkLog("Wardrobe slot bought", ("%s has %d slots now"):format(player.name(), slots), playerId, {
        { name = "Price", value = Config.Currency .. rules.price },
        { name = "Paid from", value = account },
    }, { slots = slots, price = rules.price, account = account })
    TriggerEvent("raven_skin:slotBought", playerId, slots)
    RavenHooks.run("SlotBought", playerId, slots)
    return true
end

--@ Sending

local function apart(a, b)
    local one, two = GetPlayerPed(a), GetPlayerPed(b)
    if not one or not two or one == 0 or two == 0 or GetPlayerRoutingBucket(a) ~= GetPlayerRoutingBucket(b) then
        return math.huge
    end
    return #(GetEntityCoords(one) - GetEntityCoords(two))
end

--@ The client says who stands around, so nobody has to look at the whole server. Here it is only looked at again
---@param ids integer[]
---@return table[] people { { id, name }, ... }, the nearest first
function Wardrobe.near(playerId, ids)
    local out = {}
    for i = 1, math.min(#ids, Wire.NEAR) do
        local other = ids[i]
        local far = math.type(other) == "integer" and other ~= playerId and apart(playerId, other) or math.huge
        if far <= rules.distance then
            local player = Config.FrameworkPlayer(other)
            if player then
                out[#out + 1] = { id = other, name = rules.names and player.name() or nil, far = far }
            end
        end
    end
    table.sort(out, function(a, b)
        return a.far < b.far
    end)
    return out
end

---@return boolean done, string|nil why
function Wardrobe.send(playerId, id, target)
    local player, other = Config.FrameworkPlayer(playerId), Config.FrameworkPlayer(target)
    local outfit = player and find(player.identifier, id)
    if not outfit then
        return false, player and "no_outfit" or "offline"
    elseif not other or target == playerId or apart(playerId, target) > rules.distance then
        return false, "not_near"
    elseif offers[target] then
        return false, "has_offer"
    end
    local allowed, why = RavenHooks.allow("WillSend", playerId, target, outfit.name)
    if not allowed then
        return false, why or "refused"
    elseif offers[target] or not Config.FrameworkPlayer(target) then
        return false, "has_offer"
    end
    offerId = offerId + 1
    local clothes = {}
    for key, value in pairs(outfit.clothes) do
        clothes[key] = value
    end
    local offer = { id = offerId, from = playerId, sender = player.identifier, outfit = { name = outfit.name, sex = outfit.sex, clothes = clothes } }
    offers[target] = offer
    TriggerClientEvent("raven_skin:offer", target, offer.id, playerId, rules.names and player.name() or false, outfit.name)
    SetTimeout((rules.seconds + 1) * 1000, function()
        if offers[target] == offer then
            offers[target] = nil
            TriggerClientEvent("raven_skin:offerGone", target, offer.id)
            Config.FrameworkNotify(playerId, "offer_late", "info")
        end
    end)
    return true
end

---@param yes boolean
function Wardrobe.answer(playerId, id, yes)
    local offer = offers[playerId]
    if not offer or offer.id ~= id then
        return
    end
    offers[playerId] = nil
    if not yes then
        return Config.FrameworkNotify(offer.from, "offer_no", "info")
    end
    --@ The number of somebody who left can belong to somebody else by now
    local here = Config.FrameworkIdentifier(offer.from) == offer.sender
    if not here or apart(playerId, offer.from) > rules.distance * 2 then
        return Config.FrameworkNotify(playerId, "not_near", "error")
    end
    local ok, done, why = pcall(Wardrobe.keep, playerId, offer.outfit.name, offer.outfit.sex, offer.outfit.clothes)
    if not ok then
        Console.error("wardrobe", "the outfit for %d could not be kept: %s", playerId, tostring(done))
        done, why = false, "database"
    end
    if not done then
        Config.FrameworkNotify(playerId, why, "error")
        return Config.FrameworkNotify(offer.from, "offer_failed", "error")
    end
    Config.FrameworkNotify(playerId, "offer_kept", "success")
    Config.FrameworkNotify(offer.from, "offer_yes", "success")
    local from, to = GetPlayerName(offer.from), GetPlayerName(playerId)
    Config.FrameworkLog("Outfit sent", ("%s sent %s an outfit"):format(from, to), offer.from, { { name = "Outfit", value = offer.outfit.name } }, { target = Config.FrameworkIdentifier(playerId), outfit = offer.outfit.name })
    TriggerEvent("raven_skin:sent", offer.from, playerId, offer.outfit.name)
    RavenHooks.run("Sent", offer.from, playerId, offer.outfit.name)
    return true
end

function Wardrobe.leave(playerId, identifier)
    offers[playerId] = nil
    if identifier then
        kept[identifier] = nil
    end
end

return Wardrobe
