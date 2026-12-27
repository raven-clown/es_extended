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
    ---@return boolean true while the inventory is open
    isOpen = function()
        return Inventory:isOpen()
    end,
    --@ data = { id, store, block, title, label, icon, slot, slots, unit, part, all, info }. Return false when it cannot open.
    --@ slot is 1 or 2: the side of the screen, when the window is open already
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
    --@ The list of vaults: data = { id, names, rows, new }. Without picker every place opens its one vault, as it did before
    --@ players could have several
    ---@param data table { id, names, rows, new }
    ---@return boolean false when it can not open
    picker = function(data)
        return Inventory:openPicker(data)
    end,
    --@ Takes one of two vaults off the screen
    ---@param id string|integer the id of the open vault
    drop = function(id)
        Inventory:dropContainer(id)
    end,
    --@ data = { info, label, slots }: the name, rights, level or size of an open vault is different now
    ---@param id string|integer the id of the open vault
    ---@param data table { info, label, slots }
    info = function(id, data)
        Inventory:setContainerInfo(id, data)
    end,
    --@ The people or the history of a vault. page is "people" or "history"
    ---@param id string|integer the id of the open vault
    ---@param page string "people" or "history"
    ---@param data table the rows of that page
    page = function(id, page, data)
        Inventory:setContainerPage(id, page, data)
    end,
}
