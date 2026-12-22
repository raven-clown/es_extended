NameSlots = {}

--@ The page draws every label into a place of its own on one picture. This remembers who has which place and what is in it,
--@ so only a label that changed is sent

NameSlots.COUNT = 32

function NameSlots.new()
    local self = {}
    local places, taken, drawn = {}, {}, {}
    local serial = 0

    --@ nil when all are in use
    ---@return integer? place 0 to 31
    function self.take(serverId)
        if places[serverId] then
            return places[serverId]
        end
        for place = 0, NameSlots.COUNT - 1 do
            if not taken[place] then
                serial = serial + 1
                places[serverId] = place
                taken[place] = { serial = serial }
                return place
            end
        end
        return nil
    end

    function self.free(serverId)
        local place = places[serverId]
        if place then
            places[serverId], taken[place], drawn[serverId] = nil, nil, nil
        end
    end

    --@ What to send for this label, nil when the page already shows it. The page starts over in a place
    --@ when its serial is a new one, so nobody gets the bars of the player before
    ---@param key string changes with everything that shows
    function self.change(serverId, key, label)
        local place = places[serverId]
        if not place or drawn[serverId] == key then
            return nil
        end
        drawn[serverId] = key
        return { place = place, serial = taken[place].serial, label = label }
    end

    --@ The page is new and shows nothing yet
    function self.forget()
        drawn = {}
    end

    return self
end

return NameSlots
