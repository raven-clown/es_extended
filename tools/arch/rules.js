const fs = require("fs");
const path = require("path");

const LAYER_DIRS = ["server", "client", "lib"];
const DOMAIN_DIR = path.join("shared", "domain");
const SKIP = new Set(["node_modules", "web", "html", "tests"]);

const FRAMEWORK = [
    ["ESX", /(^|[^\w.:])ESX\s*[.:[]/],
    ["xPlayer", /(^|[^\w.:])xPlayer\s*[.:]/],
    ["MySQL", /(^|[^\w.:])MySQL\s*[.:]/],
    ["MySQL", /exports\s*(?:\.\s*|\[\s*["'])oxmysql\b/],
    ["core export", /exports\s*(?:\.\s*|\[\s*["'])(?:es_extended|raven_core)\b/],
    ["shared object event", /["']esx:getSharedObject["']/],
];

const DOMAIN = [
    ["ESX", /(^|[^\w.:])ESX\b/],
    ["xPlayer", /(^|[^\w.:])xPlayer\b/],
    ["MySQL", /(^|[^\w.:])MySQL\b/],
    ["exports", /(^|[^\w.:])exports\b/],
    ["Citizen", /(^|[^\w.:])Citizen\s*[.:]/],
];

function longBracket(text, i) {
    const m = /^\[(=*)\[/.exec(text.slice(i, i + 64));
    return m ? m[1].length : -1;
}

function lex(text) {
    const code = text.split("");
    const bare = text.split("");
    const blank = (arr, from, to) => { for (let k = from; k < to; k++) if (arr[k] !== "\n") arr[k] = " "; };
    let i = 0;
    while (i < text.length) {
        const c = text[i];
        if (c === "-" && text[i + 1] === "-") {
            const level = longBracket(text, i + 2);
            let end;
            if (level >= 0) {
                const close = text.indexOf("]" + "=".repeat(level) + "]", i + 4 + level);
                end = close < 0 ? text.length : close + level + 2;
            } else {
                const nl = text.indexOf("\n", i);
                end = nl < 0 ? text.length : nl;
            }
            blank(code, i, end);
            blank(bare, i, end);
            i = end;
        } else if (c === '"' || c === "'") {
            let j = i + 1;
            while (j < text.length && text[j] !== c && text[j] !== "\n") j += text[j] === "\\" ? 2 : 1;
            blank(bare, i + 1, Math.min(j, text.length));
            i = j + 1;
        } else if (c === "[" && longBracket(text, i) >= 0) {
            const level = longBracket(text, i);
            const close = text.indexOf("]" + "=".repeat(level) + "]", i + 2 + level);
            const end = close < 0 ? text.length : close + level + 2;
            blank(bare, i + 2 + level, close < 0 ? end : close);
            i = end;
        } else {
            i++;
        }
    }
    return { code: code.join(""), bare: bare.join("") };
}

function stripComments(text) {
    return lex(text).code;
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

function definedNames(text) {
    const names = new Set();
    for (const m of text.matchAll(/function\s+([A-Za-z_]\w*)\s*\(/g)) names.add(m[1]);
    for (const m of text.matchAll(/local\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)/g)) {
        for (const n of m[1].split(",")) names.add(n.trim());
    }
    for (const m of text.matchAll(/(?:^|[;\n])\s*([A-Za-z_]\w*)\s*=[^=]/g)) names.add(m[1]);
    for (const m of text.matchAll(/function\s*[\w.:]*\s*\(([^)]*)\)/g)) {
        for (const n of m[1].split(",")) if (n.trim() && n.trim() !== "...") names.add(n.trim());
    }
    for (const m of text.matchAll(/for\s+([\w\s,]+?)\s+(?:in|=)/g)) {
        for (const n of m[1].split(",")) names.add(n.trim());
    }
    return names;
}

function lineOf(text, index) {
    let line = 1;
    for (let k = 0; k < index; k++) if (text.charCodeAt(k) === 10) line++;
    return line;
}

function scan(text, rules) {
    const hits = [];
    for (const [label, re] of rules) {
        for (const m of text.matchAll(new RegExp(re.source, "g"))) {
            const lead = m[0].length - m[0].trimStart().length;
            const prefix = re.source.startsWith("(^|") ? m[1].length : 0;
            hits.push({ rule: label, line: lineOf(text, m.index + Math.max(lead, prefix)) });
        }
    }
    return hits;
}

function nativeCalls(text) {
    const own = definedNames(text);
    const hits = [];
    for (const m of text.matchAll(/(^|[^\w.:])([A-Z][A-Za-z0-9]*[a-z][A-Za-z0-9]*)\s*\(/g)) {
        if (!own.has(m[2])) hits.push({ rule: `native ${m[2]}`, line: lineOf(text, m.index + m[1].length) });
    }
    return hits;
}

function rootFiles(dir) {
    return fs.readdirSync(dir, { withFileTypes: true })
        .filter((e) => e.isFile() && e.name.endsWith(".lua") && e.name !== "fxmanifest.lua")
        .map((e) => path.join(dir, e.name));
}

function checkResource(dir) {
    const out = [];
    const layerFiles = [...rootFiles(dir), ...LAYER_DIRS.flatMap((sub) => walk(path.join(dir, sub), []))];
    for (const file of layerFiles) {
        const hits = scan(lex(fs.readFileSync(file, "utf8")).code, FRAMEWORK);
        if (hits.length) out.push({ kind: "layers", file: path.relative(dir, file).replace(/\\/g, "/"), hits });
    }
    for (const file of walk(path.join(dir, DOMAIN_DIR), [])) {
        const { bare } = lex(fs.readFileSync(file, "utf8"));
        const hits = [...scan(bare, DOMAIN), ...nativeCalls(bare)];
        if (hits.length) out.push({ kind: "domain", file: path.relative(dir, file).replace(/\\/g, "/"), hits });
    }
    return out;
}

module.exports = { checkResource, stripComments, lex };
