--@ What the client reads from the framework and from other resources. All of it is only for showing, the server decides on its own
local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade, onDuty } of the character. job is what a job event sent, when there is one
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
function Config.FrameworkItemLabel(name)
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end

---@return integer
function Config.FrameworkItemCount(name)
    for _, item in pairs(ESX.GetPlayerData().inventory or {}) do
        if item.name == name then
            return tonumber(item.count) or 0
        end
    end
    return 0
end

--@ The level of a rank. nil when the client can not know it, then a shop for this rank is shown and the server decides
---@return integer|nil
function Config.FrameworkRank(name)
    return nil
end

--@ The gangs of the player: { { id, tag }, ... }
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
