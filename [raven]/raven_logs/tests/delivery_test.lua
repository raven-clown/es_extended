local base = "/tmp/raven_logs_delivery_" .. math.random(1, 1e9)
local root
local setups = 0

local blobs = {}
json = {
    encode = function(v)
        blobs[#blobs + 1] = v
        return "#" .. #blobs
    end,
    decode = function(s)
        local i = tonumber(s:match("^#(%d+)$"))
        return blobs[i] or error("bad json")
    end,
}

local realTime = os.time
local world

local function count(t)
    local n = 0
    for _ in pairs(t) do
        n = n + 1
    end
    return n
end

local function insert(sql, params)
    local columns = #LogSql.COLUMNS
    local rows = {}
    for i = 0, #params // columns - 1 do
        local p = i * columns
        rows[#rows + 1] = { id = params[p + 1], category = params[p + 2], event = params[p + 3], title = params[p + 4], message = params[p + 5], data = params[p + 12], sent = params[p + 15] }
    end
    local ignore = sql:find("INSERT IGNORE", 1, true)
    for _, r in ipairs(rows) do
        local bad = world.reject and world.reject(r)
        if bad then
            error(bad)
        end
        if world.rows[r.id] and not ignore then
            error("Duplicate entry '" .. r.id .. "' for key 'PRIMARY'")
        end
    end
    for _, r in ipairs(rows) do
        world.rows[r.id] = world.rows[r.id] or r
    end
    if world.loseReply then
        world.loseReply = false
        error("Connection lost: The server closed the connection")
    end
    return { affectedRows = #rows }
end

local function setup(opts)
    opts = opts or {}
    setups = setups + 1
    root = base .. "/" .. setups
    eq(__mkdir(root .. "/journal"), true)
    world = { rows = {}, links = {}, pushed = {}, threads = {}, now = 1700000000, convars = { w_default = "https://d/1", w_ac = "https://d/2" } }
    os.time = function()
        return world.now
    end
    Config = {
        Labels = { repeated = "Repeated %d more times in %d s: %s", repeatedNote = "", joined = "j", left = "l %s" },
        FloodLimit = opts.flood or 3,
        Categories = {
            default = { webhook = "w_default", color = "default" },
            anticheat = { webhook = "w_ac", coalesce = 60, flood = false },
            useitems = { discord = false },
        },
    }
    GetConvar = function(name, default)
        return world.convars[name] or default or ""
    end
    GetCurrentResourceName = function() return "raven_logs" end
    GetResourcePath = function() return root end
    CreateThread = function(fn)
        world.threads[#world.threads + 1] = fn
    end
    Wait = function() end
    world.handlers = {}
    AddEventHandler = function(name, fn)
        world.handlers[name] = world.handlers[name] or {}
        table.insert(world.handlers[name], fn)
    end
    RegisterNetEvent = function() end
    LogDb = { bounded = function(fn, ...) return pcall(fn, ...) end }
    TriggerEvent = function() end
    exports = setmetatable({}, { __call = function() end })
    MySQL = {
        ready = function(fn)
            world.boot = fn
        end,
        query = {
            await = function(sql, params)
                if world.down then
                    error("connect ECONNREFUSED")
                end
                if sql:find("^%s*CREATE") then
                    return {}
                end
                if sql:find("raven_logs_links", 1, true) then
                    if world.linksDown then
                        error("Lock wait timeout exceeded")
                    elseif world.noLinks then
                        world.linkTries = (world.linkTries or 0) + 1
                        error("Table 'es.raven_logs_links' doesn't exist")
                    end
                    for i = 1, #params, 2 do
                        world.links[#world.links + 1] = params[i] .. " " .. params[i + 1]
                    end
                    return { affectedRows = #params // 2 }
                end
                if sql:find("^INSERT") then
                    return insert(sql, params)
                end
                if sql:find("WHERE `id` IN", 1, true) then
                    local out = {}
                    for _, id in ipairs(params[1]) do
                        out[#out + 1] = world.rows[id]
                    end
                    return out
                end
                return {}
            end,
        },
        update = setmetatable({ await = function() return 1 end }, { __call = function() end }),
        scalar = {
            await = function(sql)
                if world.down then
                    error("connect ECONNREFUSED")
                end
                if sql == "SELECT 1" then
                    return 1
                end
                local max = 0
                for id in pairs(world.rows) do
                    max = math.max(max, id)
                end
                return max
            end,
        },
    }
    People = {
        resolve = function(v)
            if type(v) == "number" then
                return { src = v, license = "license:" .. v }
            end
            return v
        end,
        save = function() end,
        forget = function() end,
        loaded = function() end,
        find = function() return {}, {} end,
    }
    Media = { image = function(_, cb) cb(nil) end, video = function() end, forget = function() end }
    Items = { flush = function() return 0 end, backlog = function() return 0 end, purge = function() end }
    Cars = { flush = function() return 0 end, backlog = function() return 0 end, purge = function() end }
    Discord = {
        push = function(_, e)
            world.pushed[#world.pushed + 1] = e
        end,
        resend = function() end,
        catchUp = function() end,
    }
    Journal = nil
    Config.EventRoute = { playerLoaded = "esx:playerLoaded", playerDeath = "esx:onPlayerDeath", chat = "chatMessage" }
    load_module("raven_logs/config/config.database.lua")
    load_module("raven_logs/server/lib/id.lua")
    load_module("raven_logs/shared/domain/text.lua")
    load_module("raven_logs/shared/domain/links.lua")
    load_module("raven_logs/shared/domain/about.lua")
    load_module("raven_logs/server/lib/embed.lua")
    load_module("raven_logs/shared/domain/fold.lua")
    load_module("raven_logs/server/lib/sql.lua")
    load_module("raven_logs/server/lib/batch.lua")
    load_module("raven_logs/server/journal.lua")
    load_module("raven_logs/server/store.lua")
    load_module("raven_logs/shared/domain/external.lua")
    load_module("raven_logs/server/main.lua")
    world.boot()
end

local function drain(times)
    for _ = 1, times or 1 do
        Store.drain()
    end
end

test("item_spam_does_not_silence_other_categories", function()
    setup()
    for _ = 1, 20 do
        Logs.write({ category = "useitems", event = "use", actor = 1 })
    end
    local id = Logs.write({ category = "anticheat", event = "speed", actor = 1 })
    local other = Logs.write({ category = "default", event = "buy", actor = 1 })
    drain()
    eq(world.rows[id].sent, 0)
    eq(world.rows[other].sent, 0)
end)

test("what_a_log_is_about_is_written_next_to_it_and_tried_again", function()
    setup()
    world.linksDown = true
    local id = Logs.write({ category = "default", event = "vault", actor = 1, refs = { "raven_vault:v1", "job:police", "raven_vault:v1", 7 } })
    drain()
    eq(world.rows[id].category, "default")
    eq(world.links, {})
    world.linksDown = false
    drain()
    table.sort(world.links)
    eq(world.links, { "job:police " .. id, "raven_vault:v1 " .. id })
    drain()
    eq(#world.links, 2)
end)

test("without_the_table_of_links_logs_are_stored_and_nothing_waits_for_it", function()
    setup()
    world.noLinks = true
    world.boot()
    eq({ Store.linking(), world.linkTries }, { false, 1 })
    local id = Logs.write({ category = "default", event = "vault", actor = 1, refs = { "job:police" } })
    drain(3)
    Journal.rotate()
    eq({ world.rows[id].event, world.linkTries }, { "vault", 1 })
    eq(Journal.orphans(), false)
    local file = io.open(root .. "/journal/seg_1.jsonl", "r")
    eq(file, nil)
end)

test("logs_read_back_after_a_crash_are_stored_when_their_links_fail_and_the_links_follow", function()
    setup()
    local id = Logs.write({ category = "default", event = "vault", actor = 1, refs = { "job:police" } })
    local other = Logs.write({ category = "default", event = "later", actor = 1 })
    Journal.close()
    load_module("raven_logs/server/journal.lua")
    load_module("raven_logs/server/store.lua")
    world.linksDown = true
    world.boot()
    eq({ world.rows[id].event, world.rows[other].event, #world.links }, { "vault", "later", 0 })
    world.linksDown = false
    drain()
    eq(world.links, { "job:police " .. id })
    eq(Journal.recover(), 0)
end)

test("anticheat_is_not_folded_by_the_flood_limit", function()
    setup()
    local ids = {}
    for i = 1, 8 do
        ids[i] = Logs.write({ category = "anticheat", event = "check" .. i, actor = 1 })
    end
    drain()
    eq(world.rows[ids[8]].sent, 0)
end)

test("thai_titles_stay_different_events", function()
    setup()
    local a = Logs.write({ category = "anticheat", title = "วิ่งเร็วผิดปกติ", actor = 1 })
    local b = Logs.write({ category = "anticheat", title = "เสกปืน", actor = 1 })
    drain()
    eq(world.rows[a].event ~= world.rows[b].event, true)
    eq(world.rows[b].sent, 0)
end)

test("long_thai_text_is_cut_between_characters", function()
    setup()
    local id = Logs.write({ title = string.rep("ก", 300), message = string.rep("ข", 9000) })
    local broken = Logs.write({ title = "a\255b\224\184" })
    drain()
    eq(utf8.len(world.rows[id].title), 256)
    eq(utf8.len(world.rows[id].message), 8000)
    eq(utf8.len(world.rows[broken].title) ~= nil, true)
end)

test("a_flood_summary_stays_small", function()
    setup({ flood = 1 })
    for i = 1, 600 do
        Logs.write({ category = "default", event = "paid_" .. i .. string.rep("x", 40), actor = 1 })
    end
    world.now = world.now + 61
    local steps = 0
    Wait = function()
        steps = steps + 1
        if steps > 1 then
            error("stop")
        end
    end
    for _, thread in ipairs(world.threads) do
        steps = 0
        if debug.getinfo(thread, "S").source:find("main.lua", 1, true) then
            pcall(thread)
            break
        end
    end
    Wait = function() end
    drain()
    local longest, keys = 0, 0
    for _, r in pairs(world.rows) do
        longest = math.max(longest, utf8.len(r.message or ""))
        if r.data and r.data ~= "" then
            local extra = json.decode(r.data)
            keys = math.max(keys, count(extra.d and extra.d.events or {}))
        end
    end
    eq(longest > 0 and longest <= 2000, true, "summary length " .. longest)
    eq(keys > 0 and keys <= 51, true, "event names " .. keys)
end)

test("a_commit_whose_reply_is_lost_is_not_stored_twice", function()
    setup()
    local ids = {}
    for i = 1, 3 do
        ids[i] = Logs.write({ event = "e" .. i })
    end
    world.loseReply = true
    drain(3)
    eq(count(world.rows), 3)
    eq(Store.backlog(), 0)
    eq(#world.pushed, 3)
    eq(world.pushed[1].id, ids[1])
end)

test("one_row_the_database_refuses_does_not_block_the_rest", function()
    setup()
    world.reject = function(r)
        return r.title == "bad" and "Data too long for column 'title' at row 1" or nil
    end
    local good = {}
    for i = 1, 6 do
        local id = Logs.write({ title = i == 3 and "bad" or "good" .. i })
        if i ~= 3 then
            good[#good + 1] = id
        end
    end
    drain(12)
    for _, id in ipairs(good) do
        eq(world.rows[id] ~= nil, true)
    end
    eq(Store.backlog(), 0)
    local file = io.open(root .. "/deadletter.jsonl", "r")
    eq(file ~= nil, true)
    file:close()
    os.remove(root .. "/deadletter.jsonl")
end)

test("a_database_outage_drops_nothing", function()
    setup()
    for i = 1, 5 do
        Logs.write({ event = "e" .. i })
    end
    world.down = true
    drain(30)
    eq(Store.backlog(), 5)
    eq(io.open(root .. "/deadletter.jsonl", "r"), nil)
    world.down = false
    drain(12)
    eq(count(world.rows), 5)
end)

test("replayed_logs_report_where_discord_has_to_catch_up", function()
    setup()
    local a, b = { id = 42, category = "default", event = "e" }, { id = 41, category = "default", event = "e" }
    Journal.append(a)
    Journal.append(b)
    Journal.orphan(a)
    Journal.orphan(b)
    Journal.rotate()
    eq(Journal.retryOrphans(), 41)
    eq(world.rows[41] ~= nil, true)
end)

test("a_webhook_pasted_with_quotes_or_spaces_still_works", function()
    setup()
    world.convars.w_default = "  \"https://d/9\" "
    eq(Logs.route("default"), "https://d/9")
end)

test("a_webhook_that_is_not_a_link_keeps_the_log_for_later", function()
    setup()
    world.convars.w_default = "discord.com/api/x"
    local id = Logs.write({ event = "e" })
    drain()
    eq(world.rows[id].sent, 0)
    eq(#world.pushed, 0)
end)

test("a_category_kept_in_sql_only_is_marked_so", function()
    setup()
    local id = Logs.write({ category = "useitems", event = "e" })
    drain()
    eq(world.rows[id].sent, 2)
end)

os.time = realTime

local function oxmysql(message, params)
    return "raven_logs was unable to execute a query!\nQuery: INSERT INTO `raven_logs`\n" .. params .. "\n" .. message
end

test("text_inside_a_log_does_not_pass_for_a_duplicate", function()
    setup()
    world.reject = function(r)
        if r.title == "bad" then
            return oxmysql("Data too long for column 'shot' at row 1", "[\"Duplicate entry attempt\"]")
        end
    end
    local a = Logs.write({ title = "Duplicate entry attempt" })
    Logs.write({ title = "bad" })
    local b = Logs.write({ title = "fine" })
    drain(12)
    eq(world.rows[a] ~= nil, true)
    eq(world.rows[b] ~= nil, true)
    eq(Store.backlog(), 0)
    os.remove(root .. "/deadletter.jsonl")
end)

test("text_inside_a_log_does_not_make_an_outage_look_permanent", function()
    setup()
    local fail = 3
    world.reject = function()
        if fail > 0 then
            fail = fail - 1
            return oxmysql("Lock wait timeout exceeded", "[\"Out of range\"]")
        end
    end
    local id = Logs.write({ title = "Out of range" })
    drain(6)
    eq(world.rows[id] ~= nil, true)
    eq(io.open(root .. "/deadletter.jsonl", "r"), nil)
end)

test("a_death_right_before_a_disconnect_is_logged_while_the_player_is_known", function()
    local order = {}
    setup()
    People.forget = function()
        order[#order + 1] = "forget"
    end
    Deaths = { leaving = function() order[#order + 1] = "death" end }
    source = 5
    for _, fn in ipairs(world.handlers.playerDropped or {}) do
        fn("quit")
    end
    source = nil
    Deaths = nil
    eq(order, { "death", "forget" })
end)

local function external(saved, owner)
    world.exports = {}
    exports = setmetatable({}, { __call = function(_, name, fn) world.exports[name] = fn end })
    local timers = {}
    SetTimeout = function(_, fn) timers[#timers + 1] = fn end
    world.later = function()
        local due = timers
        timers = {}
        for i = 1, #due do
            due[i]()
        end
    end
    saved = saved or {}
    GetResourceKvpString = function(key) return saved[key] end
    SetResourceKvp = function(key, value) saved[key] = value end
    GetResourceState = function() return owner or "started" end
    GetInvokingResource = function() return "nc_discordlogs" end
    GetPlayerName = function() return "Somchai" end
    Discord.identity = function() end
    load_module("raven_logs/server/external.lua")
end

test("a_channel_added_at_runtime_gets_its_own_webhook", function()
    setup()
    external()
    eq(Logs.route("nc_bank"), "https://d/1")
    eq(world.exports.route("nc_bank", { url = "https://d/bank" }), true)
    eq(Logs.route("nc_bank"), "https://d/bank")
    eq(Logs.route("nc_other"), "https://d/1")
    eq(world.exports.route("nc_plain", { url = "http://d/plain" }), false)
end)

test("the_server_convar_wins_over_an_added_channel", function()
    setup()
    external()
    world.exports.route("anticheat", { url = "https://d/old" })
    eq(Logs.route("anticheat"), "https://d/2")
end)

test("a_join_takes_the_asked_channel_and_title", function()
    setup()
    external()
    world.exports.builtin("join", { category = "nc_login", title = "%s came" })
    local seen
    Config.Connections = true
    source = 1
    for _, fn in ipairs(world.handlers.playerJoining) do
        fn()
    end
    source = nil
    drain()
    for _, row in pairs(world.rows) do
        seen = row
    end
    eq(seen.category, "nc_login")
    eq(seen.title, "Somchai came")
end)

test("the_owner_can_keep_a_built_in_log_off_discord", function()
    setup()
    external()
    world.exports.builtin("join", { allow = function(info) return info.action ~= "login" end })
    Config.Connections = true
    source = 1
    for _, fn in ipairs(world.handlers.playerJoining) do
        fn()
    end
    source = nil
    drain()
    local seen
    for _, row in pairs(world.rows) do
        seen = row
    end
    eq(seen.sent, 2)
    eq(#world.pushed, 0)
end)

test("an_owner_who_stops_takes_its_settings_along", function()
    setup()
    external()
    world.exports.builtin("join", { category = "nc_login" })
    for _, fn in ipairs(world.handlers.onResourceStop) do
        fn("nc_discordlogs")
    end
    eq(LogExternal.builtin("join", { category = "connection" }, {}).category, "connection")
end)

test("a_log_asked_off_discord_is_only_stored", function()
    setup()
    local id = Logs.write({ event = "e", discord = false })
    drain()
    eq(world.rows[id].sent, 2)
    eq(#world.pushed, 0)
end)

local function restarted(saved, owner)
    setup()
    external(saved, owner)
end

test("a_private_channel_waits_for_its_webhook_after_a_restart", function()
    local saved = {}
    restarted(saved)
    world.exports.route("nc_police", { url = "https://d/private" })
    world.later()
    restarted(saved)
    eq(Logs.route("nc_police"), nil)
    eq(Logs.status("nc_police"), 0)
    world.exports.route("nc_police", { url = "https://d/private" })
    eq(Logs.route("nc_police"), "https://d/private")
end)

test("a_channel_its_owner_no_longer_sets_falls_back", function()
    local saved = {}
    restarted(saved)
    world.exports.route("nc_kept", { url = "https://d/a" })
    world.exports.route("nc_gone", { url = "https://d/b" })
    world.later()
    restarted(saved)
    world.exports.route("nc_kept", { url = "https://d/a" })
    eq(Logs.route("nc_gone"), nil)
    world.later()
    eq(Logs.route("nc_gone"), "https://d/1")
    eq(Logs.route("nc_kept"), "https://d/a")
    restarted(saved)
    eq(Logs.route("nc_gone"), "https://d/1")
end)

test("a_channel_of_a_removed_resource_is_forgotten", function()
    local saved = {}
    restarted(saved)
    world.exports.route("nc_police", { url = "https://d/private" })
    restarted(saved, "missing")
    eq(Logs.route("nc_police"), "https://d/1")
end)

test("channels_added_while_old_logs_are_purged_do_not_skip_a_category", function()
    setup()
    local asked = {}
    Config.KeepDays = 90
    for i = 1, 8 do
        Config.Categories["kept" .. i] = { keep = 365 }
    end
    local added = 0
    LogDb.bounded = function(fn, a, b)
        if fn == Config.DatabaseExpiredLogs then
            asked[#asked + 1] = { where = a, params = b }
            for _ = 1, 40 do
                added = added + 1
                Config.Categories["new" .. added] = {}
            end
            return true, {}
        end
        return pcall(fn, a, b)
    end
    Store.purge()
    local last = asked[#asked]
    eq(last.where:find("NOT IN") ~= nil, true)
    local listed = {}
    for _, name in ipairs(last.params[1]) do
        listed[name] = true
    end
    for i = 1, 8 do
        eq(listed["kept" .. i], true)
    end
end)

test("an_existing_category_stops_waiting_when_nobody_gives_it_again", function()
    local saved = {}
    restarted(saved)
    Config.Categories.economy = { color = "default" }
    world.exports.route("economy", { url = "https://d/shop" })
    setup()
    Config.Categories.economy = { color = "default" }
    external(saved, "stopped")
    eq(Logs.route("economy"), nil)
    world.later()
    eq(Logs.route("economy"), "https://d/1")
end)

test("a_private_channel_keeps_waiting_while_its_owner_says_nothing", function()
    local saved = {}
    restarted(saved)
    world.exports.route("nc_police", { url = "https://d/private" })
    restarted(saved, "stopped")
    world.later()
    eq(Logs.route("nc_police"), nil)
    eq(Logs.status("nc_police"), 0)
end)

test("an_owner_that_gives_an_empty_webhook_releases_the_category", function()
    local saved = {}
    restarted(saved)
    world.exports.route("nc_police", { url = "https://d/private" })
    restarted(saved)
    eq(world.exports.route("nc_police", { url = "" }), true)
    eq(Logs.route("nc_police"), "https://d/1")
    restarted(saved)
    eq(Logs.route("nc_police"), "https://d/1")
    eq(world.exports.route("nc_none", { url = "" }), true)
    eq(Config.Categories.nc_none, nil)
    eq(world.exports.route("nc_typo", { url = "htps://d/x" }), false)
end)

test("a_waiting_category_keeps_its_color", function()
    local saved = {}
    restarted(saved)
    world.exports.route("shop", { url = "https://d/shop", color = "green" })
    restarted(saved)
    eq(Config.Categories.shop.color, "green")
end)

test("logs_that_waited_are_sent_even_with_resend_off", function()
    local saved = {}
    restarted(saved)
    world.exports.route("nc_police", { url = "https://d/private" })
    restarted(saved)
    Config.Discord = { ResendHours = false }
    local from
    Discord.catchUp = function(id) from = id end
    Store.ready = function() return true end
    world.exports.route("nc_police", { url = "https://d/private" })
    world.later()
    eq(from, LogId.floor(world.now))
end)

test("a log names the player it happened to and what it is about", function()
    setup()
    Config.About = { police = { target = { "target" }, refs = { record = "charge" } } }
    local entries, real = {}, Store.add
    Store.add = function(entry) entries[#entries + 1] = entry real(entry) end
    People.resolve = function(v) return type(v) == "string" and { identifier = v } or v and { src = v, identifier = "char1:cop" } or nil end
    local id = Logs.write({ category = "police", event = "charge", actor = 1, data = { target = "char1:thief", record = 5 }, refs = { "job:police" } })
    Logs.write({ category = "police", event = "charge", actor = 1, data = { target = "char1:cop" } })
    Logs.write({ category = "police", event = "charge", actor = 1, target = "char1:other", data = { target = "char1:thief" } })
    Logs.write({ category = "chat", event = "x", actor = 1, data = { target = "char1:thief" } })
    drain()
    eq({ entries[1].target.identifier, entries[2].target, entries[3].target.identifier, entries[4].target }, { "char1:thief", nil, "char1:other", nil })
    table.sort(world.links)
    eq(world.links, { "charge:5 " .. id, "job:police " .. id })
end)
