local function move(xPlayer, coords, bucket)
    if GetPlayerRoutingBucket(xPlayer.source) ~= bucket then
        Core.MovePlayerToBucket(xPlayer.source, bucket)
    end

    coords.bucket = bucket
    xPlayer.setCoords(coords)
end

-- staff who watch somebody go back to their own place first
local function comeBack(xPlayer)
    local place, bucket, away = Core.PlaceOf(xPlayer)

    if away then
        move(xPlayer, place, bucket)
    end

    return place, bucket
end

ESX.RegisterCommand(
    { "setcoords", "tp" },
    "admin",
    function(xPlayer, args)
        local _, bucket = Core.PlaceOf(xPlayer)

        move(xPlayer, { x = args.x, y = args.y, z = args.z }, bucket)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Set Coordinates /setcoords Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "X Coord", value = args.x, inline = true },
        --         { name = "Y Coord", value = args.y, inline = true },
        --         { name = "Z Coord", value = args.z, inline = true },
        --     })
        -- end
    end,
    false,
    {
        help = TranslateCap("command_setcoords"),
        validate = true,
        arguments = {
            { name = "x", help = TranslateCap("command_setcoords_x"), type = "coordinate" },
            { name = "y", help = TranslateCap("command_setcoords_y"), type = "coordinate" },
            { name = "z", help = TranslateCap("command_setcoords_z"), type = "coordinate" },
        },
    }
)

ESX.RegisterCommand(
    "setjob",
    "admin",
    function(xPlayer, args, showError)
        if not ESX.DoesJobExist(args.job, args.grade) then
            return showError(TranslateCap("command_setjob_invalid"))
        end

        args.playerId.setJob(args.job, args.grade)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Set Job /setjob Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Job", value = args.job, inline = true },
        --         { name = "Grade", value = args.grade, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_setjob"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "job", help = TranslateCap("command_setjob_job"), type = "string" },
            { name = "grade", help = TranslateCap("command_setjob_grade"), type = "number" },
        },
    }
)

local upgrades = Config.SpawnVehMaxUpgrades and {
    plate = "ADMINCAR",
    modEngine = 3,
    modBrakes = 2,
    modTransmission = 2,
    modSuspension = 3,
    modArmor = true,
    windowTint = 1,
} or {}

ESX.RegisterCommand(
    "car",
    "admin",
    function(xPlayer, args, showError)
        if not xPlayer then
            return showError("[^1ERROR^7] The xPlayer value is nil")
        end

        local playerPed = GetPlayerPed(xPlayer.source)
        local place, xRoutingBucket = comeBack(xPlayer)
        local playerVehicle = GetVehiclePedIsIn(playerPed, false)

        if not args.car or type(args.car) ~= "string" then
            args.car = "adder"
        end

        if playerVehicle then
            DeleteEntity(playerVehicle)
        end

        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Spawn Car /car Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Vehicle", value = args.car, inline = true },
        --     })
        -- end

        ESX.OneSync.SpawnVehicle(args.car, vector3(place.x, place.y, place.z), place.heading, upgrades, function(networkId)
            if networkId then
                local vehicle = NetworkGetEntityFromNetworkId(networkId)

                if xRoutingBucket ~= 0 then
                    SetEntityRoutingBucket(vehicle, xRoutingBucket)
                end

                for _ = 1, 100 do
                    Wait(0)
                    SetPedIntoVehicle(playerPed, vehicle, -1)

                    if GetVehiclePedIsIn(playerPed, false) == vehicle then
                        break
                    end
                end

                if GetVehiclePedIsIn(playerPed, false) ~= vehicle then
                    showError("[^1ERROR^7] The player could not be seated in the vehicle")
                end
            end
        end)
    end,
    false,
    {
        help = TranslateCap("command_car"),
        validate = false,
        arguments = {
            { name = "car", validate = false, help = TranslateCap("command_car_car"), type = "string" },
        },
    }
)

