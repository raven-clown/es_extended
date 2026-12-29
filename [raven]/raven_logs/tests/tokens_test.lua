test("log_page_tokens_match_the_shared_file", function()
    eq(__read("raven_logs/web/tokens.css"), __read("ui/tokens.css"))
end)

test("log_page_lists_have_a_ground_of_their_own", function()
    local css = __read("raven_logs/web/app.css")
    eq(css:find("select.field option { background: var(--surface); color: var(--fg); }", 1, true) ~= nil, true)
end)
