Registry = {}

local Owned = OwnedRules

--@ What is known about vaults besides their contents: owner, name, level and members. Memory is what counts, the database
--@ follows in batches, so nothing here waits between a check and what depends on it

local records = {}
local index = {}
local loaded, loading = {}, {}
local dead = {}
local dirty, memberDirty, deletes = {}, {}, {}
--@ Ids the database has no row of
local unknown = {}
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
        ownerName = Owned.clip(text(row.owner_name)),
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
    member.name, member.rights = Owned.clip(name), rights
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
    if not unknown[id] and Registry.prepare() and once(id, {}, Config.DatabaseOwnedOne, id) and not records[id] then
        unknown[id] = true
    end
    return records[id]
end

function Registry.get(id)
    return records[id]
end

--@ True for a vault that was deleted since the start
function Registry.gone(id)
    return dead[id] == true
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
    local record = adopt({ id = newId(key), type = key, owner = owner, owner_name = Owned.clip(ownerName), name = name, level = 0, made = 1 })
    record.created = os.time()
    Registry.touch(record)
    return record
end

local function markMember(id, identifier)
    memberDirty[id] = memberDirty[id] or {}
    memberDirty[id][identifier] = true
end

function Registry.member(record, identifier, name, rights)
    enlist(record, identifier, name, rights)
    markMember(record.id, identifier)
    Registry.touch(record)
end

function Registry.expel(record, identifier)
    if not record.members[identifier] then
        return false
    end
    record.members[identifier] = nil
    unlink(identifier, record.id)
    markMember(record.id, identifier)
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
    unknown[old], unknown[new] = nil, nil
    local record = records[old]
    local late, people = dirty[old], memberDirty[old] or {}
    if record then
        dirty[old], memberDirty[old] = nil, nil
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
    if not record then
        return
    end
    --@ What the flush did not get to, or all of it when the row did not move, is saved under the new id
    if not ok then
        late, people, deletes[old] = true, record.members, true
    end
    if late then
        dirty[new] = true
    end
    for identifier in pairs(people) do
        markMember(new, identifier)
    end
end

--@ Writes at most BATCH rows. One the database does not take must not keep the others from being saved, so after a failure
--@ they go one by one
---@return table left The rows that are not saved
---@return boolean away Nothing went through, the database is not there
function Registry.write(rows, write)
    local ok, err = pcall(write, rows)
    if ok then
        return {}, false
    end
    if #rows == 1 then
        return rows, true, err
    end
    local left, saved = {}, 0
    for i = 1, #rows do
        --@ Three that fail and none that worked: the rest would only wait for a database that is not there
        if (saved > 0 or i <= 3) and pcall(write, { rows[i] }) then
            saved = saved + 1
        else
            left[#left + 1] = rows[i]
        end
    end
    return left, saved == 0, err
end

--@ What is taken out of the lists here is sent at once, the rest stays in them. A resource that stops can send that too
local function nextOwned()
    local rows = {}
    for id in pairs(dirty) do
        dirty[id] = nil
        local record = records[id]
        if record then
            rows[#rows + 1] = { id, record.key, record.owner, record.ownerName or "", record.name or "", record.level, record.made and 1 or 0, record.created or os.time() }
        end
        if #rows >= BATCH then
            break
        end
    end
    return rows
end

local function nextMembers()
    local rows = {}
    for id, touched in pairs(memberDirty) do
        local record, gone = records[id], {}
        for identifier in pairs(touched) do
            if #rows >= BATCH or #gone >= BATCH then
                break
            end
            touched[identifier] = nil
            local member = record and record.members[identifier]
            if member then
                rows[#rows + 1] = { id, identifier, member.name or "", member.rights }
            else
                gone[#gone + 1] = identifier
            end
        end
        if next(touched) == nil then
            memberDirty[id] = nil
        end
        if #gone > 0 then
            return rows, id, gone
        end
        if #rows >= BATCH then
            break
        end
    end
    return rows
end

--@ stopping sends everything that waits at once: after the first answer nothing of this resource runs anymore
---@return integer saved
function Registry.flush(stopping)
    if not Registry.on or flushing and not stopping then
        return 0
    end
    flushing = true
    local run = stopping and Citizen.CreateThreadNow or function(send)
        send()
    end
    local count, down, again = 0, false, {}
    local function retry(what, left, away, err, mark)
        if #left > 0 then
            failed("%d %s could not be saved, they are tried again: %s", #left, what, tostring(err))
            again[#again + 1] = function()
                for _, row in ipairs(left) do
                    mark(row)
                end
            end
        end
        down = down or away
    end

    while next(dirty) ~= nil and not down do
        local rows = nextOwned()
        count = count + #rows
        if #rows > 0 then
            run(function()
                local left, away, err = Registry.write(rows, Config.DatabaseOwnedSave)
                --@ One alone may be the row that is wrong, it must not hold up the rest
                retry("owned vaults", left, away and #rows > 1, err, function(row)
                    dirty[row[1]] = true
                end)
            end)
        end
    end
    while next(memberDirty) ~= nil and not down do
        local rows, id, gone = nextMembers()
        if #rows > 0 then
            run(function()
                local left, away, err = Registry.write(rows, Config.DatabaseMembersSave)
                retry("members", left, away and #rows > 1, err, function(row)
                    markMember(row[1], row[2])
                end)
            end)
        end
        if gone then
            run(function()
                local ok, err = pcall(Config.DatabaseMembersDelete, id, gone)
                retry("members who were taken out", ok and {} or gone, not ok, err, function(identifier)
                    markMember(id, identifier)
                end)
            end)
        end
    end
    while next(deletes) ~= nil and not down do
        local id = next(deletes)
        deletes[id] = nil
        run(function()
            local ok, err = pcall(Config.DatabaseOwnedDelete, id)
            retry("deleted vaults", ok and {} or { id }, not ok, err, function(gone)
                deletes[gone] = true
            end)
        end)
    end

    for _, mark in ipairs(again) do
        mark()
    end
    flushing = false
    return count
end

--@ A character got another identifier: the vaults they created and the ones they are a member of follow. False when one of
--@ the two could not be read
---@return string[]|false ids
function Registry.moveOwner(old, new)
    if not Registry.on or old == new or not Registry.load(old) or not Registry.load(new) then
        return false
    end
    local ids, moved = {}, {}
    for id in pairs(index[old] or {}) do
        ids[#ids + 1] = id
    end
    for _, id in ipairs(ids) do
        local record = records[id]
        local member = record.members[old]
        --@ The one they have without creating it has the identifier in its id, moveVault takes care of that
        if record.owner == old and record.made then
            Registry.expel(record, new)
            unlink(old, id)
            record.owner = new
            link(new, id)
            Registry.touch(record)
            moved[#moved + 1] = id
        elseif member then
            Registry.expel(record, old)
            if record.owner ~= new then
                Registry.member(record, new, member.name, member.rights)
            end
            moved[#moved + 1] = id
        end
    end
    return moved
end

--@ Lets go of what nobody online needs. online(identifier) and open(id) say what is in use
function Registry.evict(online, open)
    if next(loading) ~= nil or flushing then
        return
    end
    unknown = {}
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
