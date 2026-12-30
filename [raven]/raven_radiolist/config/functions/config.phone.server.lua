--@ The profile picture of the phone, for Config.Features.phonePicture. Change this file and config.phone.client.lua for another phone

---@param playerId integer the server id of the player
---@return string|nil name of the picture, only letters and digits. nil without a phone or a picture
function Config.PhonePicture(playerId)
    if GetResourceState("raven_phone") ~= "started" then
        return nil
    end
    --@ A phone from before this export answers with an error
    local ok, name = pcall(function()
        return exports.raven_phone:getPicture(playerId)
    end)
    return ok and type(name) == "string" and name:find("^%w+$") and #name <= 64 and name or nil
end
