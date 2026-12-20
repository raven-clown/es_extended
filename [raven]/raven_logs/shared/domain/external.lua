--@ Settings another resource asks for on the logs raven_logs writes itself
local External = {}
LogExternal = External

local builtins = {}

function External.category(name)
    return type(name) == "string" and name:lower():gsub("[^%w_%-]", ""):sub(1, 32) or ""
end

---@return string|nil text nil when there is no format or it does not fit the values
function External.format(format, ...)
    if type(format) ~= "string" or format == "" then
        return nil
    end
    local ok, out = pcall(string.format, format, ...)
    return ok and out or nil
end

function External.inside(coords, zones)
    if not coords or type(zones) ~= "table" then
        return false
    end
    for _, zone in ipairs(zones) do
        local center = type(zone) == "table" and zone.coords
        local radius = center and tonumber(zone.radius)
        if radius then
            local x, y, z = coords.x - center.x, coords.y - center.y, coords.z - center.z
            if x * x + y * y + z * z <= radius * radius then
                return true
            end
        end
    end
    return false
end

---@param log table the log about to be written
---@param def table what was asked for
---@param who { name: string|nil, killer: string|nil, weapon: string|nil, coords: table|nil, message: string|nil }
function External.apply(log, def, who)
    log.category = def.category or log.category
    local title = External.format(def.title, who.name)
    if title then
        --@ The usual title of a leave log is where the reason is written
        if log.event == "leave" then
            log.message = log.message or log.title
        end
        log.title = title
    end
    if log.event == "killed" then
        log.message = External.format(def.target, who.killer, who.weapon) or log.message
    elseif log.event == "died" then
        log.message = External.format(def.noTarget, who.weapon) or log.message
    elseif log.event == "message" then
        log.message = External.format(def.text, who.message) or log.message
    end
    log.color = def.color or log.color
    if def.screenshot ~= nil then
        log.screenshot = def.screenshot
    end
    if External.inside(who.coords, def.zones) then
        log.discord = false
    end
    return log
end

function External.set(event, def, owner)
    builtins[event] = def and { def = def, owner = owner } or nil
end

function External.wanted(event)
    return builtins[event] ~= nil
end

function External.drop(owner)
    for event, entry in pairs(builtins) do
        if entry.owner == owner then
            builtins[event] = nil
        end
    end
end

---The log with the settings for this event applied, unchanged when nothing was asked for
function External.builtin(event, log, who)
    local entry = builtins[event]
    if not entry then
        return log
    end
    local def = entry.def
    External.apply(log, def, who)
    if type(def.allow) == "function" or type(def.allow) == "table" then
        local ok, allowed = pcall(def.allow, { action = def.action, playerId = who.src })
        if ok and allowed == false then
            log.discord = false
        end
    end
    return log
end

return External
