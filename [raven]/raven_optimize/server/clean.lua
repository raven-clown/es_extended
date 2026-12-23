local Clean = OptimizeClean

local rules, order = {}, {}
local last = {}
local busy = false

local function number(value, fallback, least)
    value = tonumber(value)
    return value and value >= least and value < math.huge and math.floor(value) or fallback
end

local DEFAULTS <const> = {
    batch = number(Config.CleanBatch, 500, 1),
    pause = number(Config.CleanPause, 200, 0),
    most = number(Config.CleanMost, 200000, 1),
    never = type(Config.CleanNever) == "table" and Config.CleanNever or {},
}

for name, raw in pairs(Config.Clean or {}) do
    if type(raw) ~= "table" or raw.enabled ~= false then
        local rule, problem = Clean.read(tostring(name), raw, DEFAULTS)
        if rule then
            rules[rule.name] = rule
            order[#order + 1] = rule.name
        else
            Console.error("clean", "Config.Clean.%s %s, it is left out", tostring(name), problem)
        end
    end
end
table.sort(order)

--@ Looks at the table every time, it can be made or changed while the server runs
local function prepare(rule)
    local problem = Clean.fit(rule, Config.DatabaseColumns(rule.table))
    if not problem and (rule.kind == "seconds" or rule.kind == "ms") then
        problem = Clean.unit(rule, Config.DatabaseNewest(rule))
    end
    return problem
end

local function delete(rule, result)
    local after
    while result.rows < rule.most do
        local began = GetGameTimer()
        local limit = math.min(rule.batch, rule.most - result.rows)
        local ids = Config.DatabaseOld(rule, after, limit)
        if #ids == 0 then
            return
        end
        result.rows = result.rows + Config.DatabaseDelete(rule, ids)
        after = ids[#ids]
        if #ids < limit then
            return
        end
        Wait(math.max(rule.pause, GetGameTimer() - began))
    end
    result.more = true
end

local function save(...)
    Console.save("clean", ...)
end

---@param count boolean only count, whatever the rule says
---@param say function where the result is told
local function clean(rule, count, say)
    local began, result = GetGameTimer(), { rows = 0, try = count or rule.try }
    local ok, problem = pcall(function()
        local wrong = prepare(rule)
        if wrong then
            return wrong
        end
        if result.try then
            result.rows = Config.DatabaseCount(rule)
        else
            delete(rule, result)
        end
    end)
    result.ms = GetGameTimer() - began
    result.at = os.date("%d.%m. %H:%M")
    last[rule.name] = result
    if not result.try and result.rows > 0 then
        RavenHooks.run("OnCleaned", rule.name, result.rows, result.ms)
    end
    if problem then
        result.problem = tostring(problem)
        return Console.error("clean", "%s: %s%s", rule.name, result.problem,
            not ok and result.rows > 0 and (", %d rows were deleted before"):format(result.rows) or "")
    end
    if result.try then
        say("%s: %d rows are older than %s, nothing was deleted (%s)", rule.name, result.rows, Clean.age(rule.age), Console.time(result.ms))
    elseif result.rows > 0 then
        say("%s: %d rows older than %s deleted in %s%s", rule.name, result.rows, Clean.age(rule.age), Console.time(result.ms),
            result.more and ", there may be more for the next run" or "")
    elseif say ~= save then
        say("%s: nothing is older than %s", rule.name, Clean.age(rule.age))
    end
end

---@param names table
---@return boolean started false while another run goes on
local function start(names, count, say, planned)
    if busy then
        return false
    end
    busy = true
    CreateThread(function()
        for _, name in ipairs(names) do
            if not planned or RavenHooks.allow("WillClean", name) then
                clean(rules[name], count, say)
                Wait(DEFAULTS.pause)
            end
        end
        busy = false
    end)
    return true
end

local function planned()
    if #order > 0 and not start(order, false, save, true) then
        Console.warning("clean", "the run before is not done yet, this one is left out")
    end
end

local function wait()
    local left = Clean.untilNext(Config.CleanAt or {}, os.date("*t"))
    if left then
        SetTimeout(left * 1000, function()
            planned()
            --@ A timer can fire a moment early, half a minute later that time is over
            SetTimeout(30000, wait)
        end)
    end
end

local function list()
    if #order == 0 then
        return Console.reply("Config.Clean has no table that is turned on")
    end
    for _, name in ipairs(order) do
        local rule, before = rules[name], last[name]
        local told = "has not run yet"
        if before then
            told = before.problem or ("%s: %d rows %s"):format(before.at, before.rows, before.try and "would go" or "deleted")
        end
        Console.reply("%s: %s, older than %s, %s. %s", name, rule.table, Clean.age(rule.age), rule.try and "only counts" or "deletes", told)
    end
end

if Config.CleanCommand then
    RegisterCommand(Config.CleanCommand, function(playerId, args)
        if playerId ~= 0 then
            return
        end
        local act, name = args[1], args[2]
        if act == nil then
            return list()
        end
        if act ~= "try" and act ~= "run" then
            return Console.reply("%s, %s try [name] or %s run [name]", Config.CleanCommand, Config.CleanCommand, Config.CleanCommand)
        end
        if name and not rules[name] then
            return Console.reply("there is no %s in Config.Clean, or it is turned off", name)
        end
        if #order == 0 then
            return list()
        end
        if not start(name and { name } or order, act == "try", Console.reply) then
            Console.reply("a run is still going on")
        end
    end, true)
end

for _, text in ipairs(Config.CleanAt or {}) do
    if not Clean.clock(text) then
        Console.error("clean", "Config.CleanAt: %s is not a time like 05:30", tostring(text))
    end
end

Config.DatabaseReady(function()
    if #order == 0 then
        return
    end
    wait()
    local minutes = tonumber(Config.CleanAfterStart)
    if minutes and minutes >= 0 then
        SetTimeout(math.floor(minutes * 60000), planned)
    end
end)

Console.loaded(#order, "tables to clean")
