local Points = {}
AllJobPoints = Points

local MOD <const> = 2147483648

local function seedOf(text)
    local h = 5381
    for i = 1, #text do
        h = (h * 33 + text:byte(i)) % MOD
    end
    return h
end

local function generator(seed)
    local state = seed % MOD
    return function()
        state = (state * 1103515245 + 12345) % MOD
        return state / MOD
    end
end

function Points.spots(job, defaults)
    return job.spots or defaults or { { level = 1, count = 8 } }
end

function Points.build(job, defaults, margin)
    local spots = Points.spots(job, defaults)
    local rnd = generator(seedOf(tostring(job.id)))
    local cx, cy = job.coords.x, job.coords.y
    local reach = math.max(1.0, (job.radius or 25.0) - 3.0)
    margin = margin or 4.0
    local out = {}
    for tier = 1, #spots do
        local spot = spots[tier]
        for _ = 1, math.max(0, math.floor(spot.count or 0)) do
            local x, y, placed
            for attempt = 1, 60 do
                local angle = rnd() * 2 * math.pi
                local dist = math.sqrt(rnd()) * reach
                x, y = cx + math.cos(angle) * dist, cy + math.sin(angle) * dist
                placed = true
                local need = attempt > 40 and margin * 0.5 or margin
                for i = 1, #out do
                    local dx, dy = out[i].x - x, out[i].y - y
                    if dx * dx + dy * dy < need * need then
                        placed = false
                        break
                    end
                end
                if placed then
                    break
                end
            end
            out[#out + 1] = {
                x = math.floor(x * 100 + 0.5) / 100,
                y = math.floor(y * 100 + 0.5) / 100,
                tier = tier,
                level = spot.level or 1,
                yield = spot.yield or 0,
            }
        end
    end
    return out
end

return Points
