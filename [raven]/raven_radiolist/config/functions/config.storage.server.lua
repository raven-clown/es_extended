--@ Where the files of the pictures are. These three functions are all raven_radiolist knows about it, change them to keep the files
--@ in a store of your own. file is a name like k3f0x9a2m7qd.webp, made by the server and safe as a path. They run in a thread and may wait

local RESOURCE <const> = GetCurrentResourceName()
local folder = tostring(Config.Pictures and Config.Pictures.folder or "pictures"):gsub("[^%w_%-]", "")

---@param file string the name of the file
---@param data string what is in it
---@return boolean saved
function Config.StorageSave(file, data)
    --@ The game answers with true or with 1
    local saved = SaveResourceFile(RESOURCE, folder .. "/" .. file, data, #data)
    return saved == true or saved == 1
end

---@param file string the name of the file
---@return string|nil data nil when there is no such file
function Config.StorageRead(file)
    return LoadResourceFile(RESOURCE, folder .. "/" .. file)
end

---@param file string the name of the file
---@return boolean gone
function Config.StorageRemove(file)
    return os.remove(("%s/%s/%s"):format(GetResourcePath(RESOURCE), folder, file)) == true or LoadResourceFile(RESOURCE, folder .. "/" .. file) == nil
end
