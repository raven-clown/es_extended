Core = {}
Core.Input = {}
Core.Events = {}

ESX.PlayerData = {}
ESX.PlayerLoaded = false
ESX.playerId = PlayerId()
ESX.serverId = GetPlayerServerId(ESX.playerId)

ESX.UI = {}
ESX.UI.Menu = {}
ESX.UI.Menu.RegisteredTypes = {}
ESX.UI.Menu.Opened = {}

ESX.Game = {}
ESX.Game.Utils = {}

CreateThread(function()
    while true do
        Wait(100)
        if NetworkIsPlayerActive(ESX.playerId) then
            ESX.DisableSpawnManager()
            DoScreenFadeOut(0)
            Wait(500)
            TriggerServerEvent("esx:onPlayerJoined")
            break
        end
    end
end)

RegisterNetEvent("esx_multicharacter:openMenu", function()
    local playerPed = PlayerPedId()
    
    -- Freeze and hide player
    SetEntityVisible(playerPed, false, false)
    FreezeEntityPosition(playerPed, true)
    SetEntityCoords(playerPed, Config.DefaultSpawns[1].x, Config.DefaultSpawns[1].y, Config.DefaultSpawns[1].z)
    
    ESX.TriggerServerCallback("esx_multicharacter:getCharacters", function(characters)
        ESX.TriggerServerCallback("esx_multicharacter:getCharLimit", function(limit)
            local elements = {}
            
            for i=1, #characters do
                table.insert(elements, {
                    label = characters[i].firstname .. " " .. characters[i].lastname,
                    value = characters[i].identifier,
                    action = "select"
                })
            end
            
            if #characters < limit then
                table.insert(elements, {
                    label = "[Create New Character]",
                    value = "create",
                    action = "create"
                })
            end
            
            ESX.UI.Menu.Open("default", GetCurrentResourceName(), "multichar_selection", {
                title = "Character Selection (" .. #characters .. "/" .. limit .. ")",
                align = "center",
                elements = elements
            }, function(data, menu)
                if data.current.action == "select" then
                    menu.close()
                    TriggerServerEvent("esx_multicharacter:setupCharacter", {
                        action = "select",
                        identifier = data.current.value
                    })
                    
                    -- Restore player state
                    SetEntityVisible(playerPed, true, false)
                    FreezeEntityPosition(playerPed, false)
                elseif data.current.action == "create" then
                    menu.close()
                    OpenCreationMenu()
                end
            end, function(data, menu)
                -- Prevent closing
            end)
        end)
    end)
end)

function OpenCreationMenu()
    local elements = {
        { label = "First Name", name = "firstname", type = "text", value = "" },
        { label = "Last Name", name = "lastname", type = "text", value = "" },
        { label = "Sex (m/f)", name = "sex", type = "text", value = "m" },
        { label = "Date of Birth (DD/MM/YYYY)", name = "dob", type = "text", value = "01/01/1990" },
        { label = "Height (cm)", name = "height", type = "number", value = 180 }
    }
    
    ESX.UI.Menu.Open("dialog", GetCurrentResourceName(), "multichar_creation_firstname", {
        title = "First Name"
    }, function(data1, menu1)
        local firstname = data1.value
        if not firstname or firstname == "" then return end
        menu1.close()
        
        ESX.UI.Menu.Open("dialog", GetCurrentResourceName(), "multichar_creation_lastname", {
            title = "Last Name"
        }, function(data2, menu2)
            local lastname = data2.value
            if not lastname or lastname == "" then return end
            menu2.close()
            
            -- Simplified for demonstration, usually you'd use a better UI or more dialogs
            TriggerServerEvent("esx_multicharacter:setupCharacter", {
                action = "create",
                firstname = firstname,
                lastname = lastname,
                sex = "m",
                dateofbirth = "01/01/1990",
                height = 180
            })
            
            local playerPed = PlayerPedId()
            SetEntityVisible(playerPed, true, false)
            FreezeEntityPosition(playerPed, false)
        end, function(data2, menu2)
            menu2.close()
        end)
    end, function(data1, menu1)
        menu1.close()
    end)
end
