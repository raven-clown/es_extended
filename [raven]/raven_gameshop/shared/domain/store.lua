GameshopStore = {}

--@ The front of the shop: which boxes stand in it, in which part of it, and what of the packages and promotions is there right now.
--@ The server and the client read the same files, so only numbers go over the network

local Things = RavenThings
local Store = GameshopStore
local listOf = Things.listOf

---@param config table { Store, Customs }
---@param book table The sets are read already
function Store.read(config, reporter, book)
    local raw = type(config.Store) == "table" and config.Store or {}
    local say = reporter("store")
    local out = {
        enable = raw.enable == true, anywhere = raw.anywhere ~= false, label = raw.label or "Shop", jobs = raw.jobs, require = raw.require,
        purse = {}, sections = {}, section = {}, featured = {},
    }
    for _, name in ipairs(listOf(raw.purse)) do
        if type((config.Customs or {})[name]) == "table" then
            out.purse[#out.purse + 1] = name
        else
            say("purse: there is no %s in Config.Customs of config.general.lua", tostring(name))
        end
    end
    for i, entry in ipairs(listOf(raw.sections)) do
        if type(entry) ~= "table" or type(entry.name) ~= "string" or out.section[entry.name] then
            say("section %d needs a name of its own", i)
        else
            local section = { name = entry.name, label = entry.label or entry.name, icon = entry.icon, sets = {} }
            for _, name in ipairs(listOf(entry.sets)) do
                local set = book.set(name)
                if not set then
                    say("section %s: there is no set %s", entry.name, tostring(name))
                elseif set.atMachine then
                    say("section %s: %s has atMachine, it opens only at its machine", entry.name, name)
                else
                    section.sets[#section.sets + 1] = set
                end
            end
            out.sections[#out.sections + 1], out.section[entry.name] = section, section
        end
    end
    for _, name in ipairs(listOf(raw.featured)) do
        if book.set(name) then
            out.featured[#out.featured + 1] = book.set(name)
        else
            say("featured: there is no set %s", tostring(name))
        end
    end
    for _, set in ipairs(book.sets) do
        if set.store and not out.section[set.store] then
            say("set %s: there is no section %s", set.name, tostring(set.store))
        end
    end
    return out
end

--@ The sets of a section, also the ones that name it with store = "section" and those of other scripts
function Store.sets(book, section)
    local out, seen = {}, {}
    local function add(set)
        if not set.gone and not set.atMachine and not seen[set] then
            seen[set] = true
            out[#out + 1] = set
        end
    end
    for _, set in ipairs(section.sets) do
        add(set)
    end
    for _, set in ipairs(book.sets) do
        if set.store == section.name then
            add(set)
        end
    end
    return out
end

function Store.sells(book, set)
    if set.gone or set.atMachine then
        return false
    end
    for _, section in ipairs(book.store.sections) do
        for _, other in ipairs(Store.sets(book, section)) do
            if other == set then
                return true
            end
        end
    end
    for _, other in ipairs(book.store.featured) do
        if other == set then
            return true
        end
    end
    return false
end

--@ The names in Config.Customs a player sees in the shop: what they pay with, and every box they can own
function Store.purse(book)
    local out, seen = {}, {}
    local function add(name)
        if name and not seen[name] then
            seen[name] = true
            out[#out + 1] = name
        end
    end
    for _, name in ipairs(book.store.purse) do
        add(name)
    end
    add(book.topup.enable and book.topup.custom or nil)
    for _, set in ipairs(book.sets) do
        if set.token and not set.gone then
            add(set.token)
        end
    end
    return out
end

return Store
