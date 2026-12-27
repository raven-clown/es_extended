// Finds what the documents say and the code does not have: links, files, settings and exports.
//   node tools/arch/docs.js [--all]     --all also lists exports that no document names
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const { resources, coreDir, CORE_NAMES } = require(path.join(__dirname, "..", "resources.js"));

const REPO = path.resolve(__dirname, "..", "..");
const OLD = /CHANGELOG\.md$|CREDITS\.md$/;

function walk(dir, wanted, out = []) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
        if (["node_modules", "web", "html", "tests"].includes(entry.name)) continue;
        const full = path.join(dir, entry.name);
        if (entry.isDirectory()) walk(full, wanted, out);
        else if (wanted.test(entry.name)) out.push(full);
    }
    return out;
}

const slug = (title) =>
    title
        .replace(/\[([^\]]*)\]\([^)]*\)/g, "$1")
        .replace(/[`*]/g, "")
        .trim()
        .toLowerCase()
        .replace(/[^\p{L}\p{N}\s_-]/gu, "")
        .replace(/\s/g, "-");

function anchorsOf(text) {
    const plain = text.replace(/^```[\s\S]*?^```/gm, "");
    const seen = new Map();
    const out = new Set([...plain.matchAll(/\bid="([^"]+)"/g)].map((m) => m[1]));
    for (const [, title] of plain.matchAll(/^#{1,6}\s+(.+?)\s*$/gm)) {
        const name = slug(title);
        const count = seen.get(name) || 0;
        seen.set(name, count + 1);
        out.add(count ? `${name}-${count}` : name);
    }
    return out;
}

/** Links and pictures of a document that lead nowhere */
function deadLinks(file, text, read = (name) => fs.readFileSync(name, "utf8"), there = fs.existsSync) {
    const plain = text.replace(/^```[\s\S]*?^```/gm, "").replace(/`[^`\n]*`/g, "");
    const found = [...plain.matchAll(/\]\(\s*<?([^)\s>]+)[^)\n]*\)/g), ...plain.matchAll(/\b(?:src|srcset|href)="([^"]+)"/g)].map((m) => m[1]);
    const dead = [];
    for (const link of new Set(found)) {
        if (/^(https?:|mailto:|nui:)/.test(link)) continue;
        const [where, anchor] = link.split("#");
        const target = where ? path.join(path.dirname(file), decodeURIComponent(where)) : file;
        if (!there(target)) dead.push(link);
        else if (anchor && target.endsWith(".md") && !anchorsOf(target === file ? text : read(target)).has(anchor)) dead.push(link);
    }
    return dead;
}

/** Settings a document names that its resource does not have */
function unknownSettings(text, code) {
    const wrong = [];
    for (const [whole, names] of text.matchAll(/\bConfig\.((?:\w+\.)*\w+)/g)) {
        const parts = names.split(".");
        const known = new RegExp(`\\bConfig\\.${parts[0]}\\b`).test(code) && parts.every((part) => /^\d+$/.test(part) || new RegExp(`\\b${part}\\b`).test(code));
        if (!known) wrong.push(whole);
    }
    return [...new Set(wrong)];
}

const EXPORT = /\bexports\.(\w+)[:.](\w+)|\bexports\[\s*["']([^"']+)["']\s*\][:.](\w+)/g;

function calledExports(text) {
    return [...text.matchAll(EXPORT)].map((m) => ({ resource: m[1] || m[3], name: m[2] || m[4] }));
}

/** Exports a document calls that no script has, codeOf gives the code of a script or nothing for one of somebody else */
function missingExports(text, codeOf) {
    const missing = [];
    for (const { resource, name } of calledExports(text)) {
        const own = codeOf(resource);
        if (own === undefined ? /^raven_/.test(resource) : !new RegExp(`["']${name}["']|\\b${name}\\s*=`).test(own)) missing.push(`${resource} has no export ${name}`);
    }
    return [...new Set(missing)];
}

function check(all) {
    const found = resources(REPO);
    const code = new Map();
    for (const [name, dir] of found) code.set(name, walk(dir, /\.(lua|js|sql)$/).map((file) => fs.readFileSync(file, "utf8")).join("\n"));
    const core = path.basename(coreDir(found));
    const list = execFileSync("git", ["ls-files", "--cached", "--others", "--exclude-standard", "*.md"], { cwd: REPO, encoding: "utf8" });
    const files = list.split("\n").filter(Boolean);
    const problems = [];

    for (const rel of files) {
        const file = path.join(REPO, rel);
        if (!fs.existsSync(file)) continue;
        const text = fs.readFileSync(file, "utf8");
        for (const link of deadLinks(file, text)) problems.push(`${rel}: the link ${link} leads nowhere`);
        if (OLD.test(rel)) continue;

        const owner = [...found].find(([, dir]) => file.startsWith(dir + path.sep));
        for (const missing of missingExports(text, (name) => code.get(CORE_NAMES.includes(name) ? core : name))) problems.push(`${rel}: ${missing}`);
        if (!owner) {
            for (const setting of unknownSettings(text, [...code.values()].join("\n"))) problems.push(`${rel}: ${setting} is not in any config`);
            continue;
        }
        const [name, dir] = owner;
        const others = [...text.matchAll(/\braven_\w+/g)].map((m) => code.get(m[0]) || "").join("\n");
        for (const setting of unknownSettings(text, code.get(name) + others)) problems.push(`${rel}: ${setting} is not in the config`);
        for (const [, where] of text.matchAll(/`((?:config|client|server|shared|locales|data|migrations|lib)\/[\w./-]+\.\w+)`/g)) {
            const near = [dir, path.join(dir, "config"), ...found.values()].some((base) => fs.existsSync(path.join(base, where)));
            if (!near) problems.push(`${rel}: there is no file ${where}`);
        }
        if (all && rel.endsWith("/README.md") && path.dirname(file) === dir) {
            const told = files.filter((other) => path.join(REPO, other).startsWith(dir + path.sep) && !OLD.test(other)).map((other) => fs.readFileSync(path.join(REPO, other), "utf8")).join("\n");
            for (const [, exported] of code.get(name).matchAll(/\bexports\(\s*["'](\w+)["']/g)) {
                if (!new RegExp(`\\b${exported}\\b`).test(told)) problems.push(`${rel}: the export ${exported} is not explained`);
            }
        }
    }
    return { files: files.length, problems };
}

module.exports = { deadLinks, unknownSettings, calledExports, missingExports, anchorsOf };

if (require.main === module) {
    const { files, problems } = check(process.argv.includes("--all"));
    for (const problem of problems) console.log(problem);
    console.log(`${files} documents checked, ${problems.length} problems`);
    process.exit(problems.length || !files ? 1 : 0);
}
