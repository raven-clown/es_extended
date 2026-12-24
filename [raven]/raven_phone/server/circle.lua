PhoneCircle = {}

--@ Who is near to whom in the world chat: following, private accounts and who asked to follow them, close friends, and people
--@ somebody does not want to see. Posts and stories ask here who may see them. Nobody hears that they are a close friend

local Circle, Post = PhoneCircle, PhonePost
local People, Chats, Text = PhonePeople, PhoneChats, PhoneText
local C <const>, F <const> = Config.Feed, Config.Features
local HOUR <const> = 3600000

--@ Likes, reposts and follows
Circle.marks = PhoneQuota.new(C.marks, HOUR)
--@ Who already heard that somebody did something, or who reported it. On and off again is no second time
Circle.told = PhoneQuota.new(1, HOUR)
local marks, told = Circle.marks, Circle.told

local ASK = {}
Circle.ASK = ASK

--@ The database gives large numbers back with a fraction
local function int(value)
    return math.tointeger(tonumber(value)) or 0
end

function Circle.push(person, ...)
    if person and People.known(person.source) == person then
        TriggerClientEvent("raven_phone:push", person.source, "feed", ...)
    end
end

--@ Whose posts this player does not want to see
function Circle.hidden(person, again)
    if again or not person.hidden then
        local out = {}
        for _, row in ipairs(Config.DatabaseHidden(person.uid)) do
            out[int(row.uid)] = true
        end
        person.hidden = out
    end
    return person.hidden
end
local hidden = Circle.hidden

--@ Keeps a list with the player. When somebody took them off it while it was read, it is not kept
local function keep(person, name, read, key)
    if person[name] then
        return person[name]
    end
    local out, turn = {}, person.circle
    for _, row in ipairs(read(person.uid)) do
        out[int(row[key])] = true
    end
    if person.circle == turn then
        person[name] = out
    end
    return out
end

--@ Who this player follows: { [uid] = true }
function Circle.follows(person)
    return F.feedFollow and keep(person, "follows", Config.DatabaseFollows, "uid") or {}
end
local follows = Circle.follows

--@ Who has this player as a close friend: { [uid] = true }
local function closeTo(person)
    return F.feedFollow and F.feedClose and keep(person, "closeTo", Config.DatabaseCloseTo, "owner") or {}
end

--@ The lists of somebody are read again, whoever changed them
function Circle.forget(uid)
    local person = People.ofUid(uid)
    if person then
        person.follows, person.closeTo, person.circle = nil, nil, (person.circle or 0) + 1
    end
end
local forget = Circle.forget

---@return boolean
function Circle.private(person)
    if not F.feedFollow or not F.feedPrivate then
        return false
    end
    if person.private == nil then
        person.private = Config.DatabaseIsPrivate(person.uid)
    end
    return person.private
end

local function isPrivate(uid)
    local person = People.ofUid(uid)
    if person then
        return Circle.private(person)
    end
    return F.feedFollow and F.feedPrivate and Config.DatabaseIsPrivate(uid)
end

--@ How near the player is to a writer
---@return integer level PhonePost.FAR to PhonePost.OWN
function Circle.level(person, uid)
    if uid == person.uid then
        return Post.OWN
    end
    if not follows(person)[uid] then
        return Post.FAR
    end
    return closeTo(person)[uid] and Post.INNER or Post.NEAR
end

