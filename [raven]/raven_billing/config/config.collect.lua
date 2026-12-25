--@ How the money of a bill is taken when its time is over
Config.Collect = {
    --@ Where it comes from, the first one first: "money" is cash, "bank" the main account, "accounts" the other ones of the bank
    order = { "money", "bank", "accounts" },
    --@ This much always stays with the player, cash and main account together
    keep = 2000,
    --@ Seconds after a player came to the server until they hear what they owe and their time goes on
    join = 60,
    --@ Seconds after money came in. More money in that time counts as one
    income = 10,
    --@ Seconds between two looks at everybody who owes something and is here
    sweep = 300,
    --@ How many players are done at the same time, the next one starts when one is done
    atOnce = 8,
    --@ Kinds of accounts of raven_banking that count as "accounts", see its config.accounts.lua. Only ones the player owns. A family
    --@ account holds money of others too, so it is not in the list
    accounts = { "personal" },
}
