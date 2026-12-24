GangRules = {}

--@ Who may do what. Every answer is nil when it is fine, or the key of a text that says why not

local Rules, Kinds = GangRules, GangKinds

local DAY <const> = 86400

--@ Reserves come after the lowest rank
function Rules.place(kind, member)
    return member.reserve and #kind.ranks + 1 or member.rank
end

--@ What the leader changed for a rank. With the switch off it is kept, and only the config counts
---@param name string Of the rank, or "reserve"
---@return table|nil { label, rights }
function Rules.own(kinds, gang, name)
    local kind = kinds.of[gang.type]
    return gang.ranks and Kinds.on(kinds, "ranks", kind, Kinds.tier(kind, gang.tier)) and gang.ranks[name] or nil
end

---@return table<string, boolean> rights what this rank can do in this gang, before switches
function Rules.rightsOf(kinds, gang, rank, reserve)
    local kind = kinds.of[gang.type]
    if rank == 1 and not reserve then
        return kind.ranks[1].rights
    end
    local own = Rules.own(kinds, gang, reserve and "reserve" or kind.ranks[rank].name)
    return own and own.rights or reserve and kind.reserve or kind.ranks[rank].rights
end

---@param kinds table From GangKinds.build
---@param running fun(resource: string): boolean
function Rules.can(kinds, gang, member, right, running)
    local kind = kinds.of[gang.type]
    return Rules.rightsOf(kinds, gang, member.rank, member.reserve)[right] == true
        and Kinds.has(kinds, right, kind, Kinds.tier(kind, gang.tier), running)
end

--@ The rights as one number, a bit for each entry of Config.Rights
function Rules.mask(kinds, gang, member, running)
    local mask = 0
    for i = 1, #kinds.rights do
        if Rules.can(kinds, gang, member, kinds.rights[i].name, running) then
            mask = mask | 1 << i - 1
        end
    end
    return mask
end

--@ How many fit into the gang: members, and reserves
function Rules.room(kinds, gang)
    local kind = kinds.of[gang.type]
    local tier = Kinds.tier(kind, gang.tier)
    return gang.most or tier.members, Kinds.on(kinds, "reserve", kind, tier) and tier.reserve or 0
end

---@return string|nil why, boolean|nil reserve
function Rules.full(kinds, gang)
    local members, spare = Rules.room(kinds, gang)
    if gang.main < members then
        return nil, false
    end
    if gang.spare < spare then
        return nil, true
    end
    return "full"
end

---@param mine table[] The gangs somebody is in already
---@param wait table|nil { till }
---@return string|nil why
function Rules.join(gang, mine, wait, perType, now, skipWait)
    for i = 1, #mine do
        if mine[i].gang == gang.id then
            return "already_here"
        end
        if not perType or mine[i].type == gang.type then
            return "in_other"
        end
    end
    if wait and wait.till > now and not skipWait then
        return "must_wait"
    end
end

--@ Whether one member may manage another: only downwards, and never themselves
function Rules.above(kind, actor, target)
    return actor ~= target and Rules.place(kind, actor) < Rules.place(kind, target)
end

---@param to integer The new rank
---@param actor table|nil nil is the council or a script
function Rules.rank(kind, actor, target, to)
    if math.type(to) ~= "integer" or to < 2 or to > #kind.ranks then
        return "bad_rank"
    end
    if target.rank == 1 then
        return "is_leader"
    end
    if target.reserve then
        return "is_reserve"
    end
    if target.rank == to then
        return "same"
    end
    if actor and (not Rules.above(kind, actor, target) or to <= actor.rank) then
        return "too_high"
    end
end

--@ The leader leaves the gang to somebody first, or disbands it
function Rules.leave(member)
    if member.rank == 1 then
        return "leader_stays"
    end
end

--@ Reads what the leader set for the ranks. Rights the leader does not have are left out, and one that is not in the window now
--@ keeps what it was
---@param given table { [name of the rank or "reserve"] = { label, rights = { name, ... } } }
---@param shown fun(right: string): boolean
---@return table|nil ranks nil when everything is as in the config
function Rules.readRanks(kinds, gang, given, clean, shown)
    if type(given) ~= "table" then
        return gang.ranks
    end
    local kind = kinds.of[gang.type]
    local out, top = {}, kind.ranks[1].rights
    local function read(name, base, now, label)
        local entry = type(given[name]) == "table" and given[name] or {}
        local wanted, rights, differs = {}, {}, false
        for _, right in ipairs(type(entry.rights) == "table" and entry.rights or {}) do
            wanted[right] = true
        end
        for i = 1, #kinds.rights do
            local right = kinds.rights[i].name
            local on = now[right]
            if type(entry.rights) == "table" and shown(right) then
                on = wanted[right] and top[right]
            end
            rights[right] = on and true or nil
            differs = differs or (on and true or false) ~= (base[right] or false)
        end
        local before = gang.ranks and gang.ranks[name] and gang.ranks[name].label
        local text = label and (clean(entry.label) or before) or nil
        if text == label then
            text = nil
        end
        if differs or text then
            out[name] = { label = text, rights = rights }
        end
    end
    for i, rank in ipairs(kind.ranks) do
        local now = Rules.rightsOf(kinds, gang, i, false)
        read(rank.name, rank.rights, now, rank.label)
        if i == 1 and out[rank.name] then
            out[rank.name].rights = rank.rights
            out[rank.name] = out[rank.name].label and out[rank.name] or nil
        end
    end
    read("reserve", kind.reserve, Rules.rightsOf(kinds, gang, 1, true))
    return next(out) and out or nil
end

---@return integer|nil till
function Rules.waitTill(days, now)
    days = tonumber(days) or 0
    return days > 0 and now + math.floor(days * DAY) or nil
end

--@ Why the leader can not change name and badge yet
function Rules.edit(gang, hours, now)
    if hours > 0 and gang.edited and gang.edited + hours * 3600 > now then
        return "edited_lately"
    end
end

return Rules
