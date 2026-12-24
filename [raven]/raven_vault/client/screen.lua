local Inventory = Config.Inventory
local Owned = OwnedRules
local L = Config.Locale

--@ What is on the screen: one or two vaults, or the list of them. The server knows every vault by the number n it opened with

Screen = {}

local LIST <const> = "raven_vault:list"
--@ A vault the server still loads when the player closes the window is sent back, for this long in ms
local LATE <const> = 5000
local KIND_NUMBERS <const> = { items = 1, accounts = 2, weapon = 3 }
--@ A price says item and account, the lists on the screen items and accounts
local SCREEN_KINDS <const> = { item = "items", account = "accounts", weapon = "weapon" }

--@ A copy of config.inventory.client.lua from before 2.11.0 can not answer what a page asks for, so it gets no pages
local pagesWork = Inventory.events.panel ~= nil and Inventory.page ~= nil

local kinds = {}
for key, cfg in pairs(Config.Vaults) do
    kinds[key] = Owned.read(cfg, nil, Config.Features)
end
Screen.kinds = kinds

--@ open[1] and open[2] = { id, cid, n, key, header, admin }
local open = {}
--@ Vaults of the list that is shown, by their number in it
local listed = nil
local pending = false
local lateUntil = 0

local notice = RavenNotice.new(L, Config.FrameworkItemLabel)

function Screen.say(...)
    Config.Hooks.Notify(notice.read(...))
end

--@ Why a hook of config.functions.client.lua said no
function Screen.refused(why)
    if why then
        Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
    end
end

function Screen.busy()
    return open[1] ~= nil or listed ~= nil
end

--@ The key was pressed again, what comes now was asked for
function Screen.fresh()
    pending, lateUntil = false, 0
end

local function byContainer(cid)
    for slot = 1, 2 do
        if open[slot] and open[slot].cid == cid then
            return open[slot], slot
        end
    end
end

local function byNumber(n)
    for slot = 1, 2 do
        if open[slot] and open[slot].n == n then
            return open[slot], slot
        end
    end
end

--@ What cannot go in or out, by vault. An admin may take anything
local blocks = {}

local function blockOf(key, admin)
    if admin then
        local all = { type = "blacklist", list = {} }
        return { items = all, weapons = all, accounts = all }
    end
    if not blocks[key] then
        blocks[key] = RavenStorageRules.block(RavenStorageRules.rules(Config.Vaults[key].rules))
    end
    return blocks[key]
end

local function titled(header, count)
    return count and (header .. "  " .. count) or header
end

local function priceOf(price)
    local out = {}
    for i = 1, #price do
        out[i] = { kind = SCREEN_KINDS[price[i].kind], name = price[i].name, count = price[i].count, keep = price[i].keep }
    end
    return out
end

local function levelsOf(kind)
    if not kind.levels then
        return nil
    end
    local out = {}
    for i, level in ipairs(kind.levels) do
        out[i] = { capacity = level.capacity, slots = level.slots, price = priceOf(level.price) }
    end
    return out
end

local function names()
    local rules = Config.Names or {}
    return { least = rules.least or 1, most = rules.most or 24 }
end

