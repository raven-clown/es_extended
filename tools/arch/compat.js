const fs = require("fs");
const path = require("path");

const { resources } = require(path.join(__dirname, "..", "resources.js"));
const { stripComments } = require(path.join(__dirname, "rules.js"));

const REPO = path.resolve(__dirname, "..", "..");
const NAMES = JSON.parse(fs.readFileSync(path.join(__dirname, "compat-names.json"), "utf8"));
const strict = process.argv.includes("--strict");
const all = process.argv.includes("--all");

function walk(folder, out) {
    for (const entry of fs.readdirSync(folder, { withFileTypes: true })) {
        const full = path.join(folder, entry.name);
        if (entry.isDirectory()) {
            if (!["node_modules", "web", "html", "tests"].includes(entry.name) && !entry.name.startsWith(".")) walk(full, out);
        } else if (entry.name.endsWith(".lua")) {
            out.push(full);
        }
    }
    return out;
}

function quoted(text) {
    return `["']${text.replace(/[.+*?^$()[\]{}|\\]/g, "\\$&")}["']`;
}

function answersExport(source, name) {
    const [res, exp] = name.split(":");
    const viaHelper = new RegExp(`(?:^|[^\\w.:])alias\\s*\\(\\s*${quoted(res)}\\s*,\\s*${quoted(exp)}\\s*,`);
    const viaEvent = new RegExp(`AddEventHandler\\s*\\(\\s*${quoted(`__cfx_export_${res}_${exp}`)}\\s*,`);
    return viaHelper.test(source) || viaEvent.test(source);
}

function answersEvent(source, entry) {
    const name = quoted(entry.name);
    const re = entry.direction === "fire"
        ? new RegExp(`Trigger(?:Latent)?(?:Client)?Event\\s*\\(\\s*${name}`)
        : new RegExp(`(?:RegisterNetEvent|AddEventHandler|RegisterServerEvent)\\s*\\(\\s*${name}\\s*,`);
    return re.test(source);
}

module.exports = { answersExport, answersEvent };
if (require.main !== module) return;

const source = [...resources(REPO).values()].flatMap((dir) => walk(dir, [])).map((file) => stripComments(fs.readFileSync(file, "utf8"))).join("\n");

const wanted = NAMES.exports.filter((e) => all || e.use === "called");
const missing = [];
let answered = 0;

for (const e of wanted) {
    if (answersExport(source, e.name)) answered++;
    else missing.push(`export ${e.name} (${e.side})`);
}
for (const e of NAMES.events) {
    if (answersEvent(source, e)) answered++;
    else missing.push(`event ${e.name} (${e.direction})`);
}

const total = wanted.length + NAMES.events.length;
if (strict || process.argv.includes("--list")) for (const line of missing) console.log(`not answered: ${line}`);
console.log(`${answered}/${total} compatibility names answered${all ? "" : " (called only, --all adds documented ones)"}`);
process.exit(strict && missing.length ? 1 : 0);
