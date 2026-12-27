--@ For other scripts. A shop is the name out of config.shops.lua. Exports that change something answer true, or false and a key of
--@ config.locale.lua that says why not

local Desk, Parts, Who, Locks, Stock, Wardrobe, Staff, Closet, Wire = SkinDesk, SkinParts, SkinWho, SkinLocks, SkinStock, SkinWardrobe, SkinStaff, SkinCloset, SkinWire
local book <const> = Stock.book

local WAYS <const> = { cash = Wire.CASH, bank = Wire.BANK }
local SEXES <const> = { male = 0, female = 1, [0] = 0, [1] = 1 }

--@ Everything that writes has to hold when the database does not answer
local function safe(run, ...)
    local result = table.pack(pcall(run, ...))
    if not result[1] then
        Console.error("exports", "%s", tostring(result[2]))
        return false, "database"
    end
    return table.unpack(result, 2, result.n)
end

--@ Opens a shop from anywhere. Who may use it still counts
---@param shop string
---@return boolean opened, string|nil why
exports("open", function(player, shop)
    local found = book.byName[shop]
    if not found then
        return false, "not_here"
    end
    return safe(Desk.open, tonumber(player), found, true)
end)

--@ Only the outfits, for houses and clothing racks
---@return boolean opened, string|nil why
exports("openWardrobe", function(player)
    return safe(Desk.wardrobe, tonumber(player))
end)

--@ The character creator, for example after a new character out of your own menu
---@param again boolean|nil true for a character that was finished before. The hooks and the event tell it to other scripts
---@return boolean opened, string|nil why
exports("openCreation", function(player, again)
    return safe(Desk.create, tonumber(player), again)
end)

--@ The staff menu. Their rights count
---@param target integer|nil The player whose outfit is looked at first
---@return boolean opened, string|nil why
exports("openStaff", function(player, target)
    return safe(Desk.staff, tonumber(player), tonumber(target))
end)

--@ Not the character creator, without it somebody would be in the city without a character
---@return boolean closed
exports("close", function(player)
    player = tonumber(player)
    return Desk.at(player) ~= "creation" and Desk.close(player)
end)

---@return string|false shop "wardrobe", "creation" and "staff" for the others
exports("isOpen", function(player)
    return Desk.at(tonumber(player)) or false
end)

---@return table[] shops { { name, label, parts, points, prices }, ... }
exports("getShops", function()
    local out = {}
    for i, shop in ipairs(book.shops) do
        out[i] = { name = shop.name, label = shop.label, parts = shop.parts, points = shop.points, prices = shop.prices }
    end
    return out
end)

--@ Whether a player could use a shop now, without the distance
---@return boolean may, string|nil why
exports("mayUse", function(player, shop)
    local found = book.byName[shop]
    if not found then
        return false, "not_here"
    end
    return Desk.may(tonumber(player), found)
end)

--@ Buys for a player who is here, from anywhere. Price, locks and who may use the shop count as if they did it themself
---@param shop string
---@param changes table<string, integer> { torso_1 = 5, torso_2 = 0 }
---@param pay string|nil "cash" or "bank", cash when left out
---@return boolean bought, string|nil why
exports("buy", function(player, shop, changes, pay)
    local found = book.byName[shop]
    if not found or found.wears then
        return false, "not_here"
    end
    local wanted = type(changes) == "table" and Parts.read(Parts.pack(changes), found.keys)
    if not wanted then
        return false, "refused"
    end
    local done, why = safe(Desk.buy, tonumber(player), found, wanted, WAYS[pay or "cash"], true)
    return done, why
end)

--@ Wardrobes

---@return table[]|nil outfits { { id, name, sex, clothes }, ... }, nil when the player is not here
exports("getOutfits", function(player)
    local found = Config.FrameworkPlayer(tonumber(player))
    if not found then
        return nil
    end
    local list = safe(Wardrobe.list, found.identifier)
    local out = {}
    for i, outfit in ipairs(list or {}) do
        out[i] = { id = outfit.id, name = outfit.name, sex = outfit.sex, clothes = {} }
        for key, value in pairs(outfit.clothes) do
            out[i].clothes[key] = value
        end
    end
    return out
end)

