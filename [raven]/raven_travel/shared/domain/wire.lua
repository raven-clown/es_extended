TravelWire = {}

--@ What travels between server and client: numbers only, names and pictures are in the config of both

local Wire = TravelWire

--@ The place in the list is what is sent, only add new ones at the end
Wire.DO = { "look", "go", "stop" }
Wire.DOES = {}
for i, name in ipairs(Wire.DO) do
    Wire.DOES[name] = i
end

--@ How somebody travels
Wire.FOOT, Wire.DRIVER, Wire.RIDER = 0, 1, 2

return Wire
