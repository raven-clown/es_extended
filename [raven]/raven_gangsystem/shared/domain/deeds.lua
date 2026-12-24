GangDeeds = {}

--@ What the history can say. The number is saved and sent, so an entry keeps its place forever and new ones go to the end.
--@ group is the filter of the window

local Deeds = GangDeeds

local LIST <const> = {
    { "created", "gang" },
    { "disbanded", "gang" },
    { "restored", "gang" },
    { "joined", "people" },
    { "added", "people" },
    { "left", "people" },
    { "kicked", "people" },
    { "rank", "ranks" },
    { "leader", "ranks" },
    { "reserve", "ranks" },
    { "main", "ranks" },
    { "rights", "ranks" },
    { "notice", "gang" },
    { "name", "gang" },
    { "tag", "gang" },
    { "look", "gang" },
    { "tier", "gang" },
    { "most", "gang" },
    { "marks", "gang" },
    { "protected", "gang" },
    { "unprotected", "gang" },
    { "wait_cleared", "people" },
}

--@ The switch an entry belongs to
local FEATURE <const> = { notice = "notice", marks = "marks", protected = "protect", unprotected = "protect", reserve = "reserve", main = "reserve", rights = "ranks", wait_cleared = "wait" }

--@ Why somebody is not in a gang any more, saved with their past
Deeds.WHY = { "left", "kicked", "disbanded", "removed" }

local ids, whys = {}, {}
for i, entry in ipairs(LIST) do
    ids[entry[1]] = i
end
for i, why in ipairs(Deeds.WHY) do
    whys[why] = i
end

function Deeds.id(name)
    return ids[name]
end

function Deeds.name(id)
    return LIST[id] and LIST[id][1]
end

function Deeds.why(name)
    return whys[name]
end

Deeds.GROUPS = { "people", "ranks", "gang" }

---@param features table<string, boolean>
---@return integer[]|nil ids of a filter, nil is all of them
function Deeds.of(group, features)
    local out = {}
    for i, entry in ipairs(LIST) do
        if (group == nil or entry[2] == group) and (not FEATURE[entry[1]] or features[FEATURE[entry[1]]]) then
            out[#out + 1] = i
        end
    end
    return out
end

return Deeds
