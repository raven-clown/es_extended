HubButtons = {}

--@ What there is to press, which of it this player sees, and what a press does

local Buttons, Book, Things = HubButtons, HubBook, RavenThings
local L <const> = Config.Locale
local book <const> = Book.new(Config)
Buttons.book = book

--@ Buttons of other scripts: { page, button, owner }, in the order they came
local added = {}

local function runs(resource)
    return not resource or GetResourceState(resource) == "started"
end

local function meant(entry, me)
    return runs(entry.resource) and Things.jobOk(entry.jobs, me.job, me.grade)
end

local function value(line)
    return pcall(function()
        return exports[line.resource][line.get](nil)
    end)
end

local there

---@param action table|nil
---@param me table of Config.FrameworkMe
---@param seen table|nil pages that are looked at already, so two that only lead to each other lead nowhere
local function works(action, me, seen)
    return action ~= nil and (action.kind ~= "page" or there(action.name, me, seen or {}))
end

---@param button table of the book
---@param me table
---@param name string|nil what the hook gets, when it is not the name of the button
---@param seen table|nil
local function visible(button, me, name, seen)
    if not meant(button, me) or not RavenHooks.allow("CanSee", name or button.name) then
        return false
    elseif button.choices then
        --@ An older version of the script does not have it
        return (value(button))
    end
    return works(button.action, me, seen)
end

local function shown(button, id)
    return { id = id or button.name, label = button.label, text = button.text, icon = button.icon }
end

