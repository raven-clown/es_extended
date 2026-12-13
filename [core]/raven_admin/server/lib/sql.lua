local Sql = {}
AdminSql = Sql

local COLUMNS <const> = { license = true, license2 = true, steam = true, discord = true, fivem = true, xbl = true, live = true }

Sql.LIMIT = 50

function Sql.classify(text)
    if type(text) ~= "string" then
        return nil
    end
    local s = text:match("^%s*(.-)%s*$")
    local ban = s:match("^#(%d+)$")
    if ban and #ban <= 10 then
        return { ban = tonumber(ban) }
    end
    if #s < 2 and not s:match("^%d$") then
        return nil
    end
    local kind, rest = s:match("^(%a[%w]*):(.+)$")
    if kind and COLUMNS[kind:lower()] then
        kind = kind:lower()
        return { column = kind, value = kind .. ":" .. rest:lower() }
    end
    if #s == 40 and s:match("^%x+$") then
        return { column = "license", value = "license:" .. s:lower() }
    end
    if #s == 15 and s:match("^11000%x+$") then
        return { column = "steam", value = "steam:" .. s:lower() }
    end
    if s:match("^%d+$") then
        if #s >= 17 and #s <= 20 then
            return { column = "discord", value = "discord:" .. s }
        end
        if #s <= 5 then
            return { online = tonumber(s) }
        end
    end
    if #s < 2 then
        return nil
    end
    s = s:sub(1, 64)
    local out = { name = s }
    if #s <= 8 then
        out.plate = s:upper()
    end
    return out
end

local function like(s)
    return (s:gsub("[\\%%_]", "\\%0")) .. "%"
end

function Sql.byName(text)
    local p = like(text)
    return "(SELECT `license` FROM `raven_admin_players` WHERE `name` LIKE ? ORDER BY `name` LIMIT 50) UNION (SELECT `license` FROM `raven_admin_chars` WHERE `char_name` LIKE ? ORDER BY `char_name` LIMIT 50) LIMIT 50", { p, p }
end

function Sql.byColumn(column, value)
    if not COLUMNS[column] then
        return nil
    end
    return ("SELECT `license` FROM `raven_admin_players` WHERE `%s` = ? LIMIT 50"):format(column), { value }
end

function Sql.banLookup(values, now)
    if #values == 0 then
        return nil
    end
    local marks, params = {}, {}
    for i, v in ipairs(values) do
        marks[i] = "?"
        params[i] = v[2]
    end
    params[#params + 1] = now
    return "SELECT i.`ban_id`, i.`kind`, i.`value` FROM `raven_admin_ban_ids` i JOIN `raven_admin_bans` b ON b.`id` = i.`ban_id` WHERE i.`value` IN ("
        .. table.concat(marks, ", ") .. ") AND b.`revoked_at` IS NULL AND (b.`expires_at` IS NULL OR b.`expires_at` > ?)", params
end

function Sql.banIds(banId, values)
    local rows, params = {}, {}
    for i, v in ipairs(values) do
        rows[i] = "(?, ?, ?)"
        params[#params + 1] = banId
        params[#params + 1] = v[1]
        params[#params + 1] = v[2]
    end
    return "INSERT IGNORE INTO `raven_admin_ban_ids` (`ban_id`, `kind`, `value`) VALUES " .. table.concat(rows, ", "), params
end

return Sql
