const fs = require("fs");
const path = require("path");

const { resources, isCoreRoot, CORE_NAMES } = require(path.join(__dirname, "..", "resources.js"));
const { checkResource } = require(path.join(__dirname, "rules.js"));

const REPO = path.resolve(__dirname, "..", "..");
const ALLOWLIST = path.join(__dirname, "allowlist.json");
const write = process.argv.includes("--write");
const init = process.argv.includes("--init");
const verbose = process.argv.includes("--verbose");

const allow = fs.existsSync(ALLOWLIST) ? JSON.parse(fs.readFileSync(ALLOWLIST, "utf8")) : {};
const next = {};
const problems = [];
let checked = 0;
let allowed = 0;

const RESOURCES = resources(REPO);

for (const [name, dir] of [...RESOURCES].sort(([a], [b]) => a.localeCompare(b))) {
    if (isCoreRoot(dir) || CORE_NAMES.includes(name)) continue;
    checked++;
    const found = checkResource(dir);
    const listed = new Set(allow[name] || []);
    const seen = new Set();

    for (const entry of found) {
        const key = `${entry.kind}:${entry.file}`;
        seen.add(key);
        (next[name] = next[name] || []).push(key);
        if (listed.has(key)) {
            allowed++;
            if (verbose) console.log(`allowed ${name}/${entry.file}: ${entry.hits.length} hits`);
            continue;
        }
        const first = entry.hits.slice(0, 3).map((h) => `${h.rule} line ${h.line}`).join(", ");
        problems.push(`${name}/${entry.file} (${entry.kind}): ${first}${entry.hits.length > 3 ? ` and ${entry.hits.length - 3} more` : ""}`);
    }

    for (const key of listed) {
        if (!seen.has(key)) problems.push(`${name}: allowlist entry ${key} is clean or gone, remove it from tools/arch/allowlist.json`);
    }
}

for (const name of Object.keys(allow)) {
    if (!RESOURCES.has(name)) problems.push(`allowlist names ${name}, which is not a resource`);
    else if (CORE_NAMES.includes(name) || isCoreRoot(RESOURCES.get(name))) problems.push(`allowlist names ${name}, which is the core or its forwarder and is never checked`);
}

if (write || init) {
    const out = {};
    for (const [name, keys] of Object.entries(next)) {
        const kept = init ? keys : keys.filter((key) => (allow[name] || []).includes(key));
        if (kept.length) out[name] = kept.sort();
    }
    fs.writeFileSync(ALLOWLIST, JSON.stringify(out, null, 4) + "\n");
    const added = problems.filter((p) => !p.includes("allowlist")).length;
    console.log(`wrote ${Object.values(out).flat().length} entries to tools/arch/allowlist.json${!init && added ? `, ${added} new violations were not added, fix them` : ""}`);
    process.exit(!init && added ? 1 : 0);
}

for (const line of problems) console.log(line);
console.log(`${checked} resources checked, ${allowed} allowlisted files, ${problems.length} problems`);
process.exit(problems.length ? 1 : 0);
