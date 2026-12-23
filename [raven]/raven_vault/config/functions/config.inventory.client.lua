local Inventory = exports.raven_inventory

--@ The inventory screen a vault opens in. Change these to use another one
Config.Inventory = {
    --@ Events it raises for a move inside the vault and for closing it. all is a move of everything at once, panel what the
    --@ player asked for on a page of the vault or in the list. A screen without them leaves those two out
    events = {
        action = "raven_inventory:containerAction",
        closed = "raven_inventory:containerClosed",
        all = "raven_inventory:containerAll",
        panel = "raven_inventory:containerPanel",
    },
    isOpen = function()
        return Inventory:isOpen()
    end,
    --@ data = { id, store, block, title, label, icon, slot, slots, unit, part, all, info }. Return false when it cannot open.
    --@ slot is 1 or 2: the side of the screen, when the window is open already
    open = function(data)
        return Inventory:openContainer(data)
    end,
    update = function(id, snapshot, title)
        Inventory:patchContainer(id, snapshot, title)
    end,
    close = function()
        Inventory:close()
    end,
    --@ The list of vaults: data = { id, names, rows, new }. Without picker every place opens its one vault, as it did before
    --@ players could have several
    picker = function(data)
        return Inventory:openPicker(data)
    end,
    --@ Takes one of two vaults off the screen
    drop = function(id)
        Inventory:dropContainer(id)
    end,
    --@ data = { info, label, slots }: the name, rights, level or size of an open vault is different now
    info = function(id, data)
        Inventory:setContainerInfo(id, data)
    end,
    --@ The people or the history of a vault. page is "people" or "history"
    page = function(id, page, data)
        Inventory:setContainerPage(id, page, data)
    end,
}
