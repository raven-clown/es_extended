GangVaults = {}

--@ The vaults of a gang. raven_vault keeps what is in them, here is who may do what, which size they have, and how much a member
--@ took out today

local Vaults = GangVaults
local State, Views, Kinds, Vault = GangState, GangViews, GangKinds, GangVault
local book = State.book

local ranks = {}
for _, kind in ipairs(State.kinds.list) do
    for _, rank in ipairs(kind.ranks) do
        ranks[rank.name] = true
    end
end
local limits, wrong = Vault.limits(Config.Vault.perDay, ranks)
table.move(wrong, 1, #wrong, #State.problems + 1, State.problems)
local zones = Vault.zones(Config.Vault.blocked)
if not zones then
    State.problems[#State.problems + 1] = "Config.Vault.blocked has to be a list like { { coords = vector3(0.0, 0.0, 0.0), radius = 50.0 } }, vaultAnywhere is off until it is"
end

--@ What raven_vault has for gangs, asked again after it started
local there = nil

--@ { [gang id] = { [identifier] = { items, weapons, accounts } } } of the day
local taken, day = {}, 0

--@ The newest lines of a vault, read once for everybody who looks: { [gang id:vault] = { at, done, stale, rows, size } }
local newest = {}
local EVERY <const>, KEEP <const> = 2000, 10000

local function today()
    return tonumber(os.date("%Y%m%d", os.time()))
end

local function takenBy(gangId, identifier)
    local now = today()
    if now ~= day then
        taken, day = {}, now
    end
    return taken[gangId] and taken[gangId][identifier]
end

local function kindsThere()
    if not there and Config.VaultOn() then
        there = Config.VaultKinds()
    end
    return there or {}
end

--@ The switch is on, raven_vault runs, and this type has a vault there
function Vaults.on(gang)
    if not State.on("vault", gang) or not Config.VaultOn() then
        return false
    end
    local known = kindsThere()
    for _, entry in ipairs(State.kind(gang).vaults) do
        if known[entry.name] then
            return true
        end
    end
    return false
end

---@return table|nil gang, table|nil member
local function memberOf(gangId, identifier)
    local gang = State.ready and book.gangs[gangId or 0]
    local member = gang and type(identifier) == "string" and book:memberIn(identifier, gangId)
    if member and State.on("vault", gang) then
        return gang, member
    end
end

local function opens(gang, member, key)
    return State.can(gang, member, "vault_open") and Vault.may(State.kind(gang), key, member)
end

--@ For raven_vault, nothing here waits
---@return table[]|nil gangs { id, name, vaults }, nil until every gang was read
function Vaults.gangsOf(identifier)
    if not State.ready or type(identifier) ~= "string" then
        return nil
    end
    local out = {}
    for _, member in ipairs(book:of(identifier)) do
        local gang = book.gangs[member.gang]
        local keys = {}
        for _, entry in ipairs(State.on("vault", gang) and State.kind(gang).vaults or {}) do
            if opens(gang, member, entry.name) then
                keys[#keys + 1] = entry.name
            end
        end
        if #keys > 0 then
            out[#out + 1] = { id = gang.id, name = gang.name, vaults = keys }
        end
    end
    return out
end

---@return string[]|nil rights nil when they may not open it
function Vaults.rights(gangId, identifier, key)
    local gang, member = memberOf(gangId, identifier)
    if not gang or not opens(gang, member, key) then
        return nil
    end
    local out = {}
    for _, name in ipairs({ "put", "take", "craft" }) do
        if State.can(gang, member, "vault_" .. name) then
            out[#out + 1] = name
        end
    end
    if State.on("vaultHistory", gang) then
        out[#out + 1] = "history"
    end
    return out
end

function Vaults.level(gangId)
    local gang = book.gangs[gangId or 0]
    return gang and Kinds.tier(State.kind(gang), gang.tier).vault or 0
end

---@param kind string "items", "accounts" or "weapon"
---@return integer|false left false is no limit
function Vaults.left(gangId, identifier, kind)
    local gang, member = memberOf(gangId, identifier)
    local part = Vault.part(kind)
    if not gang or not part then
        return 0
    end
    if not State.on("vaultLimit", gang) then
        return false
    end
    return Vault.left(Vault.limitOf(limits, State.kind(gang), member), takenBy(gangId, identifier), part)
end

function Vaults.took(gangId, identifier, kind, amount)
    local gang = memberOf(gangId, identifier)
    local part = Vault.part(kind)
    amount = tonumber(amount)
    if not gang or not part or not amount or not State.on("vaultLimit", gang) then
        return
    end
    local entry = takenBy(gangId, identifier) or { items = 0, weapons = 0, accounts = 0 }
    taken[gangId] = taken[gangId] or {}
    taken[gangId][identifier] = entry
    entry[part] = entry[part] + math.floor(amount)
    Config.DatabaseTook(gangId, identifier, day, entry)
end

function Vaults.load()
    day = today()
    if not State.on("vaultLimit") then
        return
    end
    for _, row in ipairs(Config.DatabaseLoadTook(day)) do
        taken[row.gang] = taken[row.gang] or {}
        taken[row.gang][row.identifier] = { items = tonumber(row.items) or 0, weapons = tonumber(row.weapons) or 0, accounts = tonumber(row.accounts) or 0 }
    end
end

--@ Names in config/types that raven_vault does not know, told once each time it starts
local function compare()
    there = nil
    if not State.on("vault") or not Config.VaultOn() then
        return
    end
    local known = kindsThere()
    if not there then
        return
    end
    for _, kind in ipairs(State.kinds.list) do
        for _, entry in ipairs(kind.features.vault ~= false and kind.vaults or {}) do
            if not known[entry.name] then
                Console.warning("config", "config/types: %s has the vault %s, which is not in %s or has no group = true there", kind.name, entry.name, Config.Vault.resource)
            end
        end
    end
end

--@ The tab of the window comes and goes with the vaults
local function again()
    compare()
    for _, person in pairs(State.here) do
        local gang = person.watch and person.watch.own and book.gangs[person.watch.own]
        if gang then
            Views.touch(gang)
        end
    end
end

function Vaults.start()
    if not State.on("vault") then
        return
    end
    Config.VaultWatch(function(gangId, key)
        local entry = newest[gangId .. ":" .. key]
        if entry and entry.at then
            entry.stale = true
        end
        if State.ready and book.gangs[gangId] then
            Views.vault(gangId)
        end
    end)
    AddEventHandler("onServerResourceStart", function(name)
        if name == Config.Vault.resource and State.ready then
            again()
        end
    end)
    AddEventHandler("onResourceStop", function(name)
        if name == Config.Vault.resource then
            there = nil
        end
    end)
    compare()
end

---@param member table|nil nil for the council, which sees every vault and opens none
---@return table|nil page, string|nil why
function Vaults.rows(gang, member)
    local list = Config.VaultList(gang.id)
    if not list then
        return nil, "no_vault"
    end
    local kind, known, byKey, out = State.kind(gang), kindsThere(), {}, {}
    for _, entry in ipairs(list) do
        byKey[entry.key] = entry
    end
    for _, entry in ipairs(kind.vaults) do
        local vault = byKey[entry.name]
        if vault and known[entry.name] and (not member or opens(gang, member, entry.name)) then
            out[#out + 1] = {
                key = entry.name, label = known[entry.name].label, icon = known[entry.name].icon, used = vault.used, capacity = vault.capacity, slotsUsed = vault.slotsUsed, slots = vault.slots,
                least = entry.least,
            }
        end
    end
    local left
    local limit = member and State.on("vaultLimit", gang) and Vault.limitOf(limits, kind, member)
    if limit and State.can(gang, member, "vault_take") then
        left = {}
        for _, part in ipairs(Vault.PARTS) do
            if limit[part] then
                left[#left + 1] = { what = part, most = limit[part], left = Vault.left(limit, takenBy(gang.id, member.identifier), part) }
            end
        end
    end
    return { rows = out, day = left and #left > 0 and left or nil }
end

---@return boolean
function Vaults.shows(gang, member, key)
    return type(key) == "string" and State.kind(gang).vaultOf[key] ~= nil and (not member or opens(gang, member, key))
end

local function idOf(gang, key)
    for _, entry in ipairs(Config.VaultList(gang.id) or {}) do
        if entry.key == key then
            return entry.id
        end
    end
end

--@ While things are moved all the time, one read every two seconds is enough for everybody
local function newestOf(name, id)
    local entry = newest[name]
    if not entry or entry.stale then
        local last = entry and entry.at
        entry = {}
        newest[name] = entry
        while last and GetGameTimer() - last < EVERY do
            Wait(50)
        end
        entry.at = GetGameTimer()
        local ok, rows, size = pcall(Config.VaultHistory, id)
        entry.rows, entry.size, entry.done = ok and rows or nil, size, true
        entry.stale = entry.stale or not entry.rows
        SetTimeout(KEEP, function()
            if newest[name] == entry then
                newest[name] = nil
            end
        end)
    end
    while not entry.done do
        Wait(50)
    end
    return entry.rows, entry.size
end

--@ One page of who moved what. No identifier goes to a player
---@return table|nil page more is the id to go on from, or false
function Vaults.history(gang, key, before)
    local id = idOf(gang, key)
    if not id then
        return nil, "no_vault"
    end
    local rows, full
    if before then
        rows, full = Config.VaultHistory(id, before)
    else
        rows, full = newestOf(gang.id .. ":" .. key, id)
    end
    if not rows then
        return nil, "no_vault"
    end
    local size, out = math.min(Config.Vault.rows, #rows), {}
    for i = 1, size do
        local row = rows[i]
        out[i] = {
            id = row.n, at = row.at, by = row.name ~= "" and row.name or nil, staff = row.identifier == "@staff" or nil, act = row.act, kind = row.kind, item = row.item, amount = row.amount,
        }
    end
    return { rows = out, more = size > 0 and (#rows > size or #rows == full) and rows[size].n }
end

local function blocked(playerId)
    local ped = GetPlayerPed(playerId)
    if ped == 0 or not zones then
        return true
    end
    local at = GetEntityCoords(ped)
    for _, zone in ipairs(zones) do
        if #(at - zone.coords) <= zone.radius then
            return true
        end
    end
    return false
end

--@ From the window, wherever they are
function Vaults.open(gang, member, key)
    if not State.on("vaultAnywhere", gang) then
        return nil, "cannot"
    end
    if not Vaults.shows(gang, member, key) then
        return nil, "no_right"
    end
    if blocked(member.source) then
        return nil, "vault_not_here"
    end
    local id = idOf(gang, key)
    if not id then
        return nil, "no_vault"
    end
    --@ raven_vault says why not itself
    Config.VaultOpen(member.source, key, id)
    return true
end

--@ Why the leader can not disband now
function Vaults.holds(gang)
    if not Vaults.on(gang) then
        --@ Stopped for a moment, nobody knows what is in them
        local waits = State.on("vault", gang) and #State.kind(gang).vaults > 0 and not Config.VaultOn() and not Config.VaultMissing()
        return waits and "no_vault" or nil
    end
    local list = Config.VaultList(gang.id)
    if not list then
        return "no_vault"
    end
    for _, entry in ipairs(list) do
        if not entry.empty then
            return "vault_full"
        end
    end
end

--@ Whether nobody has to wait for raven_vault, because the server has none or does not use it
local function without()
    return Config.VaultMissing() or not State.on("vault") and not Config.VaultOn()
end

--@ Asked before anything of a gang is given away or deleted
function Vaults.answers(gang)
    return without() or Config.VaultList(gang.id) ~= nil
end

--@ The gang can not be brought back any more
---@return boolean done
function Vaults.clear(gang)
    return without() or Config.VaultDrop(gang.id)
end

function Vaults.drop(gang)
    taken[gang.id] = nil
    Config.DatabaseDropTook(gang.id)
end

return Vaults
