local Graph = load_module("[core]/raven_logs/server/lib/graph.lua")

local function P(id) return "char1:" .. id end

local DATA = {
    { id = 1, identifier = P"a", char = "A", kind = "item", name = "diamond", delta = 5, resource = "mining" },
    { id = 2, identifier = P"a", char = "A", kind = "item", name = "diamond", delta = -2, resource = "es_extended", move = "m1" },
    { id = 3, identifier = P"b", char = "B", kind = "item", name = "diamond", delta = 2, resource = "es_extended", move = "m1" },
    { id = 4, identifier = P"a", char = "A", kind = "item", name = "diamond", delta = -3, resource = "es_extended", move = "m2" },
    { id = 5, identifier = P"c", char = "C", kind = "item", name = "diamond", delta = 3, resource = "es_extended", move = "m2" },
    { id = 6, identifier = P"c", char = "C", kind = "item", name = "diamond", delta = -3, resource = "raven_trunk", place = "trunk:X" },
    { id = 7, identifier = P"d", char = "D", kind = "item", name = "diamond", delta = 1, resource = "raven_trunk", place = "trunk:X" },
    { id = 8, identifier = P"e", char = "E", kind = "item", name = "diamond", delta = 2, resource = "raven_trunk", place = "trunk:X" },
    { id = 9, identifier = P"b", char = "B", kind = "item", name = "diamond", delta = -2, resource = "shop" },
    { id = 10, identifier = "trunk:X", place = "trunk:X", kind = "item", name = "diamond", delta = 4, resource = "police_job" },
}

