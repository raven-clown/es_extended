SkinWire = {}

--@ What travels between server and client. Only add new names and fields at the end

local Wire, Who = SkinWire, SkinWho

Wire.DOES, Wire.NAMES = {}, { "buy", "wear", "save", "rename", "delete", "slot", "near", "send", "lock", "unlock", "copy", "put", "give", "store", "text", "undo", "players" }
for i, name in ipairs(Wire.NAMES) do
    Wire.DOES[name] = i
end

Wire.CASH, Wire.BANK = 1, 2
--@ Players a client can name when it looks who stands around
Wire.NEAR = 32
Wire.RIGHTS = { "open", "lock", "unlock", "copy", "put", "give", "store", "text" }

--@ data are the clothes as SkinParts.pack writes them
Wire.outfit = RavenRow.new({ "id", "name", "sex", "data" })
Wire.person = RavenRow.new({ "id", "name" })

--@ part is its place in the list of parts
local lock <const> = RavenRow.new({ "id", "sex", "part", "piece", "colour", "who", "by", "at" })

---@param row table of SkinLocks
---@param full boolean|nil With who made it, for staff
function Wire.packLock(row, full)
    return lock.pack({
        id = row.id, sex = row.sex, part = SkinParts.byName[row.part].index, piece = row.piece, colour = row.colour, who = Who.pack(row.who), by = full and row.by or nil, at = full and row.at or nil,
    })
end

function Wire.unpackLock(packed)
    local row = lock.unpack(packed)
    row.part, row.who = SkinParts.list[row.part].name, Who.unpack(row.who)
    return row
end

return Wire
