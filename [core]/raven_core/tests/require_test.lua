local files = {}
local reads = {}

local function raise(_, msg)
    error(msg, 0)
end

ESX = {
    Trace = raise,
    Table = {
        Wipe = function(t)
            for k in pairs(t) do
                t[k] = nil
            end
            return t
        end,
    },
}

exports = { raven_core = { getSharedObject = function() return ESX end } }
GetCurrentResourceName = function() return "host" end
IsDuplicityVersion = function() return true end
GetResourceState = function() return "missing" end
LoadResourceFile = function(resource, file)
    reads[#reads + 1] = resource .. "/" .. file
    local owned = files[resource]
    return owned and owned[file]
end
json = { decode = function(text) return { decoded = text } end }

local function put(resource, file, text)
    files[resource] = files[resource] or {}
    files[resource][file] = text
end

local function fails(fn, ...)
    local ok, err = pcall(fn, ...)
    eq(ok, false, "call should fail")
    return tostring(err)
end

local function has(text, part)
    eq(text:find(part, 1, true) ~= nil, true, ("%q in %q"):format(part, text))
end

local function run(chunkName, code, ...)
    return assert(load(code, chunkName))(...)
end

local function quiet(fn)
    local traced = {}
    ESX.Trace = function(kind, msg) traced[#traced + 1] = { kind, msg } end
    local ok, a, b = pcall(fn, traced)
    ESX.Trace = raise
    if not ok then error(a, 0) end
    return traced, a, b
end

load_module("raven_core/core.lua")

test("loader_replaces_the_global_require", function()
    eq(require, ESX.require)
    eq(package.path, "./?.lua;./?/init.lua")
    eq(type(package.preload), "table")
    eq(type(package.searchers), "table")
    eq(#package.searchers, 3)
end)

test("dotted_remote_name_resolves_to_a_nested_file", function()
    put("res", "a/b.lua", "return { name = 'ab' }")
    eq(ESX.require("@res.a.b").name, "ab")
end)

test("nested_folder_module_gets_a_resource_chunk_name", function()
    put("res", "dir/mod.lua", "return debug.getinfo(1, 'S').source")
    eq(ESX.require("@res.dir.mod"), "@@res/dir/mod.lua")
end)

test("init_lua_is_the_fallback_for_a_folder", function()
    put("res", "pkg/init.lua", "return 'from init'")
    eq(ESX.require("@res.pkg"), "from init")
end)

test("a_module_returning_nil_is_cached_as_true", function()
    put("res", "empty.lua", "local unused = 1")
    eq(ESX.require("@res.empty"), true)
    eq(package.loaded["@res.empty"], true)
    put("res", "falsy.lua", "return false")
    eq(ESX.require("@res.falsy"), false)
    eq(ESX.require("@res.falsy"), false)
end)

test("a_second_require_returns_the_same_table_without_reading_again", function()
    put("res", "shared.lua", "return {}")
    local first = ESX.require("@res.shared")
    local before = #reads
    local second = ESX.require("@res.shared")
    eq(rawequal(first, second), true)
    eq(#reads, before)
end)

test("a_circular_require_raises", function()
    put("res", "loop/a.lua", "return require('@res.loop.b')")
    put("res", "loop/b.lua", "return require('@res.loop.a')")
    local err = fails(ESX.require, "@res.loop.a")
    eq(err, "^1circular-dependency occurred when loading module '@res.loop.a'^0")
end)

test("package_loaded_shows_a_module_while_it_loads", function()
    put("res", "peek.lua", "return package.loaded['@res.peek']")
    eq(ESX.require("@res.peek"), "__loading")
end)

test("package_preload_wins_over_the_file", function()
    put("res", "pre.lua", "return 'file'")
    package.preload["@res.pre"] = function() return "preloaded" end
    eq(ESX.require("@res.pre"), "preloaded")
    package.preload["@res.prevalue"] = { tag = "value" }
    eq(ESX.require("@res.prevalue").tag, "value")
end)

test("writing_to_package_loaded_has_no_effect", function()
    package.loaded["@res.forced"] = "forced"
    eq(package.loaded["@res.forced"], nil)
    eq(getmetatable(package.loaded), false)
    put("res", "forced.lua", "return 'real'")
    eq(ESX.require("@res.forced"), "real")
end)

test("esx_load_runs_every_time_and_does_not_cache", function()
    put("res", "counter.lua", "counted = (counted or 0) + 1 return counted")
    eq(ESX.load("@res.counter"), 1)
    eq(ESX.load("@res.counter"), 2)
    eq(package.loaded["@res.counter"], nil)
end)

test("esx_load_uses_the_given_environment", function()
    put("res", "envfile.lua", "return value")
    eq(ESX.load("@res.envfile", { value = 5 }), 5)
end)

test("esx_load_reports_missing_files_and_bad_paths", function()
    eq(fails(ESX.load, "@res.none"), "file '@res.none' not found\n\tno file '@res/none.lua'\n\tno file '@res/none/init.lua'")
    eq(fails(ESX.load, nil), "file path must be a string (received 'nil')")
end)

test("esx_load_json_decodes_a_dotted_path", function()
    put("res", "data/cfg.json", "{\"a\":1}")
    eq(ESX.loadJson("@res.data.cfg"), { decoded = "{\"a\":1}" })
end)

test("esx_load_json_errors_when_the_file_is_missing", function()
    eq(fails(ESX.loadJson, "@res.data.nope"), "json file '@res.data.nope' not found\n\tno file '@res/data/nope.json'")
    eq(fails(ESX.loadJson, 5), "file path must be a string (received '5')")
end)

test("not_found_error_lists_every_path_tried", function()
    local err = fails(ESX.require, "@res.ghost")
    eq(err:sub(1, #"Failed to require module '@res.ghost':\n\t"), "Failed to require module '@res.ghost':\n\t")
    has(err, "\n\tno field package.preload['@res.ghost']\n\tno file '@res/ghost.lua'\n\tno file '@res/ghost/init.lua'")
end)

test("require_rejects_non_string_names", function()
    eq(fails(ESX.require, 5), "module name must be a string (received '5')")
end)

test("binary_chunks_are_refused", function()
    put("res", "bin.lua", string.dump(function() return 1 end))
    has(fails(ESX.require, "@res.bin"), "binary")
end)

test("package_path_templates_are_read_at_call_time", function()
    put("res", "txt/note.txt", "return 'txt'")
    local saved = package.path
    package.path = "./?.txt"
    local ok, value = pcall(ESX.require, "@res.txt.note")
    package.path = saved
    eq(ok, true, tostring(value))
    eq(value, "txt")
end)

test("searchpath_returns_the_file_or_every_miss", function()
    put("res", "x/y.lua", "return 1")
    eq(package.searchpath("@res.x.y", "./?.lua;./?/init.lua"), "x/y.lua")
    local found, misses = package.searchpath("@res.x.z", "./?.lua;./?/init.lua")
    eq(found, nil)
    eq(misses, "no file '@res/x/z.lua'\n\tno file '@res/x/z/init.lua'")
end)

test("plain_names_without_an_outside_caller_use_the_current_resource", function()
    put("host", "plain.lua", "return 'host plain'")
    eq(ESX.require("plain"), "host plain")
    put("host", "nested/deep.lua", "return 'host deep'")
    eq(ESX.require("nested.deep"), "host deep")
end)

test("plain_names_resolve_against_the_calling_resource", function()
    put("other", "util.lua", "return 'other util'")
    put("host", "util.lua", "return 'host util'")
    eq(run("@@other/main.lua", "local v = require('util') return v"), "other util")
end)

test("core_frames_are_skipped_when_finding_the_caller", function()
    put("other", "helped.lua", "return 'other helped'")
    put("raven_core", "helped.lua", "return 'core helped'")
    local helper = run("@@raven_core/helper.lua", "return function() local v = require('helped') return v end")
    eq(run("@@other/caller.lua", "local f = ... local v = f() return v", helper), "other helped")
end)

test("esx_load_resolves_against_the_calling_resource", function()
    put("other", "once.lua", "return 'other once'")
    put("host", "once.lua", "return 'host once'")
    eq(run("@@other/main.lua", "local v = ESX.load('once') return v"), "other once")
end)

test("esx_load_json_resolves_two_frames_above_its_caller", function()
    put("other", "cfg.json", "other")
    put("third", "cfg.json", "third")
    put("host", "cfg.json", "host")
    local reader = run("@@third/reader.lua", "return function() local v = ESX.loadJson('cfg') return v end")
    eq(run("@@other/caller.lua", "local f = ... local v = f() return v", reader), { decoded = "other" })
    eq(run("@@third/direct.lua", "local v = ESX.loadJson('cfg') return v"), { decoded = "host" })
end)

test("searchpath_resolves_two_frames_above_its_caller", function()
    put("other", "sp.lua", "return 1")
    local finder = run("@@third/finder.lua", "return function() local f, e = package.searchpath('sp', package.path) return f, e end")
    local found = run("@@other/caller.lua", "local f = ... local a, b = f() return a, b", finder)
    eq(found, "sp.lua")
end)

test("the_file_searcher_resolves_against_its_direct_caller", function()
    put("other", "direct.lua", "return 'other direct'")
    local loader = run("@@other/main.lua", "local f = package.searchers[3]('direct') return f")
    eq(type(loader), "function")
    eq(loader(), "other direct")
end)

test("after_a_traced_failure_the_name_stays_marked_as_loading", function()
    local traced, first = quiet(function() return ESX.require("@res.lost") end)
    eq(first, nil)
    eq(#traced, 1)
    eq(traced[1][1], "error")
    has(traced[1][2], "Failed to require module '@res.lost'")
    local again, second = quiet(function() return ESX.require("@res.lost") end)
    eq(second, "__loading")
    eq(again[1][2], "^1circular-dependency occurred when loading module '@res.lost'^0")
end)

test("traced_load_failures_return_nothing", function()
    local traced, value = quiet(function() return ESX.load("@res.absent") end)
    eq(value, nil)
    eq(#traced, 1)
    local jsonTraced, decoded = quiet(function() return ESX.loadJson("@res.absent") end)
    eq(decoded, nil)
    eq(jsonTraced[1][2], "json file '@res.absent' not found\n\tno file '@res/absent.json'")
end)

test("loader_is_left_alone_when_ox_lib_is_present", function()
    local sentinel = function() return "native" end
    local savedPackage = package
    require = sentinel
    GetResourceState = function() return "started" end
    load_module("raven_core/core.lua")
    eq(require, sentinel)
    eq(package, savedPackage)
end)
