--@ Where the files of the pictures are. These three functions are all raven_phone knows about it. file is a name like
--@ k3f0x9a2m7qd.webp, made by the server and safe as a path. They run in a thread and may wait
--@
--@ Without a word in server.cfg the files are in a folder of this resource. For many players a store of its own is better, any that
--@ speaks the S3 protocol. Write this into server.cfg above "ensure raven_phone", with set and never with setr, players can read setr:
--@   set raven_phone_store "https://store.example.com"
--@   set raven_phone_store_bucket "phone"
--@   set raven_phone_store_region "us-east-1"
--@   set raven_phone_store_key "..."
--@   set raven_phone_store_secret "..."
--@ The bucket has to let everybody read, players load pictures from it: public in config.pictures.lua is its address. To change a
--@ picture in the phone it has to allow GET from every origin (CORS) too. The key has to be allowed to save, read, delete and list,
--@ without the last one many stores do not say that a file is missing

local RESOURCE <const> = GetCurrentResourceName()
local folder = (Config.Pictures.folder or "pictures"):gsub("[^%w_%-]", "")

local STORE <const> = GetConvar("raven_phone_store", "")

if STORE == "" then
    ---@param file string the name of the file
    ---@param data string what is in it
    ---@return boolean saved
    function Config.StorageSave(file, data)
        --@ The game answers with true or with 1
        local saved = SaveResourceFile(RESOURCE, folder .. "/" .. file, data, #data)
        return saved == true or saved == 1
    end

    ---@param file string the name of the file
    ---@return string|nil data, boolean missing true: it is certain that there is no such file
    function Config.StorageRead(file)
        local data = LoadResourceFile(RESOURCE, folder .. "/" .. file)
        return data, data == nil
    end

    ---@param file string the name of the file
    ---@return boolean gone
    function Config.StorageRemove(file)
        return os.remove(("%s/%s/%s"):format(GetResourcePath(RESOURCE), folder, file)) == true or LoadResourceFile(RESOURCE, folder .. "/" .. file) == nil
    end
    return
end

--@ The files are not on this server. Set it too when you write a store of your own that answers slowly
Config.StorageOutside = true

local TIMEOUT_MS <const> = 15000
local host, path = PhoneSign.address(STORE)
local bucket = GetConvar("raven_phone_store_bucket", "")
local region = GetConvar("raven_phone_store_region", "us-east-1")
local key, secret = GetConvar("raven_phone_store_key", ""), GetConvar("raven_phone_store_secret", "")

if not host or not bucket:find("^[%w%-%.]+$") or key == "" or secret == "" then
    host = nil
    Console.error("pictures", "the store in server.cfg can not be used, it needs an address with https, a bucket, a key and a secret. No picture can be saved")
elseif not Config.Pictures.public then
    Console.warning("pictures", "pictures go to a store, but public in config.pictures.lua is empty: players load them through this server")
end

---@return integer status, string|nil body
local function ask(method, file, data)
    if not host then
        return 0
    end
    local where = ("%s/%s/%s"):format(path, bucket, file)
    local headers = PhoneSign.headers({ method = method, host = host, path = where, region = region, key = key, secret = secret, now = os.time() })
    if data then
        headers["Content-Type"] = "image/webp"
        --@ A day: something in front of the store must not show a deleted picture for longer
        headers["Cache-Control"] = "public, max-age=86400"
    end
    local answer = promise.new()
    local open = true
    local function finish(status, body)
        if open then
            open = false
            answer:resolve({ status = tonumber(status) or 0, body = body })
        end
    end
    SetTimeout(TIMEOUT_MS, function()
        finish(0)
    end)
    PerformHttpRequest(("https://%s%s"):format(host, where), finish, method, data or "", headers, { followLocation = false })
    local got = Citizen.Await(answer)
    return got.status, got.body
end

---@param file string the name of the file
---@param data string what is in it
---@return boolean saved
function Config.StorageSave(file, data)
    local status = ask("PUT", file, data)
    if status < 200 or status > 299 then
        Console.error("pictures", "the store did not take %s: %d", file, status)
        return false
    end
    return true
end

---@param file string the name of the file
---@return string|nil data, boolean missing true: it is certain that there is no such file. A store that does not answer is not certain
function Config.StorageRead(file)
    local status, body = ask("GET", file)
    return status == 200 and body or nil, status == 404
end

---@param file string the name of the file
---@return boolean gone Asked again later when it is not
function Config.StorageRemove(file)
    local status = ask("DELETE", file)
    if status ~= 404 and (status < 200 or status > 299) then
        Console.error("pictures", "the store did not delete %s: %d", file, status)
        return false
    end
    return true
end
