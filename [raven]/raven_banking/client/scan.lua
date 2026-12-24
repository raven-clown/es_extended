BankScan = {}

--@ ATM props the game shows around the player: for /bankscan, and for Config.Strict = false

local Scan = BankScan
local REACH <const> = 60.0
local EVERY <const> = 1000

--@ { [hash of a model] = place }
local models = {}

function Scan.start(book)
    for _, place in ipairs(book.places) do
        for _, model in ipairs(place.models) do
            models[type(model) == "number" and model or GetHashKey(model)] = place
        end
    end
end

--@ Every ATM within reach: { { place, coords, entity }, ... }
local function around(reach)
    local out, here = {}, GetEntityCoords(PlayerPedId())
    for _, entity in ipairs(GetGamePool("CObject")) do
        local place = models[GetEntityModel(entity)]
        if place then
            local coords = GetEntityCoords(entity)
            if #(coords - here) <= reach then
                out[#out + 1] = { place = place, coords = coords, entity = entity }
            end
        end
    end
    return out
end

--@ The server asked for the ATMs around staff
function Scan.send()
    local flat = {}
    for _, found in ipairs(around(REACH)) do
        if #flat >= 160 then
            break
        end
        --@ A prop has its origin at its feet, players are measured from the hips
        flat[#flat + 1], flat[#flat + 2], flat[#flat + 3], flat[#flat + 4] = found.place.index, found.coords.x, found.coords.y, found.coords.z + 1.0
    end
    TriggerServerEvent("raven_banking:scanned", flat)
end

--@ Points for ATMs nobody put in the config, only the closest one at a time
---@param add fun(place: table, coords: vector3): table
---@param remove fun(point: table)
function Scan.watch(book, add, remove)
    local shown, entity = nil, nil
    CreateThread(function()
        while true do
            local best, gap = nil, nil
            for _, found in ipairs(around(10.0)) do
                local c = found.coords
                local away = #(c - GetEntityCoords(PlayerPedId()))
                if not book.near(found.place, c.x, c.y, c.z + 1.0, 2.0) and (not gap or away < gap) then
                    best, gap = found, away
                end
            end
            if (best and best.entity) ~= entity then
                if shown then
                    remove(shown)
                end
                entity = best and best.entity or nil
                shown = best and add(best.place, vector3(best.coords.x, best.coords.y, best.coords.z + 1.0)) or nil
            end
            Wait(EVERY)
        end
    end)
end

return Scan
