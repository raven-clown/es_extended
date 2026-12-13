test("log_page_tokens_match_the_shared_file", function()
    eq(__read("[core]/raven_logs/web/tokens.css"), __read("ui/tokens.css"))
end)
