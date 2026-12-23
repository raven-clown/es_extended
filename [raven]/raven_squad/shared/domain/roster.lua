SquadRoster = {}

--@ Who is on which squad and who looks at which. The config and several scripts can put the same player on a squad,
--@ who stays on it until the last of them takes them off

function SquadRoster.new()
    local self = {}
    --@ [squad][playerId] = { [owner] = true }
    local lists = { member = {}, viewer = {} }

    ---@param list "member"|"viewer"
    ---@return boolean changed the player came or left
    function self.set(list, squad, playerId, owner, on)
        local players = lists[list][squad]
        local owners = players and players[playerId]
        if on then
            if not players then
                players = {}
                lists[list][squad] = players
            end
            if owners then
                owners[owner] = true
                return false
            end
            players[playerId] = { [owner] = true }
            return true
        end
        if not owners or not owners[owner] then
            return false
        end
        owners[owner] = nil
        if next(owners) then
            return false
        end
        players[playerId] = nil
        if not next(players) then
            lists[list][squad] = nil
        end
        return true
    end

    function self.has(list, squad, playerId)
        return lists[list][squad] ~= nil and lists[list][squad][playerId] ~= nil
    end

    ---@return integer[]
    function self.players(list, squad)
        local out = {}
        for playerId in pairs(lists[list][squad] or {}) do
            out[#out + 1] = playerId
        end
        table.sort(out)
        return out
    end

    ---@return table set of squad names
    function self.squads(list, playerId)
        local out = {}
        for squad, players in pairs(lists[list]) do
            if players[playerId] then
                out[squad] = true
            end
        end
        return out
    end

    --@ Everything one script did, { { list, squad, playerId } }
    function self.of(owner)
        local out = {}
        for list, squads in pairs(lists) do
            for squad, players in pairs(squads) do
                for playerId, owners in pairs(players) do
                    if owners[owner] then
                        out[#out + 1] = { list = list, squad = squad, playerId = playerId }
                    end
                end
            end
        end
        return out
    end

    function self.drop(playerId)
        for _, squads in pairs(lists) do
            for squad, players in pairs(squads) do
                players[playerId] = nil
                if not next(players) then
                    squads[squad] = nil
                end
            end
        end
    end

    function self.forget(squad)
        for _, squads in pairs(lists) do
            squads[squad] = nil
        end
    end

    return self
end

return SquadRoster
