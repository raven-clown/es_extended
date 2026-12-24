PhoneFeed = {}

--@ The world chat. Everybody reads the same list, so its first page is asked for once for all of them. Nobody sees a phone number here

local Feed, Post, Chat = PhoneFeed, PhonePost, PhoneChat
local People, Chats, Outbox, Text, Picture = PhonePeople, PhoneChats, PhoneOutbox, PhoneText, PhonePicture
local C <const>, F <const> = Config.Feed, Config.Features
local HOUR <const> = 3600000
local NEWEST <const> = 1 << 53
--@ How long the first page is the same for everybody
local SAME_MS <const> = 2000

local quota = { posts = PhoneQuota.new(C.posts, HOUR), replies = PhoneQuota.new(C.replies, HOUR), marks = PhoneQuota.new(C.marks, HOUR), reports = PhoneQuota.new(C.reports, HOUR) }
local gap = PhoneQuota.new(1, C.gap * 1000)
local same = PhoneQuota.new(C.same.times, C.same.within * 60000)
--@ Who already heard that somebody likes or reposted a post, or who reported it. On and off again is no second time
local told = PhoneQuota.new(1, HOUR)

--@ People with the list on their screen, and how often something new came to its top
local readers, top, planned = {}, 0, false
local first, firstAt, loading = nil, -SAME_MS, nil

local ASK = {}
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

local function push(person, ...)
    if person and People.known(person.source) == person then
        TriggerClientEvent("raven_phone:push", person.source, "feed", ...)
    end
end

--@ Whose posts this player does not want to see
local function hidden(person, again)
    if again or not person.hidden then
        local out = {}
        for _, row in ipairs(Config.DatabaseHidden(person.uid)) do
            out[int(row.uid)] = true
        end
        person.hidden = out
    end
    return person.hidden
end

--@ Rows of the database for one player: without the people they hid, and with what they did themselves
local function show(person, rows, all)
    local ids, own, out, away = {}, {}, {}, all and {} or hidden(person)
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
            ids[i], int(row.author), row.name or false, row.picture or false, row.body, row.pictures, int(row.likes), int(row.reposts), int(row.replies), own[ids[i]] or 0,
            not away[int(row.shower)] and row.shower_name or false, int(row.root), row.parent_name or false,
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
    local before = top
    local ok, rows = pcall(Config.DatabaseFeed, NEWEST, C.page)
    loading = nil
    if not ok then
        error(rows, 0)
    end
    --@ Something new that came in between would be missing for a while
    if before == top then
        first, firstAt = rows or {}, GetGameTimer()
    end
    return rows or {}, before
end

local function changed()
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

--@ A page of posts: of everybody, or of one person
---@param before integer|false What came last time to go on
---@return table { posts, next, top, staff }
function ASK.list(person, before, uid)
    if math.type(uid) == "integer" then
        local rows = Config.DatabasePostsOf(uid, cursor(before, NEWEST), C.page) or {}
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

--@ A post with its answers. The one of an answer is the post above it
function ASK.thread(person, id, after)
    local post = Chat.isId(id) and Config.DatabasePost(id)
    if post and int(post.root) ~= 0 then
        post = Config.DatabasePost(int(post.root))
    end
    if not post then
        return false, "post_gone"
    end
    local rows = Config.DatabaseAnswers(int(post.id), cursor(after, 0), C.answers) or {}
    return { show(person, { post }, true)[1], show(person, rows), next_(rows, C.answers, "id"), staff(person) }
end

--@ Somebody who never changed the profile writes under the name of the character, it can still be changed at once
local function sign(person)
    if not person.name then
        local name = Text.clean(Config.FrameworkName(person.source) or "", Config.Limits.profileName)
        if not name or name == "" then
            return false
        end
        Config.DatabaseProfile(person.uid, name, person.about, person.picture, 0)
        person.name = name
        Chats.changed(person)
    end
    return true
end

--@ Tells the writer of a post what somebody did with it, unless they do not want to hear of them
---@param once string|nil Tells it once an hour at most
local function tell(uid, person, once, ...)
    local other = uid ~= person.uid and People.ofUid(uid)
    if not other or once and told.full(once, GetGameTimer()) then
        return
    end
    if once then
        told.add(once, GetGameTimer())
    end
    if not hidden(other)[person.uid] then
        push(other, ...)
    end
end

