const fs = require("fs");
const path = require("path");
const { LuaFactory } = require("wasmoon");

const ROOT = path.resolve(process.env.ESX_ROOT || path.join(__dirname, "..", "..", "[core]", "es_extended"));
const source = fs.readFileSync(path.join(__dirname, "sim.js"), "utf8").replace(/\r\n/g, "\n");
const joaat = new Function(source.match(/function joaat[\s\S]*?\n}\n/)[0] + "; return joaat;")();
const preprocess = new Function("joaat", source.match(/function preprocess[\s\S]*?\n}\n/)[0] + "; return preprocess;")(joaat);

function walk(folder, out) {
    for (const name of fs.readdirSync(folder)) {
        const full = path.join(folder, name);

        if (fs.statSync(full).isDirectory()) {
            if (name !== "node_modules") walk(full, out);
        } else if (name.endsWith(".lua")) {
            out.push(full);
        }
    }

    return out;
}

(async () => {
    const lua = await new LuaFactory().createEngine();
    const isCoreRoot = fs.existsSync(path.join(ROOT, "locale.lua")) && fs.existsSync(path.join(ROOT, "shared"));
    const files = isCoreRoot
        ? [...walk(path.join(ROOT, "server"), []), ...walk(path.join(ROOT, "shared"), []), ...walk(path.join(ROOT, "config"), []), path.join(ROOT, "locale.lua"), path.join(__dirname, "host.lua"), path.join(__dirname, "driver.lua"), path.join(__dirname, "overrides.lua")]
        : walk(ROOT, []);
    const RAVEN = path.join(__dirname, "..", "..", "[raven]");
    if (isCoreRoot && !process.env.ESX_ROOT && fs.existsSync(RAVEN)) {
        files.push(...walk(RAVEN, []).filter((file) => !/[\\/](web|html)[\\/]/.test(path.relative(RAVEN, file))));
    }
    let failed = 0;

    lua.global.set("__report", (file, message) => {
        failed++;
        console.log(`${file}: ${message}`);
    });

    for (const file of files) {
        const text = fs.readFileSync(file, "utf8").replace(/^\uFEFF/, "");

        const isCore = path.resolve(file).startsWith(path.resolve(ROOT)) && !path.resolve(file).startsWith(path.resolve(__dirname));

        lua.global.set("__source", isCore ? preprocess(text) : text);
        lua.global.set("__name", path.relative(ROOT, file));
        await lua.doString('local chunk, err = load(__source, "@" .. __name) if not chunk then __report(__name, err) end');
    }

    console.log(`${files.length} files compiled, ${failed} failed`);
    lua.global.close();
})();
