BattleSettings = {}

--@ Reads the config once. What is wrong in it is said and replaced, so nothing that runs later has to look again

local Settings, Read, Arena, Weapons, Boards = BattleSettings, BattleRead, BattleArena, BattleWeapons, BattleBoards

Settings.WEAPONS = { "melee", "all", "kit" }
Settings.LOCKERS = { "none", "personal", "gang", "both" }
Settings.LOOKS = { "theme", "slant" }
Settings.OPEN = { "all", "own" }
Settings.TELL = { "all", "gangs" }
Settings.STATS = { "kills", "deaths", "assists", "revives", "damage", "first", "best", "clutch" }
--@ The most people one side can have
Settings.MOST = 30

local function range(say, where, raw, usual, least, most, step)
    raw = Read.table(say, where, raw)
    local low = Read.whole(say, where .. ".least", raw.least, least, least, most)
    local high = Read.whole(say, where .. ".most", raw.most, most, low, most)
    return {
        least = low, most = high, step = Read.whole(say, where .. ".step", raw.step, step or 1, 1, 1000),
        usual = Read.whole(say, where .. ".usual", raw.usual, math.max(low, math.min(high, usual)), low, high),
    }
end

local function room(say, raw)
    raw = Read.table(say, "Config.Room", raw)
    local out = {
        size = range(say, "Config.Room.size", raw.size, 5, 1, Settings.MOST),
        need = range(say, "Config.Room.need", raw.need, 3, 1, 25),
        time = range(say, "Config.Room.time", raw.time, 300, 10, 3600, 30),
        revives = range(say, "Config.Room.revives", raw.revives, 1, 0, 30),
        weapons = Read.word(say, "Config.Room.weapons", raw.weapons, 1, Settings.WEAPONS),
        locker = Read.word(say, "Config.Room.locker", raw.locker, 4, Settings.LOCKERS),
        auto = raw.auto ~= false, call = raw.call ~= false, friendly = raw.friendly == true,
        wait = Read.whole(say, "Config.Room.wait", raw.wait, 300, 10, 7200),
        enough = Read.number(say, "Config.Room.enough", raw.enough, 0.6, 0, 1),
        countdown = Read.whole(say, "Config.Room.countdown", raw.countdown, 10, 0, 300),
        ask = Read.whole(say, "Config.Room.ask", raw.ask, 20, 3, 120),
        open = Read.whole(say, "Config.Room.open", raw.open, 20, 1, 200),
        each = Read.whole(say, "Config.Room.each", raw.each, 2, 1, 200),
        sizes = {},
    }
    for _, size in ipairs(Read.table(say, "Config.Room.sizes", raw.sizes)) do
        size = math.tointeger(tonumber(size))
        if size and size >= out.size.least and size <= out.size.most then
            out.sizes[#out.sizes + 1] = size
        end
    end
    return out
end

local function points(say, raw)
    raw = Read.table(say, "Config.Points", raw)
    local most = Read.whole(say, "Config.Points.most", raw.most, 20, 0, 100000)
    local function set(where, entry, usual)
        entry = Read.table(say, where, entry)
        local out = {}
        for _, name in ipairs({ "win", "draw", "lose" }) do
            out[name] = Read.whole(say, ("%s.%s"):format(where, name), entry[name], usual[name], 0, 100000)
        end
        return out
    end
    local usual = set("Config.Points", raw, { win = 3, draw = 1, lose = 0 })
    local modes = Read.table(say, "Config.Points.modes", raw.modes)
    return {
        on = raw.on ~= false, change = raw.change ~= false, most = most,
        least = Read.whole(say, "Config.Points.least", raw.least, 3, 1, Settings.MOST), pair = Read.whole(say, "Config.Points.pair", raw.pair, 3, 0, 1000),
        group = type(raw.group) == "string" and raw.group or "event",
        modes = { set("Config.Points.modes.gangs", modes.gangs, usual), set("Config.Points.modes.citizens", modes.citizens, usual), set("Config.Points.modes.open", modes.open, usual) },
    }
end

local function awards(say, raw)
    local out, names = {}, {}
    for i, entry in ipairs(Read.table(say, "Config.Awards", raw)) do
        entry = type(entry) == "table" and entry or {}
        local fine = false
        for _, stat in ipairs(Settings.STATS) do
            fine = fine or stat == entry.stat
        end
        if type(entry.name) ~= "string" or names[entry.name] or not fine then
            say("the award %d needs a name of its own and a stat", i)
        else
            names[entry.name] = true
            out[#out + 1] = { name = entry.name, stat = entry.stat, least = Read.number(say, ("least of the award %s"):format(entry.name), entry.least, 1, 1, 1000000) }
        end
    end
    return out
end

local function buffs(say, raw)
    local out, of = {}, {}
    for name, entry in pairs(Read.table(say, "Config.Buffs", raw)) do
        entry = type(entry) == "table" and entry or {}
        local items = {}
        for _, item in ipairs(type(entry.items) == "table" and entry.items or {}) do
            items[#items + 1] = tostring(item)
        end
        out[#out + 1] = {
            name = tostring(name), icon = type(entry.icon) == "string" and entry.icon or "power", items = items,
            seconds = Read.number(say, ("seconds of the buff %s"):format(tostring(name)), entry.seconds, 20, 1, 86400),
        }
    end
    --@ Both sides count them the same way, byte for byte
    table.sort(out, function(a, b)
        for i = 1, math.min(#a.name, #b.name) do
            local x, y = a.name:byte(i), b.name:byte(i)
            if x ~= y then
                return x < y
            end
        end
        return #a.name < #b.name
    end)
    for i, entry in ipairs(out) do
        of[entry.name] = i
    end
    return out, of
end

--@ Council mode, the chat and what goes with them
local function council(say, config)
    local reports, watch, correct = Read.table(say, "Config.Reports", config.Reports), Read.table(say, "Config.Watch", config.Watch), Read.table(say, "Config.Correct", config.Correct)
    return {
        remind = Read.number(say, "Config.Reports.remind", reports.remind, 60, 5, 3600), length = Read.whole(say, "Config.Reports.length", reports.length, 160, 20, 200),
        every = Read.number(say, "Config.Reports.every", reports.every, 5, 0, 600), team = Read.number(say, "Config.Reports.team", reports.team, 1, 0, 600),
        shown = Read.number(say, "Config.Reports.shown", reports.shown, 10, 1, 120), calm = Read.number(say, "Config.Reports.calm", reports.calm, 10, 0, 600),
        pause = Read.whole(say, "Config.Reports.pause", reports.pause, 120, 5, 3600), most = Read.whole(say, "Config.Reports.most", reports.most, 100, 5, 1000),
    }, {
        speed = Read.number(say, "Config.Watch.speed", watch.speed, 12, 1, 200), fast = Read.number(say, "Config.Watch.fast", watch.fast, 45, 1, 500),
        names = Read.number(say, "Config.Watch.names", watch.names, 150, 5, 400), height = Read.number(say, "Config.Watch.height", watch.height, 20, 0, 300),
    }, {
        step = Read.whole(say, "Config.Correct.step", correct.step, 30, 5, 600), most = Read.whole(say, "Config.Correct.most", correct.most, 600, 5, 3600),
    }
end

--@ What stays after a match, and what is shown of it
local function memory(say, config, features)
    local history, ranking, stats = Read.table(say, "Config.History", config.History), Read.table(say, "Config.Ranking", config.Ranking), Read.table(say, "Config.Stats", config.Stats)
    local play, announce, extra = Read.table(say, "Config.Play", config.Play), Read.table(say, "Config.Announce", config.Announce), Read.table(say, "Config.Extra", config.Extra)
    local season, camera = Read.whole(say, "Config.Ranking.season", ranking.season, 3, 1, 12), Read.table(say, "Config.Play.camera", play.camera)
    if 12 % season ~= 0 then
        say("Config.Ranking.season has to be 1, 2, 3, 4, 6 or 12, 3 is used")
        season = 3
    end
    return {
        page = Read.whole(say, "Config.History.page", history.page, 20, 5, 50),
        ranking = {
            least = Read.whole(say, "Config.Ranking.least", ranking.least, 5, 1, 1000), season = season, rows = Read.whole(say, "Config.Ranking.rows", ranking.rows, 100, 3, 200),
            keep = Read.number(say, "Config.Ranking.keep", ranking.keep, 60, 5, 3600), period = Read.word(say, "Config.Ranking.period", ranking.period, Boards.PERIOD.month, Boards.PERIODS),
            sort = Read.word(say, "Config.Ranking.sort", ranking.sort, Boards.SORT.points, Boards.SORTS), extra = features.extra and ranking.extra ~= false,
        },
        stats = { open = Read.word(say, "Config.Stats.open", stats.open, 1, Settings.OPEN), line = Read.whole(say, "Config.Stats.line", stats.line, 20, 5, 50) },
        play = features.play and {
            within = Read.number(say, "Config.Play.within", play.within, 8, 1, 30) * 1000, lead = Read.number(say, "Config.Play.lead", play.lead, 2.5, 0, 10) * 1000,
            tail = Read.number(say, "Config.Play.tail", play.tail, 1.5, 0.2, 10) * 1000, near = Read.number(say, "Config.Play.near", play.near, 25, 0, 200),
            people = Read.whole(say, "Config.Play.people", play.people, 10, 1, 30), least = Read.number(say, "Config.Play.least", play.least, 20, 0, 1000), again = play.again ~= false,
            back = Read.number(say, "Config.Play.camera.back", camera.back, 4.2, 1, 20), up = Read.number(say, "Config.Play.camera.up", camera.up, 1.9, -1, 15),
        } or false,
        announce = Read.word(say, "Config.Announce.to", announce.to, 2, Settings.TELL),
        extra = { most = Read.whole(say, "Config.Extra.most", extra.most, 100000, 1, 1000000000), stats = Read.whole(say, "Config.Extra.stats", extra.stats, 20, 0, 100) },
    }
end

--@ Matches for later
local function plans(say, raw)
    raw = Read.table(say, "Config.Schedule", raw)
    local ahead = Read.number(say, "Config.Schedule.ahead", raw.ahead, 10, 0, 720) * 60
    return {
        ahead = ahead, wait = Read.number(say, "Config.Schedule.wait", raw.wait, 10, 0, 240) * 60,
        remind = raw.remind ~= false and math.min(ahead, Read.number(say, "Config.Schedule.remind", raw.remind, 1, 0, 720) * 60) or false,
        days = Read.whole(say, "Config.Schedule.days", raw.days, 14, 1, 366), most = Read.whole(say, "Config.Schedule.most", raw.most, 30, 1, 200),
        note = Read.whole(say, "Config.Schedule.note", raw.note, 40, 0, 60), every = BattleCalendar.read(say, raw.every),
    }
end

--@ Watching from outside
local function spectate(say, raw)
    raw = Read.table(say, "Config.Spectate", raw)
    local camera = Read.table(say, "Config.Spectate.camera", raw.camera)
    local near = Read.number(say, "Config.Spectate.camera.near", camera.near, 1.6, 0.5, 20)
    local far = Read.number(say, "Config.Spectate.camera.far", camera.far, math.max(12, near), near, 60)
    return {
        delay = math.floor(Read.number(say, "Config.Spectate.delay", raw.delay, 30, 5, 600) * 1000), usual = raw.usual ~= false, most = Read.whole(say, "Config.Spectate.most", raw.most, 50, 1, 500),
        steps = Read.whole(say, "Config.Spectate.steps", raw.steps, 4, 2, 10), names = Read.number(say, "Config.Spectate.names", raw.names, 60, 0, 400),
        on = raw.on ~= false and math.floor(Read.number(say, "Config.Spectate.on", raw.on, 2.5, 0, 60) * 1000) or false,
        camera = {
            near = near, far = far, usual = Read.number(say, "Config.Spectate.camera.usual", camera.usual, math.max(near, math.min(far, 4)), near, far),
            up = Read.number(say, "Config.Spectate.camera.up", camera.up, 0.6, -2, 5),
        },
    }
end

local function challenge(say, raw)
    raw = Read.table(say, "Config.Challenge", raw)
    return {
        answer = math.floor(Read.number(say, "Config.Challenge.answer", raw.answer, 10, 1, 120) * 60000), every = math.floor(Read.number(say, "Config.Challenge.every", raw.every, 5, 0, 1440) * 60000),
        rank = raw.rank == true, story = raw.story == true,
    }
end

---@param config table
---@param features table from BattleFeatures.read
---@param hashOf fun(name: string): integer
---@param say fun(text: string, ...: any)
---@return table
function Settings.read(config, features, hashOf, say)
    local lock = Read.table(say, "Config.Lock", config.Lock)
    local round, ring = Read.table(say, "Config.Round", config.Round), Read.table(say, "Config.Ring", config.Ring)
    local kills, pause = Read.table(say, "Config.Kills", config.Kills), Read.table(say, "Config.Break", config.Break)
    local assist, shrink = Read.table(say, "Config.Kills.assist", kills.assist), Read.table(say, "Config.Ring.shrink", ring.shrink)
    local revive, locker, mvp = Read.table(say, "Config.Revive", config.Revive), Read.table(say, "Config.Locker", config.Locker), Read.table(say, "Config.MVP", config.MVP)
    local worlds, enemies, finale = Read.table(say, "Config.Worlds", config.Worlds), Read.table(say, "Config.Enemies", config.Enemies), Read.table(say, "Config.Finale", config.Finale)
    local limits = range(say, "Config.BreakLimits", config.BreakLimits, 60, 0, 3600, 15)

    local out = {
        arenas = Arena.read(config.Arenas, say),
        weapons = Weapons.read(config.Weapons, hashOf, lock.merge ~= false, say),
        room = room(say, config.Room), points = points(say, config.Points), breaks = { limits = limits },
        fists = config.Fists ~= false,
        lock = { tell = lock.tell ~= false, free = lock.free ~= false, patience = Read.whole(say, "Config.Lock.patience", lock.patience, 1500, 200, 10000), sets = Read.whole(say, "Config.Lock.sets", lock.sets, 20, 0, 200) },
        round = {
            intro = Read.number(say, "Config.Round.intro", round.intro, 4, 0, 30), result = Read.number(say, "Config.Round.result", round.result, 3, 0, 30),
            health = round.health ~= false and Read.number(say, "Config.Round.health", round.health, 100, 1, 100) or false,
            armour = round.armour and Read.number(say, "Config.Round.armour", round.armour, 100, 0, 100) or false,
            replays = Read.whole(say, "Config.Round.replays", round.replays, 2, 0, 20), resume = Read.number(say, "Config.Round.resume", round.resume, 3, 0, 30),
            base = Read.number(say, "Config.Round.base", round.base, 8, 1, 200),
        },
        ring = {
            wait = Read.number(say, "Config.Ring.wait", ring.wait, 7.5, 0, 600), hurt = Read.number(say, "Config.Ring.hurt", ring.hurt, 5, 0.1, 1000),
            shrink = features.shrink and { seconds = Read.number(say, "Config.Ring.shrink.seconds", shrink.seconds, 90, 5, 3600), to = Read.number(say, "Config.Ring.shrink.to", shrink.to, 0.4, 0.05, 1) } or nil,
        },
        kills = {
            damage = Read.number(say, "Config.Kills.assist.damage", assist.damage, 25, 1, 1000), within = Read.number(say, "Config.Kills.assist.seconds", assist.seconds, 10, 1, 600) * 1000,
            trade = Read.number(say, "Config.Kills.trade", kills.trade, 2, 0, 30) * 1000, last = Read.number(say, "Config.Kills.last", kills.last, 10, 0, 600) * 1000,
            reach = Read.number(say, "Config.Kills.reach", kills.reach, 8, 0, 1000),
        },
        revive = {
            seconds = Read.number(say, "Config.Revive.seconds", revive.seconds, 5, 0, 60), distance = Read.number(say, "Config.Revive.distance", revive.distance, 2, 0.5, 20),
            health = Read.number(say, "Config.Revive.health", revive.health, 50, 1, 100),
        },
        locker = { distance = Read.number(say, "Config.Locker.distance", locker.distance, 3, 0.5, 30) },
        mvp = { losers = mvp.losers ~= false },
        awards = awards(say, config.Awards),
        enemies = { health = enemies.health == true, armour = enemies.armour == true, buffs = enemies.buffs == true, weapons = enemies.weapons == true },
        worlds = { first = Read.whole(say, "Config.Worlds.first", worlds.first, 7100, 1, 9000), most = Read.whole(say, "Config.Worlds.most", worlds.most, 20, 1, 500) },
        story = config.Story and config.Story.count and Read.word(say, "Config.Story.count", config.Story.count, 1, { "match", "round" }) or false,
        finale = {
            winner = features.winner and Read.number(say, "Config.Finale.winner", finale.winner, 5.2, 0, 30) or 0,
            victory = features.victory and Read.number(say, "Config.Finale.victory", finale.victory, 7, 0, 60) or 0,
        },
        look = Read.word(say, "Config.Look", config.Look, 1, Settings.LOOKS),
    }
    for _, name in ipairs({ "field", "base", "final" }) do
        out.breaks[name] = Read.whole(say, "Config.Break." .. name, pause[name], 60, limits.least, limits.most)
    end
    for _, name in ipairs({ "kill", "assist", "revive", "closer", "death" }) do
        out.mvp[name] = Read.number(say, "Config.MVP." .. name, mvp[name], ({ kill = 3, assist = 1, revive = 2, closer = 2, death = -1 })[name], -1000, 1000)
    end
    out.kits = features.kits and BattleKits.read(config.Kits, out.weapons, hashOf, say) or {}
    if out.room.weapons == 3 and #out.kits == 0 then
        say("Config.Room.weapons is kit, but there is none, melee is used")
        out.room.weapons = 1
    end
    out.buffs, out.buffOf = buffs(say, config.Buffs)
    out.reports, out.watch, out.correct = council(say, config)
    out.memory = memory(say, config, features)
    out.schedule = plans(say, config.Schedule)
    out.spectate = spectate(say, config.Spectate)
    out.challenge = challenge(say, config.Challenge)
    out.prizes = BattlePrizes.read(say, config.Prizes, features)
    if #out.arenas == 0 then
        say("Config.Arenas has no arena, no room can be created")
    end
    return out
end

return Settings
