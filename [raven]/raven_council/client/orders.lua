CouncilOrdersMenu = {}

--@ Community service in the menu: who has it, giving it, changing it, and the history

local Menu, Wire, Rules = CouncilOrdersMenu, CouncilWire, CouncilRules
local L <const> = Config.Locale

local book <const> = CouncilBook.new(Config)
local features <const>, settings <const> = book.features, book.settings
local limits <const> = settings.service

local PREFIX <const> = "council_"
--@ What can be open, the ones on top first
local STACK <const> = {
    { "dialog", "reason" }, { "dialog", "id" }, { "list", "history" }, { "default", "sure" }, { "default", "person" }, { "default", "form" }, { "default", "near" },
    { "default", "service" }, { "default", "main" },
}

local job = nil
--@ turn goes up when everything that is still on its way came too late: the menu was closed, or the job is another one.
--@ busy is the turn a question belongs to
local turn, busy = 0, nil
local LATE <const> = {}

---@param now table|nil { name, grade, onDuty }
function Menu.job(now)
    job, turn = now, turn + 1
end

--@ Whether the menu shows it. The server looks at it again
---@param right string
---@return boolean
function Menu.may(right)
    return job ~= nil and (not settings.duty or job.onDuty ~= false) and Rules.has(settings.jobs, job.name, job.grade, right)
end

function Menu.tell(key, ...)
    Config.Hooks.Notify(select("#", ...) > 0 and L[key]:format(...) or L[key], "error", key)
end

---@param elements table[]
---@param submit fun(current: table, elements: table[], menu: table)
---@return table|nil menu
function Menu.open(name, title, elements, submit)
    local menu = Config.FrameworkMenu("default", PREFIX .. name, { title = title, align = (Config.Menu or {}).align or "top-right", elements = elements }, function(data, menu)
        submit(data.current, data.elements or elements, menu)
    end)
    if not menu then
        Menu.tell("no_menu")
    end
    return menu
end

function Menu.isOpen(name)
    return Config.FrameworkMenuOpen("default", PREFIX .. name)
end

--@ Closes everything that lies above one of them, and that one too. Without a name all of them
function Menu.close(name)
    turn = turn + 1
    for _, entry in ipairs(STACK) do
        if Config.FrameworkMenuOpen(entry[1], PREFIX .. entry[2]) then
            Config.FrameworkMenuClose(entry[1], PREFIX .. entry[2])
        end
        if entry[2] == name then
            return
        end
    end
end

--@ One question at a time, a second press on the same line does nothing until the first one is answered.
--@ What run returns is called after it, and may ask again
local function once(run)
    if busy == turn then
        return
    end
    local own = turn
    busy = own
    CreateThread(function()
        local ok, after = own == turn, LATE
        if ok then
            ok, after = pcall(run)
        end
        if busy == own then
            busy = nil
        end
        if not ok and after ~= LATE then
            error(after, 0)
        elseif ok and after then
            after()
        end
    end)
end

--@ Asks the server, only inside of once. Nothing after it runs when the page it was asked from is not open any more
---@param page string|nil
local function ask(page, name, options)
    local own = turn
    local answer = CouncilAsk.server(name, options)
    if own ~= turn or page and not Menu.isOpen(page) then
        error(LATE, 0)
    end
    return answer
end

--@ Whether the page of community service has anything for this player
---@return boolean
function Menu.any()
    return features.service and Menu.may("give") or Menu.may("see") or features.history and Menu.may("log")
end

local function dialog(name, title, submit)
    if not Config.FrameworkMenu("dialog", PREFIX .. name, { title = title }, function(data, menu)
        menu.close()
        submit(data.value)
    end) then
        Menu.tell("no_menu")
    end
end

