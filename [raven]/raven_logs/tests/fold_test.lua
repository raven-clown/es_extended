local Fold = load_module("raven_logs/shared/domain/fold.lua")

test("first_hit_passes_then_folds_inside_window", function()
    local s = Fold.new()
    eq(Fold.hit(s, "k", 100, 60, 1, { event = "a" }), true)
    eq(Fold.hit(s, "k", 110, 60, 1, { event = "a" }), false)
    eq(Fold.hit(s, "k", 120, 60, 1, { event = "a" }), false)
    eq(#Fold.due(s, 150), 0)
    local due = Fold.due(s, 160)
    eq(#due, 1)
    eq(due[1].folded, 2)
    eq(Fold.summary(due[1]), "a x2")
end)

test("limit_lets_that_many_through", function()
    local s = Fold.new()
    local passed = 0
    for i = 1, 10 do
        if Fold.hit(s, "p", 0, 60, 3, { event = i % 2 == 0 and "b" or "a" }) then
            passed = passed + 1
        end
    end
    eq(passed, 3)
    local due = Fold.due(s, 60)
    eq(due[1].folded, 7)
    eq(Fold.summary(due[1]), "a x3, b x4")
end)

test("nothing_due_when_nothing_folded", function()
    local s = Fold.new()
    Fold.hit(s, "k", 0, 10, 1, {})
    eq(#Fold.due(s, 20), 0)
    eq(s.keys.k, nil)
end)

test("new_window_after_expiry_keeps_old_summary", function()
    local s = Fold.new()
    Fold.hit(s, "k", 0, 10, 1, { event = "x" })
    Fold.hit(s, "k", 5, 10, 1, { event = "x" })
    eq(Fold.hit(s, "k", 11, 10, 1, { event = "x" }), true)
    local due = Fold.due(s, 12)
    eq(#due, 1)
    eq(due[1].folded, 1)
end)

test("only_so_many_event_names_are_remembered", function()
    local s = Fold.new()
    Fold.hit(s, "k", 0, 10, 1, { event = "first" })
    for i = 1, 200 do
        Fold.hit(s, "k", 1, 10, 1, { event = "e" .. i })
    end
    local due = Fold.due(s, 10)
    local names = 0
    for _ in pairs(due[1].events) do
        names = names + 1
    end
    eq(names <= 51, true)
    eq(due[1].folded, 200)
    eq(#Fold.summary(due[1]) < 700, true)
end)