---@param names string[]|false Pictures of the player
---@param to integer|false The post or answer this is an answer to
---@return table|false post
function ASK.post(person, text, names, to)
    local now = GetGameTimer()
    text = Text.clean(text or "", C.length, true)
    names = Post.names(names, F.feedPictures and C.pictures or 0, Picture.isName)
    if not text or not names or text == "" and #names == 0 then
        return false, "post_bad"
    end
    local above
    if to then
        above = F.feedReplies and Chat.isId(to) and Config.DatabasePost(to)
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
    local allowed, why = RavenHooks.allow("WillPost", person.source, { text = text, pictures = names, root = root ~= 0 and root or nil })
    if not allowed then
        return false, why or "post_bad"
    end
    if not sign(person) then
        return false, "name_bad"
    end
    local post = { id = Outbox.id(GetGameTimer()), author = person.uid, root = root, parent = above and int(above.id) or 0, body = text, pictures = Post.pictures(pictures) }
    if not Config.DatabaseSavePost(post) then
        return false, "failed"
    end
    gap.add(person.uid, now)
    often.add(person.uid, now)
    if text ~= "" then
        same.add(again, now)
    end
    if root == 0 then
        came()
    else
        changed()
        tell(int(above.author), person, nil, "answer", root, person.name, person.picture or false, text)
        local writer = post.parent ~= root and Config.DatabasePost(root)
        if writer and int(writer.author) ~= int(above.author) then
            tell(int(writer.author), person, nil, "answer", root, person.name, person.picture or false, text)
        end
    end
    RavenHooks.run("Posted", person.source, { id = post.id, text = text, pictures = names, root = root ~= 0 and root or nil })
    return { post.id, person.uid, person.name, person.picture or false, text, post.pictures, 0, 0, 0, 0, false, root, above and post.parent ~= root and above.name or false }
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
    if quota.marks.full(person.uid, now) then
        return false, "post_many"
    end
    quota.marks.add(person.uid, now)
    local post = Chat.isId(id) and Config.DatabasePost(id)
    if not post then
        return false, "post_gone"
    end
    local writer, root = int(post.author), int(post.root)
    if kind == Post.REPOST and (writer == person.uid or root ~= 0) then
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
        return false, "failed"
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

function ASK.report(person, id)
    local now = GetGameTimer()
    local post = Chat.isId(id) and Config.DatabasePost(id)
    if not post or int(post.author) == person.uid then
        return false, "post_gone"
    end
    local once = ("%d:%d:3"):format(id, person.uid)
    if told.full(once, now) then
        return true
    end
    if quota.reports.full(person.uid, now) then
        return false, "post_many"
    end
    told.add(once, now)
    quota.reports.add(person.uid, now)
    local writer = (Config.DatabaseCards("uid", { int(post.author) }) or {})[1] or {}
    Config.FrameworkLog("Post reported", post.body, person.identifier, {
        { name = "Written by", value = ("%s, %s"):format(writer.name or "?", writer.number or "?") },
        { name = "Pictures", value = post.pictures ~= "" and post.pictures or "0" },
        { name = "Delete it", value = ("phonepost remove %d"):format(id) },
    }, { post = id, author = int(post.author), number = writer.number })
    RavenHooks.run("PostReported", person.source, { id = id, text = post.body, pictures = post.pictures, number = writer.number })
    return true
end

--@ The page of somebody. Their phone number is not on it
function ASK.who(person, uid)
    local card = math.type(uid) == "integer" and Config.DatabaseAuthor(uid)
    if not card then
        return false, "post_gone"
    end
    local away, blocked = false, false
    for _, row in ipairs(Config.DatabaseHidden(person.uid)) do
        if int(row.uid) == uid then
            away, blocked = away or int(row.blocked) == 0, blocked or int(row.blocked) == 1
        end
    end
    return { uid, card.name or false, card.picture or false, card.about or false, int(card.posts), away, blocked }
end

--@ Takes the posts of somebody out of the own list. They do not hear of it
function ASK.hide(person, uid, on)
    if math.type(uid) ~= "integer" or uid == person.uid then
        return false, "failed"
    end
    if on == true and not (Config.DatabaseCards("uid", { uid }) or {})[1] then
        return false, "post_gone"
    end
    if on == true and #Config.DatabaseHiddenCards(person.uid) >= C.hidden then
        return false, "post_hidden_full"
    end
    Config.DatabaseHide(person.uid, uid, on == true)
    hidden(person, true)
    return true
end

function ASK.away(person)
    local out = {}
    for i, card in ipairs(Config.DatabaseHiddenCards(person.uid)) do
        out[i] = { int(card.uid), card.name or false, card.picture or false }
    end
    return out
end

function Feed.gone(person)
    readers[person] = nil
end

function Feed.wiped(person)
    person.hidden = nil
    changed()
end

function Feed.tidy()
    local now = GetGameTimer()
    for _, one in pairs(quota) do
        one.tidy(now)
    end
    gap.tidy(now)
    same.tidy(now)
    told.tidy(now)
end

--@ What config.features.lua turns off is a request nobody knows
if not F.feedReport then
    ASK.report = nil
end
if not F.feedLikes and not F.feedReposts then
    ASK.mark = nil
end

return Feed
