--@ One entry per item. The key is the item name in the items table
--@ Model, Bone, Pos, Rot, SoftPin, RotOrder and FixRot are passed to AttachEntityToEntity
--@ A list of props in one entry attaches all of them with one item
--@ Slot: items with the same slot replace each other. Without a slot an item has its own
--@ Jobs: who may wear it. { police = 2 } police grade 2 and up, { ambulance = { 3, 4 } } only those grades,
--@ { "council", "mayor" } any grade of those jobs. Without Jobs anyone may wear it
--@ Label: name in messages. Without it the item label is used

Config.Items["fas_example_backpack"] = {
    Model = "p_michael_backpack_s",
    Bone = 24818,
    Pos = vec3(0.07, -0.11, -0.05),
    Rot = vec3(0.0, 90.0, 175.0),
    SoftPin = true,
    RotOrder = 0,
    FixRot = true,
    Slot = "back",
}

Config.Items["fas_example_radio"] = {
    Model = "prop_cs_hand_radio",
    Bone = 24818,
    Pos = vec3(0.17, 0.12, 0.10),
    Rot = vec3(0.0, 90.0, 0.0),
    Slot = "chest",
    Jobs = { police = 0, ambulance = 0 },
}

Config.Items["fas_example_pair"] = {
    {
        Model = "prop_cs_cuffs_01",
        Bone = 60309,
        Pos = vec3(0.0, 0.02, 0.0),
        Rot = vec3(0.0, 0.0, 0.0),
    },
    {
        Model = "prop_cs_cuffs_01",
        Bone = 28422,
        Pos = vec3(0.0, 0.02, 0.0),
        Rot = vec3(0.0, 0.0, 0.0),
    },
    Slot = "wrists",
    Jobs = { police = { 3, 4 } },
}
