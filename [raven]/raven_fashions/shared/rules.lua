local Rules = {}
FashionRules = Rules

local function int(v)
    v = tonumber(v)
    return v and math.tointeger(v) or nil
end

local function vec(v)
    local t = type(v)
    if t ~= "table" and t ~= "vector3" and t ~= "userdata" then
        return { 0.0, 0.0, 0.0 }
    end
    return { (tonumber(v.x) or 0) + 0.0, (tonumber(v.y) or 0) + 0.0, (tonumber(v.z) or 0) + 0.0 }
end

local function prop(raw)
    if type(raw) ~= "table" then
        return nil
    end
    local model = raw.Model or raw.model
    if type(model) ~= "string" and math.type(model) ~= "integer" then
        return nil
    end
    if model == "" then
        return nil
    end
    local soft, fix = raw.SoftPin, raw.FixRot
    if soft == nil then soft = raw.softPin end
    if fix == nil then fix = raw.fixRot end
    return {
        model = model,
        bone = int(raw.Bone or raw.bone) or 0,
        pos = vec(raw.Pos or raw.pos),
        rot = vec(raw.Rot or raw.rot),
        soft = soft ~= false,
        fix = fix ~= false,
        order = int(raw.RotOrder or raw.rotOrder) or 0,
    }
end

local function jobs(raw)
    if type(raw) ~= "table" then
        return nil
    end
    local out, any = {}, false
    for key, rule in pairs(raw) do
        if math.type(key) == "integer" and type(rule) == "string" then
            out[rule] = { min = 0 }
            any = true
        elseif type(key) == "string" then
            if rule == true then
                out[key] = { min = 0 }
                any = true
            elseif type(rule) == "number" then
                out[key] = { min = rule }
                any = true
            elseif type(rule) == "table" then
                local set = {}
                for _, grade in ipairs(rule) do
                    if int(grade) then
                        set[int(grade)] = true
                    end
                end
                out[key] = { set = set }
                any = true
            end
        end
    end
    return any and out or nil
end

