EconomyView = {}

--@ What the server sends for an open shop. Labels, prices and counts per offer are in the config both sides load,
--@ so a row only carries the place of the offer in its shop and what changes

local ROW <const> = RavenRow.new({ "place", "left", "stock", "reset", "locked" })

---@param offer table
---@param itemLabel fun(name: string): string
---@param accounts table Config.Accounts
function EconomyView.label(offer, itemLabel, accounts)
    if offer.label then
        return offer.label
    end
    local first = offer.trade == "sell" and offer.give[1] or offer.get[1]
    if first.t == "item" then
        return itemLabel(first.name)
    end
    local acc = accounts[first.name]
    return acc and acc.label or first.name
end

---@param rows table[] { place, left, stock, reset, locked }
---@param have table<string, integer> Items the player holds, items not in it count as none
---@param accounts table<string, number>
function EconomyView.pack(now, rotates, rows, have, accounts)
    return { n = now, r = rotates or nil, o = ROW.packAll(rows), h = have, a = accounts }
end

local function sideOf(side)
    local out = {}
    for i = 1, #side do
        local e = side[i]
        out[i] = { t = e.t, name = e.name, count = e.count }
    end
    return out
end

---@param shop table The shop from the client's catalog
---@param packed table What pack made
---@param itemLabel fun(name: string): string
---@param accountInfo table Config.Accounts
---@param reasonText fun(reason: integer | string): string
function EconomyView.read(shop, packed, itemLabel, accountInfo, reasonText)
    local view = {
        shop = { id = shop.id, label = shop.label, description = shop.description, icon = shop.icon, rotates = packed.r },
        now = packed.n,
        offers = {},
        have = {},
        labels = {},
        accounts = packed.a,
    }
    for _, row in ipairs(ROW.unpackAll(packed.o)) do
        local offer = shop.offers[row.place]
        if offer then
            local give, get = sideOf(offer.give), sideOf(offer.get)
            for _, side in ipairs({ give, get }) do
                for _, e in ipairs(side) do
                    if e.t == "item" then
                        view.have[e.name] = packed.h[e.name] or 0
                        view.labels[e.name] = view.labels[e.name] or itemLabel(e.name)
                    end
                end
            end
            view.offers[#view.offers + 1] = {
                id = offer.id,
                kind = offer.kind,
                trade = offer.trade,
                label = EconomyView.label(offer, itemLabel, accountInfo),
                description = offer.description,
                give = give,
                get = get,
                max = offer.max,
                left = row.left,
                stock = row.stock,
                reset = row.reset,
                period = offer.reset,
                locked = row.locked and reasonText(row.locked) or nil,
            }
        end
    end
    return view
end

return EconomyView