--@ The header of an admin is "label - player", the screen shows the label by itself
local function whoseOf(header, label)
    if not header then
        return nil
    end
    local front = label .. " - "
    return header:sub(1, #front) == front and header:sub(#front + 1) or header
end

--@ raw is what the server sends about an open vault: { r rights, l level, m name, o owner, q mine, d made, c listed, t two }
local function infoOf(vault, raw)
    local cfg, kind = Config.Vaults[vault.key], kinds[vault.key]
    local rights = raw.r or 0
    local manages = Owned.has(rights, "manage")
    local shares = kind.share and (raw.d or not vault.admin)
    return {
        name = raw.m,
        owner = raw.o or whoseOf(vault.title, cfg.label),
        mine = raw.q == true,
        rights = {
            put = Owned.has(rights, "put"),
            take = Owned.has(rights, "take"),
            history = Owned.has(rights, "history") and (Config.History == nil or Config.History.enabled ~= false),
            manage = manages,
            craft = Owned.has(rights, "craft"),
        },
        crafting = kind.craft,
        list = raw.c == true and Inventory.picker ~= nil,
        two = raw.t == true and Inventory.picker ~= nil,
        share = shares and { offer = kind.share.offer, most = kind.share.most, range = Config.ShareDistance or 5.0 } or nil,
        rename = kind.rename and manages and names() or false,
        leave = kind.share ~= nil and not raw.q and not vault.admin,
        delete = raw.d == true and kind.delete and (raw.q == true or kind.shared and manages),
        level = raw.l or 0,
        start = { capacity = kind.capacity, slots = kind.slots },
        --@ The group decides how big its vault is, nobody buys a level there
        levels = not kind.group and levelsOf(kind) or nil,
    }
end

--@ Forgets everything that is open. The hooks hear about each vault
local function clear()
    local before = open
    open, listed = {}, nil
    if pending then
        pending, lateUntil = false, GetGameTimer() + LATE
    end
    for slot = 1, 2 do
        if before[slot] then
            RavenHooks.run("Closed", before[slot].id, before[slot].key)
        end
    end
    return before[1] ~= nil
end

--@ True for an answer to something asked before the window was closed
local function late()
    pending = false
    local yes = lateUntil > 0 and GetGameTimer() < lateUntil and not Screen.busy()
    lateUntil = 0
    return yes
end

RegisterNetEvent("raven_vault:opened", function(id, key, snapshot, count, admin, header, info)
    local cfg = Config.Vaults[key]
    local raw = type(info) == "table" and info or nil
    local n = raw and raw.n or nil
    if not cfg or late() then
        return TriggerServerEvent("raven_vault:close", n)
    end
    local slot = raw and raw.s == 2 and open[1] and 2 or 1
    local vault = { id = id, cid = "vault:" .. id, n = n, key = key, title = header, header = header or cfg.label, admin = admin == true }
    local _, slots = Owned.room(kinds[key], raw and raw.l or 0)
    local all = raw ~= nil and Config.MoveAll ~= false and Inventory.events.all ~= nil
    local ok = Inventory.open({
        id = vault.cid,
        slot = Screen.busy() and slot or nil,
        store = snapshot,
        block = blockOf(key, admin),
        title = titled(vault.header, count),
        label = cfg.label,
        icon = cfg.icon or "lucide:vault",
        slots = slots,
        part = all,
        all = all,
        info = raw and pagesWork and infoOf(vault, raw) or nil,
    })
    if not ok then
        return TriggerServerEvent("raven_vault:close", n)
    end
    local before = open[slot]
    open[slot] = vault
    if slot == 1 then
        listed = nil
    end
    if before then
        RavenHooks.run("Closed", before.id, before.key)
    end
    RavenHooks.run("Opened", id, key)
end)

RegisterNetEvent("raven_vault:info", function(n, raw)
    local vault = byNumber(n)
    if vault and pagesWork and Inventory.info and type(raw) == "table" then
        local _, slots = Owned.room(kinds[vault.key], raw.l or 0)
        Inventory.info(vault.cid, { info = infoOf(vault, raw), slots = slots })
    end
end)

--@ rows = { k type, m name, l level, o owner, u used, z slots used, n when it is open, b others use it and there is no place left },
--@ new = { k type, c how many they created, j how many they joined, f not allowed }
RegisterNetEvent("raven_vault:list", function(rows, new)
    if not Inventory.picker or late() then
        return
    end
    local data = { id = LIST, names = names(), rows = {}, new = {} }
    local keys = {}
    for i, row in ipairs(rows) do
        local cfg, kind = Config.Vaults[row.k], kinds[row.k]
        local capacity, slots = Owned.room(kind, row.l or 0)
        local shown = row.n and byNumber(row.n)
        keys[i] = row.k
        data.rows[i] = {
            id = shown and shown.cid or "row:" .. i,
            label = cfg.label,
            icon = cfg.icon or "lucide:vault",
            name = row.m,
            owner = row.o,
            level = row.l,
            used = row.u,
            slotsUsed = row.z,
            capacity = capacity,
            slots = slots,
            full = row.b,
        }
    end
    for i, entry in ipairs(new) do
        local cfg, kind = Config.Vaults[entry.k], kinds[entry.k]
        local count, most = Owned.tally(kind, entry.c, entry.j or 0)
        data.new[i] = {
            key = entry.k,
            label = cfg.label,
            icon = cfg.icon or "lucide:vault",
            capacity = kind.capacity,
            slots = kind.slots,
            count = count,
            most = most,
            unnamed = not kind.rename or nil,
            locked = entry.f == true,
            price = priceOf(kind.create.price),
        }
    end
    if Inventory.picker(data) then
        listed = keys
    end
end)

RegisterNetEvent("raven_vault:people", function(n, rows, owner)
    local vault = byNumber(n)
    if not vault or not Inventory.page then
        return
    end
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = { n = row[1], name = row[2], rights = row[3], me = row[4] == true }
    end
    Inventory.page(vault.cid, "people", { owner = owner, rows = out })
end)

--@ The names travel once. more says that there are older lines, first that every name before is forgotten
RegisterNetEvent("raven_vault:history", function(n, rows, people, more, first)
    local vault = byNumber(n)
    if not vault or not Inventory.page then
        return
    end
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = { n = row[1], at = row[2], who = row[3], act = row[4], kind = Owned.KINDS[row[5]], name = row[6], amount = row[7] }
    end
    Inventory.page(vault.cid, "history", { rows = out, names = people, more = more == true, first = first == true })
end)

local function labels(list, count)
    local out = {}
    for i, entry in ipairs(list) do
        out[i] = Config.FrameworkItemLabel(entry[2])
    end
    return table.concat(out, ", ") .. (count > #out and ", ..." or "")
end

--@ After moving everything: why nothing went, or what did not fit
RegisterNetEvent("raven_vault:stayed", function(message, list, count)
    if message then
        return Screen.say(message)
    end
    if L.some_stayed then
        Config.Hooks.Notify(("%s: %s"):format(L.some_stayed:format(count), labels(list, count)), "info", "some_stayed")
    end
end)

RegisterNetEvent("raven_vault:update", function(id, snapshot, count)
    for slot = 1, 2 do
        local vault = open[slot]
        if vault and vault.id == id then
            Inventory.update(vault.cid, snapshot, count and titled(vault.header, count) or nil)
        end
    end
end)

--@ One of two vaults is closed, the other one stays
RegisterNetEvent("raven_vault:gone", function(n, reason)
    local vault, slot = byNumber(n)
    if vault then
        table.remove(open, slot)
        if Inventory.drop then
            Inventory.drop(vault.cid)
        end
        RavenHooks.run("Closed", vault.id, vault.key)
    end
    if reason then
        Screen.say(reason)
    end
end)

RegisterNetEvent("raven_vault:closed", function(reason)
    if open[1] then
        clear()
        Inventory.close()
    end
    if reason then
        Screen.say(reason)
    end
end)

--@ What the hooks say to a move. One between two vaults is a take and a put
local function mayMove(vault, target, act, kind, name, amount)
    local ok, why = RavenHooks.allow("WillMove", target and "take" or act, kind, name, amount, vault.key)
    if ok and target then
        ok, why = RavenHooks.allow("WillMove", "put", kind, name, amount, target.key)
    end
    return ok, why
end

AddEventHandler(Inventory.events.action, function(cid, act, kind, name, amount, opts)
    local vault = byContainer(cid)
    if not vault then
        return
    end
    opts = type(opts) == "table" and opts or {}
    local target = act == "pass" and byContainer(opts.to) or nil
    if act == "pass" and not target then
        return
    end
    local ok, why = mayMove(vault, target, act, kind, name, amount)
    if not ok then
        return Screen.refused(why)
    end
    TriggerServerEvent("raven_vault:action", act, kind, name, amount, vault.n, opts.part or nil, target and target.n or nil)
end)

AddEventHandler(Inventory.events.closed, function(cid)
    if (cid == LIST and Screen.busy() or byContainer(cid)) and clear() then
        TriggerServerEvent("raven_vault:close")
    end
end)

if Inventory.events.all then
    --@ list = { { kind, name, count }, ... }
    AddEventHandler(Inventory.events.all, function(cid, act, list, to)
        local vault = byContainer(cid)
        local target = act == "pass" and byContainer(to) or nil
        if not vault or act == "pass" and not target then
            return
        end
        local out, reason = {}, nil
        for _, entry in ipairs(list) do
            local ok, why = mayMove(vault, target, act, entry.kind, entry.name, entry.count)
            if ok then
                out[#out + 1] = { KIND_NUMBERS[entry.kind], entry.name }
            else
                reason = reason or why
            end
        end
        if #out == 0 then
            return Screen.refused(reason)
        end
        TriggerServerEvent("raven_vault:all", act, out, vault.n, target and target.n or nil)
    end)
end

local function int(value)
    return math.tointeger(tonumber(value))
end

local function side(data)
    return int(data.slot) == 2 and 2 or 1
end

--@ Asks for a vault, unless the hook of the player's side says no
local function want(key, ...)
    local ok, why = RavenHooks.allow("CanOpen", key)
    if not ok then
        return Screen.refused(why)
    end
    pending = true
    TriggerServerEvent(...)
end

local lists = {
    list = function()
        pending = true
        TriggerServerEvent("raven_vault:look")
    end,
    pick = function(data)
        local index = int(data.index)
        if listed and listed[index] then
            want(listed[index], "raven_vault:pick", index, side(data))
        end
    end,
    create = function(data)
        if kinds[data.key] and kinds[data.key].create then
            want(data.key, "raven_vault:create", data.key, type(data.name) == "string" and data.name ~= "" and data.name or nil, side(data))
        end
    end,
}

--@ What goes to the server for each thing of the pages: the values after the name
local pages = {
    people = function() end,
    leave = function() end,
    delete = function() end,
    share = function(data) return int(data.target) end,
    rights = function(data) return int(data.member), int(data.right), data.on == true end,
    remove = function(data) return int(data.member) end,
    rename = function(data) return type(data.name) == "string" and data.name or "" end,
    upgrade = function(data) return int(data.level) end,
    history = function(data) return int(data.before) or 0, int(data.person), int(data.act) end,
}

if Inventory.events.panel then
    AddEventHandler(Inventory.events.panel, function(cid, act, data)
        local vault = byContainer(cid)
        if not vault and (cid ~= LIST or not listed) then
            return
        end
        if lists[act] then
            return lists[act](data)
        end
        if not vault then
            return
        end
        if act == "close" then
            TriggerServerEvent("raven_vault:close", vault.n)
        elseif pages[act] then
            TriggerServerEvent("raven_vault:manage", vault.n, act, pages[act](data))
        end
    end)
end
