--@ Asks once which versions are the newest ones. The answer is only compared and shown, nothing is downloaded or changed
local config <const> = Console.config.Updates
local OWN <const> = GetCurrentResourceName()
local LONGEST_ANSWER <const> = 65536

Updates = { release = GetResourceMetadata(OWN, "raven_release", 0) }

local newest, newestRelease
local asked, done = false, not config.Check

---@param text any "1.10.2"
---@return integer[]? nil for everything that is not three numbers
local function numbersOf(text)
    if type(text) ~= "string" or #text > 20 then
        return nil
    end
    local major, minor, patch = text:match("^v?(%d+)%.(%d+)%.(%d+)$")
    return major and { tonumber(major), tonumber(minor), tonumber(patch) } or nil
end

---@param mine string
---@param theirs string
---@return integer? -1 when mine is older, 0 for the same, 1 when mine is newer, nil when one of them is not a version
function Updates.compare(mine, theirs)
    local a, b = numbersOf(mine), numbersOf(theirs)
    if not a or not b then
        return nil
    end
    for i = 1, 3 do
        if a[i] ~= b[i] then
            return a[i] < b[i] and -1 or 1
        end
    end
    return 0
end

---@param text any the body of the answer
---@return boolean whether it was a list of versions
function Updates.read(text)
    if type(text) ~= "string" or #text > LONGEST_ANSWER then
        return false
    end

    local ok, data = pcall(json.decode, text)
    if not ok or type(data) ~= "table" or type(data.resources) ~= "table" then
        return false
    end

    local list = {}
    for name, version in pairs(data.resources) do
        if type(name) == "string" and numbersOf(version) then
            list[name] = version
        end
    end
    if not next(list) then
        return false
    end

    newest, newestRelease = list, numbersOf(data.release) and data.release or nil
    return true
end

---@param name string
---@param version string the one that runs
---@return "latest" | "old" | "ahead" | nil, string? the newest version. nil when it is not known
function Updates.stateOf(name, version)
    local other = newest and newest[name]
    local order = other and Updates.compare(version, other)
    if not order then
        return nil
    end
    return order < 0 and "old" or order > 0 and "ahead" or "latest", other
end

---@param name string
---@return boolean whether the script belongs to the suite, false for all of them without an answer
function Updates.has(name)
    return newest ~= nil and newest[name] ~= nil
end

---@return string? a newer release than the one that runs
function Updates.newRelease()
    return newestRelease and Updates.compare(Updates.release, newestRelease) == -1 and newestRelease or nil
end

---@return boolean whether there is an answer to compare with
function Updates.known()
    return newest ~= nil
end

---@return boolean false while the answer is on its way
function Updates.done()
    return done
end

---@param again boolean? ask although there was an answer before
function Updates.ask(again)
    if not config.Check or (asked and not again) then
        return
    end
    asked, done = true, false

    PerformHttpRequest(config.Url, function(status, body)
        done = true
        if status ~= 200 or not Updates.read(body) then
            Console.info("updates", "the newest versions are not known, the answer was %s", status)
        end
    end, "GET", "", { ["User-Agent"] = "raven_core" })
end

Updates.ask()
