local compat <const> = Config.Compat or {}

if compat.BankMethods then
    Core.RegisterPlayerMethod("getBank", function(self)
        local account = self.getAccount("bank")
        return account and account.money or 0
    end)

    Core.RegisterPlayerMethod("addBank", function(self, amount, reason)
        return self.addAccountMoney("bank", amount, reason)
    end)

    Core.RegisterPlayerMethod("removeBank", function(self, amount, reason)
        return self.removeAccountMoney("bank", amount, reason)
    end)
end

local nameGroupEvents <const> = compat.NameGroupEvents == true

---@param xPlayer table
function Core.AnnouncePlayerName(xPlayer)
    if nameGroupEvents then
        TriggerEvent("nc:setPlayerName", xPlayer.source, xPlayer.name)
    end
end

---@param xPlayer table
---@param lastGroup? string nil when the player just loaded
function Core.AnnouncePlayerGroup(xPlayer, lastGroup)
    if nameGroupEvents then
        TriggerEvent("nc:setPlayerGroup", xPlayer.source, xPlayer.group, lastGroup)
    end
end

---@param xPlayer table
function Core.AnnouncePlayerLoaded(xPlayer)
    Core.AnnouncePlayerName(xPlayer)
    Core.AnnouncePlayerGroup(xPlayer)
end

if compat.ItemNetEvents then
    local function forward(clientEvent)
        return function(playerId, itemName, count)
            --@ The client would put the main name of an item with uses into the bag, it tells its scripts about that one itself
            local record = Core.UsesOf and Core.UsesOf(itemName)

            if type(source) ~= "number" and type(playerId) == "number" and not (record and record.main) then
                TriggerClientEvent(clientEvent, playerId, itemName, count)
            end
        end
    end

    --@ An item without its uses is in the bag again, next to its pieces from before
    function Core.TellItemChange(playerId, itemName, delta, count)
        TriggerClientEvent(delta > 0 and "esx:addInventoryItem" or "esx:removeInventoryItem", playerId, itemName, count)
    end

    AddEventHandler("esx:onAddInventoryItem", forward("esx:addInventoryItem"))
    AddEventHandler("esx:onRemoveInventoryItem", forward("esx:removeInventoryItem"))
end
