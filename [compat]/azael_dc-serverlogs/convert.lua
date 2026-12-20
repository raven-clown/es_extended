--@ Reads the old config and log calls
local Convert = {}
ServerLogsConvert = Convert

local FROM <const> = "azael_dc-serverlogs"
local PREFIX <const> = "az_"
local BUILTIN <const> = { Login = "join", Logout = "leave", Chat = "chat", Dead = "death" }
local EVENTS <const> = { "azael_discordlogs:sendToDiscord", "azael_dc-serverlogs:sendToDiscord", "azael_dc-serverlogs:insertData" }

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

local function point(value)
    local kind = type(value)
    if kind ~= "table" and kind ~= "vector3" and kind ~= "vector4" then
        return nil
    end
    local x, y, z = tonumber(value.x), tonumber(value.y), tonumber(value.z)
    if x and y and z then
        return ("vector3(%.2f, %.2f, %.2f)"):format(x, y, z)
    end
    return nil
end

local function list(fields, first)
    local out = { first }
    if type(fields) == "table" then
        for i = 1, math.min(#fields, 20) do
            out[#out + 1] = fields[i]
        end
    end
    return out
end

--@ The events that take a picture, keyed by name
local function pictured(config)
    local shot = config.General and config.General.Screenshot
    return shot and shot.Enable and shot.Webhooks or {}
end

---@return { routes: table[], builtins: table[] }
function Convert.setup(config)
    local discord = config.Discord or {}
    local shots = pictured(config)
    local avatar = link(discord.Avatar and discord.Avatar.URL)
    local routes, builtins = {}, {}
    local names, empty = {}, {}
    for name, value in pairs(discord.Webhooks or {}) do
        if type(name) == "string" then
            if link(value) then
                names[#names + 1] = name
            elseif type(value) == "string" and value:match("^%s*$") then
                empty[#empty + 1] = name
            end
        end
    end
    LogForward.claim(PREFIX, names)
    --@ An emptied webhook tells raven_logs to stop waiting for it
    for _, name in ipairs(empty) do
        routes[#routes + 1] = { name = LogForward.category(PREFIX, name), def = { url = "" } }
    end
    for _, name in ipairs(names) do
        local url = link(discord.Webhooks[name])
        local category = LogForward.category(PREFIX, name)
        routes[#routes + 1] = { name = category, def = { url = url, avatar = avatar } }
        if BUILTIN[name] then
            builtins[#builtins + 1] = { event = BUILTIN[name], def = { category = category, screenshot = shots[name] ~= nil or nil } }
        end
    end
    return { routes = routes, builtins = builtins }
end

---@return table|nil log what raven_logs takes
function Convert.input(data, config, resource)
    if type(data) ~= "table" then
        return nil
    end
    local event = text(data.event)
    if not event then
        return nil
    end
    local options = type(data.options) == "table" and data.options or {}
    local colors = config.General and config.General.Color or {}
    local src = tonumber(data.source)
    --@ The old server events also send chat color codes such as ^2
    local code = tonumber(data.color) or tonumber(type(data.color) == "string" and data.color:match("^%^(%d)$") or nil)
    local fields = list(data.fields)
    local at = point(data.coords)
    if at then
        fields[#fields + 1] = { name = "Coordinates", value = at }
    end
    return {
        category = LogForward.category(PREFIX, event),
        event = event,
        title = event,
        message = text(data.content),
        actor = src and src > 0 and src or nil,
        fields = #fields > 0 and fields or nil,
        color = colors[code],
        image = link(data.image),
        public = options.public == true or nil,
        screenshot = pictured(config)[event] ~= nil or nil,
        data = { from = FROM, webhook = event, resource = resource },
    }
end

---@return string|nil mode the old sending mode when it is one that is not supported
function Convert.unsupported(config)
    local kind = config.General and config.General.Option and config.General.Option.Type
    return kind and kind ~= "DISCORD" and tostring(kind) or nil
end

---The server events older scripts trigger, as listed in the old config
function Convert.events(config)
    local handler = config.General and config.General.EventHandler
    if handler and handler.Enable == false then
        return {}
    end
    if not handler or type(handler.Events) ~= "table" then
        return { table.unpack(EVENTS) }
    end
    local out = {}
    for _, name in ipairs(handler.Events) do
        if type(name) == "string" and name ~= "" then
            out[#out + 1] = name
        end
    end
    return out
end

---The arguments of the old server events, in their order
function Convert.legacy(event, content, source, color, hidden)
    return { event = event, content = content, source = source, color = color, options = { public = hidden == true } }
end

---A log from a player's game. It can only be about that player, and only under an event the owner allowed
---@return table|nil log
---@return string|nil blocked the event that is not allowed
function Convert.client(data, config, compat, src)
    if type(data) ~= "table" then
        return nil
    end
    local event = text(data.event)
    if not event then
        return nil
    end
    if not (compat.ClientLogs or {})[event] then
        return nil, event
    end
    local log = Convert.input({
        event = event,
        content = data.content,
        color = data.color,
        source = src,
        fields = list(data.fields, { name = "Sent by", value = "The player's game" }),
    }, config)
    log.data = { from = FROM .. " client", webhook = event }
    return log
end

return Convert
