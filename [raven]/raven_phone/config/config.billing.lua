--@ Bills of agencies, jobs and other scripts in the phone. They need raven_billing or another resource behind
--@ config/functions/config.billing.server.lua and are nowhere on the phone while that does not run.
--@ They are a page of the bank app. Without a bank they are an app of their own, "bills" in config.apps.lua.
--@ Each part has a switch that starts with billing in config.features.lua. What raven_billing turns off itself is off here too
Config.Billing = {
    --@ What a bill can be paid from by phone: cash in the pocket, the main account, and the other accounts of the player.
    --@ Which other accounts there are to choose from is up to raven_billing, see Config.Collect.accounts there
    from = { cash = false, main = true, accounts = true },
    --@ Which chats a bill can be sent to so somebody else pays it: two people, groups
    chats = { pair = true, group = true },
    --@ Bills that are over, how many load at once
    page = 20,
    --@ Which of them show a notification: a new bill, one that was cancelled, and one somebody else paid
    notify = { new = true, cancelled = true, covered = true },
    --@ Days the phone knows who paid a bill of a chat, 0 = for ever
    keep = 60,
}
