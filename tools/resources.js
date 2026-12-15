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

function resolve(map, rel) {
    const clean = String(rel).replace(/\\/g, "/");
    const cut = clean.indexOf("/");
    const name = cut < 0 ? clean : clean.slice(0, cut);
    const dir = map.get(name);
    if (!dir) throw new Error(`unknown resource "${name}" in ${rel}`);
    return cut < 0 ? dir : path.join(dir, clean.slice(cut + 1));
}

module.exports = { resources, resolve };
