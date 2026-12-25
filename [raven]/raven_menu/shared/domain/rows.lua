RavenRows = {}

--@ The rows of one menu: which one is chosen, what its values are, and what the page has to change

local Rows = RavenRows
Rows.__index = Rows

local function text(value)
    if value == nil then
        return ""
    end
    if math.type(value) == "float" then
        return value % 1 == 0 and ("%.0f"):format(value) or ("%.10g"):format(value)
    end
    return tostring(value)
end
Rows.text = text

--@ How far a slider goes. max is nil when nobody said so
local function limits(element)
    local least, most = tonumber(element.min) or 0, tonumber(element.max)
    local options = type(element.options) == "table" and element.options or nil
    if options then
        most = math.min(most or #options - 1, #options - 1)
    end
    return least, most, options
end

local function valueOf(element, least)
    return tonumber(element.value) or least
end

--@ One row for the page
local function wire(element)
    local row = { label = text(element.label), right = element.right ~= nil and text(element.right) or nil, strong = element.rightStyle == "strong" or nil }
    if element.type == "slider" then
        local least, most, options = limits(element)
        local value = valueOf(element, least)
        --@ The first text of a Lua list belongs to the value 0
        local option = options and options[math.floor(value) + 1]
        row.value = text(option ~= nil and option or value)
        row.less, row.more = value > least, most ~= nil and value < most
        if not options and most then
            row.fill = most > least and math.max(0, math.min(1, (value - least) / (most - least))) or 0
            row.digits = math.max(#text(least), #text(most), #row.value)
        end
    end
    return row
end

local function same(a, b)
    for key, value in pairs(a) do
        if b[key] ~= value then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

function Rows:take(data)
    self.elements = type(data.elements) == "table" and data.elements or {}
    self.marked = {}
    local chosen = nil
    for i = 1, #self.elements do
        local element = self.elements[i]
        if type(element) ~= "table" then
            element = { label = element }
            self.elements[i] = element
        end
        element.type = element.type or "default"
        if element.selected then
            self.marked[i] = true
            chosen = i
        end
    end
    return chosen
end

---@param data table { elements }
---@return table rows, table writes
function Rows.new(data, wrap)
    local self = setmetatable({ wrap = wrap ~= false }, Rows)
    self.at = self:take(data) or #self.elements > 0 and 1 or 0
    self.sent = {}
    for i = 1, #self.elements do
        self.sent[i] = wire(self.elements[i])
    end
    return self, self:mark()
end

--@ Only the chosen row is selected. Answers what changed for the framework: { { index, key, value }, ... }
function Rows:mark()
    local writes = {}
    for i in pairs(self.marked) do
        if i ~= self.at then
            self.marked[i] = nil
            if self.elements[i] then
                self.elements[i].selected = false
                writes[#writes + 1] = { i, "selected", false }
            end
        end
    end
    if self.at > 0 and not self.marked[self.at] then
        self.marked[self.at] = true
        self.elements[self.at].selected = true
        writes[#writes + 1] = { self.at, "selected", true }
    end
    return writes
end

function Rows:current()
    return self.elements[self.at]
end

---@param by integer 1 or -1
---@param held? boolean A key that is held stops at the end
---@return table|nil writes nil when nothing moved
function Rows:step(by, held)
    local count = #self.elements
    local to = self.at + by
    if to < 1 or to > count then
        if held or not self.wrap or count < 2 then
            return nil
        end
        to = to < 1 and count or 1
    end
    self.at = to
    return self:mark()
end

---@param by integer 1 or -1
---@return table|nil writes nil when the row has nothing to change or is at its end
function Rows:turn(by)
    local element = self:current()
    if not element or element.type ~= "slider" then
        return nil
    end
    local least, most = limits(element)
    local value = valueOf(element, least)
    if by < 0 and value <= least or by > 0 and (not most or value >= most) then
        return nil
    end
    local size = element.decimal and math.abs(tonumber(element.decimal) or 1) or 1
    if size == 0 then
        size = 1
    end
    local to = value + by * size
    if math.type(to) == "float" then
        to = tonumber(("%.6f"):format(to))
        if to % 1 == 0 and math.abs(to) < 2 ^ 53 then
            to = math.tointeger(to)
        end
    end
    to = math.max(least, most and math.min(most, to) or to)
    element.value = to
    self.sent[self.at] = wire(element)
    return { { self.at, "value", to } }
end

--@ The chosen row for the page, after turn
function Rows:row()
    return self.sent[self.at]
end

--@ The script changed its rows. The chosen one stays where it is, unless the script marked another one
---@return table|nil change { count, at, rows = { { index, row }, ... } }, nil when nothing is different
---@return table writes
function Rows:refresh(data)
    local before, beforeAt = self.sent, self.at
    local chosen = self:take(data)
    local count = #self.elements
    self.at = chosen or math.max(math.min(beforeAt, count), count > 0 and 1 or 0)
    self.sent = {}
    local rows = {}
    for i = 1, count do
        local row = wire(self.elements[i])
        self.sent[i] = row
        if not before[i] or not same(before[i], row) then
            rows[#rows + 1] = { i, row }
        end
    end
    local writes = self:mark()
    if #rows == 0 and count == #before and self.at == beforeAt then
        return nil, writes
    end
    return { count = count, at = self.at, rows = rows }, writes
end

return Rows
