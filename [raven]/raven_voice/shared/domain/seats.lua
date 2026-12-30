VoiceSeats = {}

--@ Who was where when the resource stopped, so a restart takes nobody off the radio, out of a call or lets a muted player talk

---@param radio table { [id] = channel }
---@param calls table { [id] = channel }
---@param muted table { [id] = the second it ends }
---@return table
function VoiceSeats.pack(radio, calls, muted)
    local ids, rows = {}, {}
    for _, group in ipairs({ radio, calls, muted }) do
        for id in pairs(group) do
            ids[id] = true
        end
    end
    for id in pairs(ids) do
        rows[#rows + 1] = { id, radio[id] or 0, calls[id] or 0, muted[id] or 0 }
    end
    return rows
end

---@param rows any what pack gave, read back from text
---@param here fun(id: integer): boolean
---@param now integer in seconds
---@param channel fun(value: any): number?
---@return table { { id, radio, call, seconds }, ... }
function VoiceSeats.unpack(rows, here, now, channel)
    local out = {}
    for _, row in ipairs(type(rows) == "table" and rows or {}) do
        local id = type(row) == "table" and math.tointeger(tonumber(row[1]))
        if id and here(id) then
            local ends = tonumber(row[4]) or 0
            out[#out + 1] = {
                id = id,
                radio = channel(row[2]) or 0,
                call = channel(row[3]) or 0,
                --@ One that ended meanwhile still has to be ended here
                seconds = ends > 0 and math.max(1, math.floor(ends - now)) or 0,
            }
        end
    end
    return out
end

return VoiceSeats
