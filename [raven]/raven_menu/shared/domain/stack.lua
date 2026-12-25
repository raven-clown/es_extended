RavenStack = {}

--@ Every open menu in the order they were opened, all kinds together. The last one listens to the player

local Stack = RavenStack
Stack.__index = Stack

function Stack.new()
    return setmetatable({ list = {}, last = 0 }, Stack)
end

function Stack:push(menu)
    self.last = self.last + 1
    menu.id = self.last
    self.list[#self.list + 1] = menu
    return menu
end

function Stack:find(kind, namespace, name)
    for i = 1, #self.list do
        local menu = self.list[i]
        if menu.type == kind and menu.namespace == namespace and menu.name == name then
            return menu
        end
    end
end

function Stack:byId(id)
    for i = 1, #self.list do
        if self.list[i].id == id then
            return self.list[i]
        end
    end
end

function Stack:remove(menu)
    for i = 1, #self.list do
        if self.list[i] == menu then
            table.remove(self.list, i)
            return true
        end
    end
    return false
end

function Stack:top()
    return self.list[#self.list]
end

return Stack
