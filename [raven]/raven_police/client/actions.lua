PoliceActionsClient = {}

--@ Everything the menu can do, also for the menus of other resources through getActions and act

local Actions, Me, People, Wire = PoliceActionsClient, PoliceMe, PolicePeopleClient, PoliceWire
local L <const> = Config.Locale

local features <const>, settings <const> = Me.book.features, Me.book.settings
--@ Meters a menu can be further off than the server, who allows a little more as well
local SLACK <const> = 0.5

local working = nil

local function ask(name, target, netId)
    TriggerServerEvent("raven_police:do", Wire.DOES[name], target, netId)
end

local function onNearest(name, meters, fits, missing)
    local id = People.nearest(meters + SLACK, fits)
    if id then
        ask(name, id)
    else
        Me.tell(missing or "nobody")
    end
end

local function onFoot(_, ped)
    return People.walks(ped)
end

local function inCuffs(id, ped)
    return People.walks(ped) and People.cuffed(id)
end

---@return boolean
local function carrying()
    local ok, on = pcall(function()
        return exports.raven_hold:isCarrying()
    end)
    return ok and on == true
end

local RUN <const> = {
    card = function()
        onNearest("card", settings.card.distance)
    end,
    cuff = function()
        local id = People.nearest(settings.cuffs.distance + SLACK, onFoot)
        if id then
            ask(People.cuffed(id) and "uncuff" or "cuff", id)
        else
            Me.tell("nobody")
        end
    end,
    escort = function()
        if carrying() then
            ask("escort", 0)
        else
            onNearest("escort", settings.escort.distance, inCuffs, "nobody_cuffed")
        end
    end,
    vehicle = function()
        local netId, vehicle = People.vehicle(settings.seats.distance + SLACK)
        if not netId then
            Me.tell("no_vehicle")
            return
        end
        local walks = People.nearest(settings.seats.near + SLACK, inCuffs)
        if walks then
            ask("enter", walks, netId)
            return
        end
        --@ Somebody in a long vehicle sits further away than its middle
        local sits = People.nearest(settings.seats.distance * 2, function(id, ped)
            return GetVehiclePedIsIn(ped, false) == vehicle and People.cuffed(id)
        end)
        if sits then
            ask("exit", sits)
        else
            Me.tell("nobody_cuffed")
        end
    end,
    search = function()
        onNearest("search", settings.search.distance, onFoot)
    end,
    owner = function()
        local netId = People.vehicle(settings.owner.distance + SLACK)
        if netId then
            ask("owner", nil, netId)
        else
            Me.tell("no_vehicle")
        end
    end,
    impound = function()
        local netId = People.vehicle(settings.impound.distance + SLACK)
        if netId then
            ask("impound", nil, netId)
        else
            Me.tell("no_vehicle")
        end
    end,
    curfew = function()
        PoliceCurfewClient.menu()
    end,
    board = function()
        PoliceWindow.open()
    end,
    chase = function()
        ask("chase")
    end,
}

--@ In the order of the menu. The countdown for a vehicle only has its key
local ORDER <const> = { "card", "cuff", "escort", "vehicle", "search", "owner", "impound", "curfew", "board" }
--@ What somebody else has to run for it
local NEEDS <const> = { escort = "raven_hold", search = "raven_inventory" }

local function can(id)
    if id == "board" then
        return PoliceWindow.may()
    end
    return RUN[id] ~= nil and features[id] ~= false and Me.may(id) and (not NEEDS[id] or GetResourceState(NEEDS[id]) == "started")
end

---@return table[] { id, label }, empty without rights and off duty
function Actions.list()
    local out = {}
    for _, id in ipairs(ORDER) do
        if can(id) then
            local cases = id ~= "board" or features.board and Me.may("board")
            out[#out + 1] = { id = id, label = cases and L["menu_" .. id] or L.menu_records }
        end
    end
    return out
end

---@param id string
---@return boolean started the server still decides
function Actions.run(id)
    if not can(id) or working or PoliceCuffsClient.is() or PoliceJailClient.is() then
        return false
    end
    RUN[id]()
    return true
end

--@ The key of the handcuffs. Who sits in a vehicle has no use for them
function Actions.key()
    if can("chase") and IsPedInAnyVehicle(PlayerPedId(), false) then
        Actions.run("chase")
    elseif features.cuff and features.cuff.key then
        Actions.run("cuff")
    end
end

if features.chase then
    RegisterNetEvent("raven_police:chase", function()
        PoliceCount.start("chase", settings.chase.seconds)
    end)
end

---@return boolean
function Actions.busy()
    return working ~= nil
end

local LOOK <const> = { cuff = settings.cuffs.officer, uncuff = settings.cuffs.release, impound = settings.impound.anim }

--@ code is a number of Wire.DO, false when the server ended it
RegisterNetEvent("raven_police:work", function(code, ms, target)
    if not code then
        if working then
            working.stopped = true
            RavenHooks.run("StopProgress")
        end
        return
    end
    local name, mine = Wire.DO[code], { stopped = false }
    working = mine
    local id = target and GetPlayerFromServerId(target) or -1
    if id ~= -1 and id ~= PlayerId() then
        TaskTurnPedToFaceEntity(PlayerPedId(), GetPlayerPed(id), 400)
        Wait(math.min(400, ms))
        ms = math.max(0, ms - 400)
    end
    local done = mine.stopped or RavenHooks.ask("Progress", false, { label = L["work_" .. name], duration = ms, anim = LOOK[name], stopped = function()
        return mine.stopped
    end })
    if working == mine then
        working = nil
    end
    if not done and not mine.stopped then
        TriggerServerEvent("raven_police:stop")
        Me.tell("cancelled")
    end
end)

return Actions