--@ Keeps what the player wears
---@return boolean done, string|integer why_or_id
exports("saveOutfit", function(player, name)
    local done, answer = safe(Wardrobe.save, tonumber(player), name)
    return done, done and answer.id or answer
end)

--@ Puts an outfit into a wardrobe, for example one that a script sells. It needs a free slot
---@param clothes table<string, integer> What is left out is empty
---@param sex string|nil "male" or "female", the one of the player when left out
---@return boolean done, string|integer why_or_id
exports("giveOutfit", function(player, name, clothes, sex)
    player, name = tonumber(player), Wardrobe.name(name)
    local skin = player and Config.FrameworkSkin(player)
    if not skin or not name or type(clothes) ~= "table" then
        return false, skin and "bad_name" or "offline"
    end
    local done, answer = safe(Wardrobe.keep, player, name, SEXES[sex] or Parts.sex(skin), Parts.clothes(clothes))
    return done, done and answer.id or answer
end)

---@return boolean done, string|nil why
exports("renameOutfit", function(player, id, name)
    return safe(Wardrobe.rename, tonumber(player), id, name)
end)

---@return boolean done, string|nil why
exports("deleteOutfit", function(player, id)
    return safe(Wardrobe.delete, tonumber(player), id)
end)

--@ Locks count, as in the wardrobe
---@return boolean done, string|nil why
exports("wearOutfit", function(player, id)
    local done, why = safe(Wardrobe.wear, tonumber(player), id)
    return done, why
end)

--@ Asks somebody nearby whether they take a copy of an outfit
---@return boolean asked, string|nil why
exports("sendOutfit", function(player, id, target)
    return safe(Wardrobe.send, tonumber(player), id, tonumber(target))
end)

---@return integer slots 0 when the player is not here
exports("getSlots", function(player)
    local found = Config.FrameworkPlayer(tonumber(player))
    return found and (Wardrobe.slots(found)) or 0
end)

--@ More slots without paying, below zero takes them away. Config.Wardrobe.most still counts
---@return boolean done
exports("addSlots", function(player, count)
    local found = Config.FrameworkPlayer(tonumber(player))
    count = math.tointeger(tonumber(count))
    if not found or not count then
        return false
    end
    return Closet.turn(found.identifier, function()
        found = Config.FrameworkPlayer(tonumber(player))
        return found ~= nil and Closet.slots(found, count)
    end)
end)

--@ Locks

---@param part string "torso"
---@param piece integer
---@param colour integer|nil
---@return boolean may True as well for somebody who is not here and for a piece without a lock
exports("mayWear", function(player, part, piece, colour)
    local found = Config.FrameworkPlayer(tonumber(player))
    local skin = found and Config.FrameworkSkin(found.source)
    if not skin or not Parts.byName[part] or not book.features.locks then
        return true
    end
    return Stock.locks:shuts(found, Parts.sex(skin), part, piece, colour or 0) == nil
end)

---@return table[] locks { { id, sex, part, piece, colour, who = { { kind, name, level, label }, ... } }, ... }, colour -1 is all of them
exports("getLocks", function()
    local out = {}
    for i, row in ipairs(Stock.locks:all()) do
        out[i] = { id = row.id, sex = row.sex, part = row.part, piece = row.piece, colour = row.colour, who = {} }
        for n, entry in ipairs(row.who) do
            out[i].who[n] = { kind = entry.kind, name = entry.name, level = entry.level, label = entry.label }
        end
    end
    return out
end)

--@ Locks a piece as staff do, or gives a locked one another rule
---@param sex string "male" or "female"
---@param colour integer|nil nil for all of them
---@param who table As in config.shops.lua: { jobs = { police = 2 }, gangs = { "HWK" }, ranks = { vip = 1 }, items = { "ticket" } }. duty, all and a
--- list of grades only work in the config, with them it is refused
---@return boolean done, string|integer why_or_id
exports("lock", function(sex, part, piece, colour, who)
    local wrong = nil
    local read = Who.config(who or { nobody = true }, function(text, ...)
        wrong = text:format(...)
    end)
    if wrong or not SEXES[sex] or not Who.saves(read) then
        return false, "bad_lock"
    end
    return safe(Staff.lock, nil, SEXES[sex], part, piece, colour or Locks.WHOLE, read)
end)

---@return boolean done, string|nil why
exports("unlock", function(id)
    return safe(Staff.unlock, nil, id)
end)
