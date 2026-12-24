PhoneFeed = {}

--@ The world chat. Everybody reads the same list, so its first page is asked for once for all of them. Nobody sees a phone number here

local Feed, Post, Chat, Circle = PhoneFeed, PhonePost, PhoneChat, PhoneCircle
local People, Outbox, Text, Picture = PhonePeople, PhoneOutbox, PhoneText, PhonePicture
local push, tell, hidden, follows, sign, told = Circle.push, Circle.tell, Circle.hidden, Circle.follows, Circle.sign, Circle.told
local C <const>, F <const> = Config.Feed, Config.Features
local HOUR <const> = 3600000
local NEWEST <const> = 1 << 53
--@ How long the first page is the same for everybody
local SAME_MS <const> = 2000

local quota = { posts = PhoneQuota.new(C.posts, HOUR), replies = PhoneQuota.new(C.replies, HOUR), reports = PhoneQuota.new(C.reports, HOUR) }
local gap = PhoneQuota.new(1, C.gap * 1000)
local same = PhoneQuota.new(C.same.times, C.same.within * 60000)

--@ People with the list on their screen, and how often something new came to its top
local readers, top, planned = {}, 0, false
local first, firstAt, loading, turn = nil, -SAME_MS, nil, 0

--@ What is asked about people is in the same event
local ASK = Circle.ASK
Feed.ASK = ASK

local STAFF <const> = {}
for _, group in ipairs(C.staff) do
    STAFF[group] = true
end

function Feed.enabled()
    for _, app in ipairs(Config.Apps) do
        if app.id == "feed" then
            return app.enable ~= false
        end
    end
    return false
end

--@ The database gives large numbers back with a fraction
local function int(value)
    return math.tointeger(tonumber(value)) or 0
end

local function staff(person)
    return STAFF[Config.FrameworkGroup(person.source) or ""] == true
end
Feed.staff = staff

