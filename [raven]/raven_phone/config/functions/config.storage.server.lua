--@ Where the files of the pictures are. These three functions are all raven_phone knows about it: change them to keep the pictures on
--@ another machine or in a bucket, and set public in config.pictures.lua to the address players read them from. file is a name like
--@ k3f0x9a2m7qd.webp, made by the server and safe as a path. They run in a thread and may wait

local RESOURCE <const> = GetCurrentResourceName()
local folder = (Config.Pictures.folder or "pictures"):gsub("[^%w_%-]", "")

---@return boolean saved
function Config.StorageSave(file, data)
    --@ The game answers with true or with 1
    local saved = SaveResourceFile(RESOURCE, folder .. "/" .. file, data, #data)
    return saved == true or saved == 1
end

---@return string|nil data
function Config.StorageRead(file)
    return LoadResourceFile(RESOURCE, folder .. "/" .. file)
end

function Config.StorageRemove(file)
    os.remove(("%s/%s/%s"):format(GetResourcePath(RESOURCE), folder, file))
end
