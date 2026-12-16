local Duty = {}
AdminDutyMath = Duty

local STEP <const> = 100000

function Duty.totals(rows, from, now)
    local out = {}
    for _, r in ipairs(rows or {}) do
        local s = math.max(tonumber(r.started_at) or now, from)
        local e = math.min(tonumber(r.ended_at) or now, now)
        if e > s then
            out[r.license] = (out[r.license] or 0) + (e - s)
        end
    end
    return out
end

local function person(p)
    if type(p) ~= "table" then
        return nil
    end
    return { name = p.name, char = p.char, license = p.license }
end

function Duty.audit(e)
    local id = math.tointeger(tonumber(e.id)) or 0
    return {
        id = id,
        time = id // STEP,
        event = type(e.event) == "string" and e.event:gsub("^admin:", "") or "",
        title = e.title,
        message = e.message,
        by = e.actor and { name = e.actor.name, license = e.actor.license } or nil,
        target = person(e.target),
        fields = e.fields,
    }
end

return Duty
