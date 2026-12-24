PhoneMusic = {}

--@ Finds songs for the music app and for stories. What was found once is kept for the whole city, a search costs one of the few a day has

local Music, Song, Text = PhoneMusic, PhoneSong, PhoneText
local M <const>, F <const> = Config.Music, Config.Features
local HOUR <const> = 3600000
--@ Songs of playlists that are looked at again in one night
local RENEW <const> = 3000

local quota = { asks = PhoneQuota.new(M.asks, HOUR), searches = PhoneQuota.new(M.hourly, HOUR), day = PhoneQuota.new(M.day, 24 * HOUR) }
--@ Clips looked at lately: { [id] = { song = song or false, at = ms } }. false can not be shown. older are those before them
local known, older, count = {}, {}, 0
--@ Searches that were made: { [query] = { songs = songs, at = ms } }
local made = {}

local ASK = {}
Music.ASK = ASK

function Music.app()
    for _, app in ipairs(Config.Apps) do
        if app.id == "music" then
            return app.enable ~= false
        end
    end
    return false
end

---@return table|nil song { id, title, artist, seconds }
local function clean(id, title, artist, seconds)
    title, artist = Text.clean(Song.short(Song.plain(title), 100), 100), Text.clean(Song.short(Song.plain(artist), 60), 60)
    if not Song.isId(id) or not title or title == "" then
        return nil
    end
    return { id = id, title = title, artist = artist or "", seconds = math.min(seconds or 0, 65535) }
end

local function remember(id, song)
    if not known[id] then
        if count >= 2000 then
            known, older, count = {}, known, 0
        end
        count = count + 1
    end
    known[id] = { song = song, at = GetGameTimer() }
    return song
end

--@ A song by its number. The title is always from the site, never from the page of a player
---@param person table|nil Who it counts for when the site has to be asked
---@return table|nil song { id, title, artist, seconds }, string|nil why
function Music.get(id, person)
    if not Song.isId(id) then
        return nil
    end
    local one = known[id] or older[id]
    if one and GetGameTimer() - one.at < (one.song and 24 * HOUR or HOUR / 6) then
        return one.song or nil
    end
    local row = Config.DatabaseSong(id)
    --@ Asked again long before it would be deleted, so a story never loses its song
    if row and os.time() - (tonumber(row.found) or 0) < M.keep * 43200 then
        return remember(id, { id = row.id, title = row.title, artist = row.artist, seconds = math.tointeger(tonumber(row.seconds)) or 0 })
    end
    if person then
        if quota.asks.full(person.uid, GetGameTimer()) then
            return nil, "song_many"
        end
        quota.asks.add(person.uid, GetGameTimer())
    end
    local about, away = Config.MusicAbout(id)
    local song = about and clean(id, about.title, about.artist, row and math.tointeger(tonumber(row.seconds))) or false
    if song then
        Config.DatabaseKeepSongs({ song })
    end
    return remember(id, song) or nil, away and "song_away" or nil
end

--@ Whether somebody found this song here, without asking anybody
function Music.knows(id)
    local one = known[id] or older[id]
    return one ~= nil and one.song ~= false
end

--@ For the page: { { id, title, artist, seconds }, ... }
function Music.show(songs)
    local out = {}
    for i, one in ipairs(songs) do
        if not Music.knows(one.id) and one.found == nil then
            remember(one.id, one)
        end
        out[i] = { one.id, one.title, one.artist, math.tointeger(tonumber(one.seconds)) or 0 }
    end
    return out
end

--@ With nothing written the songs the city used last. A link gives its song. Words are looked for in what is known here,
--@ and with far = true on the site
---@return table|false found { songs, can be searched further }
function ASK.find(person, text, far)
    local now = GetGameTimer()
    if quota.asks.full(person.uid, now) then
        return false, "song_many"
    end
    quota.asks.add(person.uid, now)
    if Song.isLink(text) then
        local id = Song.ofLink(text)
        local song = id and Music.get(id)
        if not song then
            return false, id and "song_none" or "song_link"
        end
        return { Music.show({ song }), false }
    end
    local query = Text.clean(text or "", 80) or ""
    local further = F.musicSearch and #query >= 2 and Config.MusicSearches()
    if far ~= true or not further then
        return { Music.show(Config.DatabaseSongs(query ~= "" and query or nil, M.results)), further == true }
    end
    local key = query:lower()
    if not made[key] then
        if quota.searches.full(person.uid, now) then
            return false, "song_many"
        end
        if quota.day.full(1, now) then
            return false, "song_day"
        end
        quota.searches.add(person.uid, now)
        quota.day.add(1, now)
        local found, why = Config.MusicSearch(query, M.results)
        if not found then
            return false, why == "full" and "song_day" or "song_away"
        end
        local songs = {}
        for _, one in ipairs(found) do
            songs[#songs + 1] = clean(one.id, one.title, one.artist, one.seconds)
        end
        for _, one in ipairs(songs) do
            remember(one.id, one)
        end
        if #songs > 0 then
            Config.DatabaseKeepSongs(songs)
        end
        made[key] = { at = now, songs = songs }
    end
    return { Music.show(made[key].songs), false }
end

function Music.tidy(now)
    for _, one in pairs(quota) do
        one.tidy(now)
    end
    for key, one in pairs(made) do
        if now - one.at > 24 * HOUR then
            made[key] = nil
        end
    end
end

--@ Asks the site again for songs of playlists before their titles are too old to be kept. A site that is down gets asked tomorrow
function Music.renew()
    local away = 0
    for _, row in ipairs(Config.DatabaseOldSongs(os.time() - M.keep * 43200, RENEW)) do
        known[row.id], older[row.id] = nil, nil
        local _, why = Music.get(row.id)
        away = why and away + 1 or 0
        if away >= 5 then
            return
        end
        Wait(250)
    end
end

return Music
