--@ Webhook links stay on the server. Do not publish this file once it holds real ones
CONFIG.General = {
    Screenshot = {
        Enable = false,
        Webhooks = {},
    },
    Color = {
        [1] = "#FF4444",
        [2] = "#99CC00",
        [3] = "#FFBB33",
        [4] = "#0099CC",
        [5] = "#33B5E5",
        [6] = "#AA66CC",
        [7] = "#99AAB5",
        [8] = "#CC0000",
        [9] = "#CC0068",
        [10] = "#FFFFFF",
    },
    EventHandler = { Enable = true },
}

CONFIG.Discord = {
    Avatar = { URL = "" },
    --@ Login, Logout, Chat and Dead set up the raven_logs logs of the same kind
    --@ ["event name used by your scripts"] = "https://discord.com/api/webhooks/..."
    Webhooks = {},
}
