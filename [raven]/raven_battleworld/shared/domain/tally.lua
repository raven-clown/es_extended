BattleTally = {}

--@ Who hit, killed, helped and got up whom. Everything is kept per round, so a round can be taken out again. who is any key that stays
--@ the same for one person during the match. Times are in ms

local Tally = BattleTally

local COUNTS <const> = { "kills", "deaths", "assists", "revives", "damage", "first", "clutch", "closer" }

local function blank()
    return { kills = 0, deaths = 0, assists = 0, revives = 0, revived = 0, damage = 0, first = 0, clutch = 0, closer = 0, rounds = 0, best = 0, heads = 0, weapons = {} }
end

local function weaponOf(entry, code)
    local one = entry.weapons[code]
    if not one then
        one = { kills = 0, deaths = 0, damage = 0, rounds = 0, heads = 0 }
        entry.weapons[code] = one
    end
    return one
end

---@param settings table from BattleSettings.read
---@param sideOf fun(who: any): integer|nil
function Tally.new(settings, sideOf)
    local self = { rounds = {}, kills = {} }
    local round = 0
    --@ { [victim] = { { who, weapon, amount, at, head, far }, ... } } of this life
    local hits, died = {}, {}
    local totals = {}

    local function current(who)
        local people = self.rounds[round]
        if not people then
            people = {}
            self.rounds[round] = people
        end
        local entry = people[who]
        if not entry then
            entry = blank()
            people[who] = entry
        end
        return entry
    end

    local function add(who, name, amount)
        local entry = current(who)
        entry[name] = entry[name] + amount
        totals[who] = nil
        return entry
    end

    function self.start(number, everybody)
        round, hits, died = number, {}, {}
        self.rounds[round] = {}
        for _, who in ipairs(everybody) do
            add(who, "rounds", 1)
        end
    end

    --@ Somebody carried this weapon in this round
    function self.carried(who, code)
        if round > 0 then
            weaponOf(current(who), code).rounds = 1
            totals[who] = nil
        end
    end

    --@ Health and armour the server saw going away
    ---@param extra table|nil { head, far }
    ---@return boolean counted
    function self.damage(who, victim, code, amount, now, extra)
        local a, b = sideOf(who), sideOf(victim)
        if not a or not b or a == b or amount <= 0 or died[victim] or died[who] and now - died[who] > settings.kills.trade then
            return false
        end
        local list = hits[victim] or {}
        hits[victim] = list
        list[#list + 1] = { who = who, weapon = code, amount = amount, at = now, head = extra and extra.head or false, far = extra and extra.far or 0 }
        local one = weaponOf(add(who, "damage", amount), code)
        one.damage = one.damage + amount
        return true
    end

    ---@return table|nil kill { round, killer, victim, weapon, assists, head, far, first }, nil when they are dead already
    function self.death(victim, now)
        if died[victim] or not sideOf(victim) then
            return nil
        end
        died[victim] = now
        local list = hits[victim] or {}
        hits[victim] = nil
        local kill = { round = round, victim = victim, assists = {}, head = false, far = 0, first = false }
        for i = #list, 1, -1 do
            local hit = list[i]
            if now - hit.at > settings.kills.last then
                break
            end
            if not died[hit.who] or now - died[hit.who] <= settings.kills.trade then
                kill.killer, kill.weapon, kill.head, kill.far = hit.who, hit.weapon, hit.head, hit.far
                break
            end
        end
        local sums, order = {}, {}
        for _, hit in ipairs(list) do
            if now - hit.at <= settings.kills.within and hit.who ~= kill.killer then
                if not sums[hit.who] then
                    sums[hit.who], order[#order + 1] = 0, hit.who
                end
                sums[hit.who] = sums[hit.who] + hit.amount
            end
        end
        for _, who in ipairs(order) do
            if sums[who] >= settings.kills.damage then
                kill.assists[#kill.assists + 1] = who
                add(who, "assists", 1)
            end
        end
        add(victim, "deaths", 1)
        if kill.killer then
            kill.first = true
            for _, other in ipairs(self.kills) do
                kill.first = kill.first and not (other.round == round and other.killer)
            end
            local entry = add(kill.killer, "kills", 1)
            entry.best = entry.kills
            local one = weaponOf(entry, kill.weapon)
            one.kills = one.kills + 1
            if kill.head then
                one.heads, entry.heads = one.heads + 1, entry.heads + 1
            end
            if kill.first then
                add(kill.killer, "first", 1)
            end
            local lost = weaponOf(current(victim), kill.weapon)
            lost.deaths = lost.deaths + 1
        end
        self.kills[#self.kills + 1] = kill
        return kill
    end

    --@ Somebody got up again
    ---@param by any|nil
    function self.revive(victim, by)
        died[victim], hits[victim] = nil, nil
        if by ~= nil and sideOf(by) == sideOf(victim) and by ~= victim then
            add(by, "revives", 1)
            add(victim, "revived", 1)
        end
    end

    ---@param side integer who won the round, 0 is nobody
    ---@param standing any[] of the side that won
    ---@param size integer how many it had
    ---@param out boolean the other side was killed
    function self.finish(side, standing, size, out)
        if side == 0 then
            return
        end
        if out and #standing == 1 and size > 1 then
            add(standing[1], "clutch", 1)
        end
        local last = self.kills[#self.kills]
        if out and last and last.round == round and last.killer and sideOf(last.killer) == side then
            add(last.killer, "closer", 1)
            last.closer = true
        end
    end

    --@ Everything of one round never happened
    function self.takeBack(number)
        self.rounds[number], totals = nil, {}
        for i = #self.kills, 1, -1 do
            if self.kills[i].round == number then
                table.remove(self.kills, i)
            end
        end
    end

    ---@return table counts of the whole match
    function self.total(who)
        local out = totals[who]
        if out then
            return out
        end
        out = blank()
        for _, people in pairs(self.rounds) do
            local entry = people[who]
            if entry then
                for _, name in ipairs(COUNTS) do
                    out[name] = out[name] + entry[name]
                end
                out.rounds, out.revived, out.heads = out.rounds + entry.rounds, out.revived + entry.revived, out.heads + entry.heads
                out.best = math.max(out.best, entry.best)
                for code, one in pairs(entry.weapons) do
                    local sum = weaponOf(out, code)
                    for name, value in pairs(one) do
                        sum[name] = sum[name] + value
                    end
                end
            end
        end
        totals[who] = out
        return out
    end

    function self.worth(who)
        local total, weight = self.total(who), settings.mvp
        return total.kills * weight.kill + total.assists * weight.assist + total.revives * weight.revive + total.closer * weight.closer + total.deaths * weight.death
    end

    --@ Better first: worth, then damage, then kills
    local function better(a, b)
        local x, y = self.worth(a), self.worth(b)
        if x ~= y then
            return x > y
        end
        x, y = self.total(a), self.total(b)
        if x.damage ~= y.damage then
            return x.damage > y.damage
        elseif x.kills ~= y.kills then
            return x.kills > y.kills
        end
        return tostring(a) < tostring(b)
    end

    ---@param people any[]
    function self.order(people)
        local out = {}
        for i, who in ipairs(people) do
            out[i] = who
        end
        table.sort(out, better)
        return out
    end

    ---@param winner integer
    ---@return any|nil who nobody when nothing happened
    function self.best(people, winner)
        for _, who in ipairs(self.order(people)) do
            local total = self.total(who)
            if (settings.mvp.losers or winner == 0 or sideOf(who) == winner) and total.kills + total.assists + total.revives + total.damage > 0 then
                return who
            end
        end
        return nil
    end

    ---@return table[] { award = place in settings.awards, who, value } one for each person at most
    function self.awards(people)
        local out, has = {}, {}
        for i, award in ipairs(settings.awards) do
            local winner, most = nil, 0
            for _, who in ipairs(self.order(people)) do
                local value = self.total(who)[award.stat]
                if not has[who] and value >= award.least and value > most then
                    winner, most = who, value
                end
            end
            if winner ~= nil then
                has[winner] = true
                out[#out + 1] = { award = i, who = winner, value = math.floor(most + 0.5) }
            end
        end
        return out
    end

    return self
end

return Tally
