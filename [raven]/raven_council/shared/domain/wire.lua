CouncilWire = {}

--@ What travels between server and client: numbers and names, no texts of ours. The place in each list is what is sent and saved, only add
--@ new ones at the end

local Wire = CouncilWire

--@ What the menu asks for, each one gets an answer:
--@   active    how many are working right now
--@   list      who has community service
--@   near      { ids } which of these stand close, with their names
--@   who       { id } the name of one player
--@   give      { id, count, reason, place } place is its number, 0 for any
--@   change    { service, count } below 0 takes tasks off
--@   cancel    { service }
--@   history   { before } the page before that line, 0 for the newest
Wire.ASKS = { "active", "list", "near", "who", "give", "change", "cancel", "history" }

--@ A line of the history. count is what was given, added or taken off, what was left when it was cancelled, and all tasks when it was done
Wire.KINDS = { "given", "added", "removed", "cancelled", "done" }

--@ The client sends the ids of so many players who stand close, the nearest first
Wire.AROUND = 16

Wire.ASK, Wire.KIND = {}, {}
for _, pair in ipairs({ { Wire.ASKS, Wire.ASK }, { Wire.KINDS, Wire.KIND } }) do
    for i, name in ipairs(pair[1]) do
        pair[2][name] = i
    end
end

--@ id is the number of the service, player the server id and nil while they are away
Wire.service = RavenRow.new({ "id", "name", "player", "left", "total", "reason", "by", "place" })

--@ at is already moved to the time zone of the server
Wire.log = RavenRow.new({ "id", "at", "kind", "about", "by", "count", "reason" })

return Wire