--@ Players around, the nearest first
---@return integer[]
local function around()
    local own, me, list = GetEntityCoords(PlayerPedId()), PlayerId(), {}
    for _, player in ipairs(GetActivePlayers()) do
        local ped = player ~= me and GetPlayerPed(player) or 0
        if ped ~= 0 then
            local gap = #(GetEntityCoords(ped) - own)
            if gap <= limits.near then
                list[#list + 1] = { id = GetPlayerServerId(player), gap = gap }
            end
        end
    end
    table.sort(list, function(a, b)
        return a.gap < b.gap
    end)
    local out = {}
    for i = 1, math.min(#list, Wire.AROUND) do
        out[i] = list[i].id
    end
    return out
end

--@ How many of them could still get service
local function free(services)
    local busy, count = {}, 0
    for _, service in ipairs(services) do
        busy[service.player or 0] = true
    end
    for _, id in ipairs(around()) do
        count = count + (busy[id] and 0 or 1)
    end
    return count
end

local openService

--@ Back to the list with what is different now
local function again()
    Menu.close("service")
    openService()
end

local function form(id, name)
    local reason, places = nil, { L.give_any }
    for i, place in ipairs(settings.order) do
        places[i + 1] = settings.places[place].label
    end
    local rows = { { label = L.give_count, name = "count", type = "slider", value = limits.usual, min = limits.least, max = limits.most } }
    if #places > 2 then
        rows[2] = { label = L.give_place, name = "place", type = "slider", value = 0, options = places }
    end
    local at = #rows + 1
    rows[at] = { label = L.give_reason, name = "reason", right = L.give_none }
    rows[at + 1] = { label = L.give_send, name = "send" }

    Menu.open("form", L.give_title:format(name), rows, function(current, elements, menu)
        if current.name == "reason" or current.name == "send" and not reason then
            dialog("reason", L.ask_reason, function(value)
                local text = CouncilBook.line(value, limits.reason.most)
                if (utf8.len(text) or 0) < limits.reason.least then
                    Menu.tell("no_reason")
                    return
                end
                reason = text
                menu.setElement(at, "right", text)
                menu.refresh()
            end)
        elseif current.name == "send" then
            local picked = {}
            for _, element in ipairs(elements) do
                picked[element.name] = element.value
            end
            once(function()
                return ask("service", "give", { id, picked.count, reason, picked.place or 0 }) and again
            end)
        end
    end)
end

local function near()
    once(function()
        local ids = around()
        local people = #ids > 0 and ask("service", "near", ids)
        if people == false and #ids > 0 then
            return
        elseif not people or #people == 0 then
            Menu.tell("nobody")
            return
        end
        local rows = {}
        for i, person in ipairs(people) do
            rows[i] = { label = person[2], right = L.near_id:format(person[1]), id = person[1] }
        end
        Menu.open("near", L.near_title, rows, function(current)
            form(current.id, current.label)
        end)
    end)
end

local function byId()
    dialog("id", L.ask_id, function(value)
        local id = math.tointeger(tonumber(value))
        if not id then
            Menu.tell("no_player")
            return
        end
        once(function()
            local name = ask("service", "who", { id })
            if name then
                form(id, name)
            end
        end)
    end)
end

local function sure(service)
    Menu.open("sure", L.sure_title:format(service.name), { { label = L.sure_no, name = "no" }, { label = L.sure_yes, name = "yes" } }, function(current, _, menu)
        if current.name == "no" then
            menu.close()
            return
        end
        once(function()
            return ask("service", "cancel", { service.id }) and again
        end)
    end)
end

local function person(service)
    local place = settings.places[settings.order[service.place]]
    local rows = {
        { label = L.person_left, right = L.person_of:format(service.left, service.total), rightStyle = "strong" }, { label = L.person_reason, right = service.reason },
        { label = L.person_by, right = service.by or L.history_script },
    }
    if place then
        rows[#rows + 1] = { label = L.person_place, right = place.label }
    end
    if features.change and Menu.may("change") then
        local room = limits.most - service.left
        if room > 0 then
            rows[#rows + 1] = { label = L.person_add, name = "add", type = "slider", value = math.min(5, room), min = 1, max = room }
        end
        --@ Ending it has a line of its own
        if service.left > 1 then
            rows[#rows + 1] = { label = L.person_remove, name = "remove", type = "slider", value = math.min(5, service.left - 1), min = 1, max = service.left - 1 }
        end
    end
    if features.cancel and Menu.may("cancel") then
        rows[#rows + 1] = { label = L.person_cancel, name = "cancel" }
    end
    Menu.open("person", service.name, rows, function(current)
        if current.name == "add" or current.name == "remove" then
            once(function()
                return ask("service", "change", { service.id, current.name == "add" and current.value or -current.value }) and again
            end)
        elseif current.name == "cancel" then
            sure(service)
        end
    end)
end

local function moment(at)
    local date = Rules.date(at)
    return (L.history_date:gsub("{(%l+)}", date))
end

--@ lines are the ones that are shown already
local function history(lines)
    once(function()
        local answer = ask("service", "history", { lines and lines[#lines].id or 0 })
        if not answer then
            return
        end
        lines = lines or {}
        for _, line in ipairs(Wire.log.unpackAll(answer[1])) do
            lines[#lines + 1] = line
        end
        local rows = {}
        for i, line in ipairs(lines) do
            local kind = Wire.KINDS[line.kind]
            local what = kind and L["history_" .. kind]:format(line.count) or ""
            local by = kind == "done" and "" or line.by ~= "" and line.by or L.history_script
            rows[i] = { data = {}, cols = { moment(line.at), line.about, what, by, line.reason } }
        end
        if answer[2] then
            rows[#rows + 1] = { data = {}, cols = { ("{{%s|more}}"):format(L.history_more), "", "", "", "" } }
        end
        if not Config.FrameworkMenu("list", PREFIX .. "history", {
            title = L.history_title, head = { L.history_when, L.history_who, L.history_what, L.history_by, L.history_reason }, buttons = { 1 }, rows = rows,
        }, function(data, menu)
            if data.value == "more" then
                menu.close()
                history(lines)
            end
        end) then
            Menu.tell("no_menu")
        end
    end)
end

local RUN <const> = { near = near, id = byId, history = function()
    history()
end }

--@ The page itself, only for whoever has anything on it
---@return boolean opened
function openService()
    if not Menu.any() then
        return false
    end
    local gives, from = features.service and Menu.may("give"), Menu.isOpen("main") and "main" or nil
    once(function()
        local services = Wire.service.unpackAll(Menu.may("see") and ask(from, "list") or {})
        local rows = {}
        if gives and features.service.near then
            rows[#rows + 1] = { label = L.service_near, name = "near", right = L.service_people:format(free(services)) }
        end
        if gives and features.service.id then
            rows[#rows + 1] = { label = L.service_id, name = "id" }
        end
        if features.history and Menu.may("log") then
            rows[#rows + 1] = { label = L.service_history, name = "history" }
        end
        for _, service in ipairs(services) do
            rows[#rows + 1] = { label = service.name, right = (service.player and L.service_left or L.service_away):format(service.left), rightStyle = "strong", service = service }
        end
        Menu.open("service", L.service_title, rows, function(current)
            if current.service then
                person(current.service)
            elseif RUN[current.name] then
                RUN[current.name]()
            end
        end)
    end)
    return true
end
Menu.service = openService

return Menu
