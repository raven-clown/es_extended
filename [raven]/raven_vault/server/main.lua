local Rules, Owned = VaultRules, OwnedRules

local store = RavenStorage.new({
    table = "raven_vault",
    key = "id",
    event = "raven_vault:update",
    flushInterval = Config.FlushInterval,
    idle = Config.IdleUnload,
    adapter = {
        db = {
            ready = Config.DatabaseReady,
            prepare = Config.DatabaseCreate,
            fetch = function(_, _, id)
                return Config.DatabaseLoad(id)
            end,
            fetchMany = function(_, _, ids)
                return Config.DatabaseLoadMany(ids)
            end,
            save = function(_, _, rows)
                return Config.DatabaseSave(rows)
            end,
            delete = function(_, _, ids)
                return Config.DatabaseDelete(ids)
            end,
            find = function(_, _, column, name, after, limit)
                return Config.DatabaseFind(column, name, after, limit)
            end,
            rename = function(_, _, old, new)
                return Config.DatabaseRename(old, new)
            end,
        },
    },
})

local vaults = {}
--@ sessions[playerId] = { first vault, second vault }, one entry for each vault on the screen
local sessions = {}
local configs = {}
local people = {}
local OPEN_RULES = RavenStorage.rules({
    items = { type = "blacklist", list = {} },
    weapons = { type = "blacklist", list = {} },
    accounts = { type = "blacklist", list = {} },
})
--@ An older copy of the locale file has no text for the exact reasons
local exact = Config.Locale.storage_slots ~= nil and Config.Locale.player_limit ~= nil
OPEN_RULES.admin = true
OPEN_RULES.exact = exact
local ALL <const> = Owned.ALL
local MOST_WANTED <const> = 200
local ONCE <const> = 1
--@ Weapons that go with one press, each of them is a move of its own
local MOST_COPIES <const> = 100
local vaultCount = 0

for key, cfg in pairs(Config.Vaults) do
    local kind = Owned.read(cfg, function(text, ...)
        Console.warning("config", "Config.Vaults.%s: %s", key, text:format(...))
    end, Config.Features)
    if kind.kept and not Registry.on then
        Console.warning("config", "Config.Vaults.%s: create, share, levels and names need the functions of the new config.database.lua", key)
        kind.create, kind.share, kind.levels, kind.rename, kind.made, kind.kept = nil, nil, nil, false, false, false
    end

    local items = cfg.item
    if type(items) == "string" then
        items = { items }
    end

    local rules = RavenStorage.rules(cfg.rules)
    vaults[key] = {
        key = key,
        cfg = cfg,
        kind = kind,
        rules = rules,
        made = {},
        --@ What an admin may put in: only what the owner can take out again, with no capacity limit
        adminPut = { items = rules.items, weapons = rules.weapons, accounts = rules.accounts, admin = true, exact = exact },
        items = items,
    }
    if kind.automatic then
        configs[key] = cfg
    end
    vaultCount = vaultCount + 1
end
Console.loaded(vaultCount, "vaults")

Vault = { store = store, types = vaults, sessions = sessions }

local function notify(playerId, key, ...)
    Config.FrameworkNotify(playerId, key, "error", ...)
end

Vault.notify = notify

--@ The rules of a vault at its level, for someone with these rights
local function rulesAt(v, level, rights)
    local id = level * 4 + (rights & 3)
    local rules = v.made[id]
    if not rules then
        local capacity, slots = Owned.room(v.kind, level)
        rules = {
            items = v.rules.items,
            weapons = v.rules.weapons,
            accounts = v.rules.accounts,
            mode = v.cfg.mode or Config.Mode,
            capacity = capacity,
            slots = slots,
            --@ Bound items stay out of a vault others can be let into, also while sharing is turned off
            personal = not v.cfg.shared and not v.cfg.share and not v.kind.group,
            exact = exact,
            canPut = Owned.has(rights, "put"),
            canTake = Owned.has(rights, "take"),
        }
        v.made[id] = rules
    end
    return rules
end

--@ How much goes into a vault, whoever looks
local function roomOf(v, id)
    local record = v.kind.group and Groups.any(v, id) or v.kind.kept and Registry.get(id) or nil
    return rulesAt(v, Owned.level(v.kind, record), ALL)
end

Vault.roomOf = roomOf

--@ nil for a kind of vault nobody has without creating it
local function storageId(player, v)
    if v.kind.group then
        local record = Groups.record(v, player.identifier)
        return record and record.id
    end
    if not v.kind.automatic then
        return nil
    end
    return Rules.storageId(v.cfg, v.key, player.identifier)
end

--@ Reads what is known about the vaults of a player. False when the database is not there
local function know(playerId, player)
    people[player.identifier] = playerId
    return Registry.load(player.identifier)
end

local function recordOf(v, id, player)
    if not v.kind.kept then
        return nil
    end
    local record = Registry.get(id)
    if record and record.made and record.key ~= v.key then
        return nil
    end
    return record or id == storageId(player, v) and Registry.automatic(id, v.key, Owned.owner(v.cfg.shared, v.key, player.identifier)) or nil
end

Vault.recordOf = recordOf

---@return integer|nil rights
local function rightsOf(player, v, record)
    return Owned.rights(v.kind, v.cfg, v.key, player, record)
end

Vault.rightsOf = rightsOf

local function sessionRights(player, s)
    --@ Staff look and move, they do not run the vault
    return s.admin and ALL & ~Owned.RIGHTS.manage or rightsOf(player, vaults[s.key], s.record)
