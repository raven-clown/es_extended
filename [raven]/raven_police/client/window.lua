PoliceWindow = {}

--@ The window with the board of cases

local Window, Me, Keys, People, Screen, Wire = PoliceWindow, PoliceMe, PoliceKeys, PolicePeopleClient, PoliceScreen, PoliceWire

local features <const> = Me.book.features
--@ ms until a page that never came is given up
local PATIENCE <const> = 12000
--@ ms the window is waited for, after that the key asks again
local OPENING <const> = 3000

--@ opening is the GetGameTimer until when an answer opens it
local open, opening = false, 0
--@ { [token] = done } pages that are on their way
local pages, last = {}, 0

local function send(name, a, b)
    TriggerServerEvent("raven_police:op", Wire.OP[name], a, b)
end

--@ told: the server closed it
local function shut(told)
    local asked = opening > GetGameTimer()
    opening = 0
    if open then
        open = false
        SetNuiFocus(false, false)
        Screen.send("board", false)
    elseif not asked then
        return
    end
    if not told then
        send("close")
    end
end

---@return boolean opened
function Window.open()
    if open or opening > GetGameTimer() then
        shut()
        return false
    elseif not features.board or not Me.may("board") or PoliceCuffsClient.is() then
        return false
    end
    opening = GetGameTimer() + OPENING
    send("open")
    return true
end

function Window.close()
    shut()
end

---@return boolean
function Window.isOpen()
    return open
end

RegisterNetEvent("raven_police:board", function(board)
    if not board then
        shut(true)
        return
    elseif board.full then
        if not open and opening <= GetGameTimer() then
            send("close")
            return
        end
        opening = 0
    elseif not open then
        return
    end
    board.cases = board.cases and Wire.case.unpackAll(board.cases) or nil
    board.officers = board.officers and Wire.officer.unpackAll(board.officers) or nil
    board.latest = board.latest and Wire.old.unpackAll(board.latest) or nil
    for _, case in ipairs(board.cases or {}) do
        case.street = People.street(case.x, case.y)
        case.weapon = case.weapon and Config.FrameworkWeaponLabel(case.weapon) or nil
    end
    for _, row in ipairs(board.latest or {}) do
        row.street = People.street(row.x, row.y)
    end
    Screen.send("board", board)
    if not open then
        open = true
        SetNuiFocus(true, true)
    end
end)

RegisterNetEvent("raven_police:paged", function(token, page)
    local done = pages[token]
    pages[token] = nil
    if not done then
        return
    end
    if page then
        page.rows = Wire.old.unpackAll(page.rows)
        for _, row in ipairs(page.rows) do
            row.street = People.street(row.x, row.y)
        end
    end
    done(page or { failed = true })
end)

RegisterNUICallback("close", function(_, done)
    shut()
    done({})
end)

RegisterNUICallback("op", function(data, done)
    if open and Wire.OP[data.name] then
        send(data.name, data.id, data.result)
    end
    done({})
end)

RegisterNUICallback("page", function(data, done)
    if not open or not Wire.PAGE[data.name] then
        done({ failed = true })
        return
    end
    last = last + 1
    local token = last
    pages[token] = done
    TriggerServerEvent("raven_police:page", token, Wire.PAGE[data.name], type(data.options) == "table" and data.options or {})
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

RegisterNUICallback("mute", function(data, done)
    PoliceAlerts.mute(data.kind, data.on)
    done({})
end)

if features.board then
    Keys.add("board", Config.Locale.key_board, (Config.Board or {}).command, (Config.Board or {}).key, Window.open)

    Me.onChange(function()
        if not Me.may("board") then
            shut()
        end
    end)
end

AddEventHandler("raven_police:state", function(cuffed)
    if cuffed then
        shut()
    end
end)

AddEventHandler("raven_ambulance:state", function(down)
    if down then
        shut()
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)

return Window
