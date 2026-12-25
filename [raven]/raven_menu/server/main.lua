local settings = RavenMenuSettings.read(Config, function(text, ...)
    Console.warning("config", text, ...)
end)

local kinds = 0
for i = 1, #RavenMenuSettings.KINDS do
    if settings.features[RavenMenuSettings.KINDS[i]] then
        kinds = kinds + 1
    end
end
Console.loaded(kinds, "kinds of menus")
