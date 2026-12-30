--@ What the client reads from the framework and from other resources. All of it is only for showing, the server decides on its own
local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade, onDuty } of the character. job is what a job event sent, when there is one
---@param job table|nil the job an event sent, nil to ask for it
---@return table|nil { name, grade }
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ Shows clothes on the character of this player. Works only while the server opened the character for changes
---@param changes table<string, integer>
function Config.FrameworkPreview(changes)
    exports.raven_core:previewSkin(changes)
end

--@ Before a panel takes the mouse. An inventory that is still open could not be closed behind it
function Config.FrameworkMakeRoom()
    if GetResourceState("raven_inventory") == "started" then
        pcall(function()
            exports.raven_inventory:close()
        end)
    end
end

---@return boolean
function Config.FrameworkEditing()
    return exports.raven_core:isSkinSessionOpen()
end

--@ What a player reads for an item, the name when there is no label
---@param name string the name of the item
---@return string the label, or the name when there is no such item
function Config.FrameworkItemLabel(name)
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end

---@param name string the name of the item, the main name of an item with uses counts all its pieces
---@return integer
function Config.FrameworkItemCount(name)
    local count = 0
    for _, item in pairs(ESX.GetPlayerData().inventory or {}) do
        if item.name == name or item.base == name then
            count = count + (tonumber(item.count) or 0)
        end
    end
    return count
end

--@ The level of a rank. nil when the client can not know it, then a shop for this rank is shown and the server decides
---@param name string the name of the rank
---@return integer|nil
function Config.FrameworkRank(name)
    return nil
end

--@ The gangs of the player: { { id, tag }, ... }
---@return table[] { id, tag }, empty without a gang
function Config.FrameworkGangs()
    if GetResourceState("raven_gangsystem") ~= "started" then
        return {}
    end
    local ok, list = pcall(function()
        return exports.raven_gangsystem:getGangs()
    end)
    if ok and type(list) == "table" then
        return list
    end
    local found, gang = pcall(function()
        return exports.raven_gangsystem:getGang()
    end)
    return found and type(gang) == "table" and gang.id and { gang } or {}
end
