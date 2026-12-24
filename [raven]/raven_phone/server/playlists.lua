PhonePlaylists = {}

--@ The playlists of a player

local Playlists, Music, Text = PhonePlaylists, PhoneMusic, PhoneText
local M <const> = Config.Music
local ASK = Music.ASK

local function int(value)
    return math.tointeger(tonumber(value)) or 0
end

local function name_(value)
    local name = Text.clean(value, M.name)
    return name ~= "" and name or nil
end

local function owns(person, id)
    return math.type(id) == "integer" and id > 0 and id < 1 << 32 and Config.DatabasePlaylistOwner(id) == person.uid
end

---@return table { { id, name, songs, song on its cover }, ... }
function ASK.lists(person)
    local out = {}
    for i, one in ipairs(Config.DatabasePlaylists(person.uid)) do
        out[i] = { int(one.id), one.name, int(one.songs), one.cover or false }
    end
    return out
end

---@return table|false songs { { id, title, artist, seconds }, ... }
function ASK.list(person, id)
    if not owns(person, id) then
        return false, "list_gone"
    end
    return Music.show(Config.DatabasePlaylistSongs(id, M.songs))
end

---@param song string|false The first song in it
---@return integer|false id
function ASK.make(person, name, song)
    name = name_(name)
    if not name then
        return false, "list_name"
    end
    if #Config.DatabasePlaylists(person.uid) >= M.lists then
        return false, "list_many"
    end
    local why
    if song then
        song, why = Music.get(song, person)
        if why then
            return false, why
        end
    end
    local id = int(Config.DatabaseMakePlaylist(person.uid, name))
    if id == 0 then
        return false, "failed"
    end
    if song then
        Config.DatabaseAddSong(id, song.id)
    end
    return id
end

function ASK.rename(person, id, name)
    name = name_(name)
    if not name then
        return false, "list_name"
    end
    if not owns(person, id) then
        return false, "list_gone"
    end
    Config.DatabaseNamePlaylist(id, name)
    return true
end

function ASK.drop(person, id)
    if not owns(person, id) then
        return false, "list_gone"
    end
    Config.DatabaseDropPlaylist(id)
    return true
end

function ASK.add(person, id, song)
    if not owns(person, id) then
        return false, "list_gone"
    end
    if Config.DatabaseCountSongs(id) >= M.songs then
        return false, "list_full"
    end
    local why
    song, why = Music.get(song, person)
    if not song then
        return false, why or "song_none"
    end
    if not Config.DatabaseAddSong(id, song.id) then
        return false, "list_has"
    end
    return true
end

function ASK.take(person, id, song)
    if not owns(person, id) then
        return false, "list_gone"
    end
    if type(song) == "string" then
        Config.DatabaseTakeSong(id, song)
    end
    return true
end

if not Config.Features.playlists then
    for _, what in ipairs({ "lists", "list", "make", "rename", "drop", "add", "take" }) do
        ASK[what] = nil
    end
end

return Playlists
