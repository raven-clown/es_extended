BankWire = {}

--@ What travels between server and client: numbers and what a player wrote, no texts of ours

local Wire = BankWire

--@ What a player can ask for. The place in the list is what is sent
Wire.DO = { "deposit", "withdraw", "transfer", "open", "close", "settings", "invite", "answer", "member", "remove", "leave", "owner", "grade", "keep", "unlock", "code", "judge", "payall", "schedule", "unschedule", "favorite", "print" }
Wire.READ = { "history", "number", "people", "player", "members", "log", "schedules", "staff" }
--@ Who a player hears from. The numbers are saved, 0 is what the config says
Wire.WHO = { "all", "known", "none" }
--@ What staff can ask for in their own window
Wire.ADMIN = { "find", "look", "history", "freeze" }
Wire.DOES, Wire.READS, Wire.ADMINS = {}, {}, {}
for i, name in ipairs(Wire.DO) do
    Wire.DOES[name] = i
end
for i, name in ipairs(Wire.READ) do
    Wire.READS[name] = i
end
for i, name in ipairs(Wire.ADMIN) do
    Wire.ADMINS[name] = i
end

--@ number, kind and color are numbers of the book, name is what the player called it. balance is nil without the right to see it.
--@ role is nil for the owner, everybody else gets rights, their limits and whose it is. frozen is the reason, closing says that
--@ closing it waits for the other one. lock is about the PIN: it has one, this ATM has to hear it first, or it needs one first.
--@ goal is what they save for. ask and envelope are on the main account: who may ask its owner for money and send them envelopes
Wire.accounts = RavenRow.new({ "number", "kind", "color", "balance", "name", "role", "rights", "once", "day", "till", "person", "frozen", "closing", "notice", "why", "lock", "goal", "ask", "envelope" }, {
    lock = { "has", "ask", "none" }, ask = Wire.WHO, envelope = Wire.WHO,
    role = { "partner", "member", "job", "gang" },
    closing = { "mine", "theirs", "ready" },
    why = { "off_duty" },
})

--@ Invitations of the player
Wire.invites = RavenRow.new({ "number", "kind", "name", "person", "rights", "till" })

--@ What waits for a second person. number is the account it leaves, me is true for whoever asked, people is how many are paid
Wire.approvals = RavenRow.new({ "id", "kind", "number", "amount", "who", "me", "other", "person", "people", "every", "note", "till" }, { kind = BankOffice.ASKS, every = BankOffice.EVERY })

--@ Transfers that repeat. who is nil when the player made it, mine is true when they can stop it, times is how many are left
Wire.schedules = RavenRow.new({ "id", "amount", "other", "person", "who", "mine", "every", "due", "times", "misses", "note" }, { every = BankOffice.EVERY })

--@ into and out are what they paid in and took out in the days of the graph. me is true for the one who reads
Wire.members = RavenRow.new({ "uid", "person", "role", "rights", "once", "day", "till", "into", "out", "fixed", "me" }, { role = { "owner", "partner", "member", "invited" } })
Wire.grades = RavenRow.new({ "grade", "name", "rights", "once", "day", "fixed" })

--@ What happened to an account besides money. who did it, person is who it was done to
Wire.log = RavenRow.new({ "id", "kind", "who", "person", "rights", "text" })

--@ who is nil when it was the player, other is the number of the other account and person who it belongs to
Wire.history = RavenRow.new({ "id", "kind", "amount", "after", "channel", "place", "x", "y", "who", "other", "person", "note" })

--@ name is what the player calls somebody they pinned
Wire.people = RavenRow.new({ "number", "person", "name" })

--@ A printed receipt. person and number are whose account printed it, to and other the other side. Half of every number is hidden already
Wire.slips = RavenRow.new({ "id", "kind", "amount", "fee", "person", "number", "to", "other", "place", "x", "y", "note" })

--@ An account for staff. owner is an identifier or a job, id is the server id of the owner while they are here, frozen is the reason and
--@ since when that was, opened is when the account was made
Wire.found = RavenRow.new({ "number", "kind", "color", "balance", "name", "person", "owner", "id", "frozen", "since", "opened", "coded", "closed" })

--@ Text of a player without signs that do harm or do not show, and not longer than most letters
---@return string|nil nil when nothing is left
function Wire.text(value, most)
    if type(value) ~= "string" or #value > most * 4 then
        return nil
    end
    if not utf8.len(value) then
        return nil
    end
    local out, count = {}, 0
    for _, code in utf8.codes(value) do
        local hidden = code < 32 or code >= 127 and code < 160 or code >= 0x200B and code <= 0x200F or code >= 0x2028 and code <= 0x202E
            or code >= 0x2060 and code <= 0x206F or code == 0xFEFF
        if not hidden then
            count = count + 1
            if count > most then
                break
            end
            out[count] = utf8.char(code)
        end
    end
    local text = table.concat(out):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    return text ~= "" and text or nil
end

--@ "Sara Berg" as "Sara B."
function Wire.short(name)
    if type(name) ~= "string" then
        return nil
    end
    local first, rest = name:match("^(%S+)%s+(%S.*)$")
    if not first or not utf8.len(rest) then
        return name
    end
    --@ A Thai vowel in front of its consonant says nothing alone
    local code = utf8.codepoint(rest, 1)
    local letters = code >= 0x0E40 and code <= 0x0E44 and utf8.len(rest) > 1 and 2 or 1
    return ("%s %s."):format(first, rest:sub(1, utf8.offset(rest, letters + 1) - 1))
end

return Wire
