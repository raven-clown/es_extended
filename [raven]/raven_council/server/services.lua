CouncilServices = {}

--@ Every community service that goes on, also of players who are away. They are read once at the start and live here, the tables only follow.
--@ Nothing in this file waits, so two orders at the same moment are always one after the other

local Services, Writer, Wire = CouncilServices, CouncilWriter, CouncilWire

--@ { [identifier] = service } and { [id] = service }
--@ service = { id, identifier, name, playerId = nil while they are away, total, done, reason, place, by, byName, at, ended, rev }
local open, ids = {}, {}
local lastService, lastLine = nil, nil
local listeners = {}

---@param name string "given", "changed", "task" or "ended"
function Services.on(name, run)
    listeners[name] = listeners[name] or {}
    table.insert(listeners[name], run)
end

local function tell(name, ...)
    for _, run in ipairs(listeners[name] or {}) do
        run(...)
    end
end

---@param rows table[] what Config.DatabaseOpen read
function Services.start(rows, service, line)
    for _, row in ipairs(rows) do
        row.by, row.byName, row.ended = row.by ~= "" and row.by or nil, row.byName ~= "" and row.byName or nil, 0
        open[row.identifier], ids[row.id] = row, row
    end
    lastService, lastLine = service, line
end

---@return boolean
function Services.ready()
    return lastService ~= nil
end

---@return table|nil
function Services.of(identifier)
    return identifier and open[identifier] or nil
end

---@return table|nil
function Services.get(id)
    return ids[math.tointeger(id) or 0]
end

---@return table<string, table>
function Services.all()
    return open
end

---@return integer
function Services.left(service)
    return service.total - service.done
end

local function save(service)
    service.rev = service.rev + 1
    Writer.save(service)
end

---@param order table { by, byName } by nil for a script
local function log(kind, service, order, count)
    lastLine = lastLine + 1
    Writer.log({
        id = lastLine, service = service.id, at = os.time(), kind = Wire.KIND[kind], about = service.identifier, aboutName = service.name,
        by = order.by, byName = order.byName, count = count, reason = service.reason,
    })
end

--@ Whoever asks has made sure that there is none yet
---@param target table { identifier, name, playerId }
---@return table service
function Services.give(target, count, reason, place, order)
    lastService = lastService + 1
    local service = {
        id = lastService, identifier = target.identifier, name = target.name, playerId = target.playerId, total = count, done = 0, reason = reason, place = place,
        by = order.by, byName = order.byName, at = os.time(), ended = 0, rev = 0,
    }
    open[service.identifier], ids[service.id] = service, service
    save(service)
    log("given", service, order, count)
    tell("given", service, { by = order.by, byName = order.byName, count = count })
    return service
end

local function finish(service, how, order, count)
    service.ended = os.time()
    open[service.identifier], ids[service.id] = nil, nil
    save(service)
    log(how, service, order, count)
    tell("ended", service, { by = order.by, byName = order.byName, count = count }, how)
end

--@ Adds tasks, or takes some off with a count below 0. The last one can not be taken off, that is Services.cancel
function Services.change(service, count, order)
    service.total = service.total + count
    save(service)
    log(count > 0 and "added" or "removed", service, order, math.abs(count))
    tell("changed", service, { by = order.by, byName = order.byName, count = count })
end

function Services.cancel(service, order)
    finish(service, "cancelled", order, Services.left(service))
end

--@ One task is finished. Whoever hears of it may add some or end it right there
---@return boolean over
function Services.task(service)
    service.done = service.done + 1
    tell("task", service)
    if ids[service.id] ~= service then
        return true
    elseif service.done >= service.total then
        finish(service, "done", {}, service.total)
        return true
    end
    save(service)
    return false
end

--@ What other scripts and hooks get
---@return table
function Services.public(service)
    return {
        id = service.id, identifier = service.identifier, name = service.name, playerId = service.playerId, total = service.total, done = service.done, left = Services.left(service),
        reason = service.reason, place = service.place, by = service.by, byName = service.byName, at = service.at,
    }
end

return Services
