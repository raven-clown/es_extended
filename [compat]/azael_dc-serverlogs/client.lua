local KEEP <const> = { "event", "content", "color", "fields" }

exports("insertData", function(data)
    if type(data) ~= "table" then
        return
    end
    local out = {}
    for i = 1, #KEEP do
        out[KEEP[i]] = data[KEEP[i]]
    end
    TriggerServerEvent("azael_dc-serverlogs:client", out)
end)
