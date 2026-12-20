--@ Reads the old config and log calls
local Convert = {}
NcConvert = Convert

local FROM <const> = "nc_discordlogs"
local PREFIX <const> = "nc_"
local GENERAL <const> = { login = "join", logout = "leave", death = "death", chat = "chat" }

local function text(value)
    if type(value) == "number" then
        return tostring(value)
    end
    if type(value) == "string" and value ~= "" then
        return value
    end
    return nil
end

local function link(value)
    return type(value) == "string" and value:match("^%s*(https://%S+)") or nil
end

local function blank(value)
    return type(value) == "string" and value:match("^%s*$") ~= nil
end

local function player(value, id)
    if type(value) == "table" then
        value = value.source
    end
    return tonumber(value) or tonumber(id)
end

--@ The old before send hook. A hook that raises an error does not lose the log
local function hook(config, url)
    return function(info)
        local will = config.ServerWillSendToDiscord
        if type(will) ~= "function" then
            return true
        end
        local options = {}
        for k, v in pairs(info or {}) do
            options[k] = v
        end
        options.webhook = url
        local ok, answer = pcall(will, options)
        return not ok or (answer and true or false)
    end
end

---@return { routes: table[], builtins: table[] }
function Convert.setup(config)
    local look = config.DefaultMessageData or {}
    local routes, builtins = {}, {}
    local function route(name, url, color)
        routes[#routes + 1] = { name = name, def = { url = url, color = text(color), username = text(look.username), avatar = link(look.avatar) } }
    end
    local names, empty, reserved, emptied = {}, {}, {}, {}
    for name, value in pairs(config.Webhooks or {}) do
        if type(name) == "string" then
            if link(value) then
                names[#names + 1] = name
            elseif blank(value) then
                empty[#empty + 1] = name
            end
        end
    end
    for key in pairs(GENERAL) do
        local entry = (config.GeneralWebhooks or {})[key]
        if type(entry) == "table" then
            if link(entry.webhook) then
                reserved[PREFIX .. key] = true
            elseif blank(entry.webhook) then
                emptied[PREFIX .. key] = true
            end
        end
    end
    LogForward.claim(PREFIX, names, reserved)
    local taken = {}
    for _, name in ipairs(names) do
        taken[LogForward.category(PREFIX, name)] = true
    end
    for _, name in ipairs(empty) do
        emptied[LogForward.category(PREFIX, name)] = true
    end
    --@ Emptied ones go first, so raven_logs stops waiting for a webhook that was taken out
    for category in pairs(emptied) do
        if not taken[category] and not reserved[category] then
            routes[#routes + 1] = { name = category, def = { url = "" } }
        end
    end
    for _, name in ipairs(names) do
        route(LogForward.category(PREFIX, name), link(config.Webhooks[name]), look.color)
    end
    for key, event in pairs(GENERAL) do
        local entry = (config.GeneralWebhooks or {})[key]
        local url = type(entry) == "table" and link(entry.webhook)
        if url then
            local category = PREFIX .. key
            local description = type(entry.description) == "table" and entry.description or {}
            route(category, url, entry.color)
            builtins[#builtins + 1] = {
                event = event,
                def = {
                    category = category,
                    title = text(entry.title),
                    color = text(entry.color),
                    screenshot = entry.screenshot == true or nil,
                    target = text(description.target),
                    noTarget = text(description.no_target),
                    text = text(entry.description),
                    zones = entry.blocked_zone,
                    allow = hook(config, url),
                },
            }
        end
    end
    return { routes = routes, builtins = builtins }
end

---@return table|nil log what raven_logs takes
function Convert.input(options, config, resource)
    if type(options) ~= "table" then
        return nil
    end
    local name = text(options.webhook)
    if not name then
        return nil
    end
    local look = config.DefaultMessageData or {}
    local title, message = text(options.title), text(options.message)
    local body = {}
    if title and message then
        body[#body + 1] = message
    end
    body[#body + 1] = text(options.description)
    local log = {
        category = LogForward.category(PREFIX, name),
        event = name,
        title = title or message or name,
        message = #body > 0 and table.concat(body, "\n") or nil,
        actor = player(options.xPlayer, options.playerId),
        target = player(options.xTarget, options.targetId),
        fields = type(options.fields) == "table" and options.fields or nil,
        color = text(options.color) or text(look.color),
        image = link(options.imageURL),
        public = options.public == true or nil,
        screenshot = options.screenshot == true or nil,
        data = { from = FROM, webhook = name, resource = resource },
    }
    if not hook(config, link((config.Webhooks or {})[name]))(options) then
        log.discord = false
    end
    return log
end

---A log from a player's game. It can only be about that player, and only under a name the owner allowed
---@return table|nil log
---@return string|nil blocked the name that is not allowed
function Convert.client(options, config, compat, src)
    if type(options) ~= "table" then
        return nil
    end
    local name = text(options.webhook)
    if not name then
        return nil
    end
    if not (compat.ClientLogs or {})[name] then
        return nil, name
    end
    local fields = { { name = "Sent by", value = "The player's game" } }
    if type(options.fields) == "table" then
        for i = 1, math.min(#options.fields, 20) do
            fields[#fields + 1] = options.fields[i]
        end
    end
    local log = Convert.input({
        webhook = name,
        title = options.title,
        message = options.message,
        description = options.description,
        color = options.color,
        screenshot = options.screenshot,
        playerId = src,
        fields = fields,
    }, config)
    log.data = { from = FROM .. " client", webhook = name }
    return log
end

return Convert
