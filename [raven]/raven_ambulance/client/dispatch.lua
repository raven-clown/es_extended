MedicWindow = {}

--@ The window of the medics, and the cards on the screen: being asked for a case, the way to it, and the place in the queue

local Window, Down, Wire, Screen, Keys = MedicWindow, MedicDownClient, MedicWire, MedicScreen, MedicKeys
local L <const> = Config.Locale

local book <const> = MedicBook.new(Config)
local features <const>, settings <const> = book.features, book.settings
local dispatch <const> = features.dispatch
local any <const> = (dispatch or features.history or features.stats or features.blacklist) and true or false
local look <const> = type(Config.Dispatch) == "table" and Config.Dispatch or {}
--@ ms between two looks at how far the case is, and until a page that never came is given up
local LOOK_MS <const>, PATIENCE <const> = 500, 8000

local medic, open, opening = false, false, false
--@ What is on the cards: the case they are asked for, the one they go to, and { place, size, waiting } of the queue
local offer, job, queue = nil, nil, nil
local looking = false
--@ { [token] = done } pages that are on their way
local pages, last = {}, 0

---@return boolean
function Window.on()
    return any
end

--@ The street of a place, only the client knows it
local function street(x, y, z)
    local hash = GetStreetNameAtCoord(x + 0.0, y + 0.0, (z or 30.0) + 0.0)
    local name = hash and hash ~= 0 and GetStreetNameFromHashKey(hash) or ""
    return name ~= "" and name or GetLabelText(GetNameOfZone(x + 0.0, y + 0.0, 30.0))
end

local function send(name, a, b)
    TriggerServerEvent("raven_ambulance:dispatch", Wire.OP[name], a, b)
end

