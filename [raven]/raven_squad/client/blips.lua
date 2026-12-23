Blips = {}

--@ One blip for each player, moved smoothly to where the server says they are

local SHOWS <const> = { both = 2, map = 3, radar = 5 }
local NEAR_MS <const> = 500

--@ [playerId] = { blip, squad, record, x, y, z, turns, from = { x, y, z }, since, lasts, near }. since is set while it moves
local shown = {}
local step <const> = tonumber(Config.Smooth)
local face

--@ The game cuts a text after 99 bytes, a tag that is cut open would show
local function short(value, most)
    if #value <= most then
        return value
    end
    while most > 0 and (value:byte(most + 1) or 0) & 0xC0 == 0x80 do
        most = most - 1
    end
    return value:sub(1, most)
end

local function text(squad, name, playerId)
    local words = { label = squad.label, name = name or "", id = tostring(playerId) }
    local format = squad.showName and Config.Text or Config.TextWithoutName
    --@ ~ and < start codes of the game for color, size and pictures
    local out = format:gsub("{(%w+)}", words):gsub("[~<>]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if Config.Font then
        if not face then
            RegisterFontFile(Config.Font.file)
            RegisterFontId(Config.Font.name)
            face = "<font face='" .. Config.Font.name .. "'>%s</font>"
        end
        --@ Not with format, a name can have a % in it
        local cut = short(out, 99 - #face + 2)
        return (face:gsub("%%s", function() return cut end))
    end
    return short(out, 99)
end

local function dress(blip, squad, record, name)
    local look = record.dead and squad.dead or squad.blip
    SetBlipSprite(blip, record.dead and look.sprite or look.sprites[record.kind] or look.sprites.default or 1)
    SetBlipScale(blip, look.scale + 0.0)
    SetBlipColour(blip, look.color)
    SetBlipAlpha(blip, look.alpha)
    SetBlipDisplay(blip, SHOWS[look.show])
    SetBlipAsShortRange(blip, look.shortRange == true)
    SetBlipFlashes(blip, look.flash == true)
    ShowHeadingIndicatorOnBlip(blip, look.heading == "arrow")
    SetBlipShowCone(blip, look.heading == "cone")
    if Config.Category then
        SetBlipCategory(blip, Config.Category)
    end
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName(text(squad, name, record.id))
    EndTextCommandSetBlipName(blip)
    RavenHooks.run("OnBlip", blip, { id = record.id, name = name, squad = squad.name, kind = record.kind, dead = record.dead })
end

local function put(entry, x, y, z)
    entry.x, entry.y, entry.z = x, y, z
    SetBlipCoords(entry.blip, x, y, z)
end

local function turn(entry, heading)
    if entry.turns then
        SetBlipRotation(entry.blip, math.floor(heading + 0.5) % 360)
    elseif entry.turned then
        SetBlipRotation(entry.blip, 0)
    end
    entry.turned = entry.turns
end

--@ Towards the place the server sent last
local function go(entry, now, ms)
    local to = entry.record
    turn(entry, to.heading)
    local x, y, z = to.x - entry.x, to.y - entry.y, to.z - entry.z
    if not step or x * x + y * y + z * z > Config.JumpDistance ^ 2 then
        entry.since = nil
        put(entry, to.x, to.y, to.z)
    else
        entry.from = { x = entry.x, y = entry.y, z = entry.z }
        entry.since, entry.lasts = now, ms
    end
end

function Blips.remove(playerId)
    local entry = shown[playerId]
    if entry then
        RemoveBlip(entry.blip)
        shown[playerId] = nil
    end
end

---@param squad table? nil takes the blip away
function Blips.set(playerId, squad, record, name)
    if not squad then
        return Blips.remove(playerId)
    end
    local entry = shown[playerId]
    if not entry then
        entry = { blip = AddBlipForCoord(record.x, record.y, record.z), x = record.x, y = record.y, z = record.z }
        shown[playerId] = entry
    end
    local look = record.dead and squad.dead or squad.blip
    if entry.squad ~= squad or entry.kind ~= record.kind or entry.dead ~= record.dead or entry.name ~= name then
        entry.squad, entry.kind, entry.dead, entry.name = squad, record.kind, record.dead, name
        entry.turns = look.heading and true or false
        dress(entry.blip, squad, record, name)
        entry.record = nil
    end
    if entry.record == record then
        return
    end
    entry.record = record
    if not entry.near then
        go(entry, GetGameTimer(), squad.update * 1.15)
    end
end

function Blips.clear()
    for playerId in pairs(shown) do
        Blips.remove(playerId)
    end
end

--@ A member close by is on this client already, their own place is newer than the one the server sends
local function pedOf(playerId)
    local player = GetPlayerFromServerId(playerId)
    if player == -1 then
        return nil
    end
    local ped = GetPlayerPed(player)
    return ped ~= 0 and DoesEntityExist(ped) and ped or nil
end

--@ From here on the place comes from the server again
local function leave(entry, now)
    entry.near = nil
    go(entry, now, entry.squad.update)
end

local function follow(entry, now)
    if entry.near then
        if DoesEntityExist(entry.near) then
            local coords = GetEntityCoords(entry.near)
            if coords.x ~= entry.x or coords.y ~= entry.y then
                put(entry, coords.x, coords.y, coords.z)
            end
            local vehicle = entry.turns and GetVehiclePedIsIn(entry.near, false) or 0
            turn(entry, entry.turns and GetEntityHeading(vehicle ~= 0 and vehicle or entry.near))
            return
        end
        leave(entry, now)
    end
    if entry.since then
        local part = math.min(1.0, (now - entry.since) / entry.lasts)
        local from, to = entry.from, entry.record
        put(entry, from.x + (to.x - from.x) * part, from.y + (to.y - from.y) * part, from.z + (to.z - from.z) * part)
        if part >= 1.0 then
            entry.since = nil
        end
    end
end

if step then
    CreateThread(function()
        local looked = 0
        while true do
            --@ Nothing moves while no map is on the screen
            if not next(shown) or IsRadarHidden() and not IsPauseMenuActive() then
                Wait(300)
            else
                Wait(math.max(0, step))
            end
            local now = GetGameTimer()
            local look = now - looked >= NEAR_MS
            looked = look and now or looked
            for playerId, entry in pairs(shown) do
                if look then
                    local ped = pedOf(playerId)
                    if entry.near and not ped then
                        leave(entry, now)
                    end
                    entry.near = ped
                end
                follow(entry, now)
            end
        end
    end)
end
