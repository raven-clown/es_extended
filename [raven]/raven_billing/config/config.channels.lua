--@ What players can do through another script, for example a phone. The script names one of these in the export request, and gets no
--@ further than what is written here. A channel that is not here can do nothing

--@ bills      reads the open bills of the player, never those of somebody else
--@ history    reads the bills of the player that are over
--@ sources    reads where the player can pay from, with what is on it
--@ answer     says yes or no to an invoice
--@ dispute    says that a bill is wrong
--@ plan       pays in instalments
--@ pay        false, true for all of it, or:
--@            part       a part of a bill
--@            all        everything at once
--@            choose     the player chooses where the money comes from
--@            others     a bill of somebody else, by its number

--@ What is off in config.features.lua is off here too

Config.Channels = {
    phone = {
        bills = true,
        history = true,
        sources = true,
        answer = true,
        dispute = true,
        plan = true,
        pay = { part = true, all = true, choose = true, others = true },
    },
}
