local Logic = AllJobLogic

local Wire = {}
AllJobWire = Wire

--@ How answers of the server travel: numbers that both sides look up in the same config. Only add at the end of a list

Wire.trunk = RavenRow.new({ "state", "why", "plate", "used", "capacity", "mode", "where", "final" }, {
    state = { "off", "none", "wrong", "linked" },
    mode = { "count", "weight" },
    where = { "nearby", "garage" },
    --@ The name of a rule of your own travels as text
    why = {
        "none", "pick", "park_or_pick", "out", "car", "bike", "boat", "air", "types", "models", "block", "garages",
        "from_garage", "vip", "level", "no_rental", "plate", "item",
    },
})

Wire.car = RavenRow.new({ "plate", "name", "model", "garage", "used", "capacity", "mode" }, {
    mode = { "count", "weight" },
})

---@param packed table What Wire.trunk.pack made
---@return table status
function Wire.readTrunk(packed)
    local status = Wire.trunk.unpack(packed or {})
    if status.state == "linked" then
        local capacity = status.capacity or 0
        status.full = capacity <= 0 or (status.used or 0) >= capacity
    end
    return status
end

--@ An item of job.needs as its place in the list
function Wire.needRef(job, name)
    local needs = Logic.needList(job.needs)
    for i = 1, #needs do
        if needs[i].item == name then
            return i
        end
    end
    return name
end

function Wire.needOf(job, ref)
    local need = type(ref) == "number" and Logic.needList(job.needs)[ref]
    return need and need.item or ref
end

local VIP <const>, ITEM <const>, LEVEL <const> = 1, 2, 3

--@ The reasons of Logic.gate. A needed item is its place in job.needs, a track its place in the catalog
function Wire.packReasons(catalog, job, reasons)
    local out = {}
    for i = 1, #reasons do
        local r = reasons[i]
        if r.kind == "item" then
            out[#out + 1] = { ITEM, Wire.needRef(job, r.item) }
        elseif r.kind == "level" then
            local track = catalog.tracks[r.job]
            out[#out + 1] = { LEVEL, track and track.slot or r.job, r.have }
        else
            out[#out + 1] = { VIP }
        end
    end
    return out
end

---@param label fun(item: string): string
function Wire.readReasons(catalog, job, packed, label)
    local out = {}
    for i = 1, #(packed or {}) do
        local kind, ref, have = table.unpack(packed[i], 1, 3)
        if kind == ITEM then
            local name = Wire.needOf(job, ref)
            out[i] = { kind = "item", item = name, label = label(name) }
        elseif kind == LEVEL then
            local id = catalog.order[ref] or ref
            local need = type(job.requires) == "table" and job.requires[id]
            out[i] = { kind = "level", job = id, label = catalog.trackLabel(id), level = math.floor(tonumber(need) or 1), have = have }
        else
            out[i] = { kind = "vip" }
        end
    end
    return out
end

--@ An item of a job: 0 is the main item, then the places in job.bonus. Anything else travels by name
function Wire.itemRef(job, name)
    if name == job.item then
        return 0
    end
    for i = 1, #(job.bonus or {}) do
        if job.bonus[i].item == name then
            return i
        end
    end
    return name
end

function Wire.itemOf(job, ref)
    if ref == 0 then
        return job.item
    end
    local bonus = type(ref) == "number" and job.bonus and job.bonus[ref]
    return bonus and bonus.item or ref
end

---@param given table<string, { trunk: number, player: number, lost: number }>
function Wire.packGiven(job, given)
    local out = {}
    for name, g in pairs(given) do
        out[#out + 1] = { Wire.itemRef(job, name), g.trunk, g.player, g.lost }
    end
    return out
end

--@ The main item first, the rest by name
function Wire.readGiven(job, packed, label)
    local out = {}
    for i = 1, #(packed or {}) do
        local ref, trunk, player, lost = table.unpack(packed[i], 1, 4)
        local name = Wire.itemOf(job, ref)
        out[i] = { item = name, label = label(name), trunk = trunk, player = player, lost = lost }
    end
    table.sort(out, function(a, b)
        if (a.item == job.item) ~= (b.item == job.item) then
            return a.item == job.item
        end
        return a.item < b.item
    end)
    return out
end

return Wire
