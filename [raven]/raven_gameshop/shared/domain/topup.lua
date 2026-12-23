GameshopTopup = {}

--@ Packages, promotions and the ways to send money. The server and the client read the same files, so the client knows every price and
--@ makes the QR code itself. Money is counted in hundredths, 99.50 is 9950. Nothing in here trusts the player, see judge

local Things, Limits = RavenThings, RavenLimits
local Topup = GameshopTopup
local whole, listOf = Things.whole, Things.listOf

--@ promptpay: a QR code with the amount in it. bank: an account to send to. wallet: a TrueMoney number to send to.
--@ voucher: a TrueMoney gift link. link: a page of yours, like a web shop
local CHANNELS <const> = { promptpay = true, bank = true, wallet = true, voucher = true, link = true }
--@ These need a slip
local SLIPS <const> = { promptpay = true, bank = true, wallet = true }
local MONEY_MOST <const> = 100000000
local POINTS_MOST <const> = 1000000000
local OFF_MOST <const> = 90
--@ How many digits of a hidden account number have to be readable to compare it
local SEEN_LEAST <const> = 3
local TEXT_MOST <const> = 255
local LINK_MOST <const> = 500

Topup.SLIPS = SLIPS

--@ 99, 99.5 or "99.50"
---@return integer|nil satang
local function money(raw)
    local value = tonumber(raw)
    if not value or value ~= value or value <= 0 or value * 100 > MONEY_MOST then
        return nil
    end
    local satang = math.floor(value * 100 + 0.5)
    return math.abs(value * 100 - satang) < 0.001 and satang > 0 and satang or nil
end

Topup.money = money

local function digits(text)
    return (tostring(text or ""):gsub("%D", ""))
end

