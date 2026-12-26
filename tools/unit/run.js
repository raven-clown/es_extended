const fs = require("fs");
const path = require("path");
const { LuaFactory } = require(path.join(__dirname, "..", "loadtest", "node_modules", "wasmoon"));

const { resources, resolve, CORE_NAMES } = require(path.join(__dirname, "..", "resources.js"));

const REPO = path.resolve(__dirname, "..", "..");
const RESOURCES = resources(REPO);

function locate(rel) {
    const name = String(rel).replace(/\\/g, "/").split("/")[0];
    if (RESOURCES.has(name) || CORE_NAMES.includes(name)) return resolve(RESOURCES, rel);
    if (name.startsWith("[")) throw new Error(`load by resource name, not folder: ${rel}`);
    const full = path.join(REPO, rel);
    if (!fs.existsSync(full)) throw new Error(`unknown resource "${name}" and no repo file ${rel}`);
    return full;
}

function findTests(folder, out) {
    for (const name of fs.readdirSync(folder)) {
        if (name === "node_modules" || name === "web" || name === "html") continue;
        const full = path.join(folder, name);
        if (fs.statSync(full).isDirectory()) findTests(full, out);
        else if (name.endsWith("_test.lua") && path.basename(folder) === "tests") out.push(full);
    }
    return out;
}

const PRELUDE = `
local results = { passed = 0, failed = 0 }
__results = results

local function same(a, b, seen)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    seen = seen or {}
    if seen[a] == b then return true end
    seen[a] = b
    for k, v in pairs(a) do
        if not same(v, b[k], seen) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

local function show(v, depth)
    depth = depth or 0
    if type(v) ~= "table" then return type(v) == "string" and string.format("%q", v) or tostring(v) end
    if depth > 3 then return "{...}" end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(x, y) return tostring(x) < tostring(y) end)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = tostring(k) .. "=" .. show(v[k], depth + 1) end
    return "{" .. table.concat(parts, ", ") .. "}"
end

function eq(actual, expected, msg)
    if not same(actual, expected) then
        error((msg and (msg .. ": ") or "") .. "expected " .. show(expected) .. ", got " .. show(actual), 2)
    end
end

function test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        results.passed = results.passed + 1
        print("ok   " .. name)
    else
        results.failed = results.failed + 1
        print("FAIL " .. name .. ": " .. tostring(err))
    end
end

function load_module(rel)
    local code = __read(rel)
    local fn, err = load(code, "@" .. rel)
    if not fn then error(err, 2) end
    return fn()
end

--@ Stands in for console.lua of raven_core, which console_test.lua loads itself: "error save: could not save bread"
local function say(category)
    return function(part, text, ...)
        print(("%s %s: %s"):format(category, tostring(part), select("#", ...) > 0 and text:format(...) or text))
    end
end

Console = setmetatable({
    loaded = function() end,
    isSlow = function() return false end,
    time = function(ms) return ("%d ms"):format(ms) end,
    reply = function(text, ...) print(select("#", ...) > 0 and text:format(...) or text) end,
    write = function(category, part, _, text) say(category)(part, text) end,
    each = function(category, ...) say(category)(...) end,
    config = { Secret = {} },
}, {
    __index = function(_, name)
        for _, category in ipairs({ "cheat", "error", "warning", "start", "join", "save", "staff", "info" }) do
            if category == name then
                return say(category)
            end
        end
    end,
})
`;

(async () => {
    const files = process.argv.length > 2 ? process.argv.slice(2).map((f) => path.resolve(f)) : [...RESOURCES.values()].reduce((out, dir) => findTests(dir, out), []);
    let passed = 0;
    let failed = 0;

    for (const file of files) {
        const factory = new LuaFactory();
        const lua = await factory.createEngine();
        const luaModule = await factory.getLuaModule();
        lua.global.set("print", (s) => console.log(s));
        lua.global.set("__mkdir", (dir) => {
            const FS = luaModule.module.FS;
            let current = "";
            for (const part of String(dir).split("/").filter(Boolean)) {
                current += "/" + part;
                try {
                    FS.mkdir(current);
                } catch (e) {
                    try {
                        FS.stat(current);
                    } catch (missing) {
                        return false;
                    }
                }
            }
            return true;
        });
        lua.global.set("__read", (rel) => fs.readFileSync(locate(rel), "utf8"));
        lua.global.set("__list", (rel) => fs.readdirSync(locate(rel)).filter((name) => name.endsWith(".lua")).sort().join("\n"));
        await lua.doString(PRELUDE);
        console.log("# " + path.relative(REPO, file));
        try {
            await lua.doString(fs.readFileSync(file, "utf8"));
        } catch (e) {
            console.log("FAIL " + path.relative(REPO, file) + ": " + e.message);
            failed++;
        }
        const r = lua.global.get("__results");
        passed += r.passed;
        failed += r.failed;
        lua.global.close();
    }

    console.log(`${passed} passed, ${failed} failed`);
    const nothingFound = process.argv.length === 2 && passed + failed === 0;
    process.exit(failed > 0 || nothingFound ? 1 : 0);
})().catch((e) => {
    console.error(e);
    process.exit(1);
});
