RewardWire = {}

--@ What travels between server and client: numbers only, names and things are in the config of both

local Wire, Book = RewardWire, RewardBook

--@ The place in the list is what is sent, only add new ones at the end
Wire.DO = { "claim", "look" }
Wire.DOES = {}
for i, name in ipairs(Wire.DO) do
    Wire.DOES[name] = i
end

--@ Premium ones of the calendar are counted from here. Below zero: it was taken, but not all of it has arrived yet
Wire.PREMIUM = 100000

--@ seconds and left of today, days and seconds of the round, first its first day, length its days, streak in days, pass whether they have
--@ premium, still that the time stands still, base the days before the steps that are shown, then the rewards they have
Wire.page = RavenRow.new({ "seconds", "left", "days", "played", "first", "length", "streak", "pass", "still", "base", "today", "calendar", "steps" })

function Wire.code(slot, track, waits)
    return (slot + (track == Book.PREMIUM and Wire.PREMIUM or 0)) * (waits and -1 or 1)
end

---@return integer slot, integer track, boolean waits
function Wire.read(code)
    local value = math.abs(code)
    local premium = value > Wire.PREMIUM
    return premium and value - Wire.PREMIUM or value, premium and Book.PREMIUM or Book.NORMAL, code < 0
end

return Wire
