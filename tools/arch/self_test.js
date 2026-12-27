const assert = require("assert");
const fs = require("fs");
const os = require("os");
const path = require("path");

const { checkResource } = require(path.join(__dirname, "rules.js"));

function fixture(files) {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), "arch-"));
    for (const [rel, text] of Object.entries(files)) {
        fs.mkdirSync(path.dirname(path.join(dir, rel)), { recursive: true });
        fs.writeFileSync(path.join(dir, rel), text);
    }
    return dir;
}

function rules(found, file) {
    const entry = found.find((e) => e.file === file);
    return entry ? entry.hits.map((h) => h.rule) : [];
}

const cases = [];
function test(name, fn) { cases.push([name, fn]); }

test("server code may not touch the framework directly", () => {
    const dir = fixture({
        "server/main.lua": "local ESX = exports.es_extended:getSharedObject()\nlocal x = ESX.GetPlayerFromId(1)\nprint(xPlayer.getMoney())\nMySQL.query('x')\nlocal o = exports['raven_core']:getSharedObject()",
    });
    assert.deepStrictEqual(rules(checkResource(dir), "server/main.lua").sort(), ["ESX", "MySQL", "core export", "core export", "xPlayer"].sort());
});

test("config and bridge folders are free to touch the framework", () => {
    const dir = fixture({
        "config/functions/config.framework.server.lua": "Config.FrameworkGetPlayerFromId = function(id) return ESX.GetPlayerFromId(id) end",
        "bridge/alias.lua": "local ESX = exports.raven_core:getSharedObject()",
    });
    assert.deepStrictEqual(checkResource(dir), []);
});

test("comments, field names and other resources do not count", () => {
    const dir = fixture({
        "client/main.lua": "-- ESX.GetPlayerData()\n--[[ MySQL.query ]]\nlocal t = { ESX = 1 }\nlocal v = data.xPlayer.name\nexports.raven_logs:log({})",
    });
    assert.deepStrictEqual(checkResource(dir), []);
});

test("domain code may not call natives, ESX, MySQL or exports", () => {
    const dir = fixture({
        "shared/domain/rules.lua": "local function Helper(x) return x end\nlocal M = {}\nfunction M.ok(n) return Helper(n) + math.floor(n) end\nfunction M.bad() return GetGameTimer(), exports.x:y(), ESX end\nreturn M",
    });
    assert.deepStrictEqual(rules(checkResource(dir), "shared/domain/rules.lua").sort(), ["ESX", "exports", "native GetGameTimer"].sort());
});

test("tests, web and html folders are skipped", () => {
    const dir = fixture({ "server/tests/x.lua": "ESX.Foo()", "client/web/x.lua": "ESX.Foo()", "client/html/x.lua": "ESX.Foo()" });
    assert.deepStrictEqual(checkResource(dir), []);
});

const { answersExport, answersEvent } = require(path.join(__dirname, "compat.js"));

test("an export name counts as answered through the alias helper or the raw export event", () => {
    assert.strictEqual(answersExport('alias("old_keys", "ReloadVehicleKey", reload)', "old_keys:ReloadVehicleKey"), true);
    assert.strictEqual(answersExport("AddEventHandler('__cfx_export_old.status_pause', function(cb) cb(pause) end)", "old.status:pause"), true);
    assert.strictEqual(answersExport('alias("old_keys", "ToggleLockVehicle", t)', "old_keys:ReloadVehicleKey"), false);
    assert.strictEqual(answersExport("AddEventHandler('__cfx_export_oldXstatus_pause', f)", "old.status:pause"), false);
    assert.strictEqual(answersExport('myalias("old_garage", "AddVehicle", f)', "old_garage:AddVehicle"), false);
    assert.strictEqual(answersExport("TriggerEvent('__cfx_export_old_garage_AddVehicle')", "old_garage:AddVehicle"), false);
});

test("events are answered by a handler or, for fired names, by a trigger", () => {
    assert.strictEqual(answersEvent("RegisterNetEvent('old_parking:changeOwner', f)", { name: "old_parking:changeOwner", direction: "handle" }), true);
    assert.strictEqual(answersEvent("TriggerEvent('old_parking:changeOwner')", { name: "old_parking:changeOwner", direction: "handle" }), false);
    assert.strictEqual(answersEvent('TriggerClientEvent("old:setPlayerName", -1, n)', { name: "old:setPlayerName", direction: "fire" }), true);
    assert.strictEqual(answersEvent("RegisterNetEvent('old_parking:changeOwner')", { name: "old_parking:changeOwner", direction: "handle" }), false);
});

