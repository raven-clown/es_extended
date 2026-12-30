HubBook = {}

--@ Reads the config once: buttons, banners, events, announcements and services. What is wrong is left out and said, the rest works

local Book, Things = HubBook, RavenThings

Book.PAGES = { home = true, news = true, report = true, settings = true }
--@ The buttons beside the window that belong to the hub
Book.RAIL = { home = true, news = true, travel = true, report = true, settings = true }
Book.ICONS = {}
for name in ("home bell send alert gear shield cross scales briefcase phone id globe gift bag cart coin bill car swords flag trophy users star book map pin calendar wrench spark"):gmatch("%a+") do
    Book.ICONS[name] = true
end

local SERVICES <const>, ROUNDS <const>, ARGS <const> = 4, 8, 8

local function text(value)
    return type(value) == "string" and value ~= "" and value or nil
end

local function place(value)
    local ok, x, y, z = pcall(function()
        return value.x, value.y, value.z
    end)
    return ok and tonumber(x) and tonumber(y) and { x = x + 0.0, y = y + 0.0, z = (tonumber(z) or 0) + 0.0 } or nil
end

--@ What a button, a banner or an event does
---@param raw table
---@param say fun(text: string, ...: any)
---@return table|nil action { kind = "export", "event", "command", "waypoint" or "page", resource, ... }, nil when there is none
---@return boolean wrong true when something is written that can not work
function Book.action(raw, say)
    local kinds = {}
    for _, kind in ipairs({ "export", "event", "command", "waypoint", "page" }) do
        if raw[kind] ~= nil then
            kinds[#kinds + 1] = kind
        end
    end
    if #kinds == 0 then
        if raw.resource ~= nil and not text(raw.resource) then
            say("resource has to be a name")
            return nil, true
        end
        return nil, false
    elseif #kinds > 1 then
        say("%s and %s, only one of them can happen", kinds[1], kinds[2])
        return nil, true
    end
    local kind = kinds[1]
    local out = { kind = kind, resource = raw.resource, args = raw.args or {} }
    if raw.resource ~= nil and not text(raw.resource) or kind == "export" and not raw.resource then
        say("resource has to name the script it belongs to")
        return nil, true
    elseif type(out.args) ~= "table" or #out.args > ARGS then
        say("args has to be a list, %d at most", ARGS)
        return nil, true
    end
    if kind == "waypoint" then
        out.at = place(raw.waypoint)
        if not out.at then
            say("waypoint has to look like vector3(0.0, 0.0, 0.0)")
            return nil, true
        end
    else
        out.name = text(raw[kind])
        if not out.name then
            say("%s has to be a name", kind)
            return nil, true
        end
    end
    return out, false
end

local function icon(raw, say)
    if raw.icon == nil then
        return "spark"
    elseif not Book.ICONS[raw.icon] then
        say("there is no icon %s", tostring(raw.icon))
        return "spark"
    end
    return raw.icon
end

--@ A mistake here must not show it to everybody
local function jobsOk(raw, tell)
    if raw.jobs ~= nil and type(raw.jobs) ~= "table" then
        tell("jobs has to look like { police = 0 }")
        return false
    end
    return true
end

---@param raw table
---@param say fun(text: string, ...: any)
---@return table|nil { name, label, text, icon, jobs, resource, action }
function Book.button(raw, say)
    if type(raw) ~= "table" or not text(raw.name) then
        return say("a button needs a name")
    end
    local function tell(line, ...)
        say("%s: " .. line, raw.name, ...)
    end
    if raw.name:find(":", 1, true) then
        return tell("a name can not have a :")
    elseif not text(raw.label) then
        return tell("label is missing")
    elseif not jobsOk(raw, tell) then
        return nil
    end
    local action, wrong = Book.action(raw, tell)
    if not action then
        return not wrong and tell("it does nothing, write export, event, command, waypoint or page") or nil
    end
    return { name = raw.name, label = raw.label, text = text(raw.text), icon = icon(raw, tell), jobs = raw.jobs, resource = raw.resource, action = action }
end

local function services(raw, features, say)
    local out, seen = {}, {}
    for i, entry in ipairs(features.duty and type(raw) == "table" and raw or {}) do
        local name = type(entry) == "table" and text(entry.name)
        local jobs = {}
        for _, job in ipairs(name and Things.listOf(entry.jobs or {}) or {}) do
            jobs[#jobs + 1] = text(job)
        end
        if not name or seen[name] then
            say("duty", "%d needs a name of its own", i)
        elseif #jobs == 0 and not (text(entry.resource) and text(entry.export)) then
            say("duty", "%s needs jobs, or a resource with an export that counts", name)
        elseif #out == SERVICES then
            say("duty", "only %d fit, %s is left out", SERVICES, name)
        elseif features.duty[name] ~= false then
            seen[name] = true
            out[#out + 1] = {
                name = name, label = text(entry.label) or name, jobs = jobs, resource = text(entry.export) and text(entry.resource), export = text(entry.export),
                icon = icon(entry, function(line, ...)
                    say("duty", line, ...)
                end),
            }
        end
    end
    return out
end

local function categories(raw, features, say)
    local out, names, pages = {}, {}, {}
    for i, entry in ipairs(features.categories and type(raw) == "table" and raw or {}) do
        local name = type(entry) == "table" and text(entry.name)
        if not name or pages[name] or Book.RAIL[name] then
            say("categories", "%d needs a name of its own", i)
        else
            local page = { name = name, label = text(entry.label) or name, buttons = {} }
            pages[name] = page
            for _, one in ipairs(type(entry.buttons) == "table" and entry.buttons or {}) do
                local button = Book.button(one, function(line, ...)
                    say(name, line, ...)
                end)
                if button and names[button.name] then
                    say(name, "there is another button %s", button.name)
                elseif button then
                    names[button.name] = true
                    page.buttons[#page.buttons + 1] = button
                end
            end
            out[#out + 1] = page
        end
    end
    return out, names, pages
end

local function rail(raw, features, say)
    local out, seen = {}, {}
    for _, entry in ipairs(type(raw) == "table" and raw or { "home", "news", "travel", "report", "settings" }) do
        if type(entry) == "string" then
            if not Book.RAIL[entry] or seen[entry] then
                say("rail", "%s is not one of home, news, travel, report and settings, or is there twice", entry)
            elseif entry == "home" or features[entry] then
                out[#out + 1] = { own = entry }
            end
            seen[entry] = true
        else
            local button = Book.button(entry, function(line, ...)
                say("rail", line, ...)
            end)
            if button and not seen[button.name] and not Book.RAIL[button.name] then
                seen[button.name] = true
                out[#out + 1] = { button = button }
            elseif button then
                say("rail", "there is another button %s", button.name)
            end
        end
    end
    --@ Without it nobody finds back from another page
    if not seen.home then
        table.insert(out, 1, { own = "home" })
    end
    return out
end

local function settings(raw, features, say)
    local out, seen = {}, {}
    local function add(line)
        if line and seen[line.name] then
            say("settings", "there is another line %s", line.name)
        elseif line then
            seen[line.name] = true
            out[#out + 1] = line
        end
    end
    for _, entry in ipairs(features.settings and type(raw) == "table" and raw or {}) do
        local function tell(line, ...)
            say("settings", line, ...)
        end
        if type(entry) == "table" and entry.choices ~= nil then
            local choices = {}
            for _, choice in ipairs(type(entry.choices) == "table" and entry.choices or {}) do
                if type(choice) == "table" and choice.value ~= nil and text(choice.label) then
                    choices[#choices + 1] = { value = choice.value, label = choice.label }
                end
            end
            if not text(entry.name) or not text(entry.label) or not text(entry.resource) or not text(entry.get) or not text(entry.set) or #choices < 2 then
                tell("%s needs label, resource, get, set and two choices with value and label", tostring(entry.name))
            elseif jobsOk(entry, function(line)
                tell("%s: " .. line, entry.name)
            end) then
                add({ name = entry.name, label = entry.label, text = text(entry.text), icon = icon(entry, tell), jobs = entry.jobs, resource = entry.resource, get = entry.get, set = entry.set, choices = choices })
            end
        else
            add(Book.button(entry, tell))
        end
    end
    return out
end

local function banners(raw, features, say)
    local out = {}
    for i, entry in ipairs(features.banners and type(raw) == "table" and raw or {}) do
        local function tell(line, ...)
            say("banner " .. i, line, ...)
        end
        if type(entry) ~= "table" then
            tell("has to be a table")
        else
            local action, wrong = Book.action(entry, tell)
            if not wrong and jobsOk(entry, tell) then
                out[#out + 1] = {
                    index = i, title = text(entry.title), text = text(entry.text), tag = text(entry.tag), image = text(entry.image), scene = text(entry.scene) or "city", jobs = entry.jobs, resource = entry.resource, action = action,
                }
            end
        end
    end
    return out
end

local function rounds(entry, tell)
    local times, days = {}, nil
    for _, clock in ipairs(Things.listOf(entry.times or {})) do
        local at = Things.clockOf(clock)
        if not at or at == 1440 then
            return tell("%s is no time, write \"18:00\"", tostring(clock))
        end
        times[#times + 1] = at
    end
    if #times == 0 or #times > ROUNDS then
        return tell("needs one to %d times", ROUNDS)
    end
    table.sort(times)
    if entry.days ~= nil then
        days = {}
        for _, day in ipairs(Things.listOf(entry.days)) do
            if not Things.DAYS[day] then
                return tell("%s is no day, write mon, tue, wed, thu, fri, sat or sun", tostring(day))
            end
            --@ 0 is Monday
            days[#days + 1] = (Things.DAYS[day] - 2) % 7
        end
    end
    return times, days
end

local function events(raw, features, say)
    local out = {}
    for i, entry in ipairs(features.events and type(raw) == "table" and raw or {}) do
        local function tell(line, ...)
            say("event " .. i, line, ...)
        end
        if type(entry) ~= "table" or not text(entry.label) then
            tell("needs a label")
        else
            local times, days = rounds(entry, tell)
            local action, wrong = Book.action(entry, tell)
            local before, lasts = Things.whole(entry.before or 10, 0, 1440), Things.whole(entry.lasts or 30, 1, 1440)
            if not before or not lasts then
                tell("before and lasts are minutes, up to 1440")
            elseif times and not wrong and jobsOk(entry, tell) then
                out[#out + 1] = {
                    index = i, label = entry.label, text = text(entry.text), icon = icon(entry, tell), times = times, days = days, before = before, lasts = lasts, jobs = entry.jobs, resource = entry.resource, action = action,
                }
            end
        end
    end
    return out
end

local function battles(raw, features, say)
    if not features.events or not features.events.battles then
        return nil
    end
    raw = type(raw) == "table" and raw or {}
    local function tell(line, ...)
        say("battles", line, ...)
    end
    local out = { most = Things.whole(raw.most or ROUNDS, 1, ROUNDS), modes = {}, action = Book.action(type(raw.join) == "table" and raw.join or {}, tell) }
    if not out.most then
        tell("most has to be from 1 to %d", ROUNDS)
        out.most = ROUNDS
    end
    for name, mode in pairs(type(raw.modes) == "table" and raw.modes or {}) do
        if type(mode) == "table" then
            out.modes[name] = { label = text(mode.label) or tostring(name), text = text(mode.text), icon = icon(mode, tell) }
        end
    end
    return out
end

local function news(raw, features, say)
    local out = {}
    for i, entry in ipairs(features.news and type(raw) == "table" and raw or {}) do
        local function tell(line, ...)
            say("news " .. i, line, ...)
        end
        if type(entry) ~= "table" or not text(entry.title) then
            tell("needs a title")
        else
            local action, wrong = Book.action(entry, tell)
            if not wrong and jobsOk(entry, tell) then
                out[#out + 1] = {
                    index = i, title = entry.title, date = text(entry.date), tag = text(entry.tag), text = text(entry.text), image = text(entry.image), button = text(entry.button), jobs = entry.jobs, resource = entry.resource,
                    action = text(entry.button) and action or nil,
                }
            end
        end
    end
    return out
end

--@ A page that a button names has to be there
local function check(book, say)
    --@ Without the pages with buttons nobody can tell a wrong name from one that is switched off
    if not book.features.categories then
        return
    end
    local function look(where, action)
        if action and action.kind == "page" and not Book.PAGES[action.name] and not book.pages[action.name] then
            say(where, "there is no page %s", action.name)
        end
    end
    for _, page in ipairs(book.categories) do
        for _, button in ipairs(page.buttons) do
            look(button.name, button.action)
        end
    end
    for _, entry in ipairs(book.rail) do
        look(entry.button and entry.button.name, entry.button and entry.button.action)
    end
    for _, line in ipairs(book.settings) do
        look(line.name, line.action)
    end
    for _, list in ipairs({ book.banners, book.events, book.news }) do
        for _, entry in ipairs(list) do
            look(entry.title or entry.label or "banner " .. entry.index, entry.action)
        end
    end
    look("battles", book.battles and book.battles.action)
end

---@param config table the global Config
---@param say fun(what: string, text: string)|nil
function Book.new(config, say)
    local function tell(what, line, ...)
        if say then
            say(what, select("#", ...) > 0 and line:format(...) or line)
        end
    end
    local features = HubFeatures.read(config.Features, function(line, ...)
        tell("features", line, ...)
    end)
    local self = { features = features }
    self.services = services(config.Duty, features, tell)
    self.categories, self.names, self.pages = categories(config.Categories, features, tell)
    self.rail = rail(config.Rail, features, tell)
    self.settings = settings(config.Settings, features, tell)
    self.banners = banners(config.Banners, features, tell)
    self.events = events(config.Schedule, features, tell)
    self.battles = battles(config.Battles, features, tell)
    self.news = news(config.News, features, tell)
    check(self, tell)
    return self
end

return Book
