function Config.FrameworkNotify(text, kind)
    TriggerEvent(Config.EventRoute.notify, text, kind)
end
