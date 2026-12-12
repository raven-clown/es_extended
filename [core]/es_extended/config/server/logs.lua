--@ Server-only file, players never receive it
--@ Never put webhook links in this file, set them in server.cfg instead, for example
--@   set esx_webhook_default "https://discord.com/api/webhooks/..."
--@   set esx_webhook_anticheat "https://discord.com/api/webhooks/..."
Config.DiscordLogs = {
    Enabled = true,

    --@ Log name -> webhook. Names not listed here use default
    Webhooks = {
        default = GetConvar("esx_webhook_default", ""),
        AntiCheat = GetConvar("esx_webhook_anticheat", ""),
        Paycheck = GetConvar("esx_webhook_paycheck", ""),
        UserActions = GetConvar("esx_webhook_admin", ""),
    },

    Colors = {
        default = 14423100,
        blue = 255,
        red = 16711680,
        green = 65280,
        white = 16777215,
        black = 0,
        orange = 16744192,
        yellow = 16776960,
        pink = 16761035,
        lightgreen = 65309,
    },

    --@ Embed author and footer
    Author = "es_extended",
    Footer = "es_extended",

    --@ Batch logs and send every this many ms per webhook (Discord accepts 10 embeds per message). Default | 2000 @number
    FlushInterval = 2000,
    --@ Most logs waiting per webhook, older ones are dropped beyond this. Default | 200 @number
    MaxQueue = 200,
}

--@ Log admin command use to the UserActions log. Default | false @boolean
Config.AdminLogging = false
