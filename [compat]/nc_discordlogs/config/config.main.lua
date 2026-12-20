--@ Webhook links stay on the server. Do not publish this file once it holds real ones
Config.DefaultMessageData = {
    username = "raven_logs",
    avatar = "",
    color = "ffffff",
}

--@ Leave a webhook empty to keep the raven_logs default for that log
Config.GeneralWebhooks = {
    login = { webhook = "", title = "%s joined", color = "ffffff" },
    logout = { webhook = "", title = "%s left", color = "000000" },
    death = {
        webhook = "",
        title = "%s died",
        description = { target = "Killed by %s with %s", no_target = "Died of %s" },
        color = "ff0000",
        screenshot = true,
        blocked_zone = {},
    },
    chat = { webhook = "", title = "%s said", description = "%s", color = "ffffff" },
}

--@ ["name used by your scripts"] = "https://discord.com/api/webhooks/..."
Config.Webhooks = {}
