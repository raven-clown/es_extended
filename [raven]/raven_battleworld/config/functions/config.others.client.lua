--@ The other resources the client of raven_battleworld talks to. Change this file to use another one. Whatever is not running is left out

local function call(resource, name, ...)
    if GetResourceState(resource) ~= "started" then
        return false
    end
    local args = table.pack(...)
    return pcall(function()
        return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
    end)
end

Config.Gang = Config.Gang or {}

--@ The banner of the gang zones would lie over the score bar
---@param on boolean
function Config.Gang.hideBanner(on)
    call("raven_gangsystem", "hideBanner", on)
end

Config.Bag = Config.Bag or {}

--@ Somebody is taken away while their bag is open
function Config.Bag.close()
    call("raven_inventory", "close")
end

--@ The key of its shortcut row is the one of the table as well
---@param on boolean
function Config.Bag.rowKey(on)
    call("raven_inventory", "rowKey", on)
end

--@ Where the pictures of weapons are: <path>/<NAME>.<extension>. The page turns them into white shapes, and draws its own one when there
--@ is no picture. "" always takes the drawn ones
---@return string the folder, "" for the drawn ones
function Config.Bag.pictures()
    if GetResourceState("raven_inventory") == "missing" then
        return ""
    end
    local path = GetConvar("raven_item_images", "img/items")
    return path:find("://", 1, true) and path or "https://cfx-nui-raven_inventory/html/" .. path
end
Config.Bag.extension = "png"