function Rules.catalog(items)
    local names, defs, skipped = {}, {}, {}
    for name, raw in pairs(type(items) == "table" and items or {}) do
        if type(name) == "string" and type(raw) == "table" then
            local list = raw[1] ~= nil and raw or { raw }
            local props = {}
            for i = 1, #list do
                local p = prop(list[i])
                if p then
                    props[#props + 1] = p
                end
            end
            if #props > 0 then
                local slot = raw.Slot or raw.slot
                defs[name] = {
                    name = name,
                    props = props,
                    slot = type(slot) == "string" and slot ~= "" and slot or name,
                    jobs = jobs(raw.Jobs or raw.jobs),
                    label = type(raw.Label) == "string" and raw.Label or nil,
                }
                names[#names + 1] = name
            else
                skipped[#skipped + 1] = name
            end
        end
    end
    table.sort(names)
    table.sort(skipped)
    local index = {}
    for i = 1, #names do
        index[names[i]] = i
        defs[names[i]].index = i
    end
    return { names = names, index = index, defs = defs, skipped = skipped }
end

function Rules.allowed(def, job, grade)
    if not def then
        return false
    end
    if not def.jobs then
        return true
    end
    local rule = type(job) == "string" and def.jobs[job]
    if not rule then
        return false
    end
    grade = int(grade) or 0
    if rule.set then
        return rule.set[grade] == true
    end
    return grade >= rule.min
end

local function find(worn, name)
    for i = 1, #worn do
        if worn[i] == name then
            return i
        end
    end
end

function Rules.wearing(worn, name)
    return find(worn, name) ~= nil
end

function Rules.without(worn, name)
    local out = {}
    for i = 1, #worn do
        if worn[i] ~= name then
            out[#out + 1] = worn[i]
        end
    end
    return out
end

function Rules.wear(catalog, worn, name, ctx)
    local def = catalog.defs[name]
    if not def then
        return { ok = false, reason = "unknown" }
    end
    if find(worn, name) then
        return { ok = true, action = "off", worn = Rules.without(worn, name), removed = { name } }
    end
    if not ctx.has then
        return { ok = false, reason = "missing" }
    end
    if not Rules.allowed(def, ctx.job, ctx.grade) then
        return { ok = false, reason = "job" }
    end
    local out, removed = {}, {}
    for i = 1, #worn do
        local other = catalog.defs[worn[i]]
        if other and other.slot == def.slot then
            removed[#removed + 1] = worn[i]
        else
            out[#out + 1] = worn[i]
        end
    end
    if #out >= ctx.cap then
        return { ok = false, reason = "cap" }
    end
    out[#out + 1] = name
    return { ok = true, action = #removed > 0 and "swap" or "on", worn = out, removed = removed }
end

function Rules.prune(catalog, worn, ctx)
    local kept, removed, slots, seen = {}, {}, {}, {}
    for i = 1, #worn do
        local name = worn[i]
        local def = type(name) == "string" and catalog.defs[name]
        local ok = def
            and not seen[name]
            and not slots[def.slot]
            and #kept < ctx.cap
            and ctx.has(name)
            and Rules.allowed(def, ctx.job, ctx.grade)
        if ok then
            kept[#kept + 1] = name
            slots[def.slot] = true
            seen[name] = true
        elseif type(name) == "string" and not seen[name] then
            removed[#removed + 1] = name
            seen[name] = true
        end
    end
    return kept, removed
end

function Rules.encode(catalog, worn)
    local out = {}
    for i = 1, #worn do
        local index = catalog.index[worn[i]]
        if index then
            out[#out + 1] = index
        end
    end
    table.sort(out)
    return out
end

function Rules.signature(value)
    if type(value) ~= "table" then
        return nil
    end
    local n, parts = 0, {}
    for _ in pairs(value) do
        n = n + 1
    end
    if n ~= #value then
        return nil
    end
    for i = 1, n do
        local v = value[i]
        if math.type(v) ~= "integer" then
            return nil
        end
        parts[i] = v
    end
    return table.concat(parts, ",")
end

function Rules.sanitize(catalog, value, cap)
    local out, seen = {}, {}
    if type(value) ~= "table" then
        return out
    end
    for i = 1, math.min(#value, cap) do
        local v = math.type(value[i]) == "integer" and value[i] or nil
        if v and catalog.names[v] and not seen[v] then
            seen[v] = true
            out[#out + 1] = v
        end
    end
    return out
end

function Rules.fromMeta(meta)
    if type(meta) ~= "table" then
        return {}, false
    end
    local list = type(meta.worn) == "table" and meta.worn or meta
    local out = {}
    for i = 1, #list do
        if type(list[i]) == "string" then
            out[#out + 1] = list[i]
        end
    end
    return out, meta.hidden == true
end

function Rules.toMeta(worn, hidden)
    local list = {}
    for i = 1, #worn do
        list[i] = worn[i]
    end
    return { worn = list, hidden = hidden == true }
end

function Rules.diff(props, want)
    local wanted, add, remove = {}, {}, {}
    for i = 1, #want do
        wanted[want[i]] = true
        if not props[want[i]] then
            add[#add + 1] = want[i]
        end
    end
    for index in pairs(props) do
        if not wanted[index] then
            remove[#remove + 1] = index
        end
    end
    table.sort(remove)
    return add, remove
end

function Rules.models(catalog, indexes)
    local out, seen = {}, {}
    for i = 1, #indexes do
        local name = catalog.names[indexes[i]]
        local def = name and catalog.defs[name]
        if def then
            for j = 1, #def.props do
                local model = def.props[j].model
                if not seen[model] then
                    seen[model] = true
                    out[#out + 1] = model
                end
            end
        end
    end
    return out
end

return Rules
