Config = Config or {}

--@ Logos gangs upload themselves, with logo and logoUpload = true in Config.Features. The form shows these numbers to the player
Config.Logo = {
    --@ Pixels a logo has on each side. A larger one is made smaller, one that is not square gets a transparent edge
    side = 512,
    --@ Refused when its longest side has less than this
    least = 512,
    --@ KB of the file
    size = 512,

    --@ What a new logo costs, with logoFee = true. The council does not pay. from is "gang" for the account of the gang in
    --@ raven_banking, or money, bank or black_money of the member who changes it
    price = 25000,
    from = "gang",
    --@ Days between two new logos of a gang, with logoWait = true
    days = 7,

    --@ Uploads of one player within an hour
    hourly = 10,

    --@ The folder in this resource, see config/functions/config.logos.server.lua to keep the files somewhere else
    folder = "uploads",
    --@ How players reach this resource. nil uses the address they joined with. Behind a proxy write its address:
    --@ "https://gangs.example.com/raven_gangsystem"
    url = nil,
    --@ Where players read the files when they are in a store of their own. nil: from this resource
    public = nil,
}