---@param page table of the book
---@return table[] the buttons this player sees on it
local function buttonsOf(page, me, seen)
    local out = {}
    for _, button in ipairs(page.buttons) do
        if visible(button, me, nil, seen) then
            out[#out + 1] = shown(button)
        end
    end
    for _, one in ipairs(added) do
        if one.page == page.name and visible(one.button, me, nil, seen) then
            out[#out + 1] = shown(one.button)
        end
    end
    return out
end

--@ The buttons beside the window that only stand there when something is behind them
local OWN <const> = {
    travel = function()
        local ok, travels = pcall(Config.ServiceTravels)
        return ok and travels == true
    end,
    report = function()
        local ok, reports = pcall(Config.ServiceReports)
        return ok and reports == true
    end,
    settings = function(me, seen)
        for _, line in ipairs(book.settings) do
            if visible(line, me, "set:" .. line.name, seen) then
                return true
            end
        end
        return false
    end,
}
Buttons.reports = OWN.report
local ICONS <const> = { home = "home", news = "bell", travel = "send", report = "alert", settings = "gear" }

---@param name string
---@param me table
---@param seen table
---@return boolean whether this player has the page
function there(name, me, seen)
    if name == "home" then
        return true
    elseif seen[name] then
        return false
    end
    seen[name] = true
    if book.pages[name] then
        return #buttonsOf(book.pages[name], me, seen) > 0
    end
    for _, entry in ipairs(Book.PAGES[name] and book.rail or {}) do
        if entry.own == name then
            return not OWN[name] or OWN[name](me, seen)
        end
    end
    return false
end

---@return table[] { { name, label, buttons }, ... }
local function categories(me)
    local out = {}
    for i, page in ipairs(book.categories) do
        out[i] = { name = page.name, label = page.label, buttons = buttonsOf(page, me) }
    end
    return out
end

local function rail(me)
    local out = {}
    for _, entry in ipairs(book.rail) do
        local own = entry.own
        if entry.button then
            if visible(entry.button, me) then
                out[#out + 1] = shown(entry.button, "rail:" .. entry.button.name)
            end
        elseif not OWN[own] or OWN[own](me, { [own] = true }) then
            out[#out + 1] = { id = own == "travel" and "own:travel" or own, page = own ~= "travel" and own or nil, label = L.ui[own], icon = ICONS[own] }
        end
    end
    return out
end

local function settings(me)
    local out = {}
    for _, line in ipairs(book.settings) do
        local id = "set:" .. line.name
        if visible(line, me, id) then
            local one = shown(line, id)
            if line.choices then
                local ok, now = value(line)
                one.choices = {}
                for i, choice in ipairs(line.choices) do
                    one.choices[i] = choice.label
                    if ok and choice.value == now then
                        one.value = i
                    end
                end
            end
            out[#out + 1] = one
        end
    end
    return out
end

local function banners(me)
    local out = {}
    for _, banner in ipairs(book.banners) do
        if meant(banner, me) then
            out[#out + 1] = { id = "banner:" .. banner.index, title = banner.title, text = banner.text, tag = banner.tag, image = banner.image, scene = banner.scene, does = works(banner.action, me) }
        end
    end
    return out
end

local function events(me)
    local out = {}
    for _, event in ipairs(book.events) do
        if meant(event, me) then
            out[#out + 1] = {
                id = "event:" .. event.index, label = event.label, text = event.text, icon = event.icon, times = event.times, days = event.days, before = event.before, lasts = event.lasts,
                does = works(event.action, me) and event.action.kind or nil,
            }
        end
    end
    return out
end

local function news(me)
    local out = {}
    for _, entry in ipairs(book.news) do
        if Things.jobOk(entry.jobs, me.job, me.grade) then
            out[#out + 1] = {
                id = "news:" .. entry.index, title = entry.title, date = entry.date, tag = entry.tag, text = entry.text, image = entry.image,
                button = runs(entry.resource) and works(entry.action, me) and entry.button or nil,
            }
        end
    end
    return out
end

local function battles(me)
    if not book.battles then
        return nil
    end
    local action, out = book.battles.action, {}
    local does = action and runs(action.resource) and works(action, me) and "look" or nil
    for name, mode in pairs(book.battles.modes) do
        out[name] = { label = mode.label, text = mode.text, icon = mode.icon, does = does }
    end
    return out
end

--@ Everything that depends on who the player is and on what is running
---@return table
function Buttons.parts()
    local me = Config.FrameworkMe()
    return { me = me, rail = rail(me), categories = categories(me), settings = settings(me), banners = banners(me), events = events(me), news = news(me), battles = battles(me) }
end

local LISTS <const> = { banner = book.banners, event = book.events, news = book.news }

local function named(list, name)
    for _, entry in ipairs(list) do
        local one = entry.button or entry
        if one.name == name then
            return one
        end
    end
    return nil
end

--@ The action behind an id of the page, looked up again: what the page says is not what it is allowed to do. A name alone is a button of
--@ a page, everything else says where it stands, so two with the same name are never mixed up
---@param id string
---@return table|nil action
---@return string|nil name for the hooks
local function find(id)
    local me = Config.FrameworkMe()
    local kind, name = id:match("^(%a+):(.+)$")
    if not kind then
        local button
        for _, page in ipairs(book.categories) do
            button = button or named(page.buttons, id)
        end
        button = button or named(added, id)
        return button and visible(button, me) and button.action or nil, id
    elseif kind == "rail" then
        local button = named(book.rail, name)
        return button and visible(button, me) and button.action or nil, name
    elseif kind == "set" then
        local line = named(book.settings, name)
        return line and visible(line, me, id) and line.action or nil, id
    elseif kind == "match" then
        local action = book.battles and book.battles.modes[name] and book.battles.action
        return action and runs(action.resource) and works(action, me) and action or nil, id
    elseif kind == "own" then
        local on = name == "travel" and book.features.travel and OWN.travel() or name == "rewards" and book.features.rewards
        return on and { kind = "own", name = name } or nil, name
    end
    for _, entry in ipairs(LISTS[kind] or {}) do
        if entry.index == tonumber(name) then
            return meant(entry, me) and works(entry.action, me) and entry.action or nil, id
        end
    end
    return nil
end

local DOES <const> = {
    export = function(action)
        --@ The first value of an export of another resource is its self
        exports[action.resource][action.name](nil, table.unpack(action.args))
    end,
    event = function(action)
        TriggerEvent(action.name, table.unpack(action.args))
    end,
    command = function(action)
        ExecuteCommand(action.name)
    end,
    waypoint = function(action)
        SetNewWaypoint(action.at.x, action.at.y)
        Config.Hooks.Notify(L.marked, "info", "marked")
    end,
    own = function(action)
        Config[action.name == "travel" and "ServiceTravel" or "ServiceRewards"]()
    end,
}

--@ Whether something can be pressed, and what happens then
---@param id string
---@return table|false action false when it is gone or a hook said no
---@return string|nil why
function Buttons.press(id)
    local action, name = find(id)
    if not action then
        return false
    end
    local allowed, why = RavenHooks.allow("WillUse", name)
    if not allowed then
        return false, why
    end
    return action
end

---@param action table of Buttons.press
---@return boolean ok false when the other script failed
function Buttons.run(action)
    local ok, err = pcall(DOES[action.kind], action)
    if not ok then
        print(("^3raven_hub: a button could not do its work: %s^7"):format(tostring(err)))
    end
    return ok
end

---@param id string of a line of Config.Settings, "set:" and its name
---@param index integer the number of the choice
---@return boolean ok false when the other script does not allow it
function Buttons.set(id, index)
    local line = named(book.settings, id:match("^set:(.+)$"))
    local choice = line and line.choices and line.choices[index]
    if not choice or not visible(line, Config.FrameworkMe(), id) then
        return false
    end
    local ok, answer = pcall(function()
        return exports[line.resource][line.set](nil, choice.value)
    end)
    return ok and answer ~= false
end

---@param page string the name of a page of config.buttons.lua
---@param raw table a button as it is written there. resource is the script that adds it when it is left out
---@param owner string
---@return boolean ok, string|nil why
function Buttons.add(page, raw, owner)
    if type(raw) ~= "table" then
        return false, "has to be a table"
    elseif not book.features.categories or not book.pages[page] then
        return false, "there is no page " .. tostring(page)
    end
    local copy = {}
    for key, entry in pairs(raw) do
        copy[key] = entry
    end
    copy.resource = copy.resource or owner
    local why
    local button = Book.button(copy, function(text, ...)
        why = select("#", ...) > 0 and text:format(...) or text
    end)
    if not button then
        return false, why
    elseif button.action.kind == "page" and not Book.PAGES[button.action.name] and not book.pages[button.action.name] then
        return false, "there is no page " .. button.action.name
    end
    --@ The same one again takes the place of the old one
    for i, one in ipairs(added) do
        if one.button.name == button.name then
            if one.owner ~= owner then
                return false, "there is another button " .. button.name
            end
            added[i] = { page = page, button = button, owner = owner }
            return true
        end
    end
    if book.names[button.name] then
        return false, "there is another button " .. button.name
    end
    added[#added + 1] = { page = page, button = button, owner = owner }
    return true
end

---@param name string|nil nil takes away everything of the owner
---@param owner string
---@return boolean removed
function Buttons.remove(name, owner)
    local removed = false
    for i = #added, 1, -1 do
        if added[i].owner == owner and (name == nil or added[i].button.name == name) then
            table.remove(added, i)
            removed = true
        end
    end
    return removed
end

return Buttons
