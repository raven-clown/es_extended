RavenHooks = {}

--@ Runs the functions in config/functions/config.functions.*.lua. A mistake in one of them is printed with its name
--@ and never stops the resource. A function that is not in the file (an older copy of it) counts as empty

local Hooks = RavenHooks

local function failed(name, err)
    print(("^1Config.Hooks.%s: %s^7"):format(name, tostring(err)))
end

local function find(name)
    local fn = Config and Config.Hooks and Config.Hooks[name]
    return type(fn) == "function" and fn or nil
end

--@ For Will and Can hooks: false stops the action. A second value is the key of a locale text, or a text, that says why.
--@ A hook that fails also stops it, so a rule with a mistake in it never lets everyone through
---@return boolean allowed, any why
function Hooks.allow(name, ...)
    local fn = find(name)
    if not fn then
        return true
    end
    local ok, answer, why = pcall(fn, ...)
    if not ok then
        failed(name, answer)
        return false
    end
    if answer == false then
        return false, why
    end
    return true
end

--@ For hooks that run after something happened
function Hooks.run(name, ...)
    local fn = find(name)
    if not fn then
        return
    end
    local ok, err = pcall(fn, ...)
    if not ok then
        failed(name, err)
    end
end

--@ For hooks that answer with a value. fallback is used when the hook is missing, fails or returns nil
function Hooks.ask(name, fallback, ...)
    local fn = find(name)
    if not fn then
        return fallback
    end
    local ok, answer = pcall(fn, ...)
    if not ok then
        failed(name, answer)
        return fallback
    end
    if answer == nil then
        return fallback
    end
    return answer
end

return Hooks
