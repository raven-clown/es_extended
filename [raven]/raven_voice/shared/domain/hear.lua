VoiceHear = {}

--@ How one other player is heard. The strongest reason wins: turned off by this player, talks on the radio, is in the same call,
--@ and with none of them the voice comes from where they stand

VoiceHear.USUAL = -1.0

---@param who table { off, talking, radio, call } talking on the radio, radio says whether this player hears it
---@param loud table { radio, call } 0.0 to 1.0
---@return number volume -1.0 is the usual one, string? effect
function VoiceHear.decide(who, loud)
    if who.off then
        return 0.0, nil
    end
    if who.talking and who.radio then
        return loud.radio, "radio"
    end
    if who.call then
        return loud.call, "call"
    end
    return VoiceHear.USUAL, nil
end

--@ Keeps what was told to the voice of each player and tells only what changed
---@param apply table { volume = fn(id, volume), effect = fn(id, effect), later = fn(fn) }
---@return table
function VoiceHear.new(apply)
    local volumes, effects, turn = {}, {}, {}
    local self = {}

    function self.set(id, volume, effect)
        if (volumes[id] or VoiceHear.USUAL) ~= volume then
            volumes[id] = volume ~= VoiceHear.USUAL and volume or nil
            apply.volume(id, volume)
        end
        if effects[id] == effect then
            --@ Talks again before the sound of the radio was taken off
            turn[id] = nil
            return
        end
        if effect then
            turn[id] = nil
            effects[id] = effect
            return apply.effect(id, effect)
        end
        if turn[id] then
            return
        end
        local mine = {}
        turn[id] = mine
        apply.later(function()
            if turn[id] == mine then
                turn[id], effects[id] = nil, nil
                apply.effect(id, nil)
            end
        end)
    end

    function self.effect(id)
        return effects[id]
    end

    --@ The voice server is a new one and knows nothing
    function self.again()
        for id, volume in pairs(volumes) do
            apply.volume(id, volume)
        end
        for id, effect in pairs(effects) do
            apply.effect(id, effect)
        end
    end

    --@ Everybody sounds as usual again
    function self.clear()
        for id in pairs(volumes) do
            apply.volume(id, VoiceHear.USUAL)
        end
        for id in pairs(effects) do
            apply.effect(id, nil)
        end
        volumes, effects, turn = {}, {}, {}
    end

    function self.forget(id)
        local had = effects[id] ~= nil
        volumes[id], effects[id], turn[id] = nil, nil, nil
        return had
    end

    return self
end

return VoiceHear
