HubDesk = {}

--@ The numbers of the front page. Most of them are the same for everybody and kept for a few seconds, so a full server that opens the
--@ window at once asks the other scripts one time

local Desk, Wire = HubDesk, HubWire
local book <const> = HubBook.new(Config, function(what, text)
    Console.warning("config", "%s: %s", what, text)
end)
local features <const> = book.features
Desk.book = book

local refresh <const> = type(Config.Refresh) == "table" and Config.Refresh or {}
local KEEP_MS <const> = math.max(1, math.min(60, tonumber(refresh.keep) or 5)) * 1000

local kept, till, hud = nil, 0, nil
local broken = {}

--@ A script that fails counts as if it was not there, and says so once until a script starts or stops
local function ask(name, about)
    local ok, value = pcall(Config[name], about)
    if ok then
        return value
    end
    local key = type(about) == "table" and name .. about.name or name
    if not broken[key] then
        broken[key] = true
        Console.error("services", "Config.%s failed, the page goes on without it: %s", name, tostring(value))
    end
    return nil
end

--@ What raven_hud hides stays hidden here
local function hidden(name)
    if not features.duty.hud then
        return false
    end
    hud = hud or ask("ServiceHud") or {}
    return hud[name] == false
end

local function duty()
    local out = {}
    for i, service in ipairs(book.services) do
        out[i] = not hidden(service.name) and (ask("ServiceCount", service) or Config.FrameworkOnDuty(service.jobs)) or false
    end
    return out
end

--@ The rounds of each mode, the next ones first
local function battles(now)
    local out, seen = {}, {}
    for _, battle in ipairs(book.battles and ask("ServiceBattles") or {}) do
        local mode, at = battle.mode, tonumber(battle.at)
        if type(mode) == "string" and at and at > now then
            seen[mode] = (seen[mode] or 0) + 1
            if seen[mode] <= book.battles.most then
                out[#out + 1] = { at = at, mode = mode, note = type(battle.note) == "string" and battle.note ~= "" and battle.note or nil }
            end
        end
    end
    return out
end

local function shared()
    local now = GetGameTimer()
    if not kept or now >= till then
        till = now + KEEP_MS
        kept = {
            players = features.players and GetNumPlayerIndices() or nil,
            most = features.players and GetConvarInt("sv_maxclients", 48) or nil,
            duty = features.duty and duty() or {},
            battles = battles(os.time()),
        }
    end
    return kept
end

---@param playerId integer
---@return table page of Wire.pack
function Desk.page(playerId)
    local all, now = shared(), os.time()
    local date = os.date("*t", now)
    local list = {}
    for _, battle in ipairs(all.battles) do
        if battle.at > now then
            list[#list + 1] = { left = battle.at - now, mode = battle.mode, note = battle.note }
        end
    end
    return Wire.pack({
        players = all.players, most = all.most, duty = all.duty, battles = list,
        --@ Seconds of the week, 0 is Monday at midnight
        clock = (date.wday - 2) % 7 * 86400 + date.hour * 3600 + date.min * 60 + date.sec,
        session = features.rewards and math.floor(tonumber(GetPlayerTimeOnline(playerId)) or 0) or nil,
        number = features.profile and features.profile.phone and ask("ServiceNumber", playerId) or nil,
        rewards = features.rewards and ask("ServiceRewards", playerId) or nil,
    })
end

--@ Another script came or went
function Desk.forget()
    kept, hud, broken = nil, nil, {}
end

Config.FrameworkEvent("raven_hub:look", function(playerId, request)
    if math.type(request) ~= "integer" then
        return
    elseif not Config.FrameworkPlayer(playerId) then
        return TriggerClientEvent("raven_hub:answer", playerId, request, false)
    end
    TriggerClientEvent("raven_hub:answer", playerId, request, Desk.page(playerId))
end)

return Desk
