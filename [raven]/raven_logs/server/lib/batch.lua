local Batch = {}
LogBatch = Batch

local REFUSED <const> = {
    "Data too long",
    "Incorrect %a+ value",
    "Out of range",
    "cannot be null",
    "Data truncated",
    "max_allowed_packet",
    "NET_PACKET_TOO_LARGE",
    "Illegal mix of collations",
}

---The database's own words. oxmysql puts the query and its values above them, which hold log text.
function Batch.message(err)
    return (tostring(err):match("[^\n]*$"))
end

---True when the database will refuse this row however often it is sent. Outages never match.
function Batch.refused(err)
    local text = Batch.message(err)
    for i = 1, #REFUSED do
        if text:find(REFUSED[i]) then
            return true
        end
    end
    return false
end

function Batch.new(max)
    return { max = max, size = max }
end

function Batch.ok(state)
    state.size = math.min(state.max, state.size * 2)
end

---Halves the next chunk. Returns true once a single refused row is left, which has to be set aside.
function Batch.failed(state, err, sent)
    if sent == 1 and Batch.refused(err) then
        return true
    end
    state.size = math.max(1, sent // 2)
    return false
end

function Batch.shelve(kind, row, err)
    local path = GetResourcePath(GetCurrentResourceName()) .. "/deadletter.jsonl"
    local ok, line = pcall(json.encode, { kind = kind, id = row.id, error = tostring(err), row = row })
    local file = ok and io and io.open and io.open(path, "a")
    if file then
        file:write(line, "\n")
        file:close()
    end
    print(("^1[raven_logs] SQL refuses %s #%s, it is %s: %s^7"):format(kind, tostring(row.id), file and "kept in deadletter.jsonl" or "dropped", tostring(err)))
end

return Batch
