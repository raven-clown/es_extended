Config.Hooks = Config.Hooks or {}

--@ Who the groups with a vault of their own are, for the vaults with group = true in config.vaults.lua. Out of the box these are the
--@ gangs of raven_gangsystem. For another gang or family script change the functions here, nothing else has to change.
--@ A group is a text of your own such as "gang:12". It is part of the id of the vault, so it has to stay the same

local RESOURCE <const> = "raven_gangsystem"

local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local args = table.pack(...)
    local ok, value, why = pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end)
    if ok then
        return value, why
    end
end

local function numberOf(group)
    return tonumber(type(group) == "string" and group:match("^gang:(%d+)$"))
end

--@ The groups of a character: { { id, name, vaults = { "gang", ... } } }, vaults are the names in Config.Vaults they may open
---@param identifier string the identifier of the character
---@return table[] { id, name, vaults = names in Config.Vaults }
Config.Hooks.GroupsOf = function(identifier)
    local out = {}
    for i, gang in ipairs(ask("getVaultGangs", identifier) or {}) do
        out[i] = { id = "gang:" .. gang.id, name = gang.name, vaults = gang.vaults }
    end
    return out
end

--@ What a member may do in a vault of the group: a list of "put", "take", "craft" and "history". nil when they may not open it.
--@ Asked for every move and once a second while the vault is open, so somebody who is out of the group loses it at once
---@param group string the id from GroupsOf
---@param identifier string the identifier of the character
---@param vaultKey string the name in Config.Vaults
---@return string[]|nil "put", "take", "craft" and "history", nil when they may not open it
Config.Hooks.GroupRights = function(group, identifier, vaultKey)
    return ask("vaultRights", numberOf(group), identifier, vaultKey)
end

--@ Which entry of levels in config.vaults.lua the vault of this group has, 0 is the size it starts with
---@param group string the id from GroupsOf
---@param vaultKey string the name in Config.Vaults
---@return integer 0 is the size it starts with
Config.Hooks.GroupLevel = function(group, vaultKey)
    return ask("vaultLevel", numberOf(group), vaultKey)
end

--@ How much of one thing a member may still take out by hand, false for no limit. kind is "items", "accounts" or "weapon".
--@ Without an answer nothing goes out
---@param group string the id from GroupsOf
---@param identifier string the identifier of the character
---@param vaultKey string the name in Config.Vaults
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is taken
---@return integer|false how much, false for no limit
Config.Hooks.LeftInGroup = function(group, identifier, vaultKey, kind, name)
    return ask("vaultLeft", numberOf(group), identifier, vaultKey, kind, name)
end

--@ After a member took something out by hand
---@param group string the id from GroupsOf
---@param identifier string the identifier of the character
---@param vaultKey string the name in Config.Vaults
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what was taken
---@param amount integer how much
Config.Hooks.TookFromGroup = function(group, identifier, vaultKey, kind, name, amount)
    ask("tookFromVault", numberOf(group), identifier, vaultKey, kind, name, amount)
end
