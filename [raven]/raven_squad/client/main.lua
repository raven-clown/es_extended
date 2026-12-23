local book = SquadBook.read(Config)
local board = SquadBoard.new()

local function isShown(id)
    return Config.ShowSelf or id ~= GetPlayerServerId(PlayerId())
end

local function draw(ids)
    for i = 1, #ids do
        local id = ids[i]
        if isShown(id) then
            Blips.set(id, board.best(id))
        end
    end
end

--@ extra = { number of the squad it looks like, label, color, name }, for a squad a script made
RegisterNetEvent("raven_squad:show", function(number, extra)
    local squad = book.list[extra and extra[1] or number]
    if not squad then
        return
    end
    if extra then
        squad = SquadBook.like(squad, extra[4], number, { label = extra[2], color = extra[3] })
    end
    draw(board.show(number, squad))
end)

RegisterNetEvent("raven_squad:hide", function(number)
    draw(board.hide(number))
end)

--@ names = { id, name, id, name } of members who are new here or got another name
RegisterNetEvent("raven_squad:move", function(number, bytes, whole, names)
    draw(board.move(number, SquadWire.unpack(bytes), whole == true, names or nil))
end)

--@ Everyone on the map right now, { { id, name, squad, label, coords, kind, dead } }
exports("getMembers", function()
    local out = {}
    for _, id in ipairs(board.players()) do
        if isShown(id) then
            local squad, record, name = board.best(id)
            out[#out + 1] = {
                id = id, name = name, squad = squad.name, label = squad.label,
                coords = vector3(record.x, record.y, record.z), kind = record.kind, dead = record.dead,
            }
        end
    end
    return out
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        Blips.clear()
    end
end)

TriggerServerEvent("raven_squad:ready")