end

--@ The rights as the screen knows them. Without a history there is nothing to read
local function shownRights(player, s)
    local rights = sessionRights(player, s) or 0
    return History.on and vaults[s.key].kind.history and rights or rights & ~Owned.RIGHTS.history
end

Vault.sessionRights = sessionRights

local function within(playerId, coords, radius, bucket)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return false
    end
    if bucket ~= nil and GetPlayerRoutingBucket(playerId) ~= bucket then
        return false
    end
    return #(GetEntityCoords(ped) - coords) <= radius + Config.DistanceSlack
end

Vault.within = within

local function forget(playerId, s)
    store:unwatch(s.id, playerId)
    RavenHooks.run("OnClosed", playerId, s.key, s.id)
end

--@ Lets go of one of the vaults a player has open. The other one moves up
local function drop(playerId, s, reason)
    local mine = sessions[playerId]
    local at = mine and (mine[1] == s and 1 or mine[2] == s and 2)
    if not at then
        return
    end
    table.remove(mine, at)
    if #mine == 0 then
        sessions[playerId] = nil
    end
    forget(playerId, s)
    local message = reason and Config.FrameworkMessage(reason, "error") or nil
    if #mine == 0 then
        TriggerClientEvent("raven_vault:closed", playerId, message)
    else
        TriggerClientEvent("raven_vault:gone", playerId, s.n, message)
    end
end

Vault.drop = drop

local function close(playerId, reason)
    local mine = sessions[playerId]
    if not mine then
        return
    end
    sessions[playerId] = nil
    for i = 1, #mine do
        forget(playerId, mine[i])
    end
    TriggerClientEvent("raven_vault:closed", playerId, reason and Config.FrameworkMessage(reason, "error") or nil)
end

Vault.close = close

local function accessError(playerId, player, v, s)
    local err = Rules.accessError(player, v, s, function()
        return within(playerId, s.coords, s.radius, s.bucket or v.cfg.bucket)
    end)
    if err or s.admin then
        return err
    end
    if v.kind.group then
        Groups.look(v, s.record, player.identifier)
    elseif s.record and Registry.get(s.id) ~= s.record then
        return "no_access"
    end
    return rightsOf(player, v, s.record) == nil and "no_access" or nil
end

Vault.accessError = accessError

---@param actor number|string|nil who did it
---@param ids string|string[]|nil the vaults it is about
---@param target number|string|nil who it was done to
---@param discord boolean|nil false keeps it in raven_logs only
local function log(title, message, actor, ids, target, discord)
    if Config.Logs and Config.Logs[title] == false then
        return
    end
    local refs = {}
    for i, id in ipairs(type(ids) == "table" and ids or { ids }) do
        refs[i] = "raven_vault:" .. id
    end
    RavenStorage.log(Config.LogName, title, message, actor, { refs = refs, target = target, discord = discord })
end

Vault.log = log

--@ The owner of an open vault that belongs to someone else, so it shows in the history of the owner too
local function hostOf(player, s)
    local record = s.record
    if record and not record.group and not vaults[s.key].cfg.shared and record.owner ~= player.identifier then
        return record.owner
    end
end

Vault.hostOf = hostOf

--@ What a client needs to show about an open vault besides what is in it
local function describe(player, s)
    local v, record = vaults[s.key], s.record
    local mine = record and record.owner == player.identifier
    s.shown, s.level = shownRights(player, s), Owned.level(v.kind, record)
    return {
        r = s.shown,
        l = s.level,
        m = record and record.name or nil,
        o = record and not v.cfg.shared and not mine and not s.admin and record.ownerName or nil,
        q = mine or nil,
        d = record and record.made or nil,
        c = s.listed or nil,
        t = s.two or nil,
    }
end

--@ Tells everyone who has a vault open that its name, level or rights are different now
local function describeAll(id)
    for playerId, mine in pairs(sessions) do
        for i = 1, #mine do
            local s = mine[i]
            if s.id == id then
                local player = Config.FrameworkPlayer(playerId, { "identifier", "job" })
                if player then
                    TriggerClientEvent("raven_vault:info", playerId, s.n, describe(player, s))
                end
            end
        end
    end
end

Vault.describeAll = describeAll

--@ How many others use a vault that has no place left for this player, and how many can. nil when there is one
---@param crafting boolean|nil A script asks, and the vault may not count those
local function crowd(v, id, playerId, crafting)
    local users = v.kind.users
    if not users or not users.most or crafting and not users.crafting then
        return nil
    end
    local others = Seats.others(id, sessions, playerId)
    if others < users.most then
        return nil
    end
    return others, users.most
end

Vault.crowd = crowd

local handles = 0

