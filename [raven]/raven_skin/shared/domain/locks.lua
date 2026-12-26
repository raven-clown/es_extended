SkinLocks = {}

--@ Pieces that not everybody may wear, out of config.locks.lua and out of the staff menu

local Locks, Parts, Who = SkinLocks, SkinParts, SkinWho

--@ A lock of the whole piece has this colour
Locks.WHOLE = -1
local RANGE_MOST <const> = 1000

local SEXES <const> = { male = 0, female = 1 }

---@return integer[]|nil
local function numbers(raw, say, what)
    local out = {}
    for _, value in ipairs(type(raw) == "table" and raw or { raw }) do
        local first, last = value, value
        if type(value) == "table" then
            first, last = value[1], value[2]
        end
        if math.type(first) ~= "integer" or math.type(last) ~= "integer" or first < 0 or last < first or last - first > RANGE_MOST then
            say("%s has to be a list of numbers, or of { from, to } with %d of them at most", what, RANGE_MOST)
            return nil
        end
        for n = first, last do
            out[#out + 1] = n
        end
    end
    return #out > 0 and out or nil
end

---@param raw table|nil Config.Locks.list
---@param say fun(text: string, ...: any)
---@return table[] locks { { at, part, sex, pieces, colours, who }, ... }, at is its place in the config
function Locks.config(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("list has to be a table")
        return out
    end
    for i, entry in ipairs(raw or {}) do
        local function tell(text, ...)
            say("lock %d: " .. text, i, ...)
        end
        local part = type(entry) == "table" and Parts.byName[entry.part]
        if not part or not part.piece then
            tell("part %s can not be locked", type(entry) == "table" and tostring(entry.part) or "?")
        elseif entry.sex ~= nil and not SEXES[entry.sex] then
            tell("sex has to be \"male\" or \"female\", it is left out")
        else
            local pieces = numbers(entry.pieces, tell, "pieces")
            local colours = entry.colours ~= nil and numbers(entry.colours, tell, "colours") or nil
            if pieces and (entry.colours == nil or colours) then
                if entry.who == nil then
                    tell("needs who, nobody can wear it until it has one")
                end
                out[#out + 1] = { at = i, part = part.name, sex = SEXES[entry.sex], pieces = pieces, colours = colours, who = Who.config(entry.who or { nobody = true }, tell) }
            end
        end
    end
    return out
end

---@class SkinLockBook
local Book = {}
Book.__index = Book

function Locks.new()
    return setmetatable({ tree = {}, rows = {}, fixed = {} }, Book)
end

local function put(tree, part, piece, lock)
    tree[part] = tree[part] or {}
    tree[part][piece] = tree[part][piece] or {}
    table.insert(tree[part][piece], lock)
end

--@ Locks of the config never change while it runs
function Book:fix(list)
    for _, lock in ipairs(list) do
        self.fixed[#self.fixed + 1] = lock
        local colours = nil
        if lock.colours then
            colours = {}
            for _, colour in ipairs(lock.colours) do
                colours[colour] = true
            end
        end
        for _, piece in ipairs(lock.pieces) do
            put(self.tree, lock.part, piece, { at = lock.at, sex = lock.sex, set = colours, who = lock.who })
        end
    end
end

---@param row table { id, sex, part, piece, colour, who }
function Book:set(row)
    self:drop(row.id)
    self.rows[row.id] = row
    put(self.tree, row.part, row.piece, { id = row.id, sex = row.sex, set = row.colour ~= Locks.WHOLE and { [row.colour] = true } or nil, who = row.who })
end

---@return table|nil row that was there
function Book:drop(id)
    local row = self.rows[id]
    if not row then
        return nil
    end
    self.rows[id] = nil
    local list = self.tree[row.part][row.piece]
    for i = #list, 1, -1 do
        if list[i].id == id then
            table.remove(list, i)
        end
    end
    return row
end

---@return table|nil row
function Book:find(sex, part, piece, colour)
    for _, lock in ipairs(self.tree[part] and self.tree[part][piece] or {}) do
        local row = lock.id and self.rows[lock.id]
        if row and row.sex == sex and row.colour == colour then
            return row
        end
    end
end

--@ The first lock somebody does not pass
---@return table|nil lock { id or at, who }
function Book:shuts(person, sex, part, piece, colour)
    for _, lock in ipairs(self.tree[part] and self.tree[part][piece] or {}) do
        if (lock.sex == nil or lock.sex == sex) and (not lock.set or lock.set[colour]) and not Who.passes(lock.who, person) then
            return lock
        end
    end
end

--@ Looks at every piece of a skin, or only at the parts that are named
---@param skin table<string, integer>
---@param parts table[]|nil
---@return table|nil found { part, piece, colour, lock }
function Book:refuses(person, sex, skin, parts)
    for _, part in ipairs(parts or Parts.list) do
        if part.piece and skin[part.piece] ~= nil then
            local piece = Parts.value(skin, part.piece)
            local colour = part.colour and Parts.value(skin, part.colour) or 0
            local lock = self:shuts(person, sex, part.name, piece, colour)
            if lock then
                return { part = part, piece = piece, colour = colour, lock = lock }
            end
        end
    end
end

--@ What somebody can not wear, for their panel
---@param names table<string, boolean>|nil Only these parts
---@return integer[] fixed places in the config, table[] rows of the staff menu
function Book:shut(person, sex, names)
    local fixed, rows = {}, {}
    for _, lock in ipairs(self.fixed) do
        if (lock.sex == nil or lock.sex == sex) and (not names or names[lock.part]) and not Who.passes(lock.who, person) then
            fixed[#fixed + 1] = lock.at
        end
    end
    for _, row in pairs(self.rows) do
        if row.sex == sex and (not names or names[row.part]) and not Who.passes(row.who, person) then
            rows[#rows + 1] = row
        end
    end
    table.sort(rows, function(a, b)
        return a.id < b.id
    end)
    return fixed, rows
end

---@return table[] rows sorted by their number
function Book:all()
    local out = {}
    for _, row in pairs(self.rows) do
        out[#out + 1] = row
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

return Locks
