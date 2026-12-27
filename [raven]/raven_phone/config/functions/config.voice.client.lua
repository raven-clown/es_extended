--@ Somebody in the call turned their microphone off or on. id is their server id, talking is false when the call is over
---@param id integer the server id of the player
---@param quiet boolean true turns them off
---@param talking boolean false when the call is over
---@return nil
function Config.VoiceQuiet(id, quiet, talking)
    if quiet then
        return MumbleSetVolumeOverrideByServerId(id, 0.0)
    end
    local player = GetPlayerFromServerId(id)
    local near = player ~= -1 and #(GetEntityCoords(GetPlayerPed(player)) - GetEntityCoords(PlayerPedId())) < 4.0
    MumbleSetVolumeOverrideByServerId(id, (near or not talking) and -1.0 or GetConvarInt("voice_defaultCallVolume", 60) / 100)
end

--@ The target of pma-voice, a list of who gets this player's voice
local TARGET <const> = 1

--@ The own microphone is off in a call: ids get nothing of this player's voice. Called again and again, the voice resource puts them
--@ back when a radio is used
---@param ids integer[]
function Config.VoiceMute(ids)
    for i = 1, #ids do
        MumbleRemoveVoiceTargetPlayerByServerId(TARGET, ids[i])
    end
end

--@ The microphone is on again
---@param ids integer[]
function Config.VoiceUnmute(ids)
    for i = 1, #ids do
        MumbleAddVoiceTargetPlayerByServerId(TARGET, ids[i])
    end
end

--@ The voice of somebody comes out of a phone on speaker nearby. volume goes from 0 to 1, nil puts everything back
---@param id integer the server id of the player
---@param volume number|nil 0.0 to 1.0, nil puts everything back
function Config.VoiceHear(id, volume)
    local player = GetPlayerFromServerId(id)
    local near = player ~= -1 and #(GetEntityCoords(GetPlayerPed(player)) - GetEntityCoords(PlayerPedId())) < 4.0
    MumbleSetVolumeOverrideByServerId(id, (near or not volume) and -1.0 or volume)
end

--@ This player's voice goes to ids as well, they stand next to a phone on speaker. Called once a second, gone are the ones who left
---@param ids integer[]
---@param gone table<integer, boolean>
function Config.VoiceReach(ids, gone)
    for id in pairs(gone) do
        MumbleRemoveVoiceTargetPlayerByServerId(TARGET, id)
    end
    for i = 1, #ids do
        MumbleAddVoiceTargetPlayerByServerId(TARGET, ids[i])
    end
end
