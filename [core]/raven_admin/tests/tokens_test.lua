test("admin_tokens_match_the_shared_file", function()
    eq(__read("[core]/raven_admin/web/src/styles/tokens.css"), __read("ui/tokens.css"))
end)