local function source(data)
    local calls = { player = 0, storage = 0, moves = 0 }
    local function where(fn)
        local out = {}
        for _, r in ipairs(data) do
            if fn(r) then
                out[#out + 1] = r
            end
        end
        return out
    end
    return {
        player = function(id) calls.player = calls.player + 1 return where(function(r) return r.identifier == id end) end,
        storage = function(place) calls.storage = calls.storage + 1 return where(function(r) return r.place == place end) end,
        moves = function(ids)
            calls.moves = calls.moves + 1
            local set = {}
            for _, m in ipairs(ids) do set[m] = true end
            return where(function(r) return r.move and set[r.move] end)
        end,
    }, calls
end

local function edge(g, from, to)
    for _, e in ipairs(g.edgeList) do
        if e.from == from and e.to == to then
            return e
        end
    end
    return nil
end

local function node(g, key)
    for _, n in ipairs(g.nodeList) do
        if n.key == key then
            return n
        end
    end
    return nil
end

local function seed(id) return { { holder = "p:" .. id, kind = "player", id = id } } end

test("one_lot_split_to_two_players_fans_out", function()
    local q = source(DATA)
    local g = Graph.build(Graph.new({}), seed(P"a"), q, 1)
    eq(edge(g, "in:mining", "p:" .. P"a").amount, 5)
    eq(edge(g, "p:" .. P"a", "p:" .. P"b").amount, 2)
    eq(edge(g, "p:" .. P"a", "p:" .. P"c").amount, 3)
    eq(edge(g, "p:" .. P"b", "out:shop").amount, 2)
    eq(edge(g, "p:" .. P"c", "s:trunk:X").amount, 3)
    eq(node(g, "p:" .. P"a").seed, true)
    eq(node(g, "p:" .. P"b").depth, 1)
    eq(node(g, "s:trunk:X").open, true)
    eq(g.truncated.depth, true)
end)

test("shared_storage_fans_out_to_everyone_who_took_from_it", function()
    local q = source(DATA)
    local g = Graph.build(Graph.new({}), seed(P"a"), q, 2)
    eq(edge(g, "s:trunk:X", "p:" .. P"d").amount, 1)
    eq(edge(g, "s:trunk:X", "p:" .. P"e").amount, 2)
    eq(edge(g, "in:police_job", "s:trunk:X").amount, 4)
    eq(node(g, "s:trunk:X").type, "storage")
    eq(node(g, "s:trunk:X").amountIn, 7)
    eq(node(g, "s:trunk:X").amountOut, 3)
end)

test("partner_outside_the_fetched_rows_is_looked_up_by_move", function()
    local q, calls = source(DATA)
    local g = Graph.build(Graph.new({}), seed(P"b"), q, 0)
    eq(edge(g, "p:" .. P"a", "p:" .. P"b").amount, 2)
    eq(calls.moves, 1)
    eq(node(g, "p:" .. P"a").open, true)
end)

test("rows_seen_from_both_sides_count_once", function()
    local q = source(DATA)
    local seeds = { { holder = "p:" .. P"a", kind = "player", id = P"a" }, { holder = "p:" .. P"b", kind = "player", id = P"b" } }
    local g = Graph.build(Graph.new({}), seeds, q, 0)
    local e = edge(g, "p:" .. P"a", "p:" .. P"b")
    eq(e.amount, 2)
    eq(e.count, 1)
    eq(node(g, "p:" .. P"b").seed, true)
end)

test("repeat_transfers_merge_into_one_edge", function()
    local data = {
        { id = 1, identifier = P"a", kind = "item", name = "x", delta = -1, resource = "r", move = "1" },
        { id = 2, identifier = P"b", kind = "item", name = "x", delta = 1, resource = "r", move = "1" },
        { id = 3, identifier = P"a", kind = "item", name = "x", delta = -4, resource = "r", move = "2" },
        { id = 4, identifier = P"b", kind = "item", name = "x", delta = 4, resource = "r", move = "2" },
    }
    local g = Graph.build(Graph.new({}), seed(P"a"), source(data), 1)
    local e = edge(g, "p:" .. P"a", "p:" .. P"b")
    eq(e.amount, 5)
    eq(e.count, 2)
    eq(e.first, 1)
    eq(e.last, 3)
    eq(#g.edgeList, 1)
end)

test("money_mode_splits_wallets_and_links_conversions", function()
    local data = {
        { id = 1, identifier = P"a", char = "A", kind = "account", name = "money", delta = -500, resource = "bank", move = "c1" },
        { id = 2, identifier = P"a", char = "A", kind = "account", name = "bank", delta = 500, resource = "bank", move = "c1" },
        { id = 3, identifier = P"a", char = "A", kind = "account", name = "bank", delta = 900, resource = "paycheck" },
        { id = 4, identifier = P"a", char = "A", kind = "account", name = "black_money", delta = -50, resource = "raven_vault", place = "vault:gang" },
    }
    local g = Graph.build(Graph.new({ money = true }), seed(P"a"), source(data), 0)
    local conv = edge(g, "p:" .. P"a" .. "#money", "p:" .. P"a" .. "#bank")
    eq(conv.amount, 500)
    eq(edge(g, "in:paycheck#bank", "p:" .. P"a" .. "#bank").amount, 900)
    eq(edge(g, "p:" .. P"a" .. "#black_money", "s:vault:gang#black_money").amount, 50)
    eq(node(g, "p:" .. P"a" .. "#money").owner, "p:" .. P"a")
    eq(node(g, "p:" .. P"a" .. "#bank").wallet, "bank")
    eq(node(g, "p:" .. P"a" .. "#bank").seed, true)
end)

test("node_cap_stops_growth_and_says_so", function()
    local data = {}
    for i = 1, 40 do
        data[#data + 1] = { id = i * 2, identifier = P"hub", kind = "item", name = "x", delta = -1, resource = "r", move = "m" .. i }
        data[#data + 1] = { id = i * 2 + 1, identifier = P("n" .. i), kind = "item", name = "x", delta = 1, resource = "r", move = "m" .. i }
    end
    local g = Graph.build(Graph.new({ maxNodes = 10 }), seed(P"hub"), source(data), 1)
    eq(#g.nodeList, 10)
    eq(g.truncated.nodes, true)
end)

test("row_cap_stops_expansion", function()
    local q = source(DATA)
    local g = Graph.build(Graph.new({ maxRows = 1 }), seed(P"a"), q, 3)
    eq(g.truncated.rows, true)
end)

test("full_page_for_one_holder_says_older_rows_were_cut", function()
    local q = source(DATA)
    local g = Graph.build(Graph.new({ perNode = 1 }), seed(P"a"), q, 1)
    eq(g.truncated.perNode, true)
    local wide = Graph.build(Graph.new({ perNode = 5000 }), seed(P"a"), q, 1)
    eq(wide.truncated.perNode, nil)
end)

test("min_amount_hides_small_flows_but_keeps_seeds", function()
    local q = source(DATA)
    local g = Graph.prune(Graph.build(Graph.new({}), seed(P"a"), q, 1), 3)
    eq(edge(g, "p:" .. P"a", "p:" .. P"b"), nil)
    eq(edge(g, "p:" .. P"a", "p:" .. P"c").amount, 3)
    eq(node(g, "p:" .. P"b"), nil)
    eq(node(g, "p:" .. P"a").seed, true)
end)

test("seed_without_history_still_shows", function()
    local g = Graph.build(Graph.new({}), seed(P"nobody"), source(DATA), 2)
    eq(#g.nodeList, 1)
    eq(g.nodeList[1].seed, true)
    eq(g.nodeList[1].label, P"nobody")
end)

test("storage_seed_reads_by_place", function()
    local q, calls = source(DATA)
    local g = Graph.build(Graph.new({}), { { holder = "s:trunk:X", kind = "storage", id = "trunk:X" } }, q, 0)
    eq(calls.storage, 1)
    eq(edge(g, "p:" .. P"c", "s:trunk:X").amount, 3)
    eq(node(g, "s:trunk:X").seed, true)
end)
