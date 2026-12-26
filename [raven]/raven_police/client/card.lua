PoliceCard = {}

--@ The identity card on the screen. It never takes the mouse, and goes away by itself

local Card, Me, Screen, Wire = PoliceCard, PoliceMe, PoliceScreen, PoliceWire

local rule <const> = Me.book.settings.card
local LOOK_MS <const> = 400

local shown = nil

---@return boolean hidden false when there was none
function Card.hide()
    if not shown then
        return false
    end
    shown = nil
    Screen.send("card", false)
    return true
end

RegisterNetEvent("raven_police:card", function(row)
    local card = Wire.card.unpack(row)
    local groups = {}
    for i = 1, #(card.groups or {}), 3 do
        groups[#groups + 1] = { tag = card.groups[i], name = card.groups[i + 1], color = card.groups[i + 2] }
    end
    card.groups = groups
    local mine = { ends = GetGameTimer() + rule.seconds * 1000, who = card.who }
    shown, card.who = mine, nil
    Screen.send("card", card)
    while shown == mine do
        Wait(LOOK_MS)
        local player = GetPlayerFromServerId(mine.who)
        local far = player == -1 or #(GetEntityCoords(GetPlayerPed(player)) - GetEntityCoords(PlayerPedId())) > rule.far
        if shown == mine and (far or GetGameTimer() >= mine.ends) then
            Card.hide()
        end
    end
end)

return Card
