--@ Server-only file
--@ The server counts time per player itself, there is no event a client can fire to ask for money
--@ Accumulated time is stored in player metadata, it carries over between sessions, so relogging gives no free money
Config.Paycheck = {
    Enabled = true,

    --@ Check and accumulate time every this many seconds. Default | 60 @number
    TickInterval = 60,
    --@ Players processed per frame. Default | 100 @number
    Slice = 100,

    --@ Reset accumulated time on job change. Default | true @boolean
    ResetOnJobChange = true,
    --@ Notify players when they get paid. Default | true @boolean
    Notify = true,
    --@ Post a payout summary to Discord (log named Paycheck) every round. Default | false @boolean
    Log = false,
    --@ Another resource may pay instead of the core (export setPaycheckPayer), for example a bank that takes it from the account of the job.
    --@ Changes nothing until a resource asks for it. false = the core always pays. Default | true @boolean
    OthersPay = true,

    --@ How fast time counts while off duty (jobs set in Config.Duty)
    --@ 0 = stops | 0.5 = half speed | 1 = normal. Default | 0 @number
    OffDutyRate = 0,
    --@ Going off duty throws away the accumulated time (false = kept, continues when back on duty). Default | false @boolean
    OffDutyResets = false,

    --@ No time counted while standing still (position checked on the server)
    Afk = {
        Enabled = true,
        Minutes = 10, --@ Not moving for this many minutes counts as AFK
        MinDistance = 3.0, --@ Must move more than this many meters to count as moving
        SetOffDuty = false, --@ Clock AFK players out automatically
    },

    --@ Defaults for jobs not set in Rules
    Default = {
        interval = 30, --@ Minutes of play per paycheck
        account = 'bank',
        useJobSalary = true, --@ Pay the grade salary from the job_grades table
    },

    --@ Rules per job and grade
    --@   interval  minutes per paycheck (left out = Default)
    --@   account   account that receives the money
    --@   default   reward for grades not set in grades
    --@   grades    [grade number] = reward
    --@   duty      false = this job is paid even while off duty
    --@   offDutyRate  off duty time rate for this job only (left out = OffDutyRate)
    --@   bonus     time based bonus { days = { 1-7 (Monday-Sunday) }, from = hour, to = hour, rate = 0.5 (50% more) }
    --@ One reward
    --@   money      amount (left out = grade salary, 0 = no money)
    --@   items      { item name = count }
    --@   moneyHours { from, to } pay money only between these hours (may cross midnight, for example 18 to 2)
    --@   itemHours  { from, to } give items only between these hours
    Rules = {
        -- unemployed = false, -- false = this job gets no paycheck

        -- police = {
        --     interval = 30,
        --     default = { money = 15000, items = { coin_online_a = 1 } },
        --     grades = {
        --         [3] = { money = 22500, items = { coin_online_a = 1 } },
        --         [6] = { money = 32500, items = { coin_online_a = 2 } },
        --         [9] = { money = 40000, items = { coin_online_a = 2 } },
        --     },
        --     bonus = {
        --         { days = { 6, 7 }, from = 18, to = 2, rate = 0.5 },
        --     },
        -- },

        -- council = {
        --     default = { money = 20000, items = { coin_online_a = 1 }, moneyHours = { from = 18, to = 2 }, itemHours = { from = 18, to = 24 } },
        -- },
    },
}
