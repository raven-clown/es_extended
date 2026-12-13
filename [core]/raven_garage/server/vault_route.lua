local Route = {}
VaultRoute = Route

local function sortedKeys(t)
    local keys = {}
    for k in pairs(t or {}) do
        keys[#keys + 1] = k
    end
    table.sort(keys)
    return keys
end

local function addSome(kind, name, amount, tryAdd)
    local left, step = amount, amount
    while left > 0 and step > 0 do
        step = math.min(step, left)
        if tryAdd(kind, name, step) then
            left = left - step
        else
            step = step // 2
        end
    end
    return left
end

function Route.route(contents, tryAdd)
    local left = { items = {}, accounts = {}, weapons = {} }
    contents = contents or {}
    for _, name in ipairs(sortedKeys(contents.items)) do
        local rest = addSome("items", name, math.floor(tonumber(contents.items[name]) or 0), tryAdd)
        if rest > 0 then
            left.items[name] = rest
        end
    end
    for _, name in ipairs(sortedKeys(contents.accounts)) do
        local amount = math.floor(tonumber(contents.accounts[name]) or 0)
        if amount > 0 and not tryAdd("accounts", name, amount) then
            left.accounts[name] = amount
        end
    end
    for _, name in ipairs(sortedKeys(contents.weapons)) do
        for _, w in ipairs(contents.weapons[name]) do
            if not tryAdd("weapon", name, 1, w) then
                left.weapons[name] = left.weapons[name] or {}
                table.insert(left.weapons[name], w)
            end
        end
    end
    return left
end

function Route.count(contents)
    if type(contents) ~= "table" then
        return 0
    end
    local n = 0
    for _, c in pairs(contents.items or {}) do
        n = n + (tonumber(c) or 0)
    end
    for _ in pairs(contents.accounts or {}) do
        n = n + 1
    end
    for _, list in pairs(contents.weapons or {}) do
        n = n + #list
    end
    return n
end

return Route
