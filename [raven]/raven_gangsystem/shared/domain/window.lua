GangWindow = {}

--@ What the page needs from the config. What is off is not in here, so the page can not draw it by mistake

local Window = GangWindow

local THEMES <const> = {
    red = "#e5484d", green = "#2fb673", blue = "#3b82f6", yellow = "#e2b714", purple = "#8b5cf6", orange = "#f2762e", pink = "#e5579b",
    white = "#e6e9f0", black = "#3a4152", gray = "#8a92a0", cyan = "#0aaffb",
}

local function hex(value)
    return type(value) == "string" and value:match("^#%x%x%x%x%x%x$") and value:lower() or nil
end

---@return string color "#0aaffb", boolean known
function Window.theme(value)
    local color = THEMES[value] or hex(value)
    return color or THEMES.cyan, color ~= nil
end

local function off(features)
    local out = {}
    for name in pairs(features) do
        out[#out + 1] = name
    end
    table.sort(out)
    return out
end

---@param kinds table From GangKinds.build
---@param runs fun(resource: string): boolean
---@param own string|nil The address of this resource for this player
function Window.build(config, kinds, runs, own)
    local on = kinds.features
    local rights = {}
    for i = 1, #kinds.rights do
        local right = kinds.rights[i]
        if GangKinds.live(kinds, right, nil, nil, runs) then
            rights[#rights + 1] = { name = right.name, bit = i - 1, group = right.group, label = right.label, feature = right.feature, whole = right.whole }
        end
    end

    local types = {}
    for i, kind in ipairs(kinds.list) do
        local tiers, ranks = {}, {}
        for n, tier in ipairs(kind.tiers) do
            tiers[n] = { name = tier.name, members = tier.members, reserve = on.reserve and tier.reserve or 0, color = hex(tier.color), off = off(tier.features) }
        end
        local function names(set)
            local out = {}
            for n = 1, #kinds.rights do
                if set[kinds.rights[n].name] then
                    out[#out + 1] = kinds.rights[n].name
                end
            end
            return out
        end
        for n, rank in ipairs(kind.ranks) do
            ranks[n] = { name = rank.name, label = rank.label, rights = names(rank.rights) }
        end
        types[i] = { name = kind.name, label = kind.label, tiers = tiers, ranks = ranks, reserve = names(kind.reserve), off = off(kind.features) }
    end

    local marks = {}
    if on.marks then
        for name, mark in pairs(config.Marks or {}) do
            marks[#marks + 1] = { name = name, label = mark.label or name, color = mark.color }
        end
        table.sort(marks, function(a, b)
            return a.name < b.name
        end)
    end

    local features = {}
    for name, state in pairs(on) do
        features[name] = state
    end

    local create
    if on.create then
        create = { price = math.max(0, math.floor(tonumber(config.Create.price) or 0)), account = config.Create.account, types = config.Create.types, tier = config.Create.tier }
    end

    local story
    if on.story then
        local rules = config.Story
        story = {
            fights = rules.fights, need = rules.need, days = rules.days, text = rules.text, stake = on.stake and rules.stake or nil,
            seconds = rules.banner.seconds, least = rules.rate.least, rateDays = rules.rate.days, states = GangStory.STATES,
        }
    end

    --@ Without the garage all of it is off here
    local cars
    local groups = GangDeeds.groups(on)
    if on.cars and not runs(config.Garage.resource) then
        for name in pairs(features) do
            if name:find("^car%u") or name == "cars" then
                features[name] = false
            end
        end
        for i = #groups, 1, -1 do
            if groups[i] == "cars" then
                table.remove(groups, i)
            end
        end
    elseif on.cars then
        cars = { images = config.Garage.images, ext = config.Garage.ext or ".png", list = GangCar.LIST }
    end

    local vault
    if on.vault and runs(config.Vault.resource) then
        vault = { images = (tostring(config.Vault.images or ""):gsub("/*$", "/")), ext = config.Vault.ext or ".png" }
    else
        for name in pairs(features) do
            if name:find("^vault%u") or name == "vault" then
                features[name] = false
            end
        end
    end

    local ranking
    if on.ranking then
        local rules = GangRanking.read(config.Ranking, function() end)
        ranking = { groups = rules.groups, monthly = rules.reset == "month", most = rules.most, places = GangRanking.PLACES, things = GangRanking.THINGS, together = GangRanking.TOGETHER, reason = GangRanking.REASON }
    end

    --@ What is in the shop and the welfare comes from the server, here is only where the pictures are
    local goods
    if on.tickets or on.welfare or on.prizes then
        local function folder(link)
            return (tostring(link or ""):gsub("/*$", "/"))
        end
        goods = {
            items = folder(config.Vault.images), itemExt = config.Vault.ext or ".png", cars = folder(config.Garage.images), carExt = config.Garage.ext or ".png",
            times = GangGoods.TIMES,
        }
    end

    local logo
    if on.logo then
        local rules = config.Logo
        local base, here = GangLogo.base(rules, own)
        logo = {
            base = base, days = on.logoWait and rules.days or nil, price = on.logoFee and rules.price or nil, from = on.logoFee and rules.from or nil,
        }
        if on.logoUpload then
            logo.up, logo.side, logo.least, logo.size, logo.small, logo.smallSize = here, rules.side, rules.least, rules.size, GangLogo.SMALL, GangLogo.SMALL_KB
        end
    end

    local councilOff = {}
    for right, feature in pairs(GangCouncil.FEATURE) do
        if not on[feature] then
            councilOff[#councilOff + 1] = right
        end
    end

    local colors = {}
    for _, color in ipairs(config.Colors) do
        colors[#colors + 1] = hex(color) and hex(color):sub(2) or nil
    end

    local deeds = {}
    while GangDeeds.name(#deeds + 1) do
        deeds[#deeds + 1] = GangDeeds.name(#deeds + 1)
    end

    return {
        features = features, theme = (Window.theme(config.Theme)), scale = tonumber(config.Scale) or 1.0, sounds = config.Sounds == true,
        columns = { joined = config.Columns.joined == true, seen = config.Columns.seen == true and on.seen, sex = config.Columns.sex == true },
        name = config.Name, tag = config.Tag, notice = config.NoticeLength, reason = config.ReasonLength, editHours = config.EditHours,
        colors = colors, shapes = config.Shapes, logos = on.logo and config.Logos or {}, logoBy = config.LogoBy, logo = logo,
        marks = marks, rights = rights, types = types, create = create, perType = config.OnePerType == true, keep = config.KeepDisbanded,
        invite = on.invite and { id = config.Invite.id == true, distance = config.Invite.distance } or nil,
        wait = on.wait and config.Wait or nil, leaderPast = on.profile and config.LeaderSeesPast == true,
        council = { rights = GangCouncil.RIGHTS, off = councilOff, public = config.Council.public == true, ownGang = config.Council.ownGang == true },
        deeds = deeds, groups = groups, story = story, cars = cars, vault = vault, ranking = ranking, goods = goods, whys = GangDeeds.WHY,
    }
end

return Window
