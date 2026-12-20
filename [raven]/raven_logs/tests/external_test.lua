local External = load_module("raven_logs/shared/domain/external.lua")

test("a_category_name_is_made_safe", function()
    eq(External.category("nc_Bank:Deposit"), "nc_bankdeposit")
    eq(External.category("ฝาก"), "")
    eq(External.category(nil), "")
end)

test("a_broken_format_keeps_the_usual_text", function()
    eq(External.format("%s came", "A"), "A came")
    eq(External.format("%d came", "A"), nil)
    eq(External.format(nil, "A"), nil)
end)

test("zones_are_round", function()
    local zones = { { coords = { x = 0, y = 0, z = 0 }, radius = 5 }, "junk" }
    eq(External.inside({ x = 3, y = 4, z = 0 }, zones), true)
    eq(External.inside({ x = 4, y = 4, z = 0 }, zones), false)
    eq(External.inside(nil, zones), false)
    eq(External.inside({ x = 0, y = 0, z = 0 }, nil), false)
end)

test("a_built_in_log_takes_the_asked_settings", function()
    local out = External.apply(
        { category = "death", event = "killed", title = "Killed by B", color = "black" },
        { category = "nc_death", title = "%s died", target = "by %s with %s", noTarget = "by %s", color = "ff0000", screenshot = true },
        { name = "A", killer = "B", weapon = "Pistol" })
    eq(out.category, "nc_death")
    eq(out.title, "A died")
    eq(out.message, "by B with Pistol")
    eq(out.color, "ff0000")
    eq(out.screenshot, true)
    eq(out.discord, nil)
    local alone = External.apply({ category = "death", event = "died" }, { noTarget = "by %s" }, { name = "A", weapon = "Fall" })
    eq(alone.message, "by Fall")
    eq(alone.category, "death")
end)

test("a_death_in_a_quiet_zone_stays_off_discord", function()
    local out = External.apply({ event = "died" }, { zones = { { coords = { x = 0, y = 0, z = 0 }, radius = 5 } } }, { coords = { x = 1, y = 1, z = 1 } })
    eq(out.discord, false)
end)

test("the_owner_is_asked_before_discord", function()
    local asked
    External.set("join", { action = "login", allow = function(info)
        asked = { info.action, info.playerId }
        return false
    end }, "shim")
    eq(External.builtin("join", { event = "join" }, { src = 4 }).discord, false)
    eq(asked, { "login", 4 })
    External.set("join", { allow = function() error("gone") end }, "shim")
    eq(External.builtin("join", { event = "join" }, {}).discord, nil)
    External.drop("shim")
    eq(External.wanted("join"), false)
end)

test("a_chat_line_uses_the_asked_text", function()
    local out = External.apply({ event = "message", message = "hi" }, { title = "%s said", text = "> %s" }, { name = "A", message = "hi" })
    eq(out.title, "A said")
    eq(out.message, "> hi")
end)

test("a_new_title_for_leaving_keeps_the_reason", function()
    local out = External.apply({ event = "leave", title = "Left the server: timeout" }, { title = "%s left" }, { name = "A" })
    eq(out.title, "A left")
    eq(out.message, "Left the server: timeout")
    local same = External.apply({ event = "leave", title = "Left the server: x" }, {}, { name = "A" })
    eq(same.message, nil)
end)
