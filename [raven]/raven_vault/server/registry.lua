Registry = {}

--@ What is known about vaults besides their contents: owner, name, level and members. Memory is what counts, the database
--@ follows in batches, so nothing here waits between a check and what depends on it

local records = {}
local index = {}
local loaded, loading = {}, {}
local dead = {}
local dirty, memberDirty, deletes = {}, {}, {}
local ready, readying = false, nil
local flushing = false

--@ False with a copy of config.database.lua from before 2.11.0. Vaults then work as they did, without the new parts
Registry.on = type(Config.DatabaseOwnedCreate) == "function"

local BATCH <const> = 100

local function failed(text, ...)
    Console.error("vaults", text, ...)
end

local function link(identifier, id)
    local list = index[identifier]
    if not list then
        list = {}
        index[identifier] = list
    end
    list[id] = true
end

local function unlink(identifier, id)
    local list = index[identifier]
    if list then
        list[id] = nil
        if next(list) == nil then
            index[identifier] = nil
        end
    end
end

local function text(value)
    return type(value) == "string" and value ~= "" and value or nil
end

local function adopt(row)
    if records[row.id] or dead[row.id] then
        return nil
    end
    local record = {
        id = row.id,
        key = row.type,
        owner = row.owner,
        ownerName = text(row.owner_name),
        name = text(row.name),
        level = math.tointeger(tonumber(row.level)) or 0,
        made = row.made == true or tonumber(row.made) == 1,
        members = {},
        nextMember = 1,
    }
    records[row.id] = record
    link(record.owner, record.id)
    return record
end

local function enlist(record, identifier, name, rights)
    local member = record.members[identifier]
    if not member then
        --@ The number is what a client knows a member by, it never sees identifiers
        member = { n = record.nextMember }
        record.nextMember = record.nextMember + 1
        record.members[identifier] = member
        link(identifier, record.id)
    end
    member.name, member.rights = name, rights
    return member
end

