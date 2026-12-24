OwnedRules = {}

--@ Vaults players create, share and upgrade: what a type allows, who may do what, and what a level is worth.
--@ No natives and no framework, the client reads the same config to show it

local Owned = OwnedRules
local Things = RavenThings

--@ These numbers are stored in the database. Add new ones at the end
Owned.RIGHTS = { put = 1, take = 2, history = 4, manage = 8, craft = 16 }
Owned.ALL = 31

local RIGHTS <const> = Owned.RIGHTS
local MOST_LEVELS <const> = 50
--@ Letters the columns of config.database.lua have room for
local LONGEST_NAME <const> = 80
local LONGEST_VAULT <const> = 100
--@ Of one kind for one owner when the config sets no limit, so all of them fit in the list
Owned.MOST_MADE = 100

function Owned.bits(list)
    local out = 0
    for _, name in ipairs(list or {}) do
        out = out | (RIGHTS[name] or 0)
    end
    return out
end

function Owned.has(rights, name)
    return rights ~= nil and rights & RIGHTS[name] ~= 0
end

local function readRights(list, fallback, say, what)
    if list == nil then
        return fallback
    end
    if type(list) ~= "table" then
        return say("%s has to be a list of put, take, craft, history and manage", what) or fallback
    end
    for _, name in ipairs(list) do
        if not RIGHTS[name] then
            say("%s: there is no right called %s", what, tostring(name))
        end
    end
    return Owned.bits(list)
end

