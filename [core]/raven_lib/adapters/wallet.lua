RavenWallet = {}

--@ Takes and gives money of players so that a crash can not lose or double it. Needs shared/domain/marks.lua.
--@ options.player(identifier) answers the player or nil: { source, identifier, money(account), take(account, amount, reason),
--@   give(account, amount, reason), marks(), mark(marks) }. These change the player in memory
--@ options.save(playerId) saves money and marks together and waits for it
--@ options.saved(identifier) answers the marks in the saved row, nil without a row

local M <const> = RavenMarks
local SAVES <const> = 3

---@param options table
---@return table
function RavenWallet.new(options)
    local self = {}

    local function change(player, account, amount, reason)
        local before = player.money(account)
        local run = amount < 0 and player.take or player.give
        local ok, answer = pcall(run, account, math.abs(amount), reason)
        if not ok then
            Console.error("money", "the framework could not change %s of %s by %d: %s", account, player.identifier, amount, tostring(answer))
        end
        --@ What the account has now counts, whatever the framework answers
        return player.money(account) == before + amount
    end

    --@ Changes several accounts of a player and marks them for it, in one go and without waiting. The mark comes first: if anything
    --@ goes wrong everything is taken back and nothing happened
    ---@param changes table list of { account, amount }, below zero takes
    ---@return boolean ok
    function self.touch(player, changes, mark, reason)
        local marks = player.marks()
        for _, entry in ipairs(changes) do
            if entry[2] < 0 and player.money(entry[1]) < -entry[2] then
                return false
            end
        end
        player.mark(M.with(marks, mark))
        for i, entry in ipairs(changes) do
            if entry[2] ~= 0 and not change(player, entry[1], entry[2], reason) then
                for back = i - 1, 1, -1 do
                    if changes[back][2] ~= 0 and not change(player, changes[back][1], -changes[back][2], reason .. " undone") then
                        Console.error("money", "%d of %s could not be put back for %s", changes[back][2], changes[back][1], player.identifier)
                    end
                end
                player.mark(marks)
                return false
            end
        end
        return true
    end

    --@ Saves the player until their row in the database carries the mark
    ---@return boolean written
    function self.saved(identifier, mark)
        for try = 1, SAVES do
            local player = options.player(identifier)
            if player then
                options.save(player.source)
            end
            local ok, marks = pcall(options.saved, identifier)
            if ok and marks and M.has(marks, mark) then
                return true
            end
            if not player then
                return false
            end
            Wait(400 * try)
        end
        return false
    end

    function self.unmark(identifier, mark)
        local player = options.player(identifier)
        if player then
            local marks = player.marks()
            if M.has(marks, mark) then
                player.mark(M.without(marks, mark))
            end
        end
    end

    return self
end

return RavenWallet
