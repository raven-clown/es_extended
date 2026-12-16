local Graph = {}
LogGraph = Graph

local MAX_IDS <const> = 25

local function isStorage(r)
    return r.place ~= nil and r.identifier == r.place
end

local function holderOf(r)
    if isStorage(r) then
        return "s:" .. r.place, "storage", r.place
    end
    return "p:" .. tostring(r.identifier), "player", r.identifier
end

function Graph.new(opts)
    return {
        money = opts.money == true,
        names = opts.names,
        maxNodes = opts.maxNodes or 150,
        maxRows = opts.maxRows or 20000,
        perNode = opts.perNode,
        nodes = {},
        nodeList = {},
        edges = {},
        edgeList = {},
        seenRows = {},
        seenMoves = {},
        expanded = {},
        rows = 0,
        truncated = {},
    }
end

local function nodeKey(g, holder, r)
    if g.money and (holder:sub(1, 2) == "p:" or holder:sub(1, 2) == "s:") then
        return holder .. "#" .. r.name
    end
    return holder
end

local function addNode(g, key, info)
    local n = g.nodes[key]
    if n then
        if info.label and not n.label then
            n.label = info.label
        end
        return n, false
    end
    if #g.nodeList >= g.maxNodes then
        g.truncated.nodes = true
        return nil, false
    end
    n = {
        key = key,
        type = info.type,
        owner = info.owner,
        label = info.label,
        wallet = info.wallet,
        depth = info.depth,
        amountIn = 0,
        amountOut = 0,
    }
    g.nodes[key] = n
    g.nodeList[#g.nodeList + 1] = n
    return n, true
end

local function holderNode(g, r, depth)
    local holder, kind, owner = holderOf(r)
    local key = nodeKey(g, holder, r)
    local label = kind == "storage" and r.place or r.char or r.identifier
    local n, fresh = addNode(g, key, { type = kind, owner = holder, label = label, wallet = g.money and r.name or nil, depth = depth })
    return n, fresh, holder, owner
end

local function endpoint(g, kind, r, depth)
    local key = (kind == "source" and "in:" or "out:") .. tostring(r.resource)
    if g.money then
        key = key .. "#" .. r.name
    end
    return addNode(g, key, { type = kind, owner = key, label = r.resource, wallet = g.money and r.name or nil, depth = depth })
end

local function addEdge(g, from, to, r, amount)
    if not from or not to then
        g.truncated.edges = true
        return
    end
    local key = from.key .. "|" .. to.key .. "|" .. r.name
    local e = g.edges[key]
    if not e then
        e = { from = from.key, to = to.key, name = r.name, kind = r.kind, amount = 0, count = 0, first = r.id, last = r.id, ids = {} }
        g.edges[key] = e
        g.edgeList[#g.edgeList + 1] = e
    end
    e.amount = e.amount + amount
    e.count = e.count + 1
    if r.id < e.first then
        e.first = r.id
    end
    if r.id > e.last then
        e.last = r.id
    end
    if #e.ids < MAX_IDS then
        e.ids[#e.ids + 1] = r.id
    end
    from.amountOut = from.amountOut + amount
    to.amountIn = to.amountIn + amount
end

local function placeNode(g, place, r, depth)
    local holder = "s:" .. place
    return addNode(g, nodeKey(g, holder, r), { type = "storage", owner = holder, label = place, wallet = g.money and r.name or nil, depth = depth })
end

function Graph.absorb(g, rows, partners, depth, frontier)
    local function reach(n, fresh, holder, owner, kind)
        if n and fresh and frontier and not g.expanded[holder] then
            frontier[#frontier + 1] = { holder = holder, kind = kind, id = owner }
        end
    end
    for i = 1, #rows do
        local r = rows[i]
        if not g.seenRows[r.id] then
            g.seenRows[r.id] = true
            local amount = math.abs(tonumber(r.delta) or 0)
            local m = r.move and not g.seenMoves[r.move] and partners[r.move] and partners[r.move][r.id] or nil
            if m then
                g.seenMoves[r.move] = true
                g.seenRows[m.id] = true
                local out, gain = r, m
                if (tonumber(r.delta) or 0) > 0 then
                    out, gain = m, r
                end
                local a, fa, ha, oa = holderNode(g, out, depth)
                local b, fb, hb, ob = holderNode(g, gain, depth)
                reach(a, fa, ha, oa, isStorage(out) and "storage" or "player")
                reach(b, fb, hb, ob, isStorage(gain) and "storage" or "player")
                addEdge(g, a, b, out, amount)
            else
                local n, fresh, holder, owner = holderNode(g, r, depth)
                reach(n, fresh, holder, owner, isStorage(r) and "storage" or "player")
                local delta = tonumber(r.delta) or 0
                if r.place and not isStorage(r) then
                    local p, pf = placeNode(g, r.place, r, depth)
                    reach(p, pf, "s:" .. r.place, r.place, "storage")
                    if delta < 0 then
                        addEdge(g, n, p, r, amount)
                    else
                        addEdge(g, p, n, r, amount)
                    end
                elseif delta > 0 then
                    addEdge(g, (endpoint(g, "source", r, depth)), n, r, amount)
                else
                    addEdge(g, n, (endpoint(g, "sink", r, depth)), r, amount)
                end
            end
        end
    end
end

local function pairMap(rows)
    local map = {}
    for i = 1, #rows do
        local r = rows[i]
        if r.move then
            local list = map[r.move]
            if not list then
                list = {}
                map[r.move] = list
            end
            list[#list + 1] = r
        end
    end
    local out = {}
    for move, list in pairs(map) do
        if #list >= 2 then
            local a, b = list[1], list[2]
            out[move] = { [a.id] = b, [b.id] = a }
        end
    end
    return out
end

---@param g table from Graph.new
---@param seeds { holder: string, kind: "player"|"storage", id: string }[]
---@param q { player: fun(id: string): table[], storage: fun(place: string): table[], moves: fun(ids: string[]): table[] }
---@param maxDepth integer
function Graph.build(g, seeds, q, maxDepth)
    local frontier = {}
    for i = 1, #seeds do
        frontier[i] = seeds[i]
    end
    for depth = 0, maxDepth do
        if #frontier == 0 then
            break
        end
        local nextFrontier = {}
        for i = 1, #frontier do
            local f = frontier[i]
            if not g.expanded[f.holder] then
                if g.rows >= g.maxRows then
                    g.truncated.rows = true
                    break
                end
                g.expanded[f.holder] = true
                local rows = f.kind == "storage" and q.storage(f.id) or q.player(f.id)
                g.rows = g.rows + #rows
                if g.perNode and #rows >= g.perNode then
                    g.truncated.perNode = true
                end
                local need, have = {}, {}
                for j = 1, #rows do
                    local m = rows[j].move
                    if m and not g.seenMoves[m] then
                        if have[m] then
                            have[m] = have[m] + 1
                        else
                            have[m] = 1
                            need[#need + 1] = m
                        end
                    end
                end
                local all = rows
                local ask = {}
                for j = 1, #need do
                    if have[need[j]] < 2 then
                        ask[#ask + 1] = need[j]
                    end
                end
                if #ask > 0 then
                    local extra = q.moves(ask)
                    g.rows = g.rows + #extra
                    local ids = {}
                    all = table.move(rows, 1, #rows, 1, {})
                    for j = 1, #rows do
                        ids[rows[j].id] = true
                    end
                    for j = 1, #extra do
                        if not ids[extra[j].id] then
                            ids[extra[j].id] = true
                            all[#all + 1] = extra[j]
                        end
                    end
                end
                Graph.absorb(g, all, pairMap(all), depth + 1, nextFrontier)
                if depth == 0 then
                    local found = false
                    for _, n in ipairs(g.nodeList) do
                        if n.owner == f.holder then
                            n.seed, n.depth, found = true, 0, true
                        end
                    end
                    if not found then
                        local n = addNode(g, f.holder, { type = f.kind, owner = f.holder, label = f.label or f.id, depth = 0 })
                        if n then
                            n.seed = true
                        end
                    end
                end
            end
        end
        frontier = nextFrontier
    end
    for _, f in ipairs(frontier) do
        if not g.expanded[f.holder] then
            g.truncated.depth = true
            break
        end
    end
    for _, n in ipairs(g.nodeList) do
        if n.type == "player" or n.type == "storage" then
            n.open = g.expanded[n.owner] ~= true
        end
    end
    return g
end

function Graph.prune(g, minAmount)
    minAmount = tonumber(minAmount) or 0
    if minAmount <= 0 then
        return g
    end
    local keep, edges = {}, {}
    for _, e in ipairs(g.edgeList) do
        if e.amount >= minAmount then
            edges[#edges + 1] = e
            keep[e.from], keep[e.to] = true, true
        end
    end
    local nodes = {}
    for _, n in ipairs(g.nodeList) do
        if keep[n.key] or n.seed then
            nodes[#nodes + 1] = n
        end
    end
    g.edgeList, g.nodeList = edges, nodes
    return g
end

return Graph
