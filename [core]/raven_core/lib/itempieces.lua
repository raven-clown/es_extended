--@ client_script "@raven_core/lib/itempieces.lua" tells a resource and its page which items have a number of uses.
--@ The page asks for the list with the NUI callback itemPieces and hears { action = "itemPieces" } when there is a new one, ui/uses.js does both
RavenPieces = {}

local core <const> = exports.raven_core
local list, version = nil, nil

local function read()
    if not version then
        local ok, fresh, now = pcall(core.GetItemPieces, core)

        if ok and now then
            list, version = fresh, now
        end
    end

    return list or {}
end

---@param name string any name of an item
---@return table? piece { base, tier, left, max, state, pictures }, nil for an ordinary item
function RavenPieces.of(name)
    return read()[name]
end

---@param name string
---@return string base the main name, or the name itself for an ordinary item
function RavenPieces.base(name)
    local piece = read()[name]
    return piece and piece.base or name
end

RegisterNUICallback("itemPieces", function(_, cb)
    cb(read())
end)

AddEventHandler("esx:itemPieces", function()
    version = nil
    SendNUIMessage({ action = "itemPieces" })
end)
