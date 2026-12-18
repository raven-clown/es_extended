local handlers = {}
local exported = {}
AddEventHandler = function(name, fn) handlers[name] = fn end
exports = function(name, fn) exported[name] = fn end
IsDuplicityVersion = function() return true end
local invoking
GetInvokingResource = function() return invoking end

load_module("raven_core/shared/main.lua")
ESX.Players = { [1] = {} }
ESX.GetPlayerFromId = function() end

test("old_export_name_answers_the_shared_object", function()
    local fn
    handlers["__cfx_export_es_extended_getSharedObject"](function(f) fn = f end)
    eq(fn, exported.getSharedObject)
    invoking = "old_script"
    local obj = fn()
    eq(type(obj.GetPlayerFromId), "function")
    eq(obj.Players, nil)
end)

local LOADERS = {
    ["es_extended/imports.lua"] = "core.lua",
    ["es_extended/locale.lua"] = "locale.lua",
    ["es_extended/client/modules/wrapper.lua"] = "client/modules/wrapper.lua",
}

test("loaders_point_at_core_files", function()
    for loader, target in pairs(LOADERS) do
        local code = __read(loader)
        local file, chunk = code:match('LoadResourceFile%("raven_core", "([^"]+)"%), "([^"]+)"')
        eq(file, target, loader)
        eq(chunk, "@@raven_core/" .. target, loader)
        assert(#__read("raven_core/" .. target) > 0, target)
    end
end)

test("nui_files_match_the_core", function()
    for _, rel in ipairs({ "html/js/wrapper.js", "locale.js" }) do
        eq(__read("es_extended/" .. rel), __read("raven_core/" .. rel), rel)
    end
end)
