--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, and the server refuses it

--@ shop        shops for money
--@             search     a field to search the goods
--@             cart       buying several different things at once. All of them or nothing, and one tax on the whole sum
--@             amount     buying more than one at once
--@             cash       paying with cash
--@             bank       paying from the bank, with the tax of Config.Pay
--@
--@ The rest needs raven_gangsystem 1.7.0. Without it these places are not on the map
--@ gangshop    shops that take the tickets of a gang
--@             amount     buying more than one at once
--@             items, money, weapons, vehicles     what they may sell
--@ welfare     the welfare of a gang. Only where it is on in raven_gangsystem as well
--@             sign       signing for it
--@             names      who signed
--@             take       taking things out of the store
--@ rewards     what a gang, or a player without one, has won, to take

Config.Features = {
    shop = { search = true, cart = true, amount = true, cash = true, bank = true },
    gangshop = { amount = true, items = true, money = true, weapons = true, vehicles = true },
    welfare = { sign = true, names = true, take = true },
    rewards = true,
}
