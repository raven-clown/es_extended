GangLogos = { of = {} }

--@ Logos gangs upload, what a new one costs, and the ones that wait for the council. A picture comes with a ticket that works once.
--@ It is read from its bytes and gets its name here, a player can send anything

local Logos, Logo = GangLogos, GangLogo
local State, Sign = GangState, GangSign
local L <const> = Config.Logo
local RESOURCE <const> = GetCurrentResourceName()
local TICKET_MS <const>, KEEP_MS <const>, HOUR_MS <const> = 30000, 600000, 3600000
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
--@ When a character sent a picture or asked the council within the last hour
local recent = { up = {}, ask = {} }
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

---@return integer
local function lately(what, identifier)
    local list, from = recent[what][identifier], GetGameTimer() - HOUR_MS
    while list and list[1] and list[1] <= from do
        table.remove(list, 1)
    end
    if list and #list == 0 then
        recent[what][identifier] = nil
    end
    return list and #list or 0
end

local function count(what, identifier)
    local list = recent[what][identifier] or {}
    recent[what][identifier] = list
    list[#list + 1] = GetGameTimer()
end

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

function Logos.price(gang)
    return State.on("logoFee", gang) and L.price or 0
end

---@return integer|nil till When this gang can have the next new logo
function Logos.till(gang)
    return State.on("logoWait", gang) and Logo.waits((Logos.of[gang.id] or {}).changed, L.days, os.time()) or nil
end

--@ Whoever pays with their own money has to be here with the same character
local function there(payer)
    local person = payer.source and State.person(payer.source)
    return person and person.identifier == payer.identifier
end

---@param payer table { source, identifier }
---@return string|nil why The price can not be paid
function Logos.short(gang, payer)
    local price = Logos.price(gang)
    if price <= 0 then
        return nil
    elseif L.from == "gang" then
        local balance = Config.BankBalance(gang.id)
        return not balance and "no_bank" or balance < price and "no_money_gang" or nil
    elseif not there(payer) then
        return "logo_payer"
    end
    return Config.FrameworkMoney(payer.source, L.from) < price and "no_money" or nil
end

---@return string|nil why
function Logos.barred(gang, payer)
    return Logos.till(gang) and "logo_wait" or Logos.short(gang, payer)
end

---@return boolean paid, string|nil why
function Logos.pay(gang, payer)
    local price = Logos.price(gang)
    if price <= 0 then
        return true
    elseif L.from == "gang" then
        local paid, why = Config.BankTake(gang.id, price, Config.Locale.logo_note, ("logo:%d:%s"):format(gang.id, Sign.short(key())))
        return paid, why == "no_money" and "no_money_gang" or why
    elseif not there(payer) then
        return false, "logo_payer"
    end
    return Config.FrameworkPay(payer.source, L.from, price, "gang logo"), "no_money"
end

--@ A new logo is there. What waited for the council is over with it
function Logos.changed(gang)
    if not State.on("logoWait", gang) and not Logos.of[gang.id] then
        return
    end
    local entry = { changed = os.time() }
    Logos.of[gang.id] = entry
    local ok, done = pcall(Config.DatabaseSetLogo, gang.id, entry)
    if not ok or not done then
        Console.error("logos", "when %s changed its logo could not be saved: %s", gang.name, tostring(done))
    end
end

---@return string|nil logo Not one the council put on already
function Logos.wanted(gang)
    local logo = State.on("logoAsk", gang) and (Logos.of[gang.id] or {}).wanted
    return logo and logo ~= gang.logo and logo or nil
end

---@return table|nil asked { by, name, asked }
function Logos.asked(gang)
    return Logos.wanted(gang) and Logos.of[gang.id] or nil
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
    for _, entry in pairs(Logos.of) do
        if entry.wanted == logo then
            return true
        end
    end
    return false
end

--@ Whether a gang may put this picture on: the one it has, the one that waits, or one it just uploaded
function Logos.own(logo, gang)
    return logo == gang.logo or logo == Logos.wanted(gang) or Logos.uploaded(logo, gang)
end

--@ What waits as it was before
---@param entry table|nil
function Logos.put(gang, entry)
    Logos.of[gang.id] = entry
    local ok, done = pcall(Config.DatabaseSetLogo, gang.id, entry or {})
    if not ok or not done then
        Console.error("logos", "the logo %s asked the council for could not be taken back", gang.name)
    end
end

--@ The council or a script gave the gang a logo. The same one does not wait any more, nor one it had and lost
---@param before string|nil The logo until now
function Logos.settle(gang, before)
    local entry = Logos.of[gang.id]
    if entry and entry.wanted and (entry.wanted == gang.logo or entry.wanted == before) then
        Logos.put(gang, { changed = entry.changed })
    end
end

--@ Puts a logo before the council, in the place of the one that waited. nil takes it back
---@return boolean done
function Logos.want(gang, logo, actor)
    local entry = { changed = (Logos.of[gang.id] or {}).changed }
    if logo then
        entry.wanted, entry.asked, entry.by, entry.name = logo, os.time(), actor.identifier, actor.name
    end
    if not Config.DatabaseSetLogo(gang.id, entry) then
        return false
    end
    if logo then
        count("ask", actor.identifier)
    end
    Logos.of[gang.id] = entry
    return true
end

---@return string|nil why
function Logos.often(what, actor)
    return lately(what, actor.identifier) >= L.hourly and "logo_hourly" or nil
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
    elseif not actor.council and Config.LogoBy ~= "leader" then
        return nil, "logo_council"
    elseif math.type(big) ~= "integer" or math.type(small) ~= "integer" or big < 57 or small < 57 or big > L.size * 1024 or small > Logo.SMALL_KB * 1024 then
        return nil, "logo_big"
    end
    local why = Logos.often("up", actor) or sending[actor.identifier] and "logo_busy" or not actor.council and Logos.barred(gang, actor) or actor.may()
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

function Logos.load()
    if not State.on("logo") then
        return
    end
    for _, row in ipairs(Config.DatabaseLoadLogos()) do
        Logos.of[row.gang] = { changed = row.changed, wanted = row.wanted, asked = row.asked, by = row.asked_by, name = row.asked_name }
    end
end

--@ The gang is gone for good
function Logos.drop(gangId)
    Logos.of[gangId] = nil
    Logos.sweep()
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
    count("up", identifier)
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
