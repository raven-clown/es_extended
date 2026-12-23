GameshopWaiting = {}

--@ Prizes that did not fit or did not arrive. They stay in the database until the player takes them

local Waiting = GameshopWaiting
local ready = false
--@ { list, changed, saving } of every player who opened something
local cache = {}
local loading = {}
--@ How many deliveries to a player still run, their list stays in memory until the last one is done
local held = {}

---@return table|nil list nil when the database can not be read, nobody should open something then
function Waiting.of(identifier)
    if cache[identifier] then
        cache[identifier].leaves = nil
        return cache[identifier].list
    end
    if not ready then
        return nil
    end
    if loading[identifier] then
        return Citizen.Await(loading[identifier]) or nil
    end
    local wait = promise.new()
    loading[identifier] = wait
    local ok, text = pcall(Config.DatabaseLoadWaiting, identifier)
    local list
    if ok then
        local read, value = pcall(json.decode, text or "[]")
        list = read and type(value) == "table" and value or nil
        if list then
            cache[identifier] = { list = list }
        end
    end
    if not list then
        Console.error("waiting", "what waits for %s could not be read: %s", identifier, tostring(text))
    end
    loading[identifier] = nil
    wait:resolve(list or false)
    return list
end

local function save(identifier, entry)
    if entry.saving then
        return false
    end
    entry.saving = true
    local done = true
    while entry.changed and done do
        entry.changed = false
        local ok, answer = pcall(Config.DatabaseSaveWaiting, identifier, #entry.list > 0 and json.encode(entry.list) or nil)
        done = ok and answer ~= nil
        if not done then
            entry.changed = true
            Console.error("waiting", "what waits for %s could not be saved, it is tried again: %s", identifier, tostring(answer))
        end
    end
    entry.saving = false
    return done
end

--@ The resource stops: the query is sent at once and nobody waits for it
local function rush(identifier, entry)
    Citizen.CreateThreadNow(function()
        entry.changed, entry.saving = true, false
        save(identifier, entry)
    end)
end

---@param last boolean|nil The resource stops
function Waiting.add(identifier, things, last)
    local entry = cache[identifier] or { list = {} }
    cache[identifier] = entry
    for i = 1, #things do
        entry.list[#entry.list + 1] = things[i]
    end
    entry.changed = true
    if last then
        rush(identifier, entry)
    else
        save(identifier, entry)
    end
end

--@ Takes everything out, and only hands it over once the database knows. So a crash never pays out twice
---@return table|nil things
function Waiting.take(identifier)
    local entry = cache[identifier]
    if not entry or #entry.list == 0 or entry.saving then
        return nil
    end
    local things = entry.list
    entry.list, entry.changed, entry.taking = {}, true, things
    local done = save(identifier, entry)
    entry.taking = nil
    if done then
        return things
    end
    for i = 1, #entry.list do
        things[#things + 1] = entry.list[i]
    end
    entry.list = things
    return nil
end

--@ Every save that did not come back is sent once more, with all that waits. What a player was just taking out did not reach them
function Waiting.stop()
    for identifier, entry in pairs(cache) do
        if entry.taking then
            for i = 1, #entry.taking do
                entry.list[#entry.list + 1] = entry.taking[i]
            end
            entry.taking = nil
        end
        if entry.changed or entry.saving then
            rush(identifier, entry)
        end
    end
end

--@ The player left. What is not saved yet stays until it is
function Waiting.forget(identifier)
    local entry = cache[identifier]
    if entry and held[identifier] then
        entry.leaves = true
    elseif entry and not entry.changed and not entry.saving then
        cache[identifier] = nil
    end
end

--@ A vehicle can take a while, and the player may be gone by then
function Waiting.hold(identifier)
    held[identifier] = (held[identifier] or 0) + 1
end

function Waiting.release(identifier)
    held[identifier] = held[identifier] > 1 and held[identifier] - 1 or nil
    local entry = cache[identifier]
    if entry and entry.leaves and not held[identifier] then
        entry.leaves = nil
        Waiting.forget(identifier)
    end
end

function Waiting.start()
    Config.DatabaseReady(function()
        local ok, err = pcall(Config.DatabaseCreateWaiting)
        if not ok then
            return Console.error("waiting", "the table could not be made, nothing can be opened: %s", tostring(err))
        end
        ready = true
    end)
    CreateThread(function()
        while true do
            Wait(math.max(1000, tonumber(Config.SaveInterval) or 15000))
            for identifier, entry in pairs(cache) do
                if entry.changed then
                    save(identifier, entry)
                end
            end
        end
    end)
end