--@ Rows of the database for one player: without the people they hid, and with what they did themselves
local function show(person, rows, all)
    local ids, own, out, away, followed = {}, {}, {}, all and {} or hidden(person), follows(person)
    for _, row in ipairs(rows) do
        if not away[int(row.author)] then
            ids[#ids + 1] = int(row.id)
            out[#out + 1] = row
        end
    end
    for _, mark in ipairs(#ids > 0 and Config.DatabasePostMarks(person.uid, ids) or {}) do
        own[int(mark.post)] = (own[int(mark.post)] or 0) | int(mark.kind)
    end
    for i, row in ipairs(out) do
        out[i] = {
            ids[i], int(row.author), row.name or false, row.picture or false, row.body, row.pictures, int(row.likes), int(row.reposts), int(row.replies), (own[ids[i]] or 0) | (followed[int(row.author)] and Post.FOLLOWED or 0),
            not away[int(row.shower)] and row.shower_name or false, int(row.root), row.parent_name or false,
            Post.reach(int(row.audience), int(row.open) == 1),
        }
    end
    return out
end

--@ The newest posts. Many players open the app at the same time, they all wait for one query
local function newest()
    while loading do
        Wait(10)
    end
    if first and GetGameTimer() - firstAt < SAME_MS then
        return first, top
    end
    loading = true
    local before, was = top, turn
    local ok, rows = pcall(Config.DatabaseFeed, NEWEST, C.page)
    loading = nil
    if not ok then
        error(rows, 0)
    end
    --@ Something new that came in between would be missing for a while, and what was taken away would still be there
    if before == top and was == turn then
        first, firstAt = rows or {}, GetGameTimer()
    end
    return rows or {}, before
end

local function changed()
    turn = turn + 1
    first = nil
end

--@ Readers hear of new posts together, not of each one
local function came()
    top = top + 1
    changed()
    if planned then
        return
    end
    planned = true
    SetTimeout(C.fresh * 1000, function()
        planned = false
        for person in pairs(readers) do
            if People.known(person.source) ~= person then
                readers[person] = nil
            elseif person.open then
                push(person, "fresh", top)
            end
        end
    end)
end

local function cursor(value, fallback)
    return Chat.isId(value) and value or fallback
end

---@param rows table[] As many as were asked for means there are more
local function next_(rows, most, key)
    return #rows >= most and int(rows[#rows][key]) or false
end

--@ A page of posts: of everybody, of one person, or of the people this player follows
---@param before integer|false What came last time to go on
---@param of integer|string|nil A uid, or "follows"
---@return table { posts, next, top, staff }
function ASK.list(person, before, of)
    if of == "follows" then
        if not F.feedFollow then
            return false, "failed"
        end
        local rows = Config.DatabaseFeedOf(Circle.near(person), Circle.inner(person), cursor(before, NEWEST), C.page) or {}
        return { show(person, rows), next_(rows, C.page, "shown"), 0, staff(person) }
    end
    if math.type(of) == "integer" then
        local rows = Config.DatabasePostsOf(of, Circle.level(person, of), cursor(before, NEWEST), C.page) or {}
        return { show(person, rows, true), next_(rows, C.page, "id"), 0, staff(person) }
    end
    local rows, at
    if cursor(before) then
        rows, at = Config.DatabaseFeed(before, C.page) or {}, 0
    else
        readers[person] = true
        hidden(person, true)
        rows, at = newest()
    end
    return { show(person, rows), next_(rows, C.page, "shown"), at, staff(person) }
end

function ASK.leave(person)
    readers[person] = nil
    return true
end

--@ A post or an answer this player may see. An answer is seen by whoever sees the post above it
---@return table|nil post, table top The post above it, or itself
local function find(person, id)
    local post = Chat.isId(id) and Config.DatabasePost(id)
    local top_ = post and int(post.root) ~= 0 and Config.DatabasePost(int(post.root)) or post
    if top_ and Post.sees(Circle.level(person, int(top_.author)), int(top_.audience), int(top_.open) == 1) then
        return post, top_
    end
end

--@ A post with its answers. The one of an answer is the post above it
function ASK.thread(person, id, after)
    local _, post = find(person, id)
    if not post then
        return false, "post_gone"
    end
    local rows = Config.DatabaseAnswers(int(post.id), cursor(after, 0), C.answers) or {}
    return { show(person, { post }, true)[1], show(person, rows), next_(rows, C.answers, "id"), staff(person) }
end

--@ Somebody who answered a post may not see it any more
local function answered(uid, person, top_, text)
    local other = People.ofUid(uid)
    if other and Post.sees(Circle.level(other, int(top_.author)), int(top_.audience), int(top_.open) == 1) then
        tell(uid, person, nil, "answer", int(top_.id), person.name, person.picture or false, text)
    end
end

---@param names string[]|false Pictures of the player
---@param to integer|false The post or answer this is an answer to
---@param audience integer|false Who it is for, an answer is for whoever sees the post
---@return table|false post
function ASK.post(person, text, names, to, audience)
    local now = GetGameTimer()
    text = Text.clean(text or "", C.length, true)
    names = Post.names(names, F.feedPictures and C.pictures or 0, Picture.isName)
    audience = Post.audience(not to and audience, F)
    if not text or not names or not audience or text == "" and #names == 0 then
        return false, "post_bad"
    end
    local above, top_
    if to then
        if F.feedReplies then
            above, top_ = find(person, to)
        end
        if not above then
            return false, "post_gone"
        end
    end
    local often = above and quota.replies or quota.posts
    if gap.full(person.uid, now) then
        return false, "post_wait"
    end
    if often.full(person.uid, now) then
        return false, "post_many"
    end
    local again = person.uid .. ":" .. text
    if text ~= "" and same.full(again, now) then
        return false, "post_same"
    end
    local pictures = {}
    for i, name in ipairs(names) do
        local size = Config.DatabasePictureSize(person.uid, name)
        if not size then
            return false, "picture_gone"
        end
        pictures[i] = { name = name, width = size.width, height = size.height }
    end
    local root = above and (int(above.root) ~= 0 and int(above.root) or int(above.id)) or 0
    local allowed, why = RavenHooks.allow("WillPost", person.source, { text = text, pictures = names, root = root ~= 0 and root or nil, audience = audience })
    if not allowed then
        return false, why or "post_bad"
    end
    if not sign(person) then
        return false, "name_bad"
    end
    local open = audience == Post.ALL and (root ~= 0 or not Circle.private(person))
    local post = { id = Outbox.id(GetGameTimer()), author = person.uid, root = root, parent = above and int(above.id) or 0, audience = audience, open = open, body = text, pictures = Post.pictures(pictures) }
    if not Config.DatabaseSavePost(post) then
        return false, "failed"
    end
    gap.add(person.uid, now)
    often.add(person.uid, now)
    if text ~= "" then
        same.add(again, now)
    end
    if root == 0 then
        if open then
            came()
        end
    else
        changed()
        answered(int(above.author), person, top_, text)
        if int(top_.author) ~= int(above.author) then
            answered(int(top_.author), person, top_, text)
        end
    end
    RavenHooks.run("Posted", person.source, { id = post.id, text = text, pictures = names, root = root ~= 0 and root or nil, audience = audience })
    return { post.id, person.uid, person.name, person.picture or false, text, post.pictures, 0, 0, 0, 0, false, root, above and post.parent ~= root and above.name or false, Post.reach(audience, open) }
end

--@ Likes that wait to be told: { [writer] = { [post] = { count, name, picture, root } } }
local liked, collecting = {}, false
local function collect(writer, id, root, person)
    local once = ("%d:%d:1"):format(id, person.uid)
    if writer == person.uid or not People.ofUid(writer) or told.full(once, GetGameTimer()) then
        return
    end
    told.add(once, GetGameTimer())
    if hidden(People.ofUid(writer) or person)[person.uid] then
        return
    end
    liked[writer] = liked[writer] or {}
    local one = liked[writer][id] or { count = 0, root = root }
    one.count, one.name, one.picture = one.count + 1, person.name or false, person.picture or false
    liked[writer][id] = one
    if collecting then
        return
    end
    collecting = true
    SetTimeout(C.collect * 1000, function()
        local all = liked
        liked, collecting = {}, false
        for uid, posts in pairs(all) do
            for post, l in pairs(posts) do
                push(People.ofUid(uid), "likes", l.root ~= 0 and l.root or post, l.name, l.picture, l.count)
            end
        end
    end)
end

---@param kind integer 1 like, 2 repost
---@return boolean|integer done 2 when the post came to the top
function ASK.mark(person, id, kind, on)
    on = on == true
    if not (kind == Post.LIKE and F.feedLikes or kind == Post.REPOST and F.feedReposts) then
        return false, "failed"
    end
    local now = GetGameTimer()
    if Circle.marks.full(person.uid, now) then
        return false, "post_many"
    end
    Circle.marks.add(person.uid, now)
    local post = find(person, id)
    if not post then
        return false, "post_gone"
    end
    local writer, root = int(post.author), int(post.root)
    if kind == Post.REPOST and (writer == person.uid or root ~= 0 or on and int(post.open) ~= 1) then
        return false, "failed"
    end
    if not Config.DatabaseMarkPost(person.uid, id, kind, on) then
        return true
    end
    changed()
    if not on then
        return true
    end
    if kind == Post.LIKE then
        collect(writer, id, root, person)
        return true
    end
    local shown = Outbox.id(GetGameTimer())
    local up = sign(person) and Config.DatabaseShowPost(id, shown, person.uid, Chat.idOf(Chat.secondsOf(shown) - C.again * 60))
    if up then
        came()
    end
    tell(writer, person, ("%d:%d:2"):format(id, person.uid), "repost", id, person.name or false, person.picture or false)
    return up and 2 or 1
end

---@param by string|nil Who of the staff did it
local function drop(post, by)
    local id = int(post.id)
    if not Config.DatabaseDropPost(id, int(post.root)) then
        return false
    end
    changed()
    if by then
        Config.FrameworkLog("Post removed", post.body, by, { { name = "Written by", value = post.name or "?" }, { name = "Pictures", value = post.pictures ~= "" and post.pictures or "0" } },
            { post = id, author = int(post.author) })
    end
    return true
end

function ASK.drop(person, id)
    local post = Chat.isId(id) and Config.DatabasePost(id)
    if not post then
        return false, "post_gone"
    end
    local own = int(post.author) == person.uid
    if not own and not staff(person) then
        return false, "post_gone"
    end
    if not drop(post, not own and person.identifier or nil) then
        return false, "post_gone"
    end
    return true
end

--@ For scripts and the console
---@return boolean removed
function Feed.remove(id, by)
    id = math.tointeger(tonumber(id))
    local post = Chat.isId(id) and Config.DatabasePost(id)
    return post ~= nil and post ~= false and drop(post, by)
end

--@ Sends something somebody wrote to the staff, each player once
---@param title string "Post reported" or "Story reported"
---@param what table { id, author, text, pictures, song }
function Feed.reported(person, title, what)
    local now = GetGameTimer()
    local once = ("%d:%d:3"):format(what.id, person.uid)
    if told.full(once, now) then
        return true
    end
    if quota.reports.full(person.uid, now) then
        return false, "post_many"
    end
    told.add(once, now)
    quota.reports.add(person.uid, now)
    local writer = (Config.DatabaseCards("uid", { what.author }) or {})[1] or {}
    local story = title == "Story reported"
    Config.FrameworkLog(title, what.text, person.identifier, {
        { name = "Written by", value = ("%s, %s"):format(writer.name or "?", writer.number or "?") },
        { name = "Pictures", value = what.pictures ~= "" and what.pictures or "0" },
        { name = "Delete it", value = ("phonepost remove %d"):format(what.id) },
    }, { post = what.id, author = what.author, number = writer.number, song = what.song })
    RavenHooks.run("PostReported", person.source, { id = what.id, text = what.text, pictures = what.pictures, number = writer.number, song = what.song, story = story })
    return true
end

function ASK.report(person, id)
    local post = find(person, id)
    if not post or int(post.author) == person.uid then
        return false, "post_gone"
    end
    return Feed.reported(person, "Post reported", { id = id, author = int(post.author), text = post.body, pictures = post.pictures })
end

--@ Turns the own account private or back. Whoever waited follows when it is open again
function ASK.private(person, on)
    on = on == true
    local now = GetGameTimer()
    if Circle.marks.full(person.uid, now) then
        return false, "post_many"
    end
    Circle.marks.add(person.uid, now)
    if not Config.DatabaseSetPrivate(person.uid, on, F.stories and Config.DatabaseOpenStories(person.uid, not on) or nil) then
        return false, "failed"
    end
    Circle.turned(person, on)
    changed()
    return true
end

function Feed.gone(person)
    readers[person] = nil
end

function Feed.wiped(person)
    Circle.wiped(person)
    changed()
end

function Feed.tidy()
    local now = GetGameTimer()
    for _, one in pairs(quota) do
        one.tidy(now)
    end
    gap.tidy(now)
    same.tidy(now)
    Circle.tidy(now)
end

--@ What config.features.lua turns off is a request nobody knows
if not F.feedFollow or not F.feedPrivate then
    ASK.private = nil
end
if not F.feedReport then
    ASK.report = nil
end
if not F.feedLikes and not F.feedReposts then
    ASK.mark = nil
end

return Feed