---@param opts table { place, id, admin, remote, title, slot, listed }
local function begin(playerId, key, opts)
    local v, player = vaults[key], Config.FrameworkPlayer(playerId)
    if not v or not player then
        return false
    end
    if not Config.UseWhileDead and not opts.admin and Config.FrameworkDead and Config.FrameworkDead(playerId) then
        return false
    end

    local slot = opts.slot or 1
    local mine = sessions[playerId]
    local before = mine and mine[slot]
    if not opts.slot then
        close(playerId)
    end

    local place = opts.place
    local s = { key = key, admin = opts.admin == true, remote = opts.remote == true, listed = opts.listed == true }
    if not s.remote and not s.admin then
        if not place then
            return false
        end
        s.coords, s.radius, s.bucket, s.two = place.coords, place.radius, place.bucket, place.two and opts.listed == true
    end

    local function refused()
        local err = accessError(playerId, player, v, s)
        if err == "need_item" then
            notify(playerId, err, v.items[1])
        elseif err then
            notify(playerId, err)
        end
        if err then
            return true
        end
        local others, most = nil, nil
        if not s.admin then
            others, most = crowd(v, s.id, playerId)
        end
        if others then
            notify(playerId, "in_use", others, most)
        end
        return others ~= nil
    end

    if v.kind.group then
        s.record = s.admin and Groups.any(v, opts.id) or not s.admin and Groups.record(v, player.identifier, opts.id) or nil
        s.id = s.record and s.record.id
    else
        s.id = opts.id or storageId(player, v)
    end
    if not s.id then
        notify(playerId, "no_access")
        return false
    end
    if v.kind.group then
        --@ Known already, nothing about it is in the registry
    elseif v.kind.kept and not s.admin then
        if not know(playerId, player) then
            notify(playerId, "unavailable")
            return false
        end
        s.record = recordOf(v, s.id, player)
        if not s.record then
            notify(playerId, "no_access")
            return false
        end
    elseif s.admin then
        s.record = v.kind.kept and Registry.find(s.id) or nil
    elseif s.id ~= storageId(player, v) then
        notify(playerId, "no_access")
        return false
    end
    if refused() then
        return false
    end
    s.title = opts.title

    local allowed, why = RavenHooks.allow("CanOpen", playerId, key, s.id)
    if not allowed then
        notify(playerId, why or "no_access")
        return false
    end

    if not store:load(s.id) then
        notify(playerId, "unavailable")
        return false
    end
    --@ The hook or the database may have taken a while, and the player may have walked off or lost the vault
    if not GetPlayerName(playerId) or refused() then
        return false
    end

    --@ And closed the first one, or opened this one next to it
    mine = sessions[playerId]
    if slot == 2 and not (mine and mine[1] and mine[1].two) then
        return false
    end
    local other = mine and mine[3 - slot]
    if other and other.id == s.id then
        return false
    end

    --@ Opening the vault that is still open again is paid already
    local paid = before ~= nil and not before.admin and before.id == s.id
    local cost = not s.admin and not paid and v.cfg.cost
    if cost then
        local count = cost.count or 1
        if player.count(cost.item) < count or not player.removeItem(cost.item, count) then
            notify(playerId, "need_item", cost.item)
            return false
        end
    end

    handles = handles + 1
    s.n, s.at = handles, GetGameTimer()
    if not mine then
        mine = {}
        sessions[playerId] = mine
    end
    if mine[slot] then
        forget(playerId, mine[slot])
    end
    mine[slot] = s
    store:watch(s.id, playerId)

    if s.record and s.record.owner == player.identifier and player.name then
        local name = Owned.clip(player.name())
        if s.record.ownerName ~= name then
            s.record.ownerName = name
            --@ Only worth a row when there is one already
            if s.record.made then
                Registry.touch(s.record)
            end
        end
    end

    local info = describe(player, s)
    info.s = slot
    info.n = s.n
    TriggerClientEvent("raven_vault:opened", playerId, s.id, key, store:compact(s.id), store:capacityText(s.id, roomOf(v, s.id)), s.admin or nil, s.title, info)
    local host = hostOf(player, s)
    if not s.admin and (host or v.cfg.shared or v.kind.group) then
        log("Vault open", ("%s [%d] opened %s"):format(player.name(), playerId, s.id), playerId, s.id, host, false)
    end
    RavenHooks.run("OnOpened", playerId, key, s.id)
    return true
end

local opening = {}

--@ One at a time for each player, a second press while the first still waits does nothing
local function alone(playerId, what, run, ...)
    if not playerId or opening[playerId] then
        return false
    end
    opening[playerId] = true
    local ok, result = pcall(run, playerId, ...)
    opening[playerId] = nil
    if not ok then
        Console.error("vaults", "%s for %s (id %s) failed: %s", what, GetPlayerName(playerId), playerId, tostring(result))
        return false
    end
    return result
end

Vault.alone, Vault.begin, Vault.know = alone, begin, know

local function open(playerId, key, opts)
    return alone(playerId, "opening " .. tostring(key), begin, key, opts or {})
end

--@ Every place of the config, by the name of its vault and its number. Config.Points are under false
local places = { [false] = {} }

