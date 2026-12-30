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

---@param button table of the book
---@param me table of Config.FrameworkMe
local function visible(button, me)
    return runs(button.resource) and Things.jobOk(button.jobs, me.job, me.grade) and RavenHooks.allow("CanSee", button.name)
end

local function shown(button)
    return { id = button.name, label = button.label, text = button.text, icon = button.icon }
end

---@param me table
---@return table[] { { name, label, buttons }, ... }
local function categories(me)
    local out = {}
    for i, page in ipairs(book.categories) do
        local list = {}
        for _, button in ipairs(page.buttons) do
            if visible(button, me) then
                list[#list + 1] = shown(button)
            end
        end
        for _, one in ipairs(added) do
            if one.page == page.name and visible(one.button, me) then
                list[#list + 1] = shown(one.button)
            end
        end
        out[i] = { name = page.name, label = page.label, buttons = list }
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
        return Config.ServiceReports() == true
    end,
    settings = function(list)
        return #list > 0
    end,
}
local ICONS <const> = { home = "home", news = "bell", travel = "send", report = "alert", settings = "gear" }

local function rail(me, settings)
    local out = {}
    for _, entry in ipairs(book.rail) do
        if entry.button then
            if visible(entry.button, me) then
                out[#out + 1] = shown(entry.button)
            end
        elseif not OWN[entry.own] or OWN[entry.own](settings) then
            out[#out + 1] = { id = entry.own, page = entry.own ~= "travel" and entry.own or nil, label = L.ui[entry.own], icon = ICONS[entry.own] }
        end
    end
    return out
end

local function settings(me)
    local out = {}
    for _, line in ipairs(book.settings) do
        if not line.choices then
            if visible(line, me) then
                out[#out + 1] = shown(line)
            end
        elseif runs(line.resource) then
            local ok, now = pcall(function()
                return exports[line.resource][line.get](nil)
            end)
            local one = shown(line)
            one.choices = {}
            for i, choice in ipairs(line.choices) do
                one.choices[i] = choice.label
                if ok and choice.value == now then
                    one.value = i
                end
            end
            --@ An older version of the script does not have it
            if ok then
                out[#out + 1] = one
            end
        end
    end
    return out
end

local function banners()
    local out = {}
    for _, banner in ipairs(book.banners) do
        if runs(banner.resource) then
            out[#out + 1] = { id = "banner:" .. banner.index, title = banner.title, text = banner.text, tag = banner.tag, image = banner.image, scene = banner.scene, does = banner.action ~= nil }
        end
    end
    return out
end

local function events()
    local out = {}
    for _, event in ipairs(book.events) do
        if runs(event.resource) then
            out[#out + 1] = {
                id = "event:" .. event.index, label = event.label, text = event.text, icon = event.icon, times = event.times, days = event.days, before = event.before, lasts = event.lasts,
                does = event.action and event.action.kind or nil,
            }
        end
    end
    return out
end

local function news()
    local out = {}
    for _, entry in ipairs(book.news) do
        out[#out + 1] = {
            id = "news:" .. entry.index, title = entry.title, date = entry.date, tag = entry.tag, text = entry.text, image = entry.image, button = entry.action and runs(entry.resource) and entry.button or nil,
        }
    end
    return out
end

--@ Everything that depends on who the player is and on what is running
---@return table
function Buttons.parts()
    local me = Config.FrameworkMe()
    local lines = settings(me)
    return { me = me, rail = rail(me, lines), categories = categories(me), settings = lines, banners = banners(), events = events(), news = news(), battles = book.battles and book.battles.modes or nil }
end

--@ The action behind an id of the page, looked up again: what the page says is not what it is allowed to do
---@param id string
---@return table|nil action
local function find(id)
    local me = Config.FrameworkMe()
    for _, page in ipairs(book.categories) do
        for _, button in ipairs(page.buttons) do
            if button.name == id then
                return visible(button, me) and button.action or nil
            end
        end
    end
    for _, list in ipairs({ book.rail, added }) do
        for _, entry in ipairs(list) do
            if entry.button and entry.button.name == id then
                return visible(entry.button, me) and entry.button.action or nil
            end
        end
    end
    for _, line in ipairs(book.settings) do
        if line.name == id and line.action then
            return visible(line, me) and line.action or nil
        end
    end
    local kind, index = id:match("^(%a+):(%d+)$")
    local list = kind == "banner" and book.banners or kind == "event" and book.events or kind == "news" and book.news or {}
    for _, entry in ipairs(list) do
        if entry.index == tonumber(index) then
            return runs(entry.resource) and entry.action or nil
        end
    end
    if id == "battle" and book.battles then
        return runs(book.battles.action and book.battles.action.resource) and book.battles.action or nil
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
}

--@ Whether something can be pressed, and what happens then
---@param id string
---@return table|false action false when it is gone or a hook said no
---@return string|nil why
function Buttons.press(id)
    if id == "travel" then
        if not book.features.travel or not OWN.travel() then
            return false
        end
    elseif id == "rewards" and not find(id) then
        if not book.features.rewards then
            return false
        end
    elseif not find(id) then
        return false
    end
    local allowed, why = RavenHooks.allow("WillUse", id)
    if not allowed then
        return false, why
    end
    return find(id) or { kind = "own", name = id }
end

local OWNS <const> = { travel = "ServiceTravel", rewards = "ServiceRewards" }

---@param action table of Buttons.press
---@return boolean ok false when the other script failed
function Buttons.run(action)
    local ok, err = pcall(function()
        if action.kind == "own" then
            Config[OWNS[action.name]]()
        else
            DOES[action.kind](action)
        end
    end)
    if not ok then
        print(("^3raven_hub: a button could not do its work: %s^7"):format(tostring(err)))
    end
    return ok
end

---@param name string of a line of Config.Settings
---@param index integer the number of the choice
---@return boolean ok false when the other script does not allow it
function Buttons.set(name, index)
    for _, line in ipairs(book.settings) do
        local choice = line.name == name and line.choices and line.choices[index]
        if choice and runs(line.resource) then
            local ok, answer = pcall(function()
                return exports[line.resource][line.set](nil, choice.value)
            end)
            return ok and answer ~= false
        end
    end
    return false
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
    for key, value in pairs(raw) do
        copy[key] = value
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
    if book.names[button.name] or Book.RAIL[button.name] or button.name == "battle" or button.name:find(":", 1, true) then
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
