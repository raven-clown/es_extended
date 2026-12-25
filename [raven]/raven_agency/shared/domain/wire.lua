AgencyWire = {}

--@ What travels between server and client: numbers and names, no texts of ours. The place in each list is what is sent and saved, only add
--@ new ones at the end

local Wire = AgencyWire

--@ What the window asks for. Each one gets an answer
Wire.ASKS = { "open", "members", "member", "log", "near", "invite", "rank", "kick", "quit", "duty", "bank", "pay", "slip", "paynow", "extra", "rules" }

--@ A line of the history. by is who did it, about whom it is, a and b are numbers:
--@   joined   a the grade
--@   rank     a the new grade, b the old one
--@   kicked   b the grade they had, with a reason
--@   quit     b the grade they had
--@   changed  b the grade they had. An admin or a script gave them another job, or they said yes to another agency
--@   on       a the grade
--@   off      a the seconds that count, b the place in Wire.WHYS
--@   extra    a what a leader added to the pay of somebody, below 0 what they took off, with a reason
--@   rules    the reason says what is another one: "share 60 50,s2 1500 1700", the old number first
--@   paid     a the sum, b how many people. about is nobody, by nobody when the time had come
Wire.KINDS = { "joined", "rank", "kicked", "quit", "changed", "on", "off", "extra", "rules", "paid" }

--@ Why a shift was over: the player, the game was left, the job is another one, or they stood still for too long
Wire.WHYS = { "off", "gone", "left", "idle" }

--@ The client sends the ids of so many players who stand close, the nearest first
Wire.AROUND = 32

--@ What a page of the history shows
Wire.FILTERS = { "all", "people", "duty", "pay" }

Wire.ASK, Wire.KIND, Wire.WHY, Wire.FILTER = {}, {}, {}, {}
for _, pair in ipairs({ { Wire.ASKS, Wire.ASK }, { Wire.KINDS, Wire.KIND }, { Wire.WHYS, Wire.WHY }, { Wire.FILTERS, Wire.FILTER } }) do
    for i, name in ipairs(pair[1]) do
        pair[2][name] = i
    end
end

--@ Members are never named by their identifier: n is a number that is only good until the resource restarts.
--@ id is the player id while they are here, since the start of their shift, from the moment since which it counts right now, both 0 when
--@ there is none. last is when they were on duty before, week the seconds of this week without what runs since from
Wire.member = RavenRow.new({ "n", "name", "grade", "id", "since", "from", "last", "week", "phone" })

--@ A line of the pay. state is one of AgencyPay, nil while the run is not over
Wire.pay = RavenRow.new({ "n", "name", "cases", "share", "bonus", "seconds", "salary", "extra", "carried", "cut", "total", "pay", "state" })
Wire.extra = RavenRow.new({ "at", "amount", "reason", "by" })

Wire.log = RavenRow.new({ "id", "at", "kind", "by", "about", "a", "b", "reason" })

return Wire
