VoiceRooms = {}

--@ Who is on which channel, for the radio and for calls. Who comes and goes is collected, so a group that joins together costs
--@ one message for each member and not one for each pair

---@param send table { list = fn(id, channel, ids, loud), change = fn(ids, came, gone), off = fn(id), talk = fn(ids, who, on) }
---@return table
function VoiceRooms.new(send)
    local rooms, at, ready = {}, {}, {}
    --@ { [channel] = { came = set, gone = set } }
    local changed = {}

    local self = {}

    local function mark(channel, what, id)
        local entry = changed[channel]
        if not entry then
            entry = { came = {}, gone = {} }
            changed[channel] = entry
        end
        entry[what][id] = true
        return entry
    end

    local function sendList(id, channel)
        local ids, loud = {}, {}
        for member, on in pairs(rooms[channel]) do
            ids[#ids + 1] = member
            if on then
                loud[#loud + 1] = member
            end
        end
        send.list(id, channel, ids, loud)
    end

    local function take(id, channel)
        local room = rooms[channel]
        room[id] = nil
        local entry = mark(channel, "gone", id)
        entry.came[id] = nil
        if next(room) == nil then
            rooms[channel], changed[channel] = nil, nil
        end
    end

    ---@return boolean changed, number before
    function self.put(id, channel)
        local before = at[id] or 0
        if channel == before then
            return false, before
        end
        if before ~= 0 then
            take(id, before)
        end
        if channel == 0 then
            at[id] = nil
            if ready[id] then
                send.off(id)
            end
            return true, before
        end
        at[id] = channel
        rooms[channel] = rooms[channel] or {}
        rooms[channel][id] = false
        mark(channel, "came", id)
        return true, before
    end

    local function flushOne(channel, entry)
        changed[channel] = nil
        local room = rooms[channel]
        if not room then
            return
        end
        local came, gone, others = {}, {}, {}
        for id in pairs(entry.gone) do
            gone[#gone + 1] = id
        end
        for id in pairs(entry.came) do
            came[#came + 1] = id
        end
        for id in pairs(room) do
            if ready[id] then
                if entry.came[id] then
                    sendList(id, channel)
                else
                    others[#others + 1] = id
                end
            end
        end
        if #others > 0 then
            send.change(others, came, gone)
        end
    end

    function self.flush()
        while true do
            local channel, entry = next(changed)
            if not channel then
                return
            end
            flushOne(channel, entry)
        end
    end

    function self.waiting()
        return next(changed) ~= nil
    end

    ---@return boolean changed
    function self.talk(id, on)
        local channel = at[id]
        if not channel or rooms[channel][id] == on then
            return false
        end
        --@ Everybody has to know the voice before it talks
        if changed[channel] then
            flushOne(channel, changed[channel])
        end
        rooms[channel][id] = on
        local others = {}
        for member in pairs(rooms[channel]) do
            if member ~= id and ready[member] then
                others[#others + 1] = member
            end
        end
        if #others > 0 then
            send.talk(others, id, on)
        end
        return true
    end

    --@ The game of this player listens. Before that nothing is sent to it, it gets the list now. Only the first time counts
    function self.ready(id)
        if ready[id] then
            return
        end
        ready[id] = true
        local channel = at[id]
        if channel and not (changed[channel] and changed[channel].came[id]) then
            sendList(id, channel)
        end
    end

    --@ The player left the server
    ---@return number before
    function self.leave(id)
        ready[id] = nil
        local _, before = self.put(id, 0)
        return before
    end

    function self.at(id)
        return at[id] or 0
    end

    function self.talking(id)
        local channel = at[id]
        return channel ~= nil and rooms[channel][id]
    end

    ---@return table { [id] = talking }
    function self.members(channel)
        return rooms[channel] or {}
    end

    ---@return table { [id] = channel }
    function self.everyone()
        return at
    end

    return self
end

return VoiceRooms
