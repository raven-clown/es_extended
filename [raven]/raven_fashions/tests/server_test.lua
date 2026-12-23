local function setup(before)
    local w = { coreReady = true, items = { fas_ring = {}, fas_badge = {} }, printed = {}, time = 0, timeouts = {}, events = {}, commands = {}, bags = {}, handlers = {}, usable = {}, exported = {}, notes = {}, flags = {}, names = {}, loaded = {}, threads = {}, sets = 0, metaWrites = 0 }

    Config, FashionRules = nil, nil
    vec3 = function(x, y, z) return { x = x, y = y, z = z } end
    load_module("raven_fashions/config/config.general.lua")
    Config.Items.fas_ring = { Model = "ring", Bone = 0 }
    Config.Items.fas_badge = { Model = "badge", Bone = 0, Jobs = { police = 2 } }
    load_module("raven_fashions/shared/rules.lua")
    load_module("raven_fashions/config/config.locale.lua")
    load_module("raven_lib/shared/domain/notice.lua")
    load_module("raven_lib/adapters/hooks.lua")
    load_module("raven_fashions/config/config.events.lua")
    load_module("raven_fashions/config/functions/config.functions.server.lua")

    GetGameTimer = function() return w.time end
    SetTimeout = function(ms, fn) w.timeouts[#w.timeouts + 1] = { at = w.time + ms, fn = fn } end
    CreateThread = function(fn) w.threads[#w.threads + 1] = fn end
    Wait = function() end
    AddEventHandler = function(name, fn)
        w.events[name] = w.events[name] or {}
        table.insert(w.events[name], fn)
    end
    RegisterCommand = function(name, fn) w.commands[name] = fn end
    AddStateBagChangeHandler = function(key, _, fn) w.handlers[key] = fn end
    GetPlayerFromStateBagName = function(bag) return tonumber(bag:match("^player:(%d+)$")) or 0 end
    GetPlayerName = function(id) return w.names[id] end
    GetResourceState = function() return "missing" end
    GetPlayers = function()
        local out = {}
        for id in pairs(w.names) do
            out[#out + 1] = tostring(id)
        end
        table.sort(out)
        return out
    end
    TriggerClientEvent = function(_, id, ...)
        local text, kind = RavenNotice.new(Config.Locale).read(...)
        w.notes[#w.notes + 1] = { id = id, text = text, kind = kind }
    end
    Player = function(id)
        local state = {
            set = function(_, key, value)
                w.bags[id] = w.bags[id] or {}
                w.bags[id][key] = value
                w.sets = w.sets + 1
                local h = w.handlers[key]
                if h then
                    h("player:" .. id, key, value)
                end
            end,
        }
        return { state = setmetatable(state, { __index = function(_, key) return w.bags[id] and w.bags[id][key] end }) }
    end

    local ESX = {
        RegisterUsableItem = function(name, cb) w.usable[name] = cb end,
        GetItemLabel = function(name) return name end,
        GetItems = function() return w.items end,
        GetPlayerFromId = function(id)
            local p = w.loaded[id]
            return p and { job = p.job, metadata = p.metadata } or nil
        end,
    }
    local core = {
        getSharedObject = function() return ESX end,
        RunStaticPlayerMethod = function(_, id, method, a, b)
            local p = w.loaded[id]
            if not p then
                return nil
            end
            if method == "getInventoryItem" then
                return { name = a, count = p.inv[a] or 0 }
            end
            if method == "setMeta" then
                p.metadata[a] = b
                w.metaWrites = w.metaWrites + 1
                return
            end
            error("unexpected method " .. method)
        end,
        flag = function(_, id, reason, detail) w.flags[#w.flags + 1] = { id = id, reason = reason, detail = detail } end,
        isReady = function() return w.coreReady end,
    }
    exports = setmetatable({ raven_core = core }, { __call = function(_, name, fn) w.exported[name] = fn end })

    if before then
        before(w)
    end
    local print0 = print
    print = function(line) w.printed[#w.printed + 1] = line end
    local ok, err = pcall(function()
        load_module("raven_fashions/config/functions/config.framework.server.lua")
        load_module("raven_fashions/server/main.lua")
    end)
    print = print0
    assert(ok, err)

    function w.quiet(fn, ...)
        print = function(line) w.printed[#w.printed + 1] = line end
        local done, why = pcall(fn, ...)
        print = print0
        assert(done, why)
    end

    function w.missing()
        local out = {}
        for _, line in ipairs(w.printed) do
            local name = line:match("item (%S+) is not in the items table")
            if name then
                out[#out + 1] = name
            end
        end
        table.sort(out)
        return out
    end

    function w.fire(name, ...)
        for _, fn in ipairs(w.events[name] or {}) do
            fn(...)
        end
    end

    function w.run()
        local again = true
        while again do
            again = false
            for i, t in ipairs(w.timeouts) do
                if t.at <= w.time then
                    table.remove(w.timeouts, i)
                    t.fn()
                    again = true
                    break
                end
            end
        end
    end

    function w.join(id)
        w.names[id] = "p" .. id
    end

    function w.login(id, opts)
        opts = opts or {}
        w.join(id)
        w.loaded[id] = { job = opts.job or { name = "unemployed", grade = 0 }, metadata = opts.metadata or {}, inv = opts.inv or {} }
        w.fire("esx:playerLoaded", id, w.loaded[id])
    end

    function w.forge(id, value)
        w.bags[id] = w.bags[id] or {}
        w.bags[id].fsh = value
        w.handlers.fsh("player:" .. id, "fsh", value)
        w.run()
    end

    function w.bag(id)
        return w.bags[id] and w.bags[id].fsh
    end

    return w
end

local BADGE, RING = 1, 2

test("use_puts_on_and_saves", function()
    local w = setup()
    w.login(1, { inv = { fas_ring = 1 } })
    w.usable.fas_ring(1)
    eq(w.bag(1), { RING })
    eq(w.loaded[1].metadata.fashions, { worn = { "fas_ring" }, hidden = false })
end)

test("use_without_item_is_refused", function()
    local w = setup()
    w.login(1)
    w.usable.fas_ring(1)
    eq(w.bag(1), nil)
    eq(w.notes[#w.notes], { id = 1, text = "You do not have fas_ring", kind = "error" })
end)

test("use_has_cooldown", function()
    local w = setup()
    w.login(1, { inv = { fas_ring = 1 } })
    w.usable.fas_ring(1)
    w.usable.fas_ring(1)
    eq(w.bag(1), { RING })
    w.time = 1000
    w.usable.fas_ring(1)
    eq(w.bag(1), {})
end)

test("grade_too_low_is_refused", function()
    local w = setup()
    w.login(1, { inv = { fas_badge = 1 }, job = { name = "police", grade = 1 } })
    w.usable.fas_badge(1)
    eq(w.bag(1), nil)
end)

test("set_job_takes_off_grade_locked_item", function()
    local w = setup()
    w.login(1, { inv = { fas_badge = 1, fas_ring = 1 }, job = { name = "police", grade = 2 } })
    w.usable.fas_badge(1)
    w.time = 1000
    w.usable.fas_ring(1)
    eq(w.bag(1), { BADGE, RING })
    w.fire("esx:setJob", 1, { name = "police", grade = 1 })
    eq(w.bag(1), { RING })
    eq(w.loaded[1].metadata.fashions.worn, { "fas_ring" })
end)

test("losing_the_item_takes_it_off", function()
    local w = setup()
    w.login(1, { inv = { fas_ring = 1 } })
    w.usable.fas_ring(1)
    w.fire("esx:onRemoveInventoryItem", 1, "fas_ring", 2)
    eq(w.bag(1), { RING })
    w.fire("esx:onRemoveInventoryItem", 1, "fas_ring", 0)
    eq(w.bag(1), {})
end)

test("login_restores_saved_items_after_checks", function()
    local w = setup()
    local meta = { fashions = { worn = { "fas_ring", "fas_badge" }, hidden = false } }
    w.login(1, { inv = { fas_ring = 1 }, metadata = meta, job = { name = "police", grade = 5 } })
    eq(w.bag(1), { RING })
    eq(meta.fashions.worn, { "fas_ring" })
end)

test("forge_before_load_reverts_to_empty", function()
    local w = setup()
    w.join(1)
    w.forge(1, { RING })
    eq(w.bag(1), {})
    eq(#w.flags, 1)
    eq(w.flags[1].reason, "statebag")
end)

test("forge_after_load_restores_server_list", function()
    local w = setup()
    w.login(1, { inv = { fas_ring = 1 } })
    w.usable.fas_ring(1)
    w.forge(1, { BADGE, RING })
    eq(w.bag(1), { RING })
    eq(#w.flags, 1)
end)

test("forge_flood_is_bounded", function()
    local w = setup()
    w.login(1)
    local before = w.sets
    for _ = 1, 8 do
        w.forge(1, { RING })
    end
    eq(w.sets - before, 5)
    eq(w.bag(1), { RING })
    w.time = 1000
    w.run()
    eq(w.bag(1), {})
    eq(#w.flags, 1)
end)

test("hide_command_has_cooldown", function()
    local w = setup()
    w.login(1, { inv = { fas_ring = 1 } })
    w.usable.fas_ring(1)
    w.time = 1000
    local before = w.sets
    for _ = 1, 10 do
        w.commands.hidefashion(1, {})
    end
    eq(w.sets - before, 1)
    eq(w.bag(1), {})
    eq(w.exported.isHidden(1), true)
    w.time = 2000
    w.commands.hidefashion(1, {})
    eq(w.bag(1), { RING })
end)

test("commands_ignore_console_and_unloaded", function()
    local w = setup()
    w.join(2)
    w.commands.hidefashion(0, {})
    w.commands.clearfashion(2, {})
    eq(w.sets, 0)
end)

test("set_hidden_same_value_writes_nothing", function()
    local w = setup()
    w.login(1, { inv = { fas_ring = 1 } })
    local writes = w.metaWrites
    eq(w.exported.setHidden(1, false), true)
    eq(w.metaWrites, writes)
    w.exported.setHidden(1, true)
    eq(w.metaWrites, writes + 1)
end)

test("logout_clears_the_bag", function()
    local w = setup()
    w.login(1, { inv = { fas_ring = 1 } })
    w.usable.fas_ring(1)
    w.fire("esx:playerDropped", 1)
    eq(w.bag(1), {})
    eq(w.exported.getWorn(1), {})
end)

test("restart_clears_stale_bag_only_when_set", function()
    local w = setup()
    w.join(1)
    w.join(2)
    w.bags[1] = { fsh = { RING } }
    w.threads[1]()
    eq(w.bag(1), {})
    eq(w.bag(2), nil)
end)

test("restart_attaches_loaded_players", function()
    local w = setup()
    w.join(1)
    w.loaded[1] = { job = { name = "unemployed", grade = 0 }, metadata = { fashions = { worn = { "fas_ring" } } }, inv = { fas_ring = 1 } }
    w.threads[1]()
    eq(w.bag(1), { RING })
end)

test("item_names_wait_for_the_core_on_a_cold_start", function()
    local w = setup(function(w)
        w.coreReady = false
        w.items = {}
    end)
    w.quiet(w.threads[1])
    eq(w.missing(), {}, "nothing is reported while the core is still loading items")
    w.coreReady = true
    w.items = { fas_ring = {} }
    w.quiet(w.fire, "esx:ready")
    eq(w.missing(), { "fas_badge" })
end)

test("item_names_are_checked_once_when_the_core_is_already_up", function()
    local w = setup(function(w)
        w.items = { fas_ring = {} }
    end)
    eq(w.missing(), { "fas_badge" }, "checked while the resource loads")
    w.quiet(w.threads[1])
    eq(w.missing(), { "fas_badge" }, "the start thread does not check again")
end)

test("a_core_restart_checks_the_names_again", function()
    local w = setup()
    w.quiet(w.threads[1])
    eq(w.missing(), {})
    w.items = {}
    w.quiet(w.fire, "esx:ready")
    eq(w.missing(), { "fas_badge", "fas_ring" })
end)
