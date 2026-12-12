local points = {}
local lastHandle = 0
local loopStarted = false

function ESX.CreatePointInternal(coords, distance, hidden, enter, leave)
	local point = {
		coords = coords,
		distance = distance,
		hidden = hidden,
		enter = enter,
		leave = leave,
		resource = GetInvokingResource()
	}
	lastHandle += 1
	points[lastHandle] = point
	return lastHandle
end

function ESX.RemovePointInternal(handle)
	points[handle] = nil
end

function ESX.HidePointInternal(handle, hidden)
	if points[handle] then
		points[handle].hidden = hidden
	end
end

function StartPointsLoop()
	if loopStarted then
		return
	end
	loopStarted = true

	CreateThread(function()
		while true do
			local coords = GetEntityCoords(ESX.PlayerData.ped)
			for handle, point in pairs(points) do
				if not point.hidden and #(coords - point.coords) <= point.distance then
					if not point.nearby then
						point.nearby = true
						point.enter()
					end
				elseif point.nearby then
					point.nearby = false
					point.leave()
				end
			end
			Wait(500)
		end
	end)
end


AddEventHandler('onResourceStop', function(resource)
	for handle, point in pairs(points) do
		if point.resource == resource then
			points[handle] = nil
		end
	end
end)