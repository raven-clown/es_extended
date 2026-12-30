MedicWire = {}

--@ What travels between server and client: numbers and names, no texts of ours

local Wire = MedicWire

--@ The place in each list is what is sent and saved, only add new ones at the end

--@ What somebody who is down asks for. An action of a mode is its number plus PLUS
Wire.ASKS = { "call", "gang", "giveup" }
Wire.PLUS = 100

--@ What a medic asks for
Wire.DO = { "revive", "group", "heal", "saline", "card", "carry", "drop", "gather" }

--@ How a case ended
Wire.ENDS = { "medic", "group", "expired", "giveup", "respawn", "leave", "admin", "item", "script", "heal", "saline", "desk", "accepted", "helped", "nobody" }

--@ Somebody went down, or their screen changed: left and since are seconds, giveup is seconds until it is possible or false, members how
--@ many of the gang are here, medics how many are on duty or false, call and ring the seconds until they can be asked again
Wire.down = RavenRow.new({ "left", "since", "giveup", "medics", "members", "call", "ring", "called", "killer", "weapon", "health", "expires" })

--@ What a call on the map belongs to
Wire.CALLS = { "medic", "gang", "team" }

--@ What a medic does in the window and with the keys next to it
Wire.OPS = { "open", "close", "enter", "leave", "take", "pass", "release", "more", "send", "auto", "zone" }
--@ What a page of the window asks for
Wire.PAGES = { "history", "stats", "blacklist", "mark", "unmark" }
--@ What a medic does right now
Wire.STATES = { "queue", "asked", "busy", "out" }
--@ What somebody who called is told: their place in the line, who is coming, or that another medic is looked for
Wire.LINES = { "place", "coming", "again" }

Wire.ASK, Wire.DOES, Wire.END, Wire.CALL, Wire.OP, Wire.PAGE, Wire.STATE, Wire.LINE = {}, {}, {}, {}, {}, {}, {}, {}
for _, pair in ipairs({
    { Wire.ASKS, Wire.ASK }, { Wire.DO, Wire.DOES }, { Wire.ENDS, Wire.END }, { Wire.CALLS, Wire.CALL }, { Wire.OPS, Wire.OP }, { Wire.PAGES, Wire.PAGE }, { Wire.STATES, Wire.STATE },
    { Wire.LINES, Wire.LINE },
}) do
    for i, name in ipairs(pair[1]) do
        pair[2][name] = i
    end
end

--@ An identity card. sex is "m" or "f"
Wire.card = RavenRow.new({ "name", "job", "grade", "birth", "sex", "height" })

--@ The window. till, called and since are moments of the server clock, medics and asked are ids of players on duty, zone is the place in
--@ Config.Zones. Players are never named by their identifier: who in the old cases is a number that is only good until a restart. call is
--@ the number of the case when the phone can call back who asked for help
Wire.case = RavenRow.new({ "n", "name", "x", "y", "zone", "till", "called", "calls", "count", "want", "medics", "asked", "number", "marked", "note", "service", "call" })
Wire.medic = RavenRow.new({ "id", "name", "state", "since", "case", "place", "zone", "till" })
Wire.old = RavenRow.new({ "id", "at", "name", "medic", "helpers", "zone", "how", "arrive", "finish", "fee", "paid", "open", "who" })
Wire.sum = RavenRow.new({ "who", "name", "cases", "arrive", "finish", "skips", "duty", "fees" })
Wire.mark = RavenRow.new({ "who", "name", "reason", "by", "at" })
--@ The card of a medic who is asked or on the way
Wire.job = RavenRow.new({ "n", "name", "x", "y", "z", "left", "count", "want", "medics", "seconds", "helper", "marked", "note", "service" })

return Wire
