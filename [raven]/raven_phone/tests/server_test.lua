function vector3(x, y, z) return { x = x, y = y, z = z } end

local world

function GetGameTimer() return world.time end
function GetCurrentResourceName() return "raven_phone" end
function GetInvokingResource() return world.invoking end
function GetResourceState() return "missing" end
function GetResourcePath() return "/res" end
function GetConvar(name, value) return world.convars and world.convars[name] or value end
function RegisterCommand(name, fn) world.commands[name] = fn end
function SaveResourceFile(_, path, data) world.files[path] = data return 1 end
function LoadResourceFile(_, path) return world.files[path] end
os.remove = function(path) world.files[path:sub(6)] = nil end
function SetHttpHandler(fn) world.http = fn end
function PerformHttpRequest(url, cb, _, _, headers, options)
    world.asked[#world.asked + 1] = { url, headers.Range, options.followLocation }
    local answer = world.web[url]
    if answer then
        cb(answer[1], answer[2])
    end
end
function AddEventHandler(name, fn)
    world.handlers[name] = world.handlers[name] or {}
    table.insert(world.handlers[name], fn)
end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name:gsub("raven_phone:", ""), target, ... } end
function TriggerEvent() end
function GetPlayers()
    local out = {}
    for id in pairs(world.players) do
        out[#out + 1] = tostring(id)
    end
    return out
end
function GetPlayerName(id) return "name " .. id end
function AddStateBagChangeHandler(_, _, fn) world.bag = fn end
function GetPlayerPed(id) return world.players[id] and id or 0 end
local POINT = {}
POINT.__sub = function(a, b) return setmetatable({ x = a.x - b.x }, POINT) end
POINT.__len = function(a) return math.abs(a.x) end
function GetEntityCoords(id) return setmetatable({ x = world.at and world.at[id] or 0.0, y = 0.0, z = 0.0 }, POINT) end
function GetPlayerRoutingBucket(id) return world.bucket and world.bucket[id] or 0 end
function GetEntityHealth(id) return world.dead[id] and 0 or 200 end
function Player(id)
    return { state = { set = function(_, key, value) world.state[id] = value end } }
end

local function go(thread)
    local ok, wait = coroutine.resume(thread)
    if not ok then
        error(wait, 0)
    end
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = { thread, world.time + (wait or 0) }
    end
end

function CreateThread(fn) go(coroutine.create(fn)) end
function Wait(ms) coroutine.yield(ms) end
function SetTimeout(ms, fn) world.threads[#world.threads + 1] = { coroutine.create(fn), world.time + ms } end

--@ Lets ms pass
local function pass(ms)
    local stop = world.time + ms
    while true do
        local at
        for i, entry in ipairs(world.threads) do
            if entry[2] <= stop and (not at or entry[2] < world.threads[at][2]) then
                at = i
            end
        end
        if not at then
            break
        end
        local entry = table.remove(world.threads, at)
        world.time = math.max(world.time, entry[2])
        go(entry[1])
    end
    world.time = stop
end

promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = {
    Await = function(p)
        while p.value == nil do
            coroutine.yield(10)
        end
        return p.value
    end,
    CreateThreadNow = CreateThread,
}

json = {
    encode = function(value)
        world.texts[#world.texts + 1] = value
        return "#" .. #world.texts
    end,
    decode = function(text)
        return world.texts[tonumber(text:match("^#(%d+)$"))]
    end,
}

MySQL = { ready = function(cb) cb() end, query = { await = function() end } }

local ESX = {
    GetPlayerIdFromIdentifier = function(identifier)
        for id, p in pairs(world.players) do
            if p.identifier == identifier then
                return id
            end
        end
    end,
    RegisterUsableItem = function(name, fn) world.usable[name] = fn end,
    GetExtendedPlayers = function(_, job)
        local out = {}
        for id, p in pairs(world.players) do
            if p.job.name == job then
                out[#out + 1] = id
            end
        end
        table.sort(out)
        return out
    end,
    DiscordLog = function(_, title, _, message) world.logs[#world.logs + 1] = title .. ": " .. message end,
}

exports = setmetatable({
    raven_core = {
        getSharedObject = function() return ESX end,
        secureEvent = function(_, name, options, fn) world.net[name:gsub("raven_phone:", "")] = { options, fn } return true end,
        getIdentifier = function(_, id) return world.players[id] and world.players[id].identifier end,
        getName = function(_, id) return "Player " .. id end,
        getItemCounts = function(_, id) return world.players[id] and world.players[id].items end,
        getJob = function(_, id) return world.players[id].job end,
        getGroup = function(_, id) return world.players[id] and world.players[id].group or "user" end,
        isItemGuarded = function(_, id) return world.guarded[id] == true end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

Console = { reply = function(text) world.console[#world.console + 1] = text end, loaded = function() end }
for _, kind in ipairs({ "error", "warning", "cheat" }) do
    Console[kind] = function(part, text, ...) world.console[#world.console + 1] = kind .. " " .. part .. " " .. text:format(...) end
end

local function lossy(w, h, size)
    local body = "WEBPVP8 " .. string.pack("<I4", 10) .. "\0\0\0\x9d\x01\x2a" .. string.pack("<I2I2", w, h) .. ("\0"):rep(size or 20)
    return "RIFF" .. string.pack("<I4", #body) .. body
end

--@ The tables of messages and calls
local function talk(D, by)
    local db = world.db
    local rooms, members, messages, reactions, calls, blocks = {}, {}, {}, {}, {}, {}
    db.rooms, db.members, db.messages, db.reactions, db.calls, db.blocks = rooms, members, messages, reactions, calls, blocks
    local function member(chat, uid)
        for i, m in ipairs(members) do
            if m.chat == chat and m.uid == uid then
                return m, i
            end
        end
    end
    local function reaction(chat, message, uid)
        for i, r in ipairs(reactions) do
            if r.chat == chat and r.message == message and r.uid == uid then
                return r, i
            end
        end
    end
    local function sorted(list, run)
        local out = {}
        for _, row in ipairs(list) do
            if run(row) then
                out[#out + 1] = row
            end
        end
        table.sort(out, function(a, b) return a.id > b.id end)
        return out
    end
    local function cut(list, most)
        for i = #list, most + 1, -1 do
            list[i] = nil
        end
        return list
    end
    function D.CreateTalk() end
    function D.Cards(key, list)
        local out = {}
        for _, value in ipairs(list) do
            out[#out + 1] = by(key, value)
        end
        Wait(3)
        return out
    end
    function D.Uid(identifier) return (by("identifier", identifier) or {}).uid end
    function D.Seen(uid, now) db.users[uid].seen = now end
    function D.Waiting(uids)
        local out = {}
        for i, uid in ipairs(uids) do
            local unread, missed = 0, 0
            for _, m in ipairs(members) do
                unread = unread + (m.uid == uid and m.flags & 1 == 0 and m.unread or 0)
            end
            for _, c in ipairs(calls) do
                missed = missed + (c.owner == uid and c.state == 3 and 1 or 0)
            end
            out[i] = { uid = uid, unread = unread, missed = missed }
        end
        return out
    end
    function D.Rooms(uid)
        local out = {}
        for _, m in ipairs(members) do
            if m.uid == uid then
                local c, x = rooms[m.chat], nil
                for _, row in ipairs(messages) do
                    x = row.chat == c.id and row.id == c.last_id and row.id > m.clear_id and row or x
                end
                x = x or {}
                local row = { id = c.last_id, chat = c.id, role = m.role, clear_id = m.clear_id, flags = m.flags, quiet = m.quiet, unread = m.unread, kind = c.kind, name = c.name, picture = c.picture, last_id = c.last_id, sender = x.sender, what = x.kind, body = x.body }
                for _, o in ipairs(members) do
                    if c.kind == 1 and o.chat == c.id and o.uid ~= uid then
                        local u = db.users[o.uid]
                        row.other, row.number, row.shown, row.face, row.nick = u.uid, u.number, u.name, u.picture, o.nick
                    end
                end
                out[#out + 1] = row
            end
        end
        return sorted(out, function() return true end)
    end
    function D.Room(id)
        world.reads = world.reads + 1
        Wait(3)
        if not rooms[id] then
            return nil
        end
        local out = {}
        for _, m in ipairs(members) do
            if m.chat == id then
                local u = db.users[m.uid]
                out[#out + 1] = { uid = m.uid, role = m.role, flags = m.flags, unread = m.unread, read_id = m.read_id, clear_id = m.clear_id, nick = m.nick, quiet = m.quiet, number = u.number, name = u.name, picture = u.picture, seen = u.seen }
            end
        end
        return rooms[id], out
    end
    function D.FindRoom(pair)
        for id, room in pairs(rooms) do
            if room.pair == pair then
                return id
            end
        end
    end
    function D.MakeRoom(room, list)
        Wait(3)
        local id = room.pair and D.FindRoom(room.pair) or room.id
        rooms[id] = rooms[id] or { id = id, kind = room.kind, pair = room.pair, name = room.name, picture = room.picture, last_id = 0 }
        for _, m in ipairs(list) do
            if not member(id, m.uid) then
                members[#members + 1] = { chat = id, uid = m.uid, role = m.role, flags = 0, unread = 0, read_id = 0, clear_id = 0 }
            end
        end
        return id
    end
    function D.AddMembers(chat, uids, since)
        for _, uid in ipairs(uids) do
            members[#members + 1] = { chat = chat, uid = uid, role = 0, flags = 0, unread = 0, read_id = since, clear_id = since }
        end
    end
    function D.DropMember(chat, uid) table.remove(members, select(2, member(chat, uid))) end
    function D.Role(chat, uid, role) member(chat, uid).role = role end
    function D.RoomLook(chat, name, picture) rooms[chat].name, rooms[chat].picture = name, picture end
    function D.Nick(chat, uid, nick) member(chat, uid).nick = nick ~= "" and nick or nil end
    function D.Theme(chat, theme) rooms[chat].theme = theme ~= "" and theme or nil end
    function D.Pins(chat, pins) rooms[chat].pins = pins ~= "" and pins or nil end
    function D.DropRoom(chat) rooms[chat] = nil end
    local plans = world.db.plans
    db.shops = db.shops or {}
    local function copyOf(s, id)
        return { id = id, uid = s.uid, account = s.account, name = s.name, price = s.price or 0, x = s.x, y = s.y, z = s.z, till = s.till }
    end
    function D.CreateShops() end
    function D.Shops(now)
        return sorted(db.shops, function(s) return s.till > now end)
    end
    function D.AddShop(s)
        Wait(5)
        db.shops[#db.shops + 1] = copyOf(s, #db.shops + 1)
        return #db.shops
    end
    function D.SaveShop(s)
        Wait(5)
        db.shops[s.id] = copyOf(s, s.id)
        return 1
    end
    function D.DropShop(id) db.shops[id].till = 0 return 1 end
    function D.WipeShops(uid)
        for _, s in ipairs(db.shops) do
            s.till = s.uid == uid and 0 or s.till
        end
    end
    function D.CleanShops() end
    function D.CreatePlans() end
    function D.Plans(uid, since)
        return sorted(plans, function(p) return (p.chat == 0 and p.owner == uid or p.chat ~= 0 and member(p.chat, uid) ~= nil) and (p.again > 0 or p.at >= since) end)
    end
    function D.Plan(id)
        for i, p in ipairs(plans) do
            if p.id == id then
                return p, i
            end
        end
    end
    function D.CountPlans(chat, uid)
        Wait(5)
        return #sorted(plans, function(p) return p.chat == chat and (not uid or p.owner == uid) end)
    end
    function D.SavePlan(p)
        local copy = {}
        for key, value in pairs(p) do
            copy[key] = value
        end
        D.DropPlan(p.id)
        plans[#plans + 1] = copy
    end
    function D.DropPlan(id)
        local _, i = D.Plan(id)
        if i then
            table.remove(plans, i)
        end
    end
    local function without(gone)
        for i = #plans, 1, -1 do
            if gone(plans[i]) then
                table.remove(plans, i)
            end
        end
    end
    function D.WipePlans(uid) without(function(p) return p.chat == 0 and p.owner == uid end) end
    function D.DropPlans(chat) without(function(p) return p.chat == chat end) end
    function D.DuePlans(now)
        local out = {}
        for i, p in ipairs(sorted(plans, function(p) return p.due and p.due <= now end)) do
            out[i] = setmetatable({}, { __index = p })
        end
        return out
    end
    function D.PlanDue(id, before, due)
        local p = D.Plan(id)
        if world.moves and p then
            p.due, world.moves = world.moves, nil
        end
        if p and p.due == before then
            p.due = due
            return 1
        end
        return 0
    end
    function D.CleanPlans()
        world.cleaned = (world.cleaned or "") .. "plans "
        return 0
    end
    local posts, marked, away = {}, {}, {}
    db.posts, db.marked, db.away = posts, marked, away
    function D.CreateFeed() end
    local function rows(run, key, up, most)
        Wait(3)
        world.reads = world.reads + 1
        local out = {}
        for _, p in pairs(posts) do
            if run(p) then
                local parent = p.parent ~= p.root and posts[p.parent] or nil
                local row = { name = db.users[p.author].name, picture = db.users[p.author].picture, shower_name = (db.users[p.shower] or {}).name, parent_name = parent and db.users[parent.author].name }
                for k, v in pairs(p) do
                    row[k] = v
                end
                --@ The way the driver gives numbers back
                row.id = p.id + 0.0
                out[#out + 1] = row
            end
        end
        table.sort(out, function(a, b) return (a[key] < b[key]) == up and a[key] ~= b[key] end)
        return cut(out, most)
    end
    local function has(list, uid)
        for _, one in ipairs(list) do
            if one == uid then
                return true
            end
        end
        return false
    end
    function D.Feed(before, most) return rows(function(p) return p.open == 1 and p.shown > 0 and p.shown < before end, "shown", false, most) end
    function D.FeedOf(uids, inner, before, most)
        return rows(function(p) return has(uids, p.author) and (p.audience < 2 or has(inner, p.author)) and p.shown > 0 and p.shown < before end, "shown", false, most)
    end
    local following = {}
    local private, requests, close = {}, {}, {}
    db.following, db.requests, db.close = following, requests, close
    function D.IsPrivate(uid) return private[uid] == true end
    function D.SetPrivate(uid, on, more)
        if world.noPrivate then
            return false
        end
        private[uid] = on or nil
        if more then
            more()
        end
        for _, p in pairs(posts) do
            if p.author == uid and p.root == 0 and p.audience == 0 then
                p.open = on and 0 or 1
            end
        end
        return true
    end
    function D.AskFollow(owner, uid, on)
        local id = owner .. ":" .. uid
        if (requests[id] or false) == on then
            return false
        end
        requests[id] = on or nil
        return true
    end
    function D.IsAsked(owner, uid) return requests[owner .. ":" .. uid] == true end
    function D.Asks(uid, after, most)
        local out = {}
        for owner = after + 1, 9 do
            if D.IsAsked(owner, uid) then
                out[#out + 1] = { uid = owner, name = db.users[owner].name, picture = db.users[owner].picture }
            end
        end
        return cut(out, most)
    end
    function D.CountAsks(uid)
        local came, sent = #D.Asks(uid, 0, 99), 0
        for other = 1, 9 do
            sent = sent + (D.IsAsked(uid, other) and 1 or 0)
        end
        return { came = came, sent = sent }
    end
    function D.TakeAsks(uid)
        local out = {}
        for i, one in ipairs(D.Asks(uid, 0, 99)) do
            out[i] = one.uid
            D.AskFollow(one.uid, uid, false)
            D.Follow(one.uid, uid, true)
        end
        return out
    end
    function D.SetClose(owner, uid, on) close[owner .. ":" .. uid] = on or nil end
    function D.Close(owner)
        local out = {}
        for uid = 1, 9 do
            if close[owner .. ":" .. uid] then
                out[#out + 1] = { uid = uid, name = db.users[uid].name, picture = db.users[uid].picture }
            end
        end
        return out
    end
    function D.CloseTo(uid)
        local out = {}
        for owner = 1, 9 do
            out[#out + 1] = close[owner .. ":" .. uid] and { owner = owner } or nil
        end
        return out
    end
    function D.Follow(owner, uid, on)
        if not on then
            close[uid .. ":" .. owner] = nil
        end
        following[owner] = following[owner] or {}
        if (following[owner][uid] or false) == on then
            return false
        end
        following[owner][uid] = on or nil
        return true
    end
    function D.Unfollow(a, b)
        D.Follow(a, b, false)
        D.Follow(b, a, false)
        D.AskFollow(a, b, false)
        D.AskFollow(b, a, false)
    end
    function D.IsFollowed(owner, uid) return (following[owner] or {})[uid] == true end
    function D.FollowCards(uid, followers, after, most)
        local out = {}
        for other = after + 1, 9 do
            if D.IsFollowed(followers and other or uid, followers and uid or other) then
                out[#out + 1] = { uid = other, name = db.users[other].name, picture = db.users[other].picture }
            end
        end
        return cut(out, most)
    end
    function D.Follows(owner) return D.FollowCards(owner, false, 0, 99) end
    function D.PostsOf(uid, level, before, most) return rows(function(p) return p.author == uid and p.root == 0 and p.id < before and (level == 0 and p.open == 1 or level == 1 and p.audience < 2 or level > 1) end, "id", false, most) end
    function D.Answers(root, after, most) return rows(function(p) return p.root == root and p.id > after end, "id", true, most) end
    function D.Post(id) return rows(function(p) return p.id == id end, "id", true, 1)[1] end
    function D.SavePost(p)
        Wait(3)
        posts[p.id] = { id = p.id, author = p.author, root = p.root, parent = p.parent, shown = p.root == 0 and p.id or 0, shower = 0, audience = p.audience, open = p.open and 1 or 0, body = p.body, pictures = p.pictures, likes = 0, reposts = 0, replies = 0 }
        if p.root ~= 0 then
            posts[p.root].replies = posts[p.root].replies + 1
        end
        return true
    end
    function D.DropPost(id, root)
        if not posts[id] then
            return false
        end
        posts[id] = nil
        if root ~= 0 then
            posts[root].replies = posts[root].replies - 1
        end
        for key, p in pairs(posts) do
            if p.root == id then
                posts[key] = nil
            end
        end
        return true
    end
    function D.PostMarks(uid, ids)
        local out = {}
        for _, id in ipairs(ids) do
            for kind = 1, 2 do
                if marked[id .. ":" .. kind .. ":" .. uid] then
                    out[#out + 1] = { post = id, kind = kind }
                end
            end
        end
        return out
    end
    function D.MarkPost(uid, id, kind, on)
        local key = id .. ":" .. kind .. ":" .. uid
        if (marked[key] or false) == on then
            return false
        end
        marked[key] = on or nil
        local count = kind == 1 and "likes" or "reposts"
        posts[id][count] = posts[id][count] + (on and 1 or -1)
        return true
    end
    function D.ShowPost(id, shown, uid, before)
        local p = posts[id]
        if p.shown == 0 or p.shown >= before then
            return false
        end
        p.shown, p.shower = shown, uid
        return true
    end
    function D.Author(uid, audience)
        local u = db.users[uid]
        return u and { name = u.name, about = u.about, picture = u.picture, posts = #rows(function(p) return p.author == uid and p.root == 0 and p.audience <= audience end, "id", false, 999), likes = 0, followers = #D.FollowCards(uid, true, 0, 99), following = #D.Follows(uid) }
    end
    function D.Hide(owner, uid, on) away[owner .. ":" .. uid] = on or nil end
    function D.Hidden(owner)
        local out = {}
        for uid = 1, 9 do
            if away[owner .. ":" .. uid] then
                out[#out + 1] = { uid = uid, blocked = 0 }
            end
            if D.Blocks(owner, uid) then
                out[#out + 1] = { uid = uid, blocked = 1 }
            end
        end
        return out
    end
    function D.HiddenCards(owner)
        local out = {}
        for uid = 1, 9 do
            if away[owner .. ":" .. uid] then
                out[#out + 1] = { uid = uid, name = db.users[uid].name, picture = db.users[uid].picture }
            end
        end
        return out
    end
    function D.WipePosts(uid)
        for id, p in pairs(posts) do
            if p.author == uid then
                posts[id] = nil
            end
        end
    end
    local stories, seen, songs = {}, {}, {}
    db.stories, db.seen, db.songs = stories, seen, songs
    function D.CreateStories() end
    local function tale(run, up)
        Wait(3)
        local out = {}
        for _, one in pairs(stories) do
            if run(one) then
                local row = { name = db.users[one.author].name, picture_of = db.users[one.author].picture }
                for k, v in pairs(one) do
                    row[k] = v
                end
                row.id = one.id + 0.0
                out[#out + 1] = row
            end
        end
        table.sort(out, function(a, b) return (a.id < b.id) == up and a.id ~= b.id end)
        return out
    end
    function D.StoryCity(after, most)
        world.reads = world.reads + 1
        local out, had = {}, {}
        for _, one in ipairs(tale(function(t) return t.open == 1 and t.id > after end, false)) do
            if not had[one.author] then
                had[one.author] = true
                out[#out + 1] = { author = one.author, newest = one.id }
            end
        end
        return cut(out, most)
    end
    function D.StoryBar(uid, after, from, near, inner)
        local out, had = {}, {}
        for _, one in ipairs(tale(function(t)
            return has(from, t.author) and t.id > after and (t.open == 1 or t.audience < 2 and has(near, t.author) or has(inner, t.author))
        end, false)) do
            local row = had[one.author]
            if not row then
                row = { author = one.author, name = one.name, picture = one.picture_of, newest = one.id, fresh = 0, close = 0 }
                had[one.author], out[#out + 1] = row, row
            end
            row.fresh = row.fresh + (seen[math.tointeger(one.id) .. ":" .. uid] and 0 or 1)
            row.close = math.max(row.close, one.audience == 2 and 1 or 0)
        end
        return out
    end
    function D.Stories(author, after, uid)
        local out = tale(function(t) return t.author == author and t.id > after end, true)
        for _, one in ipairs(out) do
            local mark, song = seen[math.tointeger(one.id) .. ":" .. uid], songs[one.song]
            one.seen, one.heart, one.title, one.artist = mark and 1 or 0, mark and mark.heart or 0, song and song.title, song and song.artist
        end
        return out
    end
    function D.Story(id) return tale(function(t) return t.id == id end, true)[1] end
    function D.CountStories(author, after) return #tale(function(t) return t.author == author and t.id > after end, true) end
    function D.SaveStory(t)
        Wait(3)
        stories[t.id] = { id = t.id, author = t.author, audience = t.audience, open = t.open and 1 or 0, picture = t.picture, body = t.body, paper = t.paper, place = t.place, song = t.song and t.song.id or "", start = t.start, clip = t.clip }
        return true
    end
    function D.DropStory(id)
        local there = stories[id] ~= nil
        stories[id] = nil
        return there
    end
    function D.SeeStory(id, uid) seen[id .. ":" .. uid] = seen[id .. ":" .. uid] or { story = id, uid = uid, heart = 0 } end
    function D.HeartStory(id, uid, on)
        D.SeeStory(id, uid)
        local one = seen[id .. ":" .. uid]
        local before = one.heart
        one.heart = on and 1 or 0
        return before ~= one.heart
    end
    function D.CountSeen(ids)
        local out = {}
        for i, id in ipairs(ids) do
            out[i] = { story = id, seen = 0, hearts = 0 }
            for _, one in pairs(seen) do
                if one.story == id then
                    out[i].seen, out[i].hearts = out[i].seen + 1, out[i].hearts + one.heart
                end
            end
        end
        return out
    end
    function D.SeenBy(id, after, most)
        local out = {}
        for uid = after + 1, 9 do
            local one = seen[id .. ":" .. uid]
            out[#out + 1] = one and { uid = uid, name = db.users[uid].name, picture = db.users[uid].picture, heart = one.heart } or nil
        end
        return cut(out, most)
    end
    function D.OpenStories(uid, open)
        return function()
            for _, one in pairs(stories) do
                if one.author == uid and one.audience == 0 then
                    one.open = open and 1 or 0
                end
            end
        end
    end
    function D.Songs(text, most)
        local out = {}
        for _, one in pairs(songs) do
            if not text or (one.title .. one.artist):lower():find(text:lower(), 1, true) then
                out[#out + 1] = one
            end
        end
        table.sort(out, function(a, b) return a.id < b.id end)
        return cut(out, most)
    end
    function D.KeepSongs(list)
        for _, one in ipairs(list) do
            songs[one.id] = { id = one.id, title = one.title, artist = one.artist, seconds = one.seconds, found = os.time() }
        end
    end
    function D.Song(id) return songs[id] end
    function D.WipeStories(uid)
        for id, one in pairs(stories) do
            if one.author == uid then
                stories[id] = nil
            end
        end
    end
    function D.CleanStories()
        world.cleaned = (world.cleaned or "") .. "stories "
        return 0
    end
    function D.OldSongs() return {} end
    local lists = {}
    db.lists = lists
    function D.CreateMusic() end
    function D.Playlists(uid)
        local out = {}
        for id, one in ipairs(lists) do
            if one.owner == uid then
                out[#out + 1] = { id = id + 0.0, name = one.name, songs = #one.songs, cover = one.songs[1] }
            end
        end
        return out
    end
    function D.PlaylistOwner(id) return lists[id] and lists[id].owner end
    function D.PlaylistSongs(id)
        local out = {}
        for i, song in ipairs(lists[id].songs) do
            local one = songs[song]
            out[i] = { id = one.id, title = one.title, artist = one.artist, seconds = one.seconds }
        end
        return out
    end
    function D.CountSongs(id) return #lists[id].songs end
    function D.MakePlaylist(uid, name)
        Wait(3)
        lists[#lists + 1] = { owner = uid, name = name, songs = {} }
        return #lists
    end
    function D.NamePlaylist(id, name) lists[id].name = name end
    function D.DropPlaylist(id) lists[id].owner = 0 end
    function D.TakeSong(id, song)
        for i, one in ipairs(lists[id].songs) do
            if one == song then
                table.remove(lists[id].songs, i)
                return
            end
        end
    end
    function D.AddSong(id, song)
        if has(lists[id].songs, song) then
            return false
        end
        table.insert(lists[id].songs, song)
        return true
    end
    function D.WipeMusic(uid)
        for _, one in ipairs(lists) do
            if one.owner == uid then
                one.owner = 0
            end
        end
    end
    function D.CleanSongs()
        world.cleaned = (world.cleaned or "") .. "songs "
        return 0
    end
    function D.CleanPosts()
        world.cleaned = (world.cleaned or "") .. "posts "
        return 0
    end
    function D.CleanMarks()
        world.cleaned = (world.cleaned or "") .. "marks "
        return 0
    end
    world.db.bills = {}
    function D.CreateBills() end
    function D.SaveBill(b)
        Wait(5)
        local people = {}
        for _, uid in ipairs(b.people) do
            people[uid] = 0
        end
        world.db.bills[b.id] = { id = b.id, chat = b.chat, owner = b.owner, account = b.account, amount = b.amount, note = b.note, closed = 0, people = people, tried = {} }
        return true
    end
    function D.Bills(ids)
        local bills, rows = {}, {}
        for _, id in ipairs(ids) do
            local b = world.db.bills[id]
            bills[#bills + 1] = b
            for uid, state in pairs(b and b.people or {}) do
                --@ The way the driver gives numbers back
                local tried = b.tried[uid] or {}
                rows[#rows + 1] = { bill = id + 0.0, uid = uid, state = state, account = tried.account, tries = (tried.tries or 0) + 0.0 }
            end
        end
        return bills, rows
    end
    function D.BillState(id, uid, state)
        local b = world.db.bills[id]
        if b.people[uid] ~= 1 then
            b.people[uid] = state
        end
    end
    function D.BillFrom(id, uid, account, tries) world.db.bills[id].tried[uid] = { account = account, tries = tries } end
    function D.CloseBill(id) world.db.bills[id].closed = 1 end
    function D.DropBills(chat)
        for id, b in pairs(world.db.bills) do
            if b.chat == chat then
                world.db.bills[id] = nil
            end
        end
    end
    local payers = {}
    world.db.payers = payers
    function D.AddPayer(uid, ref, bill, amount, at)
        for _, p in ipairs(payers) do
            if p.uid == uid and p.ref == ref then
                return 0
            end
        end
        payers[#payers + 1] = { uid = uid, ref = ref, bill = bill, amount = amount, at = at }
        return 1
    end
    function D.Payers(ids)
        local out = {}
        for _, id in ipairs(ids) do
            local sums = {}
            for _, p in ipairs(payers) do
                if p.bill == id and not sums[p.uid] then
                    sums[p.uid] = { bill = id, uid = p.uid, amount = 0 }
                    out[#out + 1] = sums[p.uid]
                end
                if p.bill == id then
                    sums[p.uid].amount = sums[p.uid].amount + p.amount
                end
            end
        end
        return out
    end
    function D.CleanPayers()
        world.cleaned = (world.cleaned or "") .. "payers "
        return 0
    end
    function D.CleanBills()
        world.cleaned = (world.cleaned or "") .. "bills "
        return 0
    end
    function D.Messages(chat, uid, from, to, most)
        return cut(sorted(messages, function(m)
            local hidden = reaction(chat, m.id, uid)
            return m.chat == chat and m.id > from and m.id < to and not (hidden and hidden.kind == 255)
        end), most)
    end
    function D.MessagesOf(chat, ids, since)
        return sorted(messages, function(m)
            for _, id in ipairs(ids) do
                if m.chat == chat and m.id == id and m.id > since then
                    return true
                end
            end
        end)
    end
    function D.Find(chat, since, text)
        return sorted(messages, function(m) return m.chat == chat and m.id > since and m.kind == 1 and m.body:find(text, 1, true) end)
    end
    function D.Reactions(chat, from, to)
        local out = {}
        for _, r in ipairs(reactions) do
            if r.chat == chat and r.message >= from and r.message <= to and r.kind ~= 255 then
                out[#out + 1] = r
            end
        end
        return out
    end
    function D.React(chat, message, uid, kind)
        local row, at = reaction(chat, message, uid)
        if not kind then
            if row then
                table.remove(reactions, at)
            end
            return row and 1 or 0
        end
        if #D.MessagesOf(chat, { message }, 0) == 0 then
            return 0
        end
        if row then
            row.kind = kind
        else
            reactions[#reactions + 1] = { chat = chat, message = message, uid = uid, kind = kind }
        end
        return 1
    end
    function D.Unsend(chat, id, sender)
        local m = D.MessagesOf(chat, { id }, 0)[1]
        if not m or m.sender ~= sender or m.kind < 1 or m.kind > 4 then
            return false
        end
        m.kind, m.body = 0, ""
        return true
    end
    function D.Write(batch)
        world.writes = (world.writes or 0) + 1
        Wait(5)
        if world.refuse then
            return false
        end
        for _, m in ipairs(batch.messages) do
            messages[#messages + 1] = { chat = m.chat, id = m.id, sender = m.sender, kind = m.kind, body = m.body, ref = m.ref }
        end
        for _, r in ipairs(batch.rooms) do
            rooms[r.id].last_id = r.last
        end
        for _, m in ipairs(batch.members) do
            local row = member(m.chat, m.uid)
            if not row then
                error("a member came back")
            end
            row.flags, row.quiet, row.unread, row.read_id, row.clear_id = m.flags, m.quiet, m.unread, m.read, m.clear
        end
        for _, c in ipairs(batch.calls) do
            calls[#calls + 1] = c
        end
        return true
    end
    function D.Block(owner, uid, on) blocks[owner .. ":" .. uid] = on and { owner, uid } or nil end
    function D.Blocks(a, b)
        Wait(3)
        return blocks[a .. ":" .. b] ~= nil, blocks[b .. ":" .. a] ~= nil
    end
    function D.KnownPairs(list)
        Wait(5)
        local out = {}
        for _, pair in ipairs(list) do
            out[pair] = D.FindRoom(pair) and true or nil
        end
        return out
    end
    function D.WhoBlocked(uid, owners)
        local out = {}
        for _, owner in ipairs(owners) do
            out[owner] = blocks[owner .. ":" .. uid] and true or nil
        end
        return out
    end
    function D.Blocked(owner)
        local out = {}
        for _, b in pairs(blocks) do
            if b[1] == owner then
                out[#out + 1] = db.users[b[2]]
            end
        end
        return out
    end
    function D.Calls(uid)
        return sorted(calls, function(c) return c.owner == uid and (world.oldTalk or c.state < 5) end)
    end
    local unsent = {}
    db.unsent = unsent
    function D.CreateStaff() end
    function D.KeepUnsent(chat, id, sender, now)
        local m = D.MessagesOf(chat, { id }, 0)[1]
        if m and m.sender == sender and m.kind > 0 and m.kind < 5 then
            unsent[id] = { kind = m.kind, body = m.body, at = now }
        end
    end
    function D.CleanUnsent()
        world.cleaned = (world.cleaned or "") .. "unsent "
        return 0
    end
    function D.HideCalls(uid, id)
        for _, c in ipairs(calls) do
            c.state = c.owner == uid and c.state < 10 and (not id or c.id == id) and c.state + 10 or c.state
        end
    end
    function D.StaffCards(key, list)
        local out = {}
        for _, value in ipairs(list) do
            out[#out + 1] = by(key, value)
        end
        return out
    end
    --@ Large numbers and sums the way the driver gives them back
    function D.StaffRooms(uid, _, kind)
        local out = {}
        for _, r in ipairs(D.Rooms(uid)) do
            local count, people, u = 0, 0, r.other and db.users[r.other] or {}
            if kind and r.kind ~= kind then goto next end
            for _, x in ipairs(messages) do
                count = count + (x.chat == r.chat and x.kind ~= 5 and 1 or 0)
            end
            for _, m in ipairs(members) do
                people = people + (m.chat == r.chat and 1 or 0)
            end
            out[#out + 1] = { chat = r.chat + 0.0, kind = r.kind, name = r.name, last_id = r.last_id + 0.0, number = u.number, shown = u.name, identifier = u.identifier, messages = count + 0.0, people = people }
            ::next::
        end
        return out
    end
    function D.StaffMessages(chat, before, most)
        local out = {}
        for i, m in ipairs(cut(sorted(messages, function(x) return x.chat == chat and x.id < before end), most)) do
            local was = m.kind == 0 and unsent[m.id] or {}
            out[i] = { id = m.id + 0.0, sender = m.sender, ref = m.ref, kind = m.kind, body = m.body, was = was.kind, said = was.body, unsent = was.at }
        end
        return out
    end
    function D.StaffCalls(uid, before, most)
        local out = {}
        for i, c in ipairs(cut(sorted(calls, function(x) return x.owner == uid and x.id < before end), most)) do
            out[i] = { id = c.id + 0.0, number = c.number, state = c.state, seconds = c.seconds }
        end
        return out
    end
    function D.StaffTalked(uid)
        local of, out = {}, {}
        for _, c in ipairs(sorted(calls, function(x) return x.owner == uid end)) do
            local row = of[c.number]
            if not row then
                row = { number = c.number, calls = 0, seconds = 0.0, last = c.id + 0.0 }
                of[c.number], out[#out + 1] = row, row
            end
            row.calls, row.seconds = row.calls + 1, row.seconds + c.seconds
        end
        return out
    end
    function D.StaffCallers(ids)
        local out = {}
        for _, id in ipairs(ids) do
            for _, c in ipairs(calls) do
                if c.id == id and c.state % 10 == 1 then
                    out[#out + 1] = { id = id + 0.0, owner = c.owner }
                end
            end
        end
        return out
    end
    function D.DropCall(uid, id)
        for i = #calls, 1, -1 do
            if calls[i].owner == uid and (not id or calls[i].id == id) then
                table.remove(calls, i)
            end
        end
    end
    function D.SeeCalls(uid)
        for _, c in ipairs(calls) do
            c.state = c.owner == uid and c.state == 3 and 4 or c.state
        end
    end
    function D.WipeTalk(uid, keep)
        for _, m in ipairs(members) do
            if m.uid == uid then
                m.clear_id, m.unread = rooms[m.chat].last_id, 0
            end
        end
        if keep then
            D.HideCalls(uid)
        else
            D.DropCall(uid)
        end
        return true
    end
    function D.Clean(what)
        world.cleaned = (world.cleaned or "") .. what .. " "
        return 0
    end
    local desk, writers, work = {}, {}, {}
    db.desk, db.writers, db.work = desk, writers, work
    function D.CreateRequests()
        if world.before then
            world.before(db)
        end
    end
    function D.AddRequest(r)
        Wait(3)
        desk[r.id] = { id = r.id, chat = r.chat, uid = r.uid, service = r.service, state = 1, taker = 0, hidden = r.hidden and 1 or 0, x = r.x, y = r.y, z = r.z, closed = 0 }
        return true
    end
    function D.SaveRequest(r)
        Wait(3)
        local row = desk[r.id]
        row.state, row.taker, row.hidden, row.x, row.y, row.z, row.closed = r.state, r.taker or 0, r.hidden and 1 or 0, r.x, r.y, r.z, r.closed or 0
    end
    function D.Requests()
        local out = {}
        for _, r in pairs(desk) do
            if r.state < 3 then
                local u, t, row = db.users[r.uid], db.users[r.taker], {}
                for k, v in pairs(r) do
                    row[k] = v
                end
                row.id, row.number, row.name, row.takerName = r.id + 0.0, u.number, u.name, t and t.name
                out[#out + 1] = row
            end
        end
        return out
    end
    function D.RequestTalk(chat, from, before, most)
        Wait(3)
        local out = {}
        for i, m in ipairs(cut(sorted(messages, function(x) return x.chat == chat and x.id > from and x.id < before end), most)) do
            local w = db.users[writers[m.id] or 0]
            out[i] = { id = m.id + 0.0, sender = m.sender, kind = m.kind, body = m.body, writer = writers[m.id], name = w and (w.name or "Player " .. w.uid) }
        end
        return out
    end
    function D.RequestNames(chat, from, to)
        local out = {}
        for _, m in ipairs(sorted(messages, function(x) return x.chat == chat and x.id >= from and x.id <= to and writers[x.id] ~= nil end)) do
            out[#out + 1] = { id = m.id, name = "Player " .. writers[m.id] }
        end
        return out
    end
    function D.RequestWriter(_, id, uid) writers[id] = uid end
    function D.CleanRequests(what, before)
        world.cleaned = (world.cleaned or "") .. "desk-" .. what .. " "
        world.oldest = before
        return 0
    end
    function D.Work(uid)
        Wait(3)
        return work[uid]
    end
    function D.SaveWork(uid, data) work[uid] = data end
end

--@ A database of tables in place of the queries, with the same answers
local function database()
    local users, contacts, notes, media = {}, {}, {}, {}
    world.db = { users = users, contacts = contacts, notes = notes, media = media, plans = {} }
    local function by(key, value)
        for _, row in ipairs(users) do
            if row[key] == value then
                return row
            end
        end
    end
    local D = {}
    function D.Create() end
    function D.People(list)
        world.reads = world.reads + 1
        local out = {}
        for _, identifier in ipairs(list) do
            out[#out + 1] = by("identifier", identifier)
        end
        return out
    end
    function D.AddPerson(identifier, number)
        if by("identifier", identifier) or by("number", number) then
            return nil
        end
        users[#users + 1] = { uid = #users + 1, identifier = identifier, number = number, named = 0, code_size = 0 }
        Wait(5)
        return #users
    end
    function D.Open(uid) return users[uid] end
    function D.Who(number) return (by("number", number) or {}).identifier end
    function D.NumberOf(identifier) return (by("identifier", identifier) or {}).number end
    function D.SetNumber(identifier, number)
        local row = by("identifier", identifier)
        if not row or by("number", number) then
            return false
        end
        row.number = number
        return true
    end
    function D.Settings(uid, text) users[uid].settings = text end
    function D.Profile(uid, name, about, picture, named)
        local row = users[uid]
        row.name, row.about, row.picture, row.named = name, about, picture, named
    end
    function D.SetCode(uid, code) users[uid].code, users[uid].code_size = code, code and #code or 0 end
    function D.CheckCode(uid, code)
        Wait(20)
        return users[uid].code == code
    end
    function D.Contacts(uid)
        local out = {}
        for number, c in pairs(contacts[uid] or {}) do
            local u = by("number", number) or {}
            out[#out + 1] = { number = number, name = c.name, note = c.note, picture = c.picture, flags = c.flags, shown = u.name, about = u.about, face = u.picture }
        end
        return out
    end
    function D.CountContacts(uid, number, before)
        local own = contacts[uid] or {}
        local all = #D.Contacts(uid)
        Wait(5)
        return all, (own[number] or own[before]) ~= nil
    end
    function D.SaveContact(uid, c) contacts[uid] = contacts[uid] or {} contacts[uid][c.number] = c end
    function D.DropContact(uid, number) (contacts[uid] or {})[number] = nil end
    function D.Card(number) return by("number", number) end
    function D.Notes(uid)
        local out = {}
        for _, n in pairs(notes[uid] or {}) do
            out[#out + 1] = n
        end
        return out
    end
    function D.CountNotes(uid, id)
        local all = #D.Notes(uid)
        Wait(5)
        return all, (notes[uid] or {})[id] ~= nil
    end
    function D.SaveNote(uid, n) notes[uid] = notes[uid] or {} notes[uid][n.id] = n end
    function D.DropNote(uid, id) (notes[uid] or {})[id] = nil end
    function D.Pictures(uid)
        local out = {}
        for _, m in pairs(media) do
            if m.owner == uid then
                out[#out + 1] = m
            end
        end
        return out
    end
    function D.CountPictures(uid) return #D.Pictures(uid), #D.Pictures(uid) end
    function D.AddPicture(uid, p)
        p.owner = uid
        world.db.lastMedia = (world.db.lastMedia or 6) + 1
        p.id = p.id or world.db.lastMedia
        media[p.name] = p
        return p.id
    end
    function D.OwnsPicture(uid, name)
        local m = media[name]
        return m and (not uid or m.owner == uid) and m.owner or nil
    end
    function D.PictureSize(uid, name) return D.OwnsPicture(uid, name) and { width = media[name].width, height = media[name].height } or nil end
    local albums, inside, trash, left = {}, {}, {}, {}
    world.db.albums, world.db.inside, world.db.trash, world.db.left = albums, inside, trash, left
    function D.DropPicture(_, name)
        left[name] = media[name] and true or left[name]
        media[name] = nil
        return true
    end
    function D.CreateAlbums() end
    function D.Leave(names)
        for _, name in ipairs(names) do
            left[name] = true
        end
        return #names
    end
    function D.Leftovers(after, most)
        local out = {}
        for name in pairs(left) do
            if name > after then
                out[#out + 1] = { name = name }
            end
        end
        table.sort(out, function(a, b) return a.name < b.name end)
        return { table.unpack(out, 1, math.min(most, #out)) }
    end
    function D.DropLeftover(name, used)
        local needed = media[name] ~= nil
        for _, m in pairs(trash) do
            needed = needed or m.hidden == name and m.name ~= name
        end
        if used and not needed then
            return 0
        end
        left[name] = nil
        return 1
    end
    function D.FileUse(name)
        Wait(2)
        if media[name] then
            return true
        end
        for _, m in pairs(trash) do
            if m.hidden == name then
                return m.name ~= name or { id = m.id, name = name }
            end
        end
    end
    function D.HidePicture(id, name, hidden)
        local m = trash[id]
        if not m or m.hidden ~= name then
            return false
        end
        m.hidden = hidden
        return true
    end
    function D.Albums(uid)
        local out = {}
        for id, a in pairs(albums) do
            if a.owner == uid then
                out[#out + 1] = { id = id, name = a.name }
            end
        end
        table.sort(out, function(a, b) return a.id < b.id end)
        return out
    end
    function D.AlbumMedia(uid)
        local out = {}
        for _, row in ipairs(inside) do
            local there
            for _, m in pairs(media) do
                there = there or m.id == row.media and m.owner == uid
            end
            if row.owner == uid and there then
                out[#out + 1] = { album = row.album, media = row.media }
            end
        end
        return out
    end
    function D.AddAlbum(uid, name) albums[#albums + 1] = { owner = uid, name = name } return #albums end
    function D.NameAlbum(uid, id, name) if albums[id].owner == uid then albums[id].name = name end return 1 end
    local function unfill(run)
        for i = #inside, 1, -1 do
            if run(inside[i]) then
                table.remove(inside, i)
            end
        end
    end
    function D.DropAlbum(uid, id)
        unfill(function(r) return r.owner == uid and r.album == id end)
        if albums[id] and albums[id].owner == uid then
            albums[id] = { owner = 0 }
        end
        return true
    end
    function D.FillAlbum(uid, album, ids, on)
        for _, id in ipairs(ids) do
            unfill(function(r) return r.owner == uid and r.album == album and r.media == id end)
            for _, m in pairs(media) do
                if on and m.id == id and m.owner == uid then
                    inside[#inside + 1] = { owner = uid, album = album, media = id }
                end
            end
        end
        return #ids
    end
    function D.Picture(uid, name) return media[name] and media[name].owner == uid and media[name] or nil end
    function D.PictureBytes(uid)
        local sum = 0
        for _, list in ipairs({ media, trash }) do
            for _, m in pairs(list) do
                sum = sum + (m.owner == uid and m.bytes or 0)
            end
        end
        return sum
    end
    function D.Trash(uid)
        local out = {}
        for _, m in pairs(trash) do
            if m.owner == uid then
                out[#out + 1] = m
            end
        end
        table.sort(out, function(a, b) return a.gone > b.gone or a.gone == b.gone and a.id > b.id end)
        return out
    end
    function D.TrashPicture(uid, name, now)
        local m = D.Picture(uid, name)
        if m then
            media[name], left[name] = nil, true
            trash[m.id] = { id = m.id, owner = uid, name = name, hidden = name, bytes = m.bytes, width = m.width, height = m.height, created = m.created, gone = now }
        end
        return true
    end
    function D.UntrashPicture(uid, id)
        local m = trash[id]
        if m and m.owner == uid then
            trash[id], left[m.hidden] = nil, true
            media[m.name] = { id = id, owner = uid, name = m.name, bytes = m.bytes, width = m.width, height = m.height, created = m.created }
        end
        return true
    end
    function D.TrashOf(name)
        for _, m in pairs(trash) do
            if m.name == name then
                return m
            end
        end
    end
    function D.OldTrash(before, most)
        local out = {}
        for _, m in pairs(trash) do
            if m.gone < before and #out < most then
                out[#out + 1] = m
            end
        end
        return out
    end
    function D.DropTrash(ids)
        for _, id in ipairs(ids) do
            if trash[id] then
                left[trash[id].hidden] = true
            end
            trash[id] = nil
            unfill(function(r) return r.media == id end)
        end
        return true
    end
    function D.WipeAlbums(uid)
        local rows = D.Trash(uid)
        for _, m in ipairs(rows) do
            trash[m.id], left[m.hidden] = nil, true
        end
        unfill(function(r) return r.owner == uid end)
        for _, a in pairs(albums) do
            a.owner = a.owner == uid and 0 or a.owner
        end
        return true
    end
    function D.Wipe(uid)
        local rows = D.Pictures(uid)
        for _, m in ipairs(rows) do
            media[m.name], left[m.name] = nil, true
        end
        contacts[uid], notes[uid] = nil, nil
        users[uid].settings, users[uid].picture, users[uid].code, users[uid].code_size = nil, nil, nil, 0
        return true
    end
    talk(D, by)
    for name, fn in pairs(D) do
        Config["Database" .. name] = function(...)
            if world.dbDown and name ~= "Create" then
                error("no database")
            end
            return fn(...)
        end
    end
end

--@ A bank with an account for each character, all it is asked for is in world.bank.asked
local function fakeBank()
    local bank = { on = true, asked = {}, refs = {}, money = { ["char:one"] = 5000, ["char:2"] = 100 } }
    local numbers = { ["char:one"] = "1000000001", ["char:2"] = "1000000002", ["char:3"] = "1000000003" }
    world.bank = bank
    local function find(to)
        if type(to) == "table" and to.sign then
            if to.sign ~= bank.shop then
                return
            end
            to = numbers["char:2"]
        end
        for identifier, number in pairs(numbers) do
            if type(to) == "table" and to.identifier == identifier or to == number then
                return identifier, number
            end
        end
    end
    Config.BankReady = function() return bank.on end
    Config.BankSign = function() return "$", bank.wrapping, "###" end
    Config.BankLook = function(id)
        local identifier = world.players[id].identifier
        local out = { accounts = { { number = numbers[identifier], label = "Main", color = "#0aaffb", balance = bank.money[identifier] } }, recent = {}, sign = "$", format = "###", note = 60 }
        for name, value in pairs(bank.has or {}) do
            out[name] = value
        end
        return out
    end
    Config.BankHistory = function(id, number, before, count)
        local identifier = world.players[id].identifier
        bank.asked[#bank.asked + 1] = { "past", number, before or false, count }
        if numbers[identifier] ~= number then
            return false, "not_yours"
        end
        return { { id = 7, at = 1, kind = "transfer", amount = -5, after = 10, number = 1000000002 } }
    end
    Config.BankWho = function(_, _, to, amount)
        local identifier, number = find(to)
        if not identifier then
            return nil, type(to) == "table" and to.sign and "too_far" or "bad_number"
        end
        return { number = number, person = identifier, own = false, fee = amount and 3 or 0 }
    end
    Config.BankPay = function(id, from, to, amount, note, ref)
        Wait(50)
        bank.asked[#bank.asked + 1] = { "pay", from, amount, note or false, ref }
        if bank.why then
            return false, bank.why, bank.extra
        end
        if bank.lost then
            bank.lost = nil
            return false, "database"
        end
        if bank.refs[ref] then
            return true, bank.refs[ref], false, 3
        end
        local payer, target = world.players[id].identifier, find(to)
        if not target then
            return false, "too_far"
        end
        if bank.money[payer] < amount then
            return false, "no_money"
        end
        bank.money[payer] = bank.money[payer] - amount
        bank.money[target] = bank.money[target] + amount
        bank.refs[ref] = 100 + #bank.asked
        return true, bank.refs[ref], false, 3
    end
    Config.BankWatch = function(change) bank.change = change end
    Config.BankShop = function() return bank.shop and { place = bank.shop, label = "Shop", person = "Two", amount = bank.price } or nil end

    bank.envelopes, bank.wraps, bank.repeats = {}, {}, {}
    Config.BankWrap = function(id, from, amount, what)
        Wait(20)
        bank.asked[#bank.asked + 1] = { "wrap", from, amount, what.ref }
        if bank.why then
            return false, bank.why, bank.extra
        end
        if not bank.wraps[what.ref] then
            local payer = world.players[id].identifier
            bank.money[payer] = bank.money[payer] - amount
            bank.wraps[what.ref] = 700 + #bank.asked
            bank.envelopes[bank.wraps[what.ref]] = { state = "open", left = what.shares, shares = what.shares, amount = amount, random = what.random, wish = what.wish, design = what.design, till = 99, by = id, people = {} }
        end
        if bank.lost then
            bank.lost = nil
            return false, "database"
        end
        return true, bank.wraps[what.ref], bank.slow, 0
    end
    Config.BankOpen = function(id, number)
        Wait(20)
        local e = bank.envelopes[number]
        for _, p in ipairs(e.people) do
            if p.by == id then
                return true, p.amount, true
            end
        end
        if e.by == id then
            return false, "envelope_own"
        end
        if e.left == 0 then
            return false, "envelope_empty"
        end
        e.left = e.left - 1
        e.state = e.left == 0 and "empty" or "open"
        e.people[#e.people + 1] = { by = id, person = "P" .. id, amount = e.amount // e.shares, at = 5 }
        return true, e.amount // e.shares, false
    end
    Config.BankEnvelope = function(id, number)
        local e = bank.envelopes[number]
        if not e or bank.blind or bank.unread then
            return nil, bank.unread
        end
        local out, people = {}, {}
        for name, value in pairs(e) do
            out[name] = value
        end
        for i, p in ipairs(e.people) do
            people[i] = { person = p.person, amount = p.amount, at = p.at, me = p.by == id or nil }
            out.mine = p.by == id and p.amount or out.mine
        end
        out.people, out.own = people, e.by == id
        return out
    end
    Config.BankRepeat = function(id, from, to, amount, what)
        bank.asked[#bank.asked + 1] = { "repeat", from, type(to) == "table" and to.identifier or to, amount, what.every, what.times, what.note or false }
        if bank.why then
            return false, bank.why, bank.extra
        end
        bank.repeats[#bank.repeats + 1] = { id = 40 + #bank.repeats, amount = amount, number = 1000000002, person = "Two", mine = true, every = what.every, due = 77 }
        return true, bank.repeats[#bank.repeats].id, nil, 77
    end
    Config.BankRepeats = function(id, number)
        if numbers[world.players[id].identifier] ~= number then
            return false, "not_yours"
        end
        return bank.repeats
    end
    Config.BankRepeatStop = function(_, id)
        if id ~= 40 then
            return false, "schedule_gone"
        end
        bank.repeats = {}
        return true
    end
    Config.BankAnswer = function(_, id, yes)
        bank.asked[#bank.asked + 1] = { "answer", id, yes }
        if bank.why then
            return false, bank.why, bank.extra
        end
        return true, id
    end
end

--@ Bills by number. Whoever pays one is in payers, so a refund can be checked
local function fakeBilling()
    local billing = { on = true, asked = {}, refs = {}, bills = {}, info = { pay = true, part = true, all = true, history = true, others = true, sign = "$" } }
    world.billing = billing
    function billing.add(id, player, amount, more)
        local bill = { id = id, kind = "fine", state = "open", amount = amount, owed = amount, left = 600, created = 1000 + id, label = "Police", issuer = "Officer", reasons = { { label = "Speeding", amount = amount } }, player = player }
        for name, value in pairs(more or {}) do
            bill[name] = value
        end
        billing.bills[id] = bill
        return bill
    end
    Config.BillingReady = function() return billing.on end
    Config.BillingInfo = function() return billing.info end
    Config.BillingBill = function(id) return billing.bills[id] end
    Config.BillingBills = function(playerId, closed)
        billing.asked[#billing.asked + 1] = { "bills", closed and closed.before or false }
        local out = {}
        for _, bill in pairs(billing.bills) do
            local over = bill.state ~= "open" and bill.state ~= "asked"
            if bill.player == world.players[playerId].identifier and over == (closed ~= nil) then
                out[#out + 1] = bill
            end
        end
        table.sort(out, function(a, b) return a.id > b.id end)
        return out
    end
    Config.BillingSources = function() return { { id = "money", balance = 50 }, { id = "bank", balance = 900 }, { id = "77", name = "Savings", balance = 5 } } end
    local function pay(playerId, id, amount, from, ref)
        Wait(20)
        billing.asked[#billing.asked + 1] = { "pay", playerId, id or false, amount or false, from, ref }
        if billing.why then
            return false, billing.why
        end
        local sum = 0
        for number, bill in pairs(billing.bills) do
            if (not id or number == id) and bill.state == "open" then
                local part = math.min(amount or bill.owed, bill.owed)
                bill.owed, sum = bill.owed - part, sum + part
                bill.state = bill.owed == 0 and "paid" or "open"
            end
        end
        if sum == 0 then
            return false, "bill_over"
        end
        return true, sum
    end
    Config.BillingPay = pay
    Config.BillingPayFor = function(playerId, ...)
        billing.asked[#billing.asked + 1] = { "for", playerId }
        return pay(playerId, ...)
    end
    Config.BillingAnswer = function(_, id, yes)
        local bill = billing.bills[id]
        if not bill or bill.state ~= "asked" then
            return false, "bill_gone"
        end
        bill.state = yes and "open" or "declined"
        return true
    end
    Config.BillingWatch = function(changed) billing.changed = changed end
end

--@ A job script with cases for the police, there when a test sets world.cases. Every call is written down
local function fakeCases()
    local real = Config.CasesWatch
    Config.CasesWatch = function(watch)
        world.watch = watch
        real(watch)
    end
    local function there(what, ...)
        Wait(5)
        local C = world.cases
        if C then
            C.asked[#C.asked + 1] = { what, ... }
        end
        return C
    end
    Config.Cases = {
        police = {
            resource = "raven_police",
            open = function(r)
                local C = there("open", r.ref)
                if not C then
                    return nil
                end
                C.last = r
                if not r.coords then
                    return nil
                end
                C.refs[r.ref] = C.refs[r.ref] or C.same or #C.asked + 70
                return C.refs[r.ref], C.crew, { "caught", "nobody" }, C.seen
            end,
            take = function(case, id)
                local C = there("take", case, id)
                if not C then
                    return false, "gone"
                elseif C.no then
                    return false, C.no
                end
                world.watch("police", "taken", case, id)
                return true
            end,
            leave = function(case, id)
                if there("leave", case, id) then
                    world.watch("police", "left", case, id)
                end
            end,
            close = function(case, id, how)
                if not there("close", case, id, how) then
                    return false, "gone"
                end
                world.watch("police", "closed", case)
                return true
            end,
        },
    }
end

local function run(manifest, block)
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_phone/" .. path)
        end
        if path == "config/config.database.requests.lua" then
            database()
        elseif path == "config/functions/config.framework.server.lua" and world.oldFramework then
            Config.FrameworkHasJobs, Config.FrameworkWorks = nil, nil
        elseif path == "config/functions/config.cases.server.lua" then
            fakeCases()
        elseif path == "config/functions/config.voice.server.lua" then
            world.voice = {}
            Config.VoiceReady = function() return true end
            Config.VoiceStart = function(id, channel) world.voice[id] = channel end
            Config.VoiceStop = function(id) world.voice[id] = nil end
        elseif path == "config/functions/config.bank.server.lua" then
            fakeBank()
        elseif path == "config/functions/config.billing.server.lua" then
            fakeBilling()
        elseif path == "config/functions/config.music.server.lua" then
            world.music = { key = true, searches = 0, abouts = 0, found = {}, about = { title = "Night drive", artist = "The Harbour" } }
            Config.MusicSearches = function() return world.music.key end
            Config.MusicSearch = function()
                Wait(5)
                world.music.searches = world.music.searches + 1
                return world.music.found, world.music.why
            end
            Config.MusicAbout = function()
                Wait(5)
                world.music.abouts = world.music.abouts + 1
                return world.music.about
            end
        end
    end
end

local function start(before)
    world = {
        time = 100000, handlers = {}, sent = {}, logs = {}, api = {}, threads = {}, console = {}, commands = {}, dead = {}, guarded = {}, texts = {}, usable = {},
        files = {}, web = {}, asked = {}, net = {}, state = {}, reads = 0,
        players = {
            [1] = { identifier = "char:one", items = { tool_phone = 1 }, job = { name = "taxi", grade = 1 } },
            [2] = { identifier = "char:two", items = {}, job = { name = "none", grade = 0 } },
        },
    }
    for _, name in ipairs({ "Config", "PhoneText", "PhoneNumber", "PhoneSettings", "PhoneApps", "PhonePicture", "PhoneSecret", "PhonePeople", "PhonePictures", "PhoneServerApps", "PhoneChat", "PhoneCall", "PhoneQuota", "PhoneUse", "PhoneOutbox", "PhoneChats", "PhoneCalls", "PhonePlan", "PhonePlans", "PhoneAround", "PhoneBank", "PhoneMoney", "PhoneBills", "PhoneOrders", "PhoneEnvelopes", "PhoneShare", "PhonePost", "PhoneFeed", "PhoneSong", "PhoneCircle", "PhoneMusic", "PhonePlaylists", "PhoneStories", "PhoneShop", "PhoneShops", "PhoneDue", "PhoneCards", "PhoneBilling", "PhoneAlbums", "PhoneSign", "PhoneRequest", "PhoneRequests", "PhoneWork", "PhoneWorkNotices" }) do
        _G[name] = nil
    end
    local manifest = __read("raven_phone/fxmanifest.lua")
    run(manifest, "shared_scripts")
    world.chatIsOff = not Config.Features.billingChat
    Config.Features.billingChat = true
    if before then
        before()
    end
    run(manifest, "server_scripts")
    pass(1000)
end

local function fire(id, name, ...)
    pass(1000)
    world.net[name][2](id, ...)
    pass(20000)
end

local function last(name, id)
    for i = #world.sent, 1, -1 do
        if world.sent[i][1] == name and (not id or world.sent[i][2] == id) then
            return world.sent[i]
        end
    end
end

local function key(value)
    return type(value) == "number" and RavenNotice.new(Config.Locale).key(value) or value
end

--@ What the page gets for a request: the value and why
local function ask(id, name, what, ...)
    world.sent = {}
    fire(id, name, 5, what, ...)
    local answer = last("answer", id)
    if not answer then
        return "silent"
    end
    return answer[4], key(answer[5])
end

local function request(method, path, body, headers)
    local got = {}
    headers = headers or body and { ["Content-Length"] = tostring(#body) }
    world.http({ method = method, path = path, headers = headers or {}, setDataHandler = function(fn) fn(body) end },
        { writeHead = function(status, h) got.status, got.headers = status, h end, send = function(text) got.body = text end })
    pass(100)
    return got
end

test("a_phone_opens_with_the_item_and_gets_one_number_for_ever", function()
    start()
    fire(1, "open", true, 1, false, true)
    local opened = last("open", 1)
    eq({ opened[3], opened[4], #opened[5].number, opened[5].name }, { true, 1, 10, "Player 1" })
    eq(world.state[1], 1)
    eq(world.api.getNumber(1), opened[5].number)
    eq(world.api.getNumber("char:one"), opened[5].number)
    eq({ world.api.getPlayer(opened[5].number) }, { 1, "char:one" })
    eq(world.api.isOpen(1), true)
    fire(1, "open", false, 1, true)
    eq({ world.api.isOpen(1), world.state[1] }, { false, 17 })
    fire(1, "open", false, 1, false)
    eq(world.state[1], nil)
    fire(1, "open", true, 1, false, false)
    eq(last("open", 1)[5], nil)
end)

test("no_item_dead_or_cuffed_keeps_the_phone_away_and_says_why", function()
    start()
    fire(2, "open", true, 1, false, true)
    eq({ last("open", 2)[3], key(last("open", 2)[4]) }, { false, "no_phone" })
    world.dead[1] = true
    fire(1, "open", true, 1, false, true)
    eq({ last("open", 1)[3], key(last("open", 1)[4]) }, { false, "dead" })
    world.dead[1] = nil
    world.guarded[1] = true
    fire(1, "open", true, 1, false, true)
    eq(key(last("open", 1)[4]), "guarded")
    eq({ ask(1, "self", "contacts") }, { false, "guarded" })
    eq(world.state[1], nil)
end)

test("a_hook_can_say_no_with_its_own_words", function()
    start()
    Config.Hooks.CanOpen = function() return false, "Not in here" end
    fire(1, "open", true, 1, false, true)
    eq({ last("open", 1)[3], last("open", 1)[4] }, { false, "Not in here" })
end)

test("many_players_at_once_are_read_in_one_query", function()
    start(function()
        for i = 3, 80 do
            world.players[i] = { identifier = "char:" .. i, items = { tool_phone = 1 } }
        end
    end)
    eq(world.reads, 1)
end)

test("a_broken_database_is_said_and_the_next_try_works", function()
    start()
    world.dbDown = true
    fire(1, "open", true, 1, false, true)
    eq(key(last("open", 1)[4]), "failed")
    world.dbDown = false
    fire(1, "open", true, 1, false, true)
    eq(last("open", 1)[3], true)
    world.dbDown = true
    eq({ ask(1, "self", "note", 1, "a", "b", 0, true) }, { false, "failed" })
end)

test("contacts_are_checked_and_show_the_card_of_the_other", function()
    start()
    world.players[2].items.tool_phone = 1
    local other = world.api.getNumber(2) or (pass(1000) and nil) or world.api.getNumber(2)
    ask(2, "self", "profile", "Mint", "Taxi driver", false)
    eq(ask(1, "self", "contact", other, "My driver", "", false, 1, false), { "Mint", "Taxi driver", false })
    eq(ask(1, "self", "contacts"), { { other, "My driver", "", false, 1, "Mint", "Taxi driver", false } })
    eq({ ask(1, "self", "contact", "abc", "x", "", false, 0, false) }, { false, "number_bad" })
    eq({ ask(1, "self", "contact", "0812345678", "", "", false, 0, false) }, { false, "contact_name" })
    eq({ ask(1, "self", "contact", "0812345678", "x", "", "k3f0x9a2m7qd", 0, false) }, { false, "picture_gone" })
    ask(1, "self", "contact", "0812345678", "Moved", "", false, 9, other)
    eq(ask(1, "self", "contacts"), { { "0812345678", "Moved", "", false, 0, false, false, false } })
    Config.Limits.contacts = 1
    eq({ ask(1, "self", "contact", "0812345679", "x", "", false, 0, false) }, { false, "contacts_full" })
end)

test("the_limits_hold_whatever_the_page_says", function()
    start()
    fire(1, "open", true, 1, false, true)
    Config.Limits.notes, Config.Limits.contacts = 2, 2
    for i = 1, 5 do
        world.net.self[2](1, i, "note", i, "a", "b", 0, false)
        world.net.self[2](1, i, "contact", "081234567" .. i, "x", "", false, 0, "0899999999")
    end
    pass(5000)
    eq(#Config.DatabaseNotes(1), 2)
    eq(#Config.DatabaseContacts(1), 2)
    eq({ ask(1, "self", "note", 9, "a", "b", 0) }, { false, "notes_full" })
    eq(type(ask(1, "self", "note", 1, "again", "b", 0)), "number")
    eq(type(ask(1, "self", "contact", "0812345679", "moved", "", false, 0, "0812345671")), "table")
    eq({ #Config.DatabaseContacts(1), ask(1, "self", "contact", "0812345671", "x", "", false, 0, "0812345675") }, { 2, false, "contacts_full" })
end)

test("the_light_alone_asks_the_same_as_the_phone", function()
    start()
    world.guarded[1] = true
    fire(1, "open", false, 1, true)
    eq(world.state[1], nil)
    world.guarded[1] = nil
    fire(1, "open", false, 1, true)
    eq(world.state[1], 17)
    Config.Hooks.CanOpen = function() return false end
    fire(1, "open", false, 1, true)
    eq(world.state[1], nil)
end)

test("a_name_changes_once_a_day_and_the_picture_always", function()
    start()
    eq(ask(1, "self", "profile", "Fern", "", false), 0)
    eq(type(ask(1, "self", "profile", "Fern B", "", false)), "number")
    eq({ ask(1, "self", "profile", "Fern C", "", false) }, { false, "name_wait" })
    eq(type(ask(1, "self", "profile", "Fern B", "Hello", false)), "number")
    eq({ ask(1, "self", "profile", "", "", false) }, { false, "name_bad" })
end)

test("the_passcode_is_checked_here_and_wrong_tries_wait", function()
    start()
    fire(1, "open", true, 1, false, true)
    eq({ ask(1, "self", "passcode", false, "12") }, { false, "code_wrong" })
    eq(ask(1, "self", "passcode", false, "1234"), true)
    eq({ ask(1, "self", "passcode", false, false) }, { false, "code_wrong" })
    eq(ask(1, "self", "unlock", "1234"), { true })
    for _ = 1, 4 do
        eq(ask(1, "self", "unlock", "0000"), { false, 0 })
    end
    eq(ask(1, "self", "unlock", "0000"), { false, 60 })
    eq(ask(1, "self", "unlock", "1234")[1], false)
    pass(60000)
    eq(ask(1, "self", "unlock", "1234"), { true })
    eq(ask(1, "self", "passcode", "1234", false), true)
    eq(ask(1, "self", "unlock", "x"), { true })
end)

test("many_wrong_passcodes_at_once_are_counted_one_by_one", function()
    start()
    fire(1, "open", true, 1, false, true)
    ask(1, "self", "passcode", false, "1234")
    pass(5000)
    Config.Passcode.tries = 3
    world.sent = {}
    for i = 1, 6 do
        world.net.self[2](1, i, "unlock", i == 6 and "1234" or "000" .. i)
    end
    pass(3000)
    local opened, waits = 0, 0
    for _, m in ipairs(world.sent) do
        if m[1] == "answer" then
            opened, waits = opened + (m[4][1] and 1 or 0), waits + (m[4][2] == Config.Passcode.wait and 1 or 0)
        end
    end
    eq({ opened, waits > 0 }, { 0, true })
end)

test("two_new_names_at_once_are_one_change", function()
    start()
    ask(1, "self", "profile", "Fern", "", false)
    pass(5000)
    Config.Hooks.WillChangeProfile = function() Wait(50) return true end
    world.net.self[2](1, 1, "profile", "Fern B", "", false)
    world.net.self[2](1, 2, "profile", "Fern C", "", false)
    pass(3000)
    eq(world.db.users[1].name, "Fern B")
end)

test("an_app_that_is_refused_leaves_the_old_one", function()
    start()
    world.invoking = "my_taxi"
    local page = function() return { rows = {} } end
    eq(world.api.addApp({ id = "taxi", label = "Taxi", page = page }), true)
    eq(world.api.addApp({ id = "taxi", page = page }), false)
    eq(type(ask(1, "app", "page", "taxi")), "table")
    Config.Store.most = 1
    eq(world.api.addApp({ id = "taxi", label = "Taxi 2", page = page }), true)
    eq(last("apps")[3][1].label, "Taxi 2")
end)

test("settings_are_cleaned_before_they_are_saved", function()
    start()
    fire(1, "open", true, 1, false, true)
    world.texts[1] = { theme = "light", evil = ("x"):rep(5000) }
    eq(ask(1, "self", "settings", "#1"), true)
    local saved = world.texts[tonumber(world.db.users[1].settings:sub(2))]
    eq({ saved.theme, saved.evil }, { "light", nil })
    eq({ ask(1, "self", "settings", "nonsense") }, { false, "failed" })
end)

test("a_link_becomes_a_picture_of_the_server_and_the_link_is_gone", function()
    start()
    fire(1, "open", true, 1, false, true)
    local url = "https://cdn.discordapp.com/attachments/1/2/cat.png?ex=" .. ("f"):rep(200)
    world.web[url] = { 200, lossy(3000, 2000) }
    local token = ask(1, "picture", "link", url)
    eq(#token, 32)
    eq(world.asked[1], { url, "bytes=0-8388608", false })
    local got = request("GET", "/in/" .. token)
    eq({ got.status, got.body, got.headers["Content-Type"] }, { 200, lossy(3000, 2000), "image/webp" })
    eq(request("GET", "/in/" .. token).status, 404)

    local big, small = lossy(1280, 853, 900), lossy(256, 170, 60)
    local ticket = ask(1, "picture", "ticket", #big, #small)
    got = request("POST", "/up/" .. ticket, big .. small, { ["Content-Length"] = tostring(#big + #small) })
    eq(got.status, 200)
    local row = world.texts[tonumber(got.body:sub(2))]
    eq({ #row.name, row.width, row.height, row.id }, { 12, 1280, 853, 7 })
    eq({ world.files["pictures/" .. row.name .. ".webp"], world.files["pictures/" .. row.name .. "_s.webp"] }, { big, small })
    eq(request("POST", "/up/" .. ticket, big .. small).status, 404)
    got = request("GET", "/p/" .. row.name .. ".webp")
    eq({ got.status, got.body, got.headers["Cache-Control"] }, { 200, big, "public, max-age=86400" })
    eq(type(ask(1, "self", "profile", "Fern", "", row.name)), "number")

    eq({ ask(1, "picture", "drop", "k3f0x9a2m7qd") }, { false, "picture_gone" })
    eq(world.api.removePicture(row.name), true)
    pass(1000)
    eq(next(world.files), nil)
end)

--@ A picture of a player with its files
---@return table picture
local function shot(id, own)
    local big, small = lossy(900, 1200, 900), lossy(192, 256, 60)
    local got = request("POST", "/up/" .. ask(id, "picture", "ticket", #big, #small, own), big .. small)
    eq(got.status, 200)
    return world.texts[tonumber(got.body:sub(2))]
end

local function files()
    local out = 0
    for _ in pairs(world.files) do
        out = out + 1
    end
    return out
end

test("albums_and_favourites_hold_own_pictures_only", function()
    start()
    world.players[2].items.tool_phone = 1
    fire(1, "open", true, 1, false, true)
    fire(2, "open", true, 1, false, true)
    local a, b, theirs = shot(1), shot(1), shot(2)
    local album = ask(1, "picture", "album", false, "  Harbour ")
    eq(ask(1, "picture", "fill", album, ("%d,%d,%d"):format(a.id, b.id, theirs.id), true), true)
    eq(ask(1, "picture", "fill", 0, tostring(b.id), true), true)
    local shelf = ask(1, "picture", "shelf")
    eq({ shelf.favourites, shelf.albums, shelf.trash }, { { b.id }, { { album, "Harbour", { a.id, b.id } } }, 0 })
    eq(shelf.bytes, a.bytes + b.bytes)
    eq({ ask(2, "picture", "fill", album, tostring(theirs.id), true) }, { false, "album_gone" })
    eq({ ask(2, "picture", "album", album, "Mine") }, { false, "album_gone" })
    ask(2, "picture", "unalbum", album)
    eq(#ask(1, "picture", "shelf").albums, 1)
    eq({ ask(1, "picture", "album", false, "   ") }, { false, "album_name" })
    for _, bad in ipairs({ "", "1;2", ",", "0", "99999999999", 5, {} }) do
        eq({ ask(1, "picture", "fill", 0, bad, true) }, { false, "failed" })
    end
    eq(ask(1, "picture", "album", album, "Pier"), album)
    ask(1, "picture", "fill", album, tostring(a.id), false)
    eq(ask(1, "picture", "shelf").albums, { { album, "Pier", { b.id } } })
    Config.Pictures.albums = 1
    eq({ ask(1, "picture", "album", false, "Two") }, { false, "album_most" })
    eq(ask(1, "picture", "unalbum", album), true)
    eq({ #ask(1, "picture", "shelf").albums, #ask(1, "picture", "list") }, { 0, 2 })
end)

test("a_deleted_picture_is_seen_by_nobody_and_comes_back_as_it_was", function()
    start()
    fire(1, "open", true, 1, false, true)
    local a = shot(1)
    ask(1, "picture", "fill", 0, tostring(a.id), true)
    ask(1, "self", "profile", "Fern", "", a.name)
    local full = world.files["pictures/" .. a.name .. ".webp"]
    eq(ask(1, "picture", "drop", a.name), true)
    eq({ request("GET", "/p/" .. a.name .. ".webp").status, #ask(1, "picture", "list"), files() }, { 404, 0, 2 })
    local row = ask(1, "picture", "trash")[1]
    eq({ row[1], row[3], row[4], row[6] }, { a.id, 900, 1200, 7 * 86400 })
    eq(row[2] ~= a.name, true)
    eq(request("GET", "/p/" .. row[2] .. ".webp").body, full)
    eq({ ask(1, "picture", "back", 99) }, { false, "picture_gone" })
    eq({ ask(1, "picture", "back", "x") }, { false, "picture_gone" })
    eq(ask(1, "picture", "back", a.id)[2], a.name)
    eq({ request("GET", "/p/" .. a.name .. ".webp").body, request("GET", "/p/" .. row[2] .. ".webp").status, files() }, { full, 404, 2 })
    eq(ask(1, "picture", "shelf").favourites, { a.id })
end)

test("the_trash_empties_by_hand_by_time_and_when_it_is_full", function()
    start()
    world.players[2].items.tool_phone = 1
    fire(1, "open", true, 1, false, true)
    fire(2, "open", true, 1, false, true)
    local a, b = shot(1), shot(1)
    eq(ask(1, "picture", "drops", a.name .. "," .. b.name .. ",nothing"), 2)
    eq({ ask(1, "picture", "drops", "nothing") }, { false, "picture_gone" })
    eq({ ask(2, "picture", "forget", a.id) }, { false, "picture_gone" })
    eq({ ask(2, "picture", "back", a.id) }, { false, "picture_gone" })
    eq(ask(1, "picture", "forget", a.id), true)
    eq({ #ask(1, "picture", "trash"), files() }, { 1, 2 })
    eq(ask(1, "picture", "forget", false), true)
    eq({ files(), ask(1, "picture", "shelf").bytes }, { 0, 0 })

    Config.Pictures.most = 1
    local c = shot(1)
    ask(1, "picture", "drop", c.name)
    local d = shot(1)
    ask(1, "picture", "drop", d.name)
    local rows = ask(1, "picture", "trash")
    eq({ #rows, rows[1][1], files() }, { 1, d.id, 2 })
    local e_ = shot(1)
    eq({ ask(1, "picture", "back", d.id) }, { false, "picture_most" })
    eq(files(), 4)
    world.db.trash[d.id].gone = os.time() - 8 * 86400
    local over
    CreateThread(function()
        PhoneAlbums.clean()
        over = true
    end)
    pass(2000)
    eq({ over, #ask(1, "picture", "trash"), files() }, { true, 0, 2 })
    eq(ask(1, "picture", "list")[1][2], e_.name)
end)

--@ Whatever stops in between, one good copy of both files is where the row says, and the next start clears up the rest
test("a_picture_is_never_lost_on_its_way_into_the_trash_or_out", function()
    local function whole()
        local row = next(world.db.media) or select(2, next(world.db.trash)).hidden
        return world.files["pictures/" .. row .. ".webp"] ~= nil and world.files["pictures/" .. row .. "_s.webp"] ~= nil
    end
    for _, way in ipairs({ "drop", "back" }) do
        for step = 1, 20 do
            start()
            fire(1, "open", true, 1, false, true)
            local a = shot(1)
            if way == "back" then
                ask(1, "picture", "drop", a.name)
            end
            local left, dead = step, false
            local function counted(fn, after)
                return function(...)
                    if dead then
                        coroutine.yield(1e9)
                    end
                    left = left - 1
                    if left == 0 then
                        dead = true
                        if after then
                            fn(...)
                        end
                        coroutine.yield(1e9)
                    end
                    return fn(...)
                end
            end
            local real = {}
            for _, name in ipairs({ "StorageSave", "StorageRemove", "DatabaseTrashPicture", "DatabaseUntrashPicture", "DatabaseLeave", "DatabaseHidePicture", "DatabaseDropLeftover" }) do
                real[name] = Config[name]
                Config[name] = counted(Config[name], step % 2 == 0)
            end
            ask(1, "picture", way, way == "drop" and a.name or a.id)
            eq({ way, step, whole() }, { way, step, true })
            for name, fn in pairs(real) do
                Config[name] = fn
            end
            load_module("raven_phone/server/pictures.lua")
            PhonePictures.sweep()
            pass(2000)
            eq({ way, step, whole(), files(), next(world.db.left) }, { way, step, true, 2 })
            local open = next(world.db.media)
            eq(world.files["pictures/" .. a.name .. ".webp"] ~= nil, open ~= nil)
        end
    end
end)

test("the_store_or_the_database_failing_leaves_the_picture_where_it_was", function()
    start()
    fire(1, "open", true, 1, false, true)
    local a = shot(1)
    local save, read, remove = Config.StorageSave, Config.StorageRead, Config.StorageRemove
    local move = Config.DatabaseTrashPicture
    Config.DatabaseTrashPicture = function() error("no database") end
    eq({ ask(1, "picture", "drop", a.name) }, { false, "picture_gone" })
    eq({ #ask(1, "picture", "list"), files() }, { 1, 2 })
    Config.DatabaseTrashPicture = move
    ask(1, "picture", "drop", a.name)
    local back = Config.DatabaseUntrashPicture
    Config.DatabaseUntrashPicture = function() return false end
    eq({ ask(1, "picture", "back", a.id) }, { false, "failed" })
    eq({ #ask(1, "picture", "trash"), files() }, { 1, 2 })
    Config.DatabaseUntrashPicture = back
    Config.StorageSave = function() return false end
    eq({ ask(1, "picture", "back", a.id) }, { false, "failed" })
    Config.StorageSave = save
    eq(ask(1, "picture", "back", a.id)[2], a.name)
    pass(1000)
    eq(files(), 2)

    --@ The store is away: the picture is in the trash and nothing of it is lost
    Config.StorageRead = function() return nil, false end
    eq(ask(1, "picture", "drop", a.name), true)
    eq({ #ask(1, "picture", "trash"), files() }, { 1, 2 })
    Config.StorageRead = read
    pass(300000)
    eq({ #ask(1, "picture", "trash"), files(), world.files["pictures/" .. a.name .. ".webp"] }, { 1, 2 })
    eq(ask(1, "picture", "back", a.id)[2], a.name)

    --@ And one that was not deleted is asked again until the old name is gone
    Config.StorageRemove = function() return false end
    ask(1, "picture", "drop", a.name)
    eq(world.files["pictures/" .. a.name .. ".webp"] ~= nil, true)
    Config.StorageRemove = remove
    pass(300000)
    eq({ files(), world.files["pictures/" .. a.name .. ".webp"], next(world.db.left) }, { 2 })
    Config.StorageRemove = function() return false end
    world.api.removePicture(a.name)
    Config.StorageRemove = remove
    pass(300000)
    eq({ files(), next(world.db.left) }, { 0 })
end)

test("a_store_that_is_away_is_not_asked_all_the_time_and_holds_nobody_up", function()
    start()
    fire(1, "open", true, 1, false, true)
    for i = 1, 12 do
        world.db.media["aaaaaaaaaa" .. (10 + i)] = { id = 50 + i, owner = 1, name = "aaaaaaaaaa" .. (10 + i), bytes = 10, width = 1, height = 1, created = 1 }
    end
    Config.CleanAt = "99:99"
    local asked = 0
    local function away()
        asked = asked + 1
        Wait(15000)
        return nil, false
    end
    Config.StorageRead, Config.StorageSave, Config.StorageRemove = away, away, away
    world.sent = {}
    local before = world.time
    local names = {}
    for name in pairs(world.db.media) do
        names[#names + 1] = name
    end
    pass(1000)
    world.net.picture[2](1, 5, "drops", table.concat(names, ","))
    pass(500)
    eq(last("answer", 1)[4], 12)
    world.net.self[2](1, 6, "unlock", "1234")
    pass(100)
    eq(last("answer", 1)[3], 6)
    pass(200000)
    eq(asked <= 8, true)
    eq(world.time - before > 200000, true)
end)

test("files_that_always_fail_do_not_keep_a_deleted_picture_open", function()
    start()
    Config.CleanAt = "99:99"
    fire(1, "open", true, 1, false, true)
    local read, remove = Config.StorageRead, Config.StorageRemove
    local tries = 0
    local function broken(name)
        return name:sub(1, 3) == "000"
    end
    Config.StorageRead = function(name)
        if broken(name) then
            tries = tries + 1
            return nil, false
        end
        return read(name)
    end
    Config.StorageRemove = function(name) return not broken(name) and remove(name) end
    for i = 10, 21 do
        local name = "0000000000" .. i
        world.db.trash[i + 100] = { id = i + 100, owner = 2, name = name, hidden = name, bytes = 1, width = 1, height = 1, created = 1, gone = os.time() }
        world.db.left[name] = true
    end
    PhonePictures.sweep()
    pass(1000)
    local a = shot(1)
    ask(1, "picture", "drop", a.name)
    pass(1000)
    eq({ request("GET", "/p/" .. a.name .. ".webp").status, files() }, { 404, 2 })
    pass(4 * 3600000)
    local rows = 0
    for _ in pairs(world.db.left) do
        rows = rows + 1
    end
    eq({ rows, tries < 100 }, { 12, true })
    Config.StorageRead, Config.StorageRemove = read, remove
    pass(2 * 3600000)
    eq({ next(world.db.left), files() }, { nil, 2 })
end)

test("a_store_that_takes_nothing_leaves_one_name_for_each_picture", function()
    start()
    Config.CleanAt = "99:99"
    fire(1, "open", true, 1, false, true)
    local a = shot(1)
    local save, remove = Config.StorageSave, Config.StorageRemove
    Config.StorageSave = function() return false end
    Config.StorageRemove = Config.StorageSave
    ask(1, "picture", "drop", a.name)
    pass(4 * 3600000)
    local rows = 0
    for _ in pairs(world.db.left) do
        rows = rows + 1
    end
    eq(rows, 2)
    Config.StorageSave, Config.StorageRemove = save, remove
    pass(2 * 3600000)
    eq({ world.files["pictures/" .. a.name .. ".webp"], next(world.db.left), files() }, { nil, nil, 2 })
end)

test("one_upload_of_a_character_is_saved_at_a_time", function()
    start()
    fire(1, "open", true, 1, false, true)
    local big, small = lossy(900, 1200, 900), lossy(192, 256, 60)
    local ticket = ask(1, "picture", "ticket", #big, #small)
    local save = Config.StorageSave
    Config.StorageSave = function(...) Wait(5000) return save(...) end
    local got = request("POST", "/up/" .. ticket, big .. small)
    eq(got.status, nil)
    eq({ ask(1, "picture", "ticket", #big, #small) }, { false, "picture_busy" })
    pass(20000)
    eq({ got.status, type(ask(1, "picture", "ticket", #big, #small)) }, { 200, "string" })
end)

test("a_store_with_an_address_of_its_own_is_not_asked_for_strangers", function()
    start()
    local asked = 0
    Config.StorageRead = function()
        asked = asked + 1
        Wait(15000)
        return "data"
    end
    Config.StorageOutside, Config.Pictures.public = true, "https://pictures.example.com"
    eq({ request("GET", "/p/k3f0x9a2m7qd.webp").status, asked }, { 404, 0 })
    Config.Pictures.public = nil
    for _ = 1, 32 do
        request("GET", "/p/k3f0x9a2m7qd.webp")
    end
    eq({ request("GET", "/p/k3f0x9a2m7qd.webp").status, asked }, { 503, 32 })
    pass(20000)
    local got = request("GET", "/p/k3f0x9a2m7qd.webp")
    pass(20000)
    eq({ got.status, asked }, { 200, 33 })
    Config.StorageOutside = nil
end)

test("pictures_move_in_and_out_of_the_trash_so_many_times_an_hour", function()
    start(function() Config.Pictures.moves = 3 end)
    fire(1, "open", true, 1, false, true)
    local a = shot(1)
    eq(ask(1, "picture", "drop", a.name), true)
    eq(ask(1, "picture", "back", a.id)[2], a.name)
    eq(ask(1, "picture", "drops", a.name), 1)
    eq({ ask(1, "picture", "back", a.id) }, { false, "picture_moves" })
    pass(3600000)
    eq(ask(1, "picture", "back", a.id)[2], a.name)
end)

test("a_picture_deleted_while_its_file_is_looked_at_does_not_keep_its_old_name", function()
    for _, way in ipairs({ "trash", "remove" }) do
        start()
        fire(1, "open", true, 1, false, true)
        local a = shot(1)
        pass(1000)
        world.db.left[a.name] = true
        local use, once = Config.DatabaseFileUse, true
        Config.DatabaseFileUse = function(name)
            local got = use(name)
            if once and name == a.name then
                once = false
                CreateThread(function()
                    if way == "trash" then
                        PhonePictures.trash(1, a.name)
                    else
                        PhonePictures.remove(nil, a.name)
                    end
                end)
                Wait(200)
            end
            return got
        end
        PhonePictures.sweep()
        pass(5000)
        eq({ way, once, world.files["pictures/" .. a.name .. ".webp"], next(world.db.left), files() }, { way, false, nil, nil, way == "trash" and 2 or 0 })
    end
end)

test("what_was_on_its_way_when_a_phone_was_erased_does_not_come_back", function()
    start()
    fire(1, "open", true, 1, false, true)
    local big, small = lossy(900, 1200, 900), lossy(192, 256, 60)
    local ticket = ask(1, "picture", "ticket", #big, #small)
    local a = shot(1)
    ticket = ask(1, "picture", "ticket", #big, #small)
    eq(type(ask(1, "self", "wipe", false)), "table")
    eq(request("POST", "/up/" .. ticket, big .. small).status, 400)
    eq({ files(), next(world.db.media), next(world.db.left) }, { 0 })

    ticket = ask(1, "picture", "ticket", #big, #small)
    local save = Config.StorageSave
    Config.StorageSave = function(...) Wait(500) return save(...) end
    world.http({ method = "POST", path = "/up/" .. ticket, headers = { ["Content-Length"] = tostring(#big + #small) }, setDataHandler = function(fn) fn(big .. small) end },
        { writeHead = function() end, send = function() end })
    ask(1, "self", "wipe", false)
    pass(5000)
    eq({ files(), next(world.db.media), next(world.db.left), a.id > 0 }, { 0, nil, nil, true })
end)

test("two_ways_to_get_a_picture_do_not_pass_the_limit_together", function()
    start(function() Config.Pictures.most = 1 end)
    fire(1, "open", true, 1, false, true)
    local a = shot(1)
    ask(1, "picture", "drop", a.name)
    local big, small = lossy(900, 1200, 900), lossy(192, 256, 60)
    local ticket = ask(1, "picture", "ticket", #big, #small)
    local save = Config.StorageSave
    Config.StorageSave = function(...) Wait(50) return save(...) end
    world.http({ method = "POST", path = "/up/" .. ticket, headers = { ["Content-Length"] = tostring(#big + #small) }, setDataHandler = function(fn) fn(big .. small) end },
        { writeHead = function() end, send = function() end })
    world.net.picture[2](1, 9, "back", a.id)
    pass(5000)
    eq(#ask(1, "picture", "list"), 1)
end)

test("the_night_ends_when_the_database_is_away", function()
    start()
    fire(1, "open", true, 1, false, true)
    for i = 1, 60 do
        world.db.trash[100 + i] = { id = 100 + i, owner = 1, name = "x" .. i, hidden = "y" .. i, gone = 5, created = 5, width = 1, height = 1, bytes = 1 }
    end
    local tries = 0
    Config.DatabaseDropTrash = function() tries = tries + 1 return false end
    --@ The night of the server itself can come in between
    CreateThread(PhoneAlbums.clean)
    pass(60000)
    eq(tries <= 2, true)
end)

test("what_the_staff_removes_stays_gone_and_a_wiped_phone_keeps_nothing", function()
    start()
    fire(1, "open", true, 1, false, true)
    local a, b, c = shot(1), shot(1), shot(1)
    ask(1, "picture", "album", false, "Harbour")
    ask(1, "picture", "drop", a.name)
    ask(1, "picture", "drop", b.name)
    eq(world.api.removePicture(a.name), true)
    eq({ ask(1, "picture", "back", a.id) }, { false, "picture_gone" })
    eq(#ask(1, "picture", "trash"), 1)
    ask(1, "self", "wipe", false)
    eq({ files(), next(world.db.trash), #Config.DatabaseAlbums(1), c.id > 0 }, { 0, nil, 0, true })
end)

test("what_is_switched_off_is_refused", function()
    start(function()
        Config.Features.trash, Config.Features.albums, Config.Features.edit = false, false, false
        Config.Pictures.ways = { link = false, paste = false, file = false }
    end)
    fire(1, "open", true, 1, false, true)
    for _, what in ipairs({ "album", "unalbum", "fill", "trash", "back", "forget" }) do
        eq({ what, ask(1, "picture", what, 1, "x", true) }, { what, "silent" })
    end
    eq({ ask(1, "picture", "ticket", 100, 100) }, { false, "picture_off" })
    eq({ ask(1, "picture", "ticket", 100, 100, true) }, { false, "picture_off" })
    start(function()
        Config.Features.trash, Config.Features.camera = false, true
        Config.Pictures.ways = { link = false, paste = false, file = false }
    end)
    fire(1, "open", true, 1, false, true)
    eq({ ask(1, "picture", "ticket", 100, 100) }, { false, "picture_off" })
    local a = shot(1, true)
    eq(ask(1, "picture", "drop", a.name), true)
    eq({ files(), next(world.db.trash) }, { 0, nil })
end)

test("links_and_files_that_are_no_pictures_are_refused", function()
    start()
    fire(1, "open", true, 1, false, true)
    local function why(url)
        local _, reason = ask(1, "picture", "link", url)
        return reason
    end
    world.web["https://imgur.com/page"] = { 200, "<html>" .. ("x"):rep(100) }
    world.web["https://imgur.com/moved"] = { 302, "" }
    world.web["https://imgur.com/gone"] = { 404, "" }
    world.web["https://imgur.com/big"] = { 200, ("x"):rep(8192 * 1024 + 1) }
    eq(why("https://imgur.com/page"), "link_type")
    eq(why("https://imgur.com/moved"), "link_moved")
    eq(why("https://imgur.com/gone"), "link_gone")
    eq(why("https://imgur.com/big"), "link_big")
    eq(why("https://imgur.com/silent"), "link_slow")
    eq(why("http://10.0.0.1/"), "link_https")
    eq(#world.asked, 5)

    local function send(big, small, body)
        local ticket = ask(1, "picture", "ticket", #big, #small)
        return request("POST", "/up/" .. ticket, body or big .. small).status
    end
    eq(send(lossy(9000, 10), lossy(10, 10)), 400)
    eq(send(lossy(10, 10), ("<html>"):rep(20)), 400)
    eq(send(lossy(10, 10), lossy(10, 10), "short"), 413)
    eq(send(lossy(10, 10), lossy(10, 10)), 200)
    eq({ ask(1, "picture", "ticket", 99999999, 100) }, { false, "picture_big" })
    eq({ ask(1, "picture", "ticket", "9", {}) }, { false, "picture_big" })
    Config.Pictures.most = 1
    eq({ ask(1, "picture", "ticket", 100, 100) }, { false, "picture_most" })
    eq(request("GET", "/p/../fxmanifest.lua").status, 404)
    eq(request("GET", "/").status, 404)
end)

test("removing_pictures_gives_no_new_tries", function()
    start()
    fire(1, "open", true, 1, false, true)
    Config.Pictures.hourly, Config.Pictures.links = 2, 3
    local one = lossy(10, 10)
    for _ = 1, 2 do
        eq(request("POST", "/up/" .. ask(1, "picture", "ticket", #one, #one), one .. one).status, 200)
        eq(world.api.removePicture((next(world.db.media))), true)
    end
    eq({ ask(1, "picture", "ticket", #one, #one) }, { false, "picture_hourly" })
    pass(3600000)
    local ticket = ask(1, "picture", "ticket", #one, #one)
    eq(request("POST", "/up/" .. ticket, one .. one, {}).status, 411)
    ticket = ask(1, "picture", "ticket", #one, #one)
    eq(request("POST", "/up/" .. ticket, one .. one, { ["transfer-encoding"] = "chunked", ["Content-Length"] = tostring(#one * 2) }).status, 411)

    world.web["https://imgur.com/a"] = { 200, one }
    local first = ask(1, "picture", "link", "https://imgur.com/a")
    local second = ask(1, "picture", "link", "https://imgur.com/a")
    eq({ request("GET", "/in/" .. first).status, request("GET", "/in/" .. second).status }, { 404, 200 })
    ask(1, "picture", "link", "https://imgur.com/a")
    eq({ ask(1, "picture", "link", "https://imgur.com/a") }, { false, "picture_hourly" })
end)

test("another_resource_adds_an_app_and_takes_it_along_when_it_stops", function()
    start()
    world.invoking = "my_taxi"
    local seen
    eq(world.api.addApp({ id = "taxi", label = "Taxi", jobs = { taxi = 1 }, page = function(id, page, data)
        seen = { id, page, data }
        return { title = "Rides", rows = { { title = "Bank", action = "take", data = 3 } } }
    end, action = function(_, name, data) return { say = name .. data } end }), true)
    eq(last("apps")[3][1].label, "Taxi")
    world.invoking = "other"
    eq(world.api.addApp({ id = "taxi", label = "Fake", page = print }), false)
    eq(world.api.removeApp("taxi"), false)
    eq(ask(1, "app", "page", "taxi", "rides", 4).title, "Rides")
    eq(seen, { 1, "rides", 4 })
    eq(ask(1, "app", "action", "taxi", "take", 3).say, "take3")
    world.players[2].items.tool_phone = 1
    eq({ ask(2, "app", "page", "taxi") }, { false, "app_job" })
    eq({ ask(1, "app", "page", "nothing") }, { false, "app_gone" })
    for _, fn in ipairs(world.handlers.onResourceStop) do
        fn("my_taxi")
    end
    eq({ last("apps")[3], last("apps")[4] }, { nil, "taxi" })
    eq({ ask(1, "app", "page", "taxi") }, { false, "app_gone" })
end)

test("a_slow_or_broken_app_never_holds_the_phone", function()
    start()
    world.api.addApp({ id = "slow", label = "Slow", page = function() Wait(60000) end, action = function() error("oh") end })
    eq({ ask(1, "app", "page", "slow") }, { false, "app_slow" })
    eq({ ask(1, "app", "action", "slow", "x") }, { false, "app_failed" })
end)

test("a_notification_reaches_who_has_a_phone", function()
    start()
    eq(world.api.notify(1, { app = "taxi", title = "Taxi", text = "Your ride is here", sound = false }), true)
    eq(last("push", 1)[4], { app = "taxi", title = "Taxi", text = "Your ride is here", silent = true })
    eq(world.api.notify(2, { title = "x", text = "y" }), false)
    eq(world.api.notify({ 1, 2 }, { title = "x", text = "y" }), true)
    eq(world.api.notify(1, { title = "", text = "" }), false)
    eq(world.api.notify(1, "x"), false)
    local number
    CreateThread(function() number = world.api.getNumber(1) end)
    pass(1000)
    eq(world.api.notify(number, { title = "x", text = "y" }), true)
end)

test("a_number_can_be_changed_but_never_shared", function()
    start()
    CreateThread(function() world.api.getNumber(1) world.api.getNumber(2) end)
    pass(1000)
    eq({ world.api.setNumber(1, "099-999-9999") }, { true })
    eq({ world.api.setNumber("char:two", "0999999999") }, { false, "taken" })
    eq({ world.api.setNumber(1, "x") }, { false, "bad" })
    eq({ world.api.getPlayer("099 999 9999") }, { 1, "char:one" })
    eq(last("push", 1), { "push", 1, "number", "0999999999" })
end)

test("erasing_needs_the_passcode_and_keeps_the_number", function()
    start()
    fire(1, "open", true, 1, false, true)
    local number = last("open", 1)[5].number
    ask(1, "self", "passcode", false, "1234")
    ask(1, "self", "contact", "0812345678", "x", "", false, 0, false)
    eq({ ask(1, "self", "wipe", "0000") }, { false, "code_wrong" })
    local new = ask(1, "self", "wipe", "1234")
    eq({ new.number, new.code, #world.db.users }, { number, nil, 1 })
    eq(ask(1, "self", "contacts"), {})
end)

test("requests_nobody_knows_are_ignored", function()
    start()
    eq(ask(1, "self", "drop table"), "silent")
    eq(ask(1, "self", {}), "silent")
    eq(ask(9, "self", "contacts"), false)
end)

test("leaving_takes_the_phone_out_of_the_hand", function()
    start()
    fire(1, "open", true, 1, false, true)
    world.handlers["esx:playerLogout"][1](1)
    eq({ world.state[1], world.api.isOpen(1), world.api.hasPhone(1) }, { nil, false, true })
    eq({ world.api.getPlayer(world.db.users[1].number) }, { false, "char:one" })
end)

--@ Four players with a phone each, and their numbers
local function town(before)
    start(function()
        for i = 2, 5 do
            world.players[i] = { identifier = "char:" .. i, items = { tool_phone = 1 }, job = { name = "none", grade = 0 } }
        end
        if before then
            before()
        end
    end)
    local numbers = {}
    for i = 1, 5 do
        CreateThread(function() numbers[i] = world.api.getNumber(i) end)
        pass(200)
    end
    return numbers
end

local function pushed(id, what)
    local out = {}
    for _, m in ipairs(world.sent) do
        if m[1] == "push" and m[2] == id and m[3] == what then
            out[#out + 1] = m
        end
    end
    return out
end

local function leave(id)
    world.handlers["esx:playerLogout"][1](id)
    pass(100)
end

local function join(id)
    world.sent = {}
    world.handlers["esx:playerLoaded"][1](id)
    pass(2000)
end

test("a_message_makes_a_room_reaches_the_other_and_is_kept", function()
    local n = town()
    local sent = ask(1, "chat", "send", n[2], 1, "  Where are you? ", false)
    eq({ sent[3], sent[4] }, { "Where are you?", true })
    local got = pushed(2, "message")[1]
    eq({ got[4], got[5][3], got[5][4], got[6][4], got[7] }, { sent[1], 1, "Where are you?", n[1], 1 })
    local back = ask(2, "chat", "send", sent[1], 1, "At the pier", sent[2])
    eq(back[1], sent[1])
    local room = ask(1, "chat", "room", sent[1])
    eq({ #room.messages, room.messages[1][4], room.messages[1][5], room.more, #room.room.members }, { 2, "At the pier", sent[2], false, 2 })
    local list = ask(1, "chat", "rooms")
    eq({ #list, list[1][1], list[1][8], list[1][9], list[1][13] }, { 1, sent[1], "At the pier", 1, n[2] })
    eq(ask(1, "chat", "read", sent[1]), 0)
    eq(pushed(2, "read")[1][4], sent[1])
    eq(ask(1, "chat", "rooms")[1][9], 0)
    eq(#world.db.messages, 2)
end)

test("a_room_belongs_to_its_members_whatever_number_is_sent", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "secret", false)[1]
    local message = world.db.messages[1].id
    for _, call in ipairs({ { "room", id }, { "send", id, 1, "hi", false }, { "react", id, message, 1 }, { "unsend", id, message }, { "hide", id, message }, { "read", id }, { "clear", id }, { "flags", id, 1 }, { "leave", id }, { "report", id, message } }) do
        eq({ call[1], ask(3, "chat", table.unpack(call)) }, { call[1], false, "chat_gone" })
    end
    eq(ask(3, "chat", "search", id, "secret"), {})
    ask(3, "chat", "typing", id)
    eq(#pushed(1, "typing") + #pushed(2, "typing"), 0)
    for _, bad in ipairs({ -1, 1.5, 1 << 60, {}, true }) do
        eq({ ask(1, "chat", "room", bad) }, { false, "chat_gone" })
    end
    eq({ ask(2, "chat", "unsend", id, message) }, { false, "chat_late" })
    eq(world.db.messages[1].body, "secret")
end)

test("what_is_in_a_message_is_checked", function()
    local n = town()
    local function why(kind, body)
        return select(2, ask(1, "chat", "send", n[2], kind, body, false))
    end
    eq({ why(1, ""), why(1, "   "), why(1, ("x"):rep(501)), why(1, 5), why(5, "made"), why(0, "x"), why(9, "x") }, { "chat_bad", "chat_bad", "chat_bad", "chat_bad", "chat_bad", "chat_bad", "chat_bad" })
    eq({ why(3, "nan nan"), why(3, "1e9 1"), why(3, "99999 1"), why(4, "0812345678"), why(2, "k3f0x9a2m7qd") }, { "chat_bad", "chat_bad", "chat_bad", "chat_bad", "picture_gone" })
    eq({ select(2, ask(1, "chat", "send", n[1], 1, "me", false)), select(2, ask(1, "chat", "send", "0999", 1, "x", false)) }, { "chat_self", "number_none" })
    eq(#world.db.rooms, 0)
    world.db.media.k3f0x9a2m7qd = { owner = 1, name = "k3f0x9a2m7qd", width = 900, height = 1200 }
    eq(ask(1, "chat", "send", n[2], 2, "k3f0x9a2m7qdlook at this", false)[3], "k3f0x9a2m7qd 900 1200 look at this")
    eq({ ask(2, "chat", "send", n[1], 2, "k3f0x9a2m7qd", false) }, { false, "picture_gone" })
    eq(ask(1, "chat", "send", n[2], 3, "-1204.561 33", false)[3], "-1204.6 33.0")
    eq(ask(1, "chat", "send", n[2], 4, n[3] .. " Mint", false)[3], n[3] .. " Mint")
end)

test("two_people_who_write_at_once_share_one_room", function()
    local n = town()
    pass(1000)
    world.net.chat[2](1, 5, "send", n[2], 1, "hey", false)
    world.net.chat[2](2, 5, "send", n[1], 1, "you", false)
    pass(5000)
    eq({ #world.db.members, #world.db.messages, world.db.messages[1].chat == world.db.messages[2].chat }, { 2, 2, true })
end)

test("messages_wait_for_the_database_and_for_who_is_away", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "one", false)[1]
    leave(2)
    world.writes, world.refuse = 0, true
    eq(ask(1, "chat", "send", id, 1, "two", false)[4], false)
    ask(1, "chat", "send", id, 1, "three", false)
    eq(#world.db.messages, 1)
    Config.Messages.waiting = 2
    eq({ ask(1, "chat", "send", id, 1, "four", false) }, { false, "chat_full" })
    world.refuse = false
    pass(3000)
    eq({ #world.db.messages, world.db.messages[3].body }, { 3, "three" })
    join(2)
    eq(pushed(2, "waiting")[1], { "push", 2, "waiting", 3, 0 })
    eq(ask(2, "chat", "read", id), 0)
end)

test("many_messages_go_out_in_one_write", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "start", false)[1]
    pass(5000)
    world.writes = 0
    for i = 1, 40 do
        world.net.chat[2](i % 2 + 1, i, "send", id, 1, "m" .. i, false)
    end
    pass(5000)
    eq({ #world.db.messages, world.writes }, { 41, 1 })
    local seen, last_ = {}, 0
    for _, m in ipairs(world.db.messages) do
        eq(m.id > last_, true)
        last_ = m.id
    end
end)

test("spam_is_held_back", function()
    local n = town()
    Config.Messages.strangers = 10
    local id = ask(1, "chat", "send", n[2], 1, "buy this", false)[1]
    world.net.chat[2](1, 5, "send", id, 1, "buy this", false)
    world.net.chat[2](1, 5, "send", n[3], 1, "buy this", false)
    pass(200)
    eq(#world.db.messages, 1)
    world.sent = {}
    pass(5000)
    local before = #world.db.messages
    for _ = 1, 6 do
        world.net.chat[2](1, 5, "send", id, 1, "again", false)
    end
    pass(5000)
    eq(#world.db.messages - before, 3)
end)

test("somebody_blocked_can_not_write_or_call", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "hi", false)[1]
    eq(ask(2, "chat", "block", n[1], true), true)
    eq({ ask(1, "chat", "send", id, 1, "why", false) }, { false, "chat_blocked" })
    eq({ ask(2, "chat", "send", id, 1, "no", false) }, { false, "chat_blocks" })
    ask(1, "chat", "typing", id)
    eq(#pushed(2, "typing"), 0)
    eq({ ask(1, "call", "dial", n[2]) }, { false, "call_busy" })
    eq(#pushed(2, "badge"), 0)
    eq(ask(2, "chat", "blocked")[1][2], n[1])
    eq({ ask(1, "chat", "group", "Crew", false, { n[2] }) }, { false, "group_empty" })
    ask(2, "chat", "block", n[1], false)
    eq(ask(1, "chat", "send", id, 1, "why", false)[4], true)
end)

test("the_staff_reads_a_chat_as_it_was_written", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "meet me", false)[1]
    local oops = ask(1, "chat", "send", id, 1, "at the pier", false)[2]
    ask(2, "chat", "send", id, 3, "10.0 20.0", false)
    ask(1, "chat", "unsend", id, oops)
    ask(2, "chat", "clear", id)
    eq(#ask(2, "chat", "room", id).messages, 0)
    local chat = world.api.readChat("char:2", id)
    eq({ chat.kind, chat.more, #chat.rows }, { "pair", false, 3 })
    eq({ chat.rows[1].kind, chat.rows[1].x, chat.rows[1].from }, { "place", 10.0, 2 })
    eq({ chat.rows[2].text, chat.rows[2].unsent ~= nil, chat.rows[2].from }, { "at the pier", true, 1 })
    eq({ chat.rows[3].text, chat.rows[3].unsent }, { "meet me" })
    eq({ chat.people["1"].identifier, chat.people["2"].number }, { "char:one", n[2] })
    local first = world.api.readChat("char:2", id, { count = 1 })
    eq({ #first.rows, first.more }, { 1, true })
    eq(world.api.readChat("char:2", id, { count = 1, before = first.rows[1].id }).rows[1].text, "at the pier")
    eq({ world.api.readChat("char:3", id), world.api.readChat("char:2", 12), world.api.readChat("char:nobody", id), world.api.readChat("char:2", "x") }, {})
end)

test("the_staff_sees_the_chats_and_who_somebody_talks_to_most", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "hi", false)[1]
    ask(1, "chat", "send", id, 1, "there", false)
    ask(1, "chat", "send", n[3], 1, "hello", false)
    ask(1, "chat", "group", "Crew", false, { n[2], n[3] })
    ask(1, "call", "dial", n[4])
    pass(60000)
    local chats = world.api.getChats("char:one")
    eq(#chats, 3)
    local seen = {}
    for _, chat in ipairs(chats) do
        seen[#seen + 1] = { chat.kind, chat.identifier or chat.name, chat.people, chat.messages }
    end
    table.sort(seen, function(a, b) return a[2] < b[2] end)
    eq(seen, { { "group", "Crew", 3, 0 }, { "pair", "char:2", 2, 2 }, { "pair", "char:3", 2, 1 } })
    local talk = world.api.getTalk("char:one")
    eq({ talk.number, talk.calls, #talk.people }, { n[1], 1, 3 })
    eq({ talk.people[1].identifier, talk.people[1].messages, talk.people[1].calls }, { "char:2", 2, 0 })
end)

test("a_call_taken_out_of_the_list_and_a_hidden_number_are_there_for_the_staff", function()
    local n = town()
    ask(1, "call", "dial", n[2], true)
    pass(60000)
    ask(2, "call", "forget")
    eq(#ask(2, "call", "list"), 0)
    world.oldTalk = true
    eq(#ask(2, "call", "list"), 0)
    world.oldTalk = nil
    local calls = world.api.getCalls("char:2")
    eq({ #calls, calls[1].state, calls[1].hidden, calls[1].removed, calls[1].identifier, calls[1].number }, { 1, "missed", true, true, "char:one", n[1] })
    eq({ world.api.getCalls("char:one")[1].state, world.api.getCalls("char:one")[1].identifier }, { "out", "char:2" })
    eq(world.api.getCalls("char:2", { before = calls[1].id }), {})
end)

test("without_the_switches_nothing_is_read_or_kept", function()
    local n = town(function() Config.Features.staffRead = false end)
    local id = ask(1, "chat", "send", n[2], 1, "hi", false)[1]
    for _, name in ipairs({ "getChats", "readChat", "getCalls", "getTalk" }) do
        eq({ world.api[name]("char:one", id) }, { nil, "off" })
    end
    eq(world.api.canStaffRead(), false)
    n = town(function() Config.Features.staffKeep = false end)
    local sent = ask(1, "chat", "send", n[2], 1, "oops", false)
    ask(1, "chat", "unsend", sent[1], sent[2])
    eq({ world.api.canStaffRead(), select(2, world.api.getTalk("char:nobody")) }, { true, "no_phone" })
    eq(next(world.db.unsent), nil)
    eq(world.api.readChat("char:one", sent[1]).rows[1].kind, "gone")
    ask(1, "call", "dial", n[2])
    pass(60000)
    ask(1, "call", "forget")
    eq(world.api.getCalls("char:one"), {})
end)

test("a_message_can_be_taken_back_hidden_and_reacted_to", function()
    local n = town()
    local sent = ask(1, "chat", "send", n[2], 1, "oops", false)
    local id, message = sent[1], sent[2]
    eq(ask(2, "chat", "react", id, message, 2), true)
    eq({ table.unpack(pushed(1, "react")[1], 4) }, { id, message, 2, 2 })
    eq(ask(1, "chat", "room", id).reactions, { { message, 2, 2 } })
    ask(2, "chat", "react", id, message, 99)
    eq(ask(1, "chat", "room", id).reactions, {})
    ask(2, "chat", "hide", id, message)
    eq({ #ask(2, "chat", "room", id).messages, #ask(1, "chat", "room", id).messages }, { 0, 1 })
    eq(ask(1, "chat", "unsend", id, message), true)
    eq(#pushed(2, "unsent"), 1)
    eq({ ask(1, "chat", "unsend", id, message) }, { false, "chat_late" })
    local other_ = ask(1, "chat", "send", id, 1, "later", false)[2]
    local real = os.time
    os.time = function() return real() + 5000 end
    eq({ ask(1, "chat", "unsend", id, other_) }, { false, "chat_late" })
    os.time = real
    ask(2, "chat", "clear", id)
    eq({ #ask(2, "chat", "rooms"), #ask(2, "chat", "room", id).messages, #ask(1, "chat", "rooms") }, { 0, 0, 1 })
end)

test("a_group_is_led_by_its_admins", function()
    local n = town()
    local id = ask(1, "chat", "group", "Crew", false, { n[2], n[3], n[3], n[1], "0999", "x" })
    eq(#ask(1, "chat", "room", id).room.members, 3)
    eq({ ask(2, "chat", "add", id, { n[4] }) }, { false, "group_admin" })
    eq({ ask(2, "chat", "kick", id, 1) }, { false, "group_admin" })
    eq({ ask(2, "chat", "look", id, "Mine", false) }, { false, "group_admin" })
    eq({ ask(2, "chat", "admin", id, 2, true) }, { false, "group_admin" })
    ask(2, "chat", "send", id, 1, "before you came", false)
    eq(ask(1, "chat", "add", id, { n[4] }), true)
    eq(#ask(4, "chat", "room", id).messages, 1)
    eq(ask(1, "chat", "kick", id, 3), true)
    eq(#pushed(3, "gone"), 1)
    eq({ ask(3, "chat", "send", id, 1, "still here", false) }, { false, "chat_gone" })
    eq(ask(1, "chat", "look", id, "The crew", false), true)
    eq(ask(1, "chat", "leave", id), 0)
    local members = ask(2, "chat", "room", id).room.members
    table.sort(members, function(a, b) return a[1] < b[1] end)
    eq({ #members, members[1][5], members[2][5] }, { 2, 1, 0 })
    Config.Messages.people = 3
    eq({ ask(2, "chat", "add", id, { n[1], n[5] }) }, { false, "group_full" })
    ask(2, "chat", "leave", id)
    ask(4, "chat", "leave", id)
    eq(world.db.rooms[id], nil)
    for _ = 1, 4 do
        ask(1, "chat", "group", "Crew", false, { n[2] })
    end
    eq({ ask(1, "chat", "group", "Crew", false, { n[2] }) }, { false, "group_most" })
end)

test("new_people_in_groups_have_a_limit", function()
    local n = town(function() Config.Messages.invites = 2 end)
    ask(1, "chat", "send", n[2], 1, "hello", false)
    local id = ask(1, "chat", "group", "Crew", false, { n[2], n[3] })
    eq(id > 0, true)
    eq({ ask(1, "chat", "add", id, { n[4], n[5] }) }, { false, "group_invites" })
    eq(ask(1, "chat", "add", id, { n[4] }), true)
    eq({ ask(1, "chat", "add", id, { n[5] }) }, { false, "group_invites" })
    eq({ ask(1, "chat", "group", "More", false, { n[5] }) }, { false, "group_invites" })
    ask(1, "chat", "kick", id, 4)
    eq({ ask(1, "chat", "add", id, { n[4] }) }, { false, "group_invites" })
    eq(ask(1, "chat", "group", "Two", false, { n[2] }) > 0, true)
end)

test("many_groups_at_once_do_not_pass_the_limit", function()
    local n = town()
    for i = 1, 8 do
        world.net.chat[2](1, 100 + i, "group", "Crew", false, { n[2] })
    end
    pass(1000)
    local count = 0
    for _ in pairs(world.db.rooms) do
        count = count + 1
    end
    eq(count, Config.Messages.groups)
end)

test("nicknames_and_colours_belong_to_one_chat", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "a", false)[1]
    eq(ask(2, "chat", "nick", id, 1, " Boss\t"), true)
    eq(ask(1, "chat", "theme", id, "rose"), true)
    local room = ask(1, "chat", "room", id).room
    table.sort(room.members, function(a, b) return a[1] < b[1] end)
    eq({ room.theme, room.members[1][8], room.members[2][8] }, { "rose", "Boss", false })
    eq(ask(2, "chat", "rooms")[1][14], "Boss")
    eq(ask(2, "chat", "rooms")[1][9], 0)
    world.sent = {}
    ask(1, "chat", "send", id, 1, "b", false)
    eq(pushed(2, "message")[1][6][7], "Boss")
    local count = #world.db.messages
    eq({ ask(1, "chat", "theme", id, "rose"), ask(2, "chat", "nick", id, 1, "Boss") }, { true, true })
    eq({ ask(1, "chat", "theme", id, "nothing") }, { false, "chat_bad" })
    eq({ ask(1, "chat", "theme", id, {}) }, { false, "chat_bad" })
    eq({ ask(1, "chat", "nick", id, 2, ("x"):rep(21)) }, { false, "chat_bad" })
    eq({ ask(1, "chat", "nick", id, 3, "x") }, { false, "chat_gone" })
    eq({ ask(3, "chat", "nick", id, 1, "x") }, { false, "chat_gone" })
    eq(#world.db.messages, count)
    eq({ ask(2, "chat", "nick", id, 1, ""), ask(1, "chat", "theme", id, "") }, { true, true })
    eq({ world.db.rooms[id].theme, ask(2, "chat", "rooms")[1][14] }, { nil, false })
    ask(2, "chat", "block", n[1], true)
    eq({ ask(1, "chat", "nick", id, 2, "x") }, { false, "chat_blocked" })
    eq({ ask(2, "chat", "theme", id, "sea") }, { false, "chat_blocks" })
    ask(2, "chat", "block", n[1], false)

    local group = ask(1, "chat", "group", "Crew", false, { n[2], n[3] })
    eq({ ask(2, "chat", "nick", group, 3, "x") }, { false, "group_admin" })
    eq({ ask(2, "chat", "theme", group, "sea") }, { false, "group_admin" })
    eq({ ask(2, "chat", "nick", group, 2, "Two"), ask(1, "chat", "nick", group, 3, "Three"), ask(1, "chat", "theme", group, "sea") }, { true, true, true })
end)

test("messages_are_pinned_for_everybody", function()
    local n = town()
    local sent = ask(1, "chat", "send", n[2], 1, "the code is 4711", false)
    local id, message = sent[1], sent[2]
    world.sent = {}
    eq(ask(2, "chat", "pin", id, message, true), true)
    eq({ #pushed(1, "room"), #pushed(2, "room") }, { 1, 1 })
    local room = ask(1, "chat", "room", id)
    eq({ #room.pins, room.pins[1][1], room.pins[1][4] }, { 1, message, "the code is 4711" })
    eq(world.db.rooms[id].pins, tostring(message))
    eq({ ask(3, "chat", "pin", id, message, true) }, { false, "chat_gone" })
    eq({ ask(1, "chat", "pin", id, message + 1, true) }, { false, "chat_gone" })
    eq({ ask(1, "chat", "pin", id, "x", true) }, { false, "chat_gone" })
    eq({ ask(1, "chat", "pin", id, message, false), world.db.rooms[id].pins }, { true })
    ask(1, "chat", "pin", id, message, true)
    ask(1, "chat", "unsend", id, message)
    eq({ #ask(1, "chat", "room", id).pins, world.db.rooms[id].pins }, { 0 })
    Config.Messages.pins = 1
    local a, b = ask(1, "chat", "send", id, 1, "a", false)[2], ask(1, "chat", "send", id, 1, "b", false)[2]
    ask(1, "chat", "pin", id, a, true)
    eq({ ask(1, "chat", "pin", id, b, true) }, { false, "pins_full" })
    for i = #world.db.messages, 1, -1 do
        if world.db.messages[i].id == a then
            table.remove(world.db.messages, i)
        end
    end
    eq(ask(1, "chat", "pin", id, b, true), true)
end)

test("a_chat_is_quiet_for_an_hour_and_loud_again", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "a", false)[1]
    ask(2, "chat", "read", id)
    ask(2, "chat", "flags", id, 1, 60)
    local real, later = os.time, 0
    os.time = function(...) return ... and real(...) or real() + later end
    eq({ ask(2, "chat", "rooms")[1][10], ask(2, "chat", "rooms")[1][15] > real() }, { 1, true })
    ask(1, "chat", "send", id, 1, "b", false)
    eq(world.api.getUnread and world.api.getUnread(2) or 0, 0)
    later = 3700
    eq({ ask(2, "chat", "rooms")[1][10], ask(2, "chat", "rooms")[1][15] }, { 0, 0 })
    world.sent = {}
    ask(1, "chat", "send", id, 1, "c", false)
    local got = pushed(2, "message")[1]
    os.time = real
    eq({ got[7], got[8] }, { 2, 0 })
end)

test("an_appointment_is_kept_changed_and_reminded_of", function()
    town()
    local at = os.time() + 7200
    local made = ask(1, "plan", "save", false, false, " Dentist ", "bring the card", at, 60, 0, 420)
    eq({ made[2], made[3], made[4], made[5], made[6], made[7] }, { 1, false, "Dentist", "bring the card", at, 60 })
    eq({ #ask(1, "plan", "list"), #ask(2, "plan", "list") }, { 1, 0 })
    eq({ ask(1, "plan", "save", false, false, "", "", at, 60, 0, 0) }, { false, "plan_title" })
    eq({ ask(1, "plan", "save", false, false, "x", "", at, 7, 0, 0) }, { false, "plan_time" })
    eq({ ask(1, "plan", "save", false, false, "x", "", at + 0.5, 0, 0, 0) }, { false, "plan_time" })
    eq({ ask(1, "plan", "save", false, false, "x", "", at, 0, 9, 0) }, { false, "plan_time" })
    eq({ ask(2, "plan", "save", made[1], false, "x", "", at, 0, 0, 0) }, { false, "plan_gone" })
    eq({ ask(2, "plan", "drop", made[1]) }, { false, "plan_gone" })

    local row = world.db.plans[1]
    eq(row.due, at - 3600)
    row.due = os.time() - 5
    world.sent = {}
    pass(40000)
    eq({ #pushed(1, "plan"), pushed(1, "plan")[1][5], row.due }, { 1, "Dentist", at - 3600 })
    eq(#pushed(2, "plan"), 0)

    ask(1, "plan", "save", made[1], false, "Dentist", "", at + 86400, 0, 1, 0)
    row = world.db.plans[1]
    eq({ #world.db.plans, row.due }, { 1, at + 86400 })
    row.due, row.at = os.time() - 90000, os.time() - 90000
    world.sent = {}
    pass(40000)
    eq({ #pushed(1, "plan"), row.due > os.time() }, { 0, true })
    Config.Plans.most = 1
    eq({ ask(1, "plan", "save", false, false, "x", "", at, 0, 0, 0) }, { false, "plans_full" })
    eq({ ask(1, "plan", "drop", made[1]), #world.db.plans }, { true, 0 })
    eq(#world.console, 0)
end)

test("an_appointment_moved_at_the_last_moment_is_not_reminded_of_early", function()
    town()
    local at = os.time() + 7200
    ask(1, "plan", "save", false, false, "Dentist", "", at, 60, 0, 420)
    local row = world.db.plans[1]
    row.due, world.moves = os.time() - 5, at + 3600
    world.sent = {}
    pass(40000)
    eq({ #pushed(1, "plan"), row.due }, { 0, at + 3600 })
end)

test("a_group_shares_its_appointments", function()
    local n = town()
    local id = ask(1, "chat", "group", "Crew", false, { n[2], n[3] })
    local at = os.time() + 7200
    world.sent = {}
    local made = ask(2, "plan", "save", false, id, "Harbour", "two cars", at, 0, 0, 0)
    local told = pushed(3, "message")[1]
    eq({ made[3], told[5][3], told[5][4] }, { id, 6, ("%d %d Harbour"):format(made[1], at) })
    eq({ #ask(1, "plan", "list"), #ask(3, "plan", "list"), #ask(4, "plan", "list") }, { 1, 1, 0 })
    eq({ ask(3, "plan", "save", made[1], false, "x", "", at, 0, 0, 0) }, { false, "plan_other" })
    eq({ ask(4, "plan", "drop", made[1]) }, { false, "plan_gone" })
    eq({ ask(4, "plan", "save", false, id, "x", "", at, 0, 0, 0) }, { false, "chat_gone" })
    world.sent = {}
    eq(ask(1, "plan", "save", made[1], false, "Harbour", "two cars", at + 600, 0, 0, 0)[2], 2)
    eq(pushed(3, "message")[1][5][4], "plan Harbour")
    ask(1, "chat", "kick", id, 3)
    world.db.plans[1].due = os.time() - 1
    world.sent = {}
    pass(40000)
    eq({ #pushed(1, "plan"), #pushed(2, "plan"), #pushed(3, "plan") }, { 1, 1, 0 })
    eq(pushed(1, "plan")[1][7], id)
    eq(#ask(3, "plan", "list"), 0)
    eq({ ask(1, "plan", "drop", made[1]), #world.db.plans }, { true, 0 })
end)

test("a_kicked_member_does_not_come_back_with_a_late_write", function()
    local n = town()
    local id = ask(1, "chat", "group", "Crew", false, { n[2], n[3] })
    pass(3000)
    world.net.chat[2](1, 5, "send", id, 1, "one", false)
    pass(997)
    world.net.chat[2](1, 6, "kick", id, 2)
    pass(5000)
    eq(#world.db.members, 2)
    eq(#world.console, 0)
end)

test("muted_rooms_do_not_count_and_a_script_can_write", function()
    local n = town()
    local id = ask(1, "chat", "send", n[2], 1, "a", false)[1]
    eq(ask(2, "chat", "flags", id, 1), 0)
    ask(1, "chat", "send", id, 1, "b", false)
    eq(pushed(2, "message")[1][7], 0)
    eq(ask(2, "chat", "flags", id, 0), 2)
    eq({ ask(2, "chat", "flags", id, 9) }, { false, "chat_gone" })
    local done
    world.sent = {}
    CreateThread(function() done = world.api.message(2, { from = "Garage", text = "Your car is ready" }) end)
    pass(3000)
    eq({ done, pushed(2, "message")[1][6][2], pushed(2, "message")[1][7] }, { true, "Garage", 3 })
    local room = pushed(2, "message")[1][4]
    eq({ ask(2, "chat", "send", room, 1, "thanks", false) }, { false, "chat_service" })
    CreateThread(function() done = world.api.message("char:3", { from = "Garage", coords = { x = 10, y = 20.55 } }) end)
    pass(3000)
    eq({ done, world.db.messages[#world.db.messages].body }, { true, "10.0 20.6" })
    CreateThread(function() done = world.api.message("nobody", { from = "Garage", text = "x" }) end)
    pass(3000)
    eq(done, false)
end)

test("a_report_shows_the_staff_one_message_and_nothing_else_is_logged", function()
    local n = town()
    local sent = ask(1, "chat", "send", n[2], 1, "bad words", false)
    eq(#world.logs, 0)
    eq(ask(2, "chat", "report", sent[1], sent[2]), true)
    eq({ #world.logs, world.logs[1]:find("bad words", 1, true) ~= nil, world.logs[1]:find(n[1], 1, true) ~= nil }, { 1, true, true })
    eq({ ask(1, "chat", "report", sent[1], sent[2]) }, { false, "chat_gone" })
end)

test("a_hook_can_hold_a_message_or_a_call_back", function()
    local n = town()
    Config.Hooks.WillSend = function(_, m) return m.text ~= "rude", "Not like that" end
    Config.Hooks.WillCall = function() return false, "No line" end
    eq({ ask(1, "chat", "send", n[2], 1, "rude", false) }, { false, "Not like that" })
    eq(#ask(1, "chat", "send", n[2], 1, "nice", false), 4)
    eq({ ask(1, "call", "dial", n[2]) }, { false, "No line" })
end)

test("two_calls_at_once_are_one_when_the_hook_waits", function()
    town(function() world.players[3].job = { name = "police", grade = 1 } end)
    Config.Hooks.WillCall = function() Wait(100) return true end
    pass(5000)
    world.sent = {}
    world.net.call[2](2, 1, "dial", "191")
    world.net.call[2](2, 2, "dial", "191")
    pass(1000)
    eq(#last("calls", 2)[3], 1)
    eq({ last("answer", 2)[4], key(last("answer", 2)[5]) }, { false, "call_wait" })
end)

test("who_is_no_admin_any_more_adds_nobody", function()
    local n = town()
    local id = ask(1, "chat", "group", "Crew", false, { n[2] })
    ask(1, "chat", "admin", id, 2, true)
    pass(5000)
    local cards = Config.DatabaseCards
    Config.DatabaseCards = function(...) Wait(300) return cards(...) end
    world.net.chat[2](1, 1, "add", id, { n[3] })
    world.net.chat[2](2, 2, "add", id, { n[4] })
    pass(100)
    world.net.chat[2](1, 3, "admin", id, 2, false)
    pass(3000)
    Config.DatabaseCards = cards
    eq(#ask(1, "chat", "room", id).room.members, 3)
end)

test("the_last_one_leaves_while_the_database_is_away", function()
    local n = town()
    local id = ask(1, "chat", "group", "Crew", false, { n[2] })
    ask(2, "chat", "leave", id)
    ask(1, "chat", "send", id, 1, "bye", false)
    local drop, before = Config.DatabaseDropMember, #world.console
    Config.DatabaseDropMember = function(...) drop(...) world.dbDown = true end
    world.net.chat[2](1, 9, "leave", id)
    pass(20000)
    eq({ #world.console - before < 4, world.db.rooms[id] ~= nil }, { true, true })
    world.dbDown = false
    pass(5000)
    eq(world.db.rooms[id], nil)
end)

test("erasing_a_phone_empties_only_its_own_side", function()
    local n = town()
    fire(1, "open", true, 1, false, true)
    ask(1, "chat", "send", n[2], 1, "keep this", false)
    ask(1, "self", "wipe", false)
    eq({ #ask(1, "chat", "rooms"), #ask(2, "chat", "rooms") }, { 0, 1 })
end)

--@ What a phone shows of its calls: { id, state, ms, people, muted, service }
local function line(id)
    local m = last("calls", id)
    return m and m[3], m and key(m[4])
end

local function during(ms)
    pass(ms or 200)
end

local function tap(id, what, ...)
    pass(1500)
    world.sent = {}
    world.net.call[2](id, 5, what, ...)
    during()
    local answer = last("answer", id)
    return answer and answer[4], answer and key(answer[5])
end

test("a_call_rings_is_answered_and_ends_for_both", function()
    local n = town()
    local id = tap(1, "dial", n[2])
    eq({ line(1)[1][1], line(1)[1][2], line(2)[1][2], line(2)[1][4][1][2] }, { id, 1, 2, n[1] })
    eq(world.voice, {})
    eq(tap(2, "answer", id), true)
    eq({ line(1)[1][2], line(2)[1][2], world.voice[1] ~= nil, world.voice[1] == world.voice[2], world.state[2] }, { 3, 3, true, true, 1 })
    during(65000)
    eq(tap(1, "hang", id), true)
    eq({ #line(1), #line(2) }, { 0, 0 })
    eq({ select(2, line(2)), world.voice, world.state[2] }, { "call_ended", {}, nil })
    pass(2000)
    eq({ #world.db.calls, world.db.calls[1].seconds >= 65, world.db.calls[1].state + world.db.calls[2].state }, { 2, true, 3 })
    local list = ask(1, "call", "list")
    eq({ list[1][2], list[1][3] }, { n[2], 1 })
end)

test("a_call_nobody_takes_is_missed", function()
    local n = town()
    tap(1, "dial", n[2])
    during(31000)
    eq({ #line(1), select(2, line(1)) }, { 0, "call_no_answer" })
    eq(pushed(2, "badge")[1], { "push", 2, "badge", "calls", 1 })
    pass(2000)
    eq(ask(2, "call", "list")[1][3], 3)
    eq(ask(2, "call", "list")[1][3], 4)
    eq({ tap(1, "dial", "0999") }, { false, "number_none" })
    eq({ tap(1, "dial", n[1]) }, { false, "call_self" })
    leave(3)
    eq({ tap(1, "dial", n[3]) }, { false, "call_off" })
    pass(2000)
    join(3)
    eq(pushed(3, "waiting")[1], { "push", 3, "waiting", 0, 1 })
    world.players[4].items = {}
    eq({ tap(1, "dial", n[4]) }, { false, "call_off" })
end)

test("saying_no_is_not_missed_and_calling_again_and_again_waits", function()
    local n = town()
    local id = tap(1, "dial", n[2])
    tap(2, "hang", id)
    eq({ #line(1), select(2, line(1)), #pushed(2, "badge") }, { 0, "call_refused", 0 })
    for _ = 1, 4 do
        id = tap(1, "dial", n[2])
        tap(1, "hang", id)
    end
    eq({ tap(1, "dial", n[2]) }, { false, "call_pause" })
    pass(120000)
    eq(tap(1, "dial", n[2]) ~= false, true)
end)

test("they_call_each_other_at_the_same_moment", function()
    local n = town()
    local id = tap(1, "dial", n[2])
    eq(tap(2, "dial", n[1]), id)
    eq({ #line(1), line(1)[1][2], line(2)[1][2] }, { 1, 3, 3 })
    tap(1, "hang", id)
    pass(1500)
    world.net.call[2](1, 5, "dial", n[2])
    world.net.call[2](2, 5, "dial", n[1])
    during()
    eq({ #line(1), #line(2) }, { 1, 1 })
end)

test("a_second_call_waits_is_swapped_and_joined", function()
    local n = town()
    local first = tap(1, "dial", n[2])
    tap(2, "answer", first)
    local second = tap(3, "dial", n[1])
    eq({ line(1)[1][2], line(1)[2][2] }, { 3, 2 })
    tap(1, "answer", second)
    eq({ line(1)[1][2], line(1)[2][2], world.voice[1] == world.voice[3], world.voice[2] ~= world.voice[1] }, { 4, 3, true, true })
    eq({ tap(4, "dial", n[1]) }, { false, "call_busy" })
    tap(1, "hold", first, false)
    eq({ line(1)[1][2], line(1)[2][2], world.voice[1] == world.voice[2] }, { 3, 4, true })
    eq({ tap(2, "merge") }, { false, "call_gone" })
    eq(tap(1, "merge"), true)
    eq({ #line(1), #line(1)[1][4], #line(3)[1][4], world.voice[1] == world.voice[2] and world.voice[2] == world.voice[3] }, { 1, 2, 2, true })
    tap(1, "hang", first)
    eq({ #line(1), #line(2), world.voice[1], world.voice[2] == world.voice[3] }, { 0, 1, nil, true })
    tap(2, "hang", first)
    eq(world.voice, {})
end)

test("somebody_in_both_calls_is_not_left_on_hold", function()
    local n = town()
    local first = tap(1, "dial", n[2])
    tap(2, "answer", first)
    local second = tap(3, "dial", n[1])
    tap(1, "answer", second)
    local third = tap(3, "dial", n[2])
    tap(2, "answer", third)
    eq(tap(3, "merge"), true)
    eq({ line(2)[1][2], line(2)[2][2] }, { 4, 3 })
    eq(tap(1, "merge"), true)
    for id = 1, 3 do
        eq({ #line(id), line(id)[1][2], world.voice[id] == world.voice[1] }, { 1, 3, true })
    end
end)

test("the_first_call_goes_on_when_the_second_ends", function()
    local n = town()
    local first = tap(1, "dial", n[2])
    tap(2, "answer", first)
    local second = tap(1, "dial", n[3])
    eq({ line(1)[1][2], world.voice[1] }, { 4, nil })
    eq({ tap(1, "dial", n[4]) }, { false, "call_wait" })
    tap(3, "hang", second)
    eq({ #line(1), line(1)[1][2], world.voice[1] == world.voice[2] }, { 1, 3, true })
end)

test("a_hidden_number_stays_hidden", function()
    local n = town()
    local id = tap(1, "dial", n[2], true)
    eq(line(2)[1][4][1], { -1, false, false, false, 1, false })
    tap(2, "answer", id)
    eq(line(2)[1][4][1][2], false)
    tap(1, "hang", id)
    pass(2000)
    eq(ask(2, "call", "list")[1][2], "")
    Config.Calls.hide = false
    tap(1, "dial", n[2], true)
    eq(line(2)[1][4][1][2], n[1])
end)

test("putting_calls_together_keeps_the_number_hidden_and_the_microphone_off", function()
    local n = town()
    local first = tap(1, "dial", n[2])
    tap(2, "answer", first)
    local second = tap(1, "dial", n[3], true)
    tap(3, "answer", second)
    tap(1, "mute", second, true)
    eq(last("calls", 3)[5], {})
    eq(last("calls", 1)[6], { 3 })
    eq(tap(1, "merge"), true)
    for _, id in ipairs({ 2, 3 }) do
        local hidden = 0
        for _, card in ipairs(line(id)[1][4]) do
            eq(card[2] ~= n[1], true)
            hidden = hidden + (card[2] == false and 1 or 0)
        end
        eq(hidden, 1)
    end
    eq(line(1)[1][5], true)
    local deaf = last("calls", 1)[6]
    table.sort(deaf)
    eq(deaf, { 2, 3 })
end)

test("a_service_rings_at_everybody_and_the_first_one_has_it", function()
    local n = town(function()
        world.players[3].job = { name = "police", grade = 1 }
        world.players[4].job = { name = "police", grade = 1 }
        world.players[5].job = { name = "police", grade = 1, onDuty = false }
    end)
    local id = tap(1, "dial", "191", true)
    eq({ line(3)[1][2], line(4)[1][2], line(5), line(3)[1][6], line(3)[1][4][1][2], #line(1)[1][4] }, { 2, 2, nil, "police", false, 0 })
    tap(4, "answer", id)
    eq({ line(4)[1][4][1][1], line(4)[1][4][1][2] }, { -1, false })
    eq({ #line(3), line(4)[1][2], line(1)[1][4][1][2] }, { 0, 3, n[4] })
    tap(4, "hang", id)
    pass(2000)
    eq(#ask(3, "call", "list"), 0)
    eq({ tap(1, "dial", "1669") }, { false, "call_nobody" })
end)

test("a_call_of_a_service_is_told_to_other_resources_also_when_nobody_can_answer", function()
    local n = town(function() world.players[3].job = { name = "police", grade = 1 } end)
    local told, before = {}, TriggerEvent
    TriggerEvent = function(...) told[#told + 1] = { ... } end
    tap(1, "hang", tap(1, "dial", "191", true))
    pass(2000)
    tap(1, "dial", "1669")
    tap(1, "hang", tap(1, "dial", n[2]))
    TriggerEvent = before
    local calls, opened = {}, {}
    for _, one in ipairs(told) do
        if one[1] == "raven_phone:serviceCalled" then
            calls[#calls + 1] = one
        elseif one[1] == "raven_phone:requestOpened" then
            opened[one[2].service] = one[2].id
        end
    end
    eq(calls, {
        { "raven_phone:serviceCalled", 1, "police", { number = n[1], hidden = true, rings = 1, request = opened.police, located = true } },
        { "raven_phone:serviceCalled", 1, "ambulance", { number = n[1], hidden = false, rings = 0, request = opened.ambulance, located = true } },
    })
    eq({ opened.police ~= nil, opened.ambulance ~= nil }, { true, true })
end)

test("who_leaves_dies_or_loses_the_phone_is_out_of_the_call", function()
    local n = town()
    for _, how in ipairs({ function() world.dead[2] = true end, function() world.guarded[2] = true end, function() world.players[2].items = {} end, function() leave(2) end }) do
        local id = tap(1, "dial", n[2])
        tap(2, "answer", id)
        eq(world.voice[1] ~= nil, true)
        how()
        during(4000)
        eq({ #line(1), world.voice }, { 0, {} })
        world.dead, world.guarded, world.players[2].items = {}, {}, { tool_phone = 1 }
    end
end)

test("listening_in_is_seen_and_stopped", function()
    local n = town()
    local id = tap(1, "dial", n[2])
    tap(2, "answer", id)
    local channel = world.voice[1]
    world.voice[5] = channel
    world.bag("player:5", nil, channel)
    eq({ world.voice[5], #world.console, world.console[1]:find("cheat", 1, true) ~= nil }, { nil, 1, true })
    world.bag("player:1", nil, channel)
    world.bag("player:5", nil, 3)
    eq({ world.voice[1], #world.console }, { channel, 1 })
    --@ The core has its own line, the console only one when the core did not take it
    local told, takes = {}, true
    Config.FrameworkFlag = function(playerId, detail) told[#told + 1] = { playerId, type(detail) } return takes end
    world.bag("player:5", nil, channel)
    eq({ told, #world.console }, { { { 5, "string" } }, 1 })
    takes = false
    world.bag("player:5", nil, channel)
    eq({ #told, #world.console }, { 2, 2 })
    eq({ tap(3, "answer", id) }, { false, "call_gone" })
    eq({ tap(3, "hang", id) }, { false, "call_gone" })
    eq({ tap(3, "mute", id, true) }, { false, "call_gone" })
end)

test("mute_is_told_to_the_others_and_scripts_can_call", function()
    local n = town()
    local id
    CreateThread(function() id = world.api.call(1, n[2]) end)
    during()
    tap(2, "answer", id)
    eq({ world.api.isInCall(1), world.api.isInCall(3) }, { true, false })
    tap(2, "mute", id, true)
    eq({ last("calls", 1)[5], line(2)[1][5] }, { { 2 }, true })
    eq({ last("calls", 1)[6], last("calls", 2)[6] }, { nil, { 1 } })
    eq({ world.api.endCall(1), world.api.endCall(1) }, { true, false })
    eq(#line(2), 0)
end)

--@ What the game of somebody near was told of a phone: { whose, kind, detail }
local function near(id)
    local m = last("near", id)
    return m and { m[3], m[4], m[5] }
end

local function loud(id, ...)
    pass(1500)
    world.sent = {}
    world.net.around[2](id, ...)
end

test("people_nearby_hear_a_phone_ring_until_it_is_answered", function()
    local n = town()
    world.at = { [1] = 900.0, [2] = 0.0, [3] = 8.0, [4] = 300.0 }
    local id = tap(1, "dial", n[2])
    loud(2, "call", "1,3,4,99", "harbor", 250)
    eq({ near(3), near(1), near(4) }, { { 2, "call", { "harbor", 100 } }, nil, nil })
    loud(2, "call", "3", "harbor", 100)
    eq(near(3), nil)
    tap(2, "answer", id)
    eq(near(3), { 2, "call", false })
    loud(2, "call", "3", "harbor", 60)
    eq(near(3), nil)
end)

test("a_ringing_phone_is_quiet_when_the_caller_hangs_up_or_somebody_walks_away", function()
    local n = town()
    local id = tap(1, "dial", n[2])
    loud(2, "call", "3,4", "harbor", 60)
    eq({ near(3), near(4) }, { { 2, "call", { "harbor", 60 } }, { 2, "call", { "harbor", 60 } } })
    loud(2, "call", "4", "harbor", 60)
    eq({ near(3), near(4) }, { { 2, "call", false }, nil })
    tap(1, "hang", id)
    eq(near(4), { 2, "call", false })
end)

test("nobody_makes_noise_without_a_call_or_with_a_tone_that_is_none", function()
    local n = town()
    loud(2, "call", "3", "harbor", 60)
    eq(near(3), nil)
    tap(1, "dial", n[2])
    for _, tone in ipairs({ "nothing", false, 5 }) do
        loud(2, "call", "3", tone, 60)
        eq(near(3), nil)
    end
    loud(2, "call", "3", "harbor", 0 / 0)
    eq(near(3), nil)
    loud(2, "alarm", "3", "harbor", 60)
    loud(2, "ping", "3", "drop", 60)
    eq(near(3), nil)
    loud(2, "call", {}, "harbor", 60)
    world.bucket = { [3] = 7 }
    loud(2, "call", "3", "harbor", 60)
    eq(near(3), nil)
end)

test("messages_and_alarms_are_heard_when_the_config_says_so", function()
    town(function() Config.Around.notices, Config.Around.alarms = true, true end)
    loud(2, "ping", "3", "drop", 60)
    eq(near(3), { 2, "ping", { "drop", 60 } })
    loud(2, "alarm", "3", "drift", 60)
    eq(near(3), { 2, "alarm", { "drift", 60 } })
    leave(2)
    eq(near(3), { 2, "alarm", false })
end)

test("on_speaker_people_nearby_hear_the_others", function()
    local n = town()
    world.at = { [1] = 900.0, [2] = 0.0, [3] = 5.0, [4] = 60.0 }
    local id = tap(1, "dial", n[2])
    tap(2, "answer", id)
    loud(2, "speaker", "3")
    eq(near(3), nil)
    eq(tap(2, "speaker", id, true), true)
    eq({ line(2)[1][7], last("calls", 1) }, { true, nil })
    loud(2, "speaker", "1,3,4")
    eq({ near(3), near(4), last("reach", 1)[3] }, { { 2, "speaker", { 1 } }, nil, { 3 } })
    tap(1, "mute", id, true)
    eq({ near(3), last("reach", 1)[3] }, { { 2, "speaker", {} }, {} })
    tap(1, "mute", id, false)
    eq({ near(3), last("reach", 1)[3] }, { { 2, "speaker", { 1 } }, { 3 } })
    tap(2, "speaker", id, false)
    eq({ near(3), last("reach", 1)[3] }, { { 2, "speaker", false }, {} })
end)

test("the_speaker_ends_with_the_call", function()
    local n = town()
    local id = tap(1, "dial", n[2])
    tap(2, "answer", id)
    tap(2, "speaker", id, true)
    loud(2, "speaker", "3")
    tap(1, "hang", id)
    eq({ near(3), last("reach", 1)[3] }, { { 2, "speaker", false }, {} })
end)

test("what_the_config_turns_off_is_refused", function()
    local n = town(function()
        for name in pairs(Config.Features) do
            Config.Features[name] = false
        end
        Config.Calls.speaker.enable = false
        Config.Around.enable = false
    end)
    eq(world.net.around, nil)
    local room = ask(1, "chat", "send", n[2], 1, "hello")[1]
    eq(room > 0, true)
    for _, what in ipairs({ "group", "react", "nick", "theme", "pin", "typing", "report" }) do
        eq(ask(1, "chat", what, room), "silent")
    end
    eq(select(2, ask(1, "chat", "send", n[2], 3, "1.0 2.0")), "chat_bad")
    eq(ask(1, "self", "passcode", false, "1234"), "silent")
    eq(select(2, ask(1, "plan", "save", false, room, "Party", "", os.time() + 7200, 15, 0, 420)), "plan_gone")
    local id = tap(1, "dial", n[2])
    tap(2, "answer", id)
    eq(tap(2, "speaker", id, true), false)
    eq(select(2, tap(1, "dial", n[3])), "call_two")
end)

test("old_messages_and_calls_are_cleaned_once_a_day", function()
    town()
    Config.CleanAt = "00:00"
    pass(200000)
    eq(world.cleaned, "messages reactions calls unsent plans bills payers posts marks stories songs desk-messages desk-writers desk-requests ")
end)

local function bank(id, what, ...)
    world.sent = {}
    fire(id, "bank", 5, what, ...)
    local answer = last("answer", id)
    if not answer then
        return "silent"
    end
    return answer[4], key(answer[5]), answer[6]
end

local REF <const> = "abcdefgh12345678"

test("the_bank_app_shows_accounts_and_their_history", function()
    town()
    local look = bank(1, "look")
    eq(look.accounts, { { "1000000001", false, "Main", "#0aaffb", 5000 } })
    eq({ look.sign, look.phones, look.page }, { "$", true, 25 })
    eq(bank(1, "past", "1000000001")[1], { 7, 1, "transfer", -5, 10, false, "1000000002", false, false, false })
    eq(world.bank.asked[1], { "past", "1000000001", false, 25 })
    eq(select(2, bank(1, "past", "1000000002")), "bank_not_yours")
    for _, bad in ipairs({ "", "1 or 1", ("1"):rep(21), {}, 5 }) do
        eq(select(2, bank(1, "past", bad)), "failed")
    end
    eq(select(2, bank(1, "past", "1000000001", "x")), "failed")
    world.bank.on = false
    eq(select(2, bank(1, "look")), "bank_not_ready")
end)

test("money_goes_to_a_phone_number_or_an_account_once", function()
    local n = town()
    eq(bank(1, "who", "1000000001", "phone", n[2], 500), { "1000000002", "char:2", false, 3 })
    eq(bank(1, "who", "1000000001", "account", "1000000002"), { "1000000002", "char:2", false, 0 })
    local paid = bank(1, "pay", "1000000001", "phone", n[2], 500, " lunch ", REF)
    eq({ paid[2], paid[3], world.bank.money["char:one"], world.bank.money["char:2"] }, { false, 3, 4500, 600 })
    eq(world.bank.asked[1][4], "lunch")
    eq(bank(1, "pay", "1000000001", "phone", n[2], 500, "lunch", REF)[1], paid[1])
    eq(world.bank.money["char:one"], 4500)
    eq(bank(2, "pay", "1000000002", "phone", n[1], 1, "", REF)[1] ~= paid[1], true)
end)

test("amounts_and_refs_that_no_page_sends_never_reach_the_bank", function()
    local n = town()
    for _, bad in ipairs({ 0, -5, 1.5, 0 / 0, math.huge, "5", 1e13, {}, true }) do
        eq(select(2, bank(1, "pay", "1000000001", "phone", n[2], bad, "", REF)), "bank_bad_amount")
    end
    for _, bad in ipairs({ "", "short", "has space 123", ("a"):rep(33), 5 }) do
        eq(select(2, bank(1, "pay", "1000000001", "phone", n[2], 5, "", bad)), "failed")
    end
    eq(select(2, bank(1, "pay", "1000000001", "char", "char:2", 5, "", REF)), "bank_refused")
    eq(select(2, bank(1, "pay", "1000000001", "account", "main:char:2", 5, "", REF)), "bank_bad_number")
    eq(#world.bank.asked, 0)
end)

test("the_bank_says_no_with_a_number_or_its_own_words", function()
    local n = town()
    world.bank.why, world.bank.extra = "most", 300
    local _, why, extra = bank(1, "pay", "1000000001", "phone", n[2], 500, "", REF)
    eq({ why, extra }, { "bank_most", 300 })
    world.bank.why, world.bank.extra = "something_new", nil
    eq(select(2, bank(1, "pay", "1000000001", "phone", n[2], 500, "", REF)), "bank_refused")
    world.bank.why = "The vault is on fire"
    eq(select(2, bank(1, "pay", "1000000001", "phone", n[2], 500, "", REF)), "The vault is on fire")
end)

test("guessing_phone_numbers_ends", function()
    town()
    for _ = 1, Config.Bank.wrong.most do
        eq(select(2, bank(1, "who", "1000000001", "phone", "0000000000")), "number_none")
    end
    local _, why, extra = bank(1, "who", "1000000001", "phone", "0000000000")
    eq({ why, extra }, { "bank_wrong_numbers", 5 })
end)

test("money_that_comes_in_is_told_and_the_rest_only_to_an_open_phone", function()
    town()
    local told
    local function change(identifier, kind, amount, own)
        world.sent = {}
        told = world.bank.change({ identifier = identifier, number = 1000000002, kind = kind, amount = amount, after = 9, person = "Player 1", own = own })
        return last("push", 2)
    end
    local push = change("char:2", "transfer", 50)
    eq({ push[3], push[4], push[5], push[6], push[7], push[8], push[10], push[11] }, { "bank", "1000000002", "transfer", 50, 9, "Player 1", true, "$" })
    eq(told, true)
    eq(change("char:2", "script", 50), nil)
    eq(told, false)
    eq(change("char:2", "transfer", 50, true), nil)
    eq(told, false)
    local carries = Config.FrameworkCounts
    Config.FrameworkCounts = function() return {} end
    eq({ change("char:2", "transfer", 50) == nil, told }, { Config.NeedItem == true, Config.NeedItem ~= true })
    Config.FrameworkCounts = carries
    eq(change("char:2", "transfer", -50), nil)
    eq(change("char:nobody", "transfer", 50), nil)
    fire(2, "open", true, 1, false, true)
    bank(2, "look")
    eq(change("char:2", "script", 50)[10], false)
    eq(told, false)
    eq(change("char:2", "transfer", 50, true)[10], false)
    fire(2, "open", false, 1, false)
    eq(change("char:2", "script", 50), nil)
end)

test("a_bank_that_takes_no_orders_from_a_phone_shows_accounts_only", function()
    town()
    local look = Config.BankLook
    Config.BankLook = function(id)
        local out = look(id)
        out.sends, out.typed, out.recent = false, false, { { number = 1000000002 } }
        return out
    end
    local got = bank(1, "look")
    eq({ got.sends, got.typed, got.phones, #got.recent, #got.accounts }, { false, false, false, 0, 1 })
    Config.BankLook = function() return nil, "not_ready" end
    eq(select(2, bank(1, "look")), "bank_not_ready")
end)

test("a_phone_can_pay_accounts_only_or_have_no_bank_at_all", function()
    local n = town(function() Config.Features.phoneNumber = false end)
    eq(select(2, bank(1, "who", "1000000001", "phone", n[2])), "bank_refused")
    eq(bank(1, "look").phones, false)
    town(function()
        for _, app in ipairs(Config.Apps) do
            if app.id == "bank" then
                app.enable = false
            end
        end
    end)
    eq(world.net.bank, nil)
    n = town(function() Config.Features.transfer = false end)
    eq(bank(1, "look").accounts[1][1], "1000000001")
    eq(bank(1, "who", "1000000001", "phone", n[2]), "silent")
    eq(bank(1, "pay", "1000000001", "phone", n[2], 5, "", REF), "silent")
end)

--@ With a room of two, or of everybody given
local function chatting(n, group)
    if group then
        return (ask(1, "chat", "group", "Trip", nil, group))
    end
    return ask(1, "chat", "send", n[2], 1, "hello")[1]
end

local ONE <const>, TWO <const> = "1000000001", "1000000002"

test("asking_for_money_in_a_chat_is_paid_once_and_everybody_sees_it", function()
    local n = town()
    local room = chatting(n)
    local made = ask(1, "bill", "make", room, ONE, 40, " noodles ", false)
    eq(made[2]:match("^%d+ (.+)$"), "40 1 noodles")
    local arrived = pushed(2, "message")[1]
    eq({ arrived[5][3], arrived[5][4] }, { 8, made[2] })
    local id = math.tointeger(made[2]:match("^%d+"))
    eq(ask(2, "bill", "look", { id + 0.0 })[1], { id, 1, ONE, 40, "noodles", false, { { 2, 0 } } })
    eq(select(2, ask(3, "bill", "pay", id, "1000000001")), "bill_gone")
    eq(ask(3, "bill", "look", { id }), {})
    eq(select(2, ask(1, "bill", "pay", id, ONE)), "bill_gone")
    eq(ask(2, "bill", "pay", id, TWO)[2], false)
    eq({ world.bank.money["char:one"], world.bank.money["char:2"] }, { 5040, 60 })
    eq({ select(4, table.unpack(pushed(1, "bill")[1])) }, { id, 2, 1 })
    eq(select(2, ask(2, "bill", "pay", id, TWO)), "bill_paid")
    eq(select(2, ask(2, "bill", "refuse", id)), "bill_gone")
    eq(world.bank.money["char:2"], 60)
end)

test("a_bill_the_bank_paid_but_nobody_wrote_down_is_not_paid_twice", function()
    local n = town()
    local room = chatting(n)
    ask(1, "bill", "make", room, ONE, 40, "", false)
    local id, bill = next(world.db.bills)
    ask(2, "bill", "pay", id, TWO)
    bill.people[2] = 0
    ask(2, "bill", "pay", id, TWO)
    eq({ bill.people[2], world.bank.money["char:2"] }, { 1, 60 })
end)

test("a_bill_that_was_paid_from_another_account_is_paid", function()
    local n = town()
    local room = chatting(n)
    ask(1, "bill", "make", room, ONE, 40, "", false)
    local id, bill = next(world.db.bills)
    local look, pending = Config.BankLook, false
    Config.BankLook = function(playerId)
        local out = look(playerId)
        table.insert(out.accounts, 1, { number = "1000000009", balance = 7 })
        return out
    end
    local tried = {}
    Config.BankPay = function(_, from)
        tried[#tried + 1] = tostring(from)
        if tostring(from) ~= TWO then
            return false, "ref_used"
        end
        if pending == nil then
            return false, "database"
        end
        return true, 7, pending, 0
    end
    pending = nil
    eq(select(2, ask(2, "bill", "pay", id, TWO)), "bank_database")
    eq(select(2, ask(2, "bill", "pay", id, "1000000009")), "bank_database")
    eq(bill.people[2], 0)
    tried = {}
    pending = true
    eq(select(2, ask(2, "bill", "pay", id, "1000000009")), "bank_busy")
    eq(bill.people[2], 0)
    pending = false
    eq(select(2, ask(2, "bill", "pay", id, "1000000009")), "bill_paid")
    eq({ bill.people[2], tried }, { 1, { TWO, TWO } })
end)

--@ An envelope of player 1, the number of its message and what the page got
local function wrapped(room, amount, shares, random)
    local made, why = ask(1, "envelope", "make", room, ONE, amount, shares, random, "Good luck", "sun", REF)
    return made and made[4], why, made
end

local function due(id, ...)
    return ask(id, "billing", ...)
end

test("the_bills_page_shows_what_is_open_and_only_the_sources_of_the_config", function()
    town()
    world.billing.add(1, "char:one", 500)
    world.billing.add(2, "char:one", 80, { state = "asked", kind = "invoice", left = false, note = "Oil" })
    world.billing.add(3, "char:2", 70)
    world.billing.add(4, "char:one", 90, { state = "paid", owed = 0, closed = 2000 })
    local look = due(1, "look")
    eq(look.bills, {
        { 2, "invoice", "asked", 80, 80, false, 1002, false, "Police", "Officer", { { "Speeding", 80 } }, "Oil" },
        { 1, "fine", "open", 500, 500, 600, 1001, false, "Police", "Officer", { { "Speeding", 500 } }, false },
    })
    eq(look.sources, { { "bank", false, 900 }, { "77", "Savings", 5 } })
    eq(look.can, { pay = true, part = true, all = true, answer = true, history = true, pair = true, group = true, sign = "$" })
    eq(due(1, "past")[1][1], 4)
    eq(due(1, "past", 4) ~= false, true)
    eq(world.billing.asked[#world.billing.asked], { "bills", 4 })
    eq(select(2, due(1, "past", "x")), "failed")
    world.billing.on = false
    for _, what in ipairs({ "look", "past" }) do
        eq(select(2, due(1, what)), "due_not_ready")
    end
end)

test("a_phone_knows_from_the_start_whether_there_are_bills", function()
    town()
    eq(world.chatIsOff, true)
    local function first(before)
        town(before)
        world.sent = {}
        fire(1, "open", true, 1, false, true)
        return last("open", 1)[5].dues or false
    end
    eq(first(), { pair = true, group = true, sign = "$" })
    eq(first(function() Config.Billing.chats.pair = false end), { pair = false, group = true, sign = "$" })
    eq(first(function() Config.Features.billingChat = false end), { pair = false, group = false, sign = "$" })
    eq(first(function() Config.Features.billing = false end), false)
end)

test("a_bill_is_paid_once_from_a_source_that_is_allowed", function()
    town()
    world.billing.add(1, "char:one", 500)
    world.billing.add(2, "char:one", 80)
    eq(select(2, due(1, "pay", 1, false, "money", REF)), "due_account_gone")
    eq(select(2, due(1, "pay", 1, false, "12345", REF)), "due_account_gone")
    eq(select(2, due(1, "pay", 1, false, {}, REF)), "due_account_gone")
    for _, bad in ipairs({ 0, -5, 1.5, "5", 0 / 0 }) do
        eq(select(2, due(1, "pay", 1, bad, "bank", REF)), "due_bad_amount")
    end
    for _, bad in ipairs({ "1", 0, 1.5, {} }) do
        eq(select(2, due(1, "pay", bad, false, "bank", REF)), "due_bill_gone")
    end
    eq(select(2, due(1, "pay", 1, false, "bank", "x")), "failed")
    eq(#world.billing.asked, 0)
    eq(due(1, "pay", 1, 200, "bank", REF), { 200, false })
    eq(due(1, "pay", 1, 200, "bank", REF), { 200, false })
    eq({ world.billing.bills[1].owed, #world.billing.asked }, { 300, 1 })
    eq(due(1, "pay", false, false, "77", REF .. "b"), { 380, false })
    eq(select(2, due(1, "pay", 1, false, "bank", REF .. "c")), "due_bill_over")
end)

test("a_payment_nobody_is_sure_about_waits_and_is_not_made_again", function()
    town()
    world.billing.add(1, "char:one", 500)
    world.billing.why = "pay_waits"
    eq(due(1, "pay", 1, 200, "bank", REF), { 200, true })
    world.billing.why = nil
    eq(due(1, "pay", 1, 200, "bank", REF), { 200, true })
    eq(#world.billing.asked, 1)
    for why, key_ in pairs({ no_money = "due_no_money", something = "due_refused", ["Your card is blocked"] = "Your card is blocked" }) do
        world.billing.why = why
        eq(select(2, due(1, "pay", 1, 200, "bank", REF .. "d")), key_)
    end
end)

test("the_config_and_the_bills_turn_off_what_a_phone_can_do", function()
    town()
    world.billing.add(1, "char:one", 500)
    world.billing.info.part, world.billing.info.all = false, false
    eq(select(2, due(1, "pay", 1, 200, "bank", REF)), "due_refused")
    eq(select(2, due(1, "pay", false, false, "bank", REF)), "due_refused")
    world.billing.info.pay = false
    eq(select(2, due(1, "pay", 1, false, "bank", REF)), "due_refused")
    eq({ due(1, "look").can.pay, #due(1, "look").sources }, { false, 0 })
    town(function()
        for _, name in ipairs({ "billingPay", "billingAnswer", "billingHistory" }) do
            Config.Features[name] = false
        end
    end)
    for _, what in ipairs({ "pay", "send", "cards", "cover", "answer", "past" }) do
        eq(due(1, what, 1, false, "bank", REF), "silent")
    end
    eq(type(due(1, "look")), "table")
    town(function() Config.Features.billing = false end)
    eq(world.net.billing, nil)
end)

test("an_invoice_is_accepted_or_refused", function()
    town()
    world.billing.add(1, "char:one", 500, { state = "asked" })
    world.billing.add(2, "char:one", 500, { state = "asked" })
    eq({ due(1, "answer", 1, true), due(1, "answer", 2, false) }, { true, true })
    eq({ world.billing.bills[1].state, world.billing.bills[2].state }, { "open", "declined" })
    eq(select(2, due(1, "answer", 1, true)), "due_bill_gone")
    eq(select(2, due(1, "answer", 1, "yes")), "due_bill_gone")
end)

test("a_bill_in_a_chat_is_paid_by_somebody_there_and_never_twice", function()
    local n = town()
    ask(2, "self", "profile", "Name 2", "", false)
    world.billing.add(1, "char:one", 500)
    local room = ask(1, "chat", "group", "Friends", false, { n[2], n[3] })
    eq(select(2, due(2, "send", room, 1)), "due_bill_gone")
    local sent = due(1, "send", room, 1)
    local message = sent[2]
    eq({ sent[1], sent[3] }, { room, "1 500 Police" })
    eq(due(3, "cards", room, { message + 0.0, "x" }), { { message, "open", 500, 500, "Police", "Speeding", 1, {}, false } })
    eq(due(4, "cards", room, { message }), {})
    eq(select(2, due(4, "cover", room, message, false, "bank", REF)), "due_bill_gone")
    fire(1, "open", true, 1, false, false)
    local value = due(2, "cover", room, message, 200, "bank", REF)
    eq({ value[1], value[2], value[3][4], value[3][8] }, { 200, false, 300, { { 2, 200 } } })
    eq(#pushed(3, "duecard"), 1)
    eq({ pushed(3, "duecard")[1][4][4], #pushed(4, "duecard") }, { 300, 0 })
    eq({ select(4, table.unpack(pushed(1, "due")[1])) }, { "covered", 1, 200, "Police", "Name 2", true, "$", true })
    eq(due(2, "cover", room, message, 200, "bank", REF)[1], 200)
    eq({ world.billing.bills[1].owed, #world.db.payers, #pushed(1, "due") }, { 300, 1, 0 })
    eq(due(3, "cover", room, message, false, "bank", REF)[1], 300)
    eq(select(2, due(2, "cover", room, message, false, "bank", REF .. "b")), "due_bill_over")
    eq(due(1, "cards", room, { message })[1][8], { { 2, 200 }, { 3, 300 } })
    eq(select(2, due(1, "send", room, 1)), "due_bill_over")
end)

test("the_owner_pays_a_bill_of_a_chat_like_every_other", function()
    local n = town()
    world.billing.add(1, "char:one", 500)
    local sent = due(1, "send", n[2], 1)
    eq(due(1, "cover", sent[1], sent[2], false, "bank", REF)[1], 500)
    eq({ #world.db.payers, world.billing.asked[1][1] }, { 0, "pay" })
end)

test("somebody_who_paid_is_told_and_written_down_when_the_bank_is_done", function()
    local n = town()
    ask(2, "self", "profile", "Name 2", "", false)
    local bill = world.billing.add(1, "char:one", 500)
    local sent = due(1, "send", n[2], 1)
    fire(1, "open", true, 1, false, false)
    world.sent, world.billing.why = {}, "pay_waits"
    eq(due(2, "cover", sent[1], sent[2], 200, "bank", REF)[2], true)
    eq({ #pushed(1, "due"), #(world.db.payers or {}) }, { 0, 0 })
    world.billing.changed("paid", bill, 50)
    eq(#(world.db.payers or {}), 0)
    world.sent = {}
    world.billing.changed("paid", bill, 200)
    pass(100)
    eq({ #world.db.payers, pushed(1, "due")[1][4], pushed(1, "due")[1][6] }, { 1, "covered", 200 })
    world.sent = {}
    world.billing.changed("paid", bill, 200)
    pass(100)
    eq({ #world.db.payers, pushed(1, "due")[1][4] }, { 1, "changed" })
end)

test("bills_that_can_not_be_read_right_now_are_no_empty_list", function()
    local n = town()
    world.billing.add(1, "char:one", 500)
    local sent = due(1, "send", n[2], 1)
    Config.BillingBills = function() return nil, "not_ready" end
    eq({ select(2, due(1, "look")), select(2, due(1, "past")) }, { "due_not_ready", "due_not_ready" })
    world.billing.on = false
    eq(select(2, due(1, "cards", sent[1], { sent[2] })), "due_not_ready")
end)

test("phones_hear_of_the_bills_once_they_have_really_started", function()
    town()
    world.billing.on = false
    world.sent = {}
    for _, run in ipairs(world.handlers.onResourceStart) do
        run(Config.BillingResource)
    end
    pass(300)
    eq(#pushed(1, "dues"), 0)
    world.billing.on = true
    pass(300)
    eq(pushed(-1, "dues")[1][4].sign, "$")
end)

test("who_paid_has_no_name_in_a_chat_they_are_not_in", function()
    local n = town()
    world.billing.add(1, "char:one", 500)
    local one, two = due(1, "send", n[2], 1), due(1, "send", n[3], 1)
    due(2, "cover", one[1], one[2], 200, "bank", REF)
    eq(due(3, "cards", two[1], { two[2] })[1][8], { { 0, 200 } })
end)

test("money_that_left_is_never_told_as_a_mistake", function()
    local n = town()
    world.billing.add(1, "char:one", 500)
    local sent = due(1, "send", n[2], 1)
    Config.DatabaseAddPayer = function() error("no database") end
    eq(due(2, "cover", sent[1], sent[2], false, "bank", REF), { 500, false, false })
    eq(world.billing.bills[1].state, "paid")
end)

test("bills_go_only_to_the_chats_the_config_allows", function()
    local n = town(function() Config.Billing.chats = { pair = false, group = true } end)
    world.billing.add(1, "char:one", 500)
    eq(select(2, due(1, "send", n[2], 1)), "due_refused")
    local pair = ask(1, "chat", "send", n[2], 1, "hello", false)[1]
    eq(select(2, due(1, "send", pair, 1)), "due_refused")
    local room = ask(1, "chat", "group", "Friends", false, { n[2], n[3] })
    eq(due(1, "send", room, 1)[1], room)
    world.billing.info.others = false
    eq(select(2, due(1, "send", room, 1)), "due_refused")
end)

test("a_new_bill_is_told_by_the_phone_or_by_the_bills_and_not_by_both", function()
    town()
    local bill = world.billing.add(1, "char:one", 500)
    world.sent = {}
    eq(world.billing.changed("new", bill), true)
    eq({ select(4, table.unpack(pushed(1, "due")[1])) }, { "new", 1, 500, "Police", false, true, "$", true })
    eq(world.billing.changed("paid", bill), false)
    eq(#pushed(1, "due"), 1)
    world.players[1].items = {}
    eq(world.billing.changed("new", bill), false)
    world.players[1].items = { tool_phone = 1 }
    Config.Billing.notify.new = false
    eq(world.billing.changed("new", bill), false)
    bill.player = "char:away"
    eq(world.billing.changed("cancelled", bill), false)
end)

test("other_resources_send_a_bill_to_a_chat_too", function()
    local n = town()
    world.billing.add(1, "char:one", 500)
    local got
    CreateThread(function() got = { world.api.sendBill(1, 1, n[2]) } end)
    pass(2000)
    eq(got[1] > 0, true)
end)

test("a_phone_knows_how_its_bank_writes_before_the_app_is_opened", function()
    local function first(wrapping, enabled)
        start(function()
            Config.Features.envelopes = enabled
        end)
        world.bank.wrapping = wrapping
        fire(1, "open", true, 1, false, true)
        local data = last("open", 1)[5]
        return { data.bank, data.sign, data.format, data.wraps or false }
    end
    eq(first(true, true), { true, "$", "###", true })
    eq(first(false, true), { true, "$", "###", false })
    eq(first(true, false), { true, "$", "###", false })
end)

test("an_envelope_in_a_chat_is_opened_once_by_whoever_is_in_it", function()
    local n = town()
    local room = chatting(n)
    local message, _, made = wrapped(room, 90, 5, true)
    eq({ made[5], pushed(2, "message")[1][5][3], pushed(2, "message")[1][5][4] }, { tostring(made[1]), 10, made[5] })
    eq({ world.bank.envelopes[made[1]].shares, world.bank.envelopes[made[1]].random, world.bank.money["char:one"] }, { 1, false, 4910 })
    eq(ask(2, "envelope", "look", room, { message + 0.0 }), { { message, "open", 1, 1, 90, false, false, 99, "Good luck", "sun", false } })
    eq(ask(3, "envelope", "look", room, { message }), {})
    eq(select(2, ask(3, "envelope", "open", room, message)), "bank_envelope_gone")
    eq(select(2, ask(3, "envelope", "one", room, message)), "bank_envelope_gone")
    eq(select(2, ask(1, "envelope", "open", room, message)), "bank_envelope_own")
    local got = ask(2, "envelope", "open", room, message)
    eq({ got[1], got[2], got[3][2], got[3][7] }, { 90, false, "empty", 90 })
    eq({ select(4, table.unpack(pushed(1, "envelope")[1])) }, { room, message, 0, "empty" })
    eq({ ask(2, "envelope", "open", room, message)[2], #pushed(1, "envelope") }, { true, 0 })
    eq(ask(1, "envelope", "one", room, message)[2], { { "P2", 90, 5, false, false } })
end)

test("an_envelope_is_known_by_its_message_after_a_restart_too", function()
    local n = town()
    local room = chatting(n)
    local other = ask(1, "chat", "send", n[3], 1, "hello")[1]
    local message, _, made = wrapped(room, 90, 1)
    pass(5000)
    local text = ask(1, "chat", "send", n[2], 1, made[5])[2]
    pass(5000)
    --@ The same envelope in a message nobody remembers
    CreateThread(function() message = PhoneChats.post(PhoneChats.enter({ uid = 1 }, room), 1, 10, made[5]) end)
    pass(5000)
    for _ = 1, 2 do
        eq(#ask(2, "envelope", "look", room, { message, text, 7, "x", {} }), 1)
    end
    eq(ask(1, "envelope", "look", other, { message }), {})
    eq(select(2, ask(3, "envelope", "open", other, message)), "bank_envelope_gone")
    eq(ask(2, "chat", "clear", room), 0)
    eq(ask(2, "envelope", "look", room, { message }), {})
    world.bank.on = false
    eq({ ask(1, "envelope", "look", room, { message }) }, { false, "bank_not_ready" })
    eq(select(2, ask(1, "envelope", "open", room, message)), "bank_not_ready")
end)

test("an_envelope_for_a_group_hides_how_much_is_in_it_until_it_is_empty", function()
    local n = town()
    local room = chatting(n, { n[2], n[3] })
    local message = wrapped(room, 90, 2, true)
    eq({ ask(1, "envelope", "look", room, { message })[1][5], ask(2, "envelope", "look", room, { message })[1][5] }, { 90, false })
    ask(2, "envelope", "open", room, message)
    eq({ #pushed(1, "envelope"), #pushed(3, "envelope"), pushed(3, "envelope")[1][6] }, { 1, 1, 1 })
    ask(3, "envelope", "open", room, message)
    eq(ask(2, "envelope", "look", room, { message })[1][5], 90)
end)

test("an_envelope_that_is_sent_again_is_the_same_one_with_one_message", function()
    local n = town()
    local room = chatting(n)
    world.bank.lost = true
    local message, _, made = wrapped(room, 90, 1)
    eq({ #world.bank.asked, world.bank.money["char:one"], message ~= nil }, { 2, 4910, true })
    local again = select(3, wrapped(room, 90, 1))
    eq({ again[1], again[4], again[5], world.bank.money["char:one"], #pushed(2, "message") }, { made[1], message, made[5], 4910, 0 })
    pass(3 * 3600000)
    again = select(3, wrapped(room, 90, 1))
    eq({ again[1], again[4], world.bank.money["char:one"], #pushed(2, "message") }, { made[1], nil, 4910, 0 })
end)

test("an_envelope_nobody_can_read_right_now_is_not_told_as_gone", function()
    local n = town()
    local room = chatting(n)
    local message = wrapped(room, 90, 1)
    for _, why in ipairs({ "database", "not_ready" }) do
        world.bank.unread = why
        eq({ ask(2, "envelope", "look", room, { message }) }, { false, "bank_" .. why })
    end
    world.bank.unread = "envelope_gone"
    eq(ask(2, "envelope", "look", room, { message }), {})
    world.bank.unread = nil
    eq(#ask(2, "envelope", "look", room, { message }), 1)
end)

test("an_envelope_the_bank_refuses_leaves_no_message", function()
    local n = town()
    local room = chatting(n)
    for _, one in ipairs({ { "envelope_day", 10, "bank_envelope_day" }, { "approval_transfer", nil, "bank_approval_transfer" }, { "database", nil, "bank_database" } }) do
        world.bank.why, world.bank.extra = one[1], one[2]
        eq(select(2, wrapped(room, 90, 1)), one[3])
        eq(#pushed(2, "message"), 0)
    end
    world.bank.why = nil
    eq(select(2, ask(1, "envelope", "make", room, ONE, 0, 1, false, "", "sun", REF)), "bank_bad_amount")
    eq(select(2, ask(1, "envelope", "make", room, ONE, 5, 1, false, "", "sun", "x")), "failed")
    eq(select(2, ask(1, "envelope", "make", room, ONE, 5, 1, false, ("x"):rep(61), "sun", REF)), "failed")
    eq(select(2, ask(3, "envelope", "make", room, "1000000003", 5, 1, false, "", "sun", REF)), "chat_gone")
    local made = ask(1, "envelope", "make", room, ONE, 5, 1, false, "", "<b>", REF)
    eq({ world.bank.envelopes[made[1]].design, world.bank.envelopes[made[1]].wish == nil }, { "wave", true })
    eq(select(2, ask(1, "chat", "send", n[2], 10, tostring(made[1]))), "chat_bad")
end)

test("what_somebody_got_is_theirs_even_when_the_card_can_not_be_read", function()
    local n = town()
    local room = chatting(n)
    local message = wrapped(room, 90, 1)
    world.bank.blind = true
    eq(ask(2, "envelope", "open", room, message), { 90, false, false })
end)

test("the_sign_of_a_shop_is_scanned_and_paid", function()
    town()
    world.bank.has = { signs = true }
    eq({ bank(1, "look").signs, bank(1, "sign") }, { true, {} })
    world.bank.shop, world.bank.price = "bakery", 40
    eq(bank(1, "sign"), { { "bakery", "Shop", "Two", 40 } })
    eq(bank(1, "who", ONE, "sign", "bakery", 40), { TWO, "char:2", false, 3 })
    eq(bank(1, "pay", ONE, "sign", "bakery", 40, "", REF)[2], false)
    eq({ world.bank.money["char:one"], world.bank.money["char:2"] }, { 4960, 140 })
    world.bank.shop = "garage"
    eq(select(2, bank(1, "who", ONE, "sign", "bakery", 40)), "bank_too_far")
    eq(select(2, bank(1, "pay", ONE, "sign", "bakery", 40, "", REF .. "b")), "bank_too_far")
    eq(select(2, bank(1, "pay", ONE, "sign", {}, 40, "", REF .. "c")), "bank_refused")
end)

test("a_transfer_repeats_until_somebody_ends_it", function()
    local n = town()
    world.bank.has = { schedule = { daily = true, weekly = false, monthly = true, least = 5 } }
    eq(bank(1, "look").schedule, world.bank.has.schedule)
    eq(bank(1, "again", ONE, "phone", n[2], 50, "monthly", 0, " rent "), { 40, false, 0, 77 })
    eq(world.bank.asked[1], { "repeat", ONE, "char:2", 50, "monthly", 0, "rent" })
    eq(bank(1, "repeats", ONE), { { 40, 50, TWO, "Two", false, true, "monthly", 77, false, false, false } })
    eq(select(2, bank(1, "repeats", TWO)), "bank_not_yours")
    eq(select(2, bank(1, "stop", 41)), "bank_schedule_gone")
    eq({ bank(1, "stop", 40), #bank(1, "repeats", ONE) }, { true, 0 })
    for _, bad in ipairs({ { "hourly", 0 }, { "daily", -1 }, { "daily", 1.5 }, { 1, 0 } }) do
        eq(select(2, bank(1, "again", ONE, "phone", n[2], 50, bad[1], bad[2], "")), "failed")
    end
    eq(select(2, bank(1, "again", ONE, "sign", "bakery", 50, "daily", 0, "")), "failed")
    eq(#world.bank.asked, 1)
    --@ The bank has no reference for these, so without an answer it must not be sent again
    world.bank.why = "database"
    eq(select(2, bank(1, "again", ONE, "account", TWO, 50, "daily", 3, "")), "bank_repeat_unknown")
    eq(#world.bank.asked, 2)
    world.bank.why, world.bank.extra = "schedule_most", 5
    eq({ select(2, bank(1, "again", ONE, "account", TWO, 50, "daily", 3, "")) }, { "bank_schedule_most", 5 })
end)

test("what_waits_for_a_second_person_is_answered_on_the_phone", function()
    town()
    eq(bank(1, "look").approvals, false)
    world.bank.has = { approvals = { { id = 9, kind = "transfer", number = 1000000001, amount = 60000, who = "Two", other = 1000000002, person = "Three", till = 88 }, { id = 10, kind = "payall", number = 1000000001, amount = 5, me = true, people = 4, till = 89 } } }
    eq(bank(1, "look").approvals, {
        { 9, "transfer", ONE, 60000, "Two", false, TWO, false, "Three", false, false, 88 }, { 10, "payall", ONE, 5, false, true, false, 4, false, false, false, 89 },
    })
    eq(bank(1, "judge", 9, true), true)
    eq(world.bank.asked[1], { "answer", 9, true })
    eq({ select(2, bank(1, "judge", 9, 1)), select(2, bank(1, "judge", "9", true)) }, { "failed", "failed" })
    world.bank.why = "approval_gone"
    eq(select(2, bank(1, "judge", 9, false)), "bank_approval_gone")
end)

test("envelopes_signs_repeating_and_approvals_have_a_switch_each", function()
    local has = { signs = true, envelope = { most = 1, shares = 2 }, schedule = { daily = true }, approvals = {} }
    local n = town(function()
        for _, name in ipairs({ "envelopes", "signs", "schedules", "approvals" }) do
            Config.Features[name] = false
        end
    end)
    world.bank.has = has
    local look = bank(1, "look")
    eq({ look.signs, look.envelope, look.schedule, look.approvals }, { false, false, false, false })
    eq({ bank(1, "sign"), bank(1, "repeats", ONE), bank(1, "again", ONE, "phone", n[2], 5, "daily", 0, ""), bank(1, "stop", 1), bank(1, "judge", 1, true) },
        { "silent", "silent", "silent", "silent", "silent" })
    eq(select(2, bank(1, "who", ONE, "sign", "bakery")), "bank_refused")
    eq(world.net.envelope, nil)
    n = town(function() Config.Features.transfer = false end)
    world.bank.has = has
    look = bank(1, "look")
    eq({ look.signs, look.envelope, look.schedule, look.approvals }, { false, false, false, {} })
    eq({ bank(1, "sign"), ask(1, "envelope", "make", 1, ONE, 5, 1, false, "", "sun", REF) }, { "silent", "silent" })
end)

test("without_an_answer_the_bank_is_asked_once_more_with_the_same_ref", function()
    local n = town()
    world.bank.lost = true
    eq(bank(1, "pay", "1000000001", "phone", n[2], 500, "", REF)[2], false)
    eq({ #world.bank.asked, world.bank.asked[1][5] == world.bank.asked[2][5], world.bank.money["char:one"] }, { 2, true, 4500 })
    world.bank.asked, world.bank.why = {}, "database"
    eq(select(2, bank(1, "pay", "1000000001", "phone", n[2], 500, "", REF .. "b")), "bank_database")
    eq(#world.bank.asked, 2)
end)

test("a_payment_that_waits_for_a_second_person_is_not_paid_and_says_so", function()
    local n = town()
    local room = chatting(n)
    ask(1, "bill", "make", room, ONE, 40, "", false)
    local id, bill = next(world.db.bills)
    for _, why in ipairs({ "approval_asked", "approval_refused", "approval_over", "approval_most" }) do
        world.bank.why = why
        eq(select(2, bank(1, "pay", ONE, "phone", n[2], 500, "", REF)), "bank_" .. why)
        eq(select(2, ask(2, "bill", "pay", id, TWO)), "bank_" .. why)
    end
    eq({ bill.people[2], world.bank.money["char:one"] }, { 0, 5000 })
end)

test("money_the_bank_still_works_on_is_not_paid_yet", function()
    local n = town()
    local room = chatting(n)
    ask(1, "bill", "make", room, ONE, 40, "", false)
    local id, bill = next(world.db.bills)
    Config.BankPay = function() return true, 7, true, 0 end
    eq(ask(2, "bill", "pay", id, TWO)[2], true)
    eq(bill.people[2], 0)
    eq(#ask(1, "bill", "send", room, 2, ONE, 5, "", REF), 3)
    eq(#pushed(2, "message"), 0)
end)

--@ A bank with two accounts for player 2, that answers what is next in line and counts the money that really left
local function twoAccounts(answers)
    local look, refs = Config.BankLook, {}
    Config.BankLook = function(playerId)
        local out = look(playerId)
        table.insert(out.accounts, { number = "1000000009", balance = 700 })
        return out
    end
    local left = {}
    Config.BankPay = function(_, from, _, amount, _, ref)
        local before = refs[ref]
        if before then
            if before.from ~= from then
                return false, "ref_used"
            elseif before.why then
                return false, before.why
            end
            return true, 9, before.pending, 0
        end
        local why = table.remove(answers, 1)
        if why == "no_money" or why == "not_ready" then
            return false, why
        end
        refs[ref] = { from = from, why = why ~= "paid" and why ~= "pending" and why or nil, pending = why == "pending" }
        if why == "paid" or why == "pending" then
            left[#left + 1] = { from, amount }
        end
        return Config.BankPay(_, from, _, amount, _, ref)
    end
    return left, refs
end

local function billed()
    local n = town()
    local room = chatting(n)
    ask(1, "bill", "make", room, ONE, 40, "", false)
    local id, bill = next(world.db.bills)
    return id, bill, room
end

test("a_bill_that_waits_for_a_second_person_is_not_paid_from_another_account", function()
    local id, bill = billed()
    local left, refs = twoAccounts({ "approval_asked", "paid" })
    eq(select(2, ask(2, "bill", "pay", id, TWO)), "bank_approval_asked")
    eq(select(2, ask(2, "bill", "pay", id, "1000000009")), "bank_approval_asked")
    eq({ left, bill.people[2] }, { {}, 0 })
    eq(select(2, ask(2, "bill", "refuse", id)), "bill_moving")
    for _, one in pairs(refs) do
        one.why = "approval_refused"
    end
    eq(ask(2, "bill", "pay", id, "1000000009")[1], 9)
    eq({ left, bill.people[2] }, { { { "1000000009", 40 } }, 1 })
end)

test("a_bill_the_second_person_said_no_to_can_be_paid_again", function()
    local id, bill = billed()
    local left, refs = twoAccounts({ "approval_asked", "paid" })
    ask(2, "bill", "pay", id, TWO)
    for _, one in pairs(refs) do
        one.why = "approval_over"
    end
    eq(select(2, ask(2, "bill", "pay", id, TWO)), "bank_approval_over")
    eq(ask(2, "bill", "pay", id, TWO)[1], 9)
    eq({ #left, bill.people[2] }, { 1, 1 })
end)

test("a_refused_payment_of_a_bill_leaves_the_choice_of_the_account_open", function()
    local id, bill = billed()
    local left = twoAccounts({ "no_money", "paid" })
    eq(select(2, ask(2, "bill", "pay", id, TWO)), "bank_no_money")
    eq(bill.tried[2].account, nil)
    eq(ask(2, "bill", "pay", id, "1000000009")[1], 9)
    eq(left, { { "1000000009", 40 } })
end)

test("a_payment_the_bank_works_on_is_marked_when_it_went_through", function()
    local id, bill = billed()
    local left, refs = twoAccounts({ "pending" })
    eq(ask(2, "bill", "pay", id, TWO)[2], true)
    pass(61000)
    eq({ bill.people[2], select(2, ask(2, "bill", "refuse", id)) }, { 0, "bill_moving" })
    for _, one in pairs(refs) do
        one.pending = false
    end
    world.sent = {}
    pass(61000)
    eq({ bill.people[2], #pushed(1, "bill"), #left }, { 1, 1, 1 })
end)

test("a_bank_that_is_away_at_the_second_look_says_nothing_about_the_first", function()
    local n = town()
    local tries = 0
    Config.BankPay = function()
        tries = tries + 1
        return false, tries == 1 and "database" or "not_ready"
    end
    eq(select(2, bank(1, "pay", ONE, "phone", n[2], 5, "", REF)), "bank_database")
end)

test("a_group_shares_a_bill_and_who_asked_can_take_it_back", function()
    local n = town()
    local room = chatting(n, { n[2], n[3], n[4] })
    eq(select(2, ask(1, "bill", "make", room, ONE, 10, "", {})), "bill_nobody")
    eq(select(2, ask(1, "bill", "make", room, ONE, 10, "", { 1, 5, 99 })), "bill_nobody")
    ask(1, "bill", "make", room, ONE, 10, "", { 2, 3.0, 3, 5, "x" })
    local id, bill = next(world.db.bills)
    eq(bill.people, { [2] = 0, [3] = 0 })
    eq(ask(3, "bill", "refuse", id), true)
    eq(#pushed(4, "bill"), 1)
    eq(select(2, ask(4, "bill", "pay", id, "1000000004")), "bill_gone")
    eq(select(2, ask(2, "bill", "close", id)), "bill_gone")
    eq(ask(1, "bill", "close", id), true)
    eq(select(2, ask(2, "bill", "pay", id, TWO)), "bill_gone")
    town(function() Config.Features.split = false end)
end)

test("only_an_own_account_and_a_real_amount_can_be_asked_for", function()
    local n = town()
    local room = chatting(n)
    eq(select(2, ask(1, "bill", "make", room, TWO, 10, "", false)), "bank_not_yours")
    for _, bad in ipairs({ 0, -4, 1.5, "10", false, 1e15 }) do
        eq(select(2, ask(1, "bill", "make", room, ONE, bad, "", false)), "bank_bad_amount")
    end
    eq(select(2, ask(3, "bill", "make", room, "1000000003", 10, "", false)), "chat_gone")
    eq(select(2, ask(1, "bill", "account", room, TWO)), "bank_not_yours")
    eq(ask(1, "bill", "account", room, ONE)[2], ONE)
    eq(select(2, ask(1, "chat", "send", room, 8, "5 5 1 fake")), "chat_bad")
    eq(select(2, ask(1, "chat", "send", room, 9, "5 2 100 fake")), "chat_bad")
    eq(next(world.db.bills), nil)
end)

test("money_sent_in_a_chat_leaves_one_slip", function()
    local n = town()
    local room = chatting(n)
    local paid = ask(1, "bill", "send", room, 2, ONE, 30, "taxi", REF)
    eq(paid[5], paid[1] .. " 2 30 taxi")
    eq(#pushed(2, "message"), 1)
    ask(1, "bill", "send", room, 2, ONE, 30, "taxi", "zzzzzzzz12345678")
    local again = ask(1, "bill", "send", room, 2, ONE, 30, "taxi", REF)
    eq({ again[1], again[4], again[5], #pushed(2, "message"), world.bank.money["char:2"] }, { paid[1], paid[4], paid[5], 0, 160 })
    pass(3 * 3600000)
    world.sent = {}
    again = ask(1, "bill", "send", room, 2, ONE, 30, "taxi", REF)
    eq({ again[1], again[4], #pushed(2, "message"), world.bank.money["char:2"] }, { paid[1], nil, 0, 160 })
    eq(select(2, ask(1, "bill", "send", room, 3, ONE, 30, "", "yyyyyyyy12345678")), "chat_gone")
    eq(select(2, ask(1, "bill", "send", room, 1, ONE, 30, "", "yyyyyyyy12345678")), "chat_gone")
    eq(ask(2, "chat", "block", n[1], true), true)
    eq(select(2, ask(1, "bill", "send", room, 2, ONE, 30, "", "xxxxxxxx12345678")), "chat_blocked")
    eq(world.bank.money["char:2"], 160)
end)

test("bills_have_a_limit_and_every_part_can_be_off", function()
    local n = town(function() Config.Bills.hour = 2 end)
    local room = chatting(n)
    ask(1, "bill", "make", room, ONE, 1, "", false)
    ask(1, "bill", "make", room, ONE, 1, "", false)
    eq(select(2, ask(1, "bill", "make", room, ONE, 1, "", false)), "bill_many")
    n = town(function()
        local F = Config.Features
        F.shareAccount, F.bills, F.chatMoney = false, false, false
    end)
    room = chatting(n)
    eq(ask(1, "bill", "account", room, ONE), "silent")
    eq(ask(1, "bill", "make", room, ONE, 1, "", false), "silent")
    eq(ask(1, "bill", "send", room, 2, ONE, 1, "", REF), "silent")
end)

local function share(id, ...)
    return ask(id, "share", ...)
end

test("a_contact_goes_to_somebody_nearby_who_says_yes", function()
    local n = town()
    world.at = { [1] = 0.0, [2] = 3.0, [3] = 9.0, [4] = 4.0 }
    world.bucket = { [4] = 7 }
    fire(2, "open", true, 1, false, true)
    eq(share(1, "near", "2,3,4,99"), { { 2, false, false, 3 } })
    ask(2, "self", "profile", "May", "", nil)
    eq(share(1, "near", "2,3,4,99"), { { 2, "May", false, 3 } })
    local id = share(1, "give", 2, "contact", n[1])
    local offer = pushed(2, "share")[1]
    eq({ offer[4], offer[5], offer[6], offer[8] }, { "offer", id, "Player 1", { "contact", n[1], "Player 1", false } })
    eq(select(2, share(3, "reply", id, true)), "share_late")
    eq(share(2, "reply", id, true), true)
    eq({ select(4, table.unpack(pushed(1, "share")[1])) }, { "answer", id, true })
    eq(select(2, share(2, "reply", id, true)), "share_late")
    eq(select(2, share(1, "give", 3, "contact", n[1])), "share_far")
    eq(select(2, share(1, "give", 1, "contact", n[1])), "share_far")
    eq(select(2, share(1, "give", 2, "contact", n[3])), "share_gone")
end)

test("who_does_not_want_it_or_blocked_somebody_gets_nothing", function()
    local n = town()
    fire(2, "open", true, 1, false, true)
    ask(2, "self", "settings", json.encode({ near = false }))
    eq(share(1, "near", "2,3"), { { 3, false, false, 0 } })
    eq(select(2, share(1, "give", 2, "contact", n[1])), "share_far")
    ask(3, "chat", "block", n[1], true)
    eq(share(1, "near", "2,3"), {})
    eq(math.type(share(1, "give", 3, "contact", n[1])), "integer")
    eq(#pushed(3, "share"), 0)
    n = town(function() Config.Share.offers = 2 end)
    share(1, "give", 4, "contact", n[1])
    share(1, "give", 4, "contact", n[1])
    eq(select(2, share(1, "give", 4, "contact", n[1])), "share_many")
end)

test("a_code_is_only_read_next_to_the_phone_that_shows_it", function()
    local n = town()
    world.at = { [1] = 0.0, [2] = 2.0, [3] = 5.0 }
    eq(select(2, share(1, "show", "account", TWO)), "bank_not_yours")
    eq(select(2, share(1, "show", "account", ONE, 0)), "bank_bad_amount")
    local token = share(1, "show", "account", ONE, 250)
    eq(#token, 16)
    eq(share(2, "scan", "1"), {})
    fire(1, "open", true, 1, false, true)
    eq(share(2, "scan", "1,3"), { { token, "account", false, false } })
    eq(share(3, "scan", "1"), {})
    eq(select(2, share(3, "take", token)), "share_far")
    eq(select(2, share(2, "take", "x")), "share_far")
    eq(share(2, "take", token), { "account", ONE, "Player 1", false, "###", 250 })
    eq(pushed(1, "share")[1][5], false)
    local next = share(1, "show", "contact", n[1])
    eq(select(2, share(2, "take", token)), "share_far")
    share(1, "hide")
    world.sent = {}
    world.net.share[2](1, 1, "show", "account", ONE)
    world.net.share[2](1, 2, "hide")
    pass(1000)
    eq(share(2, "scan", "1"), {})
    eq(select(2, share(2, "take", next)), "share_far")
    share(1, "show", "contact", n[1])
    pass((Config.Share.minutes + 2) * 60000)
    eq(share(2, "scan", "1"), {})
end)

test("sharing_can_be_off_and_hide_who_people_are", function()
    local n = town(function() Config.Share.names = false end)
    eq(share(1, "near", "2"), { { 2, false, false, 0 } })
    n = town(function() Config.Features.near = false end)
    eq({ share(1, "near", "2"), share(1, "give", 2, "contact", n[1]), #share(1, "show", "contact", n[1]) }, { "silent", "silent", 16 })
    n = town(function() Config.Features.codes = false end)
    eq({ share(1, "show", "contact", n[1]), share(1, "scan", "2") }, { "silent", "silent" })
    town(function() Config.Features.near, Config.Features.codes = false, false end)
    eq(world.net.share, nil)
end)

test("a_bill_from_before_somebody_came_is_not_shown_to_them", function()
    local n = town()
    local room = chatting(n, { n[2], n[3] })
    ask(1, "bill", "make", room, ONE, 10, "", { 2 })
    local id = next(world.db.bills)
    ask(1, "chat", "add", room, { n[4] })
    eq({ ask(4, "bill", "look", { id }), #ask(3, "bill", "look", { id }), #ask(2, "bill", "look", { id }) }, { {}, 1, 1 })
    ask(2, "bill", "refuse", id)
    eq({ #pushed(4, "bill"), #pushed(3, "bill") }, { 0, 1 })
end)

local function named(before)
    local n = town(before)
    for i = 1, 5 do
        ask(i, "self", "profile", "Name " .. i, "", false)
    end
    world.logs = {}
    return n
end

local function post(id, text, ...)
    local made, why = ask(id, "feed", "post", text, ...)
    pass(15000)
    return made and made[1], why, made
end

--@ A town where players can set up shops. The clock of the server can be moved with world.now
local function market(before)
    return town(function()
        Config.Features.shops = true
        if before then
            before()
        end
    end)
end

local function shop(id, ...)
    local value, why = ask(id, "shop", ...)
    local answer = last("answer", id)
    return value, why, answer and answer[6]
end

local function later(hours, run)
    local real = os.time
    os.time = function(...)
        return real(...) + (... == nil and hours * 3600 or 0)
    end
    local ok, why = pcall(run)
    os.time = real
    if not ok then
        error(why, 0)
    end
end

test("a_shop_is_pinned_found_and_paid_while_the_owner_is_away", function()
    market()
    local mine = shop(2, "mine")
    eq(mine, { 1, { 1, 3, 6, 12, 24 }, {} })
    local row = shop(2, "put", 1.0, 0.0, 0.0, " Som tam ", TWO, 40, 6)
    eq({ row[1], row[2], row[3], row[4], row[5] }, { 1, "Som tam", TWO, 40, 21600 })
    eq(world.logs[#world.logs]:sub(1, 11), "Shop pinned")
    eq(shop(1, "scan"), { { 1, 1.0, 0.0, 0.0, false, "Som tam", 40 } })
    eq(shop(2, "scan")[1][5], true)
    leave(2)
    eq(bank(1, "who", ONE, "shop", 1, 40), { TWO, "char:2", false, 3 })
    eq(bank(1, "pay", ONE, "shop", 1, 40, "", REF, TWO)[2], false)
    eq({ world.bank.money["char:one"], world.bank.money["char:2"] }, { 4960, 140 })
    eq(world.bank.asked[1][4], "Som tam")
end)

test("a_shop_that_changed_its_account_is_looked_at_again_before_anybody_pays", function()
    market()
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 3)
    eq(bank(1, "who", ONE, "shop", 1, 40)[1], TWO)
    for _, seen in ipairs({ "1000000003", false, 5 }) do
        eq(select(2, bank(1, "pay", ONE, "shop", 1, 40, "", REF, seen)), "shop_changed")
    end
    eq({ #world.bank.asked, world.bank.money["char:one"] }, { 0, 5000 })
    eq(bank(1, "pay", ONE, "shop", 1, 40, "", REF, TWO)[2], false)
end)

test("a_payment_at_a_shop_that_is_sent_again_is_the_same_one_whatever_happened_since", function()
    market()
    local told = {}
    Config.Hooks.ShopPaid = function(_, value, amount) told[#told + 1] = { value.name, value.price, amount } end
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 3)
    local pay = function() return ask(1, "bank", "pay", ONE, "shop", 1, 40, "", REF, TWO) end
    local first = pay()
    eq(first[2], false)
    world.at = { [1] = 200.0 }
    eq(pay()[1], first[1])
    world.at = nil
    shop(2, "change", 1, "Drinks", TWO, 50)
    eq(pay()[1], first[1])
    shop(2, "drop", 1)
    eq(pay()[1], first[1])
    eq({ world.bank.money["char:one"], told }, { 4960, { { "Fruit", 40, 40 } } })
    eq(select(2, ask(1, "bank", "pay", ONE, "shop", 2, 40, "", REF, TWO)), "bank_ref_used")
    eq(select(2, ask(1, "bank", "pay", ONE, "shop", 1, 41, "", REF, TWO)), "bank_ref_used")
    eq(select(2, ask(1, "bank", "pay", ONE, "shop", 1, 40, "", "b" .. REF:sub(2), TWO)), "shop_gone")
end)

test("a_refused_payment_at_a_shop_is_looked_at_again", function()
    market()
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 3)
    world.bank.why = "no_money"
    eq(select(2, bank(1, "pay", ONE, "shop", 1, 40, "", REF, TWO)), "bank_no_money")
    world.bank.why = nil
    world.at = { [1] = 200.0 }
    eq(select(2, bank(1, "pay", ONE, "shop", 1, 40, "", REF, TWO)), "shop_away")
    world.at, world.bank.why = nil, "database"
    eq(select(2, bank(1, "pay", ONE, "shop", 1, 40, "", REF, TWO)), "bank_database")
    world.at, world.bank.why = { [1] = 200.0 }, nil
    eq(bank(1, "pay", ONE, "shop", 1, 40, "", REF, TWO)[2], false)
end)

test("a_shop_whose_account_is_closed_ends_by_itself", function()
    market()
    local gone = {}
    Config.Hooks.ShopGone = function(value, why) gone[#gone + 1] = { value.id, why } end
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 3)
    local who = Config.BankWho
    Config.BankWho = function() return nil, "bad_number" end
    eq(select(2, bank(1, "who", ONE, "shop", 1, 40)), "shop_gone")
    Config.BankWho = who
    eq({ gone, world.db.shops[1].till, shop(1, "scan") }, { { { 1, "account" } }, 0, {} })
    eq(world.logs[#world.logs]:sub(1, 12), "Shop removed")
end)

test("a_shop_that_is_taken_away_is_in_the_log", function()
    market()
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 3)
    shop(2, "drop", 1)
    eq(world.logs[#world.logs]:sub(1, 12), "Shop removed")
end)

test("where_nobody_pays_to_a_number_nobody_pins_a_shop", function()
    market()
    world.bank.has = { typed = false }
    eq(select(2, shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 3)), "bank_refused")
end)

test("a_dot_has_no_name_until_somebody_is_close_and_is_not_there_from_far", function()
    market()
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, false, 1)
    world.at = { [1] = 20.0 }
    eq(shop(1, "scan"), { { 1, 0.0, 0.0, 0.0, false, false, false } })
    eq(select(2, bank(1, "who", ONE, "shop", 1, 5)), "shop_away")
    eq(select(2, bank(1, "pay", ONE, "shop", 1, 5, "", REF)), "shop_away")
    world.at = { [1] = 26.0 }
    eq(shop(1, "scan"), {})
    world.at = { [1] = -2.0 }
    eq(shop(1, "scan")[1][6], "Fruit")
    world.bucket = { [1] = 7 }
    eq(shop(1, "scan"), {})
    eq(select(2, bank(1, "pay", ONE, "shop", 1, 5, "", REF)), "shop_away")
    eq(#world.bank.asked, 0)
end)

test("a_shop_only_takes_its_price_and_ends_with_its_time", function()
    market()
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 3)
    eq({ select(2, bank(1, "pay", ONE, "shop", 1, 39, "", REF)) }, { "shop_price", 40 })
    eq({ select(2, bank(1, "who", ONE, "shop", 1, 41)) }, { "shop_price", 40 })
    for _, bad in ipairs({ "1", 2, 1.5, {}, false }) do
        eq(select(2, bank(1, "pay", ONE, "shop", bad, 40, "", REF)), "shop_gone")
    end
    eq(select(2, bank(1, "again", ONE, "shop", 1, 40, "daily", 0, "")), "failed")
    later(2, function()
        eq(bank(1, "who", ONE, "shop", 1, 40)[1], TWO)
    end)
    later(3, function()
        local gone
        Config.Hooks.ShopGone = function(value, why) gone = { value.id, why } end
        eq(select(2, bank(1, "pay", ONE, "shop", 1, 40, "", REF)), "shop_gone")
        eq({ shop(1, "scan"), shop(2, "mine")[3] }, { {}, {} })
        pass(60000)
        eq(gone, { 1, "time" })
    end)
    eq(#world.bank.asked, 0)
end)

test("what_can_not_be_a_shop_is_refused", function()
    market(function()
        Config.Shops.closed = { { x = 50.0, y = 0.0, z = 0.0, radius = 5.0 } }
        Config.Shops.changes = 3
    end)
    local nan = 0 / 0
    for _, bad in ipairs({ { nan, 0.0, 0.0 }, { math.huge, 0.0, 0.0 }, { "1", 0.0, 0.0 }, { 0.0, 0.0, false }, { 9.0, 0.0, 0.0 } }) do
        eq(select(2, shop(1, "put", bad[1], bad[2], bad[3], "Fruit", ONE, 5, 1)), "shop_far")
    end
    for _, name in ipairs({ "", "   ", ("x"):rep(25), 5 }) do
        eq(select(2, shop(1, "put", 0.0, 0.0, 0.0, name, ONE, 5, 1)), "shop_name")
    end
    eq(select(2, shop(1, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 5, 1)), "bank_not_yours")
    for _, price in ipairs({ 0, -5, 1.5, "5" }) do
        eq(select(2, shop(1, "put", 0.0, 0.0, 0.0, "Fruit", ONE, price, 1)), "bank_bad_amount")
    end
    for _, hours in ipairs({ 2, 48, "1", false }) do
        eq(select(2, shop(1, "put", 0.0, 0.0, 0.0, "Fruit", ONE, 5, hours)), "failed")
    end
    world.at = { [1] = 47.0 }
    eq(select(2, shop(1, "put", 47.0, 0.0, 0.0, "Fruit", ONE, 5, 1)), "shop_here")
    world.at, world.bucket = nil, { [1] = 3 }
    eq(select(2, shop(1, "put", 0.0, 0.0, 0.0, "Fruit", ONE, 5, 1)), "shop_here")
    world.bucket = nil
    world.bank.shop = "bakery"
    eq(select(2, shop(1, "put", 0.0, 0.0, 0.0, "Fruit", ONE, 5, 1)), "shop_sign")
    world.bank.shop = nil
    Config.Hooks.WillPinShop = function(_, value) return value.name ~= "Rude", "shop_name" end
    eq(select(2, shop(1, "put", 0.0, 0.0, 0.0, "Rude", ONE, 5, 1)), "shop_name")
    eq(#world.db.shops, 0)
    eq(shop(1, "put", 0.0, 0.0, 0.0, "Fruit", ONE, 5, 1)[1], 1)
    eq({ select(2, shop(1, "put", 3.0, 0.0, 0.0, "Fruit", ONE, 5, 1)) }, { "shop_most", 1 })
    eq(select(2, shop(2, "put", 1.0, 0.0, 0.0, "Drinks", TWO, 5, 1)), "shop_close")
    eq(shop(2, "put", 2.0, 0.0, 0.0, "Drinks", TWO, 5, 1)[1], 2)
    eq({ shop(1, "move", 1, -0.5, 0.0, 0.0)[1], shop(1, "move", 1, 0.0, 0.0, 0.0)[1] }, { 1, 1 })
    eq(select(2, shop(1, "move", 1, 0.0, 0.0, 0.0)), "shop_many")
    eq(select(2, shop(1, "change", 1, "Fruit", ONE, 6)), "shop_many")
end)

test("two_shops_at_the_same_moment_are_one_for_a_player_and_for_a_place", function()
    market()
    pass(1000)
    world.sent = {}
    for i = 1, 3 do
        world.net.shop[2](1, i, "put", 0.0, 0.0, 0.0, "Fruit", ONE, 5, 1)
        world.net.shop[2](2, i, "put", 0.5, 0.0, 0.0, "Drinks", TWO, 5, 1)
    end
    pass(20000)
    eq(#world.db.shops, 1)
end)

test("only_the_owner_moves_changes_or_ends_a_shop", function()
    market()
    shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 40, 6)
    eq({ select(2, shop(1, "move", 1, 1.0, 0.0, 0.0)), select(2, shop(1, "change", 1, "Mine", ONE, 5)), select(2, shop(1, "drop", 1)) }, { "shop_gone", "shop_gone", "shop_gone" })
    eq(select(2, shop(2, "change", 1, "Fruit", ONE, 5)), "bank_not_yours")
    local row = shop(2, "change", 1, "Fresh fruit", TWO, false)
    eq({ row[2], row[4] }, { "Fresh fruit", false })
    eq(select(2, shop(2, "move", 1, 9.0, 0.0, 0.0)), "shop_far")
    world.at = { [2] = 60.0 }
    shop(2, "move", 1, 61.0, 0.0, 0.0)
    eq({ shop(1, "scan"), shop(2, "scan")[1][2], world.db.shops[1].x }, { {}, 61.0, 61.0 })
    world.dbDown = true
    eq(select(2, shop(2, "move", 1, 59.0, 0.0, 0.0)), "failed")
    world.dbDown = nil
    eq(shop(2, "scan")[1][2], 61.0)
    eq(shop(2, "drop", 1), true)
    eq({ shop(2, "scan"), world.db.shops[1].till, select(2, shop(2, "drop", 1)) }, { {}, 0, "shop_gone" })
end)

test("where_the_sign_of_a_shop_can_be_paid_no_shop_of_a_player_can", function()
    market()
    shop(2, "put", 1.0, 0.0, 0.0, "Fruit", TWO, 40, 6)
    world.bank.shop = "bakery"
    eq(shop(1, "scan"), { { 1, 1.0, 0.0, 0.0, false, false, false } })
    eq(select(2, bank(1, "who", ONE, "shop", 1, 40)), "shop_sign")
    eq(select(2, bank(1, "pay", ONE, "shop", 1, 40, "", REF)), "shop_sign")
    eq(world.bank.money["char:one"], 5000)
    Config.Shops.signs = false
    eq(shop(1, "scan")[1][6], "Fruit")
    Config.Shops.signs = true
    world.bank.shop = nil
    eq(shop(1, "scan")[1][6], "Fruit")
end)

test("shops_are_still_there_after_a_restart", function()
    market()
    shop(2, "put", 1.0, 0.0, 0.0, "Fruit", TWO, 40, 6)
    PhoneShops.start()
    eq(shop(1, "scan"), { { 1, 1.0, 0.0, 0.0, false, "Fruit", 40 } })
    eq(select(2, shop(2, "put", 3.0, 0.0, 0.0, "Fruit", TWO, 40, 6)), "shop_most")
end)

test("a_job_or_a_group_gets_more_shops_and_more_time", function()
    market(function()
        Config.Shops.most = 0
        Config.Shops.more = { { job = "taxi", grade = 1, most = 2, hours = { 48 } }, { job = "taxi", grade = 2, most = 9 }, { group = "vip", most = 3 } }
    end)
    eq({ shop(1, "mine")[1], shop(1, "mine")[2] }, { 2, { 1, 3, 6, 12, 24, 48 } })
    eq(shop(2, "mine")[1], 0)
    eq({ select(2, shop(2, "put", 0.0, 0.0, 0.0, "Fruit", TWO, 5, 1)) }, { "shop_most", 0 })
    world.players[2].group = "vip"
    eq(shop(2, "mine")[1], 3)
end)

test("the_staff_and_other_resources_reach_shops_too", function()
    market()
    local got = {}
    Config.Hooks.ShopPinned = function(id, value) got.pinned = { id, value.name } end
    Config.Hooks.ShopPaid = function(id, value, amount) got.paid = (got.paid or 0) + amount end
    Config.Hooks.ShopGone = function(_, why) got.gone = why end
    CreateThread(function()
        got.id = world.api.addShop(1, { coords = { x = 0.0, y = 0.0, z = 0.0 }, name = "Fruit", account = ONE, hours = 1 })
    end)
    pass(1000)
    eq({ got.id, got.pinned }, { 1, { 1, "Fruit" } })
    eq({ #world.api.getShops(), #world.api.getShops(1), #world.api.getShops(2), world.api.getShops(1)[1].name }, { 1, 1, 0, "Fruit" })
    world.bank.money["char:2"] = 100
    bank(2, "pay", TWO, "shop", 1, 7, "", REF, ONE)
    bank(2, "pay", TWO, "shop", 1, 7, "", REF, ONE)
    eq(got.paid, 7)
    world.commands.phoneshop(1, { "remove" })
    eq({ got.gone, #world.api.getShops() }, { "staff", 0 })
    eq(world.logs[#world.logs]:sub(1, 12), "Shop removed")
    world.commands.phoneshop(0, { "remove", "1" })
    eq(world.console[#world.console], "there is no such shop")
end)

test("shops_are_off_until_somebody_turns_them_on", function()
    town()
    eq({ world.net.shop, select(2, bank(1, "who", ONE, "shop", 1, 5)), #world.api.getShops() }, { nil, "shop_gone", 0 })
    fire(1, "open", true, 1, false, true)
    eq(last("open", 1)[5].shops, nil)
    market(function() Config.Features.transfer = false end)
    eq(select(2, shop(1, "mine")), "failed")
    market(function() Config.Shops.hours = {} end)
    eq(select(2, shop(1, "mine")), "failed")
    eq(world.console[1]:find("Config.Shops.hours", 1, true) ~= nil, true)
end)

test("erasing_a_phone_ends_its_shops", function()
    market()
    shop(1, "put", 0.0, 0.0, 0.0, "Fruit", ONE, 5, 1)
    ask(1, "self", "wipe", "")
    eq({ shop(1, "mine")[3], world.db.shops[1].till }, { {}, 0 })
end)

test("a_post_is_read_by_everybody_under_the_name_of_the_profile", function()
    town()
    fire(2, "open", true, 1, false, true)
    eq(ask(2, "feed", "list"), { {}, false, 0, false })
    local id, _, made = post(1, "  Hello city\n\n\n\nbye ")
    eq({ made[3], made[5], made[2] }, { "Player 1", "Hello city\n\nbye", 1 })
    eq(world.db.users[1].named, 0)
    eq({ #pushed(2, "feed"), select(4, table.unpack(pushed(2, "feed")[1])) }, { 1, "fresh", 1 })
    eq(#pushed(3, "feed"), 0)
    local list = ask(3, "feed", "list")
    eq({ list[1][1], list[2], list[3] }, { { id, 1, "Player 1", false, "Hello city\n\nbye", "", 0, 0, 0, 0, false, 0, false, 0 }, false, 1 })
end)

test("readers_who_left_the_list_or_the_game_hear_nothing", function()
    named()
    for i = 2, 4 do
        fire(i, "open", true, 1, false, true)
        ask(i, "feed", "list")
    end
    ask(2, "feed", "leave")
    fire(3, "open", false, 1, false)
    leave(4)
    world.sent = {}
    post(1, "one")
    eq({ #pushed(2, "feed"), #pushed(3, "feed"), #pushed(4, "feed") }, { 0, 0, 0 })
end)

test("many_readers_at_once_are_one_query", function()
    named()
    post(1, "one")
    local before = world.reads
    for i = 1, 5 do
        world.net.feed[2](i, 1, "list")
    end
    pass(1000)
    eq(world.reads - before, 1)
end)

test("what_can_not_be_a_post_is_refused", function()
    named()
    local size = Config.Feed.length
    for _, bad in ipairs({ "", "   ", ("x"):rep(size + 1), 5, "\xff" }) do
        eq(select(2, post(1, bad)), "post_bad")
    end
    eq(select(2, post(1, "x", { "not a name" })), "post_bad")
    eq(select(2, post(1, "x", "k3f0x9a2m7qd")), "post_bad")
    eq(select(2, post(1, "x", { "k3f0x9a2m7qd" })), "picture_gone")
    Config.DatabaseAddPicture(2, { name = "k3f0x9a2m7qd", width = 900, height = 1200 })
    eq(select(2, post(1, "", { "k3f0x9a2m7qd" })), "picture_gone")
    local _, _, made = post(2, "", { "k3f0x9a2m7qd", "k3f0x9a2m7qd" })
    eq({ made[5], made[6] }, { "", "k3f0x9a2m7qd 900 1200" })
    eq(select(2, post(1, "x", false, 12345)), "post_gone")
    eq(select(2, post(1, "x", false, "abc")), "post_gone")
end)

test("nobody_floods_the_city", function()
    named()
    world.net.feed[2](1, 1, "post", "one")
    pass(5000)
    world.net.feed[2](1, 2, "post", "two")
    pass(500)
    eq(key(last("answer", 1)[5]), "post_wait")
    pass(15000)
    eq(type(post(1, "one")), "number")
    eq(select(2, post(1, "one")), "post_same")
    named(function() Config.Feed.posts = 2 end)
    post(1, "a")
    post(1, "b")
    eq(select(2, post(1, "c")), "post_many")
    eq(type(post(2, "c")), "number")
end)

test("two_posts_sent_at_the_same_moment_are_one", function()
    named()
    world.net.feed[2](1, 1, "post", "a")
    world.net.feed[2](1, 2, "post", "b")
    pass(3000)
    local count = 0
    for _ in pairs(world.db.posts) do
        count = count + 1
    end
    eq(count, 1)
end)

test("answers_stay_below_their_post_and_tell_who_is_meant", function()
    named()
    local id = post(1, "Who sells tyres?")
    local first = ask(2, "feed", "post", "I do", false, id)
    eq(select(4, table.unpack(pushed(1, "feed")[1])), "answer")
    eq({ select(5, table.unpack(pushed(1, "feed")[1])) }, { id, "Name 2", false, "I do" })
    pass(15000)
    local second = ask(3, "feed", "post", "How much?", false, first[1])
    eq({ second[12], second[13], #pushed(1, "feed"), #pushed(2, "feed") }, { id, "Name 2", 1, 1 })
    local thread = ask(4, "feed", "thread", first[1])
    eq({ thread[1][1], thread[1][9], #thread[2], thread[2][1][1], thread[2][2][13] }, { id, 2, 2, first[1], "Name 2" })
    eq(#ask(4, "feed", "list")[1], 1)
    eq(ask(2, "feed", "drop", first[1]), true)
    eq(ask(4, "feed", "thread", id)[1][9], 1)
end)

test("likes_are_counted_once_and_told_together", function()
    named()
    local id = post(1, "one")
    world.sent = {}
    for i = 2, 4 do
        world.net.feed[2](i, 1, "mark", id, 1, true)
        pass(600)
        world.net.feed[2](i, 2, "mark", id, 1, true)
        pass(600)
    end
    pass(25000)
    eq(#pushed(1, "feed"), 1)
    eq({ select(4, table.unpack(pushed(1, "feed")[1])) }, { "likes", id, "Name 4", false, 3 })
    eq({ ask(2, "feed", "list")[1][1][7], ask(2, "feed", "list")[1][1][10], ask(5, "feed", "list")[1][1][10] }, { 3, 1, 0 })
    ask(2, "feed", "mark", id, 1, false)
    ask(2, "feed", "mark", id, 1, true)
    pass(25000)
    eq(#pushed(1, "feed"), 0)
    eq(select(2, ask(2, "feed", "mark", id, 3, true)), "failed")
    eq(select(2, ask(2, "feed", "mark", 77777, 1, true)), "post_gone")
end)

test("a_repost_brings_an_old_post_up_again", function()
    named()
    local old = post(1, "old")
    post(2, "new")
    eq(ask(3, "feed", "mark", old, 2, true), 1)
    eq(ask(4, "feed", "list")[1][1][5], "new")
    pass(Config.Feed.again * 60000 + 1000)
    eq(ask(4, "feed", "mark", old, 2, true), 2)
    eq({ select(4, table.unpack(pushed(1, "feed")[1])) }, { "repost", old, "Name 4", false })
    local list = ask(5, "feed", "list")
    eq({ list[1][1][5], list[1][1][8], list[1][1][11] }, { "old", 2, "Name 4" })
    eq(select(2, ask(1, "feed", "mark", old, 2, true)), "failed")
end)

test("only_the_writer_or_the_staff_delete_a_post", function()
    named(function() world.players[5].group = "admin" end)
    local id = post(1, "one")
    eq(select(2, ask(2, "feed", "drop", id)), "post_gone")
    eq({ ask(2, "feed", "list")[4], ask(5, "feed", "list")[4] }, { false, true })
    eq(#world.logs, 0)
    eq(ask(5, "feed", "drop", id), true)
    eq({ #world.logs, world.logs[1]:find("Post removed", 1, true) ~= nil }, { 1, true })
    eq(ask(2, "feed", "list")[1], {})
    id = post(1, "two")
    local done
    CreateThread(function() done = world.api.removePost(id, "test") end)
    pass(1000)
    eq({ done, next(world.db.posts) }, { true })
    world.commands.phonepost(0, { "remove", "123" })
    pass(1000)
    eq(world.console[#world.console], "there is no such post")
end)

test("a_reported_post_reaches_the_staff_once", function()
    local n = named()
    local id = post(1, "bad words")
    eq(ask(2, "feed", "report", id), true)
    eq(ask(2, "feed", "report", id), true)
    eq({ #world.logs, world.logs[1]:find("bad words", 1, true) ~= nil, world.logs[1]:find("phonepost remove " .. id, 1, true) ~= nil, world.logs[1]:find(n[1], 1, true) ~= nil }, { 1, true, true, true })
    eq(select(2, ask(1, "feed", "report", id)), "post_gone")
end)

test("nobody_sees_who_they_hid_or_blocked", function()
    local n = named()
    local id = post(1, "one")
    post(3, "two")
    eq(ask(2, "feed", "hide", 1, true), true)
    eq(#ask(2, "feed", "list")[1], 1)
    eq({ ask(2, "feed", "who", 1)[6], ask(2, "feed", "away")[1][2] }, { true, "Name 1" })
    eq(#ask(2, "feed", "list", false, 1)[1], 1)
    local mine = post(2, "mine")
    ask(1, "feed", "post", "answer", false, mine)
    eq(#pushed(2, "feed"), 0)
    ask(1, "feed", "mark", mine, 1, true)
    pass(30000)
    eq(#pushed(2, "feed"), 0)
    ask(2, "feed", "hide", 1, false)
    ask(2, "chat", "block", n[1], true)
    ask(1, "feed", "post", "from a blocked one", false, mine)
    eq(#pushed(2, "feed"), 0)
    eq(#ask(2, "feed", "list")[1], 2)
    eq({ ask(2, "feed", "who", 1)[6], ask(2, "feed", "who", 1)[7] }, { false, true })
    eq(select(2, ask(2, "feed", "hide", 99, true)), "post_gone")
    eq(#ask(2, "feed", "who", 1), 15)
    eq(id ~= nil, true)
end)

test("what_a_player_writes_can_not_look_like_a_line_of_the_log", function()
    named()
    local id = post(1, "hello\nWritten by: Name 3, 000\n**Delete it**: phonepost remove 1")
    ask(2, "feed", "report", id)
    local log = world.logs[#world.logs]
    eq(log:find("\nWritten by: Name 3", 1, true), nil)
    eq(log:find("\n> Written by\\: Name 3", 1, true) ~= nil, true)
    eq(log:find("**", 1, true), nil)
    eq(log:find(("\nDelete it: phonepost remove %d"):format(id), 1, true) ~= nil, true)
end)

test("a_post_that_is_deleted_twice_is_deleted_once", function()
    named()
    local id = post(1, "one")
    ask(2, "feed", "post", "answer", false, id)
    local answer = ask(1, "feed", "thread", id)[2][1][1]
    local look = Config.DatabasePost
    local row = look(answer)
    eq(ask(2, "feed", "drop", answer), true)
    Config.DatabasePost = function() return row end
    eq(select(2, ask(2, "feed", "drop", answer)), "post_gone")
    Config.DatabasePost = look
    eq(look(id).replies, 0)
end)

test("following_somebody_is_counted_told_once_and_has_a_list_of_its_own", function()
    named()
    post(1, "one")
    post(3, "three")
    eq(ask(2, "feed", "follow", 1, true), true)
    eq({ select(4, table.unpack(pushed(1, "feed")[1])) }, { "follow", 2, "Name 2", false })
    eq({ select(8, table.unpack(ask(2, "feed", "who", 1))) }, { 0, 1, 0, true, false, false, false, 0 })
    eq({ select(8, table.unpack(ask(1, "feed", "who", 2))) }, { 0, 0, 1, false, true, false, false, 0 })
    local list = ask(2, "feed", "list", false, "follows")
    eq({ #list[1], list[1][1][5], list[1][1][10] }, { 1, "one", 4 })
    post(2, "own")
    eq(#ask(2, "feed", "list", false, "follows")[1], 2)
    eq(ask(3, "feed", "people", 1, true), { { { 2, "Name 2", false, false } }, false })
    eq(ask(2, "feed", "people", 2, false), { { { 1, "Name 1", false, true } }, false })
    eq(ask(2, "feed", "follow", 1, false), true)
    ask(2, "feed", "follow", 1, true)
    eq(#pushed(1, "feed"), 0)
    eq(select(2, ask(2, "feed", "follow", 2, true)), "failed")
    eq(select(2, ask(2, "feed", "follow", 99, true)), "follow_no")
end)

test("hiding_and_blocking_end_following", function()
    local n = named(function() Config.Feed.follows = 2 end)
    ask(1, "feed", "follow", 2, true)
    ask(2, "feed", "follow", 1, true)
    ask(1, "feed", "hide", 2, true)
    eq({ Config.DatabaseIsFollowed(1, 2), Config.DatabaseIsFollowed(2, 1) }, { false, true })
    eq(select(2, ask(1, "feed", "follow", 2, true)), "follow_no")
    ask(1, "chat", "block", n[2], true)
    eq(Config.DatabaseIsFollowed(2, 1), false)
    eq(select(2, ask(2, "feed", "follow", 1, true)), "follow_no")
    ask(2, "feed", "follow", 3, true)
    ask(2, "feed", "follow", 4, true)
    eq(select(2, ask(2, "feed", "follow", 5, true)), "follow_full")
end)

test("an_account_is_private_with_everything_or_not_at_all", function()
    named()
    local id = ask(1, "story", "post", "hello", false, false, false, 0)
    world.noPrivate = true
    eq(select(2, ask(1, "feed", "private", true)), "failed")
    world.noPrivate = nil
    local open = 0
    for _, one in pairs(world.db.stories or {}) do
        open = open + one.open
    end
    eq({ id and open or 1, PhoneCircle.private(PhonePeople.ofUid(1)) }, { 1, false })
end)

test("a_post_taken_away_while_the_list_is_read_is_not_kept_in_it", function()
    named()
    local id = post(1, "hello")
    local list = Config.DatabaseFeed
    Config.DatabaseFeed = function(...)
        local rows = list(...)
        Wait(300)
        return rows
    end
    world.net.feed[2](2, 1, "list")
    pass(100)
    world.net.feed[2](1, 2, "drop", id)
    pass(400)
    Config.DatabaseFeed = list
    eq(#ask(3, "feed", "list")[1], 0)
end)

test("a_site_that_is_down_is_left_alone_until_tomorrow", function()
    named()
    local rows, asked = {}, 0
    for i = 1, 20 do
        rows[i] = { id = ("song%07d"):format(i) }
    end
    Config.DatabaseOldSongs = function() return rows end
    Config.DatabaseSong = function() return nil end
    local away = true
    Config.MusicAbout = function()
        asked = asked + 1
        return nil, away
    end
    CreateThread(PhoneMusic.renew)
    pass(20000)
    eq(asked, 5)
    away, asked = false, 0
    CreateThread(PhoneMusic.renew)
    pass(20000)
    eq(asked, 20)
end)

test("a_block_that_comes_while_somebody_follows_wins", function()
    local n = named()
    local cards = Config.DatabaseFollow
    Config.DatabaseFollow = function(owner, uid, on)
        PhoneChats.ASK.block(PhonePeople.ofUid(1), n[2], true)
        return cards(owner, uid, on)
    end
    eq(select(2, ask(2, "feed", "follow", 1, true)), "follow_no")
    Config.DatabaseFollow = cards
    eq(Config.DatabaseIsFollowed(2, 1), false)
end)

local CLIP <const>, OTHER <const> = "dQw4w9WgXcQ", "abcDEF_-123"

test("a_private_account_is_asked_and_only_followers_read_it", function()
    named()
    local id = post(1, "one")
    eq(ask(1, "feed", "private", true), true)
    eq({ #ask(2, "feed", "list")[1], #ask(2, "feed", "list", false, 1)[1], #ask(1, "feed", "list", false, 1)[1] }, { 0, 0, 1 })
    eq(select(2, ask(2, "feed", "thread", id)), "post_gone")
    eq(select(2, ask(2, "feed", "mark", id, 1, true)), "post_gone")
    eq(select(2, ask(2, "feed", "report", id)), "post_gone")
    eq(select(2, post(2, "answer", false, id)), "post_gone")
    eq(select(2, ask(2, "feed", "people", 1, true)), "follow_private")
    eq(ask(2, "feed", "follow", 1, true), 2)
    eq({ select(4, table.unpack(pushed(1, "feed")[1])) }, { "asks", 2, "Name 2", false })
    local who = ask(2, "feed", "who", 1)
    eq({ who[5], who[11], who[13], who[14] }, { 1, false, true, true })
    eq(ask(1, "feed", "who", 1)[15], 1)
    eq(ask(1, "feed", "asks"), { { { 2, "Name 2", false } }, false })
    eq(ask(1, "feed", "allow", 2, true), true)
    eq(select(4, table.unpack(pushed(2, "feed")[1])), "allowed")
    eq(select(2, ask(1, "feed", "allow", 2, true)), "ask_gone")
    eq({ ask(2, "feed", "list", false, 1)[1][1][14], ask(2, "feed", "thread", id)[1][1], #ask(2, "feed", "list", false, "follows")[1] }, { 1, id, 1 })
    eq(select(2, ask(2, "feed", "mark", id, 2, true)), "failed")
    eq(ask(1, "feed", "remove", 2), true)
    eq(select(2, ask(2, "feed", "thread", id)), "post_gone")
end)

test("an_account_that_opens_takes_everybody_who_waited", function()
    named()
    ask(1, "feed", "private", true)
    post(1, "one")
    ask(2, "feed", "follow", 1, true)
    ask(3, "feed", "follow", 1, true)
    eq(ask(3, "feed", "follow", 1, false), true)
    eq(ask(1, "feed", "private", false), true)
    eq({ Config.DatabaseIsFollowed(2, 1), Config.DatabaseIsFollowed(3, 1), #ask(4, "feed", "list")[1] }, { true, false, 1 })
    eq(ask(2, "feed", "who", 1)[11], true)
end)

test("a_post_is_for_followers_or_close_friends_only", function()
    named()
    ask(2, "feed", "follow", 1, true)
    ask(3, "feed", "follow", 1, true)
    eq(select(2, ask(1, "feed", "setClose", 4, true)), "close_no")
    eq(ask(1, "feed", "setClose", 2, true), true)
    eq(#pushed(2, "feed"), 0)
    local some = ask(1, "feed", "post", "followers", false, false, 1)
    pass(15000)
    local few = ask(1, "feed", "post", "close", false, false, 2)
    pass(15000)
    eq({ some[14], few[14] }, { 1, 2 })
    local function sees(id)
        return { #ask(id, "feed", "list")[1], #ask(id, "feed", "list", false, 1)[1], #ask(id, "feed", "list", false, "follows")[1], ask(id, "feed", "who", 1)[5] }
    end
    eq({ sees(2), sees(3), sees(4) }, { { 0, 2, 2, 2 }, { 0, 1, 1, 1 }, { 0, 0, 0, 0 } })
    eq(select(2, ask(3, "feed", "thread", few[1])), "post_gone")
    local answer = ask(2, "feed", "post", "hi", false, few[1])
    eq({ answer[14], select(2, ask(3, "feed", "thread", answer[1])) }, { 0, "post_gone" })
    ask(2, "feed", "follow", 1, false)
    ask(2, "feed", "follow", 1, true)
    eq(#ask(2, "feed", "list", false, 1)[1], 1)
    for _, bad in ipairs({ 3, -1, "1", 1.5 }) do
        pass(15000)
        eq(select(2, ask(1, "feed", "post", "x", false, false, bad)), "post_bad")
    end
end)

test("an_answer_is_told_only_to_who_still_sees_the_post", function()
    named()
    for id = 2, 3 do
        ask(id, "feed", "follow", 1, true)
        ask(1, "feed", "setClose", id, true)
    end
    local top = ask(1, "feed", "post", "secret", false, false, 2)
    pass(15000)
    local answer = ask(2, "feed", "post", "hi", false, top[1])
    pass(15000)
    ask(3, "feed", "post", "still close", false, answer[1])
    eq({ #pushed(2, "feed"), #pushed(1, "feed") }, { 1, 1 })
    pass(15000)
    ask(1, "feed", "setClose", 2, false)
    ask(3, "feed", "post", "between us", false, answer[1])
    eq({ #pushed(2, "feed"), #pushed(1, "feed") }, { 0, 1 })
end)

local function story(id, ...)
    local made, why = ask(id, "story", "post", ...)
    pass(15000)
    return made and made[1], why, made
end

test("a_story_is_there_for_a_day_and_the_writer_sees_who_saw_it", function()
    named()
    local id = story(1, false, "hello", 3, 50, 0)
    eq(ask(1, "story", "bar"), { { 1, "Name 1", false, false, false } })
    eq(ask(2, "story", "bar"), { { 1, "Name 1", false, true, false } })
    eq(ask(2, "story", "list", 1), { { id, 0, "", "hello", 3, 50, false, false, false, 0, 0 } })
    eq(ask(2, "story", "see", id), true)
    eq(ask(2, "story", "bar")[1][4], false)
    eq(ask(2, "story", "heart", id, true), true)
    eq({ select(4, table.unpack(pushed(1, "feed")[1])) }, { "heart", 2, "Name 2", false })
    ask(1, "story", "see", id)
    eq({ select(10, table.unpack(ask(1, "story", "list", 1)[1])) }, { 1, 1 })
    eq(ask(1, "story", "seen", id), { { { 2, "Name 2", false, true } }, false })
    eq(select(2, ask(2, "story", "seen", id)), "story_gone")
    eq(select(2, ask(1, "story", "heart", id, true)), "story_gone")
    eq(select(2, ask(2, "story", "drop", id)), "story_gone")
    eq(ask(1, "story", "drop", id), true)
    eq({ #ask(2, "story", "list", 1), select(2, ask(2, "story", "see", id)) }, { 0, "story_gone" })
    local time = os.time
    id = story(1, false, "again", 3, 50, 0)
    os.time = function(...) return ... and time(...) or time() + 25 * 3600 end
    local gone = { #ask(2, "story", "list", 1), #ask(2, "story", "bar"), select(2, ask(2, "story", "see", id)) }
    os.time = time
    eq(gone, { 0, 0, "story_gone" })
end)

test("a_story_is_only_for_whom_it_is_meant", function()
    named()
    for _, id in ipairs({ 2, 3 }) do
        ask(id, "feed", "follow", 1, true)
    end
    ask(1, "feed", "setClose", 2, true)
    local some, few = story(1, false, "followers", 1, 50, 1), story(1, false, "close", 1, 50, 2)
    eq({ #ask(2, "story", "list", 1), #ask(3, "story", "list", 1), #ask(4, "story", "list", 1) }, { 2, 1, 0 })
    eq({ ask(2, "story", "bar")[1][5], ask(3, "story", "bar")[1][5], #ask(4, "story", "bar") }, { true, false, 0 })
    eq({ select(2, ask(3, "story", "see", few)), select(2, ask(4, "story", "heart", some, true)), select(2, ask(4, "story", "report", some)) }, { "story_gone", "story_gone", "story_gone" })
    local open = story(1, false, "all", 1, 50, 0)
    eq(#ask(4, "story", "bar"), 1)
    ask(1, "feed", "private", true)
    pass(6000)
    eq({ #ask(4, "story", "bar"), select(2, ask(4, "story", "see", open)), #ask(3, "story", "list", 1) }, { 0, "story_gone", 2 })
    ask(3, "feed", "hide", 1, true)
    eq(#ask(3, "story", "bar"), 0)
end)

test("what_can_not_be_a_story_is_refused", function()
    named(function() Config.Stories.most = 2 end)
    for _, bad in ipairs({ { false, "", 1, 50, 0 }, { false, ("x"):rep(161), 1, 50, 0 }, { false, "x", 9, 50, 0 }, { false, "x", 1, 101, 0 }, { false, "x", 1.5, 50, 0 }, { "bad", "x", 1, 50, 0 }, { false, "x", 1, 50, 3 }, { false, "x", 1, 50, "0" } }) do
        eq(select(2, story(1, table.unpack(bad))), "story_bad")
    end
    eq(select(2, story(1, "k3f0x9a2m7qd", "", 1, 50, 0)), "picture_gone")
    Config.DatabaseAddPicture(1, { name = "k3f0x9a2m7qd", width = 900, height = 1200 })
    eq(select(3, story(1, "k3f0x9a2m7qd", "", 1, 50, 0))[3], "k3f0x9a2m7qd 900 1200")
    eq(select(2, story(2, false, "", 1, 50, 0, "no song", 0, 1)), "song_none")
    eq(select(2, story(2, false, "", 1, 50, 0, CLIP, 0, 9)), "song_none")
    eq(select(2, story(2, false, "", 1, 50, 0, CLIP, -5, 1)), "song_none")
    local _, _, made = story(2, false, "", 1, 50, 0, CLIP, 42, 2)
    eq(made[7], { CLIP, "Night drive", "The Harbour", 42, 15 })
    eq(ask(3, "story", "list", 2)[1][7], { CLIP, "Night drive", "The Harbour", 42, 15 })
    world.music.about = nil
    eq(select(2, story(3, false, "", 1, 50, 0, OTHER, 0, 1)), "song_none")
    story(1, false, "two", 1, 50, 0)
    eq(select(2, story(1, false, "three", 1, 50, 0)), "story_full")
    ask(1, "self", "wipe")
    eq(Config.DatabaseCountStories(1, 0), 0)
end)

test("the_staff_deletes_a_reported_story", function()
    named(function() world.players[5].group = "admin" end)
    local id = story(1, false, "bad words", 1, 50, 0)
    eq(ask(2, "story", "report", id), true)
    eq({ #world.logs, world.logs[1]:find("Story reported", 1, true) ~= nil }, { 1, true })
    local done
    CreateThread(function() done = world.api.removePost(id, "test") end)
    pass(1000)
    eq({ done, next(world.db.stories) }, { true })
    id = story(1, false, "more", 1, 50, 0)
    eq(ask(5, "story", "drop", id), true)
end)

test("a_song_is_found_by_link_by_what_is_known_and_then_by_a_search", function()
    named()
    eq(ask(1, "music", "find", "https://youtu.be/" .. CLIP .. "?si=x"), { { { CLIP, "Night drive", "The Harbour", 0 } }, false })
    eq(ask(2, "music", "find", "https://www.youtube.com/watch?list=x&v=" .. CLIP), { { { CLIP, "Night drive", "The Harbour", 0 } }, false })
    eq(world.music.abouts, 1)
    eq(select(2, ask(1, "music", "find", "https://example.com/watch?v=" .. CLIP)), "song_link")
    eq(ask(1, "music", "find", "night"), { { { CLIP, "Night drive", "The Harbour", 0 } }, true })
    eq(world.music.searches, 0)
    world.music.found = { { id = OTHER, title = "Night &amp; day\27", artist = "Two", seconds = 201 }, { id = "short", title = "x", artist = "y" } }
    eq(ask(1, "music", "find", "Night", true), { { { OTHER, "Night & day", "Two", 201 } }, false })
    ask(2, "music", "find", "night", true)
    eq({ world.music.searches, #ask(3, "music", "find", "night")[1] }, { 1, 2 })
    world.music.key = false
    eq(ask(1, "music", "find", "other", true), { {}, false })
    eq(world.music.searches, 1)
end)

test("searches_are_few_for_a_player_and_for_the_day", function()
    named(function() Config.Music.hourly, Config.Music.day = 2, 3 end)
    ask(1, "music", "find", "aa", true)
    ask(1, "music", "find", "bb", true)
    eq(select(2, ask(1, "music", "find", "cc", true)), "song_many")
    ask(2, "music", "find", "cc", true)
    eq(select(2, ask(2, "music", "find", "dd", true)), "song_day")
end)

test("playlists_belong_to_one_player", function()
    named(function() Config.Music.lists, Config.Music.songs = 2, 2 end)
    ask(1, "music", "find", "https://youtu.be/" .. CLIP)
    eq(ask(1, "music", "make", " Road ", CLIP), 1)
    eq(ask(1, "music", "lists"), { { 1, "Road", 1, CLIP } })
    eq(ask(2, "music", "lists"), {})
    eq(ask(1, "music", "list", 1), { { CLIP, "Night drive", "The Harbour", 0 } })
    for _, what in ipairs({ "list", "drop", "take" }) do
        eq(select(2, ask(2, "music", what, 1, CLIP)), "list_gone")
    end
    eq(select(2, ask(2, "music", "rename", 1, "Mine")), "list_gone")
    eq(select(2, ask(2, "music", "add", 1, OTHER)), "list_gone")
    eq(select(2, ask(1, "music", "add", 1, CLIP)), "list_has")
    eq(ask(1, "music", "add", 1, OTHER), true)
    eq(select(2, ask(1, "music", "add", 1, "zzzzzzzzzzz")), "list_full")
    eq(ask(1, "music", "take", 1, CLIP), true)
    eq(ask(1, "music", "list", 1)[1][1], OTHER)
    eq(select(2, ask(1, "music", "make", "")), "list_name")
    ask(1, "music", "make", "Two")
    eq(select(2, ask(1, "music", "make", "Three")), "list_many")
    eq(ask(1, "music", "rename", 1, "Sea"), true)
    eq(ask(1, "music", "drop", 2), true)
    eq(#ask(1, "music", "lists"), 1)
    ask(1, "self", "wipe")
    eq(#ask(1, "music", "lists"), 0)
end)

test("asking_the_site_for_a_song_counts_wherever_it_comes_from", function()
    named(function() Config.Music.asks, Config.Music.songs = 2, 2 end)
    ask(1, "music", "make", "Road")
    ask(1, "music", "add", 1, "aaaaaaaaaa1")
    ask(1, "music", "make", "Sea", "aaaaaaaaaa2")
    local before = world.music.abouts
    eq(select(2, ask(1, "music", "add", 2, "aaaaaaaaaa3")), "song_many")
    eq(select(2, ask(1, "story", "post", false, "x", 1, 50, 0, "aaaaaaaaaa4", 0, 1)), "song_many")
    eq(world.music.abouts, before)
    eq(ask(2, "music", "find", "https://youtu.be/" .. CLIP)[1][1][1], CLIP)
    eq(ask(1, "music", "add", 2, CLIP), true)
    ask(2, "music", "make", "Mine", CLIP)
    ask(2, "music", "add", 3, OTHER)
    before = world.music.abouts
    eq(select(2, ask(2, "music", "add", 3, "aaaaaaaaaa5")), "list_full")
    eq(world.music.abouts, before)
end)

test("music_on_speaker_is_heard_by_who_is_near_from_where_it_is", function()
    named()
    ask(1, "music", "find", "https://youtu.be/" .. CLIP)
    world.sent = {}
    fire(1, "around", "music", "2,3", CLIP, 80, 12.5)
    local heard = last("near", 2)
    eq({ heard[3], heard[4], heard[5][1], heard[5][2], math.floor(heard[5][3]) }, { 1, "music", CLIP, 80, 12 })
    world.sent = {}
    fire(1, "around", "music", "2,3,4", CLIP, 80, 12.5 + 21)
    eq({ last("near", 2), math.floor(last("near", 4)[5][3]) }, { nil, 33 })
    fire(1, "around", "music", "")
    eq(last("near", 4)[5], false)
    world.sent = {}
    fire(1, "around", "music", "2", OTHER, 80, 0)
    fire(1, "around", "music", "2", CLIP, 80, -1)
    fire(1, "around", "music", "2", CLIP, 80, 0 / 0)
    eq(last("near", 2), nil)
    named(function() Config.Features.musicSpeaker = false end)
    ask(1, "music", "find", "https://youtu.be/" .. CLIP)
    world.sent = {}
    fire(1, "around", "music", "2", CLIP, 80, 0)
    eq(last("near", 2), nil)
end)

test("stories_music_and_privacy_can_be_off", function()
    named(function()
        local F = Config.Features
        F.feedPrivate, F.feedClose, F.storySongs, F.storyHearts, F.storySeen, F.playlists = false, false, false, false, false, false
    end)
    eq({ ask(1, "feed", "private", true), ask(1, "feed", "asks"), ask(1, "feed", "close"), ask(1, "music", "lists") }, { "silent", "silent", "silent", "silent" })
    eq(select(2, ask(1, "feed", "post", "x", false, false, 2)), "post_bad")
    local _, _, made = story(1, false, "x", 1, 50, 1, CLIP, 0, 1)
    eq({ made[2], made[7], ask(2, "story", "heart", made[1], true), ask(1, "story", "seen", made[1]) }, { 1, false, "silent", "silent" })
    named(function() Config.Features.stories = false end)
    eq(world.net.story, nil)
    named(function()
        Config.Features.stories = false
        for _, app in ipairs(Config.Apps) do
            app.enable = app.id ~= "music"
        end
    end)
    eq(world.net.music, nil)
end)

test("a_long_list_comes_in_pages", function()
    named(function() Config.Feed.page = 2 end)
    for i = 1, 5 do
        post(i, "post " .. i)
    end
    local list = ask(1, "feed", "list")
    eq({ list[1][1][5], list[1][2][5] }, { "post 5", "post 4" })
    list = ask(1, "feed", "list", list[2])
    eq({ list[1][1][5], list[1][2][5] }, { "post 3", "post 2" })
    list = ask(1, "feed", "list", list[2])
    eq({ list[1][1][5], list[2] }, { "post 1", false })
end)

test("every_part_of_the_world_chat_can_be_off", function()
    named(function()
        local F = Config.Features
        F.feedPictures, F.feedReplies, F.feedLikes, F.feedReposts, F.feedReport, F.feedFollow = false, false, false, false, false, false
    end)
    Config.DatabaseAddPicture(1, { name = "k3f0x9a2m7qd", width = 900, height = 1200 })
    eq(select(2, post(1, "x", { "k3f0x9a2m7qd" })), "post_bad")
    local id = post(1, "x")
    eq(select(2, post(2, "y", false, id)), "post_gone")
    eq({ ask(2, "feed", "mark", id, 1, true), ask(2, "feed", "report", id), ask(2, "feed", "follow", 1, true), ask(2, "feed", "people", 1, true) }, { "silent", "silent", "silent", "silent" })
    eq(select(2, ask(2, "feed", "list", false, "follows")), "failed")
    named(function() Config.Features.feedLikes = false end)
    id = post(1, "x")
    eq(select(2, ask(2, "feed", "mark", id, 1, true)), "failed")
    town(function()
        for _, app in ipairs(Config.Apps) do
            if app.id == "feed" then
                app.enable = false
            end
        end
    end)
    eq(world.net.feed, nil)
end)

--@ 3 and 4 are on duty, 5 is not, 1 and 2 are nobody
local function station(before)
    return town(function()
        world.players[3].job = { name = "police", grade = 1 }
        world.players[4].job = { name = "police", grade = 1 }
        world.players[5].job = { name = "police", grade = 1, onDuty = false }
        world.at = { [1] = 1234.5 }
        if before then
            before()
        end
    end)
end

--@ What somebody on duty hears: { code, ... } of each push
local function heard(id)
    local out = {}
    for i, m in ipairs(pushed(id, "desk")) do
        out[i] = table.move(m, 4, #m, 1, {})
    end
    return out
end

local function wrote(id, text, service)
    local sent, why = ask(id, "chat", "send", service or "191", 1, text or "Help me", false)
    return sent and ask(3, "desk", "list")[2][1] or sent, why
end

local function duty(id, on)
    world.players[id].job.onDuty = on
    world.sent = {}
    for _, run in ipairs(world.handlers["esx:setDuty"]) do
        run(id, on, world.players[id].job.name)
    end
    pass(500)
end

test("writing_to_a_service_reaches_everybody_on_duty_as_one_request", function()
    local n = station()
    local sent = ask(1, "chat", "send", "191", 1, " Somebody robs the shop ", false)
    eq({ sent[3], #world.db.messages, #heard(1), #heard(2), #heard(5) }, { "Somebody robs the shop", 1, 0, 0, 0 })
    local got, same = heard(3), heard(4)
    eq({ #got, #same, got[1][1], got[1][2][1] == same[1][2][1], got[1][3] }, { 1, 1, 2, true, 0 })
    local r = got[1][2]
    eq({ r[2], r[3], r[4], r[6], r[7], r[13], r[16], r[17] }, { 1, 1, 0, "Player 1", n[1], "Somebody robs the shop", false, false })
    eq({ r[9], r[10] }, { 1200.0, 0.0 })
    ask(1, "chat", "send", sent[1], 1, "Two of them", false)
    eq({ heard(3)[1][1], heard(3)[1][2], heard(3)[1][5], heard(3)[1][7] }, { 3, r[1], "Two of them", 0 })
    local count = 0
    for _ in pairs(world.db.desk) do
        count = count + 1
    end
    eq({ count, #ask(3, "desk", "list")[2], ask(5, "desk", "list"), ask(2, "desk", "list") }, { 1, 1, { {}, {}, {} }, { {}, {}, {} } })
end)

test("the_way_there_is_only_for_who_took_it", function()
    station()
    local r = wrote(1)
    ask(1, "chat", "send", "191", 3, "9.0 9.0", false)
    eq({ heard(3)[1][1], heard(3)[1][2][9], heard(3)[2][5] }, { 1, 1200.0, "1200.0 0.0" })
    eq(world.db.messages[2].body, "1234.5 0.0")
    local open = ask(4, "desk", "open", r[1])
    eq({ #open[2], open[2][1][2], open[2][1][3], open[2][1][4], open[3] }, { 2, 0, 3, "1200.0 0.0", false })
    local mine = ask(3, "desk", "take", r[1])
    eq({ mine[3], mine[9], mine[16] }, { 2, 1234.5, true })
    eq(heard(4), { { 4, r[1], 3, "Player 3" } })
    eq(ask(3, "desk", "open", r[1])[2][2][4], "1234.5 0.0")
    eq({ ask(4, "desk", "open", r[1])[2][2][4], ask(4, "desk", "list")[2][1][9] }, { "1200.0 0.0", 1200.0 })
end)

test("two_who_take_it_at_once_are_one", function()
    station(function() world.cases = { asked = {}, refs = {} } end)
    local r = wrote(1)
    world.sent = {}
    world.net.desk[2](3, 1, "take", r[1])
    world.net.desk[2](4, 1, "take", r[1])
    pass(1000)
    eq({ last("answer", 3)[4][4], last("answer", 4)[4], key(last("answer", 4)[5]) }, { 3, false, "desk_taken" })
    eq({ world.db.desk[r[1]].taker, world.db.desk[r[1]].state }, { 3, 2 })
    eq({ ask(4, "desk", "take", r[1]) }, { false, "desk_taken" })
    eq({ ask(4, "desk", "give", r[1]) }, { false, "desk_not_yours" })
    eq({ ask(4, "desk", "close", r[1], 1) }, { false, "desk_not_yours" })
    eq({ ask(4, "desk", "say", r[1], 1, "hi") }, { false, "desk_not_yours" })
end)

test("the_caller_sees_the_service_and_the_others_who_wrote", function()
    station()
    local r = wrote(1)
    local room = world.db.messages[1].chat
    world.sent = {}
    eq(ask(3, "desk", "take", r[1])[3], 2)
    local got = pushed(1, "message")[1]
    eq({ got[4], got[5][2], got[5][3], got[5][4], got[6][1], got[6][2], got[6][5], got[7] }, { room, 0, 5, "desktaken", 4, "police", false, 1 })
    eq(ask(3, "desk", "say", r[1], 1, "On the way")[2], "On the way")
    got = pushed(1, "message")[1]
    eq({ got[5][2], got[5][4], got[6][5] }, { 0, "On the way", false })
    eq({ heard(4)[1][1], heard(4)[1][6], heard(4)[1][7], heard(4)[1][9] }, { 3, 3, 1, "Player 3" })
    local talk = ask(4, "desk", "open", r[1])[2]
    eq({ talk[1][2], talk[1][5], talk[2][2], talk[2][4], talk[3][2] }, { 3, "Player 3", -1, "desktaken", 0 })
    local shown = ask(1, "chat", "room", room)
    eq({ shown.room.kind, shown.room.desk, shown.names, shown.messages[1][2] }, { 4, { 1, 2, false, true }, nil, 0 })
    Config.Requests.names = true
    ask(3, "desk", "say", r[1], 1, "Two minutes")
    eq(pushed(1, "message")[1][6][5], "Player 3")
    shown = ask(1, "chat", "room", room)
    eq({ shown.room.desk[3], shown.names[1][2], #shown.names }, { "Player 3", "Player 3", 2 })
end)

test("a_call_and_a_message_are_one_request", function()
    station()
    tap(1, "hang", tap(1, "dial", "191", true))
    pass(2000)
    local r = ask(3, "desk", "list")[2][1]
    eq({ r[6], r[7], r[13] }, { false, false, "deskcalled" })
    ask(1, "chat", "send", "191", 1, "It is a fire", false)
    eq({ heard(3)[1][1], heard(3)[1][2][1], heard(3)[1][2][6] }, { 1, r[1], "Player 1" })
    tap(1, "hang", tap(1, "dial", "191"))
    eq(#ask(3, "desk", "list")[2], 1)
end)

test("a_phone_that_rings_for_the_service_does_not_say_it_twice", function()
    station(function() world.players[4].items = {} end)
    world.sent = {}
    tap(1, "dial", "191")
    eq({ heard(3)[1][1], heard(3)[1][3], #heard(4) }, { 2, 15, 0 })
end)

test("nobody_on_duty_is_said_and_the_request_waits", function()
    station()
    duty(3, false)
    duty(4, false)
    ask(1, "chat", "send", "191", 1, "Hello?", false)
    pass(2000)
    eq(world.db.messages[2].body, "desknobody")
    duty(4, true)
    local got = pushed(4, "desks")[1]
    eq({ got[4], #got[5], got[5][1][13] }, { { 1 }, 1, "Hello?" })
    eq(ask(4, "desk", "take", got[5][1][1])[16], true)
    eq({ tap(1, "dial", "1669") }, { false, "call_nobody" })
    eq(ask(1, "chat", "rooms")[1][3] ~= nil, true)
end)

test("who_goes_off_duty_sees_nothing_any_more_and_somebody_else_can_go", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    duty(3, false)
    eq({ pushed(3, "desks")[1][4], pushed(3, "desks")[1][5], #heard(3) }, { {}, {}, 0 })
    eq({ heard(4)[1][1], heard(4)[1][2][3], heard(4)[1][2][4], heard(4)[1][3] }, { 2, 1, 0, 0 })
    for _, what in ipairs({ "open", "take", "give", "close" }) do
        eq({ ask(3, "desk", what, r[1]) }, { false, "desk_gone" })
    end
    eq({ ask(3, "desk", "say", r[1], 1, "hi") }, { false, "desk_gone" })
    eq({ world.db.desk[r[1]].taker, world.db.messages[#world.db.messages].body }, { 0, "deskback" })
    ask(4, "desk", "take", r[1])
    leave(4)
    pass(1000)
    eq(world.db.desk[r[1]].state, 1)
end)

test("who_gets_another_job_or_no_phone_loses_the_request", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    world.guarded[3] = true
    eq(ask(3, "desk", "say", r[1], 1, "hi"), false)
    pass(130000)
    eq(world.db.desk[r[1]].state, 1)
    world.guarded[3] = nil
    ask(3, "desk", "take", r[1])
    world.players[3].job = { name = "taxi", grade = 1 }
    for _, run in ipairs(world.handlers["esx:setJob"]) do
        run(3)
    end
    pass(500)
    eq({ world.db.desk[r[1]].state, ask(3, "desk", "list") }, { 1, { {}, {}, {} } })
end)

test("a_request_is_given_back_closed_and_a_new_message_is_a_new_one", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    eq(ask(3, "desk", "give", r[1]), true)
    eq({ heard(4)[1][1], heard(4)[1][3], heard(3)[1][3] }, { 2, 0, 15 })
    ask(4, "desk", "take", r[1])
    eq(ask(4, "desk", "close", r[1]), true)
    eq({ heard(3)[1], #ask(3, "desk", "list")[2], world.db.desk[r[1]].state }, { { 5, r[1] }, 0, 3 })
    eq({ ask(3, "desk", "open", r[1]) }, { false, "desk_gone" })
    eq(ask(1, "chat", "room", world.db.messages[1].chat).room.desk[2], false)
    local again = wrote(1, "It is me again")
    eq({ again[1] ~= r[1], #ask(3, "desk", "open", again[1])[2], world.db.desk[again[1]].chat == world.db.desk[r[1]].chat }, { true, 1, true })
end)

test("what_a_caller_can_send_is_checked", function()
    local n = station()
    local room = ask(1, "chat", "send", "191", 1, "one", false)[1]
    eq({ ask(1, "chat", "send", room, 4, n[2] .. " Bo", false) }, { false, "chat_bad" })
    eq({ ask(1, "chat", "send", room, 1, ("x"):rep(5000), false) }, { false, "chat_bad" })
    eq({ ask(1, "chat", "send", "192", 1, "x", false) }, { false, "number_none" })
    eq(select(2, ask(1, "chat", "unsend", room, world.db.messages[1].id)), "chat_late")
    eq(select(2, ask(1, "chat", "nick", room, 1, "x")) ~= nil, true)
    eq(ask(2, "chat", "room", room), false)
    eq({ ask(2, "chat", "send", room, 1, "x", false) }, { false, "chat_gone" })
    eq({ ask(1, "chat", "find", "191")[1], ask(1, "chat", "find", "191")[6] }, { room, 1 })
end)

test("nobody_floods_a_service", function()
    station(function()
        Config.Requests.pace = { times = 3, within = 600 }
        Config.Requests.open, Config.Requests.hour = 2, 3
    end)
    for i = 1, 3 do
        ask(1, "chat", "send", "191", 1, "text " .. i, false)
    end
    eq({ ask(1, "chat", "send", "191", 1, "text 4", false) }, { false, "desk_slow" })
    ask(2, "chat", "send", "191", 1, "a", false)
    ask(2, "chat", "send", "1669", 1, "b", false)
    eq({ ask(2, "chat", "send", "1111", 1, "c", false) }, { false, "desk_many" })
    pass(700000)
    local list = ask(3, "desk", "list")[2]
    for _, r in ipairs(list) do
        ask(3, "desk", "take", r[1])
        ask(3, "desk", "close", r[1])
    end
    ask(2, "chat", "send", "191", 1, "d", false)
    pass(1000)
    local again = ask(3, "desk", "list")[2][1]
    ask(3, "desk", "take", again[1])
    ask(3, "desk", "close", again[1])
    eq({ ask(2, "chat", "send", "191", 1, "e", false) }, { false, "desk_often" })
    Config.Requests.most = 0
    eq({ ask(4, "chat", "send", "191", 1, "e", false) }, { false, "desk_full" })
end)

test("two_messages_at_once_are_one_request", function()
    station()
    pass(5000)
    world.net.chat[2](1, 1, "send", "191", 1, "one", false)
    world.net.chat[2](1, 2, "send", "191", 1, "two", false)
    pass(2000)
    eq({ #ask(3, "desk", "list")[2], #world.db.messages }, { 1, 2 })
end)

test("a_request_is_the_same_one_as_the_case", function()
    station(function() world.cases = { asked = {}, refs = {} } end)
    local r = wrote(1)
    pass(1000)
    local C = world.cases
    eq({ C.asked, C.last.playerId, C.last.name, C.last.coords.x }, { { { "open", r[1] } }, 1, "Player 1", 1234.5 })
    local case = C.refs[r[1]]
    ask(3, "desk", "take", r[1])
    eq({ C.asked[2], ask(3, "desk", "list")[2][1][18] }, { { "take", case, 3 }, { "caught", "nobody" } })
    world.watch("police", "taken", case, 4)
    pass(100)
    eq({ ask(4, "desk", "list")[2][1][16], ask(4, "desk", "say", r[1], 1, "me too")[2] }, { true, "me too" })
    world.watch("police", "left", case, 3)
    pass(100)
    eq({ world.db.desk[r[1]].taker, world.db.desk[r[1]].state }, { 4, 2 })
    eq({ ask(4, "desk", "close", r[1]) }, { false, "desk_refused" })
    eq(ask(4, "desk", "close", r[1], 2), true)
    eq({ C.asked[#C.asked], world.db.desk[r[1]].state }, { { "close", case, 4, "nobody" }, 3 })
end)

test("a_case_taken_or_closed_over_there_is_the_same_on_the_phone", function()
    station(function() world.cases = { asked = {}, refs = {} } end)
    local r = wrote(1)
    local case = world.cases.refs[r[1]]
    world.sent = {}
    world.watch("police", "taken", case, 4)
    pass(100)
    eq({ heard(3), heard(4)[1][2][9], pushed(1, "message")[1][5][4] }, { { { 4, r[1], 4, "Player 4" } }, 1234.5, "desktaken" })
    eq({ ask(3, "desk", "take", r[1]) }, { false, "desk_taken" })
    world.watch("police", "closed", case)
    pass(100)
    eq({ #ask(3, "desk", "list")[2], world.db.desk[r[1]].state }, { 0, 3 })
end)

test("a_case_that_ran_out_or_says_no_does_not_lose_the_request", function()
    station(function() world.cases = { asked = {}, refs = {} } end)
    local r = wrote(1)
    world.watch("police", "expired", world.cases.refs[r[1]])
    pass(100)
    eq(world.db.desk[r[1]].state, 1)
    world.cases.refs, world.cases.no = {}, "far"
    eq({ ask(3, "desk", "take", r[1]) }, { false, "desk_refused" })
    world.cases.no = "gone"
    eq(ask(3, "desk", "take", r[1])[16], true)
end)

test("the_others_of_a_case_keep_it_when_the_first_one_leaves", function()
    station(function()
        world.cases = { asked = {}, refs = {} }
        world.players[5].job.onDuty = true
    end)
    local r = wrote(1)
    local case = world.cases.refs[r[1]]
    for id = 3, 5 do
        world.watch("police", "taken", case, id)
        pass(100)
    end
    world.sent = {}
    world.watch("police", "left", case, 3)
    pass(100)
    local five = heard(5)
    eq({ #five, five[1][1], five[1][2][4], five[1][2][16] }, { 1, 1, 4, true })
    eq(heard(3)[1], { 4, r[1], 4, "Player 4" })
end)

test("a_hidden_call_says_nothing_about_an_open_request_with_a_name", function()
    station(function() world.cases = { asked = {}, refs = {} } end)
    local r = wrote(1)
    pass(60000)
    world.sent = {}
    eq(tap(1, "dial", "191", true) ~= false, true)
    eq({ #heard(3), #heard(4), ask(3, "desk", "list")[2][1][13] }, { 0, 0, "Help me" })
    eq(r[6], "Player 1")
end)

test("who_sees_the_card_of_the_case_does_not_hear_of_it_from_the_phone_too", function()
    station(function() world.cases = { asked = {}, refs = {}, seen = { key = "case:call", players = { 3 } } } end)
    ask(1, "chat", "send", "191", 1, "Help me", false)
    eq({ heard(3)[1][1], heard(3)[1][3], heard(4)[1][3] }, { 2, 15, 0 })
    ask(3, "desk", "set", "case:call", 8)
    ask(2, "chat", "send", "191", 1, "Me too", false)
    eq(heard(3)[1][3], 0)
end)

test("a_job_script_that_does_not_answer_holds_no_request_back", function()
    station(function() world.cases = { asked = {}, refs = {}, seen = { key = "case:call", players = { 3 } } } end)
    local open = Config.Cases.police.open
    Config.Cases.police.open = function(...)
        Wait(8000)
        return open(...)
    end
    world.sent = {}
    world.net.chat[2](1, 1, "send", "191", 1, "Help me", false)
    pass(1500)
    eq({ heard(3)[1][1], heard(3)[1][3] }, { 2, 0 })
end)

test("a_closed_request_stays_closed_when_the_database_was_away", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    local real, away = Config.DatabaseSaveRequest, true
    Config.DatabaseSaveRequest = function(...)
        if away then
            error("away")
        end
        return real(...)
    end
    eq(ask(3, "desk", "close", r[1]), true)
    away = false
    pass(130000)
    eq(world.db.desk[r[1]].state, 3)
end)

test("who_leaves_while_the_first_message_is_written_down_leaves_no_request", function()
    station()
    local real = Config.DatabaseAddRequest
    Config.DatabaseAddRequest = function(...)
        Wait(500)
        return real(...)
    end
    world.net.chat[2](1, 1, "send", "191", 1, "Help me", false)
    pass(100)
    leave(1)
    pass(2000)
    eq(ask(3, "desk", "list")[2], {})
    for _, r in pairs(world.db.desk) do
        eq(r.state, 3)
    end
end)

test("a_framework_file_from_before_still_opens_the_phone", function()
    station(function() world.oldFramework = true end)
    local r = wrote(1)
    eq({ ask(3, "desk", "take", r[1])[16], ask(2, "desk", "list")[1] }, { true, {} })
end)

test("the_list_asks_once_for_each_service_whether_somebody_works_there", function()
    station()
    ask(1, "chat", "send", "191", 1, "a", false)
    ask(2, "chat", "send", "191", 1, "b", false)
    local real, count = Config.FrameworkWorks, 0
    Config.FrameworkWorks = function(...)
        count = count + 1
        return real(...)
    end
    local function list()
        ask(3, "desk", "list")
        count = 0
        return #ask(3, "desk", "list")[2], count
    end
    local two, first = list()
    ask(4, "chat", "send", "191", 1, "c", false)
    local three, second = list()
    eq({ two, three, second }, { 2, 3, first })
end)

test("two_callers_of_one_case_are_closed_one_by_one_on_the_phone", function()
    station(function() world.cases = { asked = {}, refs = {}, same = 7 } end)
    ask(1, "chat", "send", "191", 1, "a", false)
    ask(2, "chat", "send", "191", 1, "b", false)
    local list = ask(3, "desk", "list")[2]
    ask(3, "desk", "take", list[1][1])
    eq({ ask(3, "desk", "list")[2][1][16], ask(3, "desk", "list")[2][2][16] }, { true, true })
    eq(ask(3, "desk", "close", list[1][1]), true)
    eq({ #ask(3, "desk", "list")[2], world.cases.asked[#world.cases.asked][1] }, { 1, "take" })
    ask(3, "desk", "close", list[2][1], 1)
    eq({ #ask(3, "desk", "list")[2], world.cases.asked[#world.cases.asked][1] }, { 0, "close" })
end)

test("the_phone_goes_on_alone_while_the_job_script_is_away", function()
    station(function() world.cases = { asked = {}, refs = {} } end)
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    world.cases = nil
    for _, run in ipairs(world.handlers.onResourceStop) do
        run("raven_police")
    end
    pass(100)
    eq({ ask(3, "desk", "say", r[1], 1, "still here")[2], ask(3, "desk", "list")[2][1][18] }, { "still here", false })
    world.cases = { asked = {}, refs = {} }
    world.watch("police", "ready")
    pass(1000)
    eq({ world.cases.asked[1], world.cases.asked[2][1], world.cases.asked[2][3] }, { { "open", r[1] }, "take", 3 })
    eq(world.db.desk[r[1]].taker, 3)
    world.cases = nil
    eq(ask(3, "desk", "close", r[1], 1), true)
end)

test("requests_are_still_there_after_a_restart", function()
    local now
    station(function()
        world.cases = { asked = {}, refs = {} }
        now = PhoneChat.idOf(os.time() - 60)
        world.before = function(db)
            for i = 1, 5 do
                db.users[i] = { uid = i, identifier = i == 1 and "char:one" or "char:" .. i, number = "08000000" .. i .. "0", named = 0, code_size = 0, name = "Name " .. i }
            end
            db.rooms[5] = { id = 5, kind = 4, pair = "!police:1", name = "police", last_id = now + 1 }
            db.members[1] = { chat = 5, uid = 1, role = 0, flags = 0, unread = 0, read_id = 0, clear_id = 0 }
            db.messages[1] = { chat = 5, id = now + 1, sender = 1, kind = 1, body = "Help" }
            local function r(id, uid, service, state, taker)
                db.desk[id] = { id = id, chat = 5, uid = uid, service = service, state = state, taker = taker, hidden = 0, x = 10.0, y = 20.0, z = 0.0, closed = 0 }
            end
            r(now, 1, "police", 2, 3)
            r(now + 2, 2, "police", 1, 0)
            r(now + 4, 2, "nothing", 1, 0)
        end
    end)
    pass(3000)
    local list = ask(4, "desk", "list")[2]
    eq({ #list, list[2][1], list[2][3], list[2][5], list[2][6], list[2][9] }, { 2, now, 2, "Name 3", "Name 1", 0.0 })
    eq(ask(3, "desk", "list")[2][1][9], 10.0)
    local asked = {}
    for _, one in ipairs(world.cases.asked) do
        asked[one[1]] = (asked[one[1]] or 0) + 1
    end
    eq({ asked, #world.console }, { { open = 2, take = 1 }, 0 })
    eq(ask(3, "desk", "open", now)[2][1][4], "Help")
    ask(1, "chat", "send", "191", 1, "Hello", false)
    eq(#ask(4, "desk", "list")[2], 2)
end)

test("a_wiped_phone_closes_its_requests", function()
    station()
    local r = wrote(1)
    ask(1, "self", "wipe")
    pass(1000)
    eq({ world.db.desk[r[1]].state, #ask(3, "desk", "list")[2] }, { 3, 0 })
end)

test("the_caller_who_left_is_still_helped", function()
    station()
    local r = wrote(1)
    leave(1)
    eq(ask(3, "desk", "take", r[1])[16], true)
    eq(ask(3, "desk", "say", r[1], 1, "Where are you?")[2], "Where are you?")
    pass(2000)
    for _, m in ipairs(world.db.members) do
        eq({ m.uid, m.unread }, { 1, 2 })
    end
    eq(ask(3, "desk", "close", r[1]), true)
end)

test("an_own_request_is_for_the_others", function()
    station()
    ask(3, "chat", "send", "191", 1, "I need help", false)
    eq({ #heard(4), heard(4)[1][3], heard(3)[1][3], heard(3)[1][2][17] }, { 1, 0, 15, true })
    local r = ask(3, "desk", "list")[2][1]
    eq({ ask(3, "desk", "take", r[1]) }, { false, "desk_own" })
    duty(4, false)
    ask(3, "chat", "send", "1669", 1, "x", false)
    pass(2000)
    eq(world.db.messages[#world.db.messages].body, "desknobody")
end)

test("every_work_notification_has_a_switch_and_off_is_only_quiet", function()
    station()
    eq(ask(3, "desk", "work")[1], {})
    eq(ask(1, "desk", "work"), false)
    eq({ ask(1, "desk", "set", "new", 1) }, { false, "desk_not_yours" })
    eq(ask(3, "desk", "set", "new", 1)[1], { new = 1 })
    ask(1, "chat", "send", "191", 1, "Help", false)
    eq({ heard(3)[1][1], heard(3)[1][3], heard(4)[1][3] }, { 2, 1, 0 })
    local r = ask(3, "desk", "list")[2][1]
    ask(4, "desk", "take", r[1])
    ask(1, "chat", "send", "191", 1, "More", false)
    eq({ heard(3)[1][7], heard(4)[1][7], heard(4)[1][10] }, { 1, 0, 1 })
    ask(3, "desk", "set", "others", 6)
    ask(4, "desk", "pause", true)
    ask(1, "chat", "send", "191", 1, "And more", false)
    eq({ heard(3)[1][7], heard(4)[1][7] }, { 6, 15 })
    eq(ask(4, "desk", "pause", false)[2], 0)
    eq({ (ask(3, "desk", "set", "NEW", 1)), (ask(3, "desk", "set", "new", 99)) }, { false, false })
    eq(json.decode(world.db.work[3]).rows, { new = 1, others = 6 })
    leave(3)
    join(3)
    eq(ask(3, "desk", "work")[1], { new = 1, others = 6 })
end)

test("the_same_text_again_and_again_does_not_reach_a_service", function()
    station(function()
        Config.Requests.pace = { times = 50, within = 60 }
        Config.Messages.same = { times = 3, within = 600 }
    end)
    local why
    for _ = 1, Config.Messages.same.times + 1 do
        why = select(2, ask(1, "chat", "send", "191", 1, "Help", false))
    end
    eq({ why, #world.db.messages }, { "chat_same", Config.Messages.same.times })
end)

test("the_owner_can_keep_a_notification_on", function()
    station(function() Config.Work.locked = { "new" } end)
    eq({ ask(3, "desk", "set", "new", 1) }, { false, "work_locked" })
    eq({ ask(3, "desk", "set", "case:rob new", 1) }, { false, "work_locked" })
    eq(ask(3, "desk", "work")[1], {})
    eq(ask(3, "desk", "set", "case:rob case:bank", 1)[1], { ["case:rob"] = 1, ["case:bank"] = 1 })
    ask(3, "desk", "pause", true)
    ask(1, "chat", "send", "191", 1, "Help", false)
    eq(heard(3)[1][3], 0)
    eq(world.api.getWork(3, { "new", "down" }).new, { bits = 0, quiet = 0 })
    eq(world.api.getWork(3, { "down" }).down.quiet > os.time(), true)
end)

test("a_muted_service_call_is_still_in_the_list", function()
    station()
    ask(3, "desk", "set", "call", 1)
    tap(1, "dial", "191")
    eq({ line(3)[1][8], line(4)[1][8] }, { 1, 0 })
    eq(heard(3)[1][3], 0)
end)

test("a_service_can_be_for_calls_or_for_messages_only_or_not_there", function()
    station(function()
        Config.Services = {
            { name = "police", number = "191", jobs = { police = 0 }, duty = true, write = false },
            { name = "taxi", number = "1112", jobs = { taxi = 0 }, call = false },
            { name = "bad name", number = "x", jobs = { a = 0 } },
        }
        world.players[4].job = { name = "taxi", grade = 0 }
    end)
    eq({ ask(1, "chat", "send", "191", 1, "x", false) }, { false, "number_none" })
    tap(1, "hang", tap(1, "dial", "191"))
    eq(next(world.db.desk), nil)
    eq(#ask(1, "chat", "send", "1112", 1, "Pick me up", false), 4)
    eq(#heard(4), 1)
    eq({ tap(1, "dial", "1112") }, { false, "number_none" })
    eq(#world.console, 1)
end)

test("requests_and_work_notifications_can_be_off", function()
    station(function() Config.Features.requests, Config.Features.workNotices = false, false end)
    eq(world.net.desk, nil)
    eq({ ask(1, "chat", "send", "191", 1, "x", false) }, { false, "number_none" })
    local id = tap(1, "dial", "191", true)
    eq({ line(3)[1][2], line(3)[1][4][1][2] ~= false, next(world.db.desk), world.api.getRequests() }, { 2, true, nil, {} })
    tap(1, "hang", id)
    station(function() Config.Features.workNotices = false end)
    eq(ask(3, "desk", "set", "new", 1), "silent")
    ask(1, "chat", "send", "191", 1, "x", false)
    eq(heard(3)[1][3], 0)
end)

test("other_resources_open_take_and_close_requests_too", function()
    station()
    local said = {}
    local function api(name, ...)
        local args, out = { ... }, nil
        CreateThread(function() out = { world.api[name](table.unpack(args)) } end)
        pass(500)
        return table.unpack(out)
    end
    Config.Hooks.RequestTaken = function(id, r) said[#said + 1] = { id, r.id } end
    eq(api("openRequest", 1, "police", "A fire"), true)
    local r = api("getRequests", "police")[1]
    eq({ r.state, r.playerId, r.coords.x, #api("getRequests", "mechanic") }, { "waiting", 1, 1234.5, 0 })
    eq({ api("takeRequest", 1, r.id) }, { false, "desk_gone" })
    eq({ api("takeRequest", 3, r.id), said[1] }, { true, { 3, r.id } })
    eq(api("giveBackRequest", 3, r.id), true)
    eq({ api("closeRequest", r.id), api("closeRequest", r.id) }, { true, false })
    Config.Hooks.WillRequest = function() return false, "Not today" end
    eq({ api("openRequest", 2, "police", "x") }, { false, "Not today" })
end)

--@ What a phone shows of the first person in its first call
local function other(id)
    return line(id)[1][4][1]
end

test("whoever_took_a_request_calls_back_in_the_name_of_the_service", function()
    local n = station()
    local r = wrote(1)
    eq({ tap(3, "back", r[1]) }, { false, "desk_not_yours" })
    ask(3, "desk", "take", r[1])
    eq({ tap(4, "back", r[1]) }, { false, "desk_not_yours" })
    eq({ tap(5, "back", r[1]) }, { false, "desk_gone" })
    eq({ tap(3, "back", "x") }, { false, "desk_gone" })
    local id = tap(3, "back", r[1])
    eq({ line(3)[1][2], other(3)[2], line(1)[1][2], other(1), line(1)[1][6] }, { 1, n[1], 2, { -1, "191", false, false, 1, false }, false })
    eq(tap(1, "answer", id), true)
    tap(3, "mute", id, true)
    eq({ other(1)[2], other(1)[6], last("calls", 1)[5], world.voice[1] == world.voice[3] }, { "191", true, {}, true })
    tap(1, "hang", id)
    pass(2000)
    eq({ ask(1, "call", "list")[1][2], ask(1, "call", "list")[1][3], ask(3, "call", "list")[1][2], ask(3, "call", "list")[1][3] }, { "191", 2, n[1], 1 })
end)

test("a_hidden_caller_is_called_back_without_showing_the_number", function()
    local n = station()
    tap(1, "hang", tap(1, "dial", "191", true))
    pass(2000)
    local r = ask(3, "desk", "list")[2][1]
    ask(3, "desk", "take", r[1])
    local heard_ = {}
    Config.Hooks.WillCall = function(playerId, number, service)
        heard_ = { playerId, number, service }
        return true
    end
    local id = tap(3, "back", r[1])
    eq({ other(3), heard_ }, { { -1, false, false, false, 2, false }, { 3, "", "police" } })
    tap(1, "answer", id)
    eq({ other(3)[1], other(3)[2], other(3)[3] }, { -1, false, false })
    tap(3, "hang", id)
    pass(2000)
    eq(ask(3, "call", "list")[1][2], "")
    for _, sent in ipairs(world.db.calls) do
        eq(sent.owner ~= 3 or sent.number ~= n[1], true)
    end
    Config.Requests.back.hidden = false
    eq({ tap(3, "back", r[1]) }, { false, "desk_hides" })
end)

test("a_call_back_that_is_missed_is_one_from_the_service", function()
    local n = station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    tap(3, "back", r[1])
    during(31000)
    pass(2000)
    local row = ask(1, "call", "list")[1]
    eq({ row[2], row[3], select(2, line(3)) }, { "191", 3, nil })
    leave(1)
    eq({ tap(3, "back", r[1]) }, { false, "call_off" })
    pass(2000)
    join(1)
    row = ask(1, "call", "list")[1]
    eq({ row[2], row[3], n[3] ~= "191" }, { "191", 3, true })
end)

test("calling_back_goes_on_for_a_while_after_the_request_is_over", function()
    station(function() Config.Requests.back.after = 10 end)
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    ask(3, "desk", "close", r[1])
    local list = ask(3, "desk", "list")
    eq({ #list[2], #list[3], list[3][1][1][1], list[3][1][1][3], list[3][1][2] > 500 }, { 0, 1, r[1], 3, true })
    eq({ #ask(4, "desk", "list")[3], tap(4, "back", r[1]) }, { 0, false, "desk_gone" })
    local id = tap(3, "back", r[1])
    eq(other(1)[2], "191")
    tap(3, "hang", id)
    pass(11 * 60000)
    eq({ tap(3, "back", r[1]) }, { false, "desk_gone" })
    eq(#ask(3, "desk", "list")[3], 0)
end)

test("who_closes_a_request_hears_how_long_they_can_call", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    world.sent = {}
    world.net.desk[2](3, 9, "close", r[1])
    pass(500)
    eq({ heard(3)[1], heard(4)[1] }, { { 5, r[1], Config.Requests.back.after * 60 }, { 5, r[1] } })
end)

test("after_the_shift_or_with_an_erased_phone_nobody_calls_back", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    ask(3, "desk", "close", r[1])
    duty(3, false)
    eq({ tap(3, "back", r[1]) }, { false, "desk_gone" })
    duty(3, true)
    eq(#pushed(3, "desks")[1][6], 1)
    r = wrote(2)
    ask(3, "desk", "take", r[1])
    ask(2, "self", "wipe")
    pass(1000)
    eq({ tap(3, "back", r[1]) }, { false, "desk_gone" })
end)

test("a_personal_number_only_shows_when_the_owner_wants_it", function()
    local n = station(function() Config.Requests.back.number = true end)
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    tap(3, "hang", tap(3, "back", r[1]))
    pass(2000)
    eq(ask(1, "call", "list")[1][2], n[3])
    tap(3, "back", r[1], true)
    eq(other(1)[2], false)
end)

test("calling_back_can_be_off_and_stops_when_nobody_answers", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    for _ = 1, Config.Calls.pause.tries do
        tap(3, "hang", tap(3, "back", r[1]))
    end
    eq({ tap(3, "back", r[1]) }, { false, "call_pause" })
    station(function() Config.Requests.back.enable = false end)
    r = wrote(1)
    ask(3, "desk", "take", r[1])
    eq({ tap(3, "back", r[1]) }, { false, "desk_refused" })
    ask(3, "desk", "close", r[1])
    eq(#ask(3, "desk", "list")[3], 0)
end)

test("the_pause_after_calling_back_says_nothing_about_a_hidden_number", function()
    local n = station()
    tap(1, "hang", tap(1, "dial", "191", true))
    pass(2000)
    local r = ask(3, "desk", "list")[2][1]
    ask(3, "desk", "take", r[1])
    for _ = 1, Config.Calls.pause.tries do
        tap(3, "hang", tap(3, "back", r[1]))
    end
    eq({ tap(3, "back", r[1]) }, { false, "call_pause" })
    eq(math.type(tap(3, "dial", n[1])), "integer")
end)

test("a_block_counts_again_once_the_request_is_over_or_the_own_number_shows", function()
    local n = station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    ask(1, "chat", "block", n[3], true)
    local id = tap(3, "back", r[1])
    eq(math.type(id), "integer")
    tap(3, "hang", id)
    ask(3, "desk", "close", r[1])
    eq({ tap(3, "back", r[1]) }, { false, "call_busy" })
    n = station(function() Config.Requests.back.number = true end)
    r = wrote(1)
    ask(3, "desk", "take", r[1])
    ask(1, "chat", "block", n[3], true)
    eq({ tap(3, "back", r[1]) }, { false, "call_busy" })
end)

test("both_call_at_once_and_it_is_one_call", function()
    station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    local id = tap(1, "dial", "191")
    eq({ tap(3, "back", r[1]), line(3)[1][2], line(1)[1][2] }, { id, 3, 3 })
    tap(1, "hang", id)
    id = tap(3, "back", r[1])
    eq({ tap(1, "dial", "191"), line(3)[1][2] }, { id, 3 })
end)

test("a_call_back_put_together_with_another_keeps_the_service", function()
    local n = station()
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    local first = tap(3, "dial", n[4])
    tap(4, "answer", first)
    local second = tap(3, "back", r[1])
    tap(1, "answer", second)
    eq(tap(3, "merge"), true)
    for _, card in ipairs(line(1)[1][4]) do
        eq({ card[2] == n[3], card[1] == 3 }, { false, false })
    end
end)

test("a_job_script_calls_back_by_the_number_of_its_case", function()
    station(function() world.cases = { asked = {}, refs = {} } end)
    local r = wrote(1)
    local case = world.cases.refs[r[1]]
    eq({ tap(3, "case", "police", case) }, { false, "desk_gone" })
    ask(3, "desk", "take", r[1])
    local id = tap(3, "case", "police", case)
    eq({ math.type(id), other(1)[2] }, { "integer", "191" })
    eq({ tap(4, "case", "police", case) }, { false, "desk_gone" })
    eq({ tap(4, "case", "nothing", {}) }, { false, "desk_gone" })
end)

test("without_the_own_place_nobody_gets_it_until_it_is_sent", function()
    local told, before = {}, TriggerEvent
    station(function()
        Config.Requests.locate = false
        world.cases = { asked = {}, refs = {} }
    end)
    TriggerEvent = function(...) told[#told + 1] = { ... } end
    local r = wrote(1)
    tap(1, "hang", tap(1, "dial", "191"))
    pass(1000)
    TriggerEvent = before
    local C = world.cases
    eq({ r[9], r[10], C.last and C.last.coords or false, world.db.desk[r[1]].x or false }, { false, false, false, false })
    for _, one in ipairs(told) do
        if one[1] == "raven_phone:requestOpened" then
            eq(one[2].coords, nil)
        elseif one[1] == "raven_phone:serviceCalled" then
            eq(one[4].located, false)
        end
    end
    eq(world.api.getRequests("police")[1].coords, nil)
    ask(3, "desk", "take", r[1])
    ask(1, "chat", "send", "191", 3, "9.0 9.0", false)
    pass(1000)
    eq({ C.last.coords.x, ask(3, "desk", "list")[2][1][9] }, { 1234.5, 1234.5 })
end)

test("a_case_is_made_once_a_caller_without_a_place_sends_one", function()
    station(function()
        Config.Requests.locate = false
        world.cases = { asked = {}, refs = {} }
    end)
    local r = wrote(1)
    ask(3, "desk", "take", r[1])
    world.cases.asked = {}
    ask(1, "chat", "send", "191", 3, "9.0 9.0", false)
    pass(1000)
    local asked = world.cases.asked
    eq({ asked[1], asked[2][1], asked[2][3], #asked }, { { "open", r[1] }, "take", 3, 2 })
    ask(1, "chat", "send", "191", 3, "9.0 9.0", false)
    pass(1000)
    eq(#asked, 2)
end)

test("the_list_says_whether_anybody_is_on_duty_and_nothing_more", function()
    station()
    eq(ask(1, "self", "duty"), { 1 })
    duty(3, false)
    pass(6000)
    eq({ ask(1, "self", "duty"), ask(4, "self", "duty") }, { { 1 }, {} })
    duty(4, false)
    pass(6000)
    eq(ask(1, "self", "duty"), {})
    Config.ServiceStatus = false
    eq(ask(1, "self", "duty"), false)
end)

test("a_hook_reads_a_post_first_and_an_empty_phone_has_none", function()
    named()
    Config.Hooks.WillPost = function(_, p) return p.text ~= "rude", "Not like that" end
    eq(select(2, post(1, "rude")), "Not like that")
    post(1, "nice")
    ask(1, "self", "wipe")
    eq(next(world.db.posts), nil)
    eq(ask(2, "feed", "list")[1], {})
end)
