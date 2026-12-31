return function(self, coordinates)
    local ped <const> = GetPlayerPed(self.source)

    if Core.SetAntiCheatExempt then
        Core.SetAntiCheatExempt(self.source, 10000, "movement")
    end

    SetEntityCoords(ped, coordinates.x, coordinates.y, coordinates.z, false, false, false, false)
    local heading <const> = coordinates.w or coordinates.heading or 0.0
    SetEntityHeading(ped, heading)
    TriggerEvent("esx:playerMoved", self.source, { x = coordinates.x, y = coordinates.y, z = coordinates.z, heading = heading }, type(coordinates) == "table" and coordinates.bucket or nil)
end
