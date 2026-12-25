MarketWire = {}

--@ What travels between server and client: numbers and names of things, no texts of ours

local Wire = MarketWire

--@ The place in the list is what is sent, only add new ones at the end
Wire.DO = { "buy", "gangbuy", "sign", "take", "reward", "gang" }
Wire.DOES = {}
for i, name in ipairs(Wire.DO) do
    Wire.DOES[name] = i
end

--@ A gang of the player. level is what its tier reaches in the shop, may that the player can use this popup
Wire.gangs = RavenRow.new({ "id", "name", "tag", "color", "shape", "logo", "tier", "level", "tickets", "may" })

--@ The number of the player among their gangs, for the rewards they won without one
Wire.ALONE = 0

--@ A thing of the welfare store
Wire.store = RavenRow.new({ "kind", "name", "count" })

--@ A reward. The thing is flat, at and till are seconds
Wire.rewards = RavenRow.new({ "id", "kind", "name", "count", "ammo", "label", "month", "board", "place", "why", "at", "till" })

--@ Somebody who signed
Wire.names = RavenRow.new({ "name", "at" })

return Wire
