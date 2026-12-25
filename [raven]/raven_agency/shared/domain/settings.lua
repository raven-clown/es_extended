AgencySettings = {}

--@ Reads the config once. What is wrong in it is said and replaced, so nothing that runs later has to look again

local Settings = AgencySettings

--@ The order is what is sent to the window, only add new ones at the end
Settings.RIGHTS = { "see", "hours", "invite", "rank", "kick", "money", "log" }

local KNOWN <const> = {}
for _, right in ipairs(Settings.RIGHTS) do
    KNOWN[right] = true
end

local FIELDS <const> = {
    most = true, start = true, rights = true, points = true, anywhere = true, leaveAnywhere = true, account = true, gear = true, leave = true, label = true,
}

local function number(say, where, value, usual, least, most)
    local got = tonumber(value)
    if got and got == got and got >= least and got <= most then
        return got
    end
    if value ~= nil then
        say("%s has to be a number from %s to %s, %s is used", where, least, most, tostring(usual))
    end
    return usual
end

local function whole(say, where, value, usual, least, most)
    local got = number(say, where, value, usual, least, most)
    return got and math.floor(got) or nil
end

local function tableOf(say, where, value)
    if value ~= nil and type(value) ~= "table" then
        say("%s has to be a table", where)
    end
    return type(value) == "table" and value or {}
end

local function text(value)
    return type(value) == "string" and value ~= "" and value or nil
end

--@ A place out of a vector or a table, nil when it is none
local function place(value)
    local kind = type(value)
    if kind ~= "table" and kind ~= "vector3" and kind ~= "vector4" and kind ~= "userdata" then
        return nil
    end
    local ok, x, y, z = pcall(function()
        return tonumber(value.x), tonumber(value.y), tonumber(value.z)
    end)
    return ok and x and y and z and { x = x, y = y, z = z } or nil
end

--@ { [right] = the lowest grade that has it }
local function rights(say, where, raw)
    local out = {}
    for grade, list in pairs(tableOf(say, where, raw)) do
        local from = math.tointeger(tonumber(grade))
        if not from or type(list) ~= "table" then
            say("%s: %s has to be a grade with a list of rights", where, tostring(grade))
        else
            for _, right in pairs(list) do
                if not KNOWN[right] then
                    say("%s does not know the right %s", where, tostring(right))
                else
                    out[right] = math.min(out[right] or from, from)
                end
            end
        end
    end
    return out
end

