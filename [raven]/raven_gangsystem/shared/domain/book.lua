GangBook = {}
GangBook.__index = GangBook

--@ Every gang and every member, found by number, tag, name or character. Only the server has one
--@ gang = { id, type, name, tag, tier, most, color, shape, logo, notice, marks, protect, ranks, created, edited, members, main, spare, leader }
--@ member = { id, identifier, gang, name, rank, reserve, joined, by, seen, source }

local Book = GangBook

function Book.new(same)
    return setmetatable({ gangs = {}, members = {}, people = {}, tags = {}, names = {}, kinds = {}, same = same }, Book)
end

function Book:addGang(gang)
    gang.members, gang.main, gang.spare = {}, 0, 0
    self.gangs[gang.id] = gang
    self.tags[gang.tag], self.names[self.same(gang.name)] = gang, gang
    self.kinds[gang.type] = (self.kinds[gang.type] or 0) + 1
    return gang
end

--@ Name and tag stay taken while a disbanded gang can still come back
function Book:dropGang(gang, keep)
    self.gangs[gang.id] = nil
    self.kinds[gang.type] = self.kinds[gang.type] - 1
    if not keep then
        self:free(gang)
    end
end

function Book:hold(gang)
    self.tags[gang.tag], self.names[self.same(gang.name)] = gang, gang
end

function Book:free(gang)
    if self.tags[gang.tag] == gang then
        self.tags[gang.tag] = nil
    end
    if self.names[self.same(gang.name)] == gang then
        self.names[self.same(gang.name)] = nil
    end
end

function Book:rename(gang, name, tag)
    self:free(gang)
    gang.name, gang.tag = name, tag
    self:hold(gang)
end

---@param but table|nil The gang that asks, its own name is free for it
---@return string|nil why "name_taken" or "tag_taken"
function Book:taken(name, tag, but)
    local other = self.names[self.same(name)]
    if other and other ~= but then
        return "name_taken"
    end
    other = self.tags[tag]
    if other and other ~= but then
        return "tag_taken"
    end
end

function Book:addMember(member)
    local gang = self.gangs[member.gang]
    self.members[member.id] = member
    gang.members[member.id] = member
    self:count(gang, member, 1)
    if member.rank == 1 then
        gang.leader = member
    end
    local list = self.people[member.identifier] or {}
    list[#list + 1] = member
    self.people[member.identifier] = list
    return member
end

function Book:count(gang, member, by)
    if member.reserve then
        gang.spare = gang.spare + by
    else
        gang.main = gang.main + by
    end
end

function Book:dropMember(member)
    local gang = self.gangs[member.gang]
    self.members[member.id] = nil
    gang.members[member.id] = nil
    self:count(gang, member, -1)
    if gang.leader == member then
        gang.leader = nil
    end
    local list = self.people[member.identifier]
    for i = 1, #list do
        if list[i] == member then
            table.remove(list, i)
            break
        end
    end
    if #list == 0 then
        self.people[member.identifier] = nil
    end
end

function Book:setReserve(member, on)
    local gang = self.gangs[member.gang]
    self:count(gang, member, -1)
    member.reserve = on
    self:count(gang, member, 1)
end

function Book:setRank(member, rank)
    local gang = self.gangs[member.gang]
    if gang.leader == member then
        gang.leader = nil
    end
    member.rank = rank
    if rank == 1 then
        gang.leader = member
    end
end

--@ The gangs of a character, the oldest first. More than one only with Config.OnePerType
function Book:of(identifier)
    return self.people[identifier] or {}
end

function Book:memberIn(identifier, gangId)
    for _, member in ipairs(self:of(identifier)) do
        if member.gang == gangId then
            return member
        end
    end
end

--@ Members from the leader to the reserves, who was here first comes first
function Book:sorted(gang)
    local out = {}
    for _, member in pairs(gang.members) do
        out[#out + 1] = member
    end
    table.sort(out, function(a, b)
        if a.reserve ~= b.reserve then
            return not a.reserve
        end
        if a.rank ~= b.rank then
            return a.rank < b.rank
        end
        if a.joined ~= b.joined then
            return a.joined < b.joined
        end
        return a.id < b.id
    end)
    return out
end

return Book
