--@ An app without a web page. The phone asks for a page, this script answers with rows, the phone draws them

local PLACES <const> = {
    { name = "Central hospital", price = 180, at = vector3(298.6, -584.5, 43.3) },
    { name = "Vespucci beach", price = 260, at = vector3(-1183.6, -1510.4, 4.4) },
    { name = "Airport", price = 420, at = vector3(-1037.7, -2737.9, 20.2) },
}

local rides = {}

local function home(playerId)
    local here = GetEntityCoords(GetPlayerPed(playerId))
    local rows = { { head = true, title = "Where to" } }
    for i, place in ipairs(PLACES) do
        rows[#rows + 1] = {
            title = place.name, text = ("%.1f km away"):format(#(here - place.at) / 1000), value = ("$%d"):format(place.price),
            action = "ride", data = i, confirm = ("A ride to %s for $%d?"):format(place.name, place.price),
        }
    end
    rows[#rows + 1] = { title = "Tell the driver something", action = "note", ask = { label = "What should the driver know?", most = 80 } }
    rows[#rows + 1] = { title = "Your rides", page = "past" }
    return { title = "Taxi", text = "The nearest driver sees it first.", rows = rows }
end

local function past(playerId)
    local rows = {}
    for i, ride in ipairs(rides[playerId] or {}) do
        rows[i] = { title = ride.name, text = os.date("%H:%M", ride.at), value = ("$%d"):format(ride.price), tone = "quiet" }
    end
    return { title = "Your rides", text = #rows == 0 and "You have not gone anywhere yet." or nil, rows = rows }
end

local function add()
    exports.raven_phone:addApp({
        id = "taxi",
        label = "Taxi",
        about = "A ride to where you are, with the price before you get in.",
        by = "raven_phone_example",
        category = "city",
        color = { "#ffc93c", "#c77d00" },
        icon = "M4 16v-4l2-5h12l2 5v4zM4 12h16M6.5 16v2M17.5 16v2M9.5 7V4.5h5V7",
        --@ jobs = { taxi = 0 } would show it to taxi drivers only

        page = function(playerId, name)
            return name == "past" and past(playerId) or home(playerId)
        end,

        --@ data comes from the player. Look it up, never trust it
        action = function(playerId, name, data, input)
            if name == "note" then
                return { say = "The driver will read it" }
            end
            local place = name == "ride" and PLACES[data]
            if not place then
                return { say = "Nobody drives there", tone = "bad" }
            end
            rides[playerId] = rides[playerId] or {}
            table.insert(rides[playerId], 1, { name = place.name, price = place.price, at = os.time() })
            exports.raven_phone:notify(playerId, { app = "taxi", title = "A driver is on the way", text = place.name, page = "past" })
            return { say = "A driver is on the way" }
        end,
    })
end

--@ Again when raven_phone restarts
AddEventHandler("onResourceStart", function(name)
    if name == GetCurrentResourceName() or name == "raven_phone" then
        add()
    end
end)

AddEventHandler("playerDropped", function()
    rides[source] = nil
end)
