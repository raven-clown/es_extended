RewardDesk = {}

--@ What the window is told. It sends the number of a reward and gets its page back, everything else is worked out here

local Desk, Wire, Rules, Book, People, Claims = RewardDesk, RewardWire, RewardRules, RewardBook, RewardPeople, RewardClaims
local BEGUN <const> = RewardClaim.BEGUN
local book <const> = People.book

local function taken(entry, kind, period, slot, track, out)
    local state = entry.person.claims[Rules.key(kind, period, slot, track)]
    if state then
        out[#out + 1] = Wire.code(slot, track, state == BEGUN)
    end
end

---@return table|nil page, string|nil why
function Desk.page(playerId)
    local entry, why = People.look(playerId)
    local player = entry and Config.FrameworkPlayer(playerId)
    if not player then
        return nil, why or "offline"
    end
    local person, now = entry.person, os.time()
    local today = book.clock.of(now)
    local days, played, first, length = Rules.round(book, person, today)
    local out = {
        seconds = person.days[today] or 0, left = book.clock.left(now), days = days, played = played, first = first, length = length, streak = Rules.streak(book, person, today),
        pass = People.premium(entry, player), still = entry.from == nil, base = Rules.base(book, person, today), today = {}, calendar = {}, steps = {},
    }
    for _, one in ipairs(book.today.list) do
        taken(entry, Book.TODAY, today, one.slot, Book.NORMAL, out.today)
    end
    for _, track in ipairs({ Book.NORMAL, Book.PREMIUM }) do
        for _, one in ipairs(book.calendar[track].list) do
            taken(entry, Book.CALENDAR, first, one.slot, track, out.calendar)
        end
    end
    for _, one in ipairs(out.streak > 0 and book.streak.list or {}) do
        taken(entry, Book.STREAK, person.streak.start, out.base + one.slot, Book.NORMAL, out.steps)
    end
    return out
end

local does = {}

function does.look()
    return true
end

function does.claim(playerId, kind, slot, track)
    if math.type(kind) ~= "integer" or math.type(slot) ~= "integer" or math.type(track) ~= "integer" then
        Config.FrameworkFlag(playerId, ("claim: %s"):format(tostring(slot)))
        return false, "not_here"
    end
    return Claims.claim(playerId, kind, slot, track)
end

--@ Not a mistake of the player: it is on its way to them
local WAITS <const> = { waits = true }

Config.FrameworkEvent("raven_rewards:do", function(playerId, request, what, ...)
    local name = math.type(what) == "integer" and Wire.DO[what]
    if math.type(request) ~= "integer" or not name then
        return Config.FrameworkFlag(playerId, ("do: %s"):format(tostring(what)))
    end
    local ok, done, why = pcall(does[name], playerId, ...)
    if not ok then
        Console.error("window", "%s for %d: %s", name, playerId, tostring(done))
        done, why = false, "database"
    end
    local read, page, no = pcall(Desk.page, playerId)
    page = read and page or nil
    if not page and done and name == "look" then
        done, why = false, read and no or "database"
    end
    local packed = page and Wire.page.pack(page) or false
    if done then
        return TriggerClientEvent("raven_rewards:answer", playerId, request, true, packed)
    end
    TriggerClientEvent("raven_rewards:answer", playerId, request, false, packed, Config.FrameworkMessage(why or "refused", WAITS[why] and "info" or "error"))
end)

return Desk
