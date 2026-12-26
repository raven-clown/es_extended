PoliceWire = {}

--@ What travels between server and client: numbers and names, no texts of ours

local Wire = PoliceWire

--@ The place in each list is what is sent and saved, only add new ones at the end

--@ What an officer does to somebody or to a vehicle
Wire.DO = { "card", "cuff", "uncuff", "escort", "enter", "exit", "search", "owner", "impound" }
--@ What an officer does with the cases
Wire.OPS = { "open", "close", "take", "leave", "finish" }
--@ What a page of the window asks for
Wire.PAGES = { "history" }
--@ How a case ended. The first four are chosen by an officer, the other ones happen: nobody took it, the time ran out, a script
Wire.ENDS = { "caught", "fined", "nobody", "false", "expired", "late", "script" }
Wire.CHOSEN = 4

Wire.DOES, Wire.OP, Wire.PAGE, Wire.END = {}, {}, {}, {}
for _, pair in ipairs({ { Wire.DO, Wire.DOES }, { Wire.OPS, Wire.OP }, { Wire.PAGES, Wire.PAGE }, { Wire.ENDS, Wire.END } }) do
    for i, name in ipairs(pair[1]) do
        pair[2][name] = i
    end
end

--@ An identity card. sex is "m" or "f", groups are flat: short name, full name, color, short name, ...
Wire.card = RavenRow.new({ "who", "name", "birth", "sex", "height", "job", "photo", "groups", "logo" })

--@ A new case, for the cards and the number in the menu. taken is the name of who goes there. title only when a script gave one
Wire.alert = RavenRow.new({ "id", "n", "kind", "title", "x", "y", "z", "taken" })

--@ The window. at and till are moments of the server clock, crew are player ids of officers, the first one owns the case. weapon is a hash
Wire.case = RavenRow.new({ "id", "n", "kind", "title", "x", "y", "at", "till", "count", "by", "phone", "weapon", "note", "crew" })
Wire.officer = RavenRow.new({ "id", "name", "case" })
--@ Officers are never named by their identifier: who is a number that is only good until a restart, one for each name in crew
Wire.old = RavenRow.new({ "id", "at", "kind", "title", "x", "y", "result", "crew", "who", "by", "taken", "count" })

return Wire
