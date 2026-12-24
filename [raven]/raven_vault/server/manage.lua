local Owned = OwnedRules
local vaults, store, notify = Vault.types, Vault.store, Vault.notify

--@ The list of vaults at a place, getting new ones, and what the owner does with them

--@ visits[playerId] = { place, entries }: where they stand and the vaults they were last shown there, by number
local visits = {}
local LIST_FIELDS <const> = { "identifier", "job", "getInventoryItem", "getName" }
--@ Vaults of others in the list. Their own are always all in it
local MOST_SHARED <const> = math.max(0, math.tointeger(Config.SharedListed) or 100)
local MOST_READERS <const> = 100

function Vault.leave(playerId)
    visits[playerId] = nil
    Vault.uninvite(playerId)
end

local function tell(playerId, key, ...)
    Config.FrameworkNotify(playerId, key, "success", ...)
end

local function labelOf(v, record)
    return record and record.name or v.cfg.label
end

--@ True when the player stands at the place and it is there for them
local function at(playerId, player, place)
    if not VaultRules.gradeOk(place.jobs, player.job, player.grade) then
        return false, "no_access"
    end
    if not Vault.within(playerId, place.coords, place.radius, place.bucket) then
        return false, "too_far"
    end
    return true
end

local function mayCreate(v, player)
    if not v.kind.create or not VaultRules.gradeOk(v.cfg.jobs, player.job, player.grade) then
        return false
    end
    --@ A new one for the job is for those who run its vaults
    return not v.cfg.shared or v.kind.manage ~= nil and VaultRules.gradeOk(v.kind.manage, player.job, player.grade)
end

---@return integer own, integer joined
local function countOf(v, player)
    local owned, shared = Registry.of(Owned.owner(v.cfg.shared, v.key, player.identifier), v.key)
    return #owned, #shared
end