---@param config table { Topup, Packages, Promotions, Customs }
---@param reporter function
---@param readGives function (raw, say, where) A list of prizes
function Topup.read(config, reporter, readGives)
    local raw = type(config.Topup) == "table" and config.Topup or {}
    local say = reporter("topup")
    local out = {
        enable = raw.enable == true, custom = raw.custom or "donate", rate = tonumber(raw.rate) or 1, symbol = raw.symbol or "",
        minutes = whole(raw.minutes or 60, 5, 1440), days = whole(raw.days or 2, 1, 30), mismatch = raw.mismatch or "points",
        packages = {}, promotions = {}, channels = {}, package = {}, channel = {},
    }
    local good = out.enable
    if not out.minutes or not out.days then
        say("minutes has to be 5 to 1440 and days 1 to 30")
        out.minutes, out.days, good = out.minutes or 60, out.days or 2, false
    end
    if out.mismatch ~= "points" and out.mismatch ~= "review" then
        say("mismatch has to be \"points\" or \"review\"")
        out.mismatch = "review"
    end
    local custom = (config.Customs or {})[out.custom]
    if type(custom) ~= "table" or custom.saved ~= true then
        good = good and say("custom: there is no %s with saved = true in Config.Customs of config.general.lua", tostring(out.custom)) or false
    end
    if out.rate < 0 or out.rate ~= out.rate or out.rate > 1000000 then
        say("rate has to be the points for 1 of your money")
        out.rate, good = 0, false
    end
    if type(raw.own) == "table" then
        local least, most = money(raw.own.least or 1), money(raw.own.most or 5000)
        if not least or not most or least > most then
            say("own has to look like { least = 20, most = 5000 }")
        else
            out.own = { least = least, most = most, quick = {} }
            for _, value in ipairs(listOf(raw.own.quick)) do
                local satang = money(value)
                if satang and satang >= least and satang <= most then
                    out.own.quick[#out.own.quick + 1] = satang
                end
            end
        end
    end

    for i, entry in ipairs(config.Packages or {}) do
        local tell = reporter("package " .. tostring(type(entry) == "table" and entry.name or i))
        if type(entry) ~= "table" or type(entry.name) ~= "string" or entry.name == "" or out.package[entry.name] then
            tell("needs a name of its own")
        else
            local before, right = 0, true
            local function strict(...)
                right = false
                return tell(...)
            end
            local pack = {
                name = entry.name, label = entry.label, description = entry.description, image = entry.image, tag = entry.tag, color = entry.color,
                price = money(entry.price), points = whole(entry.points or 0, 0, POINTS_MOST), first = whole(entry.first or 0, 0, POINTS_MOST),
                require = entry.require, limits = {},
            }
            if not pack.price then
                strict("price has to be an amount of money like 99 or 99.50")
            end
            if not pack.points or not pack.first then
                strict("points and first have to be whole numbers")
            end
            pack.gives = readGives(entry.gives, strict, "package." .. entry.name)
            for _, thing in ipairs(pack.gives) do
                before = before + 1
                --@ Money buys what it says and nothing by chance
                if thing.kind == "list" or thing.kind == "nothing" or thing.count ~= thing.most or thing.chance or thing.stock or thing.once or thing.caps then
                    strict("gives %d has to be a thing with one count, without a chance, a stock or a limit", before)
                end
            end
            if pack.points == 0 and #pack.gives == 0 then
                strict("gives nothing, write points = 100 or gives = { ... }")
            end
            for k, limit in ipairs(listOf(entry.limit)) do
                pack.limits[k] = Limits.read(limit, strict, "package:" .. entry.name .. (k > 1 and "#" .. k or ""))
            end
            Limits.named("first:" .. entry.name, strict)
            pack.open = Things.readOpen(entry.open, strict)
            if right then
                pack.index = #out.packages + 1
                out.packages[pack.index], out.package[pack.name] = pack, pack
            else
                tell("is off until this is right")
            end
        end
    end

    for i, entry in ipairs(config.Promotions or {}) do
        local tell = reporter("promotion " .. tostring(type(entry) == "table" and entry.name or i))
        local right = type(entry) == "table" and type(entry.name) == "string"
        if not right then
            tell("needs a name")
        else
            local function strict(...)
                right = false
                return tell(...)
            end
            local promo = {
                name = entry.name, label = entry.label or entry.name, description = entry.description, image = entry.image, color = entry.color,
                go = entry.go, bonus = whole(entry.bonus or 0, 0, 1000), off = whole(entry.off or 0, 0, OFF_MOST), of = nil,
            }
            if not promo.bonus or not promo.off then
                strict("bonus is a percentage from 0 to 1000, off one from 0 to %d", OFF_MOST)
            end
            if entry.packages then
                promo.of = {}
                for _, name in ipairs(listOf(entry.packages)) do
                    if out.package[name] then
                        promo.of[name] = true
                    else
                        strict("there is no package %s", tostring(name))
                    end
                end
            end
            promo.gives = readGives(entry.gives, strict, "promotion." .. entry.name)
            for _, thing in ipairs(promo.gives) do
                if thing.kind == "list" or thing.kind == "nothing" or thing.count ~= thing.most or thing.chance or thing.stock or thing.once or thing.caps then
                    strict("gives has to be things with one count, without a chance, a stock or a limit")
                end
            end
            promo.open = Things.readOpen(entry.open, strict)
            if right then
                promo.index = #out.promotions + 1
                out.promotions[promo.index] = promo
            else
                tell("is off until this is right")
            end
        end
    end

    for i, entry in ipairs(listOf(raw.channels)) do
        local tell = reporter("topup channel " .. tostring(type(entry) == "table" and entry.name or i))
        local right = type(entry) == "table" and type(entry.name) == "string" and CHANNELS[entry.kind] == true and not out.channel[entry.name]
        if not right then
            tell("needs a name of its own, and kind has to be \"promptpay\", \"bank\", \"wallet\", \"voucher\" or \"link\"")
        elseif entry.enable ~= false then
            local function strict(...)
                right = false
                return tell(...)
            end
            local channel = {
                name = entry.name, kind = entry.kind, label = entry.label or entry.name, description = entry.description, icon = entry.icon, image = entry.image,
                holder = entry.holder, bank = entry.bank, account = entry.account, url = entry.url, names = {}, bonus = whole(entry.bonus or 0, 0, 1000),
                least = money(entry.least or 1), most = money(entry.most or MONEY_MOST / 100), slip = SLIPS[entry.kind] == true,
            }
            for k, name in ipairs(listOf(entry.names)) do
                channel.names[k] = tostring(name)
            end
            if not channel.bonus or not channel.least or not channel.most then
                strict("bonus is a percentage, least and most are amounts of money")
            end
            if channel.kind == "promptpay" and not Topup.target(channel.account) then
                strict("account has to be a phone number, a tax or citizen number with 13 digits, or an e-wallet number with 15")
            elseif channel.slip and #digits(channel.account) < 6 then
                strict("account has to be the number the money goes to")
            elseif channel.kind == "link" and not tostring(channel.url):find("^https://") then
                strict("url has to begin with https://")
            end
            --@ A slip shows only a few digits of the account, somebody else can have the same ones
            if (channel.kind == "promptpay" or channel.kind == "bank") and #channel.names == 0 then
                strict("names has to be a part of your name as a slip shows it, one for each language")
            end
            channel.open = Things.readOpen(entry.open, strict)
            if right then
                channel.index = #out.channels + 1
                out.channels[channel.index], out.channel[channel.name] = channel, channel
            else
                tell("is off until this is right")
            end
        end
    end
    if good and #out.channels == 0 then
        say("is on, but no channel is")
        good = false
    end
    out.enable = good
    return out
end

--@ What a player pays and gets for a package, or for an amount of their own
---@param pack table|nil
---@param satang integer|nil Only without a package
---@param now integer Unix time the order was made
---@param first boolean|nil Their first time with this package
---@return table quote { amount, points, bonus, first = the part of the bonus for the first time, things, promos }
---@param without table|nil { [promotion] = true } Promotions that are off
function Topup.quote(topup, pack, satang, channel, now, first, without)
    local amount = pack and pack.price or satang
    local points = pack and pack.points or math.floor(satang * topup.rate / 100 + 0.000001)
    local percent, off, things, promos = 0, 0, {}, {}
    for _, thing in ipairs(pack and pack.gives or {}) do
        things[#things + 1] = thing
    end
    for _, promo in ipairs(topup.promotions) do
        if not (without and without[promo]) and (not promo.of or pack and promo.of[pack.name]) and (promo.bonus > 0 or promo.off > 0 or #promo.gives > 0) and Things.open(promo.open, now) then
            promos[#promos + 1] = promo
            percent = math.max(percent, promo.bonus)
            off = math.max(off, pack and promo.off or 0)
            for _, thing in ipairs(promo.gives) do
                things[#things + 1] = thing
            end
        end
    end
    percent = percent + (channel and channel.bonus or 0)
    local once = first and pack and pack.first or 0
    return {
        amount = math.max(1, amount - amount * off // 100), points = points, bonus = points * percent // 100 + once,
        first = once, things = things, promos = promos,
    }
end

--@ The table of the CRC that ends a payment QR code
function Topup.crc(text)
    local crc = 0xFFFF
    for i = 1, #text do
        crc = crc ~ (text:byte(i) << 8)
        for _ = 1, 8 do
            crc = crc & 0x8000 ~= 0 and (crc << 1 ~ 0x1021) & 0xFFFF or crc << 1 & 0xFFFF
        end
    end
    return crc
end

--@ A PromptPay number as its QR code writes it
---@return string|nil field, string|nil value
function Topup.target(account)
    local number = digits(account)
    if #number == 15 then
        return "03", number
    elseif #number == 13 then
        return "02", number
    elseif #number == 10 and number:sub(1, 1) == "0" then
        return "01", "0066" .. number:sub(2)
    end
    return nil
end

local function field(id, value)
    return ("%s%02d%s"):format(id, #value, value)
end

--@ The text of a PromptPay QR code
---@param satang integer|nil Without it the player types the amount
function Topup.promptpay(account, satang)
    local id, number = Topup.target(account)
    if not id then
        return nil
    end
    local text = field("00", "01") .. field("01", satang and "12" or "11") .. field("29", field("00", "A000000677010111") .. field(id, number))
        .. field("58", "TH") .. field("53", "764") .. (satang and field("54", ("%d.%02d"):format(satang // 100, satang % 100)) or "") .. "6304"
    return text .. ("%04X"):format(Topup.crc(text))
end

--@ { [field] = value } of the text in a QR code, nil when it is none
local function fields(text)
    local out, at = {}, 1
    while at <= #text do
        local id, size = text:match("^(%d%d)(%d%d)", at)
        size = tonumber(size)
        if not size or at + 3 + size > #text then
            return nil
        end
        out[id] = text:sub(at + 4, at + 3 + size)
        at = at + 4 + size
    end
    return out
end

--@ The number of the transfer in the small QR code of a slip, so a slip that was used is known without asking anybody
---@return string|nil reference, string|nil bank
function Topup.reference(text)
    local all = fields(text)
    local inner = all and all["00"] and fields(all["00"])
    if not inner or not inner["02"] or inner["02"] == "" then
        return nil
    end
    return inner["02"], inner["01"]
end

--@ What a player sends: 1 the text of the QR code on a slip, 2 a link to a picture of one, 3 a gift link
---@return string|nil text What is worth asking somebody about
function Topup.proof(kind, text)
    if type(text) ~= "string" or #text > LINK_MOST then
        return nil
    end
    text = text:match("^%s*(.-)%s*$")
    if kind == 1 then
        return #text >= 20 and #text <= TEXT_MOST and not text:find("[^%w%p ]") and text or nil
    elseif kind == 2 then
        return #text <= LINK_MOST and text:find("^https://[%w%-%.]+%.%a+[/?]") and not text:find("[%s%c\"'<>\\]") and text or nil
    elseif kind == 3 then
        local hash = text:match("^https://gift%.truemoney%.com/campaign/%??/?%??v=(%w+)") or text:match("^(%w+)$")
        return hash and #hash >= 10 and #hash <= 64 and hash or nil
    end
    return nil
end

--@ Banks hide a part of the number: xxx-x-x3109-x. The digits that are left have to be the ones of the account
function Topup.sameAccount(masked, account)
    local shown, own = tostring(masked or ""):upper():gsub("%*", "X"):gsub("[^%dX]", ""), digits(account)
    --@ 66812345678 is 0812345678
    if #own == 10 and #shown > 10 and shown:find("^0?0?66") then
        shown = "0" .. shown:gsub("^0?0?66", "", 1)
    end
    local seen = 0
    for i = 0, math.min(#shown, #own) - 1 do
        local char = shown:sub(#shown - i, #shown - i)
        if char ~= "X" then
            if char ~= own:sub(#own - i, #own - i) then
                return false
            end
            seen = seen + 1
        end
    end
    return seen >= SEEN_LEAST
end

local function plain(name)
    return (tostring(name or ""):upper():gsub("[%s%.]", ""))
end

local function named(slip, names)
    for _, shown in ipairs(slip.names or {}) do
        for _, name in ipairs(names) do
            if plain(name) ~= "" and plain(shown):find(plain(name), 1, true) then
                return true
            end
        end
    end
    return false
end

--@ "2026-12-24T18:30:00+07:00" as a Unix time
---@return integer|nil
function Topup.timeOf(text)
    local year, month, day, hour, minute, second, rest = tostring(text or ""):match("^(%d%d%d%d)%-(%d%d)%-(%d%d)[T ](%d%d):(%d%d):(%d%d)%.?%d*(.*)$")
    if not year then
        return nil
    end
    year, month, day = tonumber(year), tonumber(month), tonumber(day)
    local y = month > 2 and year or year - 1
    local days = y * 365 + y // 4 - y // 100 + y // 400 + (153 * (month > 2 and month - 3 or month + 9) + 2) // 5 + day - 1 - 719468
    local sign, away, more = rest:match("^([%+%-])(%d%d):?(%d%d)$")
    --@ A slip without a zone is from Thailand
    local offset = rest == "Z" and 0 or sign and (tonumber(away) * 60 + tonumber(more)) * (sign == "-" and -1 or 1) or 420
    return days * 86400 + tonumber(hour) * 3600 + tonumber(minute) * 60 + tonumber(second) - offset * 60
end

--@ Whether a slip pays for an order
---@param slip table { ref, amount, time, account, proxy, names, matched, used }
---@param slack integer Seconds the clock of a bank may be off
---@return string|nil why A key of config.locale.lua, nil when the money is there
---@return boolean|nil other The amount is a different one
function Topup.judge(topup, order, channel, slip, slack)
    if not slip.ref or not slip.amount or slip.amount < 1 then
        return "slip_bad"
    end
    local mine = slip.matched == true
    if not mine and channel.kind ~= "wallet" then
        mine = (Topup.sameAccount(slip.account, channel.account) or Topup.sameAccount(slip.proxy, channel.account)) and named(slip, channel.names)
    end
    if not mine then
        return "slip_other"
    end
    if not slip.time then
        return "slip_bad"
    elseif slip.time < order.created - slack or slip.time > order.created + topup.minutes * 60 + slack then
        return "slip_time"
    end
    return nil, slip.amount ~= order.amount
end

return GameshopTopup
