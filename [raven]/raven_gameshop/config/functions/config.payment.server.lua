--@ Only the server reads this file, so keys can be used in here. Better keep them out of it: write
--@   set raven_shop_slip "easyslip"
--@   set raven_shop_slip_key "your key"
--@ in a file that only you can read and exec it in server.cfg. Always set, never setr or sets, players can read those

--@ Who looks at a slip:
--@ "manual"    nobody, every slip waits for the staff. They look at the bank account and use /shoporders
--@ "easyslip"  developer.easyslip.com, needs raven_shop_slip_key
--@ "slipok"    slipok.com, needs raven_shop_slip_key and raven_shop_slip_branch, the number at the end of the address they gave you
--@ or a name of your own in Config.SlipServices below
Config.SlipService = GetConvar("raven_shop_slip", "manual")

--@ true when the same account takes money somewhere else too: a slip the service saw before goes to the staff, or is refused
--@ when it has no number. A slip used in this shop is always refused, that needs nobody else
Config.SlipShared = false

--@ The phone number the money of a gift link goes to. Without it that way is closed
Config.VoucherPhone = GetConvar("raven_shop_voucher_phone", "")

local WAIT_MS <const> = 25000

--@ One request. Waits for the answer
---@return integer status 0 when nothing came back
---@return table|nil body
local function ask(url, headers, body)
    local answer = promise.new()
    local over = false
    local function finish(status, text)
        if not over then
            over = true
            local ok, value = pcall(json.decode, text or "")
            answer:resolve({ status = tonumber(status) or 0, body = ok and type(value) == "table" and value or nil })
        end
    end
    headers["Content-Type"] = "application/json"
    PerformHttpRequest(url, function(status, text, _, problem)
        --@ What a server says with an error comes as the fourth value, with the status in front of it
        finish(status, text or type(problem) == "string" and problem:match("{.*}") or nil)
    end, "POST", json.encode(body), headers)
    CreateThread(function()
        Wait(WAIT_MS)
        finish(0)
    end)
    local got = Citizen.Await(answer)
    return got.status, got.body
end

local function satang(value)
    value = tonumber(value)
    return value and math.floor(value * 100 + 0.5) or nil
end

--@ The next field of a table that may not be there: dig(body, "data", "rawSlip", "transRef")
local function dig(value, ...)
    for _, key in ipairs({ ... }) do
        if type(value) ~= "table" then
            return nil
        end
        value = value[key]
    end
    return value
end

--@ What a service answers when it does not say what a slip is. Keys of config.locale.lua
local EASYSLIP <const> = {
    SLIP_NOT_FOUND = "slip_unknown", SLIP_PENDING = "slip_wait", VALIDATION_ERROR = "slip_bad", INVALID_WALLET_QR = "slip_bad", INVALID_IMAGE_TYPE = "slip_picture",
    IMAGE_SIZE_TOO_LARGE = "slip_picture", IMAGE_URL_UNREACHABLE = "slip_picture", URL_INVALID_IP_RANGE = "slip_picture", URL_PROTOCOL_NOT_ALLOWED = "slip_picture",
}
local SLIPOK <const> = {
    [1005] = "slip_picture", [1006] = "slip_picture", [1007] = "slip_picture", [1008] = "slip_bad", [1009] = "slip_wait", [1010] = "slip_wait", [1011] = "slip_unknown",
    [1012] = "slip_used", [1013] = "slip_other", [1014] = "slip_other",
}

