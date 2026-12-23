---@diagnostic disable: missing-parameter
local secret <const> = {}
for _, name in ipairs(Console.config.Secret) do
    secret[name] = true
end

local function isForUsers(group)
    if type(group) ~= "table" then
        return group == "user"
    end

    for i = 1, #group do
        if group[i] == "user" then
            return true
        end
    end

    return false
end

---The server id of the first player among the arguments
local function targetOf(suggestion, args)
    for _, argument in ipairs(suggestion and suggestion.arguments or {}) do
        if argument.type == "player" or argument.type == "playerId" then
            local value = args[argument.name]
            return type(value) == "table" and value.source or tonumber(value)
        end
    end
end

---@param name string | table
---@param group string | table
---@param cb function
---@param allowConsole? boolean
---@param suggestion? table
return function(name, group, cb, allowConsole, suggestion)
    if type(name) == "table" then
        for _, v in ipairs(name) do
            ESX.RegisterCommand(v, group, cb, allowConsole, suggestion)
        end
        return
    end

    local override = Config.Commands[name]

    if override == false then
        return
    end

    if type(override) == "table" then
        group = override.group or group

        if override.allowConsole ~= nil then
            allowConsole = override.allowConsole
        end
    end

    if Core.RegisteredCommands[name] then
        ESX.Trace('warn', ("Command ^5%s^7 was registered already, the new one counts"):format(name), true, "commands")

        if Core.RegisteredCommands[name].suggestion then
            TriggerClientEvent("chat:removeSuggestion", -1, ("/%s"):format(name))
        end
    end

    if suggestion then
        if not suggestion.arguments then
            suggestion.arguments = {}
        end
        if not suggestion.help then
            suggestion.help = ""
        end

        if next(ESX.Players) then
            TriggerClientEvent("chat:addSuggestion", -1, ("/%s"):format(name), suggestion.help, suggestion.arguments)
        end
    end

    Core.RegisteredCommands[name] = { group = group, cb = cb, allowConsole = allowConsole, suggestion = suggestion }
    Core.CommandSuggestions[name] = nil
    Core.UserSuggestions = nil

    if suggestion then
        local arguments = {}
        for i = 1, #suggestion.arguments do
            arguments[i] = { name = suggestion.arguments[i].name, help = suggestion.arguments[i].help }
        end

        Core.CommandSuggestions[name] = { suggestion = { help = suggestion.help, arguments = arguments } }
    end

    RegisterCommand(name, function(playerId, args, typed)
        local command = Core.RegisteredCommands[name]

        if not command.allowConsole and playerId == 0 then
            Console.reply(TranslateCap("commanderror_console"))
        else
            local xPlayer, err = ESX.Players[playerId], nil

            if command.suggestion then
                if command.suggestion.validate then
                    if #args ~= #command.suggestion.arguments then
                        err = TranslateCap("commanderror_argumentmismatch", #args, #command.suggestion.arguments)
                    end
                end

                if not err and command.suggestion.arguments then
                    local newArgs = {}

                    for k, v in ipairs(command.suggestion.arguments) do
                        if v.type then
                            if v.type == "number" then
                                local newArg = tonumber(args[k])

                                if newArg then
                                    newArgs[v.name] = newArg
                                else
                                    err = TranslateCap("commanderror_argumentmismatch_number", k)
                                end
                            elseif v.type == "player" or v.type == "playerId" then
                                local targetPlayer = tonumber(args[k])

                                if args[k] == "me" then
                                    targetPlayer = playerId
                                end

                                if targetPlayer then
                                    local xTargetPlayer = ESX.GetPlayerFromId(targetPlayer)

                                    if xTargetPlayer then
                                        if v.type == "player" then
                                            newArgs[v.name] = xTargetPlayer
                                        else
                                            newArgs[v.name] = targetPlayer
                                        end
                                    else
                                        err = TranslateCap("commanderror_invalidplayerid")
                                    end
                                else
                                    err = TranslateCap("commanderror_argumentmismatch_number", k)
                                end
                            elseif v.type == "string" then
                                local newArg = tonumber(args[k])
                                if not newArg then
                                    newArgs[v.name] = args[k]
                                else
                                    err = TranslateCap("commanderror_argumentmismatch_string", k)
                                end
                            elseif v.type == "item" then
                                if ESX.Items[args[k]] then
                                    newArgs[v.name] = args[k]
                                else
                                    err = TranslateCap("commanderror_invaliditem")
                                end
                            elseif v.type == "weapon" then
                                if ESX.GetWeapon(args[k]) then
                                    newArgs[v.name] = string.upper(args[k])
                                else
                                    err = TranslateCap("commanderror_invalidweapon")
                                end
                            elseif v.type == "any" then
                                newArgs[v.name] = args[k]
                            elseif v.type == "merge" then
                                local length = 0
                                for i = 1, k - 1 do
                                    length = length + string.len(args[i]) + 1
                                end
                                local merge = table.concat(args, " ")

                                newArgs[v.name] = string.sub(merge, length)
                            elseif v.type == "coordinate" then
                                local coord = tonumber(args[k]:match("(-?%d+%.?%d*)"))
                                if not coord then
                                    err = TranslateCap("commanderror_argumentmismatch_number", k)
                                else
                                    newArgs[v.name] = coord
                                end
                            end
                        end
                        
                        if ESX.IsFunctionReference(v.Validator and v.Validator.validate) and not err then
                            local candidate = newArgs[v.name]
                            local ok, res = pcall(v.Validator.validate, candidate)
                            if not ok or res ~= true then
                                err = v.Validator.err or TranslateCap("commanderror_argumentmismatch")
                            end
                        end

                        --backwards compatibility
                        if v.validate ~= nil and not v.validate then
                            err = nil
                        end

                        if err then
                            break
                        end
                    end

                    args = newArgs
                end
            end

            if err then
                if playerId == 0 then
                    Console.reply(err)
                else
                    xPlayer.showNotification(err)
                end
            else
                if xPlayer and not isForUsers(command.group) then
                    local shown = secret[name] and name or tostring(typed or name):sub(1, 200)
                    Console.staff("commands", "%s (id %s, %s) used /%s", xPlayer.name, playerId, xPlayer.group, shown)
                    TriggerEvent("esx:commandUsed", playerId, name, shown, targetOf(command.suggestion, args))
                end

                cb(xPlayer or false, args, function(msg)
                    if playerId == 0 then
                        Console.reply(tostring(msg))
                    else
                        xPlayer.showNotification(msg)
                    end
                end)
            end
        end
    end, true)

    if type(group) == "table" then
        for _, v in ipairs(group) do
            ExecuteCommand(("add_ace group.%s command.%s allow"):format(v, name))
        end
    else
        ExecuteCommand(("add_ace group.%s command.%s allow"):format(group, name))
    end
end