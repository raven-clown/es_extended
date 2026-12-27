// Writes the list of versions that raven_core compares with at the start of a server.
//   node tools/release/versions.js [file]     prints it without a file
const fs = require("fs");
const path = require("path");

const { resources, coreDir } = require(path.join(__dirname, "..", "resources.js"));

const REPO = path.resolve(__dirname, "..", "..");

function field(dir, name) {
    const text = fs.readFileSync(path.join(dir, "fxmanifest.lua"), "utf8");
    return (new RegExp(`^${name}\\s*\\(?['"]([^'"]+)['"]`, "m").exec(text) || [])[1];
}

function versions(repo) {
    const found = resources(repo);
    const list = {};
    const wrong = [];
    for (const [name, dir] of [...found].sort(([a], [b]) => a.localeCompare(b))) {
        // They carry the name of another script, a server that runs that one would be told about an update
        if (path.relative(repo, dir).startsWith("[compat]")) continue;
        const version = field(dir, "version");
        if (/^\d+\.\d+\.\d+$/.test(version || "")) list[name] = version;
        else wrong.push(`${name} has the version ${version}, it needs three numbers`);
    }
    const release = field(coreDir(found), "raven_release");
    if (!/^\d+\.\d+\.\d+$/.test(release || "")) wrong.push(`raven_release of the core is ${release}, it needs three numbers`);
    return { data: { release, resources: list }, wrong };
}

module.exports = { versions, field };

if (require.main === module) {
    const { data, wrong } = versions(REPO);
    for (const line of wrong) console.error(line);
    if (wrong.length) process.exit(1);
    const text = JSON.stringify(data, null, 4) + "\n";
    if (process.argv[2]) fs.writeFileSync(process.argv[2], text);
    else process.stdout.write(text);
}
