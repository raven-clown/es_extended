const fs = require("fs");
const path = require("path");

const LAYER_DIRS = ["server", "client", "lib"];
const DOMAIN_DIR = path.join("shared", "domain");
const SKIP = new Set(["node_modules", "web", "html", "tests"]);

const FRAMEWORK = [
    ["ESX", /(^|[^\w.:])ESX\s*[.:[]/],
    ["xPlayer", /(^|[^\w.:])xPlayer\s*[.:]/],
    ["MySQL", /(^|[^\w.:])MySQL\s*[.:]/],
    ["core export", /exports\s*(\.\s*|\[\s*["'])(es_extended|raven_core)\b/],
    ["shared object event", /["']esx:getSharedObject["']/],
];

const DOMAIN = [
    ["ESX", /(^|[^\w.:])ESX\b/],
    ["xPlayer", /(^|[^\w.:])xPlayer\b/],
    ["MySQL", /(^|[^\w.:])MySQL\b/],
    ["exports", /(^|[^\w.:])exports\b/],
];

function stripComments(text) {
    return text
        .replace(/--\[(=*)\[[\s\S]*?\]\1\]/g, (m) => m.replace(/[^\n]/g, " "))
        .replace(/--[^\n]*/g, "");
}

function walk(folder, out) {
    if (!fs.existsSync(folder)) return out;
    for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
        const full = path.join(folder, entry.name);
        if (entry.isDirectory()) {
            if (!SKIP.has(entry.name) && !entry.name.startsWith(".")) walk(full, out);
        } else if (entry.name.endsWith(".lua")) {
            out.push(full);
        }
    }
    return out;
}

function localNames(text) {
    const names = new Set();
    for (const m of text.matchAll(/function\s+([A-Za-z_][\w]*)\s*\(/g)) names.add(m[1]);
    for (const m of text.matchAll(/local\s+([A-Za-z_][\w]*(?:\s*,\s*[A-Za-z_][\w]*)*)\s*=/g)) {
        for (const n of m[1].split(",")) names.add(n.trim());
    }
    return names;
}

function lineOf(text, index) {
    return text.slice(0, index).split("\n").length;
}

function scan(text, rules) {
    const hits = [];
    for (const [label, re] of rules) {
        const global = new RegExp(re.source, "g");
        for (const m of text.matchAll(global)) hits.push({ rule: label, line: lineOf(text, m.index + (m[1] ? m[1].length : 0)) });
    }
    return hits;
}

function nativeCalls(text) {
    const own = localNames(text);
    const hits = [];
    for (const m of text.matchAll(/(^|[^\w.:])([A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*)\s*\(/g)) {
        if (!own.has(m[2])) hits.push({ rule: `native ${m[2]}`, line: lineOf(text, m.index + m[1].length) });
    }
    return hits;
}

function checkResource(dir) {
    const out = [];
    for (const sub of LAYER_DIRS) {
        for (const file of walk(path.join(dir, sub), [])) {
            const text = stripComments(fs.readFileSync(file, "utf8"));
            const hits = scan(text, FRAMEWORK);
            if (hits.length) out.push({ kind: "layers", file: path.relative(dir, file).replace(/\\/g, "/"), hits });
        }
    }
    for (const file of walk(path.join(dir, DOMAIN_DIR), [])) {
        const text = stripComments(fs.readFileSync(file, "utf8"));
        const hits = [...scan(text, DOMAIN), ...nativeCalls(text)];
        if (hits.length) out.push({ kind: "domain", file: path.relative(dir, file).replace(/\\/g, "/"), hits });
    }
    return out;
}

module.exports = { checkResource, stripComments };
