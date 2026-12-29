--@ The work notifications a player chose on their phone, for the cards of new cases. raven_phone keeps them for each character, so what is
--@ muted there is muted in the window with the cases too. Change this file for another phone. While no phone answers, the window keeps the
--@ choice on the computer of the player
Config.WorkNotices = {}

--@ What is off for a kind of case
---@param kind string id in Config.Kinds
---@return table|nil { now = bits, chosen = bits without the break of the phone }: 1 the whole card, 2 its sound, 8 only the card. nil when no phone knows
function Config.WorkNotices.read(kind)
    if GetResourceState("raven_phone") ~= "started" then
        return nil
    end
    --@ An older phone has no such export
    local ok, now, chosen = pcall(function()
        return exports.raven_phone:getWork("case:" .. kind)
    end)
    return ok and now and { now = now, chosen = chosen } or nil
end

---@param kinds string[] ids in Config.Kinds
---@param bits integer
---@return boolean kept false when the phone does not take it
function Config.WorkNotices.write(kinds, bits)
    local keys = {}
    for i, kind in ipairs(kinds) do
        keys[i] = "case:" .. kind
    end
    local ok, kept = pcall(function()
        return exports.raven_phone:setWork(keys, bits)
    end)
    return ok and kept == true
end

--@ Whether the player ever chose something about a case there
---@return boolean
function Config.WorkNotices.chose()
    local ok, chose = pcall(function()
        return exports.raven_phone:choseWork("case:")
    end)
    return ok and chose == true
end

--@ A new card of this kind: the phone in the bag vibrates, the way the player set it there
---@param kind string id in Config.Kinds
function Config.WorkNotices.buzz(kind)
    if GetResourceState("raven_phone") == "started" then
        pcall(function()
            exports.raven_phone:buzzWork("case:" .. kind)
        end)
    end
end

---@param run fun() called when something changed on the phone
function Config.WorkNotices.watch(run)
    AddEventHandler("raven_phone:work", run)
end
