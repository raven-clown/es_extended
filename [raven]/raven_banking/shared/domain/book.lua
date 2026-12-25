BankBook = {}

--@ Reads the kinds, channels and places of the config. The server and the client read the same files and get the same numbers, so
--@ only numbers travel between them

local Things, Limits, Number, Rights, Features = RavenThings, BankLimits, BankNumber, BankRights, BankFeatures
local listOf, whole = Things.listOf, Things.whole

local RADIUS <const> = 1.5
--@ ATMs that came in with /bankscan have the number of their row on top of this
BankBook.FOUND = 100000
--@ An ATM prop the server does not know, only with Config.Strict = false
BankBook.LOOSE = 99999

BankBook.AMOUNTS = { "deposit", "withdraw", "transfer" }
BankBook.SWITCHES = { "history", "open", "close", "settings", "members" }

local PLACE <const>, CHANNEL <const>, KIND <const> = {}, {}, {}
for _, name in ipairs({
    "name", "enable", "channel", "label", "points", "radius", "models", "object", "ped", "marker", "blip", "title", "text", "jobs",
    "require", "accounts", "hours", "bucket", "deposit", "withdraw", "transfer", "history", "open", "close", "settings", "members", "features",
    "pays", "amount",
}) do
    PLACE[name] = true
end
for _, name in ipairs({ "screen", "label", "quick", "deposit", "withdraw", "transfer", "history", "open", "close", "settings", "members", "features" }) do
    CHANNEL[name] = true
end
for _, name in ipairs({ "enable", "label", "prefix", "color", "create", "share", "close", "jobs", "gangs" }) do
    KIND[name] = true
end

local SCREENS <const> = { atm = true, branch = true, sign = true }
local SHARE <const> = { most = true, default = true, ask = true, perPlayer = true, equal = true }
local CLOSE <const> = { both = true, split = true, days = true }

