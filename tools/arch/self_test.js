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
    assert.strictEqual(answersExport('alias("nc_vehiclekey", "ReloadVehicleKey", reload)', "nc_vehiclekey:ReloadVehicleKey"), true);
    assert.strictEqual(answersExport("AddEventHandler('__cfx_export_errorism.status_pause', function(cb) cb(pause) end)", "errorism.status:pause"), true);
    assert.strictEqual(answersExport('alias("nc_vehiclekey", "ToggleLockVehicle", t)', "nc_vehiclekey:ReloadVehicleKey"), false);
    assert.strictEqual(answersExport("AddEventHandler('__cfx_export_errorismXstatus_pause', f)", "errorism.status:pause"), false);
});

test("events are answered by a handler or, for fired names, by a trigger", () => {
    assert.strictEqual(answersEvent("RegisterNetEvent('bt_parking:changeOwner', f)", { name: "bt_parking:changeOwner", direction: "handle" }), true);
    assert.strictEqual(answersEvent("TriggerEvent('bt_parking:changeOwner')", { name: "bt_parking:changeOwner", direction: "handle" }), false);
    assert.strictEqual(answersEvent('TriggerClientEvent("nc:setPlayerName", -1, n)', { name: "nc:setPlayerName", direction: "fire" }), true);
});

let failed = 0;
for (const [name, fn] of cases) {
    try { fn(); console.log(`ok   ${name}`); } catch (e) { failed++; console.log(`FAIL ${name}\n     ${e.message.split("\n").join("\n     ")}`); }
}
console.log(`${cases.length - failed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
