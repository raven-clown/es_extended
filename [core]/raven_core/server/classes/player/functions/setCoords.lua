return function(self, coordinates)
    local ped <const> = GetPlayerPed(self.source)

    if Core.SetAntiCheatExempt then
        Core.SetAntiCheatExempt(self.source, 10000, "movement")
    end

    SetEntityCoords(ped, coordinates.x, coordinates.y, coordinates.z, false, false, false, false)
    SetEntityHeading(ped, coordinates.w or coordinates.heading or 0.0)
end