local function readPrice(raw, say, what)
    local out = {}
    for i, entry in ipairs(Things.listOf(raw)) do
        local thing = Things.thing(entry, function(text, ...)
            say(("%s %d "):format(what, i) .. text, ...)
        end)
        if thing then
            --@ Has to be carried, is not taken
            thing.keep = entry.keep == true or nil
            out[#out + 1] = thing
        else
            --@ A price with a mistake in it must not make the thing cheaper
            out.broken = true
        end
    end
    return out
end

--@ 0, false or nil is no limit
local function limit(value)
    value = tonumber(value)
    return value and value > 0 and value or nil
end

local function readLevels(cfg, say)
    if type(cfg.levels) ~= "table" then
        return nil
    end
    local out = {}
    local capacity, slots = limit(cfg.capacity), limit(cfg.slots)
    for i = 1, math.min(#cfg.levels, MOST_LEVELS) do
        local raw = cfg.levels[i]
        if type(raw) ~= "table" then
            say("levels %d has to be a table", i)
            break
        end
        --@ A level that leaves one out keeps what the level before had
        if raw.capacity ~= nil then
            capacity = limit(raw.capacity)
        end
        if raw.slots ~= nil then
            slots = limit(raw.slots)
        end
        out[i] = {
            capacity = capacity,
            slots = slots,
            price = readPrice(raw.price, say, ("levels %d price"):format(i)),
            require = type(raw.require) == "table" and raw.require or nil,
        }
    end
    return out[1] and out or nil
end

--@ users = 2 or { most = 2, crafting = false, idle = 120 }
local function readUsers(raw, say)
    if raw == nil or raw == false then
        return nil
    end
    local known = type(raw) == "table" and raw or { most = raw }
    local most, idle = limit(known.most), limit(known.idle)
    if most and most < 1 or not most and not idle and tonumber(raw) ~= 0 then
        return say("users has to be a number, or a table with most or idle")
    end
    return (most or idle) and { most = most and math.floor(most), crafting = known.crafting ~= false, idle = idle } or nil
end

--@ What a vault type of config.vaults.lua allows. say(text, ...) hears about mistakes, the wrong part is left out.
---@param features table|nil Config.Features, what is false there is off for every vault
function Owned.read(cfg, say, features)
    say = say or function() end
    local function on(name)
        return not features or features[name] ~= false
    end
    local out = {
        shared = cfg.shared == true,
        automatic = cfg.automatic ~= false,
        capacity = limit(cfg.capacity),
        slots = limit(cfg.slots),
        levels = on("levels") and readLevels(cfg, say) or nil,
        manage = type(cfg.manage) == "table" and cfg.manage or nil,
        history = cfg.history ~= false,
        historyJobs = type(cfg.history) == "table" and cfg.history or nil,
        craft = cfg.craft ~= false and on("craft"),
        craftJobs = type(cfg.craft) == "table" and cfg.craft or nil,
        rename = cfg.rename == true and on("names"),
        delete = cfg.delete ~= false and on("delete"),
        users = on("users") and readUsers(cfg.users, say) or nil,
        perPlayer = limit(cfg.perPlayer),
        --@ Players may have created some, also when creating is turned off now
        made = type(cfg.create) == "table",
    }
    if out.shared and out.perPlayer then
        say("perPlayer does nothing for a shared vault, create.most says how many the job can have")
        out.perPlayer = nil
    end
    if out.made and on("create") then
        out.create = {
            most = limit(cfg.create.most),
            price = readPrice(cfg.create.price, say, "create price"),
            require = type(cfg.create.require) == "table" and cfg.create.require or nil,
        }
        out.rename = cfg.rename ~= false and on("names")
    elseif not out.made and cfg.create ~= nil and cfg.create ~= false then
        say("create has to be a table")
    end
    if cfg.share and out.shared then
        say("share does nothing for a shared vault, its jobs say who gets in")
    elseif type(cfg.share) == "table" and on("share") then
        local offer = readRights(cfg.share.rights, Owned.ALL, say, "share rights")
        if not out.craft then
            offer = offer & ~RIGHTS.craft
        end
        out.share = {
            most = limit(cfg.share.most),
            joins = limit(cfg.share.joins),
            ask = cfg.share.ask ~= false,
            offer = offer,
            default = readRights(cfg.share.default, Owned.bits({ "put", "take", "history" }), say, "share default") & offer,
        }
    end
    if cfg.group == true and out.shared then
        say("a shared vault belongs to its jobs, group does nothing here")
    elseif cfg.group == true then
        --@ The group says who gets in and how big it is, so there is nothing to create, share or keep here
        for _, name in ipairs({ "create", "share" }) do
            if cfg[name] then
                say("%s does nothing for the vault of a group", name)
            end
        end
        out.group, out.automatic, out.made, out.rename, out.delete = true, false, false, false, false
        out.create, out.share, out.perPlayer, out.kept = nil, nil, nil, false
        return out
    end
    if not out.automatic and not out.made then
        say("nobody can get one: automatic is off and there is no create")
    end
    --@ Without any of these a vault is only its storage, and nothing about it is kept in the database
    out.kept = (out.made or out.share or out.levels or out.rename) and true or false
    return out
end

--@ How many vaults of a kind count against the limit that is reached first, and that limit. nil is none
---@param own integer Created by them
---@param joined integer Of others, where they are a member
function Owned.tally(kind, own, joined)
    local most = kind.create and kind.create.most
    if kind.perPlayer and (not most or kind.perPlayer - own - joined < most - own) then
        return own + joined, kind.perPlayer
    end
    return own, most
end

--@ Whether they can become a member of one more
function Owned.mayJoin(kind, own, joined)
    local joins = kind.share and kind.share.joins
    return not (joins and joined >= joins) and not (kind.perPlayer and own + joined >= kind.perPlayer)
end

--@ The names a shared vault is owned by can not be an identifier
function Owned.owner(shared, key, identifier)
    return shared and "@" .. key or identifier
end

--@ record = { owner, members = { [identifier] = { rights } } }, nil for a vault nothing is kept about
---@param who table { identifier, job, grade }
---@return integer|nil rights nil when they may not even open it
function Owned.rights(kind, cfg, key, who, record)
    local rights
    if kind.group then
        --@ server/groups.lua asked the group for them a moment ago
        if not record or not record.rights then
            return nil
        end
        rights = record.rights & ~RIGHTS.manage
    elseif kind.shared then
        --@ Two shared vaults of the config may store under one id, a created one belongs to a single type
        if record and record.made and record.owner ~= Owned.owner(true, key) then
            return nil
        end
        rights = RIGHTS.put | RIGHTS.take | RIGHTS.history | RIGHTS.craft
        if kind.historyJobs and not VaultRules.gradeOk(kind.historyJobs, who.job, who.grade) then
            rights = rights & ~RIGHTS.history
        end
        if kind.manage and VaultRules.gradeOk(kind.manage, who.job, who.grade) then
            rights = rights | RIGHTS.manage
        end
    elseif not record or record.owner == who.identifier then
        rights = Owned.ALL
    else
        local member = kind.share and record.members[who.identifier]
        if not member then
            return nil
        end
        rights = member.rights & kind.share.offer
    end
    if not kind.history then
        rights = rights & ~RIGHTS.history
    end
    if not VaultRules.gradeOk(cfg.take, who.job, who.grade) then
        rights = rights & ~RIGHTS.take
    end
    if not kind.craft or not VaultRules.gradeOk(kind.craftJobs or cfg.take, who.job, who.grade) then
        rights = rights & ~RIGHTS.craft
    end
    return rights
end

--@ The config may have lost levels since the vault was upgraded
function Owned.level(kind, record)
    return math.min(record and record.level or 0, kind.levels and #kind.levels or 0)
end

---@return number|nil capacity, integer|nil slots nil is no limit
function Owned.room(kind, level)
    local at = kind.levels and kind.levels[level] or kind
    return at.capacity, at.slots
end

--@ The name of a person as the database takes it
function Owned.clip(name)
    if type(name) ~= "string" then
        return nil
    end
    if not utf8.len(name) then
        name = name:gsub("[\x80-\xff]", "?")
    end
    local after = utf8.offset(name, LONGEST_NAME + 1)
    return after and name:sub(1, after - 1) or name
end

--@ A name as it is kept, nil when it is too short, too long or not text. Marks that colour chat and game texts go
---@param rules table { least, most, blocked = { "word" } }
function Owned.name(raw, rules)
    if type(raw) ~= "string" or #raw > 400 or not utf8.len(raw) then
        return nil
    end
    local text = raw:gsub("[%c~^<>]", ""):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    local length = utf8.len(text)
    if length < (rules.least or 1) or length > math.min(rules.most or 24, LONGEST_VAULT) then
        return nil
    end
    local low = text:lower()
    for _, word in ipairs(rules.blocked or {}) do
        if low:find(tostring(word):lower(), 1, true) then
            return nil
        end
    end
    return text
end

--@ What is missing of a price, the first one that is not there
---@param count fun(kind: string, name: string): integer
---@return table|nil entry
function Owned.missing(price, count)
    local need = {}
    for i = 1, #price do
        local entry = price[i]
        local id = entry.kind .. ":" .. entry.name
        need[id] = (need[id] or 0) + entry.count
        if count(entry.kind, entry.name) < need[id] then
            return entry
        end
    end
    return nil
end

--@ A member another member may change: only the owner touches those who manage, and hands out manage.
--@ Everyone else gives no more than they have themselves
---@param mine integer The rights of the one who asks
---@param owns boolean
---@param member table { rights }
---@param offer integer
---@param wanted integer|nil nil takes the member out
function Owned.mayChange(mine, owns, member, offer, wanted)
    if owns then
        return wanted == nil or wanted & ~member.rights & ~offer == 0
    end
    if not Owned.has(mine, "manage") or Owned.has(member.rights, "manage") then
        return false
    end
    return wanted == nil or wanted & ~member.rights & ~(offer & mine & ~RIGHTS.manage) == 0
end

--@ A list of what to move from the net: { { kind, name }, ... } with kind as a place in KINDS. Each thing once
Owned.KINDS = { "items", "accounts", "weapon" }

function Owned.wanted(raw, most)
    if type(raw) ~= "table" then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, math.min(#raw, most) do
        local entry = raw[i]
        local kind = type(entry) == "table" and Owned.KINDS[math.tointeger(entry[1])]
        local name = kind and entry[2]
        if type(name) ~= "string" or name == "" or #name > 64 then
            return nil
        end
        local id = kind .. ":" .. name
        if not seen[id] then
            seen[id] = true
            out[#out + 1] = { kind = kind, name = name }
        end
    end
    return out
end

return OwnedRules
