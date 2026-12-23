RadioChannels = {}

--@ Who is on which channel, and what each of them still has to hear about it. Everything that happened since the last
--@ flush goes out together: many players who join at once are one message for everyone who is there already

local function sorted(set)
    local out = {}
    for id in pairs(set) do
        out[#out + 1] = id
    end
    table.sort(out)
    return out
end

function RadioChannels.new()
    --@ people[playerId] = { channel, name, tag, hidden, sees }
    local people = {}
    --@ [channel] = { [playerId] = true } and [channel] = { [playerId] = name and tag as they were sent }
    local members, sent = {}, {}
    --@ The channel whose list a player has on screen
    local shown = {}
    local touched, asked = {}, {}

    local self = {}

    local function out(playerId)
        local person = people[playerId]
        if not person then
            return
        end
        people[playerId] = nil
        touched[person.channel] = true
        members[person.channel][playerId] = nil
        if not next(members[person.channel]) then
            members[person.channel] = nil
        end
    end

    ---@param person table? { channel, name, tag, hidden, sees }, nil when the player is on no channel
    function self.put(playerId, person)
        out(playerId)
        asked[playerId] = true
        if person then
            people[playerId] = person
            members[person.channel] = members[person.channel] or {}
            members[person.channel][playerId] = true
            touched[person.channel] = true
        end
    end

    --@ The player is gone, nobody has to tell them anything
    function self.drop(playerId)
        out(playerId)
        shown[playerId], asked[playerId] = nil, nil
    end

    --@ Their client started again and has nothing on screen
    function self.forget(playerId)
        shown[playerId] = nil
        if people[playerId] then
            touched[people[playerId].channel] = true
        end
    end

    function self.channel(playerId)
        return people[playerId] and people[playerId].channel
    end

    ---@return integer[]
    function self.members(channel)
        return sorted(members[channel] or {})
    end

    ---@return integer[]
    function self.players()
        return sorted(people)
    end

    ---@return table[] messages { kind = "list" | "change" | "off", to = playerId[], channel, add = { id, tag, name, ... }, gone = playerId[] }
    function self.flush()
        local messages = {}
        for _, channel in ipairs(sorted(touched)) do
            local before, now = sent[channel] or {}, {}
            local all, add, gone = {}, {}, {}
            local ids = sorted(members[channel] or {})
            for _, id in ipairs(ids) do
                local person = people[id]
                if not person.hidden then
                    now[id] = person.tag .. ":" .. person.name
                    for _, list in ipairs(before[id] == now[id] and { all } or { all, add }) do
                        list[#list + 1] = id
                        list[#list + 1] = person.tag
                        list[#list + 1] = person.name
                    end
                end
            end
            for _, id in ipairs(sorted(before)) do
                if not now[id] then
                    gone[#gone + 1] = id
                end
            end
            sent[channel] = next(now) and now or nil

            local new, old = {}, {}
            for _, id in ipairs(ids) do
                if people[id].sees then
                    local list = shown[id] == channel and old or new
                    list[#list + 1] = id
                    shown[id] = channel
                end
            end
            if #new > 0 then
                messages[#messages + 1] = { kind = "list", to = new, channel = channel, add = all }
            end
            if #old > 0 and #add + #gone > 0 then
                messages[#messages + 1] = { kind = "change", to = old, channel = channel, add = add, gone = gone }
            end
        end
        local off = {}
        for _, id in ipairs(sorted(asked)) do
            if shown[id] and not (people[id] and people[id].sees) then
                off[#off + 1] = id
                shown[id] = nil
            end
        end
        if #off > 0 then
            messages[#messages + 1] = { kind = "off", to = off }
        end
        touched, asked = {}, {}
        return messages
    end

    return self
end

return RadioChannels
