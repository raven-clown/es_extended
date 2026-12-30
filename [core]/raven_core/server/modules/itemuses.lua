local U <const> = ItemUses
local FILE <const> = "config/itemuses.lua"
local SELF <const> = GetCurrentResourceName()
local READ_QUERY <const> = "SELECT `name`, `tier`, `uses`, `label`, `weight` FROM `item_uses`"
local WRITE_QUERY <const> = "INSERT INTO `item_uses` (`name`, `tier`, `uses`, `label`, `weight`) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `uses` = GREATEST(`uses`, VALUES(`uses`)), `label` = VALUES(`label`), `weight` = VALUES(`weight`)"
--@ How long a piece the player used in the bag stays the one a script means with the main name
local USED_FOR <const> = 120000
--@ How long after giving something a script that takes it back gets the same piece
local UNDO_FOR <const> = 5000
--@ How long after taking something a script that gives it back puts in the same piece, and how many kinds it remembers at most
local BACK_FOR <const> = 1800000
local KEPT <const> = 1024

local pairs <const>, ipairs <const>, type <const>, next <const> = pairs, ipairs, type, next

--@ names[item] = { family, main = true } for the main name, { family, name, tier, left } for a piece and for an old name of one
local families, names = {}, {}
local wire = nil
local moves = setmetatable({}, { __mode = "k" })
local used = setmetatable({}, { __mode = "k" })
local reported = {}

local function say(base, text, ...)
    Console.warning("uses", "%s: " .. text, base, ...)
end

---@return table? record
function Core.UsesOf(name)
    return names[name]
end

---@return table? wire what the clients need to know, nil without such items
function Core.ItemUsesWire()
    return wire
end

local function limitOf(family)
    if family.carry then
        return family.carry
    end

    local item = ESX.Items[family.base]
    local limit = item and item.limit

    return limit and limit >= 0 and limit or -1
end

