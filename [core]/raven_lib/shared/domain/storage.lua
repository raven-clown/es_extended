RavenStorageRules = {}

local R = RavenStorageRules

local MAX_AMOUNT <const> = 2147483647
local MAX_NAME <const> = 64

R.MAX_NAME = MAX_NAME
R.BUCKET = { items = "items", accounts = "accounts", weapon = "weapons" }

function R.toAmount(v)
    v = tonumber(v)
    if not v or v ~= v or v < 1 or v > MAX_AMOUNT or v ~= math.floor(v) then
        return nil
    end
    return v
end

function R.validName(name)
    return type(name) == "string" and name ~= "" and #name <= MAX_NAME
end

function R.copyList(list)
    local out = {}
    for i = 1, #(list or {}) do
        out[i] = list[i]
    end
    return out
end

function R.rule(rule)
    local set, list = {}, rule and rule.list or {}
    for i = 1, #list do
        set[string.lower(list[i])] = true
    end
    return { type = rule and rule.type or "blacklist", set = set, list = list }
end

function R.rules(cfg)
    cfg = cfg or {}
    return {
        items = R.rule(cfg.items),
        weapons = R.rule(cfg.weapons),
        accounts = R.rule(cfg.accounts or { type = "whitelist", list = { "money", "black_money" } }),
    }
end

---@param base string? the main name of an item with a number of uses
function R.allowed(rules, kind, name, base)
    local rule = rules[kind == "weapon" and "weapons" or kind]
    if not rule then
        return false
    end
    local listed = rule.set[string.lower(name)] == true or base ~= nil and rule.set[string.lower(base)] == true
    if rule.type == "whitelist" then
        return listed
    end
    return not listed
end

function R.block(rules)
    return {
        items = { type = rules.items.type, list = rules.items.list },
        weapons = { type = rules.weapons.type, list = rules.weapons.list },
        accounts = { type = rules.accounts.type, list = rules.accounts.list },
    }
end

