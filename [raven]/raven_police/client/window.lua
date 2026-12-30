PoliceWindow = {}

--@ The window with the cases, the charges, the prisoners and the records

local Window, Me, Keys, People, Screen, Wire = PoliceWindow, PoliceMe, PoliceKeys, PolicePeopleClient, PoliceScreen, PoliceWire

local features <const>, settings <const> = Me.book.features, Me.book.settings
--@ ms between two looks at who stands close, only while the page for charges is there
local NEAR_MS <const> = 1500
--@ People the server is asked about at once
local NEAR_MOST <const> = 10
--@ ms until a page that never came is given up
local PATIENCE <const> = 12000
--@ ms the window is waited for, after that the key asks again
local OPENING <const> = 3000

--@ opening is the GetGameTimer until when an answer opens it
local open, opening = false, 0
--@ { [token] = done } pages that are on their way
local pages, last = {}, 0
--@ Whether the page for charges is there, and what it knows about who stands close
local watching, around = nil, nil

--@ Whether there is a page in it for the own rank
---@return boolean
function Window.may()
    return features.board and Me.may("board") or features.charge and Me.may("charge") or features.records and Me.may("records")
        or features.jail and #settings.places > 0 and (Me.may("charge") or Me.may("release")) or false
end

local function send(name, a, b)
    TriggerServerEvent("raven_police:op", Wire.OP[name], a, b)
end

--@ told: the server closed it
local function shut(told)
    local asked = opening > GetGameTimer()
    opening = 0
    if open then
        open, watching = false, nil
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
    elseif not Window.may() or PoliceCuffsClient.is() or PoliceJailClient.is() then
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
    local phone
    for _, case in ipairs(board.cases or {}) do
        if case.call then
            phone = phone == nil and Config.CallBack.ready() or phone or false
            case.call = phone and (settings.kinds[case.kind] or {}).service or nil
        end
        case.street = People.street(case.x, case.y)
        case.weapon = case.weapon and Config.FrameworkWeaponLabel(case.weapon) or nil
    end
    for _, row in ipairs(board.latest or {}) do
        row.street = People.street(row.x, row.y)
    end
    if board.me then
        local me = { id = board.me[1] }
        for i, name in ipairs(Wire.FLAGS) do
            me[name] = board.me[i + 1] == true
        end
        board.me = me
    end
    Screen.send("board", board)
    if not open then
        open = true
        SetNuiFocus(true, true)
    end
end)

--@ How the rows of each page travel
local ROWS <const> = { history = Wire.old, suspects = Wire.suspect, prisoners = Wire.prisoner, people = Wire.found, person = Wire.record }

RegisterNetEvent("raven_police:paged", function(token, page)
    local asked = pages[token]
    pages[token] = nil
    if not asked then
        return
    end
    if page and ROWS[asked.name] then
        page.rows = ROWS[asked.name].unpackAll(page.rows)
        page.wanted = page.wanted and Wire.wanted.unpackAll(page.wanted) or nil
        for _, row in ipairs(asked.name == "history" and page.rows or {}) do
            row.street = People.street(row.x, row.y)
        end
    end
    asked.done(page or { failed = true })
end)

--@ Tells the page who stands close, when somebody came, went or got handcuffs. The server measures it again and says who they are
local function watch()
    local mine = {}
    watching, around = mine, nil
    CreateThread(function()
        while watching == mine do
            local own, me, found = GetEntityCoords(PlayerPedId()), PlayerId(), {}
            for _, player in ipairs(GetActivePlayers()) do
                local ped = player ~= me and GetPlayerPed(player) or 0
                local gap = ped ~= 0 and #(GetEntityCoords(ped) - own) or math.huge
                if gap <= settings.charge.distance then
                    found[#found + 1] = { id = GetPlayerServerId(player), gap = gap }
                end
            end
            table.sort(found, function(a, b)
                return a.gap < b.gap
            end)
            local ids, key = {}, {}
            for i = 1, math.min(#found, NEAR_MOST) do
                ids[i] = found[i].id
            end
            table.sort(ids)
            for i, id in ipairs(ids) do
                key[i] = id .. (People.cuffed(id) and "c" or "")
            end
            local now = table.concat(key, ",")
            if now ~= around then
                around = now
                Screen.send("near", table.concat(ids, ","))
            end
            Wait(NEAR_MS)
        end
    end)
end

RegisterNUICallback("near", function(data, done)
    watching = nil
    if open and data.on == true and features.charge then
        watch()
    end
    done({})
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
    pages[token] = { name = data.name, done = done }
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

RegisterNUICallback("callBack", function(data, done)
    if open and type(data.service) == "string" and math.tointeger(data.id) then
        shut()
        Config.CallBack.call(data.service, math.tointeger(data.id))
    end
    done({})
end)

RegisterNUICallback("mute", function(data, done)
    done({ kept = PoliceAlerts.mute(data.kind, data.on) })
end)

--@ The charges with a star, by their code. Kept on this computer
local STARS <const> = "raven_police_stars"
local stars = {}
for code in (GetResourceKvpString(STARS) or ""):gmatch("[^\n]+") do
    stars[code] = true
end

---@return integer[] places in Config.Charges
function Window.stars()
    local out = {}
    for i, charge in ipairs(settings.charges) do
        if stars[charge.code] then
            out[#out + 1] = i
        end
    end
    return out
end

RegisterNUICallback("star", function(data, done)
    local charge = settings.charges[math.tointeger(data.charge) or 0]
    if charge then
        stars[charge.code] = data.on == true or nil
        local list = {}
        for code in pairs(stars) do
            list[#list + 1] = code
        end
        SetResourceKvp(STARS, table.concat(list, "\n"))
    end
    done({})
end)

if features.board or features.charge or features.jail or features.records then
    Keys.add("board", Config.Locale.key_board, (Config.Board or {}).command, (Config.Board or {}).key, Window.open)

    Me.onChange(function()
        if not Window.may() then
            shut()
        end
    end)
end

for _, name in ipairs({ "raven_police:state", "raven_police:prisoner" }) do
    AddEventHandler(name, function(on)
        if on then
            shut()
        end
    end)
end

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
