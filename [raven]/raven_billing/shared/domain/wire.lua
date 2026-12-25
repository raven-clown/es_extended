BillWire = {}

--@ What travels between server and client: numbers and what a player wrote, no texts of ours

local Wire = BillWire

--@ The place in the list is what is sent, only add new ones at the end
Wire.DO = { "pay", "payAll", "accept", "decline", "issue", "dispute", "plan", "judge" }
Wire.READ = { "history", "near", "debtors" }
Wire.WINDOW = { "bills", "pad", "office" }
--@ What the window of staff asks for
Wire.STAFF = { "find", "look", "older", "write", "edit", "cancel", "clear" }
Wire.DOES, Wire.READS, Wire.WINDOWS, Wire.STAFFS = {}, {}, {}, {}
for from, to in pairs({ [Wire.DO] = Wire.DOES, [Wire.READ] = Wire.READS, [Wire.WINDOW] = Wire.WINDOWS, [Wire.STAFF] = Wire.STAFFS }) do
    for i, name in ipairs(from) do
        to[name] = i
    end
end

--@ agency is its number in the book, 0 without one. left are the seconds until the money is taken, or until an invoice is gone.
--@ lines are { number of the template, amount } or { text, amount }. how says who paid the last of it. argue are the seconds the player
--@ can still dispute it, fight what became of that and verdict what the judge wrote. plan: it is paid in instalments. by and why are only
--@ for staff: who changed or cancelled it last, and the reason
Wire.bills = RavenRow.new({ "id", "kind", "agency", "amount", "paid", "state", "left", "issuer", "x", "y", "created", "lines", "note", "closed", "how", "held",
    "argue", "fight", "verdict", "plan", "fee", "by", "why" })

--@ Bills somebody has to decide about. asked is when, mine that the reader wrote the bill or has to pay it, passed that staff decides now
Wire.disputes = RavenRow.new({ "id", "kind", "amount", "paid", "issuer", "name", "asked", "text", "lines", "note", "x", "y", "created", "mine", "passed" })

--@ Who owes something to an agency: days with an overdue bill, how many bills, the sum, since when, and whether they are here
Wire.debtors = RavenRow.new({ "uid", "name", "days", "count", "owed", "since", "here" })

--@ Who writes bills for an agency. agency is its number, only for staff
Wire.writers = RavenRow.new({ "name", "count", "sum", "cancelled", "lowered", "agency" })

--@ Somebody staff found: id is their player id when they are here, count and owed what they did not pay yet, bill the one that was
--@ asked for
Wire.found = RavenRow.new({ "identifier", "name", "id", "count", "owed", "bill" })

--@ A player close by: apart in decimeters, owes is how many bills they did not pay yet
Wire.people = RavenRow.new({ "id", "name", "apart", "owes" })

--@ An account of the bank to pay from. number is what is sent back
Wire.accounts = RavenRow.new({ "number", "name", "balance" })

return Wire