--@ service(channel, proof) looks at a slip and returns what is on it, or nil and why: a key of config.locale.lua, or "review" to let the
--@ staff decide. proof = { payload = the text of the QR code } or { url = a link to a picture }. It may wait
--@ What is on it: { ref = the number of the transfer, amount = hundredths, time = Unix time, account = the number the money went to as the
--@ slip shows it, proxy = the same for a phone number, names = { ... } of who got it, sender = who sent it, bank = theirs,
--@ matched = true when the service knows that the account is yours, used = true when it saw the slip before }
Config.SlipServices = {
    ---@return nil
    ---@return string "review", the staff decides
    manual = function()
        return nil, "review"
    end,

    ---@param channel table the way to pay from the config
    ---@param proof table { payload = the text of the QR code } or { url = a link to a picture }
    ---@return table|nil what is on the slip, nil when it is not good
    ---@return string|nil why, a key of config.locale.lua or "review"
    ---@return any for the log
    easyslip = function(channel, proof)
        local wallet = channel.kind == "wallet"
        local status, body = ask("https://api.easyslip.com/v2/verify/" .. (wallet and "truewallet" or "bank"), { Authorization = "Bearer " .. GetConvar("raven_shop_slip_key", "") },
            { payload = proof.payload, url = proof.url, checkDuplicate = Config.SlipShared, matchAccount = wallet })
        local slip = dig(body, "data", "rawSlip")
        if status ~= 200 or type(slip) ~= "table" then
            local code = dig(body, "error", "code") or dig(body, "code") or dig(body, "message")
            return nil, EASYSLIP[code] or "slip_error", code or status
        end
        local used, matched = dig(body, "data", "isDuplicate") == true, dig(body, "data", "matchedAccount") ~= nil
        if wallet then
            return {
                ref = slip.transactionId, amount = satang(slip.amount), time = GameshopTopup.timeOf(slip.date), account = dig(slip, "receiver", "phone"),
                names = {}, sender = dig(slip, "sender", "phone"), matched = matched, used = used,
            }
        end
        return {
            ref = slip.transRef, amount = satang(dig(slip, "amount", "amount")), time = GameshopTopup.timeOf(slip.date),
            account = dig(slip, "receiver", "account", "bank", "account"), proxy = dig(slip, "receiver", "account", "proxy", "account"),
            names = { dig(slip, "receiver", "account", "name", "th") or "", dig(slip, "receiver", "account", "name", "en") or "" },
            sender = dig(slip, "sender", "account", "name", "th") or dig(slip, "sender", "account", "name", "en"), bank = dig(slip, "sender", "bank", "short"),
            matched = matched, used = used,
        }
    end,

    ---@param channel table the way to pay from the config
    ---@param proof table { payload = the text of the QR code } or { url = a link to a picture }
    ---@return table|nil what is on the slip, nil when it is not good
    ---@return string|nil why, a key of config.locale.lua or "review"
    ---@return any for the log
    slipok = function(channel, proof)
        if channel.kind == "wallet" then
            return nil, "review"
        end
        local status, body = ask("https://api.slipok.com/api/line/apikey/" .. GetConvar("raven_shop_slip_branch", ""), { ["x-authorization"] = GetConvar("raven_shop_slip_key", "") },
            { data = proof.payload, url = proof.url, log = Config.SlipShared })
        local slip = dig(body, "data")
        if status ~= 200 or type(slip) ~= "table" or slip.success == false then
            local code = tonumber(dig(body, "code"))
            return nil, SLIPOK[code] or "slip_error", code or status
        end
        local day, clock = tostring(slip.transDate or ""), slip.transTime
        return {
            ref = slip.transRef, amount = satang(slip.amount),
            time = GameshopTopup.timeOf(slip.transTimestamp) or GameshopTopup.timeOf(("%s-%s-%sT%s"):format(day:sub(1, 4), day:sub(5, 6), day:sub(7, 8), tostring(clock))),
            account = dig(slip, "receiver", "account", "value"), proxy = dig(slip, "receiver", "proxy", "value"),
            names = { dig(slip, "receiver", "displayName") or "", dig(slip, "receiver", "name") or "" },
            sender = dig(slip, "sender", "displayName") or dig(slip, "sender", "name"), bank = slip.sendingBank,
        }
    end,

    --@ Any other service, or a program of your own that reads the messages of your bank:
    -- mine = function(channel, proof)
    --     local slip = exports.my_bank:check(proof.payload, proof.url)
    --     if not slip then
    --         return nil, "slip_unknown"
    --     end
    --     return { ref = slip.id, amount = slip.baht * 100, time = slip.time, matched = true }
    -- end,
}

--@ Takes the money of a gift link to Config.VoucherPhone. TrueMoney has no documents for this address, it can change or stop at any time.
--@ Write your own way here if you have one. It may wait
---@param hash string What comes after v= in the link
---@return integer|nil amount In hundredths
---@return string|nil why A key of config.locale.lua, or "review" when it is not clear whether the money arrived
---@return any detail For the log
function Config.RedeemVoucher(hash)
    local status, body = ask(("https://gift.truemoney.com/campaign/vouchers/%s/redeem"):format(hash), {}, { mobile = Config.VoucherPhone, voucher_hash = hash })
    local code = dig(body, "status", "code")
    if code == "SUCCESS" then
        local amount = satang((tostring(dig(body, "data", "my_ticket", "amount_baht") or ""):gsub(",", "")))
        if amount and amount > 0 then
            return amount
        end
        return nil, "review", "no amount in the answer"
    elseif type(code) == "string" then
        return nil, code == "VOUCHER_OUT_OF_STOCK" and "gift_used" or "gift_bad", code
    end
    --@ Nothing came back, or something that is no answer of theirs
    return nil, (status == 0 or status == 200 or status >= 500) and "review" or "slip_error", status
end
