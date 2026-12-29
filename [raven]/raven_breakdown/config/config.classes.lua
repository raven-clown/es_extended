--@ How much of a crash each class of the game feels: 1 is all of it, 0.01 next to nothing. false leaves the class to the game,
--@ this resource does nothing for it. true takes Config.ClassDefault
Config.Classes = {
    [0] = 0.3, --@ Compacts
    [1] = 0.3, --@ Sedans
    [2] = 0.3, --@ SUVs
    [3] = 0.3, --@ Coupes
    [4] = 0.3, --@ Muscle
    [5] = 0.3, --@ Sports classics
    [6] = 0.3, --@ Sports
    [7] = 0.3, --@ Super
    [8] = 0.3, --@ Motorcycles
    [9] = 0.3, --@ Off-road
    [10] = 0.3, --@ Industrial
    [11] = 0.3, --@ Utility
    [12] = 0.3, --@ Vans
    [13] = false, --@ Bicycles
    [14] = 0.01, --@ Boats
    [15] = false, --@ Helicopters
    [16] = false, --@ Planes
    [17] = 0.3, --@ Service
    [18] = 0.3, --@ Emergency
    [19] = 0.3, --@ Military
    [20] = 0.3, --@ Commercial
    [21] = false, --@ Trains
    [22] = 0.3, --@ Open wheel
}

--@ For a class that is not in the list
Config.ClassDefault = 0.3
