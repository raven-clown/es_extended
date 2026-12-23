Config = {
    Functions = {},
    Commands = {},
}

--@ Print info/success logs to the console of the player's game. The server console is set in config/console.lua (info). Default | false @boolean
Config.Debug = true

--@ Language, a file name in locales/. Default | 'en' @string
Config.Locale = 'en'

--@ Identifier type characters are bound to. Default | 'steam' @string ('steam' | 'license' | 'license2' | 'discord' | 'fivem')
Config.Identifier = 'steam'

--@ Full save of every player to the database, in minutes. Money, items, weapons, job and group are also saved within seconds by Config.Database.QuickSave. Default | 10 @number
Config.SaveInterval = 10

--@ Enable multiple characters. Default | false @boolean
Config.Multicharacter = false
--@ Most characters per player. Default | 1 @number
Config.DefaultCharLimit = 1
--@ What a new character may be. NameLength is for the first and the last name each, in letters of any language, 32 at most
Config.NewCharacter = { NameLength = 32, MinHeight = 120, MaxHeight = 220 }

Config.DiscordActivity = {
    appId = 0, --@ Discord Application ID
    assetName = "LargeIcon", --@ Large icon asset name
    assetText = "{server_name}", --@ Text on the icon
    buttons = {
        { label = "Join Server", url = "fivem://connect/{server_endpoint}" },
        { label = "Discord", url = "https://discord.gg/CHANGE" }, --@ Placeholder, set your own invite link
    },
    presence = "{player_name} [{player_id}] | {server_players}/{server_maxplayers}",
    refresh = 1 * 60 * 1000, --@ Refresh interval, ms
}
