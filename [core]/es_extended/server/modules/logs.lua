local settings = Config.DiscordLogs or {}
local hooks = settings.Webhooks or {}
local colors = settings.Colors or {}
local queues = {}
local maxQueue <const> = settings.MaxQueue or 200
local started = false

local function flush()
    for webhook, queue in pairs(queues) do
        if #queue > 0 then
            local batch = {}

            for i = 1, math.min(10, #queue) do
                batch[i] = queue[i]
            end

            local rest, n = {}, 0

            for i = #batch + 1, #queue do
                n = n + 1
                rest[n] = queue[i]
            end

            queues[webhook] = rest

            PerformHttpRequest(webhook, function() end, "POST", json.encode({ username = settings.Author or "es_extended", embeds = batch }), {
                ["Content-Type"] = "application/json",
            })
        end
    end
end

local function forward(name, embed, actor)
    if GetResourceState("raven_logs") ~= "started" then
        return false
    end

    local ok = pcall(function()
        exports.raven_logs:log({
            category = name,
            title = embed.title,
            message = embed.description,
            fields = embed.fields,
            color = embed.color,
            actor = actor,
        })
    end)

    return ok
end

local function push(name, embed, actor)
    if forward(name, embed, actor) then
        return
    end

    if settings.Enabled == false then
        return
    end

    if actor and GetPlayerName(actor) then
        local xPlayer = ESX.Players[actor]
        local fields = embed.fields or {}

        local name = GetPlayerName(actor):gsub("[\r\n]+", " "):gsub("([\\%*_~`|>#%[%]%(%)<:])", "\\%1")
        table.insert(fields, 1, { name = "Player", value = ("%s [%s]"):format(name, actor), inline = true })
        table.insert(fields, 2, { name = "Identifier", value = xPlayer and xPlayer.identifier or "?", inline = true })
        embed.fields = fields
    end

    local webhook = hooks[name]

    if not webhook or webhook == "" then
        webhook = hooks.default
    end

    if not webhook or webhook == "" then
        return
    end

    local queue = queues[webhook]

    if not queue then
        queue = {}
        queues[webhook] = queue
    end

    if #queue >= maxQueue then
        table.remove(queue, 1)
    end

    embed.color = colors[embed.color] or colors.default
    embed.footer = { text = ("%s | %s"):format(settings.Footer or "es_extended", os.date("%Y-%m-%d %H:%M:%S")) }
    queue[#queue + 1] = embed

    if not started then
        started = true

        CreateThread(function()
            while true do
                Wait(settings.FlushInterval or 2500)
                flush()
            end
        end)
    end
end

local enabledFunctions <const> = Config.Functions.Server

if enabledFunctions.DiscordLog ~= false then
    ---@param name string key in Config.DiscordLogs.Webhooks
    ---@param title string
    ---@param color string key in Config.DiscordLogs.Colors
    ---@param message string
    ---@param actor? number player the log is about, adds their details (and a screenshot with raven_logs)
    function ESX.DiscordLog(name, title, color, message, actor)
        push(name, { title = title, color = color, description = message }, tonumber(actor))
    end
end

if enabledFunctions.DiscordLogFields ~= false then
    ---@param name string
    ---@param title string
    ---@param color string
    ---@param fields { name: string, value: any, inline?: boolean }[]
    ---@param actor? number player the log is about, adds their details (and a screenshot with raven_logs)
    function ESX.DiscordLogFields(name, title, color, fields, actor)
        for i = 1, #fields do
            fields[i].value = tostring(fields[i].value)
        end

        push(name, { title = title, color = color, fields = fields }, tonumber(actor))
    end
end
