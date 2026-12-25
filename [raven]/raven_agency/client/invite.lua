AgencyInvite = {}

--@ The card of somebody who is asked to join, and its two keys

local Invite, Screen, Keys = AgencyInvite, AgencyScreen, AgencyKeys
local L <const> = Config.Locale

local keys <const> = type((Config.Invite or {}).keys) == "table" and Config.Invite.keys or {}
--@ ms before the keys count, somebody may be pressing them for something else when the card comes up. And ms after the answer in which the same
--@ press does nothing else
local READ <const>, AFTER <const> = 1000, 500
local open, since, answered = false, 0, nil

---@return boolean also right after an answer
function Invite.open()
    return open or answered ~= nil and GetGameTimer() - answered < AFTER
end

--@ Who stands around, the nearest first. The server looks at them again
---@return string "12,7,340"
function Invite.around()
    local at, found = GetEntityCoords(PlayerPedId()), {}
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            found[#found + 1] = { id = GetPlayerServerId(player), gap = #(GetEntityCoords(GetPlayerPed(player)) - at) }
        end
    end
    table.sort(found, function(a, b)
        return a.gap < b.gap
    end)
    local out = {}
    for i = 1, math.min(#found, AgencyWire.AROUND) do
        out[i] = found[i].id
    end
    return table.concat(out, ",")
end

local function answer(yes)
    if open and GetGameTimer() - since >= READ then
        open, answered = false, GetGameTimer()
        Screen.send("invite", false)
        TriggerServerEvent("raven_agency:reply", yes)
    end
end

Keys.add("yes", L.key_yes, tostring(keys.yes or "E"), function()
    answer(true)
end)
Keys.add("no", L.key_no, tostring(keys.no or "Q"), function()
    answer(false)
end)

---@param agency string|false false: the question is gone
---@param by string|false the name of who asks, false for a script
RegisterNetEvent("raven_agency:invited", function(agency, rank, by, seconds)
    if not agency then
        open = false
        Screen.send("invite", false)
        return
    end
    open, since = true, GetGameTimer()
    Screen.send("invite", { agency = agency, rank = rank, by = by or nil, seconds = seconds, yes = Keys.label("yes"), no = Keys.label("no") })
    RavenHooks.run("OnInvited", agency, rank)
end)

--@ The player is on the way out of this character
function Invite.gone()
    if open then
        open = false
        Screen.send("invite", false)
    end
end

return Invite
