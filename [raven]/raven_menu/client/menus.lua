Menus = {}

local OWN <const> = GetCurrentResourceName()
--@ One press that arrives twice does not buy twice
local ENTER_MS <const> = 150

local settings = RavenMenuSettings.read(Config)
local stack = RavenStack.new()
local text = RavenRows.text
local focused, entered = false, -ENTER_MS

Menus.settings = settings

--@ A field and a table need the mouse and the keyboard, rows only the keys of the game
local function wantsFocus()
    local top = stack:top()
    return top ~= nil and top.type ~= "default" and MenuPage.isReady()
end

--@ Given back a moment later, so one field after another keeps the cursor where it is
local function focus()
    if wantsFocus() then
        if not focused then
            focused = true
            SetNuiFocus(true, true)
        end
    elseif focused then
        SetTimeout(0, function()
            if focused and not wantsFocus() then
                focused = false
                SetNuiFocus(false, false)
            end
        end)
    end
end

local function about(menu)
    return { type = menu.type, namespace = menu.namespace, name = menu.name }
end

local function cells(list)
    local out = {}
    for i = 1, type(list) == "table" and #list or 0 do
        out[i] = text(list[i])
    end
    return out
end

local function tableRows(data)
    local out = {}
    for i = 1, type(data.rows) == "table" and #data.rows or 0 do
        local row = data.rows[i]
        out[i] = cells(type(row) == "table" and row.cols or nil)
    end
    return out
end

