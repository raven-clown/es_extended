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
    { "story_new", "stories" },
    { "story_edit", "stories" },
    { "story_start", "stories" },
    { "story_pause", "stories" },
    { "story_resume", "stories" },
    { "story_end", "stories" },
    { "story_cancel", "stories" },
    { "score", "stories" },
    { "car_lent", "cars" },
    { "car_given", "cars" },
    { "car_back", "cars" },
    { "car_gone", "cars" },
    { "car_lock", "cars" },
    { "car_unlock", "cars" },
    { "car_rules", "cars" },
    { "ticket_trade", "goods" },
    { "ticket_in", "goods" },
    { "ticket_out", "goods" },
    { "bought", "goods" },
    { "welfare_open", "goods" },
    { "welfare_take", "goods" },
    { "points", "points" },
    { "points_reset", "points" },
    { "reward", "points" },
    { "reward_take", "points" },
    { "month_won", "points" },
    { "ticket_back", "goods" },
    { "logo_ask", "gang" },
    { "logo_yes", "gang" },
    { "logo_no", "gang" },
    --@ before is which field, after the new name or tag
    { "field_ask", "gang" },
    { "field_yes", "gang" },
    { "field_no", "gang" },
}

--@ The switch an entry belongs to
local FEATURE <const> = { notice = "notice", marks = "marks", protected = "protect", unprotected = "protect", car_lock = "carLock", car_unlock = "carLock", car_rules = "carRules", reserve = "reserve", main = "reserve", rights = "ranks", wait_cleared = "wait",
    ticket_trade = "tickets", ticket_in = "tickets", ticket_out = "tickets", bought = "shop", welfare_open = "welfare", welfare_take = "welfare",
    reward = "prizes", reward_take = "prizes", ticket_back = "tickets",
    logo_ask = "logo", logo_yes = "logo", logo_no = "logo" }
local GROUP_FEATURE <const> = { stories = "story", cars = "cars", points = "ranking" }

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

Deeds.GROUPS = { "people", "ranks", "gang", "stories", "points", "cars", "goods" }

---@return string[] groups with something to show
function Deeds.groups(features)
    local out = {}
    for _, group in ipairs(Deeds.GROUPS) do
        if #Deeds.of(group, features) > 0 then
            out[#out + 1] = group
        end
    end
    return out
end

---@param group string|nil A filter of the window or the name of a switch, nil is all of them
---@param features table<string, boolean>
---@return integer[] ids
function Deeds.of(group, features)
    local out = {}
    for i, entry in ipairs(LIST) do
        local feature = FEATURE[entry[1]] or GROUP_FEATURE[entry[2]]
        if (group == nil or entry[2] == group or feature == group) and (not feature or features[feature]) then
            out[#out + 1] = i
        end
    end
    return out
end

return Deeds
