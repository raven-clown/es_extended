local Inventory = exports.raven_inventory

--@ The inventory screen a trunk opens in. Change these to use another one
Config.Inventory = {
    --@ Events it raises for a move inside the trunk and for closing it
    events = {
        action = "raven_inventory:containerAction",
        closed = "raven_inventory:containerClosed",
    },
    isOpen = function()
        return Inventory:isOpen()
    end,
    --@ data = { id, store, block, title, label, icon, slots }. Return false when it cannot open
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