--@ The columns a script allows buttons in, nil when it did not say so and all of them may have some. What is no column counts for none
local function buttonsOf(data)
    if data.buttons == nil then
        return nil
    end
    local given, out = type(data.buttons) == "table" and data.buttons or { data.buttons }, {}
    for _, column in pairs(given) do
        out[#out + 1] = math.tointeger(column)
    end
    return out
end

--@ Everything the page needs to draw a menu from nothing
local function show(menu)
    local look = menu.look
    local message = { action = "open", id = menu.id, kind = menu.type, title = text(look.title), align = look.align, width = look.width, shown = look.rows }
    --@ A script that closes a menu and opens it again gets the same window, not a new one
    message.key = ("%s/%s"):format(menu.namespace, menu.name)
    if menu.type == "default" then
        message.rows, message.at, message.keys = menu.rows.sent, menu.rows.at, MenuPage.keys(settings)
    elseif menu.type == "dialog" then
        message.big = menu.data.type == "big"
        message.value = menu.data.value ~= nil and text(menu.data.value) or nil
    else
        message.head, message.rows, message.turn, message.buttons = cells(menu.data.head), menu.cells, menu.turn, buttonsOf(menu.data)
    end
    MenuPage.send(message)
end

local function read(menu, data)
    menu.data = data
    menu.look = RavenMenuSettings.look(settings, menu.type, menu.namespace, menu.name, data)
end

--@ Asking the framework copies the whole menu, so a value that is turned uses the one from before with the rows of now
local function handle(menu, quick)
    if not quick or not menu.handle then
        menu.handle = Config.FrameworkMenu(menu.type, menu.namespace, menu.name)
    end
    if quick and menu.handle and type(menu.handle.data) == "table" then
        menu.handle.data.elements = menu.rows.elements
    end
    return menu.handle
end

--@ A hook may have added or moved rows, the framework only knows the ones of the script
local function write(menu, writes)
    local target = #writes > 0 and handle(menu, true)
    if target then
        for i = 1, #writes do
            local place = menu.places[menu.rows.elements[writes[i][1]]]
            if place then
                pcall(target.setElement, place, writes[i][2], writes[i][3])
            end
        end
    end
end

--@ Marks of the script that did not count. Left alone they would move the choice at the next refresh
local function unmark(menu, writes)
    local off = {}
    for i = 1, #writes do
        if writes[i][3] == false then
            off[#off + 1] = writes[i]
        end
    end
    write(menu, off)
end

--@ The hook sees what the script handed over, every time it does
---@return table|nil places Which row of the script each one is, nil when the hook refuses the menu
local function hooked(menu, data)
    local places = {}
    if menu.type == "default" and type(data.elements) == "table" then
        for i = 1, #data.elements do
            if type(data.elements[i]) ~= "table" then
                data.elements[i] = { label = data.elements[i] }
            end
            places[data.elements[i]] = i
        end
    end
    return RavenHooks.allow("WillOpen", about(menu), data) and places or nil
end

local function open(menu)
    if menu.type == "default" then
        local writes
        menu.rows, writes = RavenRows.new(menu.data, settings.features.wrap ~= false)
        unmark(menu, writes)
    elseif menu.type == "list" then
        menu.cells, menu.turn = tableRows(menu.data), 1
    end
    stack:push(menu)
    show(menu)
    focus()
    RavenHooks.run("Opened", about(menu))
end

local function sameCells(a, b)
    if not a or #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end

--@ The same menu again with other data. Only what is different goes to the page
local function refresh(menu, data)
    local title, value = text(menu.look.title), menu.data.value
    read(menu, data)
    local message = { action = "refresh", id = menu.id }
    local changed = false
    if text(menu.look.title) ~= title then
        message.title, changed = text(menu.look.title), true
    end
    if menu.type == "default" then
        local change, writes = menu.rows:refresh(data)
        unmark(menu, writes)
        if change then
            message.count, message.at, message.rows, changed = change.count, change.at, change.rows, true
        end
    elseif menu.type == "dialog" then
        if data.value ~= value and data.value ~= nil then
            message.value, changed = text(data.value), true
        end
    else
        local before, rows = menu.cells, {}
        menu.cells = tableRows(data)
        for i = 1, #menu.cells do
            if not sameCells(before[i], menu.cells[i]) then
                rows[#rows + 1] = { i, menu.cells[i] }
            end
        end
        --@ A click that was on its way belongs to the old rows
        menu.turn = menu.turn + 1
        message.count, message.rows, message.turn, message.head, changed = #menu.cells, rows, menu.turn, cells(data.head), true
        message.buttons = buttonsOf(data)
    end
    if changed then
        MenuPage.send(message)
    end
end

local function drop(menu)
    if stack:remove(menu) then
        MenuPage.send({ action = "close", id = menu.id })
        focus()
        RavenHooks.run("Closed", about(menu))
    end
end

--@ Opening a menu twice and refreshing it look the same from here, but only the first writes it down once more.
--@ In front it makes no difference, so the framework is only asked about a menu that lies below another one
local function openedAgain(menu)
    if stack:top() == menu then
        return false
    end
    local count = 0
    for _, one in pairs(Config.FrameworkMenus() or {}) do
        if one.type == menu.type and one.namespace == menu.namespace and one.name == menu.name then
            count = count + 1
        end
    end
    local known = menu.count or 1
    menu.count = count
    return count > known
end

local function opener(kind)
    return function(namespace, name, data)
        data = type(data) == "table" and data or {}
        local menu = stack:find(kind, namespace, name)
        local count
        if menu and openedAgain(menu) then
            count = menu.count
            drop(menu)
            menu = nil
        end
        local mine = menu or { type = kind, namespace = namespace, name = name, count = count }
        if not menu then
            --@ A script that waited for something may refresh a menu that is closed by now
            mine.handle = Config.FrameworkMenu(kind, namespace, name)
            if not mine.handle then
                return
            end
        end
        local places = hooked(mine, data)
        if not places then
            --@ A moment later, so the script has its menu in hand before it is closed
            SetTimeout(0, function()
                Config.FrameworkClose(kind, namespace, name)
            end)
            return
        end
        mine.places = places
        if menu then
            return refresh(menu, data)
        end
        read(mine, data)
        open(mine)
    end
end

local function closer(kind)
    return function(namespace, name)
        local menu = stack:find(kind, namespace, name)
        if menu then
            drop(menu)
        end
    end
end

local function answer(menu, what, data, quick)
    local target = handle(menu, quick)
    if not target then
        return drop(menu)
    end
    if target[what] then
        data._namespace, data._name = menu.namespace, menu.name
        target[what](data, target)
    end
end

local function rowData(menu)
    return { current = menu.rows:current(), elements = menu.rows.elements }
end

local function moved(menu, writes, message, sound, held)
    message.id, message.quick = menu.id, held or nil
    MenuPage.send(message)
    MenuPage.play(settings, sound, held)
    write(menu, writes)
    answer(menu, "change", rowData(menu), true)
    return true
end

local function step(by)
    return function(menu, held)
        local writes = menu.rows:step(by, held)
        return writes ~= nil and moved(menu, writes, { action = "move", at = menu.rows.at }, "move", held)
    end
end

local function turn(by)
    return function(menu, held)
        local writes = menu.rows:turn(by)
        return writes ~= nil and moved(menu, writes, { action = "turn", at = menu.rows.at, row = menu.rows:row(), by = by }, "turn", held)
    end
end

local PRESS <const> = {
    up = step(-1),
    down = step(1),
    left = turn(-1),
    right = turn(1),
    enter = function(menu)
        local now = GetGameTimer()
        if not menu.rows:current() or now - entered < ENTER_MS then
            return false
        end
        entered = now
        MenuPage.send({ action = "press", id = menu.id })
        MenuPage.play(settings, "enter")
        answer(menu, "submit", rowData(menu))
        return true
    end,
    back = function(menu)
        MenuPage.play(settings, "back")
        answer(menu, "cancel", {})
        return true
    end,
}

--@ The menu that listens to the keys of the game, nil while there is none, nobody sees it yet, or a field or a table is in front
function Menus.listening()
    local top = stack:top()
    return top and top.type == "default" and MenuPage.isReady() and top or nil
end

---@param name string "up", "down", "left", "right", "enter" or "back"
---@param held? boolean
---@return boolean done false when there was nothing to do
function Menus.press(name, held)
    local menu, act = Menus.listening(), PRESS[name]
    return menu ~= nil and act ~= nil and act(menu, held) or false
end

--@ The key that closed a window would open the pause menu
local function holdPause()
    CreateThread(function()
        local stop = GetGameTimer() + 350
        while GetGameTimer() < stop do
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
    end)
end

--@ An answer for a menu that is not in front any more is too late
local function windowOf(data, kind)
    local top = stack:top()
    return type(data) == "table" and top and top.id == data.id and top.type == kind and top or nil
end

--@ What a script gets from a field: everything it handed over, with the text in it
local function typed(menu, value)
    local out = {}
    for key, mine in pairs(menu.data) do
        out[key] = mine
    end
    out.value = value
    return out
end

RegisterNUICallback("submit", function(data, cb)
    local menu = windowOf(data, "dialog")
    if not menu then
        return cb({})
    end
    local ok, value = RavenAnswers.typed(data.value, settings.features.numbers)
    if not ok then
        cb({ refused = "bad_number" })
        return MenuPage.play(settings, "refuse")
    end
    cb({})
    MenuPage.play(settings, "enter")
    answer(menu, "submit", typed(menu, value))
end)

RegisterNUICallback("change", function(data, cb)
    cb({})
    local menu = windowOf(data, "dialog")
    if menu then
        answer(menu, "change", typed(menu, data.value))
    end
end)

RegisterNUICallback("button", function(data, cb)
    cb({})
    local menu = windowOf(data, "list")
    if not menu or data.turn ~= menu.turn then
        return
    end
    local row = type(menu.data.rows) == "table" and menu.data.rows[data.row]
    if type(row) == "table" then
        MenuPage.play(settings, "enter")
        answer(menu, "submit", { data = row.data, value = RavenAnswers.pressed(data.value) })
    end
end)

RegisterNUICallback("cancel", function(data, cb)
    cb({})
    local menu = windowOf(data, "dialog") or windowOf(data, "list")
    if menu then
        holdPause()
        MenuPage.play(settings, "back")
        answer(menu, "cancel", menu.type == "dialog" and typed(menu, data.value) or {})
    end
end)

MenuPage.onReady(settings, function()
    for i = 1, #stack.list do
        show(stack.list[i])
    end
    focus()
end)

for i = 1, #RavenMenuSettings.KINDS do
    local kind = RavenMenuSettings.KINDS[i]
    if settings.features[kind] then
        Config.FrameworkRegister(kind, opener(kind), closer(kind))
    end
end

--@ The framework knows who opened which menu
---@param resource string|nil nil closes all of them
local function closeOf(resource)
    if not stack:top() then
        return
    end
    local mine = {}
    for _, menu in pairs(Config.FrameworkMenus() or {}) do
        if (not resource or menu.resourceName == resource) and stack:find(menu.type, menu.namespace, menu.name) then
            mine[#mine + 1] = { menu.type, menu.namespace, menu.name }
        end
    end
    for i = #mine, 1, -1 do
        --@ Its own functions are gone with it, so the framework may fail in the middle
        pcall(Config.FrameworkClose, mine[i][1], mine[i][2], mine[i][3])
        local left = stack:find(mine[i][1], mine[i][2], mine[i][3])
        if left then
            drop(left)
        end
    end
end

--@ A script that stops can not close its menus itself
AddEventHandler("onClientResourceStop", closeOf)

RegisterNetEvent(Config.EventRoute and Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    closeOf(nil)
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        closeOf(nil)
        if focused then
            SetNuiFocus(false, false)
        end
    end
end)

---@param kind? string "default", "dialog" or "list", any of them without it
exports("isOpen", function(kind)
    for i = 1, #stack.list do
        if not kind or stack.list[i].type == kind then
            return true
        end
    end
    return false
end)

--@ { type, namespace, name } of the menu in front, nil without one
exports("getOpen", function()
    local top = stack:top()
    return top and about(top) or nil
end)

--@ What the keys do, for a script with controls of its own
exports("press", function(name)
    return Menus.press(name)
end)
