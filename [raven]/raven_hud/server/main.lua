local on = 0
for _, feature in pairs(HudSetup.features) do
    on = on + (feature and 1 or 0)
end

Console.loaded(on, "parts")
