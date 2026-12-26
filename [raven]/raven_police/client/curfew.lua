PoliceCurfewClient = {}

--@ The curfews of the city: their circle on the map, the edge for who is close to it, and the time to leave for who walks in

local Curfew, Me, People, Count, Ring, Wire = PoliceCurfewClient, PoliceMe, PolicePeopleClient, PoliceCount, PoliceRing, PoliceWire
local L <const> = Config.Locale

local features <const>, rule <const> = Me.book.features, Me.book.settings.curfew
local on <const> = features.curfew or {}
--@ Nobody is faster than this many meters in a second, so somebody far away is not looked at until they could be there
local SPEED <const> = 100
local LEAST_MS <const>, MOST_MS <const> = 500, 5000
--@ The server says nothing to somebody who does not have to leave, and that can change while they are inside
local AGAIN_MS <const> = 10000
local MAIN <const>, ONE <const>, NAME <const> = "police_curfew", "police_curfew_one", "police_curfew_name"

--@ { [id] = { id, x, y, z, radius, name, ends, blips, inside, asked = GetGameTimer of the last time, told = they have to leave } }
local rings, count = {}, 0
--@ The ones whose edge can be seen right now
local near = {}
--@ The number of the loop that counts, an older one ends by itself
local turn, drawing = 0, false
--@ The time to leave runs down
local counting = false

