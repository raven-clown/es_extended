PoliceWire = {}

--@ What travels between server and client: numbers and names, no texts of ours

local Wire = PoliceWire

--@ The place in each list is what is sent and saved, only add new ones at the end

--@ What an officer does to somebody or to a vehicle
Wire.DO = { "card", "cuff", "uncuff", "escort", "enter", "exit", "search", "owner", "impound", "chase" }
--@ What is asked about a curfew: a new one, the end of one, and somebody who walked into one
Wire.CURFEW = { "start", "stop", "inside" }
--@ What an officer does with the cases
Wire.OPS = { "open", "close", "take", "leave", "finish" }
--@ What a page of the window asks for
Wire.PAGES = { "history", "suspects", "charge", "prisoners", "shorten", "free", "people", "person", "warrant", "lift" }
--@ How a case ended. The first four are chosen by an officer, the other ones happen: nobody took it, the time ran out, a script
Wire.ENDS = { "caught", "fined", "nobody", "false", "expired", "late", "script" }
Wire.CHOSEN = 4
--@ Somebody has to be arrested, or officers only look out for them
Wire.WANTED = { "warrant", "watch" }
--@ A line in the records: somebody was charged, got less time, or was let out early
Wire.RECORDS = { "charge", "shorter", "free" }
--@ What the window shows somebody, sent in this order when it opens
Wire.FLAGS = { "board", "take", "history", "charge", "change", "case", "jail", "prisoners", "release", "records", "wanted" }

Wire.DOES, Wire.OP, Wire.PAGE, Wire.END, Wire.WANT, Wire.RECORD, Wire.CURFEWS = {}, {}, {}, {}, {}, {}, {}
for _, pair in ipairs({
    { Wire.CURFEW, Wire.CURFEWS },
    { Wire.DO, Wire.DOES }, { Wire.OPS, Wire.OP }, { Wire.PAGES, Wire.PAGE }, { Wire.ENDS, Wire.END }, { Wire.WANTED, Wire.WANT }, { Wire.RECORDS, Wire.RECORD },
}) do
    for i, name in ipairs(pair[1]) do
        pair[2][name] = i
    end
end

--@ An identity card. sex is "m" or "f", groups are flat: short name, full name, color, short name, ...
--@ wanted is a number of WANTED
Wire.card = RavenRow.new({ "who", "name", "birth", "sex", "height", "job", "photo", "groups", "logo", "wanted" })

--@ A new case, for the cards and the number in the menu. taken is the name of who goes there. title only when a script gave one
Wire.alert = RavenRow.new({ "id", "n", "kind", "title", "x", "y", "z", "taken" })

--@ The window. at and till are moments of the server clock, crew are player ids of officers, the first one owns the case. weapon is a hash.
--@ call is there when the phone can call back who asked for help
Wire.case = RavenRow.new({ "id", "n", "kind", "title", "x", "y", "at", "till", "count", "by", "phone", "weapon", "note", "crew", "call" })
Wire.officer = RavenRow.new({ "id", "name", "case" })
--@ Officers are never named by their identifier: who is a number that is only good until a restart, one for each name in crew
Wire.old = RavenRow.new({ "id", "at", "kind", "title", "x", "y", "result", "crew", "who", "by", "taken", "count" })

--@ Somebody close to the officer. id is their player id, times how often they were charged, owed what they did not pay yet
Wire.suspect = RavenRow.new({ "id", "name", "cuffed", "wanted", "times", "owed" })
--@ Charges travel as their place in Config.Charges, one that is not there any more as its code. Times are seconds, place is a number of
--@ settings.places or the name of one that is gone. id is only there while they are in the game
Wire.prisoner = RavenRow.new({ "who", "id", "name", "place", "charges", "left", "total", "since", "by", "note" })
--@ Somebody in the records. kind is a number of WANTED, till a moment or nil without an end
Wire.found = RavenRow.new({ "who", "id", "name", "kind", "reason", "till" })
--@ kind is a number of RECORDS. bill is there when the fine went out as one
Wire.record = RavenRow.new({ "id", "kind", "at", "charges", "fine", "minutes", "place", "owed", "paid", "bill", "by", "note" })
Wire.wanted = RavenRow.new({ "kind", "reason", "at", "by", "till" })
--@ The own time in jail
Wire.jail = RavenRow.new({ "place", "left", "total", "charges" })
--@ A curfew. Without a name it is called like its street, which only the client knows. left is seconds
Wire.curfew = RavenRow.new({ "id", "x", "y", "z", "radius", "name", "left" })

return Wire
