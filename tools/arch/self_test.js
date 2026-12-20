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

let failed = 0;
for (const [name, fn] of cases) {
    try { fn(); console.log(`ok   ${name}`); } catch (e) { failed++; console.log(`FAIL ${name}\n     ${e.message.split("\n").join("\n     ")}`); }
}
console.log(`${cases.length - failed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
