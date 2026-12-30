RadioDesk = {}

--@ What the open windows show: the rooms, how many people are on them, and who, for the one a player opened. Nobody without an open
--@ window is told anything. Everything that happened since the last flush goes out together

local function sorted(set)
    local out = {}
    for key in pairs(set) do
        out[#out + 1] = key
    end
    table.sort(out)
    return out
end

function RadioDesk.new()
    --@ [playerId] = { fixed = { [channel] = true }, at = channel or nil }
    local viewers = {}
    --@ [channel] = { flags, label }
    local rooms = {}
    --@ [playerId] = { channel, name, flags, picture, hidden }
    local people = {}
    --@ [channel] = { [playerId] = true } and how many of them are not hidden
    local members, counts = {}, {}
    --@ [channel] = { [playerId] = true } who has it open, { [playerId] = text } as the members were sent, and who talked
    local open, sent, loud = {}, {}, {}
    local newRooms, newCounts, newMembers, newTalk = {}, {}, {}, {}
    --@ Windows that opened, and channels opened in one, since the last flush
    local fresh, looking = {}, {}

    local self = {}

    local function shows(person)
        return person ~= nil and not person.hidden
    end

    local function count(channel, by)
        local now = (counts[channel] or 0) + by
        counts[channel] = now > 0 and now or nil
        newCounts[channel] = true
    end

    ---@param person table|nil { channel, name, flags, picture, hidden }, nil when the player is on no channel
    function self.put(playerId, person)
        local before = people[playerId]
        if before then
            local list = members[before.channel]
            list[playerId] = nil
            if not next(list) then
                members[before.channel] = nil
            end
            newMembers[before.channel] = true
        end
        people[playerId] = person
        if person then
            members[person.channel] = members[person.channel] or {}
            members[person.channel][playerId] = true
            newMembers[person.channel] = true
        end
        local was, is = shows(before) and before.channel, shows(person) and person.channel
        if was ~= is then
            if was then
                count(was, -1)
            end
            if is then
                count(is, 1)
            end
        end
    end

    ---@return table|nil person
    function self.person(playerId)
        return people[playerId]
    end

    ---@param room table|nil { flags, label }, nil when it is gone
    function self.room(channel, room)
        rooms[channel] = room
        newRooms[channel] = true
    end

    local function leave(playerId)
        local viewer = viewers[playerId]
        local channel = viewer and viewer.at
        if channel then
            viewer.at = nil
            open[channel][playerId] = nil
            if not next(open[channel]) then
                open[channel], sent[channel], loud[channel] = nil, nil, nil
            end
        end
        looking[playerId] = nil
    end

    ---@param fixed integer[] The channels of the config this player sees
    function self.open(playerId, fixed)
        leave(playerId)
        local set = {}
        for i = 1, #fixed do
            set[fixed[i]] = true
        end
        viewers[playerId], fresh[playerId] = { fixed = set }, true
    end

    function self.close(playerId)
        leave(playerId)
        viewers[playerId], fresh[playerId] = nil, nil
    end

    function self.watches(playerId)
        return viewers[playerId] ~= nil
    end

    --@ Opens the people of one channel, nil closes them. Whether the player may see them is asked before
    function self.look(playerId, channel)
        leave(playerId)
        local viewer = viewers[playerId]
        if viewer and channel then
            viewer.at = channel
            open[channel] = open[channel] or {}
            open[channel][playerId] = true
            looking[playerId] = true
        end
    end

    ---@return integer|nil
    function self.at(playerId)
        return viewers[playerId] and viewers[playerId].at
    end

    ---@return integer[] channels somebody has open
    function self.opened()
        return sorted(open)
    end

    ---@return integer[]
    function self.lookers(channel)
        return sorted(open[channel] or {})
    end

    ---@param ids integer[] who talks on a channel somebody has open
    function self.talk(channel, ids)
        if not open[channel] then
            return
        end
        local list = {}
        for i = 1, #ids do
            local person = people[ids[i]]
            if shows(person) and person.channel == channel then
                list[#list + 1] = ids[i]
            end
        end
        table.sort(list)
        local text = table.concat(list, ",")
        if (loud[channel] and loud[channel].text or "") ~= text then
            loud[channel] = { text = text, ids = list }
            newTalk[channel] = true
        end
    end

    local function add(list, ...)
        for i = 1, select("#", ...) do
            list[#list + 1] = (select(i, ...))
        end
    end

    local function people4(list, playerId)
        local person = people[playerId]
        add(list, playerId, person.name, person.flags, person.picture)
    end

    local function flushRooms(messages)
        local old = {}
        for playerId in pairs(viewers) do
            if not fresh[playerId] then
                old[#old + 1] = playerId
            end
        end
        table.sort(old)

        if #old > 0 then
            local changed, numbers, gone = {}, {}, {}
            for _, channel in ipairs(sorted(newRooms)) do
                local room = rooms[channel]
                if room then
                    add(changed, channel, counts[channel] or 0, room.flags, room.label)
                else
                    gone[#gone + 1] = channel
                end
            end
            local fixed = {}
            for _, channel in ipairs(sorted(newCounts)) do
                if rooms[channel] then
                    if not newRooms[channel] then
                        add(numbers, channel, counts[channel] or 0)
                    end
                else
                    fixed[#fixed + 1] = channel
                end
            end
            if #changed + #numbers + #gone > 0 then
                messages[#messages + 1] = { kind = "some", to = old, rooms = changed, counts = numbers, gone = gone }
            end
            for i = 1, #fixed do
                local to = {}
                for j = 1, #old do
                    if viewers[old[j]].fixed[fixed[i]] then
                        to[#to + 1] = old[j]
                    end
                end
                if #to > 0 then
                    messages[#messages + 1] = { kind = "some", to = to, rooms = {}, counts = { fixed[i], counts[fixed[i]] or 0 }, gone = {} }
                end
            end
        end

        if next(fresh) then
            local all = {}
            for _, channel in ipairs(sorted(rooms)) do
                add(all, channel, counts[channel] or 0, rooms[channel].flags, rooms[channel].label)
            end
            --@ Players with the same channels of the config get the same message
            local groups, order = {}, {}
            for _, playerId in ipairs(sorted(fresh)) do
                local numbers = {}
                for _, channel in ipairs(sorted(viewers[playerId].fixed)) do
                    add(numbers, channel, counts[channel] or 0)
                end
                local key = table.concat(numbers, ",")
                if not groups[key] then
                    groups[key] = { kind = "all", to = {}, rooms = all, counts = numbers }
                    order[#order + 1] = key
                end
                table.insert(groups[key].to, playerId)
            end
            for i = 1, #order do
                messages[#messages + 1] = groups[order[i]]
            end
        end
    end

    local function flushMembers(messages)
        for _, channel in ipairs(sorted(open)) do
            local new, old = {}, {}
            for _, playerId in ipairs(sorted(open[channel])) do
                local list = looking[playerId] and new or old
                list[#list + 1] = playerId
            end
            if newMembers[channel] or #new > 0 then
                local before, now = sent[channel] or {}, {}
                local all, changed, gone = {}, {}, {}
                for _, playerId in ipairs(sorted(members[channel] or {})) do
                    local person = people[playerId]
                    if shows(person) then
                        now[playerId] = ("%s:%s:%s"):format(person.flags, person.picture, person.name)
                        people4(all, playerId)
                        if before[playerId] ~= now[playerId] then
                            people4(changed, playerId)
                        end
                    end
                end
                for _, playerId in ipairs(sorted(before)) do
                    if not now[playerId] then
                        gone[#gone + 1] = playerId
                    end
                end
                sent[channel] = now
                if #new > 0 then
                    messages[#messages + 1] = { kind = "people", to = new, channel = channel, people = all, talking = loud[channel] and loud[channel].ids or {} }
                end
                if #old > 0 and #changed + #gone > 0 then
                    messages[#messages + 1] = { kind = "person", to = old, channel = channel, people = changed, gone = gone }
                end
            end
            if newTalk[channel] and #old > 0 then
                messages[#messages + 1] = { kind = "talk", to = old, channel = channel, ids = loud[channel].ids }
            end
        end
    end

    ---@return table[] messages
    ---  { kind = "all", to, rooms = { channel, count, flags, label, ... }, counts = { channel, count, ... } }
    ---  { kind = "some", to, rooms, counts, gone = { channel, ... } }
    ---  { kind = "people", to, channel, people = { id, name, flags, picture, ... }, talking = { id, ... } }
    ---  { kind = "person", to, channel, people, gone = { id, ... } }
    ---  { kind = "talk", to, channel, ids }
    function self.flush()
        local messages = {}
        if next(viewers) then
            if next(fresh) or next(newRooms) or next(newCounts) then
                flushRooms(messages)
            end
            flushMembers(messages)
        end
        newRooms, newCounts, newMembers, newTalk, fresh, looking = {}, {}, {}, {}, {}, {}
        return messages
    end

    return self
end

return RadioDesk
