--@ How garage rows travel to the client. Garage labels, prices per hour and texts stay out, the client has them
GarageWire = {
    vehicle = RavenRow.new({
        "plate", "model", "state", "role", "name", "garage", "fuel", "engine", "body", "tyres", "trunk",
        "free", "shell", "expires", "rentUntil", "other", "noRent",
        "group", "with", "lent", "no",
    }, {
        state = { "here", "elsewhere", "out", "impounded" },
        role = { "owner", "renter", "group" },
    }),
    key = RavenRow.new({
        "plate", "model", "state", "role", "name", "garage", "expires", "rentUntil", "give", "giveWhy", "rent", "rentWhy",
    }, {
        state = { "garage", "out", "pound", "expired" },
        role = { "owner", "renter" },
    }),
    rental = RavenRow.new({
        "owner_name", "renter_name", "hours", "price", "fee", "started_at", "ends_at", "ended_at", "end_reason",
    }),
}

return GarageWire
