AgencyHistory = {}

--@ What happened in the agencies. There is nothing here that deletes a line, only the days in the config do

local History, People, Writer, Wire = AgencyHistory, AgencyPeople, AgencyWriter, AgencyWire

local on <const>, rule <const> = People.book.features.history, People.book.settings.history
local KINDS <const> = {
    people = { Wire.KIND.joined, Wire.KIND.rank, Wire.KIND.kicked, Wire.KIND.quit, Wire.KIND.changed },
    duty = { Wire.KIND.on, Wire.KIND.off },
    pay = { Wire.KIND.extra, Wire.KIND.rules, Wire.KIND.paid },
}
--@ They stay when the others go, because the window shows since when somebody is a member
local KEPT <const> = { Wire.KIND.joined, Wire.KIND.rank }

local last, early = nil, {}
local listeners = {}
--@ ms that reading waits for what is still being written, so that whoever asks right after something happened gets it too
local SETTLE <const> = 2000

---@param run fun(line: table)
function History.on(run)
    listeners[#listeners + 1] = run
end

local function write(line)
    last = last + 1
    line.id = last
    Writer.push(function()
        Config.DatabaseLog(line)
    end)
    for _, run in ipairs(listeners) do
        run(line)
    end
end

---@param kind string of AgencyWire.KINDS
---@param line table { by, byName, about, aboutName, a, b, reason }
function History.add(kind, agency, line)
    if not on then
        return
    end
    line.kind, line.agency, line.at = Wire.KIND[kind], agency, os.time()
    if last then
        write(line)
    else
        early[#early + 1] = line
    end
end

--@ A line as the window gets it
---@return table
function History.pack(line)
    return Wire.log.pack({
        id = line.id, at = line.at, kind = line.kind, by = line.by and line.by ~= "" and line.by ~= line.about and line.byName or nil, about = line.aboutName, a = line.a or 0, b = line.b or 0,
        reason = line.reason and line.reason ~= "" and line.reason or nil,
    })
end

--@ A page, the newest first. Waits for the database
---@param options table { filter, before }
---@param about string|nil only what is about this character
---@return table[]|nil rows, boolean more
function History.page(agency, options, about, limit)
    limit = limit or rule.page
    Writer.settled(SETTLE)
    local ok, rows = pcall(Config.DatabaseHistory, {
        agency = agency, from = os.time() - rule.days * 86400, before = math.tointeger(options.before), about = about, kinds = KINDS[Wire.FILTERS[math.tointeger(options.filter)]], limit = limit + 1,
    })
    if not ok then
        return nil, false
    end
    local more = #rows > limit
    rows[limit + 1] = nil
    return rows, more
end

---@return integer|nil joined, integer|nil rank
function History.dates(agency, identifier)
    if not on then
        return nil
    end
    Writer.settled(SETTLE)
    local ok, joined, rank = pcall(Config.DatabaseDates, agency, identifier, Wire.KIND.joined, Wire.KIND.rank)
    if ok then
        return joined, rank
    end
end

---@param from integer the highest number in the table
function History.start(from)
    last = from
    for _, line in ipairs(early) do
        write(line)
    end
    early = {}
end

--@ Old lines go in small piles, once an hour
function History.clean()
    local keep = People.book.settings.keep
    while true do
        local now, more = os.time(), true
        while more do
            local ok, answer = pcall(Config.DatabaseClean, keep and now - keep * 86400 or nil, now - rule.days * 86400, KEPT)
            more = ok and answer
            Wait(more and 500 or 0)
        end
        Wait(3600000)
    end
end

return History
