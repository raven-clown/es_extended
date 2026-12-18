return function(self, vector, heading)
    local ped <const> = GetPlayerPed(self.source)
    local entityCoords <const> = GetEntityCoords(ped)
    local entityHeading <const> = GetEntityHeading(ped)

    local coordinates = { x = entityCoords.x, y = entityCoords.y, z = entityCoords.z }

    if vector then
        coordinates = (heading and vector4(entityCoords.x, entityCoords.y, entityCoords.z, entityHeading) or entityCoords)
    else
        if heading then
            coordinates.heading = entityHeading
        end
    end

    return coordinates
end