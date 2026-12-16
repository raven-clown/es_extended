local Id = {}
LogId = Id

local STEP <const> = 100000
local last = 0

function Id.seed(maxId)
    maxId = tonumber(maxId)
    if maxId and maxId > last then
        last = math.tointeger(maxId) or last
    end
end

function Id.next(now)
    local base = now * STEP
    if base > last then
        last = base
    else
        last = last + 1
    end
    return last
end

function Id.floor(time)
    return math.floor(time) * STEP
end

function Id.time(id)
    return id // STEP
end

function Id.last()
    return last
end

function Id.reset()
    last = 0
end

return Id
