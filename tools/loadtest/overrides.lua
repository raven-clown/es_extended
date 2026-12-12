local options = json.decode(__options)

Config.SaveInterval = options.save
Config.Debug = false

if Config.Database and Config.Database.QuickSave and options.quick ~= nil then
    Config.Database.QuickSave.Enabled = options.quick ~= 0
end
