--@ The vaults of a gang. For another resource than raven_vault change the functions here, resource in config/config.vault.lua and in
--@ the rights of config/config.types.lua. raven_vault asks this resource with the exports getVaultGangs, vaultRights, vaultLevel,
--@ vaultLeft and tookFromVault

local RESOURCE <const> = Config.Vault.resource or "raven_vault"

local function group(gangId)
    return ("gang:%d"):format(gangId)
end

local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local args = table.pack(...)
    local out = table.pack(pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end))
    if not out[1] then
        Console.error("vault", "%s of %s failed: %s", name, RESOURCE, tostring(out[2]))
        return nil
    end
    return out[2], out[3]
end

function Config.VaultOn()
    return GetResourceState(RESOURCE) == "started"
end

--@ True when it is not on this server at all, so nobody waits for it
function Config.VaultMissing()
    local state = GetResourceState(RESOURCE)
    return state == "missing" or state == "unknown"
end

--@ The vaults a gang can have: { [name] = { label, icon, levels } }, nil when it does not answer
function Config.VaultKinds()
    local kinds = ask("groupKinds")
    return type(kinds) == "table" and kinds or nil
end

--@ How full they are: { { key, id, empty, used, capacity, slotsUsed, slots } }, nil when it does not answer
function Config.VaultList(gangId)
    local list = ask("groupVaults", group(gangId))
    return type(list) == "table" and list or nil
end

--@ Deletes every vault of a gang that is gone for good
---@return boolean done
function Config.VaultDrop(gangId)
    return ask("dropGroup", group(gangId)) == true
end

--@ One page, the newest first: { { n, at, identifier, name, act, kind, item, amount } }. act is 1 put, 2 take, 3 used by a script,
--@ 4 given back by one, kind 1 items, 2 accounts, 3 weapon
---@param id string As in Config.VaultList
---@param before integer|nil n of the last line
function Config.VaultHistory(id, before)
    local rows = ask("getHistory", id, before or 0)
    return type(rows) == "table" and rows or nil
end

--@ Opens it where the player stands. It tells the player itself why not
---@return boolean opened
function Config.VaultOpen(playerId, key, id)
    return ask("openVault", playerId, key, id) == true
end

--@ Runs when something was moved in a vault of a gang
---@param run fun(gangId: integer, key: string)
function Config.VaultWatch(run)
    AddEventHandler("raven_vault:group", function(name, key)
        local gangId = tonumber(tostring(name):match("^gang:(%d+)$"))
        if gangId then
            run(gangId, key)
        end
    end)
end
