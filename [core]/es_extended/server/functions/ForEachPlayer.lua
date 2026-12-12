---@param fn fun(xPlayer: table)
---@param options? { batch?: number, delay?: number, done?: fun(count: number) } batch = players per step, delay = ms between steps
return function(fn, options)
    options = options or {}

    local batch <const> = math.max(1, options.batch or 100)
    local delay <const> = math.max(0, options.delay or 0)
    local ids, count = {}, 0

    for playerId in pairs(ESX.Players) do
        count = count + 1
        ids[count] = playerId
    end

    CreateThread(function()
        local handled = 0

        for i = 1, count do
            local xPlayer = ESX.Players[ids[i]]

            if xPlayer then
                handled = handled + 1

                local ok, err = pcall(fn, xPlayer)

                if not ok then
                    ESX.Trace('error', ("ForEachPlayer callback failed: %s"):format(err), true)
                end
            end

            if i % batch == 0 then
                Wait(delay)
            end
        end

        if options.done then
            options.done(handled)
        end
    end)
end