local function placeOf(at, cfg, keys)
    local known = {}
    for _, key in ipairs(keys) do
        if vaults[key] then
            known[#known + 1] = key
        else
            Console.warning("config", "a place opens %s, which is not in Config.Vaults", tostring(key))
        end
    end
    local two = at.two
    if two == nil then
        two = Config.Two
    end
    return { coords = at.coords, radius = at.radius or 1.5, bucket = at.bucket or cfg.bucket, jobs = cfg.jobs, keys = known, two = two == true }
end

for key, v in pairs(vaults) do
    places[key] = {}
    for index, at in ipairs(v.cfg.locations or {}) do
        local keys = { key }
        for _, more in ipairs(at.vaults or {}) do
            keys[#keys + 1] = more
        end
        --@ The vault keeps its own jobs and routing bucket, other kinds at its place have theirs
        places[key][index] = placeOf(at, {}, keys)
    end
end
for index, at in ipairs(Config.Points or {}) do
    places[false][index] = placeOf(at, at, at.vaults or {})
end

function Vault.place(where, index)
    local list = places[where or false]
    return list and math.type(index) == "integer" and list[index] or nil
end

RegisterNetEvent("raven_vault:open", function(key, locIndex)
    local playerId = source
    if RavenStorage.limited(playerId, "open", 3, 1000) then
        return
    end
    if type(key) ~= "string" or not vaults[key] or math.type(locIndex) ~= "integer" then
        return
    end
    open(playerId, key, { place = places[key][locIndex] })
end)

---@return table|nil session
local function sessionOf(playerId, n)
    local mine = sessions[playerId]
    if not mine then
        return nil
    end
    if n == nil then
        return mine[1]
    end
    return mine[1].n == n and mine[1] or mine[2] and mine[2].n == n and mine[2] or nil
end

Vault.session = sessionOf

RegisterNetEvent("raven_vault:close", function(n)
    local playerId = source
    if n == nil then
        return close(playerId)
    end
    local s = sessionOf(playerId, n)
    if s then
        drop(playerId, s)
    end
end)

--@ The player did something with this vault, so it does not close by itself
local function used(s)
    s.at = GetGameTimer()
end

Vault.used = used

--@ The player when they may still use this vault. Closes it when they may not
local function still(playerId, s, fields)
    local player, v = Config.FrameworkPlayer(playerId, fields), vaults[s.key]
    if not player or not v then
        close(playerId)
        return nil
    end
    local err = accessError(playerId, player, v, s)
    if err then
        drop(playerId, s, err)
        return nil
    end
    return player, v
end

Vault.still = still

local function rulesFor(player, v, s, act)
    if s.admin then
        return act == "put" and v.adminPut or OPEN_RULES
    end
    return rulesAt(v, Owned.level(v.kind, s.record), rightsOf(player, v, s.record) or 0)
end

--@ For moves of many things at once: the bag is sent once at the end
local function later(rules)
    return setmetatable({ later = true }, { __index = rules })
end

local function record(player, s, act, kind, name, amount)
    local v = vaults[s.key]
    Groups.moved(v, s.id)
    if not v.kind.history or s.admin and Config.History and Config.History.staff == false then
        return
    end
    --@ Which one of the staff it was is in the log, not in the vault
    History.add(s.id, s.admin and History.STAFF or player.identifier, s.admin and "" or player.name(), act, kind, name, amount)
end

local function announce(s)
    --@ Only the count: every viewer keeps the header they opened with
    store:broadcast(s.id, store:capacityText(s.id, roomOf(vaults[s.key], s.id)))
end

local function plainName(kind, name)
    return kind == "weapon" and type(name) == "string" and name:upper() or name
end

--@ What a member may take out of the vault of their group by hand. Nothing waits between this and the move
---@return any amount, boolean|string|nil fewer nil with the reason when nothing may go out
local function allowance(player, v, s, kind, name, amount)
    if not Owned.has(rightsOf(player, v, s.record), "take") or not RavenStorage.validName(name) then
        --@ The storage says why not
        return amount, false
    end
    local left = Groups.left(s.record, player.identifier, kind, plainName(kind, name))
    if not left then
        return amount, false
    end
    if left < 1 then
        return nil, "day_limit"
    end
    local wanted = RavenStorage.toAmount(amount)
    if kind == "weapon" or not wanted or wanted <= left then
        return amount, false
    end
    return left, true
end

--@ One move with its rules, hooks and history. The caller tells the player, the viewers and the log
---@param to table|nil The session of the vault it goes to, nil is the bag
---@param opts table { part, later }
---@return boolean ok, string|nil why, integer|nil moved
local function shift(playerId, s, to, act, kind, name, amount, opts)
    local player, v = still(playerId, s, RavenStorage.MOVE_FIELDS)
    if not player or to and not still(playerId, to, RavenStorage.MOVE_FIELDS) then
        return false
    end
    local out = to and "take" or act
    local allowed, refusal = RavenHooks.allow("WillMove", playerId, s.key, s.id, out, kind, name, amount)
    if allowed and to then
        allowed, refusal = RavenHooks.allow("WillMove", playerId, to.key, to.id, "put", kind, name, amount)
    end
    if not allowed then
        return false, refusal
    end
    --@ The hook may have waited, and the vault may have closed or the job, grade or rights may be gone meanwhile
    if sessionOf(playerId, s.n) ~= s or to and sessionOf(playerId, to.n) ~= to then
        return false
    end
    player, v = still(playerId, s, RavenStorage.MOVE_FIELDS)
    if not player or to and not still(playerId, to, RavenStorage.MOVE_FIELDS) then
        return false
    end
    local function wrap(rules)
        return opts.later and later(rules) or rules
    end
    local counted = v.kind.group and not s.admin and out == "take"
    local fewer = false
    if counted then
        amount, fewer = allowance(player, v, s, kind, name, amount)
        if not amount then
            return false, fewer
        end
    end
    local ok, why, moved
    if to then
        ok, why, moved = store:pass(player.raw, s.id, to.id, kind, name, amount, wrap(rulesFor(player, v, s, "take")), wrap(rulesFor(player, vaults[to.key], to, "put")), opts.part)
    else
        local move = opts.part and store.moveMost or store.move
        ok, why, moved = move(store, player.raw, s.id, act, kind, name, amount, wrap(rulesFor(player, v, s, act)), "Vault " .. s.key)
    end
    if not ok then
        return false, why
    end
    RavenHooks.run("OnMove", playerId, s.key, s.id, out, kind, name, moved)
    record(player, s, out, kind, name, moved)
    if counted then
        Groups.took(s.record, player.identifier, kind, plainName(kind, name), kind == "weapon" and 1 or moved)
    end
    if to then
        RavenHooks.run("OnMove", playerId, to.key, to.id, "put", kind, name, moved)
        record(player, to, "put", kind, name, moved)
    end
    return true, why or fewer and "day_part" or nil, moved, player
end

local function movedText(player, playerId, s, to, act, what)
    if to then
        return ("%s [%d] moved %s from %s into %s%s"):format(player.name(), playerId, what, s.id, to.id, s.admin and " (admin)" or "")
    end
    return ("%s [%d] %s %s %s %s%s"):format(player.name(), playerId, act == "put" and "put" or "took", what, act == "put" and "into" or "from", s.id, s.admin and " (admin)" or "")
end

--@ act is "put", "take" or "pass" into the vault with the handle to. part = true moves what fits
RegisterNetEvent("raven_vault:action", function(act, kind, name, amount, n, part, to)
    local playerId = source
    local s = sessionOf(playerId, n)
    if not s or RavenStorage.limited(playerId, "action", 6, 150) then
        return
    end
    local target
    if act == "pass" then
        target = to ~= nil and sessionOf(playerId, to) or nil
        if not target or target == s then
            return
        end
    end
    used(s)
    if target then
        used(target)
    end
    part = part == true and Config.MoveAll ~= false
    local ok, why, moved, player = shift(playerId, s, target, act, kind, name, amount, { part = part })
    if not ok then
        if why then
            notify(playerId, why, name)
        end
        return
    end
    announce(s)
    if target then
        announce(target)
    end
    if why then
        Config.FrameworkNotify(playerId, why == "day_part" and why or "part_moved", "info", moved, name)
    end
    log("Vault " .. (target and "take" or act), movedText(player, playerId, s, target, act, ("%s x%s"):format(name, moved)),
        playerId, { s.id, target and target.id }, hostOf(player, s))
end)

--@ How often one thing of the list has to be moved, and how much each time
local function portions(playerId, s, act, kind, name)
    local data = store:peek(s.id)
    if act == "put" then
        local player = Config.FrameworkPlayer(playerId, RavenStorage.MOVE_FIELDS)
        local adapter = RavenStorageAdapter.player
        if not player then
            return 0
        end
        if kind == "items" then
            return ONCE, adapter.count(player.raw, name) or 0
        elseif kind == "accounts" then
            return ONCE, adapter.money(player.raw, name) or 0
        end
        return adapter.hasWeapon(player.raw, name:upper()) and ONCE or 0, 1
    end
    if not data then
        return 0
    end
    if kind == "weapon" then
        local copies = #(data.weapons[name:upper()] or {})
        --@ A player carries one of each weapon
        return act == "take" and math.min(copies, ONCE) or copies, nil
    end
    return ONCE, data[kind][name] or 0
end

--@ list is { { kind, name }, ... } as the player sees it, so a filter or a search moves only what it shows
RegisterNetEvent("raven_vault:all", function(act, list, n, to)
    local playerId = source
    local s = sessionOf(playerId, n)
    if not s or Config.MoveAll == false or RavenStorage.limited(playerId, "all", 2, 1500) then
        return
    end
    local target
    if act == "pass" then
        target = to ~= nil and sessionOf(playerId, to) or nil
        if not target or target == s then
            return
        end
    elseif act ~= "put" and act ~= "take" then
        return
    end
    list = Owned.wanted(list, MOST_WANTED)
    if not list or #list == 0 then
        return
    end
    used(s)
    if target then
        used(target)
    end

    local lines, stayed, first, player = {}, {}, nil, nil
    local copies = MOST_COPIES
    for _, entry in ipairs(list) do
        local times, amount = portions(playerId, s, act, entry.kind, entry.name)
        if entry.kind == "weapon" or (amount or 0) > 0 then
            local moved, left = 0, false
            if entry.kind == "weapon" then
                left = times > copies
                times = math.min(times, copies)
                copies = copies - times
            end
            for _ = 1, times do
                local ok, why, count, who = shift(playerId, s, target, act, entry.kind, entry.name, amount, { part = true, later = true })
                if not ok and sessionOf(playerId, s.n) ~= s then
                    break
                end
                player = who or player
                first = first or why
                left = left or not ok or why ~= nil
                if not ok then
                    break
                end
                moved = moved + (entry.kind == "weapon" and 1 or count)
            end
            if moved > 0 then
                lines[#lines + 1] = ("%s x%d"):format(entry.name, moved)
            end
            if left then
                stayed[#stayed + 1] = entry
            end
        end
        if sessionOf(playerId, s.n) ~= s or target and sessionOf(playerId, target.n) ~= target then
            break
        end
    end

    if #lines > 0 then
        RavenStorage.settle(player.raw)
        announce(s)
        if target then
            announce(target)
        end
        log("Vault " .. (target and "take" or act), movedText(player, playerId, s, target, act, table.concat(lines, ", ")),
            playerId, { s.id, target and target.id }, hostOf(player, s))
    end
    if #stayed > 0 then
        local names = {}
        for i = 1, math.min(#stayed, 4) do
            names[i] = { stayed[i].kind, stayed[i].name }
        end
        TriggerClientEvent("raven_vault:stayed", playerId, #lines == 0 and first and Config.FrameworkMessage(first, "error", stayed[1].name) or nil, names, #stayed)
    elseif #lines == 0 then
        Config.FrameworkNotify(playerId, "none_moved", "info")
    end
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    local mine = sessions[playerId]
    sessions[playerId] = nil
    Vault.leave(playerId)
    Seats.left(playerId)
    for identifier, id in pairs(people) do
        if id == playerId then
            people[identifier] = nil
        end
    end
    for i = 1, #(mine or {}) do
        forget(playerId, mine[i])
    end
end)

RegisterNetEvent(Config.EventRoute.playerDeath, function()
    if not Config.UseWhileDead then
        close(source)
    end
end)

local CHECK_FIELDS <const> = { "identifier", "job", "isAdmin", "getInventoryItem" }

local function recheck(playerId)
    local mine = sessions[playerId]
    if not mine then
        return
    end
    for _, s in ipairs({ mine[1], mine[2] }) do
        local player = still(playerId, s, CHECK_FIELDS)
        --@ Another grade may do more or less with the same vault
        local level = player and Owned.level(vaults[s.key].kind, s.record)
        if player and (shownRights(player, s) ~= s.shown or level ~= s.level) then
            local grown = level ~= s.level
            TriggerClientEvent("raven_vault:info", playerId, s.n, describe(player, s))
            if grown and s.record.group then
                Vault.rebroadcast(s.id)
            end
        end
    end
end

--@ After the people, the level or the owner of a vault changed. Who lost it loses the window at once
function Vault.recheck(id)
    local affected = {}
    for playerId, mine in pairs(sessions) do
        for i = 1, #mine do
            if mine[i].id == id then
                affected[#affected + 1] = playerId
                break
            end
        end
    end
    for _, playerId in ipairs(affected) do
        recheck(playerId)
    end
end

AddEventHandler(Config.EventRoute.setJob, recheck)
AddEventHandler(Config.EventRoute.setGroup, recheck)

CreateThread(function()
    while true do
        Wait(1000)
        local all = {}
        for playerId in pairs(sessions) do
            all[#all + 1] = playerId
        end
        local now = GetGameTimer()
        for _, playerId in ipairs(all) do
            for _, s in ipairs({ table.unpack(sessions[playerId] or {}) }) do
                local users = vaults[s.key].kind.users
                if users and users.idle and not s.admin and now - s.at >= users.idle * 1000 then
                    drop(playerId, s, "idle_closed")
                end
            end
            recheck(playerId)
        end
    end
end)

local function save()
    Registry.flush()
    History.flush()
end

CreateThread(function()
    local rounds = 0
    while true do
        Wait(Config.FlushInterval)
        save()
        rounds = rounds + 1
        if rounds >= 12 then
            rounds = 0
            Registry.evict(function(identifier)
                return people[identifier] ~= nil
            end, function(id)
                return store:viewerCount(id) > 0
            end)
        end
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Registry.flush(true)
        History.last()
    else
        Seats.stopped(name)
    end
end)

AddEventHandler("txAdmin:events:serverShuttingDown", save)

Config.DatabaseReady(function()
    Registry.prepare()
end)

if Config.AdminCommand and Config.AdminCommand ~= "" then
    Config.FrameworkAdminCommand(Config.AdminCommand, function(admin, target, key, number)
        key = key or "personal"
        local v = vaults[key]
        if not target or not v or v.cfg.shared then
            return notify(admin.source, "no_access")
        end
        local ids, whose = { storageId(target, v) }, target.name()
        if v.kind.group then
            local records = Groups.records(v, target.identifier)
            for i, known in ipairs(records) do
                ids[i] = known.id
            end
            whose = records[number or 1] and records[number or 1].name or whose
        end
        if v.kind.made then
            if not know(target.source, target) then
                return notify(admin.source, "unavailable")
            end
            for _, id in ipairs((Registry.of(target.identifier, key))) do
                ids[#ids + 1] = id
            end
        end
        local id = ids[number or 1]
        if not id then
            return notify(admin.source, "nothing_here")
        end
        open(admin.source, key, {
            admin = true,
            id = id,
            title = ("%s - %s"):format(v.cfg.label, whose),
        })
        log("Vault inspect", ("%s [%d] opened the %s vault %sof %s [%d]"):format(admin.name(), admin.source, key, (number or 1) > 1 and id .. " " or "", target.name(), target.source),
            admin.source, id, target.source)
    end)
end

local function rebroadcast(id)
    local count
    for _, mine in pairs(sessions) do
        for i = 1, #mine do
            if not count and mine[i].id == id then
                count = store:capacityText(id, roomOf(vaults[mine[i].key], id))
            end
        end
    end
    store:broadcast(id, count)
end

Vault.rebroadcast = rebroadcast

--@ id opens one a player created or is a member of, nil the one they have without creating it
exports("openVault", function(playerId, key, id)
    return open(tonumber(playerId), key, { remote = true, id = type(id) == "string" and id or nil })
end)

exports("closeVault", function(playerId)
    close(tonumber(playerId))
end)

exports("getStorageId", function(playerId, key)
    local player, v = Config.FrameworkPlayer(tonumber(playerId)), vaults[key or "personal"]
    return player and v and storageId(player, v) or nil
end)

local function usable(playerId, player, v, id)
    if v.kind.group then
        local known = Groups.record(v, player.identifier, id)
        return known ~= nil and not accessError(playerId, player, v, { id = id, record = known }) and Owned.has(rightsOf(player, v, known), "craft")
    end
    local record = v.kind.kept and Registry.get(id) or nil
    local own = id == storageId(player, v)
    if not own and not record or record and record.key ~= v.key and (record.made or not own) then
        return false
    end
    return not accessError(playerId, player, v, { id = id, record = record }) and Owned.has(rightsOf(player, v, record), "craft")
end

--@ The storage id when the player may use what is in this vault right now, for scripts like raven_crafting. id is one they
--@ created or are a member of, nil the one they have without creating it.
--@ Job, grade, item, the craft right, routing bucket and the CanOpen hook count, the distance does not. A vault that costs
--@ something to open is never open this way
local function reach(playerId, key, id)
    local v = vaults[key or "personal"]
    local player = v and not v.cfg.cost and Config.FrameworkPlayer(playerId, CHECK_FIELDS) or nil
    if not player or v.cfg.bucket ~= nil and GetPlayerRoutingBucket(playerId) ~= v.cfg.bucket then
        return nil
    end
    local own = storageId(player, v)
    if v.kind.kept and id ~= nil and id ~= own then
        if not know(playerId, player) then
            return nil
        end
        --@ Reading may have waited
        player = Config.FrameworkPlayer(playerId, CHECK_FIELDS)
    end
    id = id or own
    if not player or not id or not usable(playerId, player, v, id) then
        return nil
    end
    return id, v, player
end

exports("canTake", function(playerId, key)
    playerId = tonumber(playerId)
    local id, v = reach(playerId, key)
    return id and not crowd(v, id, playerId, true) and RavenHooks.allow("CanOpen", playerId, v.key, id) and id or nil
end)

--@ For a script that uses a vault for a while, like a craft: the player counts as one who uses it until releaseVault, or until
--@ they leave or the script stops. false when as many as can use it at once already do
exports("holdVault", function(playerId, key, id)
    playerId = tonumber(playerId)
    local mine, v = reach(playerId, key, id)
    if not mine then
        return false
    end
    --@ Nothing waits between looking and taking the place
    if crowd(v, mine, playerId, true) then
        return false
    end
    if v.kind.users and v.kind.users.most and v.kind.users.crafting then
        Seats.hold(mine, playerId, GetInvokingResource() or "?")
    end
    return true
end)

exports("releaseVault", function(playerId, id)
    Seats.release(id, tonumber(playerId), GetInvokingResource() or "?")
end)

--@ Every vault of a kind the player may use the things of right now: the one they have anyway, the ones they created and the
--@ ones they are a member of with the craft right. { { id, label }, ... }, label is nil for the first
exports("usableVaults", function(playerId, key)
    playerId = tonumber(playerId)
    local v = vaults[key or "personal"]
    local player = v and not v.cfg.cost and Config.FrameworkPlayer(playerId, { "identifier" }) or nil
    if not player then
        return {}
    end
    local ids, out, groups = { storageId(player, v) }, {}, {}
    for i, record in ipairs(Groups.records(v, player.identifier)) do
        ids[i], groups[record.id] = record.id, record
    end
    if (v.kind.made or v.kind.share) and know(playerId, player) then
        local owned, shared = Registry.of(Owned.owner(v.cfg.shared, v.key, player.identifier), v.key)
        for _, list in ipairs({ owned, shared }) do
            for _, id in ipairs(list) do
                ids[#ids + 1] = id
            end
        end
    end
    local own = storageId(player, v)
    for i, id in ipairs(ids) do
        if reach(playerId, v.key, id) and RavenHooks.allow("CanOpen", playerId, v.key, id) then
            local record = groups[id] or Registry.get(id)
            local label = record and record.name
            if not label and id ~= own and record then
                label = not v.cfg.shared and record.owner ~= player.identifier and record.ownerName or ("%s %d"):format(v.cfg.label, i)
            end
            out[#out + 1] = { id = id, label = label }
        end
    end
    return out
end)

--@ act is "use" or "back" in the history, so it is told apart from what someone did by hand
local function moved(playerId, key, id, act, kind, name, amount, by, logged)
    rebroadcast(id)
    RavenHooks.run("OnMove", playerId, key, id, act, kind, name, amount)
    Groups.moved(vaults[key], id)
    local player = vaults[key].kind.history and Config.FrameworkPlayer(playerId, { "identifier", "getName" })
    if player then
        History.add(id, player.identifier, player.name(), act == "put" and "back" or "use", kind, name, amount)
    end
    if logged == true then
        return
    end
    log("Vault script " .. act, ("%s [%s] %s %s x%s %s %s with %s"):format(GetPlayerName(playerId) or "?", playerId, act == "put" and "put" or "took",
        name, amount, act == "put" and "back into" or "from", id, by), playerId, id)
end

local SCRIPTS_MOVE <const> = { items = true, accounts = true }

--@ Takes from a vault for a player who does not have it open, with every rule, hook and log of taking it by hand.
--@ id is what canTake or usableVaults returned, kind is "items" or "accounts". true when all of it is out of the vault.
--@ logged = true writes no log here, for a script that puts it in a log of its own
exports("takeFor", function(playerId, key, id, kind, name, amount, logged)
    local by = GetInvokingResource() or "?"
    playerId, amount = tonumber(playerId), RavenStorage.toAmount(amount)
    if type(id) ~= "string" then
        return false
    end
    local mine, v = reach(playerId, key, id)
    if not mine or not amount or not SCRIPTS_MOVE[kind] or not RavenStorage.validName(name) or not RavenStorage.allowed(v.rules, kind, name) then
        return false
    end
    if not RavenHooks.allow("WillMove", playerId, v.key, id, "take", kind, name, amount) then
        return false
    end
    --@ The hook may have waited. A script that stopped meanwhile can not give back what it takes
    if by ~= "?" and GetResourceState(by) ~= "started" or reach(playerId, key, id) ~= id or crowd(v, id, playerId, true)
        or not store:remove(id, kind, name, amount) then
        return false
    end
    moved(playerId, v.key, id, "take", kind, name, amount, by, logged)
    return true
end)

--@ Puts back what takeFor took. The player may have left meanwhile, and a vault that is full takes it anyway
exports("returnFor", function(playerId, key, id, kind, name, amount, logged)
    local by = GetInvokingResource() or "?"
    local v = vaults[key or "personal"]
    playerId, amount = tonumber(playerId), RavenStorage.toAmount(amount)
    --@ Someone may have deleted the vault while it was empty
    if not playerId or not v or not amount or not SCRIPTS_MOVE[kind] or not RavenStorage.validName(name) or Registry.gone(id) or not store:add(id, kind, name, amount) then
        return false
    end
    moved(playerId, v.key, id, "put", kind, name, amount, by, logged)
    return true
end)

--@ nil for a kind of vault nobody has without creating it
exports("personalId", function(identifier, key)
    local v = vaults[key or "personal"]
    if v and not v.kind.automatic then
        return nil
    end
    return Rules.personalId(v and v.cfg, identifier)
end)

--@ Every vault that belongs to a character, also the ones they created. nil when that could not be read
exports("personalIds", function(identifier)
    local ids = Rules.personalIds(configs, identifier)
    for key, v in pairs(vaults) do
        if v.kind.made and not v.cfg.shared then
            if type(identifier) ~= "string" or not Registry.load(identifier) then
                return nil
            end
            for _, id in ipairs((Registry.of(identifier, key))) do
                ids[#ids + 1] = id
            end
        end
    end
    table.sort(ids)
    return ids
end)

exports("fits", function(id, kind, name, amount, key)
    local known = key and vaults[key]
    --@ Nothing is kept about a vault without the new options, so there is nothing to look up
    local record = type(id) == "string" and not (known and not known.kind.kept) and Registry.find(id) or nil
    local v = vaults[key or record and record.key or "personal"]
    if not v or not RavenStorage.validName(name) or not RavenStorage.allowed(v.rules, kind, name) then
        return false
    end
    local rules = roomOf(v, id)
    if kind == "weapon" then
        return store:fitsWeapon(id, name, rules)
    end
    if kind ~= "items" then
        return store:load(id) ~= nil
    end
    return store:fits(id, name, amount, rules)
end)

--@ With the name of a vault only what may be stored there, everything otherwise
exports("getVault", function(id, key)
    local data = store:load(id)
    if not data then
        return nil
    end
    local out = json.decode(json.encode({ items = data.items, accounts = data.accounts, weapons = data.weapons }))
    local v = key and vaults[key]
    if v then
        for _, kind in ipairs({ "items", "accounts" }) do
            for name in pairs(data[kind]) do
                if not RavenStorage.allowed(v.rules, kind, name) then
                    out[kind][name] = nil
                end
            end
        end
    end
    return out
end)

exports("addItem", function(id, kind, name, amount, extra)
    amount = RavenStorage.toAmount(amount)
    if not amount or not RavenStorage.validName(name) or not store:add(id, kind, name, amount, extra) then
        return false
    end
    rebroadcast(id)
    return true
end)

exports("removeItem", function(id, kind, name, amount)
    amount = RavenStorage.toAmount(amount)
    if not amount or not RavenStorage.validName(name) or not store:remove(id, kind, name, amount) then
        return false
    end
    rebroadcast(id)
    return true
end)

exports("wipeVault", function(id)
    if store:wipe(id) == false then
        return false
    end
    rebroadcast(id)
    log("Vault wipe", ("%s emptied by %s"):format(tostring(id), GetInvokingResource() or "?"), nil, tostring(id))
    return true
end)

exports("purge", function(kind, name, dry)
    local res = store:purge(kind, name, dry == true, rebroadcast)
    if res and not dry and res.stores > 0 then
        log("Vault purge", ("%s x%d taken out of %d vaults by %s"):format(tostring(name), res.total, res.stores, GetInvokingResource() or "?"))
    end
    return res
end)

--@ The name, level and members go with it. An automatic vault gets the owner its new id names
exports("moveVault", function(oldId, newId)
    local changed = store:rename(oldId, newId)
    local owner
    for _, cfg in pairs(configs) do
        local prefix = not cfg.shared and (cfg.id or "player") .. ":"
        if prefix and oldId:sub(1, #prefix) == prefix and newId:sub(1, #prefix) == prefix and not oldId:find(":own:", 1, true) then
            owner = newId:sub(#prefix + 1)
        end
    end
    Registry.rename(oldId, newId, owner)
    return changed
end)

--@ After a character got another identifier: the vaults they created and the ones they are a member of. The ones they have
--@ without creating them move with moveVault. How many there were, false when the database did not answer
exports("moveOwner", function(oldIdentifier, newIdentifier)
    if type(oldIdentifier) ~= "string" or type(newIdentifier) ~= "string" or oldIdentifier == "" or newIdentifier == "" then
        return false
    end
    local ids = Registry.moveOwner(oldIdentifier, newIdentifier)
    if not ids then
        return false
    end
    CreateThread(Registry.flush)
    for _, id in ipairs(ids) do
        Vault.recheck(id)
    end
    log("Vault move", ("%d vaults of %s belong to %s now, by %s"):format(#ids, oldIdentifier, newIdentifier, GetInvokingResource() or "?"),
        nil, ids, newIdentifier)
    return #ids
end)

exports("flush", function()
    save()
    return store:flush()
end)
