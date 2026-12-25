AgencyInvite = {}

--@ The card of somebody who is asked to join, and its two keys

local Invite, Screen, Keys = AgencyInvite, AgencyScreen, AgencyKeys
local L <const> = Config.Locale

local keys <const> = type((Config.Invite or {}).keys) == "table" and Config.Invite.keys or {}
local open = false

---@return boolean
function Invite.open()
    return open
end

local function answer(yes)
    if open then
        open = false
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
    open = true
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
