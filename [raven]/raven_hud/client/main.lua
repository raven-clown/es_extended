--@ One look at the player a few times a second. The vehicle has a faster loop of its own while there is one

local Page, View, Status, Car = HudPage, HudView, HudStatus, HudCar
local every <const> = Page.set.update.foot

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        View.look()
        Car.look(ped)
        if View.shown() then
            Status.look(ped)
        end
        Page.flush()
        Wait(every)
    end
end)
