local HOLD_DEFAULT <const> = 5000
local HOLD_MAX <const> = 60000
local LOAD_STALE <const> = 60000

local held = {}
local loading = {}
local nextToken = 0

local function span(ms)
    return math.min(math.max(math.floor(tonumber(ms) or HOLD_DEFAULT), 100), HOLD_MAX)
end

local function active(identifier, now)
    local h = held[identifier]
    if h and h.ends > now then
        return h
    end
    held[identifier] = nil
    return nil
end

---Keeps a character that is not in game from loading while another resource edits its saved row.
---Renew it right before writing, and release it with the token when done. A forgotten hold runs out.
---@param identifier string
---@param ms? number
---@return integer|string token, or why not: "bad", "online", "loading" or "busy"
function Core.HoldCharacter(identifier, ms)
    if type(identifier) ~= "string" or identifier == "" then
        return "bad"
    end

    local now = GetGameTimer()

    if Core.playersByIdentifier[identifier] then
        return "online"
    end

    local started = loading[identifier]
    if started and now - started < LOAD_STALE then
        return "loading"
    end

    if active(identifier, now) then
        return "busy"
    end

    nextToken = nextToken + 1
    held[identifier] = { token = nextToken, ends = now + span(ms) }
    return nextToken
end

---@param identifier string
---@param token integer
---@param ms? number
---@return boolean ok false when the hold ran out or belongs to someone else
function Core.RenewCharacter(identifier, token, ms)
    local now = GetGameTimer()
    local h = active(identifier, now)
    if not h or h.token ~= token then
        return false
    end
    h.ends = now + span(ms)
    return true
end

---@param identifier string
---@param token integer
---@return boolean
function Core.ReleaseCharacter(identifier, token)
    local h = held[identifier]
    if not h or h.token ~= token then
        return false
    end
    held[identifier] = nil
    return true
end

---Waits for any hold on the character to end, then marks it as loading.
---@param identifier string
function Core.BeginCharacterLoad(identifier)
    while active(identifier, GetGameTimer()) do
        Wait(50)
    end

    held[identifier] = nil
    loading[identifier] = GetGameTimer()
end

---@param identifier string
function Core.EndCharacterLoad(identifier)
    loading[identifier] = nil
end

exports("holdCharacter", function(identifier, ms)
    return Core.HoldCharacter(identifier, ms)
end)

exports("renewCharacter", function(identifier, token, ms)
    return Core.RenewCharacter(identifier, token, ms)
end)

exports("releaseCharacter", function(identifier, token)
    return Core.ReleaseCharacter(identifier, token)
end)
