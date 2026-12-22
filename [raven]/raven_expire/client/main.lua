local notice = RavenNotice.new(Config.Locale, Config.FrameworkLabel)

RegisterNetEvent("raven_expire:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)
