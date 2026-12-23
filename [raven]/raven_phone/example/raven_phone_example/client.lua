--@ An app with a web page of its own, see html/races.html

local best = 71.4

local function add()
    exports.raven_phone:addApp({
        id = "races",
        label = "Races",
        about = "What runs tonight and your best time.",
        by = "raven_phone_example",
        category = "fun",
        color = { "#ff6a5c", "#8e1838" },
        icon = "M6 21V4M6 5h12l-3 4 3 4H6",
        ui = "html/races.html",
    })
end

RegisterNUICallback("races", function(_, answer)
    answer({ best = best, tonight = { { "Docks", "21:00" }, { "Vinewood hills", "22:30" }, { "Airfield", "23:15" } } })
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() or name == "raven_phone" then
        add()
    end
end)
