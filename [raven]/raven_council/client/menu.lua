CouncilMenu = {}

--@ The menu of the council on its key: what raven_police lends, community service, and the pages of other resources

local Menu, Orders, Settings = CouncilMenu, CouncilOrdersMenu, CouncilSettings
local L <const> = Config.Locale

local book <const> = CouncilBook.new(Config)
local features <const>, settings <const> = book.features, book.settings
local look <const> = type(Config.Menu) == "table" and Config.Menu or {}

local function runs(resource)
    return GetResourceState(resource) == "started"
end

--@ { [id] = label } and the ids in their order
local function lent()
    local source, labels, order = Config.Lent, {}, {}
    if not features.actions or not source or not runs(source.resource) then
        return labels, order
    end
    local ok, list = pcall(source.list)
    for _, action in ipairs(ok and type(list) == "table" and list or {}) do
        if type(action) == "table" and action.id and action.label and not labels[action.id] then
            labels[action.id] = action.label
            order[#order + 1] = action.id
        end
    end
    return labels, order
end

local function serviceIsThere()
    return features.service and Orders.may("give") or Orders.may("see")
end

local function rows()
    local out, labels, order = {}, lent()
    for _, name in ipairs(settings.menu.entries) do
        if Settings.LENT[name] then
            if labels[name] then
                out[#out + 1] = { label = labels[name], name = "lent", id = name }
            end
        elseif name == "others" then
            for _, id in ipairs(order) do
                if not Settings.LENT[id] then
                    out[#out + 1] = { label = labels[id], name = "lent", id = id }
                end
            end
        elseif name == "service" then
            if serviceIsThere() then
                out[#out + 1] = { label = L.menu_service, name = "service" }
            end
        elseif features[name] and Config.Lines[name] and runs(Config.Lines[name].resource) then
            out[#out + 1] = { label = L["menu_" .. name], name = name }
        end
    end
    return out
end

local function run(current)
    if current.name == "service" then
        Orders.service()
        return
    end
    Orders.close()
    local ok, err = pcall(function()
        if current.name == "lent" then
            Config.Lent.run(current.id)
        elseif Config.Lines[current.name] then
            Config.Lines[current.name].open()
        end
    end)
    if not ok then
        print(("^1raven_council: %s did not open: %s^7"):format(tostring(current.id or current.name), tostring(err)))
        Orders.tell("not_now")
    end
end

--@ How many work right now comes a moment after the menu
local function count(menu, elements)
    for i, element in ipairs(elements) do
        if element.name == "service" and Orders.may("see") then
            CreateThread(function()
                local active = CouncilAsk.server("active")
                if active and active > 0 and Orders.isOpen("main") then
                    menu.setElement(i, "right", L.menu_active:format(active))
                    menu.refresh()
                end
            end)
        end
    end
end

local function allowed()
    local may, why = RavenHooks.allow("CanOpenMenu")
    if not may and why then
        Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
    end
    return may
end

--@ Opens the menu, or closes it when it is open
---@return boolean opened
function Menu.open()
    if Orders.isOpen("main") then
        Orders.close()
        return false
    elseif not features.menu or not Orders.may("menu") or IsEntityDead(PlayerPedId()) or not allowed() then
        return false
    end
    local elements = rows()
    if #elements == 0 then
        return false
    end
    local menu = Orders.open("main", L.menu_title, elements, run)
    if menu then
        count(menu, elements)
    end
    return menu ~= nil
end

--@ Only community service, also for the jobs of Config.Police
---@return boolean opened
function Menu.service()
    if Orders.isOpen("service") then
        Orders.close()
        return false
    elseif not serviceIsThere() or IsEntityDead(PlayerPedId()) or not allowed() then
        return false
    end
    return Orders.service()
end

local function command(entry, run_, text)
    if type(entry) == "table" and type(entry.command) == "string" and entry.command ~= "" then
        RegisterCommand(entry.command, function()
            if not IsPauseMenuActive() then
                run_()
            end
        end, false)
        RegisterKeyMapping(entry.command, text, "keyboard", tostring(entry.key or ""))
    end
end

if features.menu then
    command(look, Menu.open, L.key_menu)
end
command(look.service, Menu.service, L.key_service)

return Menu