ESX.RegisterCommand(
    { "cardel", "dv" },
    "admin",
    function(xPlayer, args)
        local ped = GetPlayerPed(xPlayer.source)
        local pedVehicle = GetVehiclePedIsIn(ped, false)

        if DoesEntityExist(pedVehicle) then
            DeleteEntity(pedVehicle)
        end

        local coords = GetEntityCoords(ped)
        local Vehicles = ESX.OneSync.GetVehiclesInArea(coords, tonumber(args.radius) or 5.0)
        for i = 1, #Vehicles do
            local Vehicle = NetworkGetEntityFromNetworkId(Vehicles[i])
            if DoesEntityExist(Vehicle) then
                DeleteEntity(Vehicle)
            end
        end
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Delete Vehicle /dv Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --     })
        -- end
    end,
    false,
    {
        help = TranslateCap("command_cardel"),
        validate = false,
        arguments = {
            { name = "radius", validate = false, help = TranslateCap("command_cardel_radius"), type = "number" },
        },
    }
)

ESX.RegisterCommand(
    { "fix", "repair" },
    "admin",
    function(xPlayer, args, showError)
        local xTarget = args.playerId
        local ped = GetPlayerPed(xTarget.source)
        local pedVehicle = GetVehiclePedIsIn(ped, false)
        if not pedVehicle or GetPedInVehicleSeat(pedVehicle, -1) ~= ped then
            showError(TranslateCap("not_in_vehicle"))
            return
        end
        xTarget.triggerEvent("esx:repairPedVehicle")
        xPlayer.showNotification(TranslateCap("command_repair_success"), true, false, 140)
        if xPlayer.source ~= xTarget.source then
            xTarget.showNotification(TranslateCap("command_repair_success_target"), true, false, 140)
        end
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Fix Vehicle /fix Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = xTarget.name, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_repair"),
        validate = false,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand(
    "setaccountmoney",
    "admin",
    function(xPlayer, args, showError)
        if not args.playerId.getAccount(args.account) then
            return showError(TranslateCap("command_giveaccountmoney_invalid"))
        end
        args.playerId.setAccountMoney(args.account, args.amount, "Government Grant")
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Set Account Money /setaccountmoney Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Account", value = args.account, inline = true },
        --         { name = "Amount", value = args.amount, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_setaccountmoney"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "account", help = TranslateCap("command_giveaccountmoney_account"), type = "string" },
            { name = "amount", help = TranslateCap("command_setaccountmoney_amount"), type = "number" },
        },
    }
)

ESX.RegisterCommand(
    "giveaccountmoney",
    "admin",
    function(xPlayer, args, showError)
        if not args.playerId.getAccount(args.account) then
            return showError(TranslateCap("command_giveaccountmoney_invalid"))
        end
        args.playerId.addAccountMoney(args.account, args.amount, "Government Grant")
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Give Account Money /giveaccountmoney Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Account", value = args.account, inline = true },
        --         { name = "Amount", value = args.amount, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_giveaccountmoney"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "account", help = TranslateCap("command_giveaccountmoney_account"), type = "string" },
            { name = "amount", help = TranslateCap("command_giveaccountmoney_amount"), type = "number" },
        },
    }
)

ESX.RegisterCommand(
    "removeaccountmoney",
    "admin",
    function(xPlayer, args, showError)
        if not args.playerId.getAccount(args.account) then
            return showError(TranslateCap("command_removeaccountmoney_invalid"))
        end
        args.playerId.removeAccountMoney(args.account, args.amount, "Government Tax")
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Remove Account Money /removeaccountmoney Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Account", value = args.account, inline = true },
        --         { name = "Amount", value = args.amount, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_removeaccountmoney"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "account", help = TranslateCap("command_removeaccountmoney_account"), type = "string" },
            { name = "amount", help = TranslateCap("command_removeaccountmoney_amount"), type = "number" },
        },
    }
)

