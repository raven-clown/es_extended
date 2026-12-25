PhoneDots = {}

--@ The shops of players in the world: small dots while the page for scanning is open, and choosing the place of a new one.
--@ Nothing in here runs while neither is open

local Dots, Around, Shop = PhoneDots, PhoneAround, PhoneShop
local S <const> = Config.Shops
local FADE_MS <const> = 250
--@ Longer than the page waits between two looks, so they stay until it is closed
local KEEP_MS <const> = 3500
local SPHERE <const> = 28
local WORLD_AND_OBJECTS <const> = 17
local BUSY <const> = { 24, 25, 68, 69, 70, 91, 92, 114, 140, 141, 142, 199, 200, 257, 263, 264 }

--@ { [id] = { x, y, z, light } }, light goes from 0 to 1 and back
local dots, there, till = {}, {}, 0
local wanted, drawing, placing = false, false, false

--@ Further away they get larger, so they stay a small dot and do not vanish
local function draw(x, y, z, light, r, g, b)
    local size = S.size * math.max(1.0, math.min(4.0, Shop.far(GetGameplayCamCoord(), x, y, z) / 5.0))
    DrawMarker(SPHERE, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, size, r, g, b, math.floor(230 * light), false, false, 2, false, nil, nil, false)
    size = size * 2.0
    DrawMarker(SPHERE, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, size, r, g, b, math.floor(55 * light), false, false, 2, false, nil, nil, false)
end

local function run()
    if drawing then
        return
    end
    drawing = true
    CreateThread(function()
        local color = S.color
        while next(dots) do
            local step = GetFrameTime() * 1000 / FADE_MS
            local on = GetGameTimer() < till
            for id, dot in pairs(dots) do
                dot.light = math.max(0.0, math.min(1.0, dot.light + (on and there[id] and step or -step)))
                if dot.light > 0 then
                    draw(dot.x, dot.y, dot.z, dot.light, color[1], color[2], color[3])
                elseif not on or not there[id] then
                    dots[id] = nil
                end
            end
            Wait(0)
        end
        drawing = false
    end)
end

--@ The page starts to look for shops
function Dots.want()
    wanted = true
end

---@param list table[] { { id, x, y, z, own, name, price }, ... } of the server
---@return table[] shops { { id, name, price }, ... } what the page shows: those close enough to pay that belong to somebody else
function Dots.show(list)
    local out = {}
    if not wanted or type(list) ~= "table" then
        return out
    end
    there, till = {}, GetGameTimer() + KEEP_MS
    for _, row in ipairs(list) do
        local id = row[1]
        there[id] = true
        local dot = dots[id] or { light = 0.0 }
        dot.x, dot.y, dot.z, dots[id] = row[2] + 0.0, row[3] + 0.0, row[4] + 0.0, dot
        if row[6] and not row[5] then
            out[#out + 1] = { id, row[6], row[7] }
        end
    end
    run()
    return out
end

function Dots.hide()
    wanted, there, till = false, {}, 0
end

---@return vector3|nil at What the middle of the screen is on
local function aimed(ped)
    local from, turn = GetGameplayCamCoord(), GetGameplayCamRot(2)
    local up, side = math.rad(turn.x), math.rad(turn.z)
    local flat = math.abs(math.cos(up))
    local at = GetEntityCoords(ped)
    local long = Shop.far(from, at.x, at.y, at.z) + S.reach + 1.0
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, from.x - math.sin(side) * flat * long, from.y + math.cos(side) * flat * long, from.z + math.sin(up) * long, WORLD_AND_OBJECTS, ped, 4)
    local _, hit, spot = GetShapeTestResult(ray)
    if hit ~= 1 and hit ~= true then
        return nil
    end
    return spot, Shop.far(at, spot.x, spot.y, spot.z) <= S.reach
end

--@ Lets the player choose a place. Waits, so it needs a thread
---@param stopped fun(): boolean The phone is out again, or something else took over
---@return table|nil spot { x, y, z }
function Dots.place(stopped)
    if placing then
        return nil
    end
    placing = true
    local start, was, chosen = GetGameTimer(), nil, nil
    local color = S.color
    Around.send("aim", { on = true, ok = false })
    while placing and not stopped() and GetGameTimer() - start < S.seconds * 1000 do
        for i = 1, #BUSY do
            DisableControlAction(0, BUSY[i], true)
        end
        DisablePlayerFiring(PlayerId(), true)
        local ped = PlayerPedId()
        local spot, ok = aimed(ped)
        ok = ok == true
        if spot then
            draw(spot.x, spot.y, spot.z, ok and 1.0 or 0.5, ok and color[1] or 170, ok and color[2] or 176, ok and color[3] or 186)
        end
        if ok ~= was then
            was = ok
            Around.send("aim", { on = true, ok = ok })
        end
        --@ The click on the page is not the click for the place
        if GetGameTimer() - start > FADE_MS then
            if ok and IsDisabledControlJustPressed(0, S.keys.pin) then
                chosen = { x = spot.x, y = spot.y, z = spot.z }
                break
            end
            if IsDisabledControlJustPressed(0, S.keys.cancel) or IsControlJustPressed(0, S.keys.cancel) then
                break
            end
        end
        if IsEntityDead(ped) then
            break
        end
        Wait(0)
    end
    placing = false
    Around.send("aim", { on = false, ok = false })
    return chosen
end

function Dots.stop()
    placing = false
    Dots.hide()
end

return Dots
