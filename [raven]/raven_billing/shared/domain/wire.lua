BillWire = {}

--@ What travels between server and client: numbers and what a player wrote, no texts of ours

local Wire = BillWire

--@ The place in the list is what is sent, only add new ones at the end
Wire.DO = { "pay", "payAll", "accept", "decline", "issue" }
Wire.READ = { "history", "near" }
Wire.WINDOW = { "bills", "pad" }
Wire.DOES, Wire.READS, Wire.WINDOWS = {}, {}, {}
for from, to in pairs({ [Wire.DO] = Wire.DOES, [Wire.READ] = Wire.READS, [Wire.WINDOW] = Wire.WINDOWS }) do
    for i, name in ipairs(from) do
        to[name] = i
    end
end

--@ agency is its number in the book, 0 without one. left are the seconds until the money is taken, or until an invoice is gone.
--@ lines are { number of the template, amount } or { text, amount }. how says who paid the last of it
Wire.bills = RavenRow.new({ "id", "kind", "agency", "amount", "paid", "state", "left", "issuer", "x", "y", "created", "lines", "note", "closed", "how", "held" })

--@ A player close by: apart in decimeters, owes is how many bills they did not pay yet
Wire.people = RavenRow.new({ "id", "name", "apart", "owes" })

--@ An account of the bank to pay from. number is what is sent back
Wire.accounts = RavenRow.new({ "number", "name", "balance" })

return Wire
