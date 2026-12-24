PhoneStories = {}

--@ Stories of the world chat. Who may see one is decided like for a post, in circle.lua

local Stories, Post, Chat, Circle, Music = PhoneStories, PhonePost, PhoneChat, PhoneCircle, PhoneMusic
local People, Outbox, Text, Picture = PhonePeople, PhoneOutbox, PhoneText, PhonePicture
local S <const>, F <const> = Config.Stories, Config.Features
local HOUR <const> = 3600000
local NAMES <const> = Config.Feed.names
--@ How long the list of the city is the same for everybody
local SAME_MS <const> = 5000

local gap, often, hearts = PhoneQuota.new(1, S.gap * 1000), PhoneQuota.new(S.hourly, HOUR), PhoneQuota.new(S.hearts, HOUR)
local city, cityAt, loading = nil, 0, false

local ASK = {}
Stories.ASK = ASK

local function int(value)
    return math.tointeger(tonumber(value)) or 0
end

--@ Every story with a number above this one is still there
local function since()
    return Chat.idOf(os.time() - S.hours * 3600)
end

--@ Who has a story for all, read once for everybody who opens the app at the same moment
local function ofCity()
    while loading do
        Wait(10)
    end
    if city and GetGameTimer() - cityAt < SAME_MS then
        return city
    end
    loading = true
    local ok, rows = pcall(Config.DatabaseStoryCity, since(), S.city * 3 + 10)
    loading = false
    if not ok then
        error(rows, 0)
    end
    city, cityAt = {}, GetGameTimer()
    for i, row in ipairs(rows) do
        city[i] = int(row.author)
    end
    return city
end

