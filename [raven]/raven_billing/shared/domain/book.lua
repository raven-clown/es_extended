BillBook = {}

--@ Reads the config. The server and the client read the same files and get the same numbers, so only numbers travel between them

local Things, Features, Bill = RavenThings, BillFeatures, BillBill
local whole = Things.whole

local AGENCY <const>, TEMPLATE <const>, KIND <const>, POINT <const> = {}, {}, {}, {}
for list, names in pairs({
    [AGENCY] = { "enable", "label", "kinds", "duty", "distance", "grades", "templates", "custom", "account", "cancel", "judge", "office", "high", "minutes", "accept", "limits", "color" },
    [TEMPLATE] = { "code", "label", "min", "max", "amount" },
    [KIND] = { "minutes", "accept", "answer" },
    [POINT] = { "name", "enable", "window", "label", "points", "radius", "marker", "blip", "title", "text", "ped", "object", "jobs" },
}) do
    for _, name in ipairs(names) do
        list[name] = true
    end
end

local HARD_MOST <const> = 1000000000000
local RADIUS <const> = 1.5

local function sorted(list)
    local names = {}
    for name in pairs(type(list) == "table" and list or {}) do
        if type(name) == "string" then
            names[#names + 1] = name
        end
    end
    table.sort(names, Things.before)
    return names
end

local function known(raw, fields, say)
    for field in pairs(raw) do
        if not fields[field] then
            say("does not know %s", tostring(field))
        end
    end
end

---@param config table
---@param warn? fun(what: string, text: string)
function BillBook.new(config, warn)
    local self = { agencies = {}, points = {}, kinds = {} }
    local byName = {}

    local function sayer(what)
        return function(text, ...)
            if warn then
                warn(what, select("#", ...) > 0 and text:format(...) or text)
            end
        end
    end

    self.features = Features.read(config.Features, sayer("Config.Features"))
    local dispute, hold = self.features.dispute, self.features.hold
    if dispute then
        local kinds = {}
        for _, name in ipairs(dispute.kinds) do
            if Bill.KIND[name] then
                kinds[Bill.KIND[name]] = true
            else
                sayer("Config.Features")("dispute.kinds does not know %s", tostring(name))
            end
        end
        self.features.dispute = { hours = dispute.hours, staff = dispute.staff, kinds = kinds }
        --@ The money has to be here as long as somebody can still get it back
        if hold and hold.hours < dispute.hours then
            sayer("Config.Features")("hold.hours is shorter than dispute.hours, %d is used", dispute.hours)
            hold.hours = dispute.hours
        end
    end
    if self.features.plan and not self.features.collect then
        sayer("Config.Features")("plan needs collect, nobody would take the instalments. It is turned off")
        self.features.plan = false
    end

    --@ A whole number in its range, or what is used instead
    local function number(value, least, most, instead, say, what)
        if value == nil then
            return instead
        end
        local read = whole(value, least, most)
        if not read then
            say("%s has to be a whole number from %d to %d, %s is used", what, least, most, tostring(instead))
        end
        return read or instead
    end

    local rules = type(config.Kinds) == "table" and config.Kinds or {}
    for index, name in ipairs(Bill.KINDS) do
        local raw, say = type(rules[name]) == "table" and rules[name] or {}, sayer("Config.Kinds." .. name)
        known(raw, KIND, say)
        self.kinds[index] = {
            index = index, name = name, minutes = number(raw.minutes, 0, 43200, 30, say, "minutes"), accept = raw.accept == true,
            answer = number(raw.answer, 10, 3600, 120, say, "answer"),
        }
    end
    for name in pairs(rules) do
        if not Bill.KIND[name] then
            sayer("Config.Kinds")("does not know %s", tostring(name))
        end
    end

    ---@return table { again = seconds, issuer = { count, sum }, target = { count, sum } }
    local function readLimits(raw, base, say)
        raw = type(raw) == "table" and raw or {}
        local out = { again = number(raw.again, 0, 60, base and base.again // 60 or 10, say, "limits.again") * 60 }
        for _, name in ipairs({ "issuer", "target" }) do
            local one, under = type(raw[name]) == "table" and raw[name] or {}, base and base[name] or { count = 0, sum = 0 }
            out[name] = {
                count = number(one.count, 0, 10000, under.count, say, "limits." .. name .. ".count"),
                sum = number(one.sum, 0, HARD_MOST, under.sum, say, "limits." .. name .. ".sum"),
            }
        end
        return out
    end
    self.limits = readLimits(config.Limits, nil, sayer("Config.Limits"))
    self.high = number(config.Limits and config.Limits.high, 0, HARD_MOST, 0, sayer("Config.Limits"), "high")

    local function readTemplates(raw, say)
        local out, seen = {}, {}
        for i, entry in ipairs(type(raw) == "table" and raw or {}) do
            local function wrong(text, ...)
                say("template " .. i .. " " .. text, ...)
            end
            if type(entry) ~= "table" or type(entry.code) ~= "string" or not entry.code:match("^[%w_]+$") or #entry.code > 32 or seen[entry.code] then
                wrong("needs a code of its own of letters, numbers and _, 32 at most. It is left out")
            else
                known(entry, TEMPLATE, wrong)
                local min = number(entry.amount or entry.min, 1, HARD_MOST, 1, wrong, "min")
                local max = number(entry.amount or entry.max, min, HARD_MOST, min, wrong, "max")
                seen[entry.code] = true
                out[#out + 1] = { index = #out + 1, code = entry.code, label = tostring(entry.label or entry.code), min = min, max = max }
            end
        end
        return out, seen
    end

    local function readGrades(raw, say)
        local out = {}
        for grade, most in pairs(type(raw) == "table" and raw or {}) do
            local value = most == true and 0 or whole(most, 1, HARD_MOST)
            if not whole(grade, 0, 1000) or not value then
                say("grades has to look like { [0] = 5000, [2] = 50000 }, %s is left out", tostring(grade))
            else
                out[grade] = value
            end
        end
        return out
    end

    for _, name in ipairs(sorted(config.Agencies)) do
        local raw, say = config.Agencies[name], sayer("Config.Agencies." .. name)
        if type(raw) ~= "table" or #name > 48 then
            say("has to be a table with a name of 48 letters at most")
        elseif raw.enable ~= false then
            known(raw, AGENCY, say)
            local kinds = {}
            for _, kind in ipairs(Things.listOf(raw.kinds)) do
                if kind ~= "fine" and kind ~= "invoice" then
                    say("kinds can only be \"fine\" and \"invoice\", not %s", tostring(kind))
                else
                    kinds[#kinds + 1] = Bill.KIND[kind]
                end
            end
            if #kinds == 0 then
                say("needs kinds, it writes no bills")
            end
            local templates, codes = readTemplates(raw.templates, say)
            local custom = raw.custom == true and 0 or whole(raw.custom, 0, 1000) or false
            if #templates == 0 and custom == false then
                say("has no templates, so custom is on for every grade")
                custom = 0
            end
            local agency = {
                index = #self.agencies + 1, name = name, label = tostring(raw.label or name), kinds = kinds, duty = raw.duty ~= false,
                distance = tonumber(raw.distance) or 10.0, grades = readGrades(raw.grades, say), templates = templates, custom = custom, byCode = {},
                account = type(raw.account) == "string" and raw.account ~= "" and #raw.account <= 64 and raw.account or "",
                cancel = whole(raw.cancel, 0, 1000) or false, high = whole(raw.high, 0, 1000) or false,
                minutes = raw.minutes ~= nil and number(raw.minutes, 0, 43200, nil, say, "minutes") or nil, accept = raw.accept,
                limits = readLimits(raw.limits, self.limits, say),
            }
            for _, right in ipairs({ "judge", "office" }) do
                if raw[right] == nil then
                    agency[right] = agency.cancel
                else
                    agency[right] = whole(raw[right], 0, 1000) or false
                end
            end
            if raw.account == nil then
                say("has no account, what it collects is gone. Write account = false when that is wanted")
            end
            if next(agency.grades) == nil then
                say("needs grades, nobody can write bills for it")
            end
            for _, template in ipairs(templates) do
                agency.byCode[template.code] = codes[template.code] and template
            end
            self.agencies[agency.index], byName[name] = agency, agency
        end
    end

    ---@return table|nil
    function self.agency(name)
        return byName[name]
    end

    --@ Whether bills of the kind exist at all
    function self.has(index)
        return self.features[Bill.KINDS[index]] ~= false
    end

    --@ What an agency can write now, switches included
    function self.writes(agency)
        local out = {}
        for _, kind in ipairs(agency.kinds) do
            if self.has(kind) then
                out[#out + 1] = kind
            end
        end
        return out
    end

    --@ How long the player has, and whether they are asked first
    ---@return integer seconds, boolean asks
    function self.terms(kindIndex, agency)
        local kind = self.kinds[kindIndex]
        local asks = kind.accept
        if agency and agency.accept ~= nil then
            asks = agency.accept == true
        end
        return (agency and agency.minutes or kind.minutes) * 60, asks and Bill.KINDS[kindIndex] == "invoice"
    end

    for i, raw in ipairs(self.features.points and type(config.Points) == "table" and config.Points or {}) do
        local say = sayer("Config.Points " .. i)
        if type(raw) == "table" and raw.enable ~= false then
            known(raw, POINT, say)
            if raw.window ~= "bills" and raw.window ~= "pad" and raw.window ~= "office" then
                say("window has to be \"bills\", \"pad\" or \"office\", it is left out")
            else
                local list = {}
                local one = raw.points
                if one ~= nil and (type(one) ~= "table" or one.x) then
                    one = { one }
                end
                for _, coords in ipairs(one or {}) do
                    list[#list + 1] = coords
                end
                if #list == 0 then
                    say("needs points, it is left out")
                else
                    self.points[#self.points + 1] = {
                        index = #self.points + 1, name = tostring(raw.name or "bills" .. i), window = raw.window, label = raw.label, points = list, radius = tonumber(raw.radius) or RADIUS,
                        marker = raw.marker, blip = raw.blip, title = raw.title, text = raw.text, ped = raw.ped, object = raw.object, jobs = raw.jobs,
                    }
                end
            end
        end
    end

    --@ { money, bank } in the order of Config.Collect.order, and whether other accounts come after them
    self.order, self.others = {}, false
    local names = { money = config.Money and config.Money.cash or "money", bank = config.Money and config.Money.main or "bank" }
    self.names = names
    for _, name in ipairs(config.Collect and Things.listOf(config.Collect.order) or {}) do
        if name == "accounts" then
            self.others = true
        elseif names[name] then
            self.order[#self.order + 1] = name
        else
            sayer("Config.Collect.order")("does not know %s", tostring(name))
        end
    end
    if #self.order == 0 then
        self.order = { "money", "bank" }
    end
    local collect, say = config.Collect or {}, sayer("Config.Collect")
    self.collect = {
        keep = number(collect.keep, 0, HARD_MOST, 2000, say, "keep"), join = number(collect.join, 1, 3600, 60, say, "join"),
        income = number(collect.income, 1, 3600, 10, say, "income"), sweep = number(collect.sweep, 30, 86400, 300, say, "sweep"),
        atOnce = number(collect.atOnce, 1, 100, 8, say, "atOnce"), accounts = {},
    }
    for _, kind in ipairs(Things.listOf(collect.accounts)) do
        self.collect.accounts[kind] = true
    end

    return self
end

return BillBook
