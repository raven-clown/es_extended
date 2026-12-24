--@ The window of staff on this side. The server sends numbers, the words and labels are put on here

local Window, Wire, Number, Rights = BankWindow, BankWire, BankNumber, BankRights
local EVENT <const> = "raven_banking:adminAsk"
local ASK <const> = Wire.ADMINS

local function accountOf(packed)
    local row = Wire.found.unpack(packed)
    local kind, job = Window.book.kinds[row.kind], Rights.jobOf(row.owner)
    local entry = job and kind.jobs and kind.jobs[job]
    row.text = Number.show(row.number, Config.NumberFormat)
    row.label = kind.label
    row.person = job and (entry and entry.label or job) or row.person
    row.job, row.gang, row.equal = job, kind.gangs ~= nil or nil, kind.share ~= nil and kind.share.equal or nil
    return row
end

function Window.admin()
    local features = Window.book.features
    if features.admin then
        Window.staff({ holds = features.freeze ~= false, freeze = features.freeze ~= false and features.admin.freeze, slip = false, pin = features.pin ~= false })
    end
end

Window.on("adminFind", function(data, cb)
    Window.ask(EVENT, cb, function(rows, more)
        local out = {}
        for i, row in ipairs(rows) do
            out[i] = accountOf(row)
        end
        return { ok = true, rows = out, more = more == true }
    end, ASK.find, Window.text(data.text))
end, true)

Window.on("adminLook", function(data, cb)
    Window.ask(EVENT, cb, function(account, people, grades, log, rows, more, days, count, today)
        people, grades = Wire.members.unpackAll(people), Wire.grades.unpackAll(grades)
        return {
            ok = true, account = accountOf(account), people = people, grades = grades, log = Window.logOf(log), rows = Window.rowsOf(rows), more = more == true,
            days = days, count = count, today = today,
        }
    end, ASK.look, Window.whole(data.number))
end, true)

Window.on("adminHistory", function(data, cb)
    Window.ask(EVENT, cb, function(rows, more)
        return { ok = true, rows = Window.rowsOf(rows), more = more == true }
    end, ASK.history, Window.whole(data.number), Window.whole(data.before))
end, true)

--@ Without a reason the money can go again
Window.on("adminFreeze", function(data, cb)
    Window.ask(EVENT, cb, function(account, log)
        return { ok = true, account = account and accountOf(account) or nil, log = log and Window.logOf(log) or nil }
    end, ASK.freeze, Window.whole(data.number), Window.text(data.reason))
end, true)
