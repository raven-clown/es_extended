--@ Vaults a craft can take its ingredients and money from. A recipe or a table lists them:
--@   vaults = { { source = "raven_vault", vault = "personal" }, { source = "raven_vault", vault = "police", jobs = { police = 2 } } }
--@ The player picks one of them at the table. What they carry is used first, the vault gives the rest. Items in needs, boost
--@ and protect and every weapon have to be on the player, and what is made always goes to the player. So does an ingredient
--@ with a number of uses, a vault keeps its pieces under names of their own
--@
--@ To use another vault script, add an entry with the name of the resource and these five functions. An entry with another name
--@ needs resource = "name", so a craft ends when that script is stopped while it still answers:
--@ ready()                       true while the script runs
--@ list(playerId, player, spec)  the vaults of this entry the player may take from right now: { { id = ..., label = ... }, ... }.
--@                               spec is the entry of the recipe with every field you wrote in it. label is optional
--@ read(id, spec)                { items = { [name] = count }, accounts = { [name] = amount } }, or nil when it can not be read
--@ remove(id, kind, name, count, playerId, spec, logged)
--@                               true when all of it was taken. kind is "item" or "account". logged is true when the log of the
--@                               craft names it, false for a table with log = false: then the vault should write it down
--@ give(id, kind, name, count, playerId, spec, logged)
--@                               puts it back, true when it is in the vault again. The player may have left
--@ Two more are only for a vault that limits how many use it at the same time:
--@ hold(id, playerId, spec)      before the craft starts, false when there is no place left
--@ release(id, playerId, spec)   after it is over, however it ended
Config.VaultSources = {
    --@ vault = the name in config.vaults.lua of raven_vault. raven_vault itself checks job, grade, item, who has the craft right,
    --@ what may be stored and its hooks, and writes the history of the vault. Lists every vault of that name the player created or
    --@ was let into
    raven_vault = {
        ---@return boolean true while the script runs
        ready = function()
            return GetResourceState("raven_vault") == "started"
        end,
        ---@param playerId integer the server id of the player
        ---@param player table the player as Config.FrameworkPlayer reads them
        ---@param spec table the entry of the recipe with every field in it
        ---@return table[] { id, label }
        list = function(playerId, player, spec)
            return exports.raven_vault:usableVaults(playerId, spec.vault) or {}
        end,
        ---@param id string|integer the id of the vault
        ---@param spec table the entry of the recipe
        ---@return table|nil { items = { [name] = count }, accounts = { [name] = amount } }, nil when it can not be read
        read = function(id, spec)
            return exports.raven_vault:getVault(id, spec.vault or "personal")
        end,
        ---@param id string|integer the id of the vault
        ---@param kind string "item" or "account"
        ---@param name string its name
        ---@param count integer how many
        ---@param playerId integer the server id of the player
        ---@param spec table the entry of the recipe
        ---@param logged boolean false: the vault should write it down
        ---@return boolean true when all of it was taken
        remove = function(id, kind, name, count, playerId, spec, logged)
            return exports.raven_vault:takeFor(playerId, spec.vault, id, kind == "account" and "accounts" or "items", name, count, logged) == true
        end,
        ---@param id string|integer the id of the vault
        ---@param kind string "item" or "account"
        ---@param name string its name
        ---@param count integer how many
        ---@param playerId integer the server id of the player
        ---@param spec table the entry of the recipe
        ---@param logged boolean false: the vault should write it down
        ---@return boolean true when it is in the vault again
        give = function(id, kind, name, count, playerId, spec, logged)
            return exports.raven_vault:returnFor(playerId, spec.vault, id, kind == "account" and "accounts" or "items", name, count, logged) == true
        end,
        ---@param id string|integer the id of the vault
        ---@param playerId integer the server id of the player
        ---@param spec table the entry of the recipe
        ---@return boolean false when there is no place left
        hold = function(id, playerId, spec)
            return exports.raven_vault:holdVault(playerId, spec.vault, id) == true
        end,
        ---@param id string|integer the id of the vault
        ---@param playerId integer the server id of the player
        release = function(id, playerId)
            exports.raven_vault:releaseVault(playerId, id)
        end,
    },

    --@ type = "group" lists the vaults of that group the player owns, type = "society" the vault of a job: write jobs next to it,
    --@ without jobs nobody can use it
    nc_vault = {
        ---@return boolean true while the script runs
        ready = function()
            return GetResourceState("nc_vault") == "started"
        end,
        ---@param playerId integer the server id of the player
        ---@param player table the player as Config.FrameworkPlayer reads them
        ---@param spec table the entry of the recipe with every field in it
        ---@return table[] { id, label }
        list = function(playerId, player, spec)
            local society = spec.type == "society"
            if society and not spec.jobs then
                return {}
            end
            return Config.DatabaseVaults(spec.group, not society and player.identifier or nil) or {}
        end,
        ---@param id string|integer the id of the vault
        ---@return table|nil { items = { [name] = count }, accounts = { [name] = amount } }, nil when it can not be read
        read = function(id)
            local vault = exports.nc_vault:GetVault(id)
            if not vault then
                return nil
            end
            local accounts, items = vault.getStorage()
            return { items = items, accounts = accounts }
        end,
        ---@param id string|integer the id of the vault
        ---@param kind string "item" or "account"
        ---@param name string its name
        ---@param count integer how many
        ---@return boolean true when all of it was taken
        remove = function(id, kind, name, count)
            local vault = exports.nc_vault:GetVault(id)
            local taken = vault and (kind == "account" and vault.removeAccount or vault.removeItem)(name, count)
            if taken and taken < count then
                (kind == "account" and vault.addAccount or vault.addItem)(name, taken)
                return false
            end
            return taken == count
        end,
        ---@param id string|integer the id of the vault
        ---@param kind string "item" or "account"
        ---@param name string its name
        ---@param count integer how many
        ---@return boolean true when it is in the vault again
        give = function(id, kind, name, count)
            local vault = exports.nc_vault:GetVault(id)
            return vault ~= nil and (kind == "account" and vault.addAccount or vault.addItem)(name, count) == count
        end,
    },
}
