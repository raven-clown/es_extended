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
Wire.ENDS = { "medic", "group", "expired", "giveup", "respawn", "leave", "admin", "item", "script", "heal", "saline", "desk", "accepted" }

--@ Somebody went down, or their screen changed: left and since are seconds, giveup is seconds until it is possible or false, members how
--@ many of the gang are here, medics how many are on duty or false, call and ring the seconds until they can be asked again
Wire.down = RavenRow.new({ "left", "since", "giveup", "medics", "members", "call", "ring", "called", "killer", "weapon", "health", "expires" })

--@ What a call on the map belongs to
Wire.CALLS = { "medic", "gang", "team" }

Wire.ASK, Wire.DOES, Wire.END, Wire.CALL = {}, {}, {}, {}
for _, pair in ipairs({ { Wire.ASKS, Wire.ASK }, { Wire.DO, Wire.DOES }, { Wire.ENDS, Wire.END }, { Wire.CALLS, Wire.CALL } }) do
    for i, name in ipairs(pair[1]) do
        pair[2][name] = i
    end
end

--@ An identity card. sex is "m" or "f"
Wire.card = RavenRow.new({ "name", "job", "grade", "birth", "sex", "height" })

return Wire