test("strings and comments are read the way Lua reads them", () => {
    const dir = fixture({
        "server/a.lua": "print(\"--\") MySQL.query('x')\nq([[SELECT 1 -- x]], MySQL.query)\n---[[ one line comment\nESX.GetPlayerFromId(1)\n--]]",
        "server/b.lua": "local r = exports.oxmysql:execute('select 1')\nlocal s = exports['oxmysql']:query('x')",
    });
    const found = checkResource(dir);
    assert.deepStrictEqual(rules(found, "server/a.lua").sort(), ["ESX", "MySQL", "MySQL"].sort());
    assert.deepStrictEqual(rules(found, "server/b.lua"), ["MySQL", "MySQL"]);
});

test("domain names defined in the file, parameters and strings are not natives, Citizen calls are", () => {
    const dir = fixture({
        "shared/domain/x.lua": "local Helper\nHelper = function(x) return x end\nlocal M = {}\nfunction M.map(t, Fn) return Fn(Helper(t)) end\nlocal s = \"Call Support(now)\"\nfunction M.bad() Citizen.Wait(0) return Citizen.InvokeNative(1) end\nreturn M",
    });
    assert.deepStrictEqual(rules(checkResource(dir), "shared/domain/x.lua"), ["Citizen", "Citizen"]);
});

test("lua files at the resource root are layer code, the manifest and adapters folder are not", () => {
    const dir = fixture({
        "fxmanifest.lua": "-- ESX.GetPlayerFromId\nfx_version 'cerulean'",
        "storage.lua": "local ESX = exports.raven_core:getSharedObject()\nMySQL.query('x')",
        "points.lua": "CreateThread(function() Wait(0) end)",
        "adapters/storage.lua": "local ESX = exports.raven_core:getSharedObject()\nMySQL.query('x')",
        "shared/domain/storage.lua": "local R = {}\nfunction R.ok(n) return math.floor(n) end\nreturn R",
    });
    const found = checkResource(dir);
    assert.deepStrictEqual(rules(found, "storage.lua").sort(), ["MySQL", "core export"].sort());
    assert.deepStrictEqual(found.map((e) => e.file), ["storage.lua"]);
});

const { missingNotes, answers } = require(path.join(__dirname, "notes.js"));
const open = (text) => missingNotes(text).filter((f) => f.missing.length).map((f) => `${f.name}: ${f.missing.join(", ")}`);

test("a function without notes says what is missing, one with all of them does not", () => {
    assert.deepStrictEqual(open("function Config.A(id, name)\n    return id\nend"), ["Config.A: id, name, return"]);
    assert.deepStrictEqual(open("--@ Something\n---@param id integer\n---@param name string\n---@return integer\nfunction Config.A(id, name)\n    return id\nend"), []);
    assert.deepStrictEqual(open("---@param id integer\n\nConfig.Hooks.B = function(id)\nend"), ["Config.Hooks.B: id"]);
});

test("leaving early, giving nil and the functions inside do not count as giving something back", () => {
    assert.deepStrictEqual(open("function Config.A()\n    if x then return end\n    if y then\n        return\n    end\n    return nil\nend"), []);
    assert.deepStrictEqual(open("function Config.A()\n    each(function(v) return v end)\nend"), []);
    assert.deepStrictEqual(open("function Config.A()\n    each(function(v) return v end)\n    return 1\nend"), ["Config.A: return"]);
});

test("values nobody uses, comments and strings are left out, functions in tables are not", () => {
    assert.deepStrictEqual(open("Config.X = {\n    take = function(_, amount)\n        local s = 'return 1'\n        -- return 1\n    end,\n}"), ["take: amount"]);
});