local function components(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    for k, v in pairs(raw) do
        if type(k) == "number" and type(v) == "string" then
            out[#out + 1] = v
        elseif type(k) == "string" and v == true then
            out[#out + 1] = k
        end
    end
    return out
end

local function weaponEntry(w)
    return { ammo = tonumber(w.ammo) or 0, tint = tonumber(w.tint or w.tintIndex) or 0, components = components(w.components) }
end

function R.normalizeWeapons(raw)
    local out = {}
    for name, value in pairs(raw or {}) do
        if type(name) == "string" and type(value) == "table" then
            name = string.upper(name)
            if value[1] ~= nil then
                local list = {}
                for i = 1, #value do
                    if type(value[i]) == "table" then
                        list[#list + 1] = weaponEntry(value[i])
                    end
                end
                if #list > 0 then
                    out[name] = list
                end
            elseif next(value) ~= nil then
                out[name] = { weaponEntry(value) }
            end
        end
    end
    return out
end

function R.normalizeCounts(raw)
    local out = {}
    for name, count in pairs(raw or {}) do
        count = tonumber(count)
        if type(name) == "string" and count and count >= 1 then
            out[name] = math.floor(count)
        end
    end
    return out
end

---@param items table? decoded items column
---@param accounts table? decoded accounts column
---@param weapons table? decoded weapons column
---@return table data { items, accounts, weapons }
function R.fromRows(items, accounts, weapons)
    return {
        items = R.normalizeCounts(items),
        accounts = R.normalizeCounts(accounts),
        weapons = R.normalizeWeapons(weapons),
    }
end

---@param w table? { ammo, tint, components }
---@return table entry the weapon as a storage keeps it
function R.storedWeapon(w)
    return { ammo = w and w.ammo or 0, tint = w and w.tint or 0, components = R.copyList(w and w.components) }
end

function R.isEmpty(data)
    return next(data.items) == nil and next(data.accounts) == nil and next(data.weapons) == nil
end

---@param weightOf fun(name: string): number
function R.used(data, mode, weightOf)
    local total = 0
    if mode == "weight" then
        for name, count in pairs(data.items) do
            total = total + weightOf(name) * count
        end
    else
        for _, count in pairs(data.items) do
            total = total + count
        end
        for _, list in pairs(data.weapons) do
            total = total + #list
        end
    end
    return total
end

function R.slotsUsed(data)
    local n = 0
    for _ in pairs(data.items) do
        n = n + 1
    end
    for _ in pairs(data.weapons) do
        n = n + 1
    end
    return n
end

---@param weightOf fun(name: string): number
function R.fits(data, rules, name, amount, weightOf)
    if rules.capacity and rules.capacity > 0 then
        local cost = amount
        if rules.mode == "weight" then
            cost = weightOf(name) * amount
        end
        --@ Three times 0.1 is a hair more than 0.3
        if R.used(data, rules.mode, weightOf) + cost > rules.capacity + 0.000001 then
            return false
        end
    end
    if rules.slots and rules.slots > 0 and data.items[name] == nil and R.slotsUsed(data) >= rules.slots then
        return false
    end
    return true
end

--@ The most of one item that still goes in, and what stands in the way of more
---@param weightOf fun(name: string): number
---@return integer most, "storage_full"|"storage_slots"|nil why
function R.room(data, rules, name, want, weightOf)
    if rules.slots and rules.slots > 0 and data.items[name] == nil and R.slotsUsed(data) >= rules.slots then
        return 0, "storage_slots"
    end
    if not rules.capacity or rules.capacity <= 0 then
        return want
    end
    local each = rules.mode == "weight" and weightOf(name) or 1
    local free = rules.capacity - R.used(data, rules.mode, weightOf)
    local most = free < 0 and 0 or each > 0 and math.min(want, math.floor(free / each + 0.000001)) or want
    while most > 0 and not R.fits(data, rules, name, most, weightOf) do
        most = most - 1
    end
    return most, most < want and "storage_full" or nil
end

--@ Why one more copy of a weapon does not go in
---@param weightOf fun(name: string): number
---@return "storage_full"|"storage_slots"|nil why
function R.weaponRefusal(data, rules, name, weightOf)
    if rules.slots and rules.slots > 0 and not data.weapons[name] and R.slotsUsed(data) >= rules.slots then
        return "storage_slots"
    end
    if rules.mode ~= "weight" and rules.capacity and rules.capacity > 0 and R.used(data, rules.mode, weightOf) + 1 > rules.capacity then
        return "storage_full"
    end
    return nil
end

function R.held(data, kind, name)
    if kind == "weapon" then
        return #(data.weapons[name] or {})
    end
    return data[kind][name] or 0
end

function R.ammoList(list)
    local out = {}
    for i = 1, #(list or {}) do
        out[i] = list[i].ammo or 0
    end
    return out
end

local function weaponCounts(weapons)
    local out = {}
    for name, list in pairs(weapons) do
        out[name] = R.ammoList(list)
    end
    return out
end

---@return table payload { i, a, w } as the client store view reads it
function R.compact(data)
    return { i = data.items, a = data.accounts, w = weaponCounts(data.weapons) }
end

---@param change table { items = set, accounts = set, weapons = set } of changed names
---@return table payload { d = true, i?, a?, w? }
function R.delta(data, change)
    local out = { d = true }
    if next(change.items) then
        local i = {}
        for name in pairs(change.items) do
            i[name] = data.items[name] or 0
        end
        out.i = i
    end
    if next(change.accounts) then
        local a = {}
        for name in pairs(change.accounts) do
            a[name] = data.accounts[name] or 0
        end
        out.a = a
    end
    if next(change.weapons) then
        local w = {}
        for name in pairs(change.weapons) do
            w[name] = R.ammoList(data.weapons[name])
        end
        out.w = w
    end
    return out
end

---@param bucket table? { tokens, at } or nil for a first request
---@return table bucket, boolean limited
function R.spend(bucket, now, burst, refill)
    if not bucket then
        return { tokens = burst - 1, at = now }, false
    end
    bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.at) / refill)
    bucket.at = now
    if bucket.tokens < 1 then
        return bucket, true
    end
    bucket.tokens = bucket.tokens - 1
    return bucket, false
end

---@return string? name, integer? amount, table? pick nil when the request is not a valid move
function R.parseMove(act, kind, name, amount)
    if act ~= "put" and act ~= "take" then
        return nil
    end
    if kind ~= "items" and kind ~= "accounts" and kind ~= "weapon" then
        return nil
    end
    if not R.validName(name) then
        return nil
    end
    if kind == "weapon" then
        local pick
        if type(amount) == "table" then
            pick = { slot = R.toAmount(amount.slot), ammo = tonumber(amount.ammo) }
        end
        return string.upper(name), 1, pick
    end
    amount = R.toAmount(amount)
    if not amount then
        return nil
    end
    return name, amount
end

---@param list table[] stored copies of one weapon
---@param pick table? { slot, ammo } the copy the player chose
---@return integer? index
function R.pickWeapon(list, pick)
    if not pick then
        return #list
    end
    local s = pick.slot and list[pick.slot]
    if s and (pick.ammo == nil or (s.ammo or 0) == pick.ammo) then
        return pick.slot
    end
    if pick.ammo then
        for i = 1, #list do
            if (list[i].ammo or 0) == pick.ammo then
                return i
            end
        end
    end
    return nil
end

function R.purgeName(kind, name)
    if (kind ~= "items" and kind ~= "weapon") or type(name) ~= "string" or #name > MAX_NAME or not name:match("^[%w_%-%.]+$") then
        return nil
    end
    return kind == "weapon" and string.upper(name) or name
end

function R.capacityText(used, rules)
    if not rules.capacity or rules.capacity <= 0 then
        return nil
    end
    if rules.mode == "weight" then
        return ("%.1f / %.1f"):format(used, rules.capacity)
    end
    return ("%d / %d"):format(math.floor(used), math.floor(rules.capacity))
end

---@param itemLabel fun(name: string): string?
---@param weaponLabel fun(name: string): string?
---@param accountLabel fun(name: string): string?
function R.snapshot(data, itemLabel, weaponLabel, accountLabel)
    local accounts, inventory, loadout = {}, {}, {}
    for name, money in pairs(data.accounts) do
        accounts[#accounts + 1] = { name = name, label = accountLabel(name) or name, money = money }
    end
    for name, count in pairs(data.items) do
        inventory[#inventory + 1] = { name = name, label = itemLabel(name) or name, count = count }
    end
    for name, list in pairs(data.weapons) do
        loadout[#loadout + 1] = { name = name, label = weaponLabel(name) or name, ammo = #list }
    end
    return { accounts = accounts, inventory = inventory, loadout = loadout }
end