--@ What this player can open at a place, in the order of the config: the vault they have anyway, their own, then shared with them
local function entriesOf(player, place)
    local out, others = {}, 0
    for _, key in ipairs(place.keys) do
        local v = vaults[key]
        local function add(id)
            local record = Vault.recordOf(v, id, player)
            if (record or not v.kind.kept) and Vault.rightsOf(player, v, record) then
                out[#out + 1] = { key = key, id = id, record = record }
            end
        end
        if VaultRules.gradeOk(v.cfg.jobs, player.job, player.grade) then
            for _, record in ipairs(Groups.records(v, player.identifier)) do
                out[#out + 1] = { key = key, id = record.id, record = record }
            end
            if v.kind.automatic then
                add(VaultRules.storageId(v.cfg, key, player.identifier))
            end
            if v.kind.kept then
                local owned, shared = Registry.of(Owned.owner(v.cfg.shared, key, player.identifier), key)
                for _, id in ipairs(owned) do
                    add(id)
                end
                if v.kind.share then
                    for i = 1, math.min(#shared, MOST_SHARED - others) do
                        add(shared[i])
                    end
                    others = math.min(others + #shared, MOST_SHARED)
                end
            end
        end
    end
    return out
end

local function creatable(player, place)
    local out = {}
    for _, key in ipairs(place.keys) do
        if mayCreate(vaults[key], player) then
            out[#out + 1] = key
        end
    end
    return out
end

--@ True when a require of the config is met. A copy of the framework file without the function meets none
local function allowed(playerId, require)
    if not require then
        return true
    end
    return Config.FrameworkAllowed ~= nil and Config.FrameworkAllowed(playerId, require) == true
end

local function round(value)
    local near = math.floor(value * 10 + 0.5) / 10
    return math.tointeger(near) or near
end

local function sendList(playerId, player, visit)
    local ids = {}
    for i, entry in ipairs(visit.entries) do
        ids[i] = entry.id
    end
    local loaded = store:loadMany(ids)
    local rows, open = {}, {}
    for _, s in ipairs(Vault.sessions[playerId] or {}) do
        open[s.id] = s.n
    end
    for i, entry in ipairs(visit.entries) do
        local v, data = vaults[entry.key], loaded[entry.id]
        local record = entry.record
        rows[i] = {
            k = entry.key,
            m = record and record.name or nil,
            l = record and Owned.level(v.kind, record) or nil,
            o = record and not v.cfg.shared and record.owner ~= player.identifier and record.ownerName or nil,
            u = data and round(store:used(data, v.cfg.mode or Config.Mode)) or nil,
            z = data and store:slotsUsed(data) or nil,
            n = open[entry.id],
            b = Vault.crowd(v, entry.id, playerId) ~= nil or nil,
        }
    end
    local new = {}
    for i, key in ipairs(creatable(player, visit.place)) do
        local v = vaults[key]
        local own, joined = countOf(v, player)
        new[i] = { k = key, c = own, j = joined > 0 and v.kind.perPlayer and joined or nil, f = not allowed(playerId, v.kind.create.require) or nil }
    end
    TriggerClientEvent("raven_vault:list", playerId, rows, new, visit.place.two or nil)
end

--@ Reads the vaults of the player again. nil when they are not at the place or the database does not answer
local function look(playerId, place)
    local player = Config.FrameworkPlayer(playerId, LIST_FIELDS)
    if not player then
        return nil
    end
    local ok, why = at(playerId, player, place)
    if not ok then
        visits[playerId] = nil
        notify(playerId, why)
        return nil
    end
    if not Vault.know(playerId, player) then
        notify(playerId, "unavailable")
        return nil
    end
    local visit = { place = place, entries = entriesOf(player, place) }
    visits[playerId] = visit
    return visit, player
end

--@ where is the name of a vault of the config, or false for Config.Points
RegisterNetEvent("raven_vault:visit", function(where, index)
    local playerId = source
    if RavenStorage.limited(playerId, "open", 3, 1000) then
        return
    end
    if where ~= false and type(where) ~= "string" then
        return
    end
    local place = Vault.place(where, index)
    if not place then
        return
    end
    Vault.alone(playerId, "the vaults at a place", function()
        local visit, player = look(playerId, place)
        if not visit then
            return false
        end
        local count = #visit.entries
        if count == 1 then
            local entry = visit.entries[1]
            return Vault.begin(playerId, entry.key, { place = place, id = entry.id, listed = #creatable(player, place) > 0 })
        end
        if count == 0 and #creatable(player, place) == 0 then
            notify(playerId, "nothing_here")
            return false
        end
        Vault.close(playerId)
        sendList(playerId, player, visit)
        return true
    end)
end)

--@ The list again, while a vault is open or after something changed
RegisterNetEvent("raven_vault:look", function()
    local playerId = source
    local visit = visits[playerId]
    if not visit or RavenStorage.limited(playerId, "look", 4, 700) then
        return
    end
    Vault.alone(playerId, "the vaults at a place", function()
        local fresh, player = look(playerId, visit.place)
        if fresh then
            sendList(playerId, player, fresh)
        end
        return fresh ~= nil
    end)
end)

--@ index is the number in the list, slot 1 or 2 which side of the screen
RegisterNetEvent("raven_vault:pick", function(index, slot)
    local playerId = source
    local visit = visits[playerId]
    local entry = visit and math.type(index) == "integer" and visit.entries[index]
    if not entry or slot ~= 1 and slot ~= 2 or RavenStorage.limited(playerId, "open", 3, 1000) then
        return
    end
    Vault.alone(playerId, "opening " .. entry.key, function()
        local player = Config.FrameworkPlayer(playerId, LIST_FIELDS)
        local ok, why = false, nil
        if player then
            ok, why = at(playerId, player, visit.place)
        end
        if not ok then
            if why then
                notify(playerId, why)
            end
            return false
        end
        return Vault.begin(playerId, entry.key, { place = visit.place, id = entry.id, slot = slot, listed = true })
    end)
end)

--@ Why a price can not be paid right now, with the values of the text
local function short(playerId, player, price)
    if price.broken then
        Console.warning("config", "a price of a vault has a mistake in it, nobody can pay it until it is fixed")
        return "unavailable"
    end
    if #price == 0 then
        return nil
    end
    if not player.held or not player.take or not player.give then
        Console.warning("config", "prices of vaults need the functions of the new config.framework.server.lua")
        return "unavailable"
    end
    local entry = Owned.missing(price, player.held)
    if entry then
        return "missing_thing", entry.count, entry.name
    end
    return nil
end

--@ Takes all of a price or nothing of it. Nothing in here waits
local function pay(playerId, player, price, reason)
    local taken = {}
    for i = 1, #price do
        local entry = price[i]
        if not entry.keep then
            local ok, done, weapon = pcall(player.take, entry, reason)
            if not ok or done ~= true then
                for j = #taken, 1, -1 do
                    local back, err = pcall(player.give, taken[j].entry, reason .. " (given back)", taken[j].weapon)
                    if not back or err == false then
                        Console.error("vaults", "%s x%d could not be given back to %s (id %s): %s", taken[j].entry.name, taken[j].entry.count, player.name(), playerId, tostring(err))
                    end
                end
                if not ok then
                    Console.error("vaults", "%s x%d could not be taken from %s (id %s): %s", entry.name, entry.count, player.name(), playerId, tostring(done))
                end
                return false
            end
            taken[#taken + 1] = { entry = entry, weapon = weapon }
        end
    end
    return true
end

local function priceText(price)
    local out = {}
    for i = 1, #price do
        out[i] = ("%s x%d"):format(price[i].name, price[i].count)
    end
    return #out > 0 and table.concat(out, ", ") or "nothing"
end

--@ A name from the net: nil, false when there is none, or the name
local function nameOf(raw)
    if raw == nil or raw == "" then
        return false
    end
    return Owned.name(raw, Config.Names or {})
end

local function saveSoon()
    CreateThread(Registry.flush)
end

RegisterNetEvent("raven_vault:create", function(key, name, slot)
    local playerId = source
    local visit = visits[playerId]
    local v = type(key) == "string" and vaults[key]
    if not visit or not v or not v.kind.create or RavenStorage.limited(playerId, "create", 2, 1500) then
        return
    end
    local here = false
    for _, known in ipairs(visit.place.keys) do
        here = here or known == key
    end
    if not here then
        return
    end

    Vault.alone(playerId, "creating a vault", function()
        local create = v.kind.create
        local wanted = v.kind.rename and nameOf(name)
        if wanted == nil then
            notify(playerId, "bad_name")
            return false
        end

        --@ Runs twice, a hook may have waited in between
        local function ready()
            local player = Config.FrameworkPlayer(playerId)
            if not player then
                return nil
            end
            local ok, why = at(playerId, player, visit.place)
            if not ok then
                return nil, why
            end
            if not mayCreate(v, player) or not allowed(playerId, create.require) then
                return nil, "not_allowed_create"
            end
            local own, joined = countOf(v, player)
            local used, most = Owned.tally(v.kind, own, joined)
            if own >= Owned.MOST_MADE or most and used >= most then
                return nil, "too_many"
            end
            local missing, count, thing = short(playerId, player, create.price)
            if missing then
                return nil, missing, count, thing
            end
            return player
        end

        local first = Config.FrameworkPlayer(playerId, LIST_FIELDS)
        if not first or not Vault.know(playerId, first) then
            notify(playerId, "unavailable")
            return false
        end
        local player, why, count, thing = ready()
        if player then
            local ok, refusal = RavenHooks.allow("WillCreate", playerId, key, wanted or nil)
            if not ok then
                notify(playerId, refusal or "not_allowed_create")
                return false
            end
            player, why, count, thing = ready()
        end
        if not player then
            if why then
                notify(playerId, why, count, thing)
            end
            return false
        end
        if not pay(playerId, player, create.price, "Vault " .. key) then
            notify(playerId, "unavailable")
            return false
        end

        local record = Registry.create(key, Owned.owner(v.cfg.shared, key, player.identifier), not v.cfg.shared and player.name() or nil, wanted or nil)
        saveSoon()
        tell(playerId, "created", labelOf(v, record))
        Vault.log("Vault create", ("%s [%d] created %s %s for %s"):format(player.name(), playerId, record.id, wanted and ('"' .. wanted .. '"') or "", priceText(create.price)),
            playerId, record.id)
        RavenHooks.run("OnCreated", playerId, key, record.id, record.name)

        local fresh, who = look(playerId, visit.place)
        if not fresh then
            return true
        end
        for _, entry in ipairs(fresh.entries) do
            if entry.id == record.id and (slot == 1 or slot == 2) then
                if Vault.begin(playerId, key, { place = visit.place, id = record.id, slot = slot, listed = true }) then
                    return true
                end
                break
            end
        end
        --@ The numbers of the list are different now, also when the new one does not open
        sendList(playerId, who, fresh)
        return true
    end)
end)

local function sendPeople(playerId, player, s)
    local v, record = vaults[s.key], s.record
    if not v.kind.share or not record then
        return
    end
    local rows = {}
    for identifier, member in pairs(record.members) do
        rows[#rows + 1] = { member.n, member.name or "?", member.rights, identifier == player.identifier or nil }
    end
    table.sort(rows, function(a, b)
        return a[1] < b[1]
    end)
    TriggerClientEvent("raven_vault:people", playerId, s.n, rows, record.ownerName)
end

local manage = {}

local SINGLE <const> = {}
for _, bit in pairs(Owned.RIGHTS) do
    SINGLE[bit] = true
end

--@ who = { playerId, player, s, v, record, rights, owns }

function manage.people(who)
    sendPeople(who.playerId, who.player, who.s)
end

--@ invites[playerId] = { from, by, key, id, rights, ends }: one at a time, until they accept it or the time is over
local invites = {}

local function inviteOf(playerId)
    local invite = invites[playerId]
    if invite and GetGameTimer() >= invite.ends then
        invites[playerId] = nil
        return nil
    end
    return invite
end

function Vault.uninvite(playerId)
    invites[playerId] = nil
end

--@ Why this player can not become a member right now. What is known about their vaults has to be loaded
local function unfit(v, record, target)
    local most = v.kind.share.most
    if record.owner == target.identifier or record.members[target.identifier] then
        return "member_already"
    end
    if most and Registry.memberCount(record) >= most then
        return "member_most"
    end
    local own, joined = countOf(v, target)
    return not Owned.mayJoin(v.kind, own, joined) and "member_limit" or nil
end

local function join(record, key, by, byId, target, targetId, rights)
    Registry.member(record, target.identifier, target.name(), rights)
    saveSoon()
    Vault.log("Vault share", ("%s [%d] let %s [%d] into %s with rights %d"):format(by.name(), byId, target.name(), targetId, record.id, rights),
        byId, record.id, targetId)
    RavenHooks.run("OnShared", byId, key, record.id, target.identifier, rights)
end

function manage.share(who, targetId, rights)
    local share = who.v.kind.share
    if not share or not who.record or not Owned.has(who.rights, "manage") then
        return "not_yours"
    end
    if math.type(targetId) ~= "integer" then
        return
    end
    if rights == nil then
        rights = who.owns and share.default or share.default & who.rights & ~Owned.RIGHTS.manage
    end
    if math.type(rights) ~= "integer" or not Owned.mayChange(who.rights, who.owns, { rights = 0 }, share.offer, rights) then
        return "not_yours"
    end

    local function check()
        local target = targetId ~= who.playerId and Config.FrameworkPlayer(targetId, LIST_FIELDS)
        local mine, theirs = GetPlayerPed(who.playerId), target and GetPlayerPed(targetId) or 0
        if not target or mine == 0 or theirs == 0 or GetPlayerRoutingBucket(who.playerId) ~= GetPlayerRoutingBucket(targetId)
            or #(GetEntityCoords(mine) - GetEntityCoords(theirs)) > (Config.ShareDistance or 5.0) then
            return nil, "not_near"
        end
        if share.ask and inviteOf(targetId) then
            return nil, "invite_waits"
        end
        local why = unfit(who.v, who.record, target)
        if why then
            return nil, why, target.name()
        end
        return target
    end

    --@ How many vaults they are in already
    local first = targetId ~= who.playerId and Config.FrameworkPlayer(targetId, LIST_FIELDS)
    if first and not Vault.know(targetId, first) then
        return "unavailable"
    end
    if not who.still("manage") then
        return
    end
    local target, why, name = check()
    if not target then
        return why, name
    end
    local ok, refusal = RavenHooks.allow("WillShare", who.playerId, who.s.key, who.s.id, targetId, rights)
    if not ok then
        return refusal or "not_yours"
    end
    if not who.still("manage") then
        return
    end
    if not Owned.mayChange(who.rights, who.owns, { rights = 0 }, share.offer, rights) then
        return "not_yours"
    end
    target, why, name = check()
    if not target then
        return why, name
    end

    if share.ask then
        local seconds = Config.Invite and tonumber(Config.Invite.seconds) or 20
        invites[targetId] = {
            from = who.playerId, by = who.player.identifier, key = who.s.key, id = who.s.id, rights = rights, ends = GetGameTimer() + seconds * 1000,
        }
        TriggerClientEvent("raven_vault:invited", targetId, who.s.key, who.player.name(), who.record.name)
        tell(who.playerId, "invite_sent", target.name())
        return
    end
    join(who.record, who.s.key, who.player, who.playerId, target, targetId, rights)
    tell(who.playerId, "member_added", target.name())
    Config.FrameworkNotify(targetId, "shared_with", "info", who.player.name())
    sendPeople(who.playerId, who.player, who.s)
end

--@ The invited one said yes. Everything that let the other one ask has to hold still
RegisterNetEvent("raven_vault:accept", function()
    local playerId = source
    local invite = inviteOf(playerId)
    if not invite or RavenStorage.limited(playerId, "accept", 2, 1000) then
        return
    end
    Vault.alone(playerId, "joining " .. invite.id, function()
        local me = Config.FrameworkPlayer(playerId, LIST_FIELDS)
        if not me or not Vault.know(playerId, me) then
            notify(playerId, "unavailable")
            return false
        end
        --@ Reading may have waited
        if inviteOf(playerId) ~= invite then
            return false
        end
        invites[playerId] = nil
        local v, record = vaults[invite.key], Registry.get(invite.id)
        local by = Config.FrameworkPlayer(invite.from, LIST_FIELDS)
        local rights = record and by and by.identifier == invite.by and Vault.rightsOf(by, v, record) or nil
        if not Owned.has(rights, "manage") or not Owned.mayChange(rights, record.owner == by.identifier, { rights = 0 }, v.kind.share.offer, invite.rights) then
            notify(playerId, "invite_gone")
            return false
        end
        local why = unfit(v, record, me)
        if why then
            notify(playerId, why == "member_limit" and "join_limit" or why, me.name())
            return false
        end
        join(record, invite.key, by, invite.from, me, playerId, invite.rights)
        tell(playerId, "joined", labelOf(v, record))
        tell(invite.from, "member_added", me.name())
        for _, s in ipairs(Vault.sessions[invite.from] or {}) do
            if s.id == invite.id then
                sendPeople(invite.from, by, s)
            end
        end
        return true
    end)
end)

--@ One right on or off. What the others are is read here, the page may not have the last answer yet
function manage.rights(who, n, bit, on)
    local share = who.v.kind.share
    local member, identifier
    if share and who.record then
        member, identifier = Registry.byNumber(who.record, n)
    end
    if not member or not SINGLE[bit] or type(on) ~= "boolean" then
        return
    end
    local rights = on and member.rights | bit or member.rights & ~bit
    if not Owned.mayChange(who.rights, who.owns, member, share.offer, rights) then
        return "not_yours"
    end
    if member.rights ~= rights then
        Registry.member(who.record, identifier, member.name, rights)
        saveSoon()
        Vault.log("Vault share", ("%s [%d] gave %s rights %d in %s"):format(who.player.name(), who.playerId, member.name or "?", rights, who.s.id),
            who.playerId, who.s.id, identifier)
        RavenHooks.run("OnShared", who.playerId, who.s.key, who.s.id, identifier, rights)
        Vault.recheck(who.s.id)
        Vault.describeAll(who.s.id)
    end
    sendPeople(who.playerId, who.player, who.s)
end

local function expel(who, member, identifier)
    Registry.expel(who.record, identifier)
    saveSoon()
    RavenHooks.run("OnShared", who.playerId, who.s.key, who.s.id, identifier, nil)
    Vault.recheck(who.s.id)
end

function manage.remove(who, n)
    local share = who.v.kind.share
    local member, identifier
    if share and who.record then
        member, identifier = Registry.byNumber(who.record, n)
    end
    if not member then
        return
    end
    if identifier == who.player.identifier or not Owned.mayChange(who.rights, who.owns, member, share.offer, nil) then
        return "not_yours"
    end
    expel(who, member, identifier)
    tell(who.playerId, "member_removed", member.name or "?")
    Vault.log("Vault share", ("%s [%d] took %s out of %s"):format(who.player.name(), who.playerId, member.name or "?", who.s.id),
        who.playerId, who.s.id, identifier)
    sendPeople(who.playerId, who.player, who.s)
end

function manage.leave(who)
    local member = who.record and who.record.members[who.player.identifier]
    if not member then
        return
    end
    Vault.drop(who.playerId, who.s)
    expel(who, member, who.player.identifier)
    tell(who.playerId, "left_vault")
    Vault.log("Vault share", ("%s [%d] left %s"):format(who.player.name(), who.playerId, who.s.id),
        who.playerId, who.s.id, Vault.hostOf(who.player, who.s))
end

function manage.rename(who, raw)
    if not who.v.kind.rename or not who.record or not Owned.has(who.rights, "manage") then
        return "not_yours"
    end
    local name = nameOf(raw)
    if name == nil then
        return "bad_name"
    end
    if (who.record.name or false) == name then
        return
    end
    who.record.name = name or nil
    Registry.touch(who.record)
    saveSoon()
    Vault.describeAll(who.s.id)
    tell(who.playerId, "renamed")
    Vault.log("Vault rename", ("%s [%d] named %s %s"):format(who.player.name(), who.playerId, who.s.id, name and ('"' .. name .. '"') or "nothing"),
        who.playerId, who.s.id, Vault.hostOf(who.player, who.s))
end

--@ expected is the level the player saw. Two people who press at the same time do not pay for two levels
function manage.upgrade(who, expected)
    local kind, record = who.v.kind, who.record
    if not kind.levels or not record or not Owned.has(who.rights, "manage") then
        return "not_yours"
    end
    local level = Owned.level(kind, record)
    local nextLevel = kind.levels[level + 1]
    if not nextLevel then
        return
    end

    local function ready()
        if Owned.level(kind, record) ~= expected then
            Vault.describeAll(who.s.id)
            return nil, "upgraded_already"
        end
        if not allowed(who.playerId, nextLevel.require) then
            return nil, "not_allowed_upgrade"
        end
        local player = Config.FrameworkPlayer(who.playerId)
        if not player then
            return nil
        end
        local missing, count, thing = short(who.playerId, player, nextLevel.price)
        if missing then
            return nil, missing, count, thing
        end
        return player
    end

    local player, why, count, thing = ready()
    if player then
        local ok, refusal = RavenHooks.allow("WillUpgrade", who.playerId, who.s.key, who.s.id, level + 1)
        if not ok then
            return refusal or "not_allowed_upgrade"
        end
        if not who.still("manage") then
            return
        end
        player, why, count, thing = ready()
    end
    if not player then
        return why, count, thing
    end
    if not pay(who.playerId, player, nextLevel.price, "Vault upgrade " .. who.s.key) then
        return "unavailable"
    end

    record.level = level + 1
    Registry.touch(record)
    saveSoon()
    Vault.describeAll(who.s.id)
    Vault.rebroadcast(who.s.id)
    tell(who.playerId, "upgraded")
    Vault.log("Vault upgrade", ("%s [%d] upgraded %s to level %d for %s"):format(player.name(), who.playerId, who.s.id, level + 1, priceText(nextLevel.price)),
        who.playerId, who.s.id, Vault.hostOf(who.player, who.s))
    RavenHooks.run("OnUpgraded", who.playerId, who.s.key, who.s.id, level + 1)
end

local function closeFor(id)
    local open = {}
    for playerId, mine in pairs(Vault.sessions) do
        for i = 1, #mine do
            if mine[i].id == id then
                open[#open + 1] = { playerId, mine[i] }
            end
        end
    end
    for _, entry in ipairs(open) do
        Vault.drop(entry[1], entry[2])
    end
end

function manage.delete(who)
    local record = who.record
    if not record or not record.made or not who.v.kind.delete or not (who.owns or who.v.cfg.shared and Owned.has(who.rights, "manage")) then
        return "not_yours"
    end
    if store:isEmpty(who.s.id) ~= true then
        return "not_empty"
    end
    local ok, refusal = RavenHooks.allow("WillDelete", who.playerId, who.s.key, who.s.id)
    if not ok then
        return refusal or "not_yours"
    end
    if not who.still("manage") then
        return
    end
    --@ Nothing waits from here until it is gone, so nobody can put something in meanwhile
    if not store:peek(who.s.id) or store:isEmpty(who.s.id) ~= true then
        return "not_empty"
    end
    Registry.delete(record)
    History.forget(record.id)
    closeFor(record.id)
    store:drop(record.id)
    saveSoon()
    tell(who.playerId, "deleted")
    Vault.log("Vault delete", ("%s [%d] deleted the empty %s"):format(who.player.name(), who.playerId, record.id),
        who.playerId, record.id, Vault.hostOf(who.player, who.s))
    RavenHooks.run("OnDeleted", who.playerId, who.s.key, record.id)
end

local function reader(s, identifier, name, new)
    s.readers, s.readerOf = s.readers or {}, s.readerOf or {}
    local n = s.readerOf[identifier]
    if not n and #s.readers < MOST_READERS then
        n = #s.readers + 1
        s.readers[n], s.readerOf[identifier] = identifier, n
        new[#new + 1] = { n, name or "" }
    end
    return n
end

--@ before is the number of the last line that is shown, 0 for the first page. person is a number from an earlier answer
function manage.history(who, before, person, act)
    local s = who.s
    if not History.on or not Owned.has(who.rights, "history") or not who.v.kind.history then
        return "not_yours"
    end
    if math.type(before) ~= "integer" or before < 0 or act ~= nil and (math.type(act) ~= "integer" or act < 1 or act > 4) then
        return
    end
    local identifier
    if person ~= nil then
        identifier = s.readers and s.readers[person]
        if not identifier then
            return
        end
    end
    local new = {}
    if before == 0 and person == nil and act == nil then
        --@ A page that starts from nothing knows nobody yet
        s.readers, s.readerOf = nil, nil
    end
    local first = s.readers == nil
    local rows = History.read(s.id, before, identifier, act)
    local names = first and rows and History.people(s.id) or {}
    if not rows or not names then
        return "unavailable"
    end
    if not who.still("history") then
        return
    end
    for _, row in ipairs(names) do
        reader(s, row.identifier, row.name, new)
    end
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = { row.n, row.at, reader(s, row.identifier, row.name, new) or 0, row.act, row.kind, row.item, row.amount }
    end
    TriggerClientEvent("raven_vault:history", who.playerId, s.n, out, new, #rows >= History.PAGE or nil, first or nil)
end

--@ Reading does not wait for the others, the rest is one at a time for each player
local READS <const> = { people = true, history = true }

RegisterNetEvent("raven_vault:manage", function(n, act, a, b, c)
    local playerId = source
    local s = Vault.session(playerId, n)
    local run = type(act) == "string" and manage[act]
    if not s or n == nil or not run or RavenStorage.limited(playerId, "manage", 6, 400) then
        return
    end

    Vault.used(s)
    local function handle()
        local player, v = Vault.still(playerId, s)
        if not player then
            return
        end
        local who = {
            playerId = playerId,
            player = player,
            s = s,
            v = v,
            record = s.record,
            rights = Vault.sessionRights(player, s) or 0,
            owns = s.record ~= nil and not s.admin and s.record.owner == player.identifier,
        }
        --@ After something that may have waited: is the vault still open, and may they still
        who.still = function(right)
            if Vault.session(playerId, s.n) ~= s then
                return false
            end
            local now = Vault.still(playerId, s, { "identifier", "job", "isAdmin", "getInventoryItem" })
            who.rights = now and Vault.sessionRights(now, s) or 0
            return Owned.has(who.rights, right)
        end
        local why, count, thing = run(who, a, b, c)
        if why then
            notify(playerId, why, count, thing)
        end
    end

    if READS[act] then
        local ok, err = pcall(handle)
        if not ok then
            Console.error("vaults", "%s of %s for id %s failed: %s", act, s.id, playerId, tostring(err))
        end
        return
    end
    Vault.alone(playerId, act .. " of " .. s.id, handle)
end)

--@ For other scripts. None of these take a price or ask where the player stands

local function recordFor(id)
    local record = type(id) == "string" and Registry.find(id) or nil
    return record, record and vaults[record.key]
end

--@ nil for a shared vault, nobody owns that one
local function ownerOf(record)
    local v = vaults[record.key]
    return v and not v.cfg.shared and record.owner or nil
end

--@ owner is an identifier, nothing for a shared vault. Returns the id of the new vault
exports("createVault", function(key, owner, name)
    local v = vaults[key]
    if not v or not Registry.on or not v.kind.kept or not v.cfg.shared and (type(owner) ~= "string" or owner == "") or not Registry.prepare() then
        return nil
    end
    local record = Registry.create(key, Owned.owner(v.cfg.shared, key, owner), nil, nameOf(name) or nil)
    saveSoon()
    Vault.log("Vault create", ("%s created for %s by %s"):format(record.id, record.owner, GetInvokingResource() or "?"),
        nil, record.id, ownerOf(record))
    return record.id
end)

local function infoOf(record)
    local v = vaults[record.key]
    local capacity, slots
    if v then
        capacity, slots = Owned.room(v.kind, Owned.level(v.kind, record))
    end
    local members = {}
    for identifier, member in pairs(record.members) do
        members[#members + 1] = { identifier = identifier, name = member.name, rights = member.rights }
    end
    return {
        id = record.id,
        vault = record.key,
        owner = record.owner,
        name = record.name,
        level = record.level,
        created = record.made,
        capacity = capacity,
        slots = slots,
        members = members,
    }
end

--@ nil for a vault nothing is kept about
exports("vaultInfo", function(id)
    local record = recordFor(id)
    return record and infoOf(record) or nil
end)

--@ What a character owns and what is shared with them, of one kind or of all. nil when that could not be read
exports("vaultsOf", function(identifier, key)
    if type(identifier) ~= "string" or not Registry.load(identifier) then
        return nil
    end
    local out = {}
    for name in pairs(vaults) do
        if key == nil or key == name then
            local owned, shared = Registry.of(identifier, name)
            for _, list in ipairs({ owned, shared }) do
                for _, id in ipairs(list) do
                    out[#out + 1] = infoOf(Registry.get(id))
                end
            end
        end
    end
    return out
end)

exports("setLevel", function(id, level)
    local record, v = recordFor(id)
    level = math.tointeger(tonumber(level))
    if not record or not v or not level or level < 0 or level > (v.kind.levels and #v.kind.levels or 0) then
        return false
    end
    record.level = level
    Registry.touch(record)
    saveSoon()
    Vault.describeAll(id)
    Vault.rebroadcast(id)
    Vault.log("Vault upgrade", ("%s was set to level %d by %s"):format(id, level, GetInvokingResource() or "?"), nil, id, ownerOf(record))
    return true
end)

--@ rights is a sum of 1 put, 2 take, 4 history, 8 manage and 16 craft, nil for the default of the vault
exports("addMember", function(id, identifier, name, rights)
    local record, v = recordFor(id)
    if not record or not v or not v.kind.share or type(identifier) ~= "string" or identifier == record.owner then
        return false
    end
    rights = math.tointeger(rights) or v.kind.share.default
    if rights < 0 or rights > Owned.ALL then
        return false
    end
    Registry.member(record, identifier, type(name) == "string" and name or nil, rights)
    saveSoon()
    Vault.recheck(id)
    Vault.describeAll(id)
    Vault.log("Vault share", ("%s got rights %d in %s from %s"):format(identifier, rights, id, GetInvokingResource() or "?"), nil, id, identifier)
    return true
end)

exports("removeMember", function(id, identifier)
    local record = recordFor(id)
    if not record or not Registry.expel(record, identifier) then
        return false
    end
    saveSoon()
    Vault.recheck(id)
    Vault.log("Vault share", ("%s was taken out of %s by %s"):format(identifier, id, GetInvokingResource() or "?"), nil, id, identifier)
    return true
end)

--@ The vaults of config.vaults.lua with group = true: { [name] = { label, icon, levels } }, levels is how many there are
exports("groupKinds", function()
    local out = {}
    for key, v in pairs(vaults) do
        if v.kind.group then
            out[key] = { label = v.cfg.label, icon = v.cfg.icon, levels = v.kind.levels and #v.kind.levels or 0 }
        end
    end
    return out
end)

---@return table[]|nil list { v, id, data }, nil when one of them can not be read
local function vaultsOfGroup(group)
    if type(group) ~= "string" or group == "" then
        return nil
    end
    local out = {}
    for _, v in pairs(vaults) do
        if v.kind.group then
            local id = Groups.id(v, group)
            local data = store:load(id)
            if not data then
                return nil
            end
            out[#out + 1] = { v = v, id = id, data = data }
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

--@ How full the vaults of a group are, also the ones it never used: { { key, id, empty, used, capacity, slotsUsed, slots }, ... }.
--@ nil when that could not be read
exports("groupVaults", function(group)
    local list = vaultsOfGroup(group)
    for i, entry in ipairs(list or {}) do
        local v = entry.v
        local rules = Vault.roomOf(v, entry.id)
        list[i] = {
            key = v.key,
            id = entry.id,
            empty = RavenStorageRules.isEmpty(entry.data),
            used = round(store:used(entry.data, rules.mode)),
            capacity = rules.capacity,
            slotsUsed = store:slotsUsed(entry.data),
            slots = rules.slots,
        }
    end
    return list
end)

--@ For a group that is gone for good: closes its vaults and deletes them with everything in them and their history.
--@ false when one could not be read, then nothing happened
exports("dropGroup", function(group)
    local list = vaultsOfGroup(group)
    if not list then
        return false
    end
    for _, entry in ipairs(list) do
        closeFor(entry.id)
        local empty = RavenStorageRules.isEmpty(entry.data)
        store:wipe(entry.id)
        store:drop(entry.id)
        History.forget(entry.id)
        if not empty then
            Vault.log("Vault wipe", ("%s of a group that is gone was deleted by %s"):format(entry.id, GetInvokingResource() or "?"), nil, entry.id)
        end
    end
    return true
end)

--@ The newest lines first: { n, at, identifier, name, act (1 put, 2 take, 3 used by a script, 4 given back by one), kind (1 items, 2 accounts, 3 weapon), item, amount }.
--@ before is the n of the last line you have, nil for the first page. The second value is how many lines a full page has
exports("getHistory", function(id, before, identifier)
    before = math.tointeger(before) or 0
    if type(id) ~= "string" then
        return nil
    end
    return History.read(id, math.max(before, 0), identifier), History.PAGE
end)