--@ The row of circles: the own one, then whoever has something new, people who are followed before the others
---@return table { { uid, name, picture, new, close friends }, ... }
function ASK.bar(person)
    local away, near = Circle.hidden(person), Circle.near(person)
    local from, own, strangers = {}, {}, 0
    for i, uid in ipairs(near) do
        from[i], own[uid] = uid, true
    end
    for _, uid in ipairs(S.city > 0 and ofCity() or {}) do
        if strangers < S.city and not own[uid] and not away[uid] then
            strangers = strangers + 1
            from[#from + 1] = uid
        end
    end
    local rows = Config.DatabaseStoryBar(person.uid, since(), from, near, Circle.inner(person))
    local rank = {}
    for i, row in ipairs(rows) do
        local uid = int(row.author)
        rank[row] = (uid == person.uid and 0 or 10000) + (int(row.fresh) > 0 and 0 or 20000) + (own[uid] and 0 or 5000) + i
    end
    table.sort(rows, function(a, b)
        return rank[a] < rank[b]
    end)
    local out = {}
    for _, row in ipairs(rows) do
        local uid = int(row.author)
        if #out < S.bar and not away[uid] then
            out[#out + 1] = { uid, row.name or false, row.picture or false, uid ~= person.uid and int(row.fresh) > 0, int(row.close) == 1 }
        end
    end
    return out
end

local function sees(person, story)
    return Post.sees(Circle.level(person, int(story.author)), int(story.audience), int(story.open) == 1)
end

--@ A story that is still there and that this player may see
local function find(person, id)
    local story = Chat.isId(id) and id > since() and Config.DatabaseStory(id)
    return story and sees(person, story) and story or nil
end

local function show(s, seen)
    return {
        int(s.id), Post.reach(int(s.audience), int(s.open) == 1), s.picture, s.body, int(s.paper), int(s.place),
        s.song ~= "" and s.title and { s.song, s.title, s.artist, int(s.start), int(s.clip) } or false,
        int(s.seen) == 1, int(s.heart) == 1, seen and int(seen.seen) or 0, seen and int(seen.hearts) or 0,
    }
end

---@return table { { id, audience, picture, text, paper, place, song, seen, liked, how many saw it, hearts }, ... } The numbers are for the writer
function ASK.list(person, uid)
    if math.type(uid) ~= "integer" then
        return false, "failed"
    end
    local list, ids, seen = {}, {}, {}
    for _, row in ipairs(Config.DatabaseStories(uid, since(), person.uid)) do
        if sees(person, row) then
            list[#list + 1], ids[#ids + 1] = row, int(row.id)
        end
    end
    if uid == person.uid and F.storySeen and #ids > 0 then
        for _, row in ipairs(Config.DatabaseCountSeen(ids)) do
            seen[int(row.story)] = row
        end
    end
    for i, row in ipairs(list) do
        list[i] = show(row, seen[ids[i]])
    end
    return list
end

local function within(value, least, most)
    return math.type(value) == "integer" and value >= least and value <= most
end

---@param name string|false A picture of the player
---@param paper integer Colour behind it, without a picture
---@param place integer How far down the words are, 0 to 100
---@param song string|false The number of the clip
---@param start integer Second the song starts at
---@param clip integer Which of Config.Music.clips
---@return table|false story
function ASK.post(person, name, text, paper, place, audience, song, start, clip)
    local now = GetGameTimer()
    text = Text.clean(text or "", S.length, true)
    audience = Post.audience(audience, F)
    if not text or not audience or name and not Picture.isName(name) or not within(paper, 1, S.papers) or not within(place, 0, 100) then
        return false, "story_bad"
    end
    song = F.storySongs and song
    if not name and text == "" and not song then
        return false, "story_bad"
    end
    if gap.full(person.uid, now) then
        return false, "post_wait"
    end
    if often.full(person.uid, now) then
        return false, "post_many"
    end
    if Config.DatabaseCountStories(person.uid, since()) >= S.most then
        return false, "story_full"
    end
    local size = name and Config.DatabasePictureSize(person.uid, name)
    if name and not size then
        return false, "picture_gone"
    end
    local tune, seconds = nil, 0
    if song then
        seconds = Config.Music.clips[clip]
        local no
        if seconds and within(start, 0, 36000) then
            tune, no = Music.get(song, person)
        end
        if not tune then
            return false, no or "song_none"
        end
    end
    local allowed, why = RavenHooks.allow("WillStory", person.source, { text = text, picture = name or nil, song = tune and tune.id, title = tune and tune.title, audience = audience })
    if not allowed then
        return false, why or "story_bad"
    end
    if not Circle.sign(person) then
        return false, "name_bad"
    end
    local story = {
        id = Outbox.id(GetGameTimer()), author = person.uid, audience = audience, open = audience == Post.ALL and not Circle.private(person),
        picture = name and ("%s %d %d"):format(name, size.width, size.height) or "", body = text, paper = paper, place = place, song = tune, start = tune and start or 0, clip = seconds,
    }
    if not Config.DatabaseSaveStory(story) then
        return false, "failed"
    end
    gap.add(person.uid, now)
    often.add(person.uid, now)
    if story.open then
        city = nil
    end
    RavenHooks.run("StoryPosted", person.source, { id = story.id, text = text, picture = name or nil, song = tune and tune.id, audience = audience })
    return { story.id, Post.reach(audience, story.open), story.picture, text, paper, place, tune and { tune.id, tune.title, tune.artist, story.start, seconds } or false, false, false, 0, 0 }
end

function ASK.see(person, id)
    local story = find(person, id)
    if not story then
        return false, "story_gone"
    end
    if int(story.author) ~= person.uid then
        Config.DatabaseSeeStory(id, person.uid)
    end
    return true
end

function ASK.heart(person, id, on)
    on = on == true
    local now = GetGameTimer()
    if hearts.full(person.uid, now) then
        return false, "post_many"
    end
    hearts.add(person.uid, now)
    local story = find(person, id)
    if not story or int(story.author) == person.uid then
        return false, "story_gone"
    end
    if Config.DatabaseHeartStory(id, person.uid, on) and on then
        Circle.tell(int(story.author), person, ("%d:%d:6"):format(id, person.uid), "heart", person.uid, person.name or false, person.picture or false)
    end
    return true
end

--@ Who saw a story, for whoever put it up
---@return table { { uid, name, picture, heart }, ... }, integer|false next
function ASK.seen(person, id, after)
    local story = find(person, id)
    if not story or int(story.author) ~= person.uid then
        return false, "story_gone"
    end
    local out = {}
    local rows = Config.DatabaseSeenBy(id, math.type(after) == "integer" and after or 0, NAMES)
    for i, one in ipairs(rows) do
        out[i] = { int(one.uid), one.name or false, one.picture or false, F.storyHearts and int(one.heart) == 1 }
    end
    return { out, #rows >= NAMES and int(rows[#rows].uid) or false }
end

---@param by string|nil Who of the staff did it
local function drop(story, by)
    local id = int(story.id)
    if not Config.DatabaseDropStory(id) then
        return false
    end
    city = nil
    if by then
        Config.FrameworkLog("Story removed", story.body, by, { { name = "Written by", value = story.name or "?" }, { name = "Picture", value = story.picture ~= "" and story.picture or "0" } },
            { story = id, author = int(story.author) })
    end
    return true
end

function ASK.drop(person, id)
    local story = Chat.isId(id) and Config.DatabaseStory(id)
    local own = story and int(story.author) == person.uid
    if not story or not own and not PhoneFeed.staff(person) or not drop(story, not own and person.identifier or nil) then
        return false, "story_gone"
    end
    return true
end

--@ For scripts and the console
---@return boolean removed
function Stories.remove(id, by)
    id = math.tointeger(tonumber(id))
    local story = F.stories and Chat.isId(id) and Config.DatabaseStory(id)
    return story ~= nil and story ~= false and drop(story, by)
end

function ASK.report(person, id)
    local story = find(person, id)
    if not story or int(story.author) == person.uid then
        return false, "story_gone"
    end
    return PhoneFeed.reported(person, "Story reported", { id = id, author = int(story.author), text = story.body, pictures = story.picture, song = story.song ~= "" and story.song or nil })
end

function Stories.wiped(person)
    Config.DatabaseWipeStories(person.uid)
    city = nil
end

function Stories.tidy()
    local now = GetGameTimer()
    gap.tidy(now)
    often.tidy(now)
    hearts.tidy(now)
end

--@ What config.features.lua turns off is a request nobody knows
if not F.storySeen then
    ASK.seen = nil
end
if not F.storyHearts then
    ASK.heart = nil
end
if not F.feedReport then
    ASK.report = nil
end

return Stories