--@ Keeps what is in memory: a row that was read a moment ago may be older than that
local function take(rows)
    local fresh, ids = {}, {}
    for _, row in ipairs(rows or {}) do
        local record = adopt(row)
        if record then
            fresh[record.id] = record
            ids[#ids + 1] = record.id
        end
    end
    return fresh, ids
end

local function fetch(read, ...)
    local rows = read(...)
    local missing, members = {}, {}
    for _, row in ipairs(rows or {}) do
        if not records[row.id] then
            missing[#missing + 1] = row.id
        end
    end
    for first = 1, #missing, BATCH do
        for _, row in ipairs(Config.DatabaseMembers({ table.unpack(missing, first, math.min(first + BATCH - 1, #missing)) }) or {}) do
            members[#members + 1] = row
        end
    end
    --@ Both queries are done, from here on nothing waits
    local fresh = take(rows)
    for _, row in ipairs(members) do
        if fresh[row.vault] then
            enlist(fresh[row.vault], row.identifier, text(row.name), math.tointeger(tonumber(row.rights)) or 0)
        end
    end
end

--@ One read at a time for each name, everyone who asks meanwhile waits for it
local function once(name, done, read, ...)
    if done[name] then
        return true
    end
    if loading[name] then
        return Citizen.Await(loading[name]) == true
    end
    local p = promise.new()
    loading[name] = p
    local ok, err = pcall(fetch, read, ...)
    if ok then
        done[name] = true
    else
        failed("could not load what is known about the vaults of %s: %s", name, tostring(err))
    end
    loading[name] = nil
    p:resolve(ok)
    return ok
end

local prepared = {}

--@ True when everything about this character's vaults is in memory
function Registry.load(identifier)
    if not Registry.on then
        return true
    end
    if not ready and not Registry.prepare() then
        return false
    end
    return once(identifier, loaded, Config.DatabaseOwnedOf, identifier)
end

--@ Tables, and the shared vaults. Tried again by the next visit when the database was not there
function Registry.prepare()
    if ready or not Registry.on then
        return true
    end
    if readying then
        return Citizen.Await(readying) == true
    end
    readying = promise.new()
    local waiting = readying
    local ok, err = pcall(Config.DatabaseOwnedCreate)
    if not ok then
        failed("could not prepare the tables of owned vaults: %s", tostring(err))
    end
    ready = ok and once("@shared", prepared, Config.DatabaseOwnedShared)
    readying = nil
    waiting:resolve(ready)
    return ready
end

--@ For scripts that only know the id of a vault
function Registry.find(id)
    if records[id] or not Registry.on or dead[id] then
        return records[id]
    end
    if Registry.prepare() then
        once(id, {}, Config.DatabaseOwnedOne, id)
    end
    return records[id]
end

function Registry.get(id)
    return records[id]
end

--@ The vault everyone has without creating it. Kept in the database once something about it changes
function Registry.automatic(id, key, owner)
    if not records[id] and not dead[id] then
        adopt({ id = id, type = key, owner = owner, level = 0, made = 0 })
    end
    return records[id]
end

--@ The ids an owner created and the ones a character is a member of, in the order of their names
---@return string[] owned, string[] shared
function Registry.of(identifier, key)
    local owned, shared = {}, {}
    for id in pairs(index[identifier] or {}) do
        local record = records[id]
        if record.key == key then
            if record.owner ~= identifier then
                shared[#shared + 1] = id
            elseif record.made then
                owned[#owned + 1] = id
            end
        end
    end
    local function before(a, b)
        local x, y = records[a], records[b]
        if (x.name or "") ~= (y.name or "") then
            return (x.name or "") < (y.name or "")
        end
        return a < b
    end
    table.sort(owned, before)
    table.sort(shared, before)
    return owned, shared
end

function Registry.touch(record)
    if Registry.on then
        dirty[record.id] = true
    end
end

local function newId(key)
    local id
    repeat
        id = ("%s:own:%x%06x"):format(key, os.time(), math.random(0, 0xffffff))
    until not records[id] and not dead[id]
    return id
end

function Registry.create(key, owner, ownerName, name)
    local record = adopt({ id = newId(key), type = key, owner = owner, owner_name = ownerName, name = name, level = 0, made = 1 })
    record.created = os.time()
    Registry.touch(record)
    return record
end

function Registry.member(record, identifier, name, rights)
    enlist(record, identifier, name, rights)
    memberDirty[record.id] = memberDirty[record.id] or {}
    memberDirty[record.id][identifier] = true
    Registry.touch(record)
end

function Registry.expel(record, identifier)
    if not record.members[identifier] then
        return false
    end
    record.members[identifier] = nil
    unlink(identifier, record.id)
    memberDirty[record.id] = memberDirty[record.id] or {}
    memberDirty[record.id][identifier] = true
    Registry.touch(record)
    return true
end

---@return table|nil member, string|nil identifier
function Registry.byNumber(record, n)
    for identifier, member in pairs(record.members) do
        if member.n == n then
            return member, identifier
        end
    end
    return nil
end

function Registry.memberCount(record)
    local n = 0
    for _ in pairs(record.members) do
        n = n + 1
    end
    return n
end

local function dropRecord(record)
    unlink(record.owner, record.id)
    for identifier in pairs(record.members) do
        unlink(identifier, record.id)
    end
    records[record.id] = nil
end

function Registry.delete(record)
    dropRecord(record)
    --@ Never read again, not even by a query that started before
    dead[record.id] = true
    dirty[record.id], memberDirty[record.id] = nil, nil
    if Registry.on then
        deletes[record.id] = true
    end
end

--@ After moveVault of another script. owner is the new owner of an automatic vault
function Registry.rename(old, new, owner)
    if not Registry.on then
        return
    end
    Registry.flush()
    local record = records[old]
    if record then
        dropRecord(record)
        record.id, record.owner = new, owner or record.owner
        records[new] = record
        link(record.owner, new)
        for identifier in pairs(record.members) do
            link(identifier, new)
        end
    end
    local ok, err = pcall(Config.DatabaseOwnedRename, old, new, owner)
    if not ok then
        failed("the owner of %s could not be moved to %s: %s", old, new, tostring(err))
    end
end

local function saveMembers(ids)
    local rows = {}
    for _, id in ipairs(ids) do
        local touched, record = memberDirty[id], records[id]
        memberDirty[id] = nil
        local gone = {}
        for identifier in pairs(touched or {}) do
            local member = record and record.members[identifier]
            if member then
                rows[#rows + 1] = { id, identifier, member.name or "", member.rights }
            else
                gone[#gone + 1] = identifier
            end
        end
        local function again()
            memberDirty[id] = memberDirty[id] or {}
            for identifier in pairs(touched or {}) do
                memberDirty[id][identifier] = true
            end
            Registry.touch({ id = id })
        end
        if #gone > 0 then
            local ok, err = pcall(Config.DatabaseMembersDelete, id, gone)
            if not ok then
                failed("%d members of %s could not be removed, they are tried again: %s", #gone, id, tostring(err))
                again()
            end
        end
    end
    for i = 1, #rows, BATCH do
        local last = math.min(i + BATCH - 1, #rows)
        local ok, err = pcall(Config.DatabaseMembersSave, { table.unpack(rows, i, last) })
        if not ok then
            failed("%d members could not be saved, they are tried again: %s", last - i + 1, tostring(err))
            for j = i, last do
                local id, identifier = rows[j][1], rows[j][2]
                memberDirty[id] = memberDirty[id] or {}
                memberDirty[id][identifier] = true
                dirty[id] = true
            end
        end
    end
end

---@return integer saved
function Registry.flush()
    if not Registry.on or flushing or next(dirty) == nil and next(deletes) == nil then
        return 0
    end
    flushing = true
    local rows, ids = {}, {}
    for id in pairs(dirty) do
        local record = records[id]
        if record then
            ids[#ids + 1] = id
            rows[#rows + 1] = { id, record.key, record.owner, record.ownerName or "", record.name or "", record.level, record.made and 1 or 0, record.created or os.time() }
        end
    end
    dirty = {}
    for i = 1, #rows, BATCH do
        local last = math.min(i + BATCH - 1, #rows)
        local ok, err = pcall(Config.DatabaseOwnedSave, { table.unpack(rows, i, last) })
        if not ok then
            failed("%d owned vaults could not be saved, they are tried again: %s", last - i + 1, tostring(err))
            for j = i, last do
                dirty[rows[j][1]] = true
            end
        end
    end
    saveMembers(ids)

    local going = deletes
    deletes = {}
    for id in pairs(going) do
        local ok, err = pcall(Config.DatabaseOwnedDelete, id)
        if not ok then
            failed("%s could not be deleted, it is tried again: %s", id, tostring(err))
            deletes[id] = true
        end
    end
    flushing = false
    return #rows
end

--@ Lets go of what nobody online needs. online(identifier) and open(id) say what is in use
function Registry.evict(online, open)
    if next(loading) ~= nil or flushing then
        return
    end
    for identifier in pairs(loaded) do
        if not online(identifier) then
            loaded[identifier] = nil
        end
    end
    local going = {}
    for id, record in pairs(records) do
        local needed = record.owner:sub(1, 1) == "@" or dirty[id] or memberDirty[id] or open(id) or loaded[record.owner]
        if not needed then
            for identifier in pairs(record.members) do
                needed = needed or loaded[identifier]
            end
        end
        if not needed then
            going[#going + 1] = record
        end
    end
    for _, record in ipairs(going) do
        dropRecord(record)
    end
end
