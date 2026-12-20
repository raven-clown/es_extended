function AddEventHandler() end
load_module("azael_dc-serverlogs/forward.lua")
local Convert = load_module("azael_dc-serverlogs/convert.lua")

local function config()
    return {
        General = {
            Color = { [2] = "#99CC00" },
            Screenshot = { Enable = true, Webhooks = { Dead = "https://d/upload" } },
        },
        Discord = {
            Avatar = { URL = "https://d/a.png" },
            Webhooks = { Login = "https://d/login", Dead = "https://d/dead", ["vault:PutItem"] = "https://d/vault", blank = "" },
        },
    }
end

local function by(list, key)
    local out = {}
    for _, item in ipairs(list) do
        out[item[key]] = item.def
    end
    return out
end

test("every_event_in_the_old_config_gets_its_own_channel", function()
    local wanted = Convert.setup(config())
    local routes, builtins = by(wanted.routes, "name"), by(wanted.builtins, "event")
    eq(routes.az_vault_putitem.url, "https://d/vault")
    eq(routes.az_vault_putitem.avatar, "https://d/a.png")
    eq(builtins.join.category, "az_login")
    eq(builtins.leave, nil)
    eq(builtins.death.category, "az_dead")
    eq(builtins.death.screenshot, true)
    eq(builtins.join.screenshot, nil)
end)

test("insert_data_becomes_a_log", function()
    local out = Convert.input({
        event = "vault:PutItem",
        content = "put bread",
        source = 3,
        color = 2,
        fields = { { name = "Item", value = "bread" } },
        coords = { x = 1, y = 2.5, z = 3 },
        options = { public = true },
    }, config(), "some_script")
    eq(out.category, "az_vault_putitem")
    eq(out.event, "vault:PutItem")
    eq(out.title, "vault:PutItem")
    eq(out.message, "put bread")
    eq(out.actor, 3)
    eq(out.color, "#99CC00")
    eq(out.public, true)
    eq(out.fields[1].value, "bread")
    eq(out.fields[2], { name = "Coordinates", value = "vector3(1.00, 2.50, 3.00)" })
    eq(out.data, { from = "azael_dc-serverlogs", webhook = "vault:PutItem", resource = "some_script" })
end)

test("source_zero_is_the_server", function()
    eq(Convert.input({ event = "e", content = "c", source = 0 }, config()).actor, nil)
end)

test("an_old_event_call_is_read_in_order", function()
    local data = Convert.legacy("Admin", "kicked someone", 3, "^7", true)
    eq(data, { event = "Admin", content = "kicked someone", source = 3, color = "^7", options = { public = true } })
    eq(Convert.input(data, config()).color, nil)
end)

test("a_log_without_an_event_name_is_ignored", function()
    eq(Convert.input({ content = "x" }, config()), nil)
    eq(Convert.input(nil, config()), nil)
end)

test("a_players_game_needs_an_allowed_event", function()
    local out, blocked = Convert.client({ event = "Secret", content = "x" }, config(), { ClientLogs = {} }, 7)
    eq(out, nil)
    eq(blocked, "Secret")
    local ok = Convert.client({ event = "Secret", content = "x", source = 2, image = "https://x" }, config(), { ClientLogs = { Secret = true } }, 7)
    eq(ok.actor, 7)
    eq(ok.image, nil)
    eq(ok.fields[1].name, "Sent by")
end)

test("an_event_listed_for_pictures_takes_one", function()
    local mine = config()
    mine.General.Screenshot.Webhooks.Jail = "https://d/upload"
    eq(Convert.input({ event = "Jail", content = "x", source = 3 }, mine).screenshot, true)
    eq(Convert.input({ event = "Other", content = "x", source = 3 }, mine).screenshot, nil)
    mine.General.Screenshot.Enable = false
    eq(Convert.input({ event = "Jail", content = "x", source = 3 }, mine).screenshot, nil)
end)

test("an_old_chat_color_code_uses_that_color_number", function()
    eq(Convert.input(Convert.legacy("Admin", "c", 3, "^2"), config()).color, "#99CC00")
end)

test("the_custom_api_mode_is_reported", function()
    eq(Convert.unsupported({ General = { Option = { Type = "CUSTOM" } } }), "CUSTOM")
    eq(Convert.unsupported({ General = { Option = { Type = "DISCORD" } } }), nil)
    eq(Convert.unsupported({}), nil)
end)

test("the_old_list_of_server_events_is_used", function()
    eq(#Convert.events({}), 3)
    eq(Convert.events({ General = { EventHandler = { Enable = true, Events = { "mine:log", 5, "" } } } }), { "mine:log" })
    eq(Convert.events({ General = { EventHandler = { Enable = false, Events = { "mine:log" } } } }), {})
end)

test("names_that_differ_only_in_case_are_kept_apart", function()
    local mine = config()
    mine.Discord.Webhooks = { VaultPut = "https://d/a", vaultput = "https://d/b" }
    local byUrl = {}
    for _, route in ipairs(Convert.setup(mine).routes) do
        byUrl[route.def.url] = route.name
    end
    eq(byUrl["https://d/a"] ~= byUrl["https://d/b"], true)
    eq(Convert.input({ event = "VaultPut" }, mine).category, byUrl["https://d/a"])
    eq(Convert.input({ event = "vaultput" }, mine).category, byUrl["https://d/b"])
end)

test("an_empty_webhook_releases_the_channel", function()
    local routes = by(Convert.setup(config()).routes, "name")
    eq(routes.az_blank.url, "")
end)
