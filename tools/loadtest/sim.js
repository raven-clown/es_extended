const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { performance } = require("perf_hooks");
const mysql = require("mysql2/promise");
const { LuaFactory } = require("wasmoon");

const { resources } = require(path.join(__dirname, "..", "resources.js"));

const ROOT = path.resolve(process.env.ESX_ROOT || resources(path.join(__dirname, "..", "..")).get("es_extended"));
const PORT = Number(process.env.DB_PORT || 3399);
const HERE = __dirname;

const options = { db: "sim_dev", players: 200, duration: 60, ramp: 20, session: 300, save: 2, cheaters: 1, tick: 10, accounts: 150000, seed: 7, label: "run", fresh: 2, sample: 0 };

for (let i = 2; i < process.argv.length; i += 2) {
    const key = process.argv[i].replace(/^--/, "");

    options[key] = isNaN(Number(process.argv[i + 1])) ? process.argv[i + 1] : Number(process.argv[i + 1]);
}

function joaat(text) {
    let hash = 0;

    for (const byte of Buffer.from(text.toLowerCase())) {
        hash = (hash + byte) >>> 0;
        hash = (hash + (hash << 10)) >>> 0;
        hash = (hash ^ (hash >>> 6)) >>> 0;
    }

    hash = (hash + (hash << 3)) >>> 0;
    hash = (hash ^ (hash >>> 11)) >>> 0;
    hash = (hash + (hash << 15)) >>> 0;

    return hash | 0;
}

