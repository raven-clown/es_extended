--@ The bank app. It needs a bank resource, raven_banking or another one behind config/functions/config.bank.server.lua, and is nowhere
--@ on the phone while that does not run. What a transfer costs and how much is allowed is up to the bank.
--@ Sending money, phone numbers, the people of the last transfers and slips have a switch in config.features.lua, the app itself in config.apps.lua
Config.Bank = {
    --@ Rows of the history that load at once
    page = 25,
    --@ Which money shows a notification: transfers of other players, and everything else that changes an account, like pay and fines
    notify = { transfers = true, others = false },
    --@ Who tries this many phone numbers that do not exist has to wait before the next one
    wrong = { most = 10, minutes = 5 },
}
