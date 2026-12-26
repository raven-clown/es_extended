PoliceMenu = {}

--@ The menu of the police. A job that is not in Config.Menu.jobs has a menu of its own

local Menu, Me, Keys, Actions = PoliceMenu, PoliceMe, PoliceKeys, PoliceActionsClient
local L <const> = Config.Locale

local features <const>, settings <const> = Me.book.features, Me.book.settings
local look <const> = type(Config.Menu) == "table" and Config.Menu or {}
local NAME <const> = "police_main"

local function close()
    if Config.FrameworkMenuOpen(NAME) then
        Config.FrameworkMenuClose(NAME)
        return true
    end
    return false
end

local function rows()
    local out = {}
    for _, action in ipairs(Actions.list()) do
        local right = nil
        if action.id == "cuff" and features.cuff.key then
            right = Keys.label("cuff")
        elseif action.id == "curfew" then
            local count = PoliceCurfewClient.count()
            right = count > 0 and L.curfew_open:format(count) or nil
        elseif action.id == "board" then
            local count = Me.may("board") and PoliceAlerts.waiting() or 0
            right = count > 0 and L.menu_waiting:format(count) or Keys.label("board")
        end
        out[#out + 1] = { label = action.label, right = right, value = action.id }
    end
    if features.agency and type(Config.Hooks.OpenAgency) == "function" and RavenHooks.ask("HasAgency", false) then
        out[#out + 1] = { label = L.menu_agency, value = "agency" }
    end
    return out
end

---@return boolean opened
function Menu.open()
    if PoliceCard.hide() or close() or not settings.menu[Me.job() or ""] or PoliceCuffsClient.is() or PoliceJailClient.is() or Actions.busy() then
        return false
    end
    local list = rows()
    if #list == 0 then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpenMenu")
    if not allowed then
        if why then
            Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
        end
        return false
    end
    local opened = Config.FrameworkMenu(NAME, { title = L.menu_title, align = look.align or "top-left", elements = list }, function(value)
        close()
        if value == "agency" then
            Config.Hooks.OpenAgency()
        else
            Actions.run(value)
        end
    end)
    if not opened then
        Me.tell("no_menu")
    end
    return opened
end

if features.menu then
    Keys.add("menu", L.key_menu, look.command, look.key, Menu.open)
end

if features.cuff and features.cuff.key or features.chase then
    Keys.add("cuff", L.key_cuff, (Config.Cuffs or {}).command, (Config.Cuffs or {}).key, Actions.key)
end

Me.onChange(function()
    close()
end)

for _, name in ipairs({ "raven_police:state", "raven_police:prisoner" }) do
    AddEventHandler(name, function(on)
        if on then
            close()
        end
    end)
end

return Menu
