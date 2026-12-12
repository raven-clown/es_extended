--@ Update the database structure at server start from the .sql files in migrations, in file number order
--@ Each file runs once and is recorded in the esx_migrations table. Safe to run again, existing data is kept
--@ To run them by hand, set this to false and run the files in migrations in order (MariaDB syntax)
Config.Database = {
    AutoMigrate = true,

    --@ Quick save: when a player's money, items, weapons, job or group change, that player is written to the database within seconds
    --@ without waiting for SaveInterval. If the machine loses power or the server crashes, only the last few seconds are lost
    QuickSave = {
        Enabled = true, --@ Turn quick save on. Default | true @boolean
        Delay = 5, --@ Seconds to wait after the first change before saving, changes inside this window become one write. Default | 5 @number
        MaxPerSecond = 400, --@ Most quick saves per second, the rest wait in the queue so the oxmysql pool never fills up. Default | 400 @number
    },
}
