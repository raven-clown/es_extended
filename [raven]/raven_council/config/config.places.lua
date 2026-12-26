--@ Where community service is done.
--@   label     what the council reads in the menu
--@   arrive    where somebody is brought to, vec4(x, y, z, heading)
--@   center    the middle of the place, and radius in meters around it. Height does not count. Whoever is further away is brought back
--@   spots     where rubbish can be. The server picks one after the other for each player on its own. At least 2, more are better
--@   spread    meters a spot can be moved in any direction, so two people never get the same ones. 0 takes them as they are
--@   enable    false leaves the place out
--@ The height of a spot only has to be about right, the rubbish is put on the ground
Config.Places = {
    vespucci = {
        label = "Vespucci Beach",
        arrive = vec4(-1370.0, -1390.0, 3.5, 210.0),
        center = vec3(-1370.0, -1390.0, 3.5),
        radius = 260.0,
        spread = 4.0,
        spots = {
            vec3(-1458.0, -1233.0, 3.5), vec3(-1443.0, -1224.0, 3.5), vec3(-1444.0, -1262.0, 3.5), vec3(-1429.0, -1285.0, 3.5),
            vec3(-1413.0, -1276.0, 3.5), vec3(-1414.0, -1311.0, 3.5), vec3(-1399.0, -1338.0, 3.5), vec3(-1383.0, -1329.0, 3.5),
            vec3(-1385.0, -1364.0, 3.5), vec3(-1354.0, -1381.0, 3.5), vec3(-1356.0, -1416.0, 3.5), vec3(-1341.0, -1442.0, 3.5),
            vec3(-1325.0, -1433.0, 3.5), vec3(-1326.0, -1469.0, 3.5), vec3(-1311.0, -1495.0, 3.5), vec3(-1295.0, -1486.0, 3.5),
            vec3(-1296.0, -1521.0, 3.5), vec3(-1282.0, -1547.0, 3.5),
        },
    },
    delperro = {
        label = "Del Perro Beach",
        arrive = vec4(-1825.0, -870.0, 3.0, 130.0),
        center = vec3(-1825.0, -870.0, 3.0),
        radius = 200.0,
        spread = 4.0,
        spots = {
            vec3(-1766.0, -951.0, 3.0), vec3(-1757.0, -940.0, 3.0), vec3(-1782.0, -929.0, 3.0), vec3(-1773.0, -918.0, 3.0),
            vec3(-1799.0, -906.0, 3.0), vec3(-1790.0, -894.0, 3.0), vec3(-1816.0, -883.0, 3.0), vec3(-1807.0, -872.0, 3.0),
            vec3(-1834.0, -858.0, 3.0), vec3(-1825.0, -847.0, 3.0), vec3(-1851.0, -834.0, 3.0), vec3(-1842.0, -823.0, 3.0),
            vec3(-1868.0, -811.0, 3.0), vec3(-1859.0, -800.0, 3.0),
        },
    },
}
