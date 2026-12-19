--@ Turn core functions on or off one by one. false = the function is not loaded, left out or true = on
--@ Functions the core uses internally (marked "required") should stay on

--@ Server side ESX.<name> (files in server/functions/)
Config.Functions.Server = {
    -- Players
    GetPlayerFromId = true, -- required
    GetPlayerFromIdentifier = true, -- required
    GetPlayerFromDiscord = true,
    GetIdentifier = true, -- required
    GetDiscordId = true,
    GetRockstarId = true,
    CountJob = true,
    CountGroup = true,
    CountOnline = true,

    -- Items
    RefreshItems = true, -- required
    GetItems = true,
    GetItemLabel = true,
    GetItemLimit = true,
    RegisterUsableItem = true, -- required
    GetUsableItems = true,
    UseItem = true, -- required

    -- Jobs and accounts
    RefreshAccounts = true, -- required
    RefreshJobs = true, -- required
    RefreshJob = true,
    CreateJob = true,
    GetJobs = true,
    DoesJobExist = true, -- required

    -- Commands and overrides
    RegisterCommand = true, -- required
    RegisterPlayerFunctionOverrides = true,
    SetPlayerFunctionOverride = true,

    -- Vehicles
    CreateExtendedVehicle = true,
    GetExtendedVehicleFromPlate = true,
    VerifyVehicle = true,

    -- Network, logs and database
    TriggerClientEvent = true,
    ForEachPlayer = true,
    DiscordLog = true,
    DiscordLogFields = true,
    Transaction = true,
    SetAntiCheatExempt = true,
    AuthorizeEntity = true,
    SecureEvent = true,

    -- Dimensions (ESX.GetDimension, SetDimension, CanEnterDimension, GetDimensions, GetAvailableDimensions, GetDimensionCount, GetDimensionPlayers)
    GetDimension = true,
}

--@ xPlayer.<name> (files in server/classes/player/functions/ and the weapon skin module)
--@ getBank, addBank and removeBank also need Config.Compat.BankMethods in config/compat.lua
Config.Functions.Player = {
    -- Money
    getAccount = true, -- required
    getAccounts = true, -- required
    getMoney = true,
    setMoney = true,
    addMoney = true,
    removeMoney = true,
    setAccountMoney = true,
    addAccountMoney = true,
    removeAccountMoney = true,
    getBank = true,
    addBank = true,
    removeBank = true,

    -- Items
    getInventory = true, -- required
    getInventoryItem = true,
    hasItem = true,
    addInventoryItem = true, -- required
    addInventoryItems = true,
    removeInventoryItem = true, -- required
    removeInventoryItems = true,
    setInventoryItem = true,
    canCarryItem = true,
    canSwapItem = true,
    getWeight = true,
    getMaxWeight = true,
    setMaxWeight = true,
    flushInventory = true,

    -- Weapons
    getLoadout = true, -- required
    getWeapon = true, -- required
    hasWeapon = true, -- required
    addWeapon = true,
    removeWeapon = true,
    addWeaponAmmo = true,
    removeWeaponAmmo = true,
    updateWeaponAmmo = true, -- required
    addWeaponComponent = true,
    removeWeaponComponent = true,
    hasWeaponComponent = true,
    getWeaponTint = true,
    setWeaponTint = true,

    -- Weapon skins and upgrades
    addWeaponSkin = true,
    removeWeaponSkin = true,
    hasWeaponSkin = true,
    getWeaponSkin = true,
    getWeaponSkins = true,
    setWeaponSkin = true,
    getWeaponSkinLevel = true,
    setWeaponSkinLevel = true,
    addWeaponSkinLevel = true,
    unlockWeaponSkinVariant = true,
    setWeaponSkinVariant = true,
    getWeaponUpgrade = true,
    setWeaponUpgrade = true,
    getWeaponCosmetics = true,
    rollWeaponSkin = true,

    -- Player
    getIdentifier = true,
    getSource = true,
    getName = true,
    setName = true,
    getGroup = true, -- required
    setGroup = true,
    isAdmin = true,
    getJob = true, -- required
    setJob = true, -- required
    setDuty = true, -- required
    isOnDuty = true,
    getCoords = true, -- required
    setCoords = true,
    getPlayTime = true, -- required
    kick = true,
    executeCommand = true,
    isPaycheckEnabled = true,
    togglePaycheck = true,

    -- Notifications
    showNotification = true, -- required
    showAdvancedNotification = true,
    showHelpNotification = true,

    -- Character skin and outfits
    getSkin = true,
    getAppearance = true,
    setSkin = true,
    updateSkin = true,
    setOutfit = true,
    removeOutfit = true,
    hasOutfit = true,
    clearOutfits = true,
    openSkinEditor = true,
    closeSkinEditor = true,
    canWearOutfit = true,
    wearOutfit = true,
    takeOffOutfit = true,
    getWornOutfits = true,

    -- Special ranks
    getRank = true,
    hasRank = true,
    getRanks = true,
    setRank = true,
    removeRank = true,

    -- Dimensions
    getDimension = true,
    setDimension = true,
    canEnterDimension = true,

    -- Status, playtime and logins
    getStatus = true,
    getStatuses = true,
    setStatus = true,
    addStatus = true,
    removeStatus = true,
    clearStatus = true,
    getStats = true,
    getLastLogin = true,
}