function preprocess(source) {
    return source
        .split("\n")
        .map((line) => {
            line = line.replace(/^(\s*)([A-Za-z_][\w.\[\]"']*)\s*(\+|-|\*|\/|\.\.)=\s*(.+?)\s*$/, (match, indent, target, operator, value) => `${indent}${target} = ${target} ${operator} (${value})`);
            if (line.includes("?.")) {
                line = line
                    .split(/("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')/)
                    .map((part, i) => (i % 2 ? part : part.replace(/([A-Za-z_][\w.]*(?:\[[^\]]*\]|\([^()]*\))?)\?\.([A-Za-z_]\w*)/g, (match, object, field) => `__safe(${object}, "${field}")`)))
                    .join("");
            }

            if (line.includes("`")) {
                let output = "";
                let quote = null;

                for (let i = 0; i < line.length; i++) {
                    const char = line[i];

                    if (quote) {
                        output += char;

                        if (char === "\\") {
                            output += line[++i] ?? "";
                        } else if (char === quote) {
                            quote = null;
                        }
                    } else if (char === '"' || char === "'") {
                        quote = char;
                        output += char;
                    } else if (char === "`") {
                        const end = line.indexOf("`", i + 1);

                        if (end === -1) {
                            output += char;
                        } else {
                            output += `(${joaat(line.slice(i + 1, end))})`;
                            i = end;
                        }
                    } else {
                        output += char;
                    }
                }

                line = output;
            }

            return line;
        })
        .join("\n");
}

const fileCache = new Map();

function readFile(relative) {
    if (fileCache.has(relative)) {
        return fileCache.get(relative);
    }

    const full = relative.startsWith("sim:") ? path.join(HERE, relative.slice(4)) : path.join(ROOT, relative);
    let content = "@@missing@@";

    if (fs.existsSync(full)) {
        content = fs.readFileSync(full, "utf8").replace(/^\uFEFF/, "");

        if (full.endsWith(".lua") && !relative.startsWith("sim:")) {
            content = preprocess(content);
        }
    }

    fileCache.set(relative, content);

    return content;
}

function listDir(full) {
    if (!fs.existsSync(full)) {
        return "@@missing@@";
    }

    return fs.readdirSync(full).sort().join("\n");
}

function manifestScripts(block) {
    const manifest = fs.readFileSync(path.join(ROOT, "fxmanifest.lua"), "utf8");
    const body = manifest.match(new RegExp(block + "\\s*\\{([\\s\\S]*?)\\}"))[1];
    const files = [];

    for (const match of body.matchAll(/'([^']+)'/g)) {
        const entry = match[1];

        if (entry.startsWith("@")) {
            continue;
        }

        if (entry.includes("*")) {
            const folder = path.dirname(entry);

            for (const name of fs.readdirSync(path.join(ROOT, folder)).sort()) {
                if (name.endsWith(".lua")) {
                    files.push(`${folder}/${name}`);
                }
            }
        } else {
            files.push(entry);
        }
    }

    return files;
}

const sqlStats = new Map();
const tickSamples = [];
let luaMs = 0;
let sqlInFlight = 0;
let sqlPeak = 0;
let startedAt = 0;

function shapeOf(query) {
    return query.replace(/\s+/g, " ").trim().slice(0, 78);
}

function plain(value) {
    if (value instanceof Date) {
        return value.getTime();
    }

    if (Buffer.isBuffer(value)) {
        return value.toString("utf8");
    }

    return value;
}

function plainRows(rows) {
    if (!Array.isArray(rows)) {
        return { affectedRows: rows.affectedRows, insertId: rows.insertId, changedRows: rows.changedRows };
    }

    for (const row of rows) {
        for (const key in row) {
            row[key] = plain(row[key]);
        }
    }

    return rows;
}

function shape(kind, rows) {
    switch (kind) {
        case "scalar":
            return Array.isArray(rows) && rows[0] ? Object.values(rows[0])[0] : null;
        case "single":
            return Array.isArray(rows) ? rows[0] ?? null : null;
        case "update":
            return rows.affectedRows ?? null;
        case "insert":
            return rows.insertId ?? null;
        case "prepare":
            if (!Array.isArray(rows)) {
                return /^\s*insert/i.test(rows.sql || "") ? rows.insertId : rows.affectedRows;
            }

            if (!rows[0]) {
                return null;
            }

            return Object.keys(rows[0]).length === 1 ? Object.values(rows[0])[0] : rows[0];
        default:
            return rows;
    }
}

async function main() {
    const root = await mysql.createConnection({ host: "127.0.0.1", port: PORT, user: "root" });

    await root.query(`CREATE DATABASE IF NOT EXISTS \`${options.db}\``);
    await root.end();

    const pool = mysql.createPool({ host: "127.0.0.1", port: PORT, user: "root", database: options.db, connectionLimit: 10, charset: "utf8mb4" });
    const lua = await new LuaFactory().createEngine();
    let sqlDone;

    const timeline = [];

    function windowAt() {
        const slot = Math.floor((performance.now() - startedAt) / 15000);

        return (timeline[slot] ||= { t: slot * 15, login_n: 0, login_ms: 0, login_max: 0, save_n: 0, save_ms: 0, save_max: 0, tick_ms: 0, tick_max: 0, ticks: 0, ticks_over_50: 0 });
    }

    function finish(id, ok, payload, started, key) {
        const elapsed = performance.now() - started;
        let entry = sqlStats.get(key);

        if (!entry) {
            entry = { count: 0, total: 0, max: 0, samples: [], errors: 0 };
            sqlStats.set(key, entry);
        }

        entry.count++;
        entry.total += elapsed;
        entry.max = Math.max(entry.max, elapsed);

        if (entry.samples.length < 20000) {
            entry.samples.push(elapsed);
        } else {
            entry.samples[Math.floor(Math.random() * 20000)] = elapsed;
        }

        if (!ok) {
            entry.errors++;
        }

        const window = windowAt();

        if (key.startsWith("SELECT * FROM users")) {
            window.login_n++;
            window.login_ms += elapsed;
            window.login_max = Math.max(window.login_max, elapsed);
        } else if (key.startsWith("UPDATE `users` SET `accounts`")) {
            window.save_n++;
            window.save_ms += elapsed;
            window.save_max = Math.max(window.save_max, elapsed);
        }

        sqlInFlight--;

        const before = performance.now();

        sqlDone(id, ok, payload, Math.floor(before - startedAt));
        luaMs += performance.now() - before;
    }

    async function transaction(queries) {
        const connection = await pool.getConnection();

        try {
            await connection.beginTransaction();

            for (const entry of queries) {
                if (Array.isArray(entry)) {
                    await connection.query(entry[0], entry[1] || []);
                } else {
                    await connection.query(entry.query, entry.values || entry.parameters || []);
                }
            }

            await connection.commit();

            return true;
        } catch (error) {
            await connection.rollback();

            return false;
        } finally {
            connection.release();
        }
    }

    let cut = false;
    let cutDropped = 0;
    let verifyResult = "";

    lua.global.set("__sql_cut", () => {
        cut = true;
    });

    lua.global.set("__sql_verify_result", () => verifyResult);

    lua.global.set("__sql_verify", (snapshotJson, cutAt) => {
        const snapshot = JSON.parse(snapshotJson);

        (async () => {
            while (sqlInFlight > 0) {
                await new Promise((resolve) => setTimeout(resolve, 50));
            }

            const direct = mysql.createPool({ host: "127.0.0.1", port: PORT, user: "root", database: options.db, connectionLimit: 4 });
            const byId = new Map(snapshot.map((entry) => [entry.identifier, entry]));
            const ids = [...byId.keys()];
            const result = { players: ids.length, lost: 0, moneyLost: 0, moneyGained: 0, itemsDifferent: 0, jobDifferent: 0, missingRows: 0, ages: [], samples: [], queriesDroppedAtCut: cutDropped };

            for (let i = 0; i < ids.length; i += 500) {
                const [rows] = await direct.query("SELECT identifier, accounts, inventory, job, job_grade FROM users WHERE identifier IN (?)", [ids.slice(i, i + 500)]);
                const seen = new Set();

                for (const row of rows) {
                    const memory = byId.get(row.identifier);
                    const accounts = JSON.parse(row.accounts || "{}");
                    const inventory = JSON.parse(row.inventory || "{}");
                    let different = false;

                    seen.add(row.identifier);

                    for (const [name, money] of Object.entries(memory.accounts)) {
                        const saved = accounts[name] ?? 0;

                        if (saved !== money) {
                            different = true;

                            if (money > saved) {
                                result.moneyLost += money - saved;
                            } else {
                                result.moneyGained += saved - money;
                            }
                        }
                    }

                    const names = new Set([...Object.keys(memory.inventory), ...Object.keys(inventory)]);

                    for (const name of names) {
                        if ((memory.inventory[name] ?? 0) !== (inventory[name] ?? 0)) {
                            different = true;
                            result.itemsDifferent++;
                        }
                    }

                    if (row.job !== memory.job || row.job_grade !== memory.grade) {
                        different = true;
                        result.jobDifferent++;
                    }

                    if (different) {
                        result.lost++;

                        if (memory.dirtySince !== null && memory.dirtySince !== undefined) {
                            result.ages.push(cutAt - memory.dirtySince);
                        }

                        if (result.samples.length < 8) {
                            result.samples.push(`${memory.online ? "online" : "left"} dirty ${memory.dirtySince == null ? "?" : ((cutAt - memory.dirtySince) / 1000).toFixed(1) + " s"}`);
                        }
                    }
                }

                for (const id of ids.slice(i, i + 500)) {
                    if (!seen.has(id)) {
                        result.missingRows++;
                    }
                }
            }

            await direct.end();

            const ages = result.ages.sort((a, b) => a - b);

            result.lostAgeP50_s = ages.length ? +(ages[Math.floor(ages.length / 2)] / 1000).toFixed(1) : 0;
            result.lostAgeP95_s = ages.length ? +(ages[Math.min(ages.length - 1, Math.floor(ages.length * 0.95))] / 1000).toFixed(1) : 0;
            result.lostAgeMax_s = ages.length ? +(ages[ages.length - 1] / 1000).toFixed(1) : 0;
            result.lostPct = +((result.lost / Math.max(1, result.players)) * 100).toFixed(2);
            delete result.ages;
            verifyResult = JSON.stringify(result);
        })().catch((error) => {
            verifyResult = JSON.stringify({ error: error.message });
        });
    });

    function sqlSend(id, kind, query, parametersJson) {
        if (cut) {
            cutDropped++;
            return;
        }

        const started = performance.now();
        const parameters = JSON.parse(parametersJson);
        let work;
        let key;

        sqlInFlight++;
        sqlPeak = Math.max(sqlPeak, sqlInFlight);

        if (kind === "transaction") {
            key = "TRANSACTION";
            work = transaction(JSON.parse(query));
        } else {
            key = shapeOf(query);
            work = (kind === "prepare" || kind === "rawExecute" ? pool.execute(query, parameters) : pool.query(query, parameters)).then(([rows]) => shape(kind, plainRows(rows)));
        }

        work.then(
            (result) => finish(id, true, JSON.stringify(result ?? null), started, key),
            (error) => finish(id, false, `${error.message} | ${shapeOf(query)}`, started, key)
        );
    }

    lua.global.set("__sql_send", sqlSend);
    lua.global.set("__read_file", readFile);
    lua.global.set("__list_dir", listDir);
    lua.global.set("__root", ROOT);
    lua.global.set("__license", (index) => "license:" + crypto.createHash("sha1").update("player-" + index).digest("hex"));
    lua.global.set("__options", JSON.stringify(options));
    lua.global.set("__stdout", (text) => process.stdout.write(text + "\n"));

    await lua.doString('local chunk = assert(load(__read_file("sim:host.lua"), "@host.lua")) chunk()');

    sqlDone = lua.global.get("__sql_done");

    const loadScript = lua.global.get("__load_script");
    const tick = lua.global.get("__tick");

    startedAt = performance.now();

    for (const file of manifestScripts("shared_scripts")) {
        loadScript(file);
    }

    await lua.doString(readFile("sim:overrides.lua"));

    for (const file of manifestScripts("server_scripts")) {
        loadScript(file);

        if (file === "config/server/database.lua") {
            await lua.doString(readFile("sim:overrides.lua"));
        }
    }

    await lua.doString('local chunk = assert(load(__read_file("sim:driver.lua"), "@driver.lua")) chunk()');
    lua.global.get("__mysql_ready")();

    const poll = lua.global.get("__sim_poll");
    const memory = lua.global.get("__sim_memory");
    const memorySamples = [];
    let lastPoll = 0;
    let lastTickEnd = performance.now();
    let lateTicks = 0;

    await new Promise((resolve) => {
        function frame() {
            const begin = performance.now();

            if (begin - lastTickEnd > options.tick * 3) {
                lateTicks++;
            }

            tick(Math.floor(begin - startedAt));

            const elapsed = performance.now() - begin;

            luaMs += elapsed;
            tickSamples.push(elapsed);

            const window = windowAt();

            window.ticks++;
            window.tick_ms += elapsed;
            window.tick_max = Math.max(window.tick_max, elapsed);

            if (elapsed > 50) {
                window.ticks_over_50++;
            }
            lastTickEnd = performance.now();

            if (begin - lastPoll > 1000) {
                lastPoll = begin;
                memorySamples.push(memory());

                const status = poll();

                if (status !== "") {
                    return resolve(status);
                }
            }

            if (elapsed >= options.tick) {
                setImmediate(frame);
            } else {
                setTimeout(frame, options.tick - elapsed);
            }
        }

        frame();
    }).then(async (status) => {
        const wall = performance.now() - startedAt;
        const report = JSON.parse(status);
        const sorted = Float64Array.from(tickSamples).sort();
        const at = (list, p) => list[Math.min(list.length - 1, Math.floor((list.length * p) / 100))] || 0;

        report.runtime = {
            wall_s: +(wall / 1000).toFixed(1),
            lua_cpu_s: +(luaMs / 1000).toFixed(1),
            lua_share_pct: +((luaMs / wall) * 100).toFixed(1),
            ticks: sorted.length,
            tick_p50_ms: +at(sorted, 50).toFixed(2),
            tick_p95_ms: +at(sorted, 95).toFixed(2),
            tick_p99_ms: +at(sorted, 99).toFixed(2),
            tick_max_ms: +sorted[sorted.length - 1].toFixed(1),
            ticks_over_16ms: sorted.filter((v) => v > 16).length,
            ticks_over_50ms: sorted.filter((v) => v > 50).length,
            ticks_over_200ms: sorted.filter((v) => v > 200).length,
            lua_memory_mb_start: +(memorySamples[0] / 1024).toFixed(1),
            lua_memory_mb_peak: +(Math.max(...memorySamples) / 1024).toFixed(1),
            lua_memory_mb_end: +(memorySamples[memorySamples.length - 1] / 1024).toFixed(1),
            sql_in_flight_peak: sqlPeak,
        };

        report.sql = [...sqlStats.entries()]
            .map(([query, entry]) => {
                const samples = Float64Array.from(entry.samples).sort();

                return { query, count: entry.count, per_sec: +(entry.count / (wall / 1000)).toFixed(1), mean_ms: +(entry.total / entry.count).toFixed(2), p95_ms: +at(samples, 95).toFixed(2), p99_ms: +at(samples, 99).toFixed(2), max_ms: +entry.max.toFixed(1), errors: entry.errors };
            })
            .sort((a, b) => b.count - a.count);

        report.timeline = timeline.filter(Boolean).map((w) => ({
            t: w.t,
            logins: w.login_n,
            login_mean_ms: +(w.login_ms / Math.max(1, w.login_n)).toFixed(1),
            login_max_ms: +w.login_max.toFixed(0),
            saves: w.save_n,
            save_mean_ms: +(w.save_ms / Math.max(1, w.save_n)).toFixed(1),
            save_max_ms: +w.save_max.toFixed(0),
            tick_mean_ms: +(w.tick_ms / Math.max(1, w.ticks)).toFixed(2),
            tick_max_ms: +w.tick_max.toFixed(0),
            ticks_over_50: w.ticks_over_50,
        }));

        fs.writeFileSync(path.join(HERE, `report_${options.label}.json`), JSON.stringify(report, null, 1));

        console.log(`\n=== ${options.label}: ${options.players} players, ${options.duration} s, db ${options.db} ===`);
        console.log("runtime", report.runtime);
        console.log("population", report.population);
        console.log("activity", report.activity);
        console.table(report.sql.slice(0, 16));
        console.table(report.outgoing.slice(0, 22));
        console.log("state bags", report.stateBags);
        console.log("flags on cheaters", report.flags.cheaters);
        console.log("flags on legit players", report.flags.legit);
        console.log("cheat outcomes", report.cheats);
        console.log("integrity", report.integrity);
        console.log("counters", report.counters);
        console.log("core output", report.prints.slice(0, 25));
        console.log("lua errors", report.errorTotal, report.errors.slice(0, 12));

        await pool.end();
        process.exit(0);
    });
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
