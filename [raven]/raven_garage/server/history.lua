History = {}

local cfg = Config.History or {}
local enabled = cfg.Enabled ~= false
local SELF <const> = GetCurrentResourceName()
local STEP <const> = 100000
local MAX_BUFFER <const> = cfg.MaxBuffer or 20000

local last = 0
local buffer, count, dropped = {}, 0, 0
local contexts = {}

function History.seed(maxVid)
    maxVid = math.tointeger(tonumber(maxVid))
    if maxVid and maxVid > last then
        last = maxVid
    end
end

function History.nextVid(now)
    local base = math.floor(now or os.time()) * STEP
    if base > last then
        last = base
    else
        last = last + 1
    end
    return last
end

local function caller()
    local res = GetInvokingResource()
    if not res or res == "" then
        return SELF
    end
    return res
end

function History.context(res, info)
    contexts[res] = {
        at = GetGameTimer(),
        reason = info.reason ~= nil and tostring(info.reason):sub(1, 128) or nil,
        price = math.tointeger(tonumber(info.price)),
        by = math.tointeger(tonumber(info.by)),
        event = info.event ~= nil and tostring(info.event):sub(1, 64) or nil,
        modelName = type(info.modelName) == "string" and info.modelName:lower():sub(1, 32) or nil,
    }
end

local function contextFor(res)
    local ctx = contexts[res]
    if ctx and ctx.at == GetGameTimer() then
        return ctx
    end
    return nil
end

local function push(entry)
    if count >= MAX_BUFFER then
        dropped = dropped + 1
        return
    end
    count = count + 1
    buffer[count] = entry
end

local function modelOf(row)
    return row.props and math.tointeger(row.props.model) or 0
end

local function build(row, action, extra, res)
    local ctx = contextFor(res)
    return {
        time = os.time(),
        vid = row.vid,
        plate = row.plate,
        model = modelOf(row),
        modelName = extra.modelName or ctx and ctx.modelName or row.modelName,
        name = row.name,
        action = action,
        owner = extra.owner or row.owner,
        other = extra.other,
        prev = extra.prev ~= nil and tostring(extra.prev) or nil,
        by = extra.by or ctx and ctx.by or nil,
        resource = res,
        event = extra.event or ctx and ctx.event or nil,
        reason = extra.reason or ctx and ctx.reason or nil,
        price = extra.price or ctx and ctx.price or nil,
        detail = extra.detail,
    }
end

local told = {}

---True the first time a key is seen while the resource runs, for events a timer would otherwise repeat.
function History.once(key)
    if told[key] then
        return false
    end
    told[key] = true
    return true
end

local function pct(health)
    local n = tonumber(health)
    if not n then
        return nil
    end
    return math.floor(math.max(0, math.min(1000, n)) / 10 + 0.5)
end

---Where and in what state a car was taken out or stored: "g=main;f=80;e=95;b=99;at=215,-811,31".
function History.place(garage, props, coords)
    props = props or {}
    local parts = {}
    if garage ~= nil then
        parts[#parts + 1] = "g=" .. tostring(garage):gsub("[;=]", " "):sub(1, 32)
    end
    local fuel = tonumber(props.fuelLevel)
    if fuel then
        parts[#parts + 1] = "f=" .. math.floor(math.max(0, math.min(100, fuel)) + 0.5)
    end
    local e, b = pct(props.engineHealth), pct(props.bodyHealth)
    if e then
        parts[#parts + 1] = "e=" .. e
    end
    if b then
        parts[#parts + 1] = "b=" .. b
    end
    if coords and tonumber(coords.x) then
        parts[#parts + 1] = ("at=%d,%d,%d"):format(math.floor(coords.x + 0.5), math.floor(coords.y + 0.5), math.floor(coords.z + 0.5))
    end
    return table.concat(parts, ";"):sub(1, 128)
end

function History.ensure(row)
    if row.vid then
        return row.vid
    end
    local plate = row.dbPlate or row.plate
    local vid = History.nextVid(os.time())
    local ok, changed = pcall(MySQL.update.await, "UPDATE `owned_vehicles` SET `vid` = ? WHERE `plate` = ? AND `vid` IS NULL", { vid, plate })
    if ok and changed == 1 then
        row.vid = vid
        push(build(row, "found", { reason = "owned before history started" }, SELF))
        return vid
    end
    local got, value = pcall(MySQL.scalar.await, "SELECT `vid` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
    row.vid = got and math.tointeger(tonumber(value)) or nil
    return row.vid
end

---@param row table a garage row, after the change
---@param action string created|owner|rent|rent_end|rent_move|plate|model|name|impound|release|removed|pound_send|refused|expired|expiry|out|in
---@param extra? table other, prev, by, reason, price, detail, event, modelName, owner, resource
function History.add(row, action, extra)
    if not enabled or type(row) ~= "table" then
        return
    end
    extra = extra or {}
    local ok, err = pcall(function()
        if not History.ensure(row) then
            return
        end
        push(build(row, action, extra, extra.resource or caller()))
    end)
    if not ok then
        print(("^1[raven_garage] history of %s failed: %s^7"):format(tostring(row.plate), tostring(err)))
    end
end

function History.take()
    local batch = buffer
    buffer, count = {}, 0
    return batch
end

function History.size()
    return count
end

function History.flush()
    if count == 0 or GetResourceState("raven_logs") ~= "started" then
        return
    end
    local batch = History.take()
    local ok, err = pcall(function()
        exports.raven_logs:vehicles(batch)
    end)
    if not ok then
        print(("^1[raven_garage] could not hand %d vehicle records to raven_logs: %s^7"):format(#batch, tostring(err)))
        for i = 1, #batch do
            push(batch[i])
        end
    end
end

CreateThread(function()
    while true do
        Wait(1000)
        History.flush()
        if dropped > 0 then
            print(("^1[raven_garage] %d vehicle history records were dropped, raven_logs did not take them in time^7"):format(dropped))
            dropped = 0
        end
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == SELF then
        History.flush()
    end
end)

exports("vehicleContext", function(info)
    if type(info) == "table" then
        History.context(caller(), info)
    end
end)

return History
