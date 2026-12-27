local Inventory = exports.raven_inventory

--@ The inventory screen a trunk opens in. Change these to use another one
Config.Inventory = {
    --@ Events it raises for a move inside the trunk and for closing it
    events = {
        action = "raven_inventory:containerAction",
        closed = "raven_inventory:containerClosed",
    },
    ---@return boolean true while the inventory is open
    isOpen = function()
        return Inventory:isOpen()
    end,
    --@ data = { id, store, block, title, label, icon, slots }. Return false when it cannot open
    ---@param data table { id, store, block, title, label, icon, slots }
    ---@return boolean false when it can not open
    open = function(data)
        return Inventory:openContainer(data)
    end,
    ---@param id string|integer the id of the open container
    ---@param snapshot table what is in it now
    ---@param title string|nil another title
    update = function(id, snapshot, title)
        Inventory:patchContainer(id, snapshot, title)
    end,
    close = function()
        Inventory:close()
    end,
}
