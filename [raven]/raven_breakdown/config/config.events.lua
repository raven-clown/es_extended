--@ Event names of your framework, all of them on the client
Config.EventRoute = {
    notify = "esx:showNotification",
    --@ They only say that something changed, the seat is read from the game
    enteredVehicle = "esx:enteredVehicle",
    exitedVehicle = "esx:exitedVehicle",
    seatChanged = "esx:vehicleSeatChanged",
    --@ The state of a vehicle the framework writes its look and its old damage into. "" when there is none
    propertiesState = "VehicleProperties",
}
