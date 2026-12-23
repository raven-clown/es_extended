Config = Config or {}

--@ Every wearable item, filled by the files in config/items
Config.Items = Config.Items or {}

--@ Config files from the old fashion props script write to Config.LIST and drop into config/items unchanged
Config.LIST = Config.Items

--@ Most items worn at once
Config.MaxWorn = 6

--@ Props are made only for players within this many meters
Config.Distance = 60.0

--@ Extra meters before props of a player walking away are removed, so they do not flicker at the edge
Config.Margin = 10.0

--@ How often the client checks distance, ped changes and lost props (ms)
Config.ScanInterval = 1000

--@ How long the client waits for models to load before giving up on them (ms)
Config.LoadTimeout = 5000

--@ Shortest time between two fashion item uses of one player (ms)
Config.UseCooldown = 750

--@ State bag key, keep it short, it is sent with every player
Config.StateKey = "fsh"

--@ Character metadata key where worn items are remembered
Config.MetaKey = "fashions"

--@ Commands for players. Leave a name empty to disable it
--@ hide: hide or show what you wear for everyone, without taking it off
--@ clear: take everything off
Config.Commands = {
    hide = "hidefashion",
    clear = "clearfashion",
}

--@ raven_logs category. "" turns every log off
Config.LogCategory = "fashions"

--@ Turn one kind of log off with false
Config.Logs = {
    --@ What the player wears after a change, and why: used an item, took it off, lost it
    -- ["Worn"] = false,
    -- ["Hidden"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- worn = false,
}
