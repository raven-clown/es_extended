--@ What somebody can be charged with, what it costs and how long they go to jail for it

Config.Charge = {
    distance = 5.0,     --@ meters to a suspect
    most = 5,           --@ people who can be charged at once, with the same charges
    cuffed = false,     --@ true: only somebody in handcuffs

    fine = 1000000,     --@ the most one person can be fined at once
    --@ A grade with the right "change" can set the fine and the time, from so many percent of the sum up to so many
    change = { least = 50, most = 150 },
    --@ Seconds in which the same person can not get the same charge again, so two officers do not write it down twice
    again = 60,

    --@ raven_billing: which agency of Config.Agencies there the fine is for, and minutes until it is taken by itself, false is what
    --@ raven_billing says
    agency = "police",
    minutes = false,
    --@ Without raven_billing as much of the fine is taken as they have in this account of the framework
    cash = "money",
    --@ The account of raven_banking that cash goes into, false takes it out of the game
    account = "job:police",
}

--@ The groups in the window, in this order
Config.ChargeGroups = {
    { id = "property", label = "Property" },
    { id = "person", label = "Persons" },
    { id = "officer", label = "Officers" },
    { id = "other", label = "Other" },
}

--@   code      is saved with every record, so never give it to another charge. 40 letters without a comma
--@   fine      0 costs nothing
--@   minutes   in jail, 0 is only a fine
Config.Charges = {
    { code = "robbery", group = "property", label = "Robbery", fine = 50000, minutes = 30 },
    { code = "bank_robbery", group = "property", label = "Bank robbery", fine = 120000, minutes = 60 },
    { code = "burglary", group = "property", label = "Burglary", fine = 25000, minutes = 20 },
    { code = "theft", group = "property", label = "Theft", fine = 10000, minutes = 15 },
    { code = "car_theft", group = "property", label = "Vehicle theft", fine = 20000, minutes = 20 },
    { code = "damage", group = "property", label = "Damaging property", fine = 5000, minutes = 5 },
    { code = "stolen_goods", group = "property", label = "Handling stolen goods", fine = 8000, minutes = 10 },
    { code = "fraud", group = "property", label = "Fraud", fine = 15000, minutes = 15 },

    { code = "assault", group = "person", label = "Assault", fine = 15000, minutes = 15 },
    { code = "armed_assault", group = "person", label = "Armed assault", fine = 30000, minutes = 25 },
    { code = "attempted_murder", group = "person", label = "Attempted murder", fine = 60000, minutes = 45 },
    { code = "murder", group = "person", label = "Murder", fine = 100000, minutes = 60 },
    { code = "kidnapping", group = "person", label = "Kidnapping", fine = 50000, minutes = 40 },
    { code = "threat", group = "person", label = "Threatening somebody", fine = 5000, minutes = 5 },
    { code = "extortion", group = "person", label = "Extortion", fine = 25000, minutes = 20 },

    { code = "flee", group = "officer", label = "Fleeing from the police", fine = 2000, minutes = 10 },
    { code = "resisting", group = "officer", label = "Resisting arrest", fine = 8000, minutes = 10 },
    { code = "obstruction", group = "officer", label = "Obstructing an officer", fine = 20000, minutes = 20 },
    { code = "officer_assault", group = "officer", label = "Assaulting an officer", fine = 50000, minutes = 30 },
    { code = "false_report", group = "officer", label = "False report", fine = 3000, minutes = 5 },
    { code = "bribery", group = "officer", label = "Bribery", fine = 20000, minutes = 15 },
    { code = "impersonation", group = "officer", label = "Posing as an officer", fine = 15000, minutes = 15 },

    { code = "black_money", group = "other", label = "Carrying dirty money", fine = 2000, minutes = 10 },
    { code = "mask", group = "other", label = "Hiding the face with a mask", fine = 5000, minutes = 10 },
    { code = "weapon", group = "other", label = "Weapon in a restricted area", fine = 8000, minutes = 10 },
    { code = "illegal_weapon", group = "other", label = "Illegal weapon", fine = 30000, minutes = 20 },
    { code = "drugs", group = "other", label = "Possession of drugs", fine = 10000, minutes = 15 },
    { code = "dealing", group = "other", label = "Dealing in drugs", fine = 40000, minutes = 30 },
    { code = "trespassing", group = "other", label = "Trespassing", fine = 3000, minutes = 5 },
    { code = "reckless", group = "other", label = "Reckless driving", fine = 5000, minutes = 0 },
    { code = "speeding", group = "other", label = "Speeding", fine = 2000, minutes = 0 },
    { code = "no_license", group = "other", label = "Driving without a license", fine = 3000, minutes = 0 },
}
