--@ Where the page finds a picture of the phone. nil hides the choice in the window

---@param name string what Config.PhonePicture gave on the server
---@return string|nil url nil without a phone that has pictures
function Config.PhonePictureUrl(name)
    if GetResourceState("raven_phone") ~= "started" then
        return nil
    end
    local ok, url = pcall(function()
        return exports.raven_phone:getPictureUrl(name)
    end)
    return ok and type(url) == "string" and url or nil
end
