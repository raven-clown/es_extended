test("ui_tokens_match_the_shared_file", function()
    eq(__read("[raven]/raven_economy/web/src/styles/tokens.css"), __read("ui/tokens.css"))
end)