--@ The player and who they follow
---@return integer[] uids
function Circle.near(person)
    local out = { person.uid }
    for uid in pairs(follows(person)) do
        out[#out + 1] = uid
    end
    return out
end

--@ The player and whose close friend they are, as long as they follow them
---@return integer[] uids
function Circle.inner(person)
    local out, own = { person.uid }, follows(person)
    for uid in pairs(closeTo(person)) do
        if own[uid] then
            out[#out + 1] = uid
        end
    end
    return out
end

--@ Somebody who never changed the profile writes under the name of the character, it can still be changed at once
function Circle.sign(person)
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

--@ Tells somebody what a player did, unless they do not want to hear of them
---@param once string|nil Tells it once an hour at most
function Circle.tell(uid, person, once, ...)
    local other = uid ~= person.uid and People.ofUid(uid)
    if not other or once and told.full(once, GetGameTimer()) then
        return
    end
    if once then
        told.add(once, GetGameTimer())
    end
    if not hidden(other)[person.uid] then
        Circle.push(other, ...)
    end
end
local tell = Circle.tell

local function card(person)
    return person.uid, person.name or false, person.picture or false
end

--@ The page of somebody. Their phone number is not on it
---@return table|false { uid, name, picture, about, posts, away, blocked, likes, followers, following, followed, follows this player,
---@   private, asked, how many ask this player }
function ASK.who(person, uid)
    local level = math.type(uid) == "integer" and Circle.level(person, uid)
    local private = level and isPrivate(uid)
    local found = level and Config.DatabaseAuthor(uid, private and math.max(level, Post.NEAR) or level)
    if not found then
        return false, "post_gone"
    end
    local away, blocked = false, false
    for _, row in ipairs(Config.DatabaseHidden(person.uid)) do
        if int(row.uid) == uid then
            away, blocked = away or int(row.blocked) == 0, blocked or int(row.blocked) == 1
        end
    end
    local own = uid == person.uid
    return { uid, found.name or false, found.picture or false, found.about or false, int(found.posts), away, blocked, int(found.likes), int(found.followers), int(found.following),
        follows(person)[uid] == true, F.feedFollow and not own and Config.DatabaseIsFollowed(uid, person.uid), private,
        private and level == Post.FAR and Config.DatabaseIsAsked(person.uid, uid), own and private and int(Config.DatabaseCountAsks(uid).came) or 0 }
end

---@return boolean|integer done 2 when a private account has to allow it first
function ASK.follow(person, uid, on)
    if math.type(uid) ~= "integer" or uid == person.uid then
        return false, "failed"
    end
    local now = GetGameTimer()
    if marks.full(person.uid, now) then
        return false, "post_many"
    end
    marks.add(person.uid, now)
    if on ~= true then
        Config.DatabaseFollow(person.uid, uid, false)
        Config.DatabaseAskFollow(person.uid, uid, false)
        forget(person.uid)
        return true
    end
    local own = follows(person)
    if own[uid] then
        return true
    end
    if not (Config.DatabaseCards("uid", { uid }) or {})[1] or Config.DatabaseWhoBlocked(person.uid, { uid })[uid] or hidden(person)[uid] then
        return false, "follow_no"
    end
    if #Circle.near(person) - 1 + int(Config.DatabaseCountAsks(person.uid).sent) >= C.follows then
        return false, "follow_full"
    end
    --@ Blocked while this was read. The block took away what was there before it, not what comes after
    local function late()
        if not Config.DatabaseWhoBlocked(person.uid, { uid })[uid] then
            return false
        end
        Config.DatabaseUnfollow(person.uid, uid)
        forget(person.uid)
        return true
    end
    if isPrivate(uid) then
        local new = Config.DatabaseAskFollow(person.uid, uid, true)
        if late() then
            return false, "follow_no"
        end
        if new then
            tell(uid, person, ("%d:%d:5"):format(uid, person.uid), "asks", card(person))
        end
        return 2
    end
    local new = Config.DatabaseFollow(person.uid, uid, true)
    if late() then
        return false, "follow_no"
    end
    if new then
        forget(person.uid)
        tell(uid, person, ("%d:%d:4"):format(uid, person.uid), "follow", card(person))
    end
    return true
end

---@param rows table[] As many as were asked for means there are more
local function next_(rows)
    return #rows >= C.names and int(rows[#rows].uid) or false
end

local function after_(value)
    return math.type(value) == "integer" and value or 0
end

--@ The people who follow somebody, or who they follow. Those of a private account are for its followers
---@param after integer|false The uid that came last to go on
---@return table { { uid, name, picture, followed }, ... }, integer|false next
function ASK.people(person, uid, followers, after)
    if math.type(uid) ~= "integer" then
        return false, "failed"
    end
    if Circle.level(person, uid) == Post.FAR and isPrivate(uid) then
        return false, "follow_private"
    end
    local out, own = {}, follows(person)
    local rows = Config.DatabaseFollowCards(uid, followers == true, after_(after), C.names)
    for i, one in ipairs(rows) do
        out[i] = { int(one.uid), one.name or false, one.picture or false, own[int(one.uid)] == true }
    end
    return { out, next_(rows) }
end

--@ Who waits to follow this player
---@return table { { uid, name, picture }, ... }, integer|false next
function ASK.asks(person, after)
    local out = {}
    local rows = Config.DatabaseAsks(person.uid, after_(after), C.names)
    for i, one in ipairs(rows) do
        out[i] = { int(one.uid), one.name or false, one.picture or false }
    end
    return { out, next_(rows) }
end

--@ Lets somebody follow who asked for it, or not. Who is refused does not hear of it
function ASK.allow(person, uid, yes)
    if math.type(uid) ~= "integer" or not Config.DatabaseAskFollow(uid, person.uid, false) then
        return false, "ask_gone"
    end
    if yes == true and Config.DatabaseFollow(uid, person.uid, true) then
        forget(uid)
        tell(uid, person, nil, "allowed", card(person))
    end
    return true
end

--@ Somebody does not follow this player any more. They do not hear of it
function ASK.remove(person, uid)
    if math.type(uid) ~= "integer" then
        return false, "failed"
    end
    Config.DatabaseFollow(uid, person.uid, false)
    forget(uid)
    return true
end

--@ The own close friends: { { uid, name, picture }, ... }
function ASK.close(person)
    local out = {}
    for i, one in ipairs(Config.DatabaseClose(person.uid)) do
        out[i] = { int(one.uid), one.name or false, one.picture or false }
    end
    return out
end

--@ Only somebody who follows can be one
function ASK.setClose(person, uid, on)
    if math.type(uid) ~= "integer" or uid == person.uid then
        return false, "failed"
    end
    if on == true then
        if not Config.DatabaseIsFollowed(uid, person.uid) then
            return false, "close_no"
        end
        if #Config.DatabaseClose(person.uid) >= C.close then
            return false, "close_full"
        end
    end
    Config.DatabaseSetClose(person.uid, uid, on == true)
    forget(uid)
    return true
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
    if on == true then
        Config.DatabaseFollow(person.uid, uid, false)
        Config.DatabaseAskFollow(person.uid, uid, false)
        forget(person.uid)
    end
    hidden(person, true)
    return true
end

function ASK.away(person)
    local out = {}
    for i, one in ipairs(Config.DatabaseHiddenCards(person.uid)) do
        out[i] = { int(one.uid), one.name or false, one.picture or false }
    end
    return out
end

--@ The account is private now, or open again and whoever waited follows
function Circle.turned(person, on)
    person.private = on
    if on then
        return
    end
    for _, uid in ipairs(Config.DatabaseTakeAsks(person.uid)) do
        forget(uid)
        tell(uid, person, nil, "allowed", card(person))
    end
end

function Circle.wiped(person)
    person.hidden, person.private = nil, nil
    --@ Whoever followed them has their lists read again
    People.each(function(other)
        forget(other.uid)
    end)
end

function Circle.tidy(now)
    marks.tidy(now)
    told.tidy(now)
end

--@ What config.features.lua turns off is a request nobody knows
if not F.feedFollow then
    ASK.follow, ASK.people, ASK.remove = nil, nil, nil
end
if not F.feedFollow or not F.feedPrivate then
    ASK.asks, ASK.allow = nil, nil
end
if not F.feedFollow or not F.feedClose then
    ASK.close, ASK.setClose = nil, nil
end

return Circle