local function meters(entry)
    return math.floor(#(GetEntityCoords(PlayerPedId()) - vector3(entry.x, entry.y, entry.z)))
end

--@ Only runs while a card is on the screen
local function watch()
    if looking then
        return
    end
    looking = true
    CreateThread(function()
        local gap, paused = nil, false
        while offer or job or queue do
            local now = IsPauseMenuActive() and true or false
            if now ~= paused then
                paused = now
                Screen.send("cardsHidden", paused)
            end
            local entry = offer or job
            local far = entry and meters(entry) or nil
            if far ~= gap then
                gap = far
                Screen.send("far", far or false)
            end
            Wait(LOOK_MS)
        end
        if paused then
            Screen.send("cardsHidden", false)
        end
        looking = false
    end)
end

--@ The texts for somebody who called the number of the medics
local function told(entry)
    entry.name = entry.name ~= "" and entry.name or L.no_name
    entry.note = entry.note or entry.service and L.note_called or nil
    return entry
end

local function cardOf(row)
    local entry = Wire.job.unpack(row)
    local zone = features.zones and MedicZones.at(settings.zones, entry.x, entry.y)
    entry.street, entry.zone, entry.meters = street(entry.x, entry.y, entry.z), zone or nil, meters(entry)
    return told(entry)
end

if dispatch then
    RegisterNetEvent("raven_ambulance:offer", function(row)
        offer = row and cardOf(row) or nil
        Screen.send("offer", offer or false)
        if offer then
            watch()
            if Config.WorkNotices.asked() then
                RavenHooks.run("OnAsked", offer.name)
            end
        end
    end)

    RegisterNetEvent("raven_ambulance:job", function(row)
        local before = job
        job = row and cardOf(row) or nil
        Screen.send("job", job or false)
        if job then
            watch()
            if not before or before.n ~= job.n then
                SetNewWaypoint(job.x + 0.0, job.y + 0.0)
            end
        end
    end)

    RegisterNetEvent("raven_ambulance:queue", function(place, size, waiting)
        queue = place and { place, size, waiting } or nil
        Screen.send("queue", queue or false)
        if queue then
            watch()
        end
    end)

    --@ What somebody who called is told, see Wire.LINES
    RegisterNetEvent("raven_ambulance:line", function(code, a, b)
        Screen.tell("line", { kind = Wire.LINES[code], a = a, b = b })
    end)

    Keys.add("take", L.key_take, function()
        if offer then
            send("take", offer.n)
        end
    end)
    Keys.add("pass", L.key_pass, function()
        if offer then
            send("pass")
        end
    end)
    if dispatch.more then
        Keys.add("more", L.key_more, function()
            if job and not offer then
                send("more")
            end
        end)
    end
end

local function shut(told)
    opening = false
    if not open then
        return
    end
    open = false
    SetNuiFocus(false, false)
    Screen.send("board", false)
    if not told then
        send("close")
    end
end

---@return boolean opened
function Window.open()
    if open then
        shut()
        return false
    elseif not any or not medic or Down.is() then
        return false
    end
    opening = true
    send("open")
    return true
end

function Window.close()
    shut()
end

RegisterNetEvent("raven_ambulance:board", function(board)
    if not board then
        shut(true)
        return
    elseif board.full then
        if not opening and not open then
            return
        end
        opening = false
    elseif not open then
        return
    end
    board.cases = board.cases and Wire.case.unpackAll(board.cases) or nil
    for _, entry in ipairs(board.cases or {}) do
        told(entry)
    end
    board.medics = board.medics and Wire.medic.unpackAll(board.medics) or nil
    local phone
    for _, case in ipairs(board.cases or {}) do
        if case.call then
            phone = phone == nil and Config.CallBack.ready() or phone or false
            case.call = phone and case.call or nil
        end
        case.street = street(case.x, case.y)
    end
    for _, person in ipairs(board.medics or {}) do
        person.state = Wire.STATES[person.state]
    end
    Screen.send("board", board)
    if not open then
        open = true
        SetNuiFocus(true, true)
    end
end)

local ROWS <const> = { history = Wire.old, stats = Wire.sum, blacklist = Wire.mark, mark = Wire.mark, unmark = Wire.mark }

RegisterNetEvent("raven_ambulance:paged", function(token, page)
    local waiting = pages[token]
    pages[token] = nil
    if not waiting then
        return
    end
    if page then
        page.rows = ROWS[waiting.name].unpackAll(page.rows)
        for _, row in ipairs(waiting.name == "history" and page.rows or {}) do
            row.how = Wire.ENDS[row.how]
        end
    end
    waiting.done(page or { failed = true })
end)

if any then
    RegisterNUICallback("close", function(_, done)
        shut()
        done({})
    end)

    RegisterNUICallback("op", function(data, done)
        if open and Wire.OP[data.name] then
            send(data.name, data.a, data.b)
        end
        done({})
    end)

    RegisterNUICallback("page", function(data, done)
        if not open or not ROWS[data.name] then
            done({ failed = true })
            return
        end
        last = last + 1
        local token = last
        pages[token] = { name = data.name, done = done }
        TriggerServerEvent("raven_ambulance:page", token, Wire.PAGE[data.name], type(data.options) == "table" and data.options or {})
        SetTimeout(PATIENCE, function()
            if pages[token] then
                pages[token] = nil
                done({ failed = true })
            end
        end)
    end)

    RegisterNUICallback("waypoint", function(data, done)
        if tonumber(data.x) and tonumber(data.y) then
            SetNewWaypoint(data.x + 0.0, data.y + 0.0)
        end
        done({})
    end)

    RegisterNUICallback("callBack", function(data, done)
        local service = settings.calls.phone.service
        if open and service and math.tointeger(data.id) then
            shut()
            Config.CallBack.call(service, math.tointeger(data.id))
        end
        done({})
    end)

    if type(look.command) == "string" and look.command ~= "" then
        RegisterCommand(look.command, function()
            Window.open()
        end, false)
        RegisterKeyMapping(look.command, L.key_dispatch, "keyboard", tostring(look.key or ""))
    end
end

--@ What the page has to know once
function Window.config()
    if not any then
        return nil
    end
    local zones = {}
    for i, zone in ipairs(features.zones and settings.zones or {}) do
        zones[i] = { label = zone.label, price = zone.price, areas = zone.areas or false }
    end
    local rule = settings.dispatch
    return {
        dispatch = dispatch or false, history = features.history ~= false, stats = features.stats ~= false, blacklist = features.blacklist ~= false, zones = zones, list = rule.list,
        pick = rule.pick, most = rule.most, side = rule.side, top = rule.top, picture = rule.picture or false,
    }
end

---@param isMedic boolean
function Window.job(isMedic)
    medic = isMedic
    if not medic then
        shut()
        offer, job, queue = nil, nil, nil
        if dispatch then
            Screen.send("cards", false)
        end
    end
end

AddEventHandler("raven_ambulance:state", function(isDown)
    if isDown then
        shut()
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)

return Window
