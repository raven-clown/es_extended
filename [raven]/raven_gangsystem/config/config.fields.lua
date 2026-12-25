Config = Config or {}

--@ Who changes which part of a gang, one line for each: name, tag, color, shape and logo. What is left out is as it stands here.
--@ "council"  only the council, with the right for it in config.council.lua
--@ "gang"     the members with the right `edit` as well
--@ "nobody"   neither of them, only other scripts
--@
--@ A line can ask for more. All of it is for members alone, the council never pays, waits or asks:
--@     name = { by = "gang", price = 50000, from = "gang", days = 14, ask = true },
--@ price  what a change costs, nothing without it
--@ from   who pays: "gang" for the account of the gang in raven_banking, or money, bank or black_money of the member
--@ days   between two changes. Without it the hours of Config.EditHours count, with 0 there is no wait
--@ ask    the council looks at it first and others see it after the yes. It is paid with the yes, and the hours of Config.EditHours do
--@        not count for it. The council needs the right `ask`
--@
--@ A type in config/types and a tier in it can say something else with fields = { ... }, only what they name is different there.
--@ Whoever founds a gang chooses its first name and tag in any case, the rest only where members may change it for free and at once
Config.Fields = {
    name = "council",
    tag = "council",
    color = "council",
    --@ The badge of a gang without a logo
    shape = "gang",
    --@ Only with logo = true in Config.Features. Take the two dashes away to write your own. Until then it is "gang", or what LogoBy,
    --@ logoFee, logoWait and logoAsk in a config from before 1.9.0 say
    -- logo = { by = "gang", price = 25000, days = 7, ask = true },
}