ESX.RegisterCommand(
    "giveitem",
    "admin",
    function(xPlayer, args, showError)
        local ok, why = args.playerId.addInventoryItem(args.item, args.count)

        if not ok then
            if why == "limit" then
                local item = ESX.Items[args.item]
                return showError(TranslateCap("command_giveitem_limit", args.playerId.name, item.limit, item.label))
            end

            return showError(TranslateCap("command_giveitem_failed"))
        end
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Give Item /giveitem Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Item", value = args.item, inline = true },
        --         { name = "Quantity", value = args.count, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_giveitem"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "item", help = TranslateCap("command_giveitem_item"), type = "item" },
            { name = "count", help = TranslateCap("command_giveitem_count"), type = "number", Validator = {
                validate = function(x) return x > 0 end,
                err = TranslateCap("commanderror_argumentmismatch_positive_number", "count")
            }},
        },
    }
)

ESX.RegisterCommand(
    "giveweapon",
    "admin",
    function(xPlayer, args, showError)
        if args.playerId.hasWeapon(args.weapon) then
            return showError(TranslateCap("command_giveweapon_hasalready"))
        end
        args.playerId.addWeapon(args.weapon, args.ammo)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Give Weapon /giveweapon Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Weapon", value = args.weapon, inline = true },
        --         { name = "Ammo", value = args.ammo, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_giveweapon"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "weapon", help = TranslateCap("command_giveweapon_weapon"), type = "weapon" },
            { name = "ammo", help = TranslateCap("command_giveweapon_ammo"), type = "number" },
        },
    }
)

ESX.RegisterCommand(
    "giveammo",
    "admin",
    function(xPlayer, args, showError)
        if not args.playerId.hasWeapon(args.weapon) then
            return showError(TranslateCap("command_giveammo_noweapon_found"))
        end
        args.playerId.addWeaponAmmo(args.weapon, args.ammo)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Give Ammunition /giveammo Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Weapon", value = args.weapon, inline = true },
        --         { name = "Ammo", value = args.ammo, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_giveweapon"),
        validate = false,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "weapon", help = TranslateCap("command_giveammo_weapon"), type = "weapon" },
            { name = "ammo", help = TranslateCap("command_giveammo_ammo"), type = "number" },
        },
    }
)

ESX.RegisterCommand(
    "giveweaponcomponent",
    "admin",
    function(xPlayer, args, showError)
        if args.playerId.hasWeapon(args.weaponName) then
            local component = ESX.GetWeaponComponent(args.weaponName, args.componentName)

            if component then
                if args.playerId.hasWeaponComponent(args.weaponName, args.componentName) then
                    showError(TranslateCap("command_giveweaponcomponent_hasalready"))
                else
                    args.playerId.addWeaponComponent(args.weaponName, args.componentName)
                    -- if Config.AdminLogging then
                    --     ESX.DiscordLogFields("UserActions", "Give Weapon Component /giveweaponcomponent Triggered!", "pink", {
                    --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
                    --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
                    --         { name = "Target", value = args.playerId.name, inline = true },
                    --         { name = "Weapon", value = args.weaponName, inline = true },
                    --         { name = "Component", value = args.componentName, inline = true },
                    --     })
                    -- end
                end
            else
                showError(TranslateCap("command_giveweaponcomponent_invalid"))
            end
        else
            showError(TranslateCap("command_giveweaponcomponent_missingweapon"))
        end
    end,
    true,
    {
        help = TranslateCap("command_giveweaponcomponent"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "weaponName", help = TranslateCap("command_giveweapon_weapon"), type = "weapon" },
            { name = "componentName", help = TranslateCap("command_giveweaponcomponent_component"), type = "string" },
        },
    }
)

ESX.RegisterCommand({ "clear", "cls" }, "user", function(xPlayer)
    xPlayer.triggerEvent("chat:clear")
end, false, { help = TranslateCap("command_clear") })

ESX.RegisterCommand({ "clearall", "clsall" }, "admin", function(xPlayer)
    TriggerClientEvent("chat:clear", -1)
    -- if Config.AdminLogging then
    --     ESX.DiscordLogFields("UserActions", "Clear Chat /clearall Triggered!", "pink", {
    --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
    --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
    --     })
    -- end
end, true, { help = TranslateCap("command_clearall") })