local function map(ring)
    if not on.map then
        return
    end
    local look, circle = rule.map, AddBlipForRadius(ring.x, ring.y, ring.z, ring.radius + 0.0)
    SetBlipColour(circle, look.color)
    SetBlipAlpha(circle, look.alpha)
    ring.blips = { circle }
    if look.sprite then
        local icon = AddBlipForCoord(ring.x, ring.y, ring.z)
        SetBlipSprite(icon, look.sprite)
        SetBlipColour(icon, look.color)
        SetBlipScale(icon, look.scale + 0.0)
        SetBlipAsShortRange(icon, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentSubstringPlayerName(L.curfew_map:format(ring.name))
        EndTextCommandSetBlipName(icon)
        ring.blips[2] = icon
    end
end

local function unmap(ring)
    for _, blip in ipairs(ring.blips or {}) do
        RemoveBlip(blip)
    end
    ring.blips = nil
end

--@ Only runs while an edge is close
local function draw()
    if drawing then
        return
    end
    drawing = true
    CreateThread(function()
        local color, height = rule.edge.color, rule.edge.height + 0.0
        while #near > 0 do
            for _, ring in ipairs(near) do
                local wide = ring.radius * 2.0
                DrawMarker(1, ring.x, ring.y, ring.z - height / 2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, wide, wide, height, color[1], color[2], color[3], color[4], false, false, 2, false, nil, nil, false)
            end
            Wait(0)
        end
        drawing = false
    end)
end

--@ The time to leave stops when no curfew is left that they have to leave
local function calm()
    for _, ring in pairs(rings) do
        if ring.told then
            return
        end
    end
    if counting then
        counting = false
        Count.stop("curfew")
    end
end

local function step(ring, inside)
    if inside == ring.inside then
        return
    end
    ring.inside = inside
    if not inside then
        ring.asked, ring.told = nil, nil
        calm()
    end
    local name = Curfew.inside() or false
    TriggerEvent("raven_police:inCurfew", name)
    RavenHooks.run("OnCurfew", name)
end

--@ Whether the own player has to leave this one, the answer is raven_police:leave or nothing
local function knock(ring)
    local job, ms = Me.job(), GetGameTimer()
    if not on.warn or not ring.inside or ring.told or not job or rule.exempt[job] or ring.asked and ms - ring.asked < AGAIN_MS then
        return
    end
    ring.asked = ms
    TriggerServerEvent("raven_police:ring", Wire.CURFEWS.inside, ring.id)
end

--@ Only runs while there is a curfew, and the further away the closest one is, the longer it sleeps. Starting it again looks at once
local function watch()
    if count == 0 then
        return
    end
    turn = turn + 1
    local mine = turn
    CreateThread(function()
        while mine == turn and count > 0 do
            local at, close, changed, rest = GetEntityCoords(PlayerPedId()), {}, {}, MOST_MS
            for _, ring in pairs(rings) do
                local gap = Ring.gap(ring, at, rule.height)
                if gap <= 0 or ring.inside then
                    changed[#changed + 1] = { ring = ring, inside = gap <= 0 }
                end
                if on.edge and math.abs(gap) <= rule.edge.near then
                    close[#close + 1] = ring
                end
                rest = math.min(rest, Ring.rest(math.abs(gap), SPEED, LEAST_MS, MOST_MS))
            end
            near = close
            if #near > 0 then
                draw()
            end
            --@ Another script may wait in the event, and a curfew may start or end meanwhile
            for _, entry in ipairs(changed) do
                if mine == turn and rings[entry.ring.id] == entry.ring then
                    step(entry.ring, entry.inside)
                    knock(entry.ring)
                end
            end
            Wait(rest)
        end
    end)
end

local function add(row)
    local ring = Wire.curfew.unpack(row)
    if rings[ring.id] then
        return
    end
    ring.name = ring.name or People.street(ring.x, ring.y, ring.z)
    ring.ends, ring.inside = GetGameTimer() + ring.left * 1000, false
    rings[ring.id], count = ring, count + 1
    map(ring)
end

local function remove(ringId)
    local ring = rings[ringId]
    if not ring then
        return
    end
    rings[ringId], count = nil, count - 1
    unmap(ring)
    for i = #near, 1, -1 do
        if near[i] == ring then
            table.remove(near, i)
        end
    end
    if ring.told then
        Me.tell("curfew_over", "info")
    end
    step(ring, false)
end

--@ The character is gone, the curfews stay
function Curfew.leave()
    for _, ring in pairs(rings) do
        step(ring, false)
    end
end

--@ By the place alone: the game does not know its own routing bucket
---@return string|nil name of the curfew the own player is in
function Curfew.inside()
    for _, ring in pairs(rings) do
        if ring.inside then
            return ring.name
        end
    end
end

---@return integer
function Curfew.count()
    return count
end

local function ask(what, a, b)
    TriggerServerEvent("raven_police:ring", Wire.CURFEWS[what], a, b)
end

--@ size is a place in the sizes of the config
local function begin(size)
    local asked = Config.FrameworkInput(NAME, L.curfew_name, function(text)
        ask("start", size, type(text) == "string" and PoliceBook.line(text, 40) or nil)
    end)
    if not asked then
        ask("start", size)
    end
end

local function one(ring)
    Config.FrameworkMenu(ONE, { title = ring.name, align = rule.align, elements = { { label = L.curfew_end, value = "end" } } }, function()
        Config.FrameworkMenuClose(ONE)
        ask("stop", ring.id)
    end)
end

--@ The entry in the menu: a new one around the officer, and the ones there are
---@return boolean opened
function Curfew.menu()
    local sizes, list = {}, {}
    for i, meters in ipairs(rule.sizes) do
        sizes[i] = L.curfew_size:format(math.floor(meters))
    end
    for _, ring in pairs(rings) do
        list[#list + 1] = ring
    end
    table.sort(list, function(a, b)
        return a.id < b.id
    end)
    local rows = { { label = L.curfew_start, type = "slider", value = rule.usual - 1, options = sizes, start = true } }
    for _, ring in ipairs(list) do
        local minutes = math.max(1, math.ceil((ring.ends - GetGameTimer()) / 60000))
        rows[#rows + 1] = { label = ring.name, right = L.curfew_left:format(minutes), value = ring.id }
    end
    local opened = Config.FrameworkMenu(MAIN, { title = L.menu_curfew, align = rule.align, elements = rows }, function(value, _, row)
        Config.FrameworkMenuClose(MAIN)
        if row and row.start then
            begin((math.tointeger(value) or 0) + 1)
        elseif rings[value] then
            one(rings[value])
        else
            Me.tell("curfew_gone")
        end
    end)
    if not opened then
        Me.tell("no_menu")
    end
    return opened
end

local function close()
    for _, menu in ipairs({ MAIN, ONE }) do
        if Config.FrameworkMenuOpen(menu) then
            Config.FrameworkMenuClose(menu)
        end
    end
    Config.FrameworkInputClose(NAME)
end

if features.curfew then
    RegisterNetEvent("raven_police:curfew", function(row)
        add(row)
        watch()
    end)

    RegisterNetEvent("raven_police:curfews", function(rows)
        for _, row in ipairs(rows) do
            add(row)
        end
        watch()
    end)

    RegisterNetEvent("raven_police:curfewOver", remove)

    --@ The server says that this one counts for them
    RegisterNetEvent("raven_police:leave", function(ringId)
        local ring = rings[ringId]
        if not ring or not ring.inside then
            return
        end
        ring.told = true
        if counting then
            return
        end
        counting = true
        Count.start("curfew", rule.warn, function()
            counting = false
            Me.tell("curfew_inside")
        end)
    end)

    Me.onChange(function()
        if not Me.may("curfew") then
            close()
        end
        if rule.exempt[Me.job() or ""] then
            for _, ring in pairs(rings) do
                ring.asked, ring.told = nil, nil
            end
            calm()
        end
    end)

    for _, event in ipairs({ "raven_police:state", "raven_police:prisoner" }) do
        AddEventHandler(event, function(held)
            if held then
                close()
            end
        end)
    end

    AddEventHandler("onResourceStop", function(resource)
        if resource == GetCurrentResourceName() then
            for _, ring in pairs(rings) do
                unmap(ring)
            end
            Count.stop("curfew")
        end
    end)
end

return Curfew
