--@ Writes down what the framework reports about a character, each line has its switch in Config.Record
--@ A config from before 1.9.0 has neither the switches nor the texts
if not Config.Record or not Config.FrameworkHoldings then
    return
end

local cfg = Config.Record
local L = Config.Labels
local jobAt = {}
local TOGETHER <const> = 250

local function listen(name, wanted, fn)
    if not wanted or not name then
        return
    end
    AddEventHandler(name, function(...)
        if type(source) == "number" and source > 0 then
            return
        end
        fn(...)
    end)
end

local function holds(playerId)
    if cfg.Holdings == false then
        return nil, nil
    end
    local held = Config.FrameworkHoldings(playerId)
    if not held then
        return nil, nil
    end
    local money, kinds, weapons = {}, 0, 0
    for name, amount in pairs(held.accounts or {}) do
        money[#money + 1] = ("%s %s"):format(name, amount)
    end
    table.sort(money)
    for _ in pairs(held.items or {}) do
        kinds = kinds + 1
    end
    for _ in pairs(held.weapons or {}) do
        weapons = weapons + 1
    end
    return { held = held }, L.holds:format(#money > 0 and table.concat(money, ", ") or "-", kinds, weapons)
end

local function character(event, title)
    return function(playerId, new, reason)
        local data, message = holds(playerId)
        if reason then
            message = message and ("%s\n%s"):format(reason, message) or reason
        end
        Logs.write({ category = "character", event = new and "character:new" or event, title = new and L.characterNew or title, message = message, actor = playerId, data = data })
    end
end

local came, went = character("character:in", L.characterIn), character("character:out", L.characterOut)

--@ main.lua hears the same event first and notes who the character is
listen(Config.EventRoute.playerLoaded, cfg.Character ~= false, function(playerId, _, isNew)
    came(playerId, isNew == true)
end)

listen(Config.EventRoute.characterLeft, cfg.Character ~= false, function(playerId, reason)
    went(playerId, false, reason and tostring(reason) or nil)
end)

listen(Config.EventRoute.setJob, true, function(playerId, job, last)
    if type(job) ~= "table" or type(last) ~= "table" or job.name == last.name and job.grade == last.grade then
        return
    end
    jobAt[playerId] = GetGameTimer()
    if cfg.Job == false then
        return
    end
    local moved = job.name ~= last.name
    Logs.write({
        category = "job",
        event = moved and "job:new" or "job:grade",
        title = moved and L.jobNew or L.jobGrade,
        message = L.jobChange:format(last.label or last.name, last.grade_label or last.grade, last.grade, job.label or job.name, job.grade_label or job.grade, job.grade),
        actor = playerId,
        data = { job = job.name, grade = job.grade, before = last.name, gradeBefore = last.grade },
        refs = { "job:" .. tostring(job.name), "job:" .. tostring(last.name) },
    })
end)

--@ A new job sets the duty too, that is one line and not two
listen(Config.EventRoute.setDuty, cfg.Duty ~= false, function(playerId, onDuty, job)
    local since = jobAt[playerId]
    jobAt[playerId] = nil
    if type(job) ~= "table" or since and GetGameTimer() - since < TOGETHER then
        return
    end
    Logs.write({
        category = "job",
        event = onDuty and "job:on" or "job:off",
        title = onDuty and L.dutyOn or L.dutyOff,
        message = job.label or job.name,
        actor = playerId,
        refs = { "job:" .. tostring(job.name) },
    })
end)

listen(Config.EventRoute.setGroup, cfg.Group ~= false, function(playerId, group, last)
    if group == last then
        return
    end
    Logs.write({
        category = "admin",
        event = "group:changed",
        title = L.group,
        message = L.change:format(tostring(last), tostring(group)),
        actor = playerId,
        refs = { "group:" .. tostring(group), "group:" .. tostring(last) },
    })
end)

listen(Config.EventRoute.rankChanged, cfg.Rank ~= false, function(playerId, name, level)
    local on = (tonumber(level) or 0) > 0
    Logs.write({
        category = "character",
        event = on and "rank:given" or "rank:taken",
        title = on and L.rankOn or L.rankOff,
        message = L.rankLevel:format(tostring(name), tostring(level)),
        actor = playerId,
        refs = { "rank:" .. tostring(name) },
    })
end)

listen(Config.EventRoute.commandUsed, cfg.Commands ~= false, function(playerId, name, typed, target)
    Logs.write({
        category = "admin",
        event = "command:" .. tostring(name),
        title = L.command:format(tostring(name)),
        message = typed,
        actor = playerId,
        target = target,
        refs = { "command:" .. tostring(name) },
    })
end)

listen(Config.EventRoute.skinRolled, cfg.WeaponSkins ~= false, function(playerId, pool, weapon, skin)
    Logs.write({
        category = "character",
        event = "skin:rolled",
        title = L.rolled,
        message = L.rolledSkin:format(tostring(pool), tostring(skin), tostring(weapon)),
        actor = playerId,
    })
end)

listen(Config.EventRoute.skinChanged, cfg.Skin == true, function(playerId, kind, name)
    Logs.write({ category = "character", event = "skin:" .. tostring(kind), title = kind == "skin" and L.skin or L.outfit, message = name and tostring(name) or nil, actor = playerId })
end)

listen(Config.EventRoute.dimensionChanged, cfg.Dimension == true, function(playerId, bucket, before, name)
    Logs.write({
        category = "character",
        event = "dimension:changed",
        title = L.dimensionMoved,
        message = L.dimensionChange:format(tostring(before), tostring(name or bucket)),
        actor = playerId,
        refs = { "dimension:" .. tostring(name or bucket) },
    })
end)

--@ A config from before 1.29.0 has no texts for what follows
listen(Config.EventRoute.playerMuted, cfg.Mutes ~= false, function(playerId, by, muted, seconds)
    local target = math.tointeger(tonumber(playerId))
    local title = muted and L.muted or not muted and L.unmuted
    if not target or not title then
        return
    end
    by, seconds = math.tointeger(tonumber(by)), math.tointeger(tonumber(seconds))
    local message = {}
    if muted and seconds and L.mutedFor then
        message[1] = L.mutedFor:format(seconds)
    end
    if by == 0 then
        message[#message + 1] = L.mutedByScript
    end
    Logs.write({
        category = "admin",
        event = muted and "voice:muted" or "voice:unmuted",
        title = title,
        message = #message > 0 and table.concat(message, ", ") or nil,
        actor = by and by > 0 and by or nil,
        target = target,
    })
end)

---@param route string|false|nil
---@param step string
---@param label string the text in Config.Labels
---@param own boolean|nil the caller did it
local function request(route, step, label, own)
    listen(route, cfg.Requests ~= false, function(what, by)
        if type(what) ~= "table" or not L[label] or not L.request then
            return
        end
        local caller = what.playerId
        by = own and caller or by
        local message = L.request:format(tostring(what.service), tostring(what.id))
        if not what.number and L.requestHidden then
            message = ("%s, %s"):format(message, L.requestHidden)
        end
        --@ Closed on the board of the police or the medics, nobody is named as the one who did it
        local taker = not by and what.taker and L.requestWith and People.resolve(what.taker)
        local name = taker and (taker.char or taker.name)
        Logs.write({
            category = "phone",
            event = "phone:request_" .. step,
            title = L[label],
            message = message,
            actor = by,
            target = caller ~= by and caller or nil,
            fields = name and { { name = L.requestWith, value = name } } or nil,
            refs = { "request:" .. tostring(what.id), "phone_service:" .. tostring(what.service) },
        })
    end)
end

request(Config.EventRoute.requestOpened, "opened", "requestOpened", true)
request(Config.EventRoute.requestTaken, "taken", "requestTaken")
request(Config.EventRoute.requestBack, "back", "requestBack")
request(Config.EventRoute.requestClosed, "closed", "requestClosed")

AddEventHandler("playerDropped", function()
    jobAt[source] = nil
end)
