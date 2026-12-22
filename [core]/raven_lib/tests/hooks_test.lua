load_module("raven_lib/shared/domain/hooks.lua")

local function with(hooks)
    Config = { Hooks = hooks }
end

test("a_hook_that_is_missing_allows", function()
    with({})
    eq({ RavenHooks.allow("WillOpen") }, { true })
    Config = {}
    eq({ RavenHooks.allow("WillOpen") }, { true })
end)

test("only_false_stops_the_action_and_can_say_why", function()
    with({ A = function() return false, "closed" end, B = function() end, C = function() return true, "ignored" end })
    eq({ RavenHooks.allow("A") }, { false, "closed" })
    eq({ RavenHooks.allow("B") }, { true })
    eq({ RavenHooks.allow("C") }, { true })
end)

test("a_rule_with_a_mistake_in_it_stops_the_action", function()
    with({ A = function() error("boom") end })
    eq({ RavenHooks.allow("A") }, { false })
end)

test("arguments_reach_the_hook_and_a_failing_after_hook_is_swallowed", function()
    local got
    with({ A = function(...) got = { ... } end, B = function() error("boom") end })
    RavenHooks.run("A", 1, "x", false)
    eq(got, { 1, "x", false })
    RavenHooks.run("B")
    RavenHooks.run("C")
end)

test("ask_uses_the_fallback_for_missing_failing_and_nil", function()
    with({ A = function() return 0 end, B = function() end, C = function() error("boom") end, D = function() return false end })
    eq(RavenHooks.ask("A", 5), 0)
    eq(RavenHooks.ask("B", 5), 5)
    eq(RavenHooks.ask("C", 5), 5)
    eq(RavenHooks.ask("X", 5), 5)
    eq(RavenHooks.ask("D", true), false)
end)