test("a hook whose answer is used needs a note for it, also when its own body is empty", () => {
    const wanted = answers('local ok, why = RavenHooks.allow("CanOpen", id)\nif RavenHooks.ask("Photo", nil, id) then end\nRavenHooks.run("Opened", id)\nRavenHooks.ask("Stopped")\n-- x = RavenHooks.ask("Gone")');
    assert.deepStrictEqual([...wanted], [["CanOpen", 2], ["Photo", 1]]);
    const said = (text) => missingNotes(text, wanted).flatMap((f) => f.missing);
    assert.deepStrictEqual(said("Config.Hooks.Photo = function()\nend\nConfig.Hooks.Opened = function()\nend"), ["return"]);
    assert.deepStrictEqual(said("---@return boolean|nil false refuses it\nConfig.Hooks.CanOpen = function()\n    return true\nend"), ["the second return"]);
    assert.deepStrictEqual(said("---be on its way\n---@return string|nil\nConfig.Hooks.Photo = function()\nend").length, 1);
});

const { versions } = require(path.join(__dirname, "..", "release", "versions.js"));

test("the list of versions has every resource and refuses a version without three numbers", () => {
    const core = "name 'raven_core'\nversion '3.0.0'\nraven_release '1.0.0'";
    const files = { "[core]/raven_core/fxmanifest.lua": core, "[core]/raven_core/core.lua": "", "[core]/raven_core/locale.lua": "", "[core]/raven_core/shared/x.lua": "" };
    const good = versions(fixture({ ...files, "[raven]/raven_x/fxmanifest.lua": "version '1.2.3'", "[compat]/old_logs/fxmanifest.lua": "version '9.0.0'" }));
    assert.deepStrictEqual(good, { data: { release: "1.0.0", resources: { raven_core: "3.0.0", raven_x: "1.2.3" } }, wrong: [] });
    assert.strictEqual(versions(fixture({ ...files, "[raven]/raven_x/fxmanifest.lua": "version '1.2'" })).wrong.length, 1);
});

const { deadLinks, unknownSettings, calledExports } = require(path.join(__dirname, "docs.js"));

test("a document may only link to files and headings that are there", () => {
    const text = '# One\n## My `thing` (server)\n[a](#my-thing-server) [b](#gone) [c](there.md#two) [d](there.md#gone) [e](gone.md)\n<img src="gone.webp"> `[f](code.md)`\n```\n[g](code.md)\n```\n[h](https://example.com/x)';
    const dead = deadLinks(path.join("docs", "a.md"), text, () => "# Two", (name) => /there\.md$|a\.md$/.test(name));
    assert.deepStrictEqual(dead, ["#gone", "there.md#gone", "gone.md", "gone.webp"]);
});

test("a setting or an export that does not exist is found in a document", () => {
    assert.deepStrictEqual(unknownSettings("`Config.Rob.time` and `Config.Rob.gone`", "Config.Rob = { time = 1 }"), ["Config.Rob.gone"]);
    assert.deepStrictEqual(calledExports('exports.raven_x:one(1) exports["raven_y"]:two()'), [{ resource: "raven_x", name: "one" }, { resource: "raven_y", name: "two" }]);
});

const { luaOf, pageOf, pageText } = require(path.join(__dirname, "..", "release", "tests.js"));

test("the page of results counts what the runs said, and a run without an answer is no pass", () => {
    assert.deepStrictEqual(luaOf("ok   a\n12 passed, 1 failed\n"), { passed: 12, failed: 1 });
    assert.deepStrictEqual(pageOf("# tests 3\n# pass 3\n# fail 0\n"), { passed: 3, failed: 0 });
    assert.strictEqual(luaOf("Error: it broke"), null);
    assert.strictEqual(luaOf("0 passed, 0 failed"), null);
    const rows = [{ name: "raven_x", version: "1.0.0", lua: 1200, page: 0, failed: 0, files: 2 }, { name: "raven_y", version: "2.0.0", lua: 1, page: 4, failed: 1, files: 2 }];
    const text = pageText(rows, [{ name: "Compile", what: "x", said: "ok" }], "1.0.0");
    assert.ok(text.includes("**1,205 tests passed, 1 failed**, in 4 files"));
    assert.ok(text.includes("| raven_x | 1.0.0 | 1,200 |  | 0 |"));
});

let failed = 0;
for (const [name, fn] of cases) {
    try { fn(); console.log(`ok   ${name}`); } catch (e) { failed++; console.log(`FAIL ${name}\n     ${e.message.split("\n").join("\n     ")}`); }
}
console.log(`${cases.length - failed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