--@ { { item, count }, ... } or nil, the same order every time
local function gear(say, where, raw)
    if raw == nil or raw == false then
        return nil
    end
    local counts, out = {}, {}
    for key, value in pairs(tableOf(say, where, raw)) do
        local item, count = text(key) or text(value), type(key) == "string" and whole(say, ("%s.%s"):format(where, key), value, 1, 1, 1000) or 1
        if item then
            counts[item] = (counts[item] or 0) + count
        else
            say("%s has something in it that is no item", where)
        end
    end
    for item, count in pairs(counts) do
        out[#out + 1] = { item = item, count = count }
    end
    table.sort(out, function(a, b)
        return a.item < b.item
    end)
    return #out > 0 and out or nil
end

local function home(say, where, raw, usual)
    if raw == nil then
        return usual
    end
    raw = tableOf(say, where, raw)
    if not text(raw.job) then
        say("%s has no job", where)
        return usual
    end
    return { job = raw.job, grade = whole(say, where .. ".grade", raw.grade, 0, 0, 1000) }
end

local function agency(say, name, raw, everyone, away)
    local at = "Config.Agencies." .. name
    raw = tableOf(say, at, raw)
    for field in pairs(raw) do
        if not FIELDS[field] then
            say("%s does not know %s", at, tostring(field))
        end
    end
    local function own(field)
        if raw[field] ~= nil then
            return raw[field], at .. "." .. field
        end
        return everyone[field], "Config.Everyone." .. field
    end
    local out = { name = name, points = {} }

    local most, where = own("most")
    out.most = most ~= nil and most ~= false and whole(say, where, most, nil, 1, 100000) or nil
    local start
    start, where = own("start")
    out.start = start ~= nil and whole(say, where, start, nil, 0, 1000) or nil
    local list
    list, where = own("rights")
    out.rights = rights(say, where, list)
    list, where = own("points")
    for i, entry in ipairs(tableOf(say, where, list)) do
        local coords = type(entry) == "table" and place(entry.coords)
        if coords then
            coords.radius = number(say, ("the radius of %s %d"):format(where, i), entry.radius, 2.0, 0.5, 50)
            out.points[#out.points + 1] = coords
        else
            say("%s: the point %d has no coords", where, i)
        end
    end
    out.anywhere = own("anywhere") == true
    out.leaveAnywhere = own("leaveAnywhere") ~= false
    local account = own("account")
    if account ~= false then
        out.account = text(account) or "job:" .. name
    end
    list, where = own("gear")
    out.gear = gear(say, where, list)
    local leave
    leave, where = own("leave")
    out.leave = home(say, where, leave, away)
    if out.leave.job == name then
        say("%s: whoever leaves it can not get the same job, Config.Home is used", at)
        out.leave = away
    end
    out.label = text((own("label")))
    return out
end

local function side(say, where, raw, usual, top)
    raw = tableOf(say, where, raw)
    if raw.side ~= nil and raw.side ~= "left" and raw.side ~= "right" then
        say("%s.side is \"left\" or \"right\"", where)
    end
    return (raw.side == "left" or raw.side == "right") and raw.side or usual, number(say, where .. ".top", raw.top, top, 0, 90)
end

---@param config table Config
---@param say fun(text: string, ...: any)
---@return table
function Settings.read(config, say)
    local out = { agencies = {}, order = {} }

    out.home = home(say, "Config.Home", config.Home, { job = "unemployed", grade = 0 })
    local everyone = tableOf(say, "Config.Everyone", config.Everyone)
    for field in pairs(everyone) do
        if not FIELDS[field] then
            say("Config.Everyone does not know %s", tostring(field))
        end
    end
    for name, raw in pairs(tableOf(say, "Config.Agencies", config.Agencies)) do
        if not text(name) then
            say("an agency in Config.Agencies has no name")
        elseif name == out.home.job then
            say("%s is the job of whoever is in no agency, it can not be one", name)
        else
            out.agencies[name] = agency(say, name, raw, everyone, out.home)
            out.order[#out.order + 1] = name
        end
    end
    table.sort(out.order)

    out.week = whole(say, "Config.Week", config.Week, 1, 1, 7)

    local shifts = tableOf(say, "Config.Shifts", config.Shifts)
    out.save = whole(say, "Config.Shifts.save", shifts.save, 60, 10, 300)
    out.keep = shifts.days and whole(say, "Config.Shifts.days", shifts.days, 365, 31, 36500) or nil

    local history = tableOf(say, "Config.History", config.History)
    out.history = { days = whole(say, "Config.History.days", history.days, 90, 1, 3650), page = whole(say, "Config.History.page", history.page, 40, 20, 100) }

    local duty = tableOf(say, "Config.Duty", config.Duty)
    out.duty = { cooldown = whole(say, "Config.Duty.cooldown", duty.cooldown, 30, 0, 3600), key = text(duty.key) or "E", marker = type(duty.marker) == "table" and duty.marker or nil }

    local idle = tableOf(say, "Config.Idle", config.Idle)
    out.idle = {
        after = math.floor(number(say, "Config.Idle.after", idle.after, 10, 0.5, 1440) * 60),
        meters = number(say, "Config.Idle.meters", idle.meters, 3, 0.5, 1000),
    }
    if idle.out then
        out.idle.out = math.max(out.idle.after, math.floor(number(say, "Config.Idle.out", idle.out, 30, 0.5, 1440) * 60))
    end

    out.gear = { again = math.floor(number(say, "Config.Gear.again", tableOf(say, "Config.Gear", config.Gear).again, 24, 0, 8760) * 3600) }

    local invite = tableOf(say, "Config.Invite", config.Invite)
    out.invite = {
        seconds = whole(say, "Config.Invite.seconds", invite.seconds, 20, 5, 300), near = number(say, "Config.Invite.near", invite.near, 10, 1, 200),
        most = whole(say, "Config.Invite.most", invite.most, 12, 1, 32), again = whole(say, "Config.Invite.again", invite.again, 60, 0, 86400), poach = invite.poach ~= false,
    }
    out.invite.side, out.invite.top = side(say, "Config.Invite.place", invite.place, "right", 36)

    local kick = tableOf(say, "Config.Kick", config.Kick)
    out.kick = { least = whole(say, "Config.Kick.least", kick.least, 3, 1, 100) }
    out.kick.most = whole(say, "Config.Kick.most", kick.most, 100, out.kick.least, 200)
    return out
end

return Settings
