--@ examples.sql against the configs as they are shipped: every item and job they name has to be in it

local function vector(x, y, z, w)
    return { x = x, y = y, z = z, w = w }
end
vector3, vec3, vector4, vec4 = vector, vector, vector, vector
function GetConvar(_, default)
    return default
end

local sql = __read("raven_core/examples.sql")
local items, jobs, grades, twice = {}, { unemployed = true }, { unemployed = 0 }, {}

for block in sql:gmatch("INSERT IGNORE INTO `items` [^;]+;") do
    for name, label, weight in block:gmatch("%('([^']+)', '([^']+)', (%d+)%)") do
        twice[#twice + 1] = items[name] and name or nil
        items[name] = { label = label, weight = tonumber(weight) }
    end
end
for name in sql:match("INSERT IGNORE INTO `jobs` [^;]+;"):gmatch("%('([^']+)', '[^']+'%)") do
    jobs[name] = true
end

local function read(path)
    return (__read(path):gsub("%-%-[^\n]*", ""))
end

local function files(folder)
    local out = {}
    for name in __list(folder):gmatch("[^\n]+") do
        out[#out + 1] = folder .. "/" .. name
    end
    return out
end

local function fresh(...)
    Config = {}
    for _, path in ipairs({ ... }) do
        load_module(path)
    end
    return Config
end

local function lacking(names)
    local out = {}
    for name, where in pairs(names) do
        if not items[name] then
            out[#out + 1] = name .. " of " .. where
        end
    end
    table.sort(out)
    return out
end

local FOLDERS <const> = {
    "raven_alljob/config", "raven_ambulance/config", "raven_banking/config", "raven_crafting/config/tables", "raven_economy/config/shops",
    "raven_gameshop/config", "raven_gameshop/config/sets", "raven_gangsystem/config", "raven_garage/config", "raven_garage/config/garages",
    "raven_garage/config/pounds", "raven_garage/config/stores", "raven_market/config", "raven_market/config/goods", "raven_phone/config",
    "raven_radiolist/config", "raven_squad/config/squads", "raven_stealjobs/config/jobs", "raven_vault/config", "raven_fashions/config/items",
    "raven_battleworld/config", "raven_hold/config", "raven_inventory/config", "raven_useitems/config", "raven_rewards/config",
}

--@ Names older ESX databases have, config/status.lua keeps them working
local OLDER <const> = { bread = true, water = true }

local WORDS <const> = {
    ammo = true, box = true, card = true, coin = true, drug = true, farm = true, food = true, gear = true, key = true, mat = true, med = true, sea = true,
    ticket = true, tool = true, wear = true,
}

test("nothing_in_the_file_changes_what_is_there", function()
    local plain, kinds = sql:gsub("%-%-[^\n]*", ""), {}
    for statement in plain:gmatch("[^;]+") do
        local short = statement:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
        if short ~= "" then
            local rows = short:match("^INSERT IGNORE INTO `items` %(`name`, `label`, `weight`%) VALUES (.+)$")
            local names = short:match("^INSERT IGNORE INTO `jobs` %(`name`, `label`%) VALUES (.+)$")
            local job = short:match("^INSERT INTO `job_grades` .- SELECT '(%w+)'")
            local left
            if rows then
                left = (rows .. ", "):gsub("%('[%w_]+', '[%w ,]+', %d%), ", "")
            elseif names then
                left = (names .. ", "):gsub("%('%w+', '[%w ]+'%), ", "")
            elseif job then
                left = short:gsub(" UNION ALL SELECT %d, '%w+', '[%w ]+', %d+", ""):gsub("SELECT 0 AS `grade`, '%w+' AS `name`, '[%w ]+' AS `label`, %d+ AS `salary`", "first")
                left = left == ("INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`) SELECT '%s', `new`.`grade`, `new`.`name`, `new`.`label`, `new`.`salary`, '{}', '{}' FROM ( first ) AS `new` WHERE NOT EXISTS (SELECT 1 FROM `job_grades` WHERE `job_name` = '%s')"):format(job, job) and "" or left
            end
            eq(left, "", short:sub(1, 60))
            local kind = rows and "items" or names and "jobs" or "grades"
            kinds[kind] = (kinds[kind] or 0) + 1
        end
    end
    eq(kinds, { items = 9, jobs = 1, grades = 4 })
end)

test("a_name_starts_with_its_kind_and_is_short", function()
    local labels = {}
    for name, item in pairs(items) do
        eq(WORDS[name:match("^(%l+)_%w")], true, name)
        eq(#name <= 20 and #item.label <= 26, true, name)
        eq(labels[item.label], nil, name .. " has the label of another one")
        labels[item.label] = true
    end
end)

test("every_item_a_shop_a_table_or_a_job_names_is_there", function()
    local names, count = {}, 0
    for _, folder in ipairs(FOLDERS) do
        for _, path in ipairs(files(folder)) do
            local text = read(path)
            for _, key in ipairs({ "item", "buy", "sell" }) do
                for name in text:gmatch("%f[%w_]" .. key .. '%s*=%s*"([%w_]+)"') do
                    names[name], count = path, count + 1
                end
            end
            for list in text:gmatch("%f[%w_]items%s*=%s*(%b{})") do
                for name in list:gmatch("([%l_][%w_]*)%s*=%s*%d") do
                    names[name] = not list:find("\n") and path or names[name]
                end
            end
        end
    end
    eq(count > 100, true, "found " .. count)
    for name in pairs(fresh("raven_economy/config/config.general.lua").Guide.sources) do
        names[name] = "guide"
    end
    local bag = fresh("raven_inventory/config/config.rob.lua", "raven_inventory/config/config.items.lua")
    for _, name in ipairs(bag.Rob.take.items.list) do
        names[name] = "rob"
    end
    for name in pairs(bag.ItemCategory) do
        names[name] = "category"
    end
    for word in pairs(bag.PrefixCategory) do
        eq(WORDS[word], true, word)
    end
    eq({ names.card_vip ~= nil, names.sea_squid, names.coin_exp }, { true, "rob", "rob" })
    eq(lacking(names), {})
end)

test("every_set_that_opens_as_an_item_is_there", function()
    for _, path in ipairs({ "raven_lib/shared/domain/things.lua", "raven_lib/shared/domain/limits.lua", "raven_gameshop/shared/domain/book.lua",
        "raven_gameshop/shared/domain/shelf.lua", "raven_gameshop/shared/domain/draw.lua", "raven_gameshop/shared/domain/topup.lua",
        "raven_gameshop/shared/domain/store.lua" }) do
        load_module(path)
    end
    local config = fresh("raven_gameshop/config/config.general.lua", "raven_gameshop/config/config.effects.lua", "raven_gameshop/config/config.lists.lua",
        "raven_gameshop/config/config.machines.lua", "raven_gameshop/config/config.store.lua", "raven_gameshop/config/config.topup.lua",
        table.unpack(files("raven_gameshop/config/sets")))
    local names = {}
    for _, set in ipairs(GameshopBook.new(config).sets) do
        if set.item then
            names[set.item] = "set " .. set.name
        end
    end
    eq(names.box_starter, "set box_starter")
    eq(lacking(names), {})
end)

test("every_item_that_can_be_used_worn_or_runs_out_is_there", function()
    local names = {}
    for name in pairs(fresh("raven_core/config/status.lua").Status.Items) do
        names[name] = not OLDER[name] and "status" or nil
    end
    for name, item in pairs(fresh("raven_useitems/config/config.general.lua", "raven_useitems/config/config.items.lua").Items) do
        names[name] = "useitems"
        for given in pairs(item.effect.type == "give" and item.effect.items or {}) do
            names[given] = "useitems " .. name
        end
    end
    for name in pairs(fresh("raven_fashions/config/config.general.lua", table.unpack(files("raven_fashions/config/items"))).Items) do
        names[name] = "fashions"
    end
    for name in pairs(fresh("raven_expire/config/config.items.lua").Items) do
        names[name] = "expire"
    end
    eq({ names.food_bread, names.med_pain, names.wear_cuffs, names.card_vip }, { "status", "useitems box_pain", "fashions", "expire" })
    eq(lacking(names), {})
end)

--@ A vehicle that is not in the game and two weapons config/weapons.lua does not have: whoever opens one gets nothing out of it
local EMPTY <const> = {
    box_car_shabu_1d = true, box_car_shabu_3d = true, box_car_shabu_7d = true, box_car_shabu_15d = true, box_car_shabu_30d = true,
    box_bottle_10d = true, box_cue_10d = true,
}

test("every_box_with_something_in_it_is_there", function()
    local names, seen = {}, {}
    for box, rewards in pairs(fresh("raven_expire/config/config.boxes.lua").Boxes) do
        seen[box] = true
        if EMPTY[box] then
            eq(items[box], nil, box)
        else
            names[box] = "boxes"
            for _, reward in ipairs(rewards) do
                if reward.type == "item" then
                    names[reward.name] = "box " .. box
                end
            end
        end
    end
    for box in pairs(EMPTY) do
        eq(seen[box], true, box)
    end
    eq(names.card_unlock ~= nil, true)
    eq(lacking(names), {})
end)

test("the_items_fit_into_the_table", function()
    eq(twice, {})
    for name, item in pairs(items) do
        eq(#name <= 50 and #item.label <= 50, true, name)
        eq(item.weight <= 1, true, name)
    end
end)

test("the_grades_of_a_job_start_at_0_and_leave_no_gap", function()
    for name, body in sql:gmatch("SELECT '(%w+)', `new`(.-);") do
        eq(jobs[name], true, name)
        eq(body:match("WHERE `job_name` = '(%w+)'"), name)
        local last, seen = -1, {}
        for grade, id, label, salary in body:gmatch("SELECT (%d+)[^']*'(%w+)'[^']*'([^']+)'[^%d]*(%d+)") do
            eq(tonumber(grade), last + 1, name)
            eq(seen[id], nil, name .. " " .. id)
            eq(#label <= 50 and tonumber(salary) > 0, true, name)
            last, seen[id] = last + 1, true
        end
        eq(seen.boss, true, name)
        grades[name] = last
    end
    for name in pairs(jobs) do
        eq(grades[name] ~= nil, true, name .. " has no grades")
    end
end)

test("the_jobs_and_grades_the_configs_ask_for_are_there", function()
    local missing = {}
    local function need(where, job, grade)
        if not grades[job] or (tonumber(grade) or 0) > grades[job] then
            missing[#missing + 1] = ("%s: %s %s"):format(where, job, tostring(grade))
        end
    end
    local function all(where, job, rows)
        need(where, job, 0)
        for grade in pairs(rows or {}) do
            need(where, job, grade)
        end
    end

    local agency = fresh("raven_agency/config/config.agencies.lua")
    for job, entry in pairs(agency.Agencies) do
        all("agency", job, entry.rights or agency.Everyone.rights)
    end
    for job, entry in pairs(fresh("raven_billing/config/config.agencies.lua").Agencies) do
        all("billing", job, entry.grades)
        for _, key in ipairs({ "custom", "cancel", "judge", "office", "high" }) do
            need("billing " .. key, job, entry[key])
        end
    end
    for job, entry in pairs(fresh("raven_banking/config/config.accounts.lua").Accounts.agency.jobs) do
        all("banking", job, entry.grades)
    end
    for job, rows in pairs(fresh("raven_police/config/config.jobs.lua").Jobs) do
        all("police", job, rows)
    end
    local council = fresh("raven_council/config/config.council.lua")
    for _, list in ipairs({ council.Council, council.Police, fresh("raven_gangsystem/config/config.council.lua").Council.jobs }) do
        for job, rows in pairs(list) do
            all("council", job, rows)
        end
    end
    for job, entry in pairs(fresh("raven_inventory/config/config.search.lua").Search.jobs) do
        need("search", job, entry.minGrade)
    end
    for job in pairs(fresh("raven_ambulance/config/config.death.lua").Wait.agencies) do
        need("death", job, 0)
    end

    local count = 0
    for _, folder in ipairs(FOLDERS) do
        for _, path in ipairs(files(folder)) do
            local text = read(path):gsub("%f[%w]notJobs%f[%W]", "jobs"):gsub("%f[%w]take%f[%W]", "jobs")
            for list in text:gmatch("%f[%w][jJ]obs%s*=%s*(%b{})") do
                --@ Longer ones are settings of another kind, like the places to work at in raven_alljob
                if not list:find("\n") then
                    for job, grade in list:gmatch("([%a_]+)%s*=%s*(%d+)") do
                        need(path, job, grade)
                        count = count + 1
                    end
                    for job in list:gmatch("([%a_]+)%s*=%s*true") do
                        need(path, job, 0)
                        count = count + 1
                    end
                    for job in list:gmatch('"([%a_]+)"') do
                        need(path, job, 0)
                        count = count + 1
                    end
                    for job, some in list:gmatch("([%a_]+)%s*=%s*(%b{})") do
                        for grade in some:gmatch("%d+") do
                            need(path, job, grade)
                        end
                    end
                end
            end
        end
    end
    eq(count > 15, true, "found " .. count)
    eq(missing, {})
end)
