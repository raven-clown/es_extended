--@ Items with a number of uses. Every number that can be left is an item name of its own, made here:
--@ tool_can with 8 uses becomes tool_can__0_8 to tool_can__0_0, and tool_can__1_16 to tool_can__1_0 after an upgrade.
--@ Plain rules, nothing here touches a player
ItemUses = {}

local U = ItemUses

local floor <const>, max <const>, min <const> = math.floor, math.max, math.min
local type <const>, pairs <const>, ipairs <const>, tostring <const> = type, pairs, ipairs, tostring

U.MOST = 999
U.MANY = 100
U.LONGEST = 50

local TIERS <const> = 9
local ENDINGS <const> = { empty = true, broken = true, gone = true }
local ORDERS <const> = { least = true, most = true }
local AFTER <const> = { spent = true, same = true, share = true, full = true }
local PICTURES <const> = { "full", "low", "empty", "broken" }
local KEYS <const> = {
    enabled = true, uses = true, carry = true, stack = true, first = true, ending = true, low = true,
    images = true, refill = true, repair = true, upgrades = true, was = true,
}

local WORK_KEYS <const> = { enabled = true, price = true, amount = true, only = true, menu = true }
local STEP_KEYS <const> = { uses = true, label = true, images = true, price = true, after = true, menu = true }

---@param base string
---@param tier integer 0 before the first upgrade
---@param left integer
---@return string
function U.name(base, tier, left)
    return ("%s__%d_%d"):format(base, tier, left)
end

---@param name any
---@return string? base, integer? tier, integer? left
function U.parse(name)
    if type(name) ~= "string" then
        return nil
    end

    local base, tier, left = name:match("^(.+)__(%d)_(%d%d?%d?)$")

    if not base or #left > 1 and left:sub(1, 1) == "0" then
        return nil
    end

    return base, floor(tonumber(tier)), floor(tonumber(left))
end

local function whole(value, least, most)
    value = tonumber(value)
    return value and value == value and value >= least and value <= most and value == floor(value) and floor(value) or nil
end

local function known(raw, keys, say, where)
    for key in pairs(raw) do
        if not keys[key] then
            say("%s does not know %s", where, tostring(key))
        end
    end
end

local function word(value)
    return type(value) == "string" and value ~= "" and #value <= 64 and value or nil
end

local function readImages(raw, say, where)
    if raw == nil then
        return nil
    end

    if type(raw) ~= "table" then
        say("%s has to be a list of pictures", where)
        return nil
    end

    local out = {}

    for _, state in ipairs(PICTURES) do
        out[state] = word(raw[state])
    end

    for key in pairs(raw) do
        if not out[key] then
            say("%s.%s is no picture, there are full, low, empty and broken", where, tostring(key))
        end
    end

    return next(out) and out or nil
end

