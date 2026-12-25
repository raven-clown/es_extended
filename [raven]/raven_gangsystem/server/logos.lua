GangLogos = {}

--@ Logos gangs upload. A picture comes with a ticket that works once. It is read from its bytes and gets its name here, a player can
--@ send anything

local Logos, Logo = GangLogos, GangLogo
local State, Sign, Wishes = GangState, GangSign, GangWishes
local L <const> = Config.Logo
local RESOURCE <const> = GetCurrentResourceName()
local TICKET_MS <const>, KEEP_MS <const> = 30000, 600000
--@ A file stays a little longer than it can be used, so one that was saved in the last moment does not go
local SPARE_MS <const> = 60000
--@ Files read at the same time, only a store takes long. The others wait their turn for some seconds
local READS <const>, READ_MS <const> = 32, 10000
local LOOSE <const> = 500
--@ The address of the server is there some seconds after it started
local START_MS <const> = 120000

--@ { [key] = { actor, gang, big, small, ends } }
local tickets = {}
--@ Uploaded and not saved yet: { [name] = { gang, ends } }
local fresh = {}
local sending, reading = {}, 0

local seed = { os.time(), os.clock(), GetGameTimer(), tostring({}), tostring(print) }
for i = 1, 8 do
    seed[#seed + 1] = math.random(0)
end
local make = Sign.maker(table.concat(seed, ":"))

local function key()
    return make(GetGameTimer() .. ":" .. math.random(0))
end

local function tidy()
    local now = GetGameTimer()
    for name, ticket in pairs(tickets) do
        if now > ticket.ends then
            tickets[name] = nil
        end
    end
    for name, entry in pairs(fresh) do
        if now > entry.ends + SPARE_MS then
            fresh[name] = nil
        end
    end
end

local lately = Wishes.hour()

local told = false

--@ The logo as something an <img> can use, for other resources
---@param logo string|nil As the views have it
---@return string|nil
function Logos.address(logo)
    if not Logo.name(logo) then
        return Logo.address(logo, RESOURCE)
    end
    local host = GetConvar("web_baseUrl", ""):gsub("^https?://", ""):gsub("/*$", "")
    local address = Logo.address(logo, RESOURCE, (Logo.base(L, host ~= "" and ("https://%s/%s"):format(host, RESOURCE) or nil)))
    if not address and not told and GetGameTimer() > START_MS then
        told = true
        Console.warning("logos", "this server does not know its own address, so other resources get no uploaded logos. Set url in config.logo.lua")
    end
    return address
end

--@ Whether a file is the logo of a gang, waits for the council or was uploaded a moment ago
local function used(name)
    if fresh[name] then
        return true
    end
    local logo = "/" .. name
    for _, list in ipairs({ State.book.gangs, State.gone }) do
        for _, gang in pairs(list) do
            if gang.logo == logo then
                return true
            end
        end
    end
    return Wishes.holds(logo)
end

--@ Whether a gang may put this picture on: the one it has, the one that waits, or one it just uploaded
function Logos.own(logo, gang)
    return logo == gang.logo or logo == Wishes.wanted(gang, "logo") or Logos.uploaded(logo, gang)
end

--@ Whether this is a picture the gang uploaded a moment ago
function Logos.uploaded(logo, gang)
    local entry = fresh[Logo.name(logo) or ""]
    return entry ~= nil and entry.gang == gang.id and entry.ends > GetGameTimer()
end

--@ A ticket for one logo and its small one, sent in one piece
---@param big integer Bytes
---@param small integer
---@return string|nil key, string|nil why
function Logos.ticket(actor, gang, big, small)
    if not State.on("logoUpload", gang) then
        return nil, "cannot"
    end
    local rules = State.fields(gang)
    if rules.logo.by == "nobody" or not actor.council and rules.logo.by ~= "gang" then
        return nil, rules.logo.by == "nobody" and "field_nobody" or "field_council"
    elseif math.type(big) ~= "integer" or math.type(small) ~= "integer" or big < 57 or small < 57 or big > L.size * 1024 or small > Logo.SMALL_KB * 1024 then
        return nil, "logo_big"
    end
    local why = lately(actor.identifier) >= L.hourly and "logo_hourly" or sending[actor.identifier] and "logo_busy"
        or not actor.council and (Wishes.till(gang, "logo") and "field_wait" or Wishes.short(gang, GangFields.bill(rules, { logo = true }), actor)) or actor.may()
    if why then
        return nil, why
    end
    tidy()
    --@ One for each player, the older one ends
    for name, ticket in pairs(tickets) do
        if ticket.actor.identifier == actor.identifier then
            tickets[name] = nil
        end
    end
    local name = key()
    tickets[name] = { actor = actor, gang = gang, big = big, small = small, ends = GetGameTimer() + TICKET_MS }
    return name
end

---@return string|nil logo, string|nil why
local function accept(ticket, body)
    local gang = ticket.gang
    local why = State.book.gangs[gang.id] ~= gang and "no_gang" or ticket.actor.may()
    if why then
        return nil, why
    end
    if type(body) ~= "string" or #body ~= ticket.big + ticket.small then
        return nil, "logo_type"
    end
    local big, no = Logo.keep(body:sub(1, ticket.big), L.least, L.side, L.size * 1024)
    if not big then
        return nil, no
    end
    local small, other = Logo.keep(body:sub(ticket.big + 1), 1, Logo.SMALL, Logo.SMALL_KB * 1024)
    if not small then
        return nil, other
    end
    local name = Sign.short(key())
    local bigFile, smallFile = Logo.files(name)
    fresh[name] = { gang = gang.id, ends = GetGameTimer() + KEEP_MS }
    SetTimeout(KEEP_MS + SPARE_MS + 1000, Logos.sweep)
    if not Config.DatabaseAddLogoFile(name, gang.id, os.time()) or not Config.LogoSave(bigFile, big) or not Config.LogoSave(smallFile, small) then
        fresh[name] = nil
        Logos.sweep()
        Console.error("logos", "a logo could not be saved, is the folder %s there?", tostring(L.folder))
        return nil, "failed"
    end
    return "/" .. name
end

local sweeping, again = false, false

local function pass()
    --@ In turn, so no gang is between two logos while this looks
    local names = State.inTurn(Config.DatabaseLooseLogos, LOOSE) or {}
    for _, name in ipairs(names) do
        local entry = fresh[name]
        if entry and entry.ends + SPARE_MS <= GetGameTimer() then
            fresh[name] = nil
        end
        --@ A gang can still have it here when the database could not be put back
        if not used(name) then
            local big, small = Logo.files(name)
            if Config.LogoRemove(big) and Config.LogoRemove(small) then
                Config.DatabaseDropLogoFile(name)
            end
        end
    end
end

--@ Files nobody needs go. One that could not be removed is tried again with the next
function Logos.sweep()
    again = true
    if sweeping or not State.ready or not State.on("logoUpload") then
        return
    end
    sweeping = true
    CreateThread(function()
        while again do
            again = false
            local ok, err = pcall(pass)
            if not ok then
                Console.error("logos", "old logos could not be removed: %s", tostring(err))
            end
        end
        sweeping = false
    end)
end

local HEADERS <const> = {
    ["Access-Control-Allow-Origin"] = "*",
    ["Access-Control-Allow-Methods"] = "GET, POST",
    ["Access-Control-Allow-Headers"] = "Content-Type",
    ["X-Content-Type-Options"] = "nosniff",
}

local function reply(res, status, body, kind, cache)
    local headers = { ["Content-Type"] = kind or "application/json; charset=utf-8", ["Cache-Control"] = cache or "no-store" }
    for name, value in pairs(HEADERS) do
        headers[name] = value
    end
    res.writeHead(status, headers)
    res.send(body or "")
end

local function serve(res, file)
    --@ Players have the address of the store, only somebody else asks here
    --@ A name nobody has never gets as far as the store
    if not file or Config.LogosOutside and L.public or not used(file:sub(1, 12)) then
        return reply(res, 404)
    end
    local ends = GetGameTimer() + READ_MS
    while reading >= READS do
        if GetGameTimer() > ends then
            return reply(res, 503)
        end
        Wait(50)
    end
    reading = reading + 1
    local ok, data = pcall(Config.LogoRead, file)
    reading = reading - 1
    if not ok or not data then
        return reply(res, 404)
    end
    --@ A name never gets another picture
    reply(res, 200, data, "image/png", "public, max-age=604800, immutable")
end

local function handle(req, res)
    local path = tostring(req.path or ""):match("^[^?]*")
    if req.method == "OPTIONS" then
        --@ Not 204, FXServer sends a body with every answer
        return reply(res, 200)
    elseif req.method == "GET" then
        return serve(res, Logo.file(path))
    end
    local name = req.method == "POST" and path:match("^/up/(%x+)$")
    local ticket = name and tickets[name]
    if not ticket or ticket.ends < GetGameTimer() then
        return reply(res, 404)
    end
    --@ Used up now, or two uploads could share it
    tickets[name] = nil
    local identifier = ticket.actor.identifier
    lately(identifier, true)
    --@ The size has to be said before anything is read, or a body without an end would fill the memory
    local size
    for header, value in pairs(req.headers or {}) do
        header = tostring(header):lower()
        if header == "transfer-encoding" then
            return reply(res, 411)
        elseif header == "content-length" then
            size = tonumber(value)
        end
    end
    if size ~= ticket.big + ticket.small then
        return reply(res, size and 413 or 411)
    end
    req.setDataHandler(function(body)
        if sending[identifier] then
            return reply(res, 400, json.encode({ why = "logo_busy" }))
        end
        sending[identifier] = true
        CreateThread(function()
            local ok, logo, why = pcall(accept, ticket, body)
            sending[identifier] = nil
            if not ok then
                Console.error("logos", "an upload failed: %s", tostring(logo))
                logo, why = nil, "failed"
            end
            reply(res, logo and 200 or 400, json.encode({ logo = logo, why = why }))
        end)
    end)
end

if State.on("logoUpload") then
    SetHttpHandler(function(req, res)
        CreateThread(function()
            local ok, err = pcall(handle, req, res)
            if not ok then
                Console.error("logos", "a request failed: %s", tostring(err))
                pcall(reply, res, 500)
            end
        end)
    end)
end

return Logos
