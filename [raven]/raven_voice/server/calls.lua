VoiceCalls = VoiceChannels.new({
    number = 2,
    feature = "calls",
    state = "callChannel",
    told = "raven_voice:call",
    will = "WillJoinCall",
    done = "JoinedCall",
})

RegisterNetEvent("pma-voice:setPlayerCall", function(channel)
    VoiceCalls.ask(source, channel)
end)

Voice.export("setPlayerCall", VoiceCalls.set)

---@return number 0 for none
exports("getCallChannel", function(playerId)
    return VoiceCalls.at(tonumber(playerId))
end)

--@ { [playerId] = true } of everybody in the call
exports("getPlayersInCall", function(channel)
    local out = {}
    for id in pairs(VoiceCalls.members(tonumber(channel))) do
        out[id] = true
    end
    return out
end)
