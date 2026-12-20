local Inventory = exports.raven_inventory

--@ The inventory screen a vault opens in. Change these to use another one
Config.Inventory = {
    --@ Events it raises for a move inside the vault and for closing it
    events = {
        action = "raven_inventory:containerAction",
        closed = "raven_inventory:containerClosed",
    },
    isOpen = function()
        return Inventory:isOpen()
    end,
    --@ data = { id, store, block, title, label, icon }. Return false when it cannot open
    open = function(data)
        return Inventory:openContainer(data)
    end,
    update = function(id, snapshot, title)
        Inventory:patchContainer(id, snapshot, title)
    end,
    close = function()
        Inventory:close()
    end,
}
