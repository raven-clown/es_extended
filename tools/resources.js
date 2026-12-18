const fs = require("fs");
const path = require("path");

const SKIP = new Set(["node_modules", "web", "html", "tools"]);

function scan(folder, out, top) {
    if (!top && fs.existsSync(path.join(folder, ".git"))) return out;
    if (fs.existsSync(path.join(folder, "fxmanifest.lua"))) {
        const name = path.basename(folder);
        if (out.has(name)) throw new Error(`resource ${name} found twice: ${out.get(name)} and ${folder}`);
        out.set(name, folder);
        return out;
    }
    for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
        if (entry.isDirectory() && !SKIP.has(entry.name) && !entry.name.startsWith(".")) scan(path.join(folder, entry.name), out, false);
    }
    return out;
}

function resources(repo) {
    return scan(path.resolve(repo), new Map(), true);
}

const CORE_NAMES = ["raven_core", "es_extended"];

function isCoreRoot(dir) {
    return fs.existsSync(path.join(dir, "core.lua")) && fs.existsSync(path.join(dir, "locale.lua")) && fs.existsSync(path.join(dir, "shared"));
}

function coreDir(map) {
    for (const name of CORE_NAMES) {
        const dir = map.get(name);
        if (dir && isCoreRoot(dir)) return dir;
    }
    throw new Error(`core not found: expected a resource named ${CORE_NAMES.join(" or ")} with core.lua, locale.lua and shared/`);
}

function resolve(map, rel) {
    const clean = String(rel).replace(/\\/g, "/");
    const cut = clean.indexOf("/");
    const name = cut < 0 ? clean : clean.slice(0, cut);
    let dir = map.get(name);
    if (CORE_NAMES.includes(name) && !(dir && isCoreRoot(dir))) {
        const own = dir && (cut < 0 || fs.existsSync(path.join(dir, clean.slice(cut + 1))));
        if (!own) dir = coreDir(map);
    }
    if (!dir) throw new Error(`unknown resource "${name}" in ${rel}`);
    return cut < 0 ? dir : path.join(dir, clean.slice(cut + 1));
}

module.exports = { resources, resolve, coreDir, isCoreRoot, CORE_NAMES };
