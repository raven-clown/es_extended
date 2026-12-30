--@ How far the voice reaches, from pma-voice. For another voice resource change this file

local RESOURCE <const> = "pma-voice"

--@ Calls change at the start, whenever the player chooses another range, and when the voice resource starts or stops
---@param change fun(range: integer|nil, name: string|nil) range is 1 for the shortest, nil hides it
function Config.FrameworkVoice(change)
    local function tell(state)
        if GetResourceState(RESOURCE) == "started" and type(state) == "table" and tonumber(state.index) then
            change(math.floor(state.index), type(state.mode) == "string" and state.mode or nil)
        else
            change(nil)
        end
    end
    AddStateBagChangeHandler("proximity", ("player:%s"):format(GetPlayerServerId(PlayerId())), function(_, _, value)
        tell(value)
    end)
    AddEventHandler("onClientResourceStart", function(name)
        if name == RESOURCE then
            tell(LocalPlayer.state.proximity)
        end
    end)
    AddEventHandler("onClientResourceStop", function(name)
        if name == RESOURCE then
            change(nil)
        end
    end)
    tell(LocalPlayer.state.proximity)
end
