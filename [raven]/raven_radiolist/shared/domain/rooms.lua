RadioRooms = {}

--@ The rooms players make. Only the server has this file, a password never goes anywhere from here.
--@ Who is in a room comes from the voice resource, this only keeps the rules and who the owner is

---@param options table { most, perPlayer, empty = seconds or false, owner = "next" | "delete" | "keep" }
---@param clock fun(): integer ms
function RadioRooms.new(options, clock)
    --@ [channel] = { channel, password, job, owner, members = { [playerId] = place }, count, places, keys = { [playerId] = true }, emptyAt }
    local rooms = {}
    local many = 0
    --@ [channel] = true for every room that is new, looks different or is gone since the last call of news
    local news = {}
    --@ [channel] = { password, keys } of the rooms scripts had before a restart. Whoever knew the password knows it still when the script
    --@ makes the room again
    local known = {}

    local self = {}

    local function touch(channel)
        news[channel] = true
    end

    function self.at(channel)
        return rooms[channel]
    end

    function self.many()
        return many
    end

    function self.each()
        return next, rooms
    end

    ---@return string|nil why
    function self.full(playerId)
        if many >= options.most then
            return "room_most"
        end
        if playerId and options.perPlayer > 0 and #self.of(playerId) >= options.perPlayer then
            return "room_yours"
        end
    end

    ---@param owner integer|nil nil for a room of a script
    ---@param script string|nil the resource that makes it
    ---@return table|nil room
    function self.add(channel, owner, password, job, script)
        if rooms[channel] then
            return nil
        end
        local room = { channel = channel, password = password, job = job, owner = owner, script = script, members = {}, count = 0, places = 0, keys = {}, emptyAt = clock() }
        if script and known[channel] and known[channel].password == password then
            room.keys = known[channel].keys
        end
        known[channel] = nil
        if owner then
            room.keys[owner] = true
        end
        rooms[channel], many = room, many + 1
        touch(channel)
        return room
    end

    function self.remove(channel)
        local room = rooms[channel]
        if room then
            rooms[channel], many = nil, many - 1
            touch(channel)
        end
        return room
    end

    --@ Another frequency. Everybody inside stays a member and still knows the password
    ---@return boolean
    function self.move(from, to)
        local room = rooms[from]
        if not room or rooms[to] then
            return false
        end
        rooms[from], rooms[to] = nil, room
        room.channel = to
        touch(from)
        touch(to)
        return true
    end

    --@ Who is inside stays, everybody else has to know the new one. nil takes it away
    ---@param people integer[]|nil who is on the channel and was not looked at yet
    function self.setPassword(channel, password, people)
        local room = rooms[channel]
        room.password, room.keys = password, {}
        for playerId in pairs(room.members) do
            room.keys[playerId] = true
        end
        for _, playerId in ipairs(people or {}) do
            room.keys[playerId] = true
        end
        if room.owner then
            room.keys[room.owner] = true
        end
        touch(channel)
    end

    function self.setJob(channel, job)
        rooms[channel].job = job
        touch(channel)
    end

    ---@param person table { job }
    ---@return string|nil why
    function self.refuses(channel, playerId, person)
        local room = rooms[channel]
        if room.job and person.job ~= room.job then
            return "room_job"
        end
        if room.password and room.owner ~= playerId and not room.keys[playerId] then
            return "room_password"
        end
    end

    --@ An owner who lost the job of the room has no say in it any more
    ---@param person table { job }
    ---@return boolean
    function self.owns(channel, playerId, person)
        local room = rooms[channel]
        return room ~= nil and room.owner == playerId and (not room.job or room.job == person.job)
    end

    ---@return integer[] channels
    function self.of(playerId)
        local out = {}
        for channel, room in pairs(rooms) do
            if room.owner == playerId then
                out[#out + 1] = channel
            end
        end
        table.sort(out)
        return out
    end

    ---@return boolean right
    function self.unlock(channel, playerId, password)
        local room = rooms[channel]
        if room.password == nil or room.password == password then
            room.keys[playerId] = true
            return true
        end
        return false
    end

    ---@return string|nil after "owner" when the room is theirs from now on
    function self.came(channel, playerId)
        local room = rooms[channel]
        if not room or room.members[playerId] then
            return
        end
        --@ After a restart of the resource everybody has the place they had
        local place = room.was and room.was[playerId]
        if not place then
            room.places = room.places + 1
            place = room.places
        end
        room.members[playerId], room.count, room.emptyAt = place, room.count + 1, nil
        if room.owner == playerId then
            room.away = nil
        end
        --@ Whose owner left the server while nobody was inside
        if not room.owner and not room.script then
            room.owner = playerId
            return "owner"
        end
    end

    local function longest(room)
        local best
        for playerId, place in pairs(room.members) do
            if not best or place < room.members[best] then
                best = playerId
            end
        end
        return best
    end

    --@ after says what has to happen now: "delete", or "owner" when somebody else has it
    ---@param still boolean|nil true: the voice resource is away, nobody left by themself
    ---@return string|nil after
    function self.left(channel, playerId, still)
        local room = rooms[channel]
        if not room or not room.members[playerId] then
            return nil
        end
        room.members[playerId], room.count = nil, room.count - 1
        if room.was then
            room.was[playerId] = nil
        end
        if room.count == 0 then
            room.emptyAt = clock()
        end
        if room.script or room.owner ~= playerId or options.owner == "keep" then
            return nil
        end
        if still then
            room.away = true
            return nil
        end
        return self.leave(room)
    end

    --@ The owner went somewhere else
    ---@return string|nil after
    function self.leave(room)
        room.away = nil
        if options.owner == "delete" then
            return "delete"
        end
        local heir = longest(room)
        if heir then
            room.owner = heir
            return "owner"
        end
    end

    --@ The voice resource is back for long enough: owners who did not come back into their room left it after all
    ---@return table<integer, string> after for each channel, as left gives it
    function self.settle()
        local out = {}
        for channel, room in pairs(rooms) do
            if room.away then
                out[channel] = self.leave(room)
            end
        end
        return out
    end

    local function giveUp(playerId, lost)
        local deleted, handed = {}, {}
        for channel, room in pairs(rooms) do
            if room.owner == playerId and lost(room) then
                room.away = nil
                if room.script then
                    room.owner = nil
                else
                    room.owner = longest(room)
                    --@ Without options.empty nothing else would ever end a room nobody owns
                    if options.owner == "delete" or not room.owner and not options.empty then
                        deleted[#deleted + 1] = channel
                    elseif room.owner then
                        handed[#handed + 1] = channel
                    end
                end
            end
        end
        return deleted, handed
    end

    --@ The rooms of a job the player does not have any more, they have no say in them
    ---@param person table { job }
    ---@return integer[] deleted, integer[] handed as forget gives them
    function self.release(playerId, person)
        return giveUp(playerId, function(room)
            return room.job ~= nil and room.job ~= person.job
        end)
    end

    --@ The player or their character is gone for good. Call left first
    ---@return integer[] deleted Channels whose room ends with its owner
    ---@return integer[] handed Channels somebody else owns now
    function self.forget(playerId)
        for _, room in pairs(rooms) do
            room.keys[playerId] = nil
        end
        return giveUp(playerId, function()
            return true
        end)
    end

    --@ Rooms nobody was in for long enough
    ---@return integer[]
    function self.old()
        local out = {}
        if options.empty then
            local before = clock() - options.empty * 1000
            for channel, room in pairs(rooms) do
                if room.count == 0 and not room.script and room.emptyAt <= before then
                    out[#out + 1] = channel
                end
            end
        end
        return out
    end

    --@ What changed since the last call
    ---@return integer[] there, integer[] gone
    function self.news()
        local there, gone = {}, {}
        for channel in pairs(news) do
            local list = rooms[channel] and there or gone
            list[#list + 1] = channel
        end
        news = {}
        table.sort(there)
        table.sort(gone)
        return there, gone
    end

    --@ Everything that has to be there again after a restart of the resource, plain values only. Of a room of a script only who knew
    --@ the password, the script makes it again
    function self.pack()
        local out = {}
        for channel, room in pairs(rooms) do
            local keys, inside = {}, {}
            for playerId in pairs(room.keys) do
                keys[#keys + 1] = playerId
            end
            if room.script and room.password then
                out[#out + 1] = { channel = channel, password = room.password, keys = keys, script = true }
            elseif not room.script then
                for playerId in pairs(room.members) do
                    inside[#inside + 1] = playerId
                end
                table.sort(inside, function(a, b)
                    return room.members[a] < room.members[b]
                end)
                out[#out + 1] = { channel = channel, password = room.password, job = room.job, owner = room.owner, keys = keys, inside = inside }
            end
        end
        return out
    end

    ---@param here fun(playerId: integer): boolean
    local function people(list, here)
        local out = {}
        for _, playerId in ipairs(type(list) == "table" and list or {}) do
            playerId = math.tointeger(tonumber(playerId))
            if playerId and here(playerId) then
                out[#out + 1] = playerId
            end
        end
        return out
    end

    ---@param rows any
    ---@param here fun(playerId: integer): boolean
    ---@param fits fun(channel: integer): boolean
    function self.unpack(rows, here, fits)
        for _, row in ipairs(type(rows) == "table" and rows or {}) do
            local channel = type(row) == "table" and math.tointeger(tonumber(row.channel))
            if channel and row.script and type(row.password) == "string" then
                local keys = {}
                for _, playerId in ipairs(people(row.keys, here)) do
                    keys[playerId] = true
                end
                known[channel] = { password = row.password, keys = keys }
            elseif channel and not row.script and fits(channel) and many < options.most then
                local owner = people({ row.owner }, here)[1]
                local room = self.add(channel, owner, type(row.password) == "string" and row.password or nil, type(row.job) == "string" and row.job or nil)
                if room then
                    for _, playerId in ipairs(people(row.keys, here)) do
                        room.keys[playerId] = true
                    end
                    room.was = {}
                    for _, playerId in ipairs(people(row.inside, here)) do
                        room.places = room.places + 1
                        room.was[playerId] = room.places
                    end
                end
            end
        end
    end

    return self
end

return RadioRooms
