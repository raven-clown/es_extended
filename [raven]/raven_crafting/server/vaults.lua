CraftVaults = {}

--@ The vaults of Config.VaultSources, with every mistake in them caught: a vault script that fails never costs a player anything

local Vaults = CraftVaults
local FUNCTIONS <const> = { "ready", "list", "read", "remove", "give" }

local function source(vault)
    local entry = (Config.VaultSources or {})[vault.source]
    return type(entry) == "table" and entry or nil
end

local function call(vault, name, ...)
    local entry = source(vault)
    if not entry then
        return nil
    end
    local ok, answer = CraftAnswers.from(entry.resource or vault.source, entry[name], ...)
    if not ok then
        Console.error("vaults", "%s of %s failed: %s", name, vault.source, tostring(answer))
        return nil
    end
    return answer
end

--@ What is wrong with an entry of the config, or nil
function Vaults.problem(vault)
    local entry = source(vault)
    if not entry then
        return ("there is no vault source %s in config.vault.server.lua"):format(vault.source)
    end
    for i = 1, #FUNCTIONS do
        if type(entry[FUNCTIONS[i]]) ~= "function" then
            return ("the vault source %s has no function %s"):format(vault.source, FUNCTIONS[i])
        end
    end
    return nil
end

--@ The vaults behind one entry this player may take from right now: { { vault, id, label }, ... }
function Vaults.list(vault, playerId, player)
    local out = {}
    if vault.broken or not CraftRules.jobOk(vault.jobs, player.job, player.grade) or not call(vault, "ready") then
        return out
    end
    for _, found in ipairs(call(vault, "list", playerId, player, vault.spec) or {}) do
        if found.id ~= nil then
            out[#out + 1] = { vault = vault, playerId = playerId, id = found.id, label = found.label or found.name }
        end
    end
    return out
end

--@ Whether the player may still take from a vault they picked before
function Vaults.open(choice, playerId, player)
    for _, found in ipairs(Vaults.list(choice.vault, playerId, player)) do
        if found.id == choice.id then
            return true
        end
    end
    return false
end

--@ A vault script can count the player as one who uses the vault while the craft runs. One without hold has no such limit
---@return boolean held false when as many as can use it at once already do
function Vaults.hold(choice)
    local entry = source(choice.vault)
    if not entry or type(entry.hold) ~= "function" then
        return true
    end
    --@ Only a clear no stops the craft. A script that fails here is printed, and asked again when things are taken
    choice.held = call(choice.vault, "hold", choice.id, choice.playerId, choice.vault.spec) ~= false
    return choice.held
end

function Vaults.release(choice)
    if not choice.held then
        return
    end
    choice.held = nil
    local entry = source(choice.vault)
    if entry and type(entry.release) == "function" and call(choice.vault, "ready") then
        call(choice.vault, "release", choice.id, choice.playerId, choice.vault.spec)
    end
end

local BAG <const> = { item = "items", account = "accounts" }

---@return function|nil stored(kind, name) how much of it is in the vault
function Vaults.read(choice)
    local data = call(choice.vault, "read", choice.id, choice.vault.spec)
    if type(data) ~= "table" then
        return nil
    end
    return function(kind, name)
        local bag = data[BAG[kind]]
        return math.max(0, math.floor(tonumber(type(bag) == "table" and bag[name]) or 0))
    end
end

--@ Puts things back. What does not go back is printed with everything needed to give it to the player by hand
function Vaults.back(choice, things, who)
    choice.out = nil
    for i = 1, #things do
        local entry = things[i]
        if call(choice.vault, "give", choice.id, entry.kind, entry.name, entry.count, choice.playerId, choice.vault.spec, choice.logged) ~= true then
            Console.error("vaults", "%s x%d could not go back into the vault %s of %s, it was taken for %s", entry.name, entry.count,
                tostring(choice.id), choice.vault.source, who)
        end
    end
end

--@ Everything or nothing
function Vaults.take(choice, things, who)
    local taken = {}
    choice.out = taken
    for i = 1, #things do
        local entry = things[i]
        if call(choice.vault, "remove", choice.id, entry.kind, entry.name, entry.count, choice.playerId, choice.vault.spec, choice.logged) ~= true then
            Vaults.back(choice, taken, who)
            return false
        end
        taken[i] = entry
    end
    return true
end

--@ What was taken is used up
function Vaults.done(choice)
    choice.out = nil
end

--@ The resource stops while a vault still answers: what is out already goes back
function Vaults.undo(choice, who)
    if choice.out then
        Vaults.back(choice, choice.out, who)
    end
end
