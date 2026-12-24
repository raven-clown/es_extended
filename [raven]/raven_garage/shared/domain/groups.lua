GroupRules = {}

--@ Vehicles a group uses together: one that is lent stays with its owner, one that is given belongs to the group.
--@ group = { id = "gang:12", name, tag, type }

local Rules = GroupRules

--@ May this group use a garage, pound or store point with groups = ...
---@param wanted table|boolean|nil nil lets everyone in, true every group, a list the groups with one of these ids, tags or types
---@param mine table[]
function Rules.opens(wanted, mine)
    if wanted == nil then
        return true
    end
    for _, group in ipairs(mine or {}) do
        if wanted == true then
            return true
        end
        for _, name in ipairs(type(wanted) == "table" and wanted or {}) do
            if name == group.id or name == group.tag or name == group.type then
                return true
            end
        end
    end
    return false
end

function Rules.isGiven(row)
    return row.group ~= nil and row.owner == row.group
end

--@ Why a vehicle can not go into a group, as a key of config.locale.lua
---@param give boolean It will belong to the group
---@param listed boolean Its model is in the blacklist
---@return string|nil why
function Rules.canPut(row, identifier, give, listed, now)
    if not row or row.owner ~= identifier then
        return "not_owner"
    elseif row.group then
        return "in_group"
    elseif row.renter then
        return "rented_out"
    elseif row.expires and row.expires <= now then
        return "expired_cannot"
    elseif row.expires and give then
        return "expiring_group"
    elseif listed or (row.locks or 0) & (give and 1 or 2) ~= 0 then
        return "group_blocked"
    elseif not row.stored or row.pound then
        return "not_stored"
    end
end

--@ Why a vehicle can not leave its group now. The owner of a lent one gets it back wherever it is
---@param force boolean|nil Also from outside or the pound, for a group that is gone
---@return string|nil why
function Rules.canLeave(row, group, force)
    if not row or row.group ~= group then
        return "not_owner"
    elseif not force and Rules.isGiven(row) and (not row.stored or row.pound) then
        return "not_stored"
    end
end

return Rules