local function sorted(list)
    local names = {}
    for name in pairs(list or {}) do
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
function BankBook.new(config, warn)
    local self = { kinds = {}, channels = {}, places = {}, colors = {} }
    local byKind, byChannel, byPlace, byColor = {}, {}, {}, {}

    local function sayer(what)
        return function(text, ...)
            if warn then
                warn(what, select("#", ...) > 0 and text:format(...) or text)
            end
        end
    end

    self.features = Features.read(config.Features, sayer("Config.Features"))
    local bySet
    self.sets, bySet = Rights.sets(config.RightSets, sayer("Config.RightSets"))

    for i, color in ipairs(config.Colors or {}) do
        self.colors[i] = color
        byColor[color.name] = i
    end

    --@ Who else can use accounts of the kind. nil when only the owner does
    local function readShare(raw, say)
        local share = raw.share
        if not share then
            return nil
        end
        if type(share) ~= "table" then
            return say("share has to be a table")
        end
        known(share, SHARE, function(text, ...)
            say("share " .. text, ...)
        end)
        local out = { equal = share.equal == true, ask = share.ask ~= false, perPlayer = whole(share.perPlayer or 0, 0, 1000) or 1 }
        out.most = out.equal and 2 or whole(share.most or 5, 2, 200)
        if out.equal and share.most and share.most ~= 2 then
            say("share.equal is for two, most is not used")
        end
        if not out.most then
            say("share.most has to be a whole number from 2 to 200, 2 is used")
            out.most = 2
        end
        if out.equal then
            out.rights, out.ask = Rights.ALL, true
        else
            local set = bySet[share.default]
            if not set then
                say("share.default is %s, which is not in Config.RightSets. New members start without rights", tostring(share.default))
            end
            out.rights, out.default = set and set.rights or 0, set and set.name or nil
        end
        return out
    end

    local function readClose(raw, say, share)
        local close = raw.close
        if not close then
            return {}
        end
        if type(close) ~= "table" or not share or not share.equal then
            say("close is only for kinds with share = { equal = true }, it is not used")
            return {}
        end
        known(close, CLOSE, function(text, ...)
            say("close " .. text, ...)
        end)
        local days = close.days ~= false and (whole(close.days or 7, 1, 365) or 7) or nil
        return { both = close.both == true, split = close.split == true, days = days }
    end

    local function readKind(name)
        local raw, say = config.Accounts[name], sayer("Config.Accounts." .. name)
        if not name:match("^[%w_]+$") or #name > 16 then
            return say("needs a name of letters, numbers and _, 16 at most")
        end
        if name == BankEnvelope.KIND then
            return say("has a name the bank uses itself, take another one")
        end
        if raw.enable == false and name ~= "main" then
            return
        end
        known(raw, KIND, say)
        if not Number.prefixOk(raw.prefix) then
            return say("needs a prefix of 1 to 4 digits, not starting with 0")
        end
        for _, other in ipairs(self.kinds) do
            if other.prefix:sub(1, #raw.prefix) == raw.prefix or raw.prefix:sub(1, #other.prefix) == other.prefix then
                return say("has the prefix %s, %s begins the same way", raw.prefix, other.name)
            end
        end
        if raw.color and not byColor[raw.color] then
            say("color %s is not in Config.Colors", tostring(raw.color))
        end
        local kind = { index = #self.kinds + 1, name = name, label = raw.label or name, prefix = raw.prefix, color = byColor[raw.color] or 1 }
        local create = raw.create
        if create and name ~= "main" then
            local price = type(create.price) == "table" and (create.price[1] or create.price) or nil
            local count = price and whole(price.count, 0, 1000000000000)
            local account = price and (price.account or "bank")
            if price and (not count or account ~= "bank" and account ~= "money") then
                say("create.price has to look like { account = \"bank\", count = 5000 }, nobody can open this kind")
            else
                kind.create = {
                    most = whole(create.most or 0, 0, 1000) or 1,
                    price = count and count > 0 and { cash = account == "money", count = count } or nil,
                    jobs = create.jobs,
                    require = create.require,
                }
            end
        end
        if name ~= "main" then
            kind.share = readShare(raw, say)
            kind.close = readClose(raw, say, kind.share)
            if raw.jobs then
                kind.jobs, kind.create = {}, nil
                if kind.share and kind.share.equal then
                    say("an account of a job can not be equal, only the job uses it")
                    kind.share = nil
                end
                for job, entry in pairs(type(raw.jobs) == "table" and raw.jobs or {}) do
                    kind.jobs[job] = type(job) == "string" and #job <= 50 and Rights.job(job, entry, bySet, say) or nil
                end
            end
            if raw.gangs then
                if self.gangs then
                    return say("has gangs, but %s has them already", self.gangs.name)
                end
                if raw.create or raw.share or raw.close or raw.jobs then
                    say("an account of a gang belongs to the gang, create, share, close and jobs are not used")
                end
                kind.create, kind.share, kind.close, kind.jobs = nil, nil, {}, nil
                kind.gangs, self.gangs = Rights.gangs(raw.gangs, say), kind
            end
        else
            kind.close = {}
        end
        self.kinds[kind.index], byKind[name] = kind, kind
    end

    --@ The main account is always the first
    assert(type(config.Accounts) == "table" and config.Accounts.main, "Config.Accounts needs main")
    readKind("main")
    for _, name in ipairs(sorted(config.Accounts)) do
        if name ~= "main" then
            readKind(name)
        end
    end
    if self.features.gang and not self.gangs then
        sayer("Config.Features")("gang needs a kind with gangs in Config.Accounts")
    end
    local function goals(features, say)
        for _, name in pairs(features.goal and features.goal.kinds or {}) do
            if not byKind[name] then
                say("goal.kinds has %s, which is not in Config.Accounts", name)
            end
        end
    end
    goals(self.features, sayer("Config.Features"))

    local function rules(raw, say, base)
        local out = {}
        for _, action in ipairs(BankBook.AMOUNTS) do
            local value = raw[action]
            if base then
                --@ Single fields of a place go on top of the ones of its channel
                local under = base[action]
                if value == nil then
                    value = under
                elseif type(value) == "table" and type(under) == "table" then
                    local both = {}
                    for name, entry in pairs(under) do
                        both[name] = entry
                    end
                    for name, entry in pairs(value) do
                        both[name] = entry
                    end
                    value = both
                end
            end
            out[action] = Limits.read(value, say, action)
        end
        for _, action in ipairs(BankBook.SWITCHES) do
            local value = raw[action]
            if value == nil and base then
                value = base[action]
            end
            out[action] = value == true
        end
        out.features = Features.read(raw.features, say, base and base.features or self.features)
        if type(raw.features) == "table" and type(raw.features.goal) == "table" then
            goals(out.features, say)
        end
        return out
    end

    for _, name in ipairs(sorted(config.Channels)) do
        local raw, say = config.Channels[name], sayer("Config.Channels." .. name)
        known(raw, CHANNEL, say)
        local screen = raw.screen
        if screen ~= false and not SCREENS[screen] then
            say("screen has to be \"atm\", \"branch\", \"sign\" or false")
            screen = "branch"
        end
        local channel = { index = #self.channels + 1, name = name, label = raw.label or name, screen = screen or nil, quick = {} }
        for i, amount in ipairs(raw.quick or {}) do
            channel.quick[i] = whole(amount, 1, 1000000000000)
        end
        channel.rules = rules(raw, say)
        channel.base = setmetatable({ features = channel.rules.features }, { __index = raw })
        self.channels[channel.index], byChannel[name] = channel, channel
    end

    local function readPoints(raw, radius, say)
        local out = {}
        local list = type(raw) == "table" and raw.x == nil and raw or { raw }
        if raw == nil then
            list = {}
        end
        for i, entry in ipairs(list) do
            local coords = type(entry) == "table" and entry.coords or entry
            local ok, x, y, z = pcall(function()
                return tonumber(coords.x), tonumber(coords.y), tonumber(coords.z)
            end)
            if ok and x and y and z then
                local heading = select(2, pcall(function()
                    return coords.w
                end))
                out[#out + 1] = {
                    index = i, coords = { x = x, y = y, z = z }, heading = tonumber(heading) or type(entry) == "table" and tonumber(entry.heading) or nil,
                    radius = type(entry) == "table" and tonumber(entry.radius) or radius,
                }
            else
                say("point %d has no coords", i)
            end
        end
        return out
    end

    for i, raw in ipairs(config.Places or {}) do
        local name = type(raw) == "table" and raw.name
        local say = sayer(("Config.Places %s"):format(name or i))
        local function read()
            if type(name) ~= "string" or not name:match("^[%w_]+$") or #name > 32 then
                return say("needs a name of letters, numbers and _, 32 at most")
            end
            if byPlace[name] then
                return say("there are two with this name, the second one is left out")
            end
            known(raw, PLACE, say)
            local channel = byChannel[raw.channel]
            if not channel then
                return say("has the channel %s, which is not in Config.Channels", tostring(raw.channel))
            end
            if not channel.screen then
                return say("has the channel %s, which has no screen", raw.channel)
            end
            if (channel.screen == "sign") ~= (raw.pays ~= nil) then
                return say("needs a channel with the screen \"sign\" and pays together")
            end
            if raw.pays ~= nil and type(raw.pays) ~= "string" then
                return say("pays has to be \"job:mechanic\" or the number of an account as a text")
            end
            if raw.amount ~= nil and not whole(raw.amount, 1, 1000000000000) then
                return say("amount has to be a whole number from 1")
            end
            local radius = tonumber(raw.radius) or RADIUS
            local place = {
                index = #self.places + 1, name = name, channel = channel, label = raw.label or channel.label, named = raw.label ~= nil,
                points = readPoints(raw.points, radius, say), radius = radius, at = {}, found = {}, models = listOf(raw.models), object = raw.object, ped = raw.ped,
                marker = raw.marker, blip = raw.blip, title = raw.title, text = raw.text, jobs = raw.jobs, require = raw.require, bucket = raw.bucket,
                rules = rules(raw, say, channel.base), pays = raw.pays, amount = raw.amount and whole(raw.amount, 1, 1000000000000) or nil,
            }
            for _, point in ipairs(place.points) do
                place.at[point.index] = point
            end
            if raw.hours then
                place.hours = Things.readOpen(raw.hours, say)
                if not place.hours then
                    return
                end
            end
            if raw.accounts then
                place.kinds = {}
                for _, kind in ipairs(listOf(raw.accounts)) do
                    if byKind[kind] then
                        place.kinds[kind] = true
                    else
                        say("accounts: there is no %s in Config.Accounts", tostring(kind))
                    end
                end
            end
            if #place.points == 0 and #place.models == 0 then
                return say("has no points and no models")
            end
            self.places[place.index], byPlace[name] = place, place
        end
        if type(raw) == "table" and raw.enable ~= false then
            read()
        end
    end

    function self.kind(name)
        return byKind[name]
    end

    function self.set(name)
        return bySet[name]
    end

    --@ The kind whose accounts belong to this job
    function self.kindOfJob(job)
        for _, kind in ipairs(self.kinds) do
            if kind.jobs and kind.jobs[job] then
                return kind
            end
        end
        return nil
    end

    --@ Whether a player can open accounts of the kind at all, and how many
    ---@return integer|nil most 0 is no limit
    function self.opens(kind, features, job, grade)
        if kind.jobs then
            local entry = job and kind.jobs[job]
            return features.agency and entry and entry.most > 1 and entry.manages(grade or 0) and entry.most or nil
        end
        if not kind.create or kind.share and not features.share or not Things.jobOk(kind.create.jobs, job, grade) then
            return nil
        end
        return kind.create.most
    end

    --@ A sign is only there while signs are on
    function self.stands(place)
        return not place.pays or place.rules.features.signs ~= false
    end

    function self.place(name)
        return byPlace[name]
    end

    function self.channel(name)
        return byChannel[name]
    end

    --@ An ATM that staff added in the game
    ---@param model integer|nil Which of the models of the place stands there, nil when the map has it
    function self.found(name, id, x, y, z, heading, model)
        local place = byPlace[name]
        if not place then
            return nil
        end
        local point = { index = BankBook.FOUND + id, coords = { x = x, y = y, z = z }, radius = place.radius, heading = heading, model = model and place.models[model] or nil }
        if place.at[point.index] then
            return nil
        end
        place.at[point.index] = point
        place.points[#place.points + 1] = point
        return point
    end

    --@ Staff took it away
    function self.lost(name, index)
        local place = byPlace[name]
        if not place or index < BankBook.FOUND or not place.at[index] then
            return nil
        end
        local point = place.at[index]
        place.at[index] = nil
        for i = #place.points, 1, -1 do
            if place.points[i] == point then
                table.remove(place.points, i)
            end
        end
        return point
    end

    --@ Whether an ATM is known already
    function self.near(place, x, y, z, reach)
        for _, point in ipairs(place.points) do
            local c = point.coords
            if (c.x - x) ^ 2 + (c.y - y) ^ 2 + (c.z - z) ^ 2 <= reach * reach then
                return point
            end
        end
        return nil
    end

    --@ Whether accounts of this kind can be used at the place
    function self.takes(place, kind)
        return place.kinds == nil or place.kinds[kind] == true
    end

    return self
end

return BankBook
