SquadBoard = {}

--@ What the client knows about the squads it sees. A player on two of them has one blip, the one of the higher priority

function SquadBoard.new()
    local self = {}
    --@ [number] = { squad, names, members = { [playerId] = record } }
    local seen = {}

    local function ids(members)
        local out = {}
        for id in pairs(members) do
            out[#out + 1] = id
        end
        return out
    end

    --@ The server begins to show a squad
    ---@return integer[] players whose blip may have changed
    function self.show(number, squad)
        local before = seen[number]
        seen[number] = { squad = squad, names = {}, members = {} }
        return before and ids(before.members) or {}
    end

    function self.hide(number)
        local before = seen[number]
        seen[number] = nil
        return before and ids(before.members) or {}
    end

    ---@param whole boolean everyone who is not in records is gone
    ---@param names table? { id, name, id, name }
    function self.move(number, records, whole, names)
        local entry = seen[number]
        if not entry then
            return {}
        end
        local changed = {}
        if whole then
            for id in pairs(entry.members) do
                changed[id] = true
            end
            entry.members, entry.names = {}, {}
        end
        for i = 1, #(names or {}), 2 do
            changed[names[i]] = true
            entry.names[names[i]] = names[i + 1]
        end
        for i = 1, #records do
            local record = records[i]
            changed[record.id] = true
            entry.members[record.id] = not record.gone and record or nil
            if record.gone then
                entry.names[record.id] = nil
            end
        end
        return ids(changed)
    end

    ---@return table? squad, table? record, string? name
    function self.best(playerId)
        local best, at
        for number, entry in pairs(seen) do
            if entry.members[playerId] then
                local better = not best or entry.squad.priority > best.squad.priority
                    or entry.squad.priority == best.squad.priority and number < at
                if better then
                    best, at = entry, number
                end
            end
        end
        if not best then
            return nil
        end
        return best.squad, best.members[playerId], best.names[playerId]
    end

    ---@return integer[]
    function self.players()
        local out = {}
        for _, entry in pairs(seen) do
            for id in pairs(entry.members) do
                out[id] = true
            end
        end
        out = ids(out)
        table.sort(out)
        return out
    end

    return self
end

return SquadBoard