ESX.RegisterCommand("refreshjobs", "admin", function()
    ESX.RefreshJobs()
end, true, { help = TranslateCap("command_clearall") })

ESX.RegisterCommand("refreshitems", "admin", function(xPlayer)
    local function report(msg)
        if xPlayer then
            xPlayer.showNotification(msg)
        else
            Console.reply(msg)
        end
    end

    local ok, err = Core.ReloadItemLimits()

    if not ok then
        report(TranslateCap("command_refreshitems_config", err))
    end

    ok, err = Core.ReloadItemUses()

    if not ok then
        report(TranslateCap("command_refreshitems_uses", err))
    end

    report(TranslateCap("command_refreshitems_success", ESX.RefreshItems()))
end, true, { help = TranslateCap("command_refreshitems") })

ESX.RegisterCommand(
    "clearinventory",
    "admin",
    function(xPlayer, args)
        for name, v in pairs(args.playerId.inventory) do
            if v.count > 0 then
                args.playerId.setInventoryItem(name, 0)
            end
        end
        TriggerEvent("esx:playerInventoryCleared", args.playerId)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Clear Inventory /clearinventory Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_clearinventory"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand(
    "clearloadout",
    "admin",
    function(xPlayer, args)
        for i = #args.playerId.loadout, 1, -1 do
            args.playerId.removeWeapon(args.playerId.loadout[i].name)
        end
        TriggerEvent("esx:playerLoadoutCleared", args.playerId)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "/clearloadout Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_clearloadout"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand(
    "setgroup",
    "admin",
    function(xPlayer, args)
        if not args.playerId then
            args.playerId = xPlayer.source
        end
        if args.group == "superadmin" then
            args.group = "admin"
            Console.warning("commands", "there is no group named %s, %s gets %s", "superadmin", args.playerId.name, "admin")
        end
        args.playerId.setGroup(args.group)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "/setgroup Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Group", value = args.group, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_setgroup"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "group", help = TranslateCap("command_setgroup_group"), type = "string" },
        },
    }
)

