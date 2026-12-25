PhoneAlbums = {}

--@ Albums, favourites and what was deleted. A deleted picture gets a new name nobody knows and goes for good after some days

local Albums = PhoneAlbums
local Pictures, Picture, Text = PhonePictures, PhonePicture, PhoneText
local P <const>, F <const> = Config.Pictures, Config.Features
local FAVOURITES <const> = 0

local ASK = {}
Albums.ASK = ASK

local function int(value)
    return math.tointeger(tonumber(value))
end

--@ "12,7,3" of the page
---@return integer[]|nil ids
local function idsOf(value)
    if type(value) ~= "string" or not value:find("^%d[%d,]*$") then
        return nil
    end
    local out, seen = {}, {}
    for one in value:gmatch("%d+") do
        local id = int(one)
        if not id or id < 1 or id > 4294967295 or #out >= P.most then
            return nil
        end
        if not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    return #out > 0 and out or nil
end

---@return table shelf { favourites = { id }, albums = { { id, name, { id } } }, trash = how many, bytes }
function ASK.shelf(person)
    local inside = {}
    for _, row in ipairs(Config.DatabaseAlbumMedia(person.uid)) do
        local album = int(row.album)
        local list = inside[album] or {}
        inside[album] = list
        list[#list + 1] = int(row.media)
    end
    local albums = {}
    for i, row in ipairs(F.albums and Config.DatabaseAlbums(person.uid) or {}) do
        albums[i] = { int(row.id), row.name, inside[int(row.id)] or {} }
    end
    return {
        favourites = F.albums and inside[FAVOURITES] or {}, albums = albums, trash = F.trash and #Config.DatabaseTrash(person.uid) or 0,
        bytes = Config.DatabasePictureBytes(person.uid),
    }
end

local function owns(person, id)
    for _, row in ipairs(Config.DatabaseAlbums(person.uid)) do
        if int(row.id) == id then
            return true
        end
    end
    return false
end

---@param id integer|false false makes a new one
---@return integer|false id, string|nil why
function ASK.album(person, id, name)
    name = type(name) == "string" and Text.clean(name, P.albumName) or ""
    if name == "" then
        return false, "album_name"
    end
    local have = Config.DatabaseAlbums(person.uid)
    if not id then
        if #have >= P.albums then
            return false, "album_most"
        end
        return Config.DatabaseAddAlbum(person.uid, name)
    end
    if math.type(id) ~= "integer" or not owns(person, id) then
        return false, "album_gone"
    end
    Config.DatabaseNameAlbum(person.uid, id, name)
    return id
end

function ASK.unalbum(person, id)
    if math.type(id) ~= "integer" or id < 1 then
        return false, "album_gone"
    end
    return Config.DatabaseDropAlbum(person.uid, id) and true or false
end

---@param album integer 0 is the favourites
---@param media string ids with commas
function ASK.fill(person, album, media, inside)
    local ids = idsOf(media)
    if not ids or type(inside) ~= "boolean" then
        return false, "failed"
    end
    if math.type(album) ~= "integer" or album ~= FAVOURITES and not owns(person, album) then
        return false, "album_gone"
    end
    Config.DatabaseFillAlbum(person.uid, album, ids, inside)
    return true
end

--@ Several at once, without the trash they are gone right away
---@param names string With commas
---@return integer|false dropped, string|nil why
function ASK.drops(person, names)
    if type(names) ~= "string" then
        return false, "failed"
    end
    local dropped, asked, why = 0, 0, "picture_gone"
    for name in names:gmatch("[^,]+") do
        asked = asked + 1
        if asked > P.most then
            break
        end
        local done, reason = ASK.drop(person, name)
        if done then
            dropped = dropped + 1
        end
        why = reason or why
        Wait(0)
    end
    if dropped == 0 then
        return false, why
    end
    return dropped
end

function ASK.drop(person, name)
    local done, why
    if F.trash then
        done, why = Pictures.trash(person.uid, name)
    else
        done = Pictures.remove(person.uid, name)
    end
    if not done then
        return false, why or "picture_gone"
    end
    if person.picture == name then
        person.picture = nil
    end
    return true
end

---@return table[] rows { id, name of the file, width, height, created, seconds it stays }
function ASK.trash(person)
    local out, now = {}, os.time()
    for i, row in ipairs(Pictures.trashOf(person.uid)) do
        out[i] = { int(row.id), row.hidden, int(row.width), int(row.height), int(row.created), math.max(0, int(row.gone) + P.trashDays * 86400 - now) }
    end
    return out
end

---@return table|false picture { id, name, width, height, created }, string|nil why
function ASK.back(person, id)
    local row, why = Pictures.untrash(person, id)
    if not row then
        return false, why
    end
    return { int(row.id), row.name, int(row.width), int(row.height), int(row.created) }
end

---@param id integer|false false empties the whole trash
function ASK.forget(person, id)
    local rows = {}
    for _, row in ipairs(Config.DatabaseTrash(person.uid)) do
        if not id or int(row.id) == id then
            rows[#rows + 1] = row
        end
    end
    if #rows == 0 then
        return false, "picture_gone"
    end
    if not Pictures.forget(rows) then
        return false, "failed"
    end
    return true
end

--@ At night, a few at a time
function Albums.clean()
    local rows
    repeat
        rows = Config.DatabaseOldTrash(os.time() - P.trashDays * 86400, 50)
        if #rows > 0 and not Pictures.forget(rows) then
            break
        end
        Wait(250)
    until #rows < 50
    Pictures.sweep()
end

if not F.albums then
    ASK.album, ASK.unalbum, ASK.fill = nil, nil, nil
end
if not F.trash then
    ASK.trash, ASK.back, ASK.forget = nil, nil, nil
end

return Albums