---@return table[]? price, boolean ok
local function readPrice(raw, base, say, where)
    if raw == nil or raw == false then
        return {}, true
    end

    if type(raw) ~= "table" then
        say("%s has to be a list like { { item = \"mat_iron\", count = 2 } }", where)
        return nil, false
    end

    if raw.item or raw.account then
        raw = { raw }
    end

    local out = {}

    for i, entry in ipairs(raw) do
        local count = type(entry) == "table" and whole(entry.count or 1, 1, 2147483647)
        local item = count and word(entry.item)
        local account = count and word(entry.account)

        if not item and not account then
            say("%s, entry %d needs an item or an account and a count of 1 or more", where, i)
            return nil, false
        end

        if item and (item == base or U.parse(item)) then
            say("%s asks for the item itself or a made name, use the main name of another item", where)
            return nil, false
        end

        for _, other in ipairs(out) do
            if other.kind == (item and "item" or "account") and other.name == (item or account) then
                say("%s names %s twice", where, item or account)
                return nil, false
            end
        end

        out[#out + 1] = { kind = item and "item" or "account", name = item or account, count = count }
    end

    return out, true
end

--@ false = only scripts do it. Left out of what is sent otherwise
local function inMenu(value)
    if value == false then
        return false
    end
end

local function readWork(raw, base, say, where)
    if raw == nil or raw == false or type(raw) == "table" and raw.enabled == false then
        return nil
    end

    if raw == true then
        raw = {}
    end

    if type(raw) ~= "table" then
        say("%s has to be a table, true or false", where)
        return nil
    end

    known(raw, WORK_KEYS, say, where)

    if raw.only ~= nil and raw.only ~= false and (raw.only ~= "broken" or where ~= "repair") then
        say("%s.only is %s, there is only = \"broken\" for repair", where, tostring(raw.only))
    end

    local price, ok = readPrice(raw.price, base, say, where .. ".price")

    if not ok then
        return nil
    end

    local amount

    if raw.amount ~= nil and raw.amount ~= "full" then
        amount = whole(raw.amount, 1, U.MOST)

        if not amount then
            say("%s.amount has to be \"full\" or a whole number from 1", where)
            return nil
        end
    end

    return { price = price, amount = amount, broken = raw.only == "broken" or nil, menu = inMenu(raw.menu) }
end

local function readUpgrades(raw, family, say)
    if raw == nil or raw == false then
        return
    end

    if type(raw) ~= "table" then
        return say("upgrades has to be a list")
    end

    for i, step in ipairs(raw) do
        local where = ("upgrades, step %d"):format(i)

        if i > TIERS then
            return say("has more than %d upgrades, the rest is left out", TIERS)
        end

        local uses = type(step) == "table" and whole(step.uses, 1, U.MOST)

        if not uses then
            return say("%s needs uses from 1 to %d, it and the steps after it are left out", where, U.MOST)
        end

        known(step, STEP_KEYS, say, where)

        local price, ok = readPrice(step.price, family.base, say, where .. ".price")

        if not ok then
            return say("%s and the steps after it are left out", where)
        end

        local after = step.after or "spent"

        if not AFTER[after] then
            say("%s.after is %s, there are spent, same, share and full", where, tostring(after))
            after = "spent"
        end

        family.tiers[i + 1] = {
            uses = uses,
            label = word(step.label),
            images = readImages(step.images, say, where .. ".images"),
            price = price,
            after = after,
            menu = inMenu(step.menu),
        }
    end
end

--@ Where a number of uses belongs: the first step that has room for it, the last one otherwise
local function tierFor(family, left)
    for i, tier in ipairs(family.tiers) do
        if left <= tier.uses then
            return i - 1
        end
    end

    return #family.tiers - 1
end

local function readWas(raw, family, say)
    if raw == nil then
        return
    end

    if type(raw) ~= "table" then
        return say("was has to be a list like { old_name = 3 }")
    end

    local most = 0

    for _, tier in ipairs(family.tiers) do
        most = max(most, tier.uses)
    end

    local function add(old, left)
        if old == family.base or U.parse(old) == family.base then
            return say("was names the item itself")
        end

        family.was = family.was or {}
        family.was[old] = U.name(family.base, tierFor(family, left), left)
    end

    for old, left in pairs(raw) do
        if type(old) == "string" and old:find("%d", 1, true) then
            for n = 1, most do
                add((old:gsub("%%d", tostring(n))), n)
            end
        elseif word(old) and left == "full" then
            add(old, family.tiers[1].uses)
        elseif word(old) and whole(left, 0, U.MOST) then
            add(old, whole(left, 0, U.MOST))
        else
            say("was has an entry %s that is not understood", tostring(old))
        end
    end
end

---@param base string
---@param raw table one entry of Config.ItemUses
---@param say fun(text: string, ...)
---@return table? family
function U.family(base, raw, say)
    if type(raw) ~= "table" or raw.enabled == false then
        return nil
    end

    if #base > U.LONGEST or U.parse(base) then
        say("this name can not be used, it is too long or looks like a made one")
        return nil
    end

    local uses = whole(raw.uses, 1, U.MOST)

    if not uses then
        say("uses has to be a whole number from 1 to %d, the item stays an ordinary one", U.MOST)
        return nil
    end

    for key in pairs(raw) do
        if not KEYS[key] then
            say("does not know %s", tostring(key))
        end
    end

    local family = {
        base = base,
        stack = raw.stack ~= false,
        first = raw.first or "least",
        ending = raw.ending or "empty",
        low = tonumber(raw.low) or 0.25,
        tiers = { { uses = uses, images = readImages(raw.images, say, "images") } },
    }

    if not ORDERS[family.first] then
        say("first is %s, there are least and most", tostring(raw.first))
        family.first = "least"
    end

    if not ENDINGS[family.ending] then
        say("ending is %s, there are empty, broken and gone", tostring(raw.ending))
        family.ending = "empty"
    end

    if not (family.low >= 0 and family.low <= 1) then
        say("low has to be from 0 to 1")
        family.low = 0.25
    end

    if raw.carry ~= nil and raw.carry ~= false then
        family.carry = whole(raw.carry, 1, 2147483647)

        if not family.carry then
            say("carry has to be a whole number from 1, or false")
        end
    end

    family.refill = readWork(raw.refill, base, say, "refill")
    family.repair = readWork(raw.repair, base, say, "repair")
    readUpgrades(raw.upgrades, family, say)
    readWas(raw.was, family, say)

    for _, tier in ipairs(family.tiers) do
        if tier.uses > U.MANY then
            say("has %d uses, every one of them is an item name. Up to about %d is fine", tier.uses, U.MANY)
        end
    end

    return family
end

---@param raw any Config.ItemUses
---@param say fun(base: string, text: string, ...)
---@return table<string, table> families
function U.read(raw, say)
    local families, owners = {}, {}

    if raw == nil then
        return families
    end

    if type(raw) ~= "table" then
        say("Config.ItemUses", "has to be a table")
        return families
    end

    local bases = {}

    for base in pairs(raw) do
        bases[#bases + 1] = tostring(base)
    end

    table.sort(bases)

    for _, base in ipairs(bases) do
        families[base] = U.family(base, raw[base], function(text, ...)
            say(base, text, ...)
        end)
    end

    for _, base in ipairs(bases) do
        local was = families[base] and families[base].was

        for old in pairs(was or {}) do
            if families[old] or owners[old] then
                say(base, "was names %s, which %s has already", old, families[old] and "an entry of its own" or owners[old])
                was[old] = nil
            else
                owners[old] = base
            end
        end
    end

    return families
end

--@ What there was before stays known, so nothing in a bag, a trunk or a vault is lost when the config gets smaller
---@param families table<string, table>
---@param history table[] { name, tier, uses, label, weight }
---@return table[] left { base, tier, had, has }, has is nil for what is gone from the config
function U.remember(families, history)
    local notes = {}

    for _, row in ipairs(history) do
        local family = families[row.name]
        local tier, uses = floor(tonumber(row.tier) or 0), floor(tonumber(row.uses) or 0)

        if not family then
            family = { base = row.name, retired = true, stack = true, first = "least", ending = "empty", low = 0.25, tiers = {} }
            families[row.name] = family
        end

        family.label, family.weight = row.label, tonumber(row.weight)

        local now = family.tiers[tier + 1]

        if not now or uses > now.uses then
            family.known = family.known or {}
            family.known[tostring(tier)] = uses
            notes[#notes + 1] = { base = row.name, tier = tier, had = uses, has = now and now.uses or nil }
        end
    end

    return notes
end

--@ The most a step ever had, in the config or before
---@return integer? uses nil for a step there never was
function U.widest(family, tier)
    local now, before = family.tiers[tier + 1], family.known and family.known[tostring(tier)]
    return now and max(now.uses, before or 0) or before
end

---@param run fun(name: string, tier: integer, left: integer)
function U.each(family, run)
    for tier = 0, TIERS do
        for left = 0, U.widest(family, tier) or -1 do
            run(U.name(family.base, tier, left), tier, left)
        end
    end
end

--@ What a script gets when it asks for the item by its main name
---@return string
function U.whole(family)
    return family.retired and family.base or U.name(family.base, 0, family.tiers[1].uses)
end

--@ The number a piece is measured by. What is above it after the config got smaller counts as full
---@return integer
function U.uses(family, tier)
    local now = family.tiers[tier + 1]
    return now and now.uses or family.known and family.known[tostring(tier)] or 1
end

---@return "full"|"worn"|"low"|"empty"|"broken"
function U.state(family, tier, left)
    if left <= 0 then
        return family.ending == "broken" and "broken" or "empty"
    end

    local most = U.uses(family, tier)

    if left >= most then
        return "full"
    end

    return left <= most * family.low and "low" or "worn"
end

--@ The pictures to try, the best one first. The main one is always last
---@return string[]
function U.pictures(family, tier, left)
    local state, out = U.state(family, tier, left), {}

    --@ A step without a picture of its own looks like the one before it
    for step = tier, 0, -1 do
        local images = (family.tiers[step + 1] or {}).images

        if images then
            out[#out + 1] = images[state]

            if state ~= "full" and (step > 0 or state == "worn") then
                out[#out + 1] = images.full
            end
        end
    end

    out[#out + 1] = family.base
    return out
end

---@return string? label nil for the one of the item
function U.label(family, tier)
    for step = tier, 1, -1 do
        local label = (family.tiers[step + 1] or {}).label

        if label then
            return label
        end
    end
end

---@param order "least"|"most"
---@param a { tier: integer, left: integer }
local function before(order, a, b)
    if a.tier ~= b.tier then
        return (a.tier < b.tier) == (order == "least")
    end

    return (a.left < b.left) == (order == "least")
end

--@ The pieces of a bag in the order they are used up
---@param pieces { name: string, tier: integer, left: integer, count: integer }[]
---@return table[] the same list
function U.sort(family, pieces)
    table.sort(pieces, function(a, b)
        if a.tier == b.tier and a.left == b.left then
            return a.name < b.name
        end

        return before(family.first, a, b)
    end)

    return pieces
end

---@param amount integer
---@return integer? left nil when it has less than that
function U.spent(left, amount)
    return left >= amount and left - amount or nil
end

---@param how "refill"|"repair"
---@param amount integer? how much goes in, nil for what the config says
---@return integer? left, string? why
function U.filled(family, tier, left, how, amount)
    local work = family[how]
    local most = U.uses(family, tier)

    if left >= most then
        return nil, "full"
    end

    if U.state(family, tier, left) == "broken" and how == "refill" then
        return nil, "broken"
    end

    if how == "repair" and work and work.broken and left > 0 then
        return nil, "not_broken"
    end

    amount = amount or work and work.amount

    return amount and min(most, left + amount) or most
end

---@return integer? tier, integer|string left or why not
function U.upgraded(family, tier, left)
    local now, step = U.uses(family, tier), family.tiers[tier + 2]

    if not step then
        return nil, "highest"
    end

    if U.state(family, tier, left) == "broken" then
        return nil, "broken"
    end

    local new = step.uses

    if step.after == "same" then
        new = left
    elseif step.after == "spent" then
        new = step.uses - max(0, now - left)
    elseif step.after == "share" then
        new = floor(step.uses * min(left, now) / now + 0.5)
    end

    return tier + 1, max(0, min(step.uses, new))
end

--@ What a player can do with a piece from the menu of the bag, and what it costs
---@return table<string, { price: table[], left: integer, max: integer }>? works refill, repair and upgrade, nil when there is nothing
function U.works(family, tier, left)
    if family.retired then
        return nil
    end

    local out = {}

    for _, how in ipairs({ "refill", "repair" }) do
        local work = family[how]
        local after = work and not work.off and work.menu ~= false and U.filled(family, tier, left, how)

        if after then
            out[how] = { price = work.price, left = after, max = U.uses(family, tier) }
        end
    end

    local step = family.tiers[tier + 2]
    local to, after = U.upgraded(family, tier, left)

    if to and not step.off and step.menu ~= false then
        out.upgrade = { price = step.price, left = after, max = step.uses }
    end

    return next(out) and out or nil
end

---@return { base: string, tier: integer, left: integer, max: integer, state: string, pictures: string[] }
function U.describe(family, tier, left)
    return {
        base = family.base,
        tier = tier,
        left = left,
        max = U.uses(family, tier),
        state = U.state(family, tier, left),
        pictures = U.pictures(family, tier, left),
        alone = not family.stack or nil,
        most = family.first == "most" or nil,
    }
end

--@ Every name a screen can meet. The main name stands for a new piece
---@param families table<string, table>
---@return table<string, table> pieces
function U.pieces(families)
    local out = {}

    for base, family in pairs(families) do
        U.each(family, function(name, tier, left)
            out[name] = U.describe(family, tier, left)
        end)

        if not family.retired then
            out[base] = out[U.whole(family)]
        end

        for old, piece in pairs(family.was or {}) do
            out[old] = out[piece]
        end
    end

    return out
end

--@ The list of the client with every piece in it, made from the short one the server sends
---@param catalog table<string, table> name -> { label, weight, limit }
---@param families table<string, table>?
---@return table<string, table> catalog a new one, pieces have the main name as the fourth value
function U.expand(catalog, families)
    if not families or not next(families) then
        return catalog
    end

    local out = {}

    for name, entry in pairs(catalog) do
        out[name] = entry
    end

    for base, family in pairs(families) do
        local row = catalog[base]
        local label, weight = row and row[1] or family.label or base, row and row[2] or family.weight or 1
        local limit = family.carry or row and row[3] or -1

        U.each(family, function(name, tier)
            out[name] = { U.label(family, tier) or label, weight, limit, base }
        end)

        for old, piece in pairs(family.was or {}) do
            out[old] = out[piece]
        end
    end

    return out
end

--@ The same text for the same rules on every machine and after a JSON round trip
local function text(value)
    if type(value) == "table" then
        local keys, parts = {}, {}

        for key in pairs(value) do
            keys[#keys + 1] = key
        end

        table.sort(keys, function(a, b)
            return tostring(a) < tostring(b)
        end)

        for i, key in ipairs(keys) do
            parts[i] = tostring(key) .. "=" .. text(value[key])
        end

        return "{" .. table.concat(parts, "\31") .. "}"
    end

    return type(value) == "number" and ("%.10g"):format(value) or tostring(value)
end

U.text = text

return U