ESX.RegisterCommand(
    "save",
    "admin",
    function(_, args)
        local target, startTime = args.playerId, GetGameTimer()

        Core.SavePlayer(target, function(success)
            if success then
                Console.save("command", "%s (id %s) saved in %s", target.name, target.source, Console.time(GetGameTimer() - startTime, "save"))
            end
        end)
    end,
    true,
    {
        help = TranslateCap("command_save"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand("saveall", "admin", function()
    Core.SavePlayers()
end, true, { help = TranslateCap("command_saveall") })

ESX.RegisterCommand("group", { "user", "admin" }, function(xPlayer)
    xPlayer.showNotification(xPlayer.getGroup())
end, false)

ESX.RegisterCommand("job", { "user", "admin" }, function(xPlayer)
    local job = xPlayer.getJob()

    xPlayer.showNotification(("%s, %s, %s"):format(job.label, job.grade_label, job.onDuty and "On Duty" or "Off Duty"))
end, false)

ESX.RegisterCommand("info", { "user", "admin" }, function(xPlayer)
    xPlayer.showNotification(("ID %s, %s, %s, %s"):format(xPlayer.source, xPlayer.getName(), xPlayer.getGroup(), xPlayer.getJob().label))
end, false)

ESX.RegisterCommand("coords", "admin", function(xPlayer)
    local coords = Core.PlaceOf(xPlayer)
    local text = ("vector4(%.2f, %.2f, %.2f, %.2f)"):format(coords.x, coords.y, coords.z, coords.heading)

    xPlayer.showNotification(text)
    Console.reply("%s (id %s) is at %s", xPlayer.name, xPlayer.source, text)
end, false)

ESX.RegisterCommand("tpm", "admin", function(xPlayer)
    comeBack(xPlayer)
    xPlayer.triggerEvent("esx:tpm")
    -- if Config.AdminLogging then
    --     ESX.DiscordLogFields("UserActions", "Admin Teleport /tpm Triggered!", "pink", {
    --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
    --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
    --     })
    -- end
end, false)

ESX.RegisterCommand(
    "goto",
    "admin",
    function(xPlayer, args)
        local targetCoords, targetDim = Core.PlaceOf(args.playerId)

        move(xPlayer, targetCoords, targetDim)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Admin Teleport /goto Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Target Coords", value = targetCoords, inline = true },
        --     })
        -- end
    end,
    false,
    {
        help = TranslateCap("command_goto"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand(
    "bring",
    "admin",
    function(xPlayer, args)
        local playerCoords, srcDim = Core.PlaceOf(xPlayer)

        move(args.playerId, playerCoords, srcDim)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Admin Teleport /bring Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Target Coords", value = targetCoords, inline = true },
        --     })
        -- end
    end,
    false,
    {
        help = TranslateCap("command_bring"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand(
    "kill",
    "admin",
    function(xPlayer, args)
        args.playerId.triggerEvent("esx:killPlayer")
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Kill Command /kill Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_kill"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand(
    "freeze",
    "admin",
    function(xPlayer, args)
        Core.SetAntiCheatExempt(args.playerId.source, -1, "godmode")
        Core.SetAntiCheatExempt(args.playerId.source, -1, "abilities")
        args.playerId.triggerEvent("esx:freezePlayer", "freeze")
        Core.SetFrozen(args.playerId.source, true)
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Admin Freeze /freeze Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_freeze"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand(
    "unfreeze",
    "admin",
    function(xPlayer, args)
        args.playerId.triggerEvent("esx:freezePlayer", "unfreeze")
        Core.SetFrozen(args.playerId.source, false)
        Core.SetAntiCheatExempt(args.playerId.source, 0, "godmode")
        Core.SetAntiCheatExempt(args.playerId.source, 0, "abilities")
        Core.SetAntiCheatExempt(args.playerId.source, 5000, "godmode")
        Core.SetAntiCheatExempt(args.playerId.source, 5000, "abilities")
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Admin UnFreeze /unfreeze Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_unfreeze"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
        },
    }
)

ESX.RegisterCommand("noclip", "admin", function(xPlayer)
    xPlayer.triggerEvent("esx:noclip")
    -- if Config.AdminLogging then
    --     ESX.DiscordLogFields("UserActions", "Admin NoClip /noclip Triggered!", "pink", {
    --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
    --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
    --     })
    -- end
end, false)

ESX.RegisterCommand("players", "admin", function(xPlayer, args, showError)
    local xPlayers = ESX.GetExtendedPlayers()

    if xPlayer then
        return xPlayer.showNotification(("%d online"):format(#xPlayers))
    end

    table.sort(xPlayers, function(a, b) return a.source < b.source end)
    Console.reply("%d online", #xPlayers)

    for i = 1, #xPlayers do
        local player = xPlayers[i]
        Console.reply("  %s  %s, %s, %s", player.source, player.getName(), player.getGroup(), player.identifier)
    end
end, true)

ESX.RegisterCommand(
    {"setdim", "setbucket"},
    "admin",
    function(xPlayer, args)
        local place, _, away = Core.PlaceOf(args.playerId)

        if away then
            move(args.playerId, place, args.dimension)
        else
            Core.MovePlayerToBucket(args.playerId.source, args.dimension)
        end
        -- if Config.AdminLogging then
        --     ESX.DiscordLogFields("UserActions", "Admin Set Dim /setdim Triggered!", "pink", {
        --         { name = "Player", value = xPlayer and xPlayer.name or "Server Console", inline = true },
        --         { name = "ID", value = xPlayer and xPlayer.source or "Unknown ID", inline = true },
        --         { name = "Target", value = args.playerId.name, inline = true },
        --         { name = "Dimension", value = args.dimension, inline = true },
        --     })
        -- end
    end,
    true,
    {
        help = TranslateCap("command_setdim"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "dimension", help = TranslateCap("commandgeneric_dimension"), type = "number" },
        },
    }
)

