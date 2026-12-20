VaultRules = {}

--@ map = { [job] = lowest grade }. No map means everyone
function VaultRules.gradeOk(map, job, grade)
    if not map then
        return true
    end
    local min = job and map[job]
    return min ~= nil and grade >= min
end

function VaultRules.personalId(cfg, identifier)
    return ((cfg and cfg.id) or "player") .. ":" .. tostring(identifier)
end

function VaultRules.storageId(cfg, key, identifier)
    if cfg.shared then
        return cfg.id or ("shared:" .. key)
    end
    return VaultRules.personalId(cfg, identifier)
end

function VaultRules.personalIds(vaults, identifier)
    local ids, seen = {}, {}
    for _, cfg in pairs(vaults) do
        local id = VaultRules.personalId(cfg, identifier)
        if not cfg.shared and not seen[id] then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end
    table.sort(ids)
    return ids
end

--@ items = list of item names, one of which must be carried. who.count(name) says how many
function VaultRules.hasAny(items, who)
    if not items then
        return true
    end
    for i = 1, #items do
        if who.count(items[i]) > 0 then
            return true
        end
    end
    return false
end

--@ vault = { cfg, items }, session = { admin, coords }. near is asked only for a session tied to a place
---@return "no_access"|"need_item"|"too_far"|nil
function VaultRules.accessError(who, vault, session, near)
    if session.admin then
        if who.admin() then
            return nil
        end
        return "no_access"
    end
    if not VaultRules.gradeOk(vault.cfg.jobs, who.job, who.grade) then
        return "no_access"
    end
    if not VaultRules.hasAny(vault.items, who) then
        return "need_item"
    end
    if session.coords and not near() then
        return "too_far"
    end
    return nil
end
