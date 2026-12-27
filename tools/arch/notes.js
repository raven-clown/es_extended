const fs = require("fs");
const path = require("path");

const { resources, isCoreRoot } = require(path.join(__dirname, "..", "resources.js"));
const { lex } = require(path.join(__dirname, "rules.js"));

const HEADS = [
    /^[ \t]*function\s+([\w.:]+)\s*\(([^)]*)\)/gm,
    /^[ \t]*([\w.]+(?:\[[^\]\n]*\])?)\s*=\s*function\s*\(([^)]*)\)/gm,
];

// The text of a function up to its own end, with the functions inside it taken out
function bodyOf(bare, from) {
    const word = /\b(function|if|do|repeat|end|until)\b/g;
    word.lastIndex = from;
    let depth = 1;
    let inner = null;
    let out = "";
    let last = from;
    for (let m = word.exec(bare); m; m = word.exec(bare)) {
        if (m[1] === "end" || m[1] === "until") {
            depth--;
            if (inner !== null && depth === inner) {
                inner = null;
                last = m.index;
            }
            if (depth === 0) return out + bare.slice(last, m.index);
        } else {
            if (m[1] === "function" && inner === null) {
                inner = depth;
                out += bare.slice(last, m.index);
            }
            depth++;
        }
    }
    return out;
}

function notesAbove(lines, line) {
    const notes = [];
    for (let i = line - 1; i >= 0 && /^\s*--/.test(lines[i]); i--) notes.unshift(lines[i].trim());
    return notes;
}

/** What the notes above the functions of a config file leave out: every value a function gets, and what it gives back */
function missingNotes(text) {
    const { bare } = lex(text);
    const lines = text.split("\n");
    const found = [];
    for (const head of HEADS) {
        head.lastIndex = 0;
        for (let m = head.exec(bare); m; m = head.exec(bare)) {
            const line = bare.slice(0, m.index + m[0].search(/\S/)).split("\n").length;
            const notes = notesAbove(lines, line - 1);
            const named = new Set(notes.map((n) => (/^---@param\s+([\w.]+)/.exec(n) || [])[1]));
            const missing = m[2].split(",").map((p) => p.trim()).filter((p) => p && !p.startsWith("_") && !named.has(p));
            const gives = /\breturn\s+(?!nil\s*(?:end|$|\n)|(?:end|else|elseif|until)\b)[^\s;]/.test(bodyOf(bare, m.index + m[0].length));
            if (gives && !notes.some((n) => n.startsWith("---@return"))) missing.push("return");
            found.push({ name: m[1], line, missing });
        }
    }
    return found.sort((a, b) => a.line - b.line);
}

function filesOf(dir) {
    const folder = path.join(dir, "config", "functions");
    return fs.existsSync(folder) ? fs.readdirSync(folder).filter((f) => f.endsWith(".lua")).sort().map((f) => path.join(folder, f)) : [];
}

module.exports = { missingNotes };

if (require.main === module) {
    const repo = path.resolve(__dirname, "..", "..");
    const only = process.argv[2];
    let functions = 0;
    let open = 0;
    for (const [name, dir] of [...resources(repo)].sort(([a], [b]) => a.localeCompare(b))) {
        if (isCoreRoot(dir) || (only && only !== name)) continue;
        for (const file of filesOf(dir)) {
            for (const one of missingNotes(fs.readFileSync(file, "utf8").replace(/\r\n/g, "\n"))) {
                functions++;
                if (!one.missing.length) continue;
                open++;
                console.log(`${name}/config/functions/${path.basename(file)}:${one.line} ${one.name}: no note for ${one.missing.join(", ")}`);
            }
        }
    }
    console.log(`${functions} functions checked, ${open} with something missing`);
    process.exit(open ? 1 : 0);
}
