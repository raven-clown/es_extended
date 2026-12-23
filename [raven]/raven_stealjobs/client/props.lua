StealProps = {}

--@ The props of the map a player can steal from. The game is asked for the closest one of every model around the player, only
--@ while they are on foot in the area of a job. What it finds becomes a point of raven_lib until the player walks away

local Props = StealProps
local Rules = StealRules
local SCAN_MS <const> = 500
local REST_MS <const> = 1500
--@ Further than the radius, so the point is there before the player is
local AHEAD <const> = 3.0
--@ A prop that moved less than this is where it was
local MOVED <const> = 0.05
--@ How many models are looked for before the next frame
local SLICE <const> = 25

--@ { job, model } for every model of every job
local wanted = {}
--@ [number in wanted] = { entity, point }
local found = {}
local hidden = {}

local function truthy(value)
    return value and value ~= 0
end

local function hashOf(model)
    return type(model) == "number" and model or joaat(model)
end

local function drop(number)
    local row = found[number]
    if row then
        found[number] = nil
        RavenPoints.remove(row.point)
    end
end

--@ Props other scripts made for everybody, or that somebody carries, are not of the map
local function usable(entity)
    return truthy(entity) and not truthy(NetworkGetEntityIsNetworked(entity)) and not truthy(IsEntityAttached(entity))
end

local function look(number, me, may, make)
    local row = wanted[number]
    local job = row.job
    local entity = may(job) and Rules.inside(job, me)
        and GetClosestObjectOfType(me.x, me.y, me.z, job.radius + job.height + AHEAD, row.model, false, false, false) or 0
    local coords = usable(entity) and GetEntityCoords(entity) or nil
    if not coords or not Rules.inside(job, coords) then
        return drop(number)
    end
    local known = found[number]
    if known and known.entity == entity then
        if #(known.at - coords) > MOVED then
            known.at = coords
            known.point.at = coords
            known.point.coords = vector3(coords.x, coords.y, coords.z + job.height)
        end
        return
    end
    drop(number)
    found[number] = { entity = entity, at = coords, point = make(job, entity, coords) }
end

---@param may fun(job: table): boolean Whether the player can do this job
---@param make fun(job: table, entity: integer, coords: vector3): table Adds the point
---@param busy fun(): boolean true while nothing may change, a theft runs
function Props.start(jobs, may, make, busy)
    for _, job in ipairs(jobs) do
        for _, model in ipairs(job.models) do
            wanted[#wanted + 1] = { job = job, model = hashOf(model) }
            for _, block in ipairs(job.hideBlocked and job.blocks or {}) do
                local at = block.coords
                hidden[#hidden + 1] = { at.x, at.y, at.z, block.radius, hashOf(model) }
                CreateModelHideExcludingScriptObjects(at.x, at.y, at.z, block.radius, hashOf(model), true)
            end
        end
    end
    if #wanted == 0 then
        return
    end
    CreateThread(function()
        while true do
            local ped = PlayerPedId()
            local away = truthy(IsEntityDead(ped)) or truthy(IsPedInAnyVehicle(ped, false))
            if not busy() then
                for number = 1, #wanted do
                    if away then
                        drop(number)
                    else
                        look(number, GetEntityCoords(ped), may, make)
                    end
                    if number % SLICE == 0 then
                        Wait(0)
                        --@ Something may have begun in that frame
                        if busy() then
                            break
                        end
                    end
                end
            end
            Wait(away and REST_MS or SCAN_MS)
        end
    end)
end

--@ The points were cleared, what was found has to be found again
function Props.forget()
    found = {}
end

--@ The point of the prop at these coords, nil when the player is not close to one
function Props.at(job, coords, reach)
    for number, row in pairs(found) do
        if wanted[number].job == job and #(row.at - coords) <= reach then
            return row.point
        end
    end
    return nil
end

--@ The resource stops
function Props.stop()
    for _, row in ipairs(hidden) do
        RemoveModelHide(row[1], row[2], row[3], row[4], row[5], false)
    end
    hidden = {}
end
