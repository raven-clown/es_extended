HubWire = {}

--@ What the server answers, as a list without names. Labels and pictures are in the config of both

local Wire = HubWire

--@ The place in the list is what is sent, only add new ones at the end
local STATES <const> = { "open", "ready", "waits", "taken", "locked" }
local STATE <const> = {}
for i, name in ipairs(STATES) do
    STATE[name] = i
end

local function rewards(own)
    if not own then
        return false
    end
    local list = {}
    for i, entry in ipairs(own.list) do
        list[i] = { entry.minutes, STATE[entry.state] or 1, entry.kind or false, entry.name or false, entry.count or 1 }
    end
    return { own.seconds, own.still == true, list }
end

---@param page table { players, most, clock, duty = { number or false, ... }, session, number, rewards, battles = { { left, mode, note }, ... } }
---@return table
function Wire.pack(page)
    local battles = {}
    for i, battle in ipairs(page.battles or {}) do
        battles[i] = { battle.left, battle.mode, battle.note or false }
    end
    return { page.players or false, page.most or false, page.clock, page.duty, page.session or false, page.number or false, rewards(page.rewards), battles }
end

---@param raw any
---@return table|nil page
function Wire.unpack(raw)
    if type(raw) ~= "table" or #raw < 8 then
        return nil
    end
    local out = { players = raw[1] or nil, most = raw[2] or nil, clock = raw[3], duty = raw[4], session = raw[5] or nil, number = raw[6] or nil, battles = {} }
    if raw[7] then
        local list = {}
        for i, entry in ipairs(raw[7][3]) do
            list[i] = { minutes = entry[1], state = STATES[entry[2]], kind = entry[3] or nil, name = entry[4] or nil, count = entry[5] }
        end
        out.rewards = { seconds = raw[7][1], still = raw[7][2], list = list }
    end
    for i, battle in ipairs(raw[8]) do
        out.battles[i] = { left = battle[1], mode = battle[2], note = battle[3] or nil }
    end
    return out
end

return Wire
