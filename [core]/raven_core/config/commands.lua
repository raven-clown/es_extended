--@ Adjust core commands one by one. Left out = the command keeps its own settings
--@   ["command"] = false                                  disable the command
--@   ["command"] = { group = "admin" }                     change the group allowed to use it
--@   ["command"] = { group = { "admin", "mod" } }          several groups
--@   ["command"] = { allowConsole = false }                not usable from the console
--@ Also works for commands other resources register through ESX.RegisterCommand
Config.Commands = {
    -- Teleport
    -- ["setcoords"] = { group = "admin" },
    -- ["tp"] = { group = "admin" },
    -- ["tpm"] = { group = "admin" },
    -- ["goto"] = { group = "admin" },
    -- ["bring"] = { group = "admin" },
    -- ["coords"] = { group = "admin" },

    -- Players
    -- ["setjob"] = { group = "admin" },
    -- ["setgroup"] = { group = "admin" },
    -- ["kill"] = { group = "admin" },
    -- ["freeze"] = { group = "admin" },
    -- ["unfreeze"] = { group = "admin" },
    -- ["noclip"] = { group = "admin" },
    -- ["setdim"] = { group = "admin" },
    -- ["setbucket"] = { group = "admin" },
    -- ["players"] = { group = "admin" },

    -- Money and items
    -- ["setaccountmoney"] = { group = "admin" },
    -- ["giveaccountmoney"] = { group = "admin" },
    -- ["removeaccountmoney"] = { group = "admin" },
    -- ["giveitem"] = { group = "admin" },
    -- ["giveweapon"] = { group = "admin" },
    -- ["giveammo"] = { group = "admin" },
    -- ["giveweaponcomponent"] = { group = "admin" },
    -- ["clearinventory"] = { group = "admin" },
    -- ["clearloadout"] = { group = "admin" },

    -- Vehicles
    -- ["car"] = { group = "admin" },
    -- ["cardel"] = { group = "admin" },
    -- ["dv"] = { group = "admin" },
    -- ["fix"] = { group = "admin" },
    -- ["repair"] = { group = "admin" },

    -- System
    -- ["save"] = { group = "admin" },
    -- ["saveall"] = { group = "admin" },
    -- ["refreshjobs"] = { group = "admin" },
    -- ["refreshitems"] = { group = "admin" },
    -- ["clear"] = { group = "user" },
    -- ["cls"] = { group = "user" },
    -- ["clearall"] = { group = "admin" },
    -- ["clsall"] = { group = "admin" },
    -- ["group"] = false,
    -- ["job"] = false,
    -- ["info"] = false,
    -- ["playtime"] = false,
}