--@ Every piece of a family in this bag. A retired one can also be there under its main name, that one counts as untouched
local function pieces(self, family)
    local out, total = {}, 0

    for name, owned in pairs(self.inventory) do
        local record = names[name]

        if record and record.family == family and owned.count > 0 then
            out[#out + 1] = { name = name, tier = record.tier or 0, left = record.left or U.MOST + 1, count = owned.count }
            total = total + owned.count
        end
    end

    return U.sort(family, out), total
end

--@ How many more of one piece fit is what other scripts work out from count and limit, so the rest of the family is taken off
local function limits(self, family)
    local list, total = pieces(self, family)
    local limit = limitOf(family)

    for _, piece in ipairs(list) do
        self.inventory[piece.name].limit = limit < 0 and limit or math.max(0, limit - (total - piece.count))
    end

    return total, limit
end

---@param self table xPlayer
function Core.SettlePieceLimits(self)
    local seen = {}

    for name in pairs(self.inventory) do
        local record = names[name]

        if record and not seen[record.family] then
            seen[record.family] = true
            limits(self, record.family)
        end
    end
end

---@return integer
function Core.CountItem(self, name)
    local record = names[name]

    if record and record.main then
        local _, total = pieces(self, record.family)
        return total
    end

    local owned = self.inventory[record and record.name or name]
    return owned and owned.count or 0
end

---@return table<string, integer>? totals main name to how many pieces there are, nil without any
function Core.PieceTotals(self)
    local out

    for name, owned in pairs(self.inventory) do
        local record = names[name]

        if record and owned.count > 0 then
            out = out or {}
            out[record.family.base] = (out[record.family.base] or 0) + owned.count
        end
    end

    return out
end

local function shift(self, list, name, delta)
    if delta == 0 then
        return
    end

    local owned = self.inventory[name]
    local item = ESX.Items[name]

    if not owned then
        owned = { name = name, count = 0, label = item.label, weight = item.weight, limit = item.limit }
        self.inventory[name] = owned
    end

    owned.count = owned.count + delta
    self.weight = self.weight + owned.weight * delta

    if owned.count <= 0 then
        self.inventory[name] = nil
    end

    list[#list + 1] = { name = name, delta = delta, after = owned.count }
end

--@ Everything has moved before anybody hears of it, so a script that answers an event finds the finished bag
local function announce(self, list, reason)
    local source <const> = self.source
    local sync, sums, order, totals = {}, {}, {}, {}

    reason = type(reason) == "string" and reason or nil

    for _, change in ipairs(list) do
        local record = names[change.name]

        if record then
            local base = record.family.base

            if not sums[base] then
                order[#order + 1] = base
                totals[base] = limits(self, record.family)
            end

            sums[base] = (sums[base] or 0) + change.delta
        end

        sync[#sync + 1], sync[#sync + 2] = change.name, change.after
    end

    Core.MarkPlayerDirty(source)
    Core.QueueInventoryChanges(self, sync)

    for _, change in ipairs(list) do
        Core.Ledger(self, "item", change.name, change.delta, change.after, reason)
        TriggerEvent("esx:playerDataChanged", source, "items", change.name)
    end

    for _, base in ipairs(order) do
        TriggerEvent("esx:playerDataChanged", source, "items", base, true)
    end

    for _, change in ipairs(list) do
        --@ A retired family can hold its main name as a piece, that is told once below
        if not (names[change.name] and names[change.name].main) then
            TriggerEvent(change.delta > 0 and "esx:onAddInventoryItem" or "esx:onRemoveInventoryItem", source, change.name, change.after)
        elseif Core.TellItemChange then
            Core.TellItemChange(source, change.name, change.delta, change.after)
        end
    end

    for _, base in ipairs(order) do
        if sums[base] ~= 0 then
            TriggerEvent(sums[base] > 0 and "esx:onAddInventoryItem" or "esx:onRemoveInventoryItem", source, base, totals[base])
        end
    end
end

---@return table memory { out = { { name, count, main, at }, ... }, given }
local function memoryOf(self, family)
    local resource = GetInvokingResource() or SELF
    local mine = moves[self] or {}
    local ofFamily = mine[family.base] or {}
    local memory = ofFamily[resource] or { out = {} }

    moves[self], mine[family.base], ofFamily[resource] = mine, ofFamily, memory

    while memory.out[1] and GetGameTimer() - memory.out[1].at > BACK_FOR do
        table.remove(memory.out, 1)
    end

    return memory
end

local function remember(memory, name, count, main)
    local out, now = memory.out, GetGameTimer()
    local last = out[#out]

    if last and last.name == name and last.main == main and last.at == now then
        last.count = last.count + count
        return
    end

    out[#out + 1] = { name = name, count = count, main = main, at = now }

    if #out > KEPT then
        table.remove(out, 1)
    end
end

--@ What a script took and puts back: the same pieces, not new ones
---@return table<string, integer> parts, integer covered
local function owed(memory, record, count)
    local parts, covered = {}, 0

    for i = #memory.out, 1, -1 do
        local entry = memory.out[i]

        if covered >= count then
            break
        end

        if entry.main == (record.main == true) and (record.main or entry.name == record.name) and names[entry.name] then
            local n = math.min(entry.count, count - covered)

            parts[entry.name] = (parts[entry.name] or 0) + n
            covered = covered + n
            entry.count = entry.count - n

            if entry.count == 0 then
                table.remove(memory.out, i)
            end
        end
    end

    return parts, covered
end

--@ A piece that is back in the bag can not be given back a second time
local function settle(memory, name, count)
    for i = #memory.out, 1, -1 do
        local entry = memory.out[i]

        if count > 0 and entry.name == name then
            local n = math.min(entry.count, count)

            count = count - n
            entry.count = entry.count - n

            if entry.count == 0 then
                table.remove(memory.out, i)
            end
        end
    end
end

local function owedCount(memory, record)
    local count = 0

    for _, entry in ipairs(memory.out) do
        if entry.main == (record.main == true) and (record.main or entry.name == record.name) and names[entry.name] then
            count = count + entry.count
        end
    end

    return count
end

---@param fresh boolean? never one that was taken before
local function add(self, record, count, reason, force, fresh)
    local family = record.family
    count = Core.ToCount(count)

    if not count or record.main and not ESX.Items[U.whole(family)] then
        return false, "invalid"
    end

    local _, total = pieces(self, family)
    local limit = limitOf(family)
    local memory = memoryOf(self, family)

    --@ carry also holds for staff and rewards that go past the limit of an item. Only what this script took from the bag itself goes back in
    if limit >= 0 and total + count > limit and (force ~= true or family.carry and (fresh or owedCount(memory, record) < count)) then
        if force == true and not fresh then
            say(family.base, "%s was to get %d more from %s, which is over what one player may have, nothing was given", self.name, count, GetInvokingResource() or SELF)
        end

        return false, "limit"
    end

    if total + count > Core.MaxCount then
        return false, "overflow"
    end

    local list, rest = {}, count

    if force == true and not fresh then
        local parts, covered = owed(memory, record, count)

        for name, n in pairs(parts) do
            shift(self, list, name, n)
        end

        rest = count - covered
    end

    if rest > 0 then
        local name = record.main and U.whole(family) or record.name

        shift(self, list, name, rest)

        if record.main then
            memory.given = { name = name, count = rest, at = GetGameTimer() }
        else
            settle(memory, name, rest)
        end
    end

    announce(self, list, reason)
    return true
end

--@ The piece the player used last in the bag, while it is still there
local function lastUsed(self, family)
    local mark = used[self] and used[self][family.base]

    if mark and GetGameTimer() - mark.at <= USED_FOR and self.inventory[mark.name] then
        return mark.name
    end
end

local function first(list, name)
    for i, piece in ipairs(list) do
        if piece.name == name then
            table.remove(list, i)
            table.insert(list, 1, piece)
            return
        end
    end
end

---@return table[]? parts { name, count }, nil when there are not enough
local function choose(self, family, count, given)
    local list, total = pieces(self, family)

    if total < count then
        return nil
    end

    --@ Without uses it is an ordinary item again, the pieces from before go last
    local parts, wanted = {}, family.retired and family.base or lastUsed(self, family)

    if wanted then
        first(list, wanted)
    end

    if given and GetGameTimer() - given.at <= UNDO_FOR and self.inventory[given.name] then
        local n = math.min(given.count, count, self.inventory[given.name].count)

        parts[1] = { name = given.name, count = n }
        given.count = given.count - n
        count = count - n
    end

    for _, piece in ipairs(list) do
        local have = piece.count - (parts[1] and parts[1].name == piece.name and parts[1].count or 0)
        local n = math.min(have, count)

        if n > 0 then
            parts[#parts + 1] = { name = piece.name, count = n }
            count = count - n
        end
    end

    return parts
end

local function remove(self, record, count, reason)
    count = Core.ToCount(count)

    if not count then
        return false
    end

    local family = record.family
    local memory = memoryOf(self, family)
    local parts

    if record.main then
        parts = choose(self, family, count, memory.given and memory.given.count > 0 and memory.given)
    else
        local owned = self.inventory[record.name]
        parts = owned and owned.count >= count and { { name = record.name, count = count } } or nil
    end

    if not parts then
        return false
    end

    local list = {}

    for _, part in ipairs(parts) do
        shift(self, list, part.name, -part.count)
        remember(memory, part.name, part.count, record.main == true)
    end

    announce(self, list, reason)
    return true
end

--@ What the names above do to the player functions. An item without uses goes straight to the function it always had
local function wrap(name, build)
    local plain = Core.GetPlayerMethod(name)

    if plain then
        Core.RegisterPlayerMethod(name, build(plain))
    end
end

local function totalOf(self, family)
    local _, total = pieces(self, family)
    return total
end

wrap("addInventoryItem", function(plain)
    return function(self, itemName, count, reason, force)
        local record = names[itemName]

        if record then
            return add(self, record, count, reason, force)
        end

        return plain(self, itemName, count, reason, force)
    end
end)

wrap("removeInventoryItem", function(plain)
    return function(self, itemName, count, reason)
        local record = names[itemName]

        if record then
            return remove(self, record, count, reason)
        end

        return plain(self, itemName, count, reason)
    end
end)

wrap("getInventoryItem", function(plain)
    return function(self, itemName)
        local record = names[itemName]
        local item = record and ESX.Items[record.name or record.family.base]

        if not item then
            return plain(self, itemName)
        end

        local family = record.family
        local total, limit = totalOf(self, family), limitOf(family)
        local count = record.main and total or self.inventory[record.name] and self.inventory[record.name].count or 0

        return {
            name = itemName,
            count = count,
            label = item.label,
            weight = item.weight,
            limit = limit < 0 and limit or math.max(0, limit - (total - count)),
            base = family.base,
            --@ Not one piece but all of them. A script that moves things by a name from the client asks for this
            main = record.main and not family.retired or nil,
        }
    end
end)

wrap("hasItem", function(plain)
    return function(self, itemName, amount)
        if names[itemName] then
            return Core.CountItem(self, itemName) >= (amount or 1)
        end

        return plain(self, itemName, amount)
    end
end)

wrap("canCarryItem", function(plain)
    return function(self, itemName, count)
        local record = names[itemName]
        local item = record and ESX.Items[record.name or record.family.base]

        if not item then
            return plain(self, itemName, count)
        end

        count = Core.ToCount(count == nil and 1 or count)

        if not count then
            return false
        end

        local limit = limitOf(record.family)

        if limit >= 0 and totalOf(self, record.family) + count > limit then
            return false
        end

        return self.weight + item.weight * count <= self.maxWeight
    end
end)

wrap("canSwapItem", function(plain)
    return function(self, firstItem, firstItemCount, testItem, testItemCount)
        local out, into = names[firstItem], names[testItem]

        if not out and not into then
            return plain(self, firstItem, firstItemCount, testItem, testItemCount)
        end

        local first, test = ESX.Items[firstItem], ESX.Items[testItem]

        if not first or not test or Core.CountItem(self, firstItem) < firstItemCount then
            return false
        end

        local limit = into and limitOf(into.family) or test.limit

        if limit and limit >= 0 then
            local after = (into and totalOf(self, into.family) or Core.CountItem(self, testItem)) + testItemCount

            if into and out and into.family == out.family then
                after = after - firstItemCount
            end

            if after > limit then
                return false
            end
        end

        return self.weight - first.weight * firstItemCount + test.weight * testItemCount <= self.maxWeight
    end
end)

wrap("setInventoryItem", function(plain)
    return function(self, itemName, count)
        local record = names[itemName]

        if not record then
            return plain(self, itemName, count)
        end

        count = Core.ToCount(count, true)

        if not count then
            return false
        end

        local current = Core.CountItem(self, itemName)

        if count > current then
            return add(self, record, count - current, nil, true, true)
        elseif count < current then
            return self.removeInventoryItem(itemName, current - count)
        end

        return true
    end
end)

wrap("removeInventoryItems", function(plain)
    return function(self, items)
        local wanted, any = {}, false

        if type(items) ~= "table" then
            return false
        end

        for key, value in pairs(items) do
            local name, count = key, value

            if type(value) == "table" then
                name, count = value.name or value[1], value.count or value[2]
            end

            count = Core.ToCount(count)

            if type(name) ~= "string" or not count then
                return plain(self, items)
            end

            --@ An old name is the piece it stands for
            local record = names[name]
            name = record and not record.main and record.name or name
            wanted[name] = (wanted[name] or 0) + count
            any = any or names[name] ~= nil
        end

        if not any then
            return plain(self, items)
        end

        local sums = {}

        for name, count in pairs(wanted) do
            if Core.CountItem(self, name) < count then
                return false
            end

            local family = names[name] and names[name].family

            if family then
                sums[family] = (sums[family] or 0) + count

                if totalOf(self, family) < sums[family] then
                    return false
                end
            end
        end

        --@ Pieces that are named come first, the main name takes from what is left
        for pass = 1, 2 do
            for name, count in pairs(wanted) do
                if (names[name] ~= nil and names[name].main == true) == (pass == 2) then
                    self.removeInventoryItem(name, count)
                end
            end
        end

        return true
    end
end)

local plainUse <const> = ESX.UseItem

ESX.UseItem = function(source, item, ...)
    local record = names[item]
    local self = record and ESX.Players[source]

    if not self then
        return plainUse(source, item, ...)
    end

    local name = record.name or lastUsed(self, record.family)

    if not name then
        local list = pieces(self, record.family)
        name = list[1] and list[1].name or item

        for _, piece in ipairs(list) do
            if piece.left > 0 then
                name = piece.name
                break
            end
        end
    end

    used[self] = used[self] or {}
    used[self][record.family.base] = { name = name, at = GetGameTimer() }

    if Core.UsableItemsCallbacks[name] then
        return plainUse(source, name, ...)
    end

    --@ A script knows the main name. Which piece it was comes after it
    return plainUse(source, ESX.Items[record.family.base] and record.family.base or name, name, ...)
end

---@return fun(name: string, tier: integer, left: integer): table record puts one piece into the list
local function dressPieces(items, family)
    local base = family.base
    local row = items[base]
    local label, weight = row and row.label or family.label or base, row and row.weight or family.weight or 1
    local limit = family.carry or row and row.limit or -1

    return function(name, tier, left)
        items[name] = { name = name, label = U.label(family, tier) or label, weight = weight, limit = limit, base = base }
        return { family = family, name = name, tier = tier, left = left }
    end
end

local refreshSoon = false

--@ A name that was made once but is not in the list of what there was, for example after a table was lost. It is known again from here on
---@param name string
---@return boolean
function Core.AdoptPiece(name)
    local base, tier, left = U.parse(name)
    local family = base and families[base]
    local row = base and ESX.Items[base]

    if not base or not family and not row or row and row.base then
        return false
    end

    if not family then
        family = { base = base, retired = true, stack = true, first = "least", ending = "empty", low = 0.25, tiers = {} }
        families[base], wire = family, families
        names[base] = { family = family, main = true }
    end

    family.known = family.known or {}
    family.known[tostring(tier)] = math.max(U.widest(family, tier) or 0, left)

    local dress = dressPieces(ESX.Items, family)

    U.each(family, function(piece, ofTier, ofLeft)
        if not names[piece] then
            names[piece] = dress(piece, ofTier, ofLeft)
        end
    end)

    say(base, "somebody has a piece with %d uses left that the config does not know, they keep it", left)

    CreateThread(function()
        local item = ESX.Items[name]
        pcall(MySQL.prepare.await, WRITE_QUERY, { base, tier, left, item.label, item.weight })
    end)

    --@ Trunks, vaults and shops keep a copy of the list
    if not refreshSoon then
        refreshSoon = true
        SetTimeout(1000, function()
            refreshSoon = false
            Core.PublishItems()
            TriggerEvent("esx:itemsRefreshed")
        end)
    end

    return true
end

local function recordFor(name)
    local record = names[name]

    if not record and ESX.Items[name] == nil and U.parse(name) and Core.AdoptPiece(name) then
        return names[name]
    end

    return record
end

local plainBuild <const> = Core.BuildInventory

---@param counts table<string, number>
---@return table inventory, number weight, table<string, number>? unknown pieces of an item that is not there any more, they are saved again
function Core.BuildInventory(counts)
    if type(counts) ~= "table" then
        return plainBuild(counts)
    end

    local out, unknown = {}, nil

    for name, count in pairs(counts) do
        local record = recordFor(name)

        if record then
            name = record.main and U.whole(record.family) or record.name
        elseif ESX.Items[name] == nil and U.parse(name) then
            unknown = unknown or {}
            unknown[name] = count
        end

        if type(count) == "number" and type(out[name]) == "number" then
            count = count + out[name]
        end

        out[name] = count
    end

    local inventory, weight = plainBuild(out)

    Core.SettlePieceLimits({ inventory = inventory })
    return inventory, weight, unknown
end

local function readHistory(needed)
    local ok, rows = pcall(MySQL.query.await, READ_QUERY)

    if ok and type(rows) == "table" then
        return rows
    end

    if needed and not reported.history then
        reported.history = true
        Console.error("uses", "the table item_uses can not be read, run migrations/008_item_uses.sql: %s", tostring(rows))
    end

    return {}
end

local function writeHistory(found, items, history)
    local before = {}

    for _, row in ipairs(history) do
        before[row.name .. row.tier] = row
    end

    for base, family in pairs(found) do
        for i, tier in ipairs(family.tiers) do
            local row, item = before[base .. i - 1], items[base]

            if not row or tonumber(row.uses) < tier.uses or row.label ~= item.label or tonumber(row.weight) ~= item.weight then
                local ok, err = pcall(MySQL.prepare.await, WRITE_QUERY, { base, i - 1, tier.uses, item.label, item.weight })

                if not ok then
                    Console.error("uses", "%s could not be written down in item_uses: %s", base, tostring(err))
                end
            end
        end
    end
end

local function report(notes)
    for _, note in ipairs(notes) do
        local key = ("%s:%d:%d:%s"):format(note.base, note.tier, note.had, tostring(note.has))

        if not reported[key] then
            reported[key] = true

            if note.has then
                say(note.base, "had %d uses%s before and has %d now, pieces with more keep them", note.had, note.tier > 0 and (" after upgrade %d"):format(note.tier) or "", note.has)
            else
                say(note.base, "%s is not in the config any more, what players and storages have of it stays", note.tier > 0 and ("upgrade %d"):format(note.tier) or "it")
            end
        end
    end
end

--@ A name that belongs to an item with uses now, in the bag of somebody who is here
local function convert(self)
    local list

    for name, owned in pairs(self.inventory or {}) do
        local record = recordFor(name)
        local becomes = record and (record.main and U.whole(record.family) or record.name) or name

        if becomes ~= name then
            list = list or {}
            list[#list + 1] = { from = name, to = becomes, count = owned.count }
        end
    end

    if not list then
        return
    end

    local done = {}

    for _, entry in ipairs(list) do
        shift(self, done, entry.from, -entry.count)
        shift(self, done, entry.to, entry.count)
    end

    announce(self, done, "Has uses now")
end

function Core.SettlePieces()
    for _, xPlayer in pairs(ESX.Players) do
        convert(xPlayer)

        if next(families) and xPlayer.inventory then
            Core.SettlePieceLimits(xPlayer)
        end
    end
end

---@param items table<string, table> the new list, the pieces are put into it. May wait
---@return fun() use makes it count, right after ESX.Items is the new list
function Core.BuildItemUses(items)
    local found = U.read(Config.ItemUses, say)

    for base in pairs(found) do
        if not items[base] then
            say(base, "is not in the items table, it has no uses")
            found[base] = nil
        end
    end

    local history = readHistory(next(found) ~= nil)

    writeHistory(found, items, history)

    local notes = U.remember(found, history)
    local index = {}

    for base, family in pairs(found) do
        local row = items[base]
        local dress = dressPieces(items, family)

        if row then
            index[base] = { family = family, main = true }
            --@ A storage must not take this name from a bag, it says nothing about what is left
            row.main = not family.retired or nil

            if family.carry then
                row.limit = family.carry
            end
        end

        U.each(family, function(name, tier, left)
            if items[name] then
                say(base, "%s is in the items table, the name is made from the config and that row is not used", name)
            end

            index[name] = dress(name, tier, left)
        end)
    end

    for base, family in pairs(found) do
        for old, piece in pairs(family.was or {}) do
            local record = index[piece]

            if index[old] then
                say(base, "was names %s, which has uses of its own", old)
            elseif not record then
                say(base, "was gives %s more uses than there are", old)
            else
                items[old] = { name = old, label = items[piece].label, weight = items[piece].weight, limit = items[piece].limit, base = base }
                index[old] = record
            end
        end
    end

    for base, family in pairs(found) do
        local works = { refill = family.refill, repair = family.repair }

        for i, tier in ipairs(family.tiers) do
            works["upgrade " .. i - 1] = i > 1 and tier or nil
        end

        for what, work in pairs(works) do
            for _, entry in ipairs(work.price) do
                if entry.kind == "item" and (not items[entry.name] or index[entry.name] and not index[entry.name].main) then
                    say(base, "%s asks for %s, which is %s, so players can not do it", what, entry.name, items[entry.name] and "an old name" or "not in the items table")
                    work.off = true
                end
            end
        end
    end

    return function()
        families, names, wire = found, index, next(found) and found or nil
        report(notes)
    end
end

---@return boolean ok false keeps the entries already loaded
---@return string? err
function Core.ReloadItemUses()
    local code = LoadResourceFile(SELF, FILE)

    if not code then
        return false, FILE .. " not found"
    end

    local env = setmetatable({ Config = {} }, { __index = _G })
    local chunk, err = load(code, ("@@%s/%s"):format(SELF, FILE), "t", env)

    if not chunk then
        return false, err
    end

    local ok, runErr = pcall(chunk)

    if not ok then
        return false, tostring(runErr)
    end

    local uses = rawget(env.Config, "ItemUses")

    if type(uses) ~= "table" then
        return false, "Config.ItemUses is not a table"
    end

    Config.ItemUses = uses
    return true
end

local function here(playerId)
    local self = ESX.Players[tonumber(playerId)]
    return self and not self.dropping and self or nil
end

local function describe(record)
    local family = record.family

    return {
        base = family.base,
        name = record.name,
        left = record.left,
        max = U.uses(family, record.tier),
        tier = record.tier,
        state = U.state(family, record.tier, record.left),
    }
end

--@ The piece a script means: the one it names, or with the main name the first one that will do
---@param fits fun(record: table): any, string?
---@return table? record, any answer or why not
local function find(self, name, fits)
    local record = names[name]

    if not record then
        return nil, "no_uses"
    end

    if not record.main then
        if not self.inventory[record.name] then
            return nil, "none"
        end

        local answer, why = fits(record)
        return answer ~= nil and record or nil, answer == nil and why or answer
    end

    local list = pieces(self, record.family)
    local wanted, reason = lastUsed(self, record.family), "none"

    if wanted then
        first(list, wanted)
    end

    for _, piece in ipairs(list) do
        local one = names[piece.name]

        if not one.main then
            local answer, why = fits(one)

            if answer ~= nil then
                return one, answer
            end

            reason = why
        end
    end

    return nil, reason
end

---@param kind "item"|"account"|nil only those
local function canPay(self, price, kind)
    for _, entry in ipairs(price) do
        if kind and entry.kind ~= kind then
            goto continue
        end

        if entry.kind == "account" then
            local account = self.getAccount(entry.name)

            if not account or account.money < entry.count then
                return false
            end
        elseif Core.CountItem(self, entry.name) < entry.count then
            return false
        end

        ::continue::
    end

    return true
end

--@ One piece becomes another one and the price goes, all in one go: nothing here waits, and the bag is one column in one row
---@param left integer? nil when nothing stays
---@return boolean ok, string? why
local function change(self, record, tier, left, price, reason)
    local family = record.family
    local owned = self.inventory[record.name]
    local target = left and U.name(family.base, tier, left) or nil

    if not owned or owned.count < 1 then
        return false, "none"
    end

    if target and not names[target] then
        return false, "failed"
    end

    if not canPay(self, price) then
        return false, "price"
    end

    local paid = {}

    for _, entry in ipairs(price) do
        if entry.kind == "account" then
            if self.removeAccountMoney(entry.name, entry.count, reason) ~= true then
                for _, back in ipairs(paid) do
                    self.addAccountMoney(back.name, back.count, "Refund: " .. reason)
                end

                return false, "price"
            end

            paid[#paid + 1] = entry
        end
    end

    --@ Money tells other scripts at once. One of them may have changed the bag
    owned = self.inventory[record.name]

    if not owned or owned.count < 1 or not canPay(self, price, "item") then
        for _, back in ipairs(paid) do
            self.addAccountMoney(back.name, back.count, "Refund: " .. reason)
        end

        return false, "none"
    end

    local list = {}

    if target ~= record.name then
        shift(self, list, record.name, -1)

        if target then
            shift(self, list, target, 1)
        end
    end

    for _, entry in ipairs(price) do
        if entry.kind == "item" then
            local other = names[entry.name]
            local parts = other and choose(self, other.family, entry.count) or { entry }

            for _, part in ipairs(parts) do
                shift(self, list, part.name, -part.count)
            end
        end
    end

    local mark = used[self] and used[self][family.base]

    if mark and mark.name == record.name and target then
        mark.name = target
    end

    announce(self, list, reason)
    return true
end

--@ A script can say no: CancelEvent() in a handler of esx:itemUsesChanging
local function mayChange(playerId, record, how, tier, left)
    TriggerEvent("esx:itemUsesChanging", playerId, how, describe(record), tier, left or 0)
    return not WasEventCanceled()
end

local function finish(self, record, how, tier, left, price, reason)
    local before = describe(record)

    if not mayChange(self.source, record, how, tier, left) then
        return false, "refused"
    end

    if ESX.Players[self.source] ~= self or self.dropping then
        return false, "none"
    end

    local ok, why = change(self, record, tier, left, price, reason)

    if not ok then
        return false, why
    end

    local name = left and U.name(record.family.base, tier, left) or nil

    TriggerEvent("esx:itemUsesChanged", self.source, how, before, name and describe(names[name]) or nil)
    return true, left or 0, name
end

---@param options table? { reason }
---@return boolean ok, integer|string left or why not, string? name of the piece now, nil when it is gone
function Core.SpendItem(playerId, name, amount, options)
    local self = here(playerId)
    amount = amount == nil and 1 or Core.ToCount(amount)

    if not self or not amount then
        return false, "invalid"
    end

    local record, left = find(self, name, function(record)
        if record.left == 0 then
            return nil, U.state(record.family, record.tier, 0)
        end

        local rest = U.spent(record.left, amount)

        if not rest then
            return nil, "not_enough"
        end

        return rest
    end)

    if not record then
        return false, left
    end

    if left == 0 and record.family.ending == "gone" then
        left = nil
    end

    return finish(self, record, "spend", record.tier, left, {}, type(options) == "table" and options.reason or "Used")
end

local REASONS <const> = { refill = "Refilled", repair = "Repaired", upgrade = "Upgraded" }

---@param how "refill"|"repair"|"upgrade"
---@param options table? { amount, pay, reason }. pay = true asks for the price of the config and needs an entry there
---@return boolean ok, integer|string left or why not, string? name of the piece now
function Core.WorkItem(playerId, name, how, options)
    local self = here(playerId)
    options = type(options) == "table" and options or {}

    local amount = options.amount ~= nil and Core.ToCount(options.amount) or nil

    if not self or not REASONS[how] or options.amount ~= nil and not amount then
        return false, "invalid"
    end

    local record, answer = find(self, name, function(record)
        local family = record.family

        if family.retired then
            return nil, "off"
        end

        if how == "upgrade" then
            local tier, left = U.upgraded(family, record.tier, record.left)

            if not tier then
                return nil, left
            end

            local step = family.tiers[tier + 1]

            if options.pay and step.off or options.menu and step.menu == false then
                return nil, "off"
            end

            return { tier = tier, left = left, price = step.price }
        end

        local work = family[how]

        if options.pay and (not work or work.off) or options.menu and work.menu == false then
            return nil, "off"
        end

        local left, why = U.filled(family, record.tier, record.left, how, amount)

        if not left then
            return nil, why
        end

        return { tier = record.tier, left = left, price = work and work.price or {} }
    end)

    if not record then
        return false, answer
    end

    return finish(self, record, how, answer.tier, answer.left, options.pay and answer.price or {}, options.reason or REASONS[how])
end

--@ Any number and any step of upgrades, for a script with rules of its own
---@return boolean ok, integer|string left or why not, string? name of the piece now
function Core.SetItemLeft(playerId, name, left, options)
    local self = here(playerId)
    options = type(options) == "table" and options or {}
    left = Core.ToCount(left, true)

    if not self or not left then
        return false, "invalid"
    end

    local record, target = find(self, name, function(record)
        local tier = math.tointeger(tonumber(options.tier)) or record.tier

        if not names[U.name(record.family.base, tier, left)] then
            return nil, "invalid"
        end

        return tier
    end)

    if not record then
        return false, target
    end

    local gone = left == 0 and record.family.ending == "gone"

    return finish(self, record, "set", target, not gone and left or nil, {}, options.reason or "Changed")
end

---@return table? piece { base, name, left, max, tier, state }, nil for an item without uses
function Core.DescribeItem(name)
    local record = names[name]

    if not record then
        return nil
    end

    if record.main then
        local family = record.family

        if family.retired then
            return nil
        end

        record = names[U.whole(family)]
    end

    return describe(record)
end

---@return table[]? pieces { name, count, left, max, tier, state } in the order they are used up
function Core.GetItemPieces(playerId, name)
    local self, record = ESX.Players[tonumber(playerId)], names[name]

    if not self or not record then
        return nil
    end

    local out = {}
    local list = pieces(self, record.family)
    local wanted = lastUsed(self, record.family)

    if wanted then
        first(list, wanted)
    end

    for _, piece in ipairs(list) do
        local one = names[piece.name]

        if not one.main then
            local entry = describe(one)
            entry.count = piece.count
            out[#out + 1] = entry
        end
    end

    return out
end

exports("spendItem", Core.SpendItem)

exports("refillItem", function(playerId, name, options)
    return Core.WorkItem(playerId, name, "refill", options)
end)

exports("repairItem", function(playerId, name, options)
    return Core.WorkItem(playerId, name, "repair", options)
end)

exports("upgradeItem", function(playerId, name, options)
    return Core.WorkItem(playerId, name, "upgrade", options)
end)

--@ From the menu of an item in the bag. The client only says which piece and what, the rest is looked up here
RegisterNetEvent("esx:itemWork", function(name, how)
    local playerId = source

    if type(name) ~= "string" or #name > 64 or not REASONS[how] or not Core.Limit(playerId, "itemwork", 2, 1000) then
        return
    end

    local record = names[name]

    if not record or record.main or record.name ~= name then
        return
    end

    if Core.ItemGuarded(playerId) then
        return TriggerClientEvent("esx:itemWorked", playerId, how, false, "locked")
    end

    local ok, answer, piece = Core.WorkItem(playerId, name, how, { pay = true, menu = true })

    TriggerClientEvent("esx:itemWorked", playerId, how, ok, answer, piece)
end)

exports("setItemLeft", Core.SetItemLeft)
exports("getItemPieces", Core.GetItemPieces)
exports("describeItem", Core.DescribeItem)

--@ The piece that is used next, and what is left in it. nil without one that has something left
exports("getItemLeft", function(playerId, name)
    for _, piece in ipairs(Core.GetItemPieces(playerId, name) or {}) do
        if piece.left > 0 and (piece.name == name or names[name].main or names[name].name == piece.name) then
            return piece.left, piece.max, piece.name
        end
    end
end)
