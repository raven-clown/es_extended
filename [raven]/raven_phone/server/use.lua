PhoneUse = {}

--@ Whether a player can use a phone now

local Use = PhoneUse

local notice = RavenNotice.new(Config.Locale)
local items = {}
for i, model in ipairs(Config.Models) do
    items[i] = model.item
end

--@ The place of the phone in Config.Models the player carries, or nil
function Use.carries(playerId, wanted)
    if not Config.NeedItem then
        return wanted and Config.Models[wanted] and wanted or 1
    end
    local counts = Config.FrameworkCounts(playerId, items)
    if wanted and Config.Models[wanted] and (counts[items[wanted]] or 0) > 0 then
        return wanted
    end
    for i = 1, #items do
        if (counts[items[i]] or 0) > 0 then
            return i
        end
    end
end

--@ Why the player can not use a phone now, or nil
---@return string|nil why, integer|nil model
function Use.barred(playerId, wanted)
    local model = Use.carries(playerId, wanted)
    if not model then
        return "no_phone"
    end
    if not Config.WhileDead and RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    return nil, model
end

--@ A reason travels as the number of its text. One of a hook can be a text of its own
function Use.code(why)
    return why and (notice.id(why) or why) or nil
end

return Use
