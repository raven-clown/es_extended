// Runs every test and every check of the repo and writes what came out as a page.
//   node tools/release/tests.js [file] [processes]     docs/tests.md and 6 without them
const fs = require("fs");
const os = require("os");
const path = require("path");
const { spawn } = require("child_process");

const { resources, coreDir } = require(path.join(__dirname, "..", "resources.js"));
const { field } = require("./versions.js");

const REPO = path.resolve(__dirname, "..", "..");
const RUNNER = path.join("tools", "unit", "run.js");

function run(args) {
    return new Promise((done) => {
        const child = spawn(process.execPath, args, { cwd: REPO });
        let text = "";
        child.stdout.on("data", (part) => (text += part));
        child.stderr.on("data", (part) => (text += part));
        child.on("close", (code) => done({ code, text }));
    });
}

function find(dir, wanted, out = []) {
    if (!fs.existsSync(dir)) return out;
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
        const full = path.join(dir, entry.name);
        if (entry.isDirectory()) find(full, wanted, out);
        else if (wanted.test(entry.name)) out.push(full);
    }
    return out;
}

// A file without a single test is broken, not passed
function counted(passed, failed) {
    const got = { passed: Number(passed || 0), failed: Number(failed || 0) };
    return got.passed + got.failed ? got : null;
}

function luaOf(text) {
    const [, passed, failed] = /(\d+) passed, (\d+) failed\s*$/.exec(text.trim()) || [];
    return counted(passed, failed);
}

function pageOf(text) {
    const [, passed] = /^(?:#|ℹ) pass (\d+)/m.exec(text) || [];
    const [, failed] = /^(?:#|ℹ) fail (\d+)/m.exec(text) || [];
    return counted(passed, failed);
}

function pageText(rows, checks, release) {
    const sum = (key) => rows.reduce((all, row) => all + row[key], 0);
    const n = (value) => value.toLocaleString("en-US");
    const total = sum("lua") + sum("page");
    const failed = sum("failed");
    const lines = [
        "# Test results",
        "",
        `Release ${release}. **${n(total)} tests passed, ${n(failed)} failed**, in ${n(sum("files"))} files. The page is written by \`node tools/release/tests.js\`, the same tests run for every pull request.`,
        "",
        "## Checks of the whole repo",
        "",
        "| Check | What it looks at | Result |",
        "|---|---|---|",
        ...checks.map((check) => `| ${check.name} | ${check.what} | ${check.said} |`),
        "",
        "## Tests of each resource",
        "",
        "Rules and server code run in a real Lua 5.4 with the natives of the game replaced by small stand-ins. Page tests are the rules of a window, run in Node.",
        "",
        "| Resource | Version | Lua | Page | Failed |",
        "|---|---|---:|---:|---:|",
        ...rows.map((row) => `| ${row.name} | ${row.version} | ${n(row.lua)} | ${row.page ? n(row.page) : ""} | ${n(row.failed)} |`),
        `| **All** | | **${n(sum("lua"))}** | **${n(sum("page"))}** | **${n(failed)}** |`,
        "",
        "## What these tests do not cover",
        "",
        "Nothing here starts the game. Animations, props, sounds and how a window feels are checked by hand. Numbers measured with many players are in [benchmarks](../%5Bcore%5D/raven_core/docs/benchmarks.md).",
        "",
    ];
    return lines.join("\n");
}

async function main(target, width) {
    const found = resources(REPO);
    const rows = new Map();
    const broken = [];
    const jobs = [];
    for (const [name, dir] of [...found].sort(([a], [b]) => a.localeCompare(b))) {
        const row = { name, version: field(dir, "version"), lua: 0, page: 0, failed: 0, files: 0 };
        const add = (file, args, read, key) =>
            jobs.push(async () => {
                const { code, text } = await run(args);
                const got = read(text);
                row.files++;
                row[key] += got ? got.passed : 0;
                row.failed += got ? got.failed : 1;
                if (code !== 0 || !got || got.failed) {
                    broken.push(`${path.relative(REPO, file)}\n${text.split("\n").filter((line) => /FAIL|not ok|Error/.test(line)).join("\n")}`);
                    if (got && !got.failed) row.failed++;
                }
            });
        for (const file of find(path.join(dir, "tests"), /_test\.lua$/)) add(file, [RUNNER, file], luaOf, "lua");
        for (const file of find(path.join(dir, "web", "tests"), /\.test\.mjs$/)) add(file, [file], pageOf, "page");
        rows.set(name, row);
    }

    const checks = [
        ["Compile", "Every Lua file loads", ["tools/loadtest/compile_check.js"]],
        ["Architecture", "Rules without natives, one place for the framework and the database, no calls around it", ["tools/arch/check.js"]],
        ["Notes for owners", "Every function in `config/functions` says what it gets and gives back", ["tools/arch/notes.js"]],
        ["Documents", "No dead link, and no setting, file or export that does not exist", ["tools/arch/docs.js"]],
        ["The checks themselves", "Each check finds a mistake that was put in on purpose", ["tools/arch/self_test.js"]],
    ].map(([name, what, args]) => ({ name, what, args, said: "" }));
    for (const check of checks) {
        jobs.push(async () => {
            const { code, text } = await run(check.args);
            check.said = text.trim().split("\n").pop().trim();
            if (code !== 0) broken.push(`${check.name}\n${text}`);
        });
    }

    let at = 0;
    const worker = async () => {
        while (at < jobs.length) await jobs[at++]();
    };
    await Promise.all(Array.from({ length: width }, worker));

    const tested = [...rows.values()].filter((row) => row.files > 0);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    fs.writeFileSync(target, pageText(tested, checks, field(coreDir(found), "raven_release")));
    for (const text of broken) console.log(`FAILED ${text}`);
    console.log(`${jobs.length} runs, ${broken.length} with a failure, written to ${path.relative(REPO, target)}`);
    return broken.length;
}

module.exports = { luaOf, pageOf, pageText };

if (require.main === module) {
    const target = path.resolve(process.argv[2] || path.join(REPO, "docs", "tests.md"));
    const width = Number(process.argv[3]) || Math.max(2, Math.min(6, os.cpus().length));
    main(target, width).then((failures) => process.exit(failures ? 1 : 0));
}
