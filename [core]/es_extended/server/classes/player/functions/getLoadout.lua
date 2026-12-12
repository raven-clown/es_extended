return function(self, minimal)
    if not minimal then
        return self.loadout
    end
    local minimalLoadout = {}

    for _, v in ipairs(self.loadout) do
        minimalLoadout[v.name] = { ammo = v.ammo }
        if v.tintIndex > 0 then
            minimalLoadout[v.name].tintIndex = v.tintIndex
        end

        if #v.components > 0 then
            local components = {}

            for _, component in ipairs(v.components) do
                if component ~= "clip_default" then
                    components[#components + 1] = component
                end
            end

            if #components > 0 then
                minimalLoadout[v.name].components = components
            end
        end
    end

    return minimalLoadout
end