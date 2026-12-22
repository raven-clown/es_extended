Config = Config or {}

--@ Events raven_useitems sends to other scripts. Change a name here when yours is called something else
Config.EventRoute = {
    --@ The notification script, shown by Config.Hooks.Notify. Gets (text, kind)
    notify = "esx:showNotification",
    --@ Revives a downed player, sent by Config.Hooks.Revive
    revive = "esx_ambulancejob:revive",
}
