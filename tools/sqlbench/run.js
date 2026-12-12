const { rng, int, identifier, connect, summarize, nowMs, timed, ITEMS, JOBS, makeSkin } = require("./lib");

const [database, label, only] = process.argv.slice(2);
const ONLINE = 2000;
const TOTAL = Number(process.env.TOTAL || 150000);
const REPEAT = Number(process.env.REPEAT || 3);
const SAVE_COLUMNS = ["accounts", "job", "job_grade", "group", "position", "inventory", "loadout", "metadata"];
const SAVE_QUERY = "UPDATE `users` SET `accounts` = ?, `job` = ?, `job_grade` = ?, `group` = ?, `position` = ?, `inventory` = ?, `loadout` = ?, `metadata` = ? WHERE `identifier` = ?";
const LOAD_QUERY = "SELECT * FROM users WHERE identifier = ?";
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const results = [];

function median(runs) {
    return runs.sort((a, b) => a.wall_ms - b.wall_ms)[Math.floor(runs.length / 2)];
}

async function repeat(name, fn) {
    const runs = [];

    for (let i = 0; i < REPEAT; i++) {
        runs.push(await fn(i));
    }

    const row = median(runs);

    row.scenario = name;
    results.push(row);
}

function mutate(player, rnd) {
    const next = Object.assign({}, player);
    const position = JSON.parse(player.position);
    const metadata = JSON.parse(player.metadata);

    position.x = Math.round((position.x + rnd() * 400 - 200) * 100) / 100;
    position.y = Math.round((position.y + rnd() * 400 - 200) * 100) / 100;
    next.position = JSON.stringify(position);

    metadata.health = int(rnd, 100, 200);
    metadata.lastPlaytime += 600;
    metadata.lastSeen += 600;
    metadata.status.hunger = Math.max(0, Math.round((metadata.status.hunger - 3) * 1000) / 1000);
    metadata.status.thirst = Math.max(0, Math.round((metadata.status.thirst - 4) * 1000) / 1000);
    next.metadata = JSON.stringify(metadata);

    if (rnd() < 0.4) {
        const accounts = JSON.parse(player.accounts);

        accounts.money += int(rnd, -5000, 5000);
        accounts.bank += int(rnd, -20000, 20000);
        next.accounts = JSON.stringify(accounts);
    }

    if (rnd() < 0.3) {
        const inventory = JSON.parse(player.inventory);

        inventory[ITEMS[int(rnd, 0, ITEMS.length - 1)].name] = int(rnd, 1, 250);
        next.inventory = JSON.stringify(inventory);
    }

    if (rnd() < 0.1) {
        const loadout = JSON.parse(player.loadout);

        for (const name of Object.keys(loadout)) {
            loadout[name].ammo = int(rnd, 0, 250);
        }

        next.loadout = JSON.stringify(loadout);
    }

    return next;
}

async function saveAll(pool, players, rnd, options) {
    const samples = [];
    const work = [];
    const started = nowMs();

    for (let first = 0; first < players.length; first += options.batch) {
        const batch = players.slice(first, first + options.batch);

        if (options.mode === "tx") {
            work.push((async () => {
                const begin = nowMs();
                const connection = await pool.getConnection();

                try {
                    await connection.beginTransaction();

                    for (const player of batch) {
                        const next = mutate(player, rnd);

                        await connection.execute(SAVE_QUERY, SAVE_COLUMNS.map((c) => next[c]).concat(next.identifier));
                        Object.assign(player, next);
                    }

                    await connection.commit();
                } finally {
                    connection.release();
                }

                for (let i = 0; i < batch.length; i++) {
                    samples.push(nowMs() - begin);
                }
            })());
        } else {
            for (const player of batch) {
                const next = mutate(player, rnd);

                if (options.mode === "changed") {
                    const changed = SAVE_COLUMNS.filter((c) => next[c] !== player[c]);
                    const sql = "UPDATE `users` SET " + changed.map((c) => "`" + c + "` = ?").join(", ") + " WHERE `identifier` = ?";

                    work.push(timed(samples, () => pool.execute(sql, changed.map((c) => next[c]).concat(next.identifier))));
                } else {
                    work.push(timed(samples, () => pool.execute(SAVE_QUERY, SAVE_COLUMNS.map((c) => next[c]).concat(next.identifier))));
                }

                Object.assign(player, next);
            }
        }

        if (options.interval > 0 && first + options.batch < players.length) {
            await sleep(options.interval);
        }
    }

    await Promise.all(work);

    return summarize("", samples, nowMs() - started);
}

async function loginStorm(pool, ids, mode, spreadMs) {
    const samples = [];
    const started = nowMs();
    const work = [];

    for (let i = 0; i < ids.length; i++) {
        work.push(timed(samples, async () => {
            if (mode === "two") {
                await pool.query("SELECT 1 FROM users WHERE identifier = ?", [ids[i]]);
            }

            const [rows] = await pool.execute(LOAD_QUERY, [ids[i]]);

            if (rows.length !== 1) {
                throw new Error("missing row " + ids[i]);
            }

            JSON.parse(rows[0].inventory);
        }));

        if (spreadMs > 0 && i % 10 === 9) {
            await sleep(spreadMs);
        }
    }

    await Promise.all(work);

    return summarize("", samples, nowMs() - started);
}

async function serial(pool, count, fn) {
    const samples = [];
    const started = nowMs();

    for (let i = 0; i < count; i++) {
        await timed(samples, () => fn(i));
    }

    return summarize("", samples, nowMs() - started);
}

async function concurrent(pool, count, fn) {
    const samples = [];
    const started = nowMs();
    const work = [];

    for (let i = 0; i < count; i++) {
        work.push(timed(samples, () => fn(i)));
    }

    await Promise.all(work);

    return summarize("", samples, nowMs() - started);
}

async function main() {
    const pool = connect(database);
    const rnd = rng(77);
    const picked = new Set();

    while (picked.size < ONLINE) {
        picked.add(int(rnd, 0, TOTAL - 1));
    }

    const ids = [...picked].map(identifier);
    const [rows] = await pool.query("SELECT * FROM users WHERE identifier IN (?)", [ids]);
    const players = rows.map((row) => Object.assign({}, row));
    const [vehicleTable] = await pool.query("SHOW TABLES LIKE 'owned_vehicles'");
    const want = (name) => !only || only.split(",").some((part) => name.startsWith(part));

    if (players.length !== ONLINE) {
        throw new Error("expected " + ONLINE + " rows, got " + players.length);
    }

    await loginStorm(pool, ids, "two", 0);

    if (want("startup")) {
        await repeat("startup: items + jobs + grades", () => serial(pool, 20, async () => {
            await pool.query("SELECT name, label, weight, `limit` FROM items");
            await pool.query("SELECT * FROM jobs");
            await pool.query("SELECT * FROM job_grades");
        }));
    }

    if (want("login")) {
        await repeat("login x2000 at once, 2 queries (current)", () => loginStorm(pool, ids, "two", 0));
        await repeat("login x2000 at once, 1 query", () => loginStorm(pool, ids, "one", 0));
        await repeat("login x2000 over 60 s, 2 queries (current)", () => loginStorm(pool, ids, "two", 300));
        await repeat("login x2000 over 60 s, 1 query", () => loginStorm(pool, ids, "one", 300));
    }

    if (want("save")) {
        await repeat("save-all 2000, 25 per 50 ms (current)", () => saveAll(pool, players, rnd, { batch: 25, interval: 50, mode: "single" }));
        await repeat("save-all 2000, changed columns only", () => saveAll(pool, players, rnd, { batch: 25, interval: 50, mode: "changed" }));
        await repeat("save-all 2000, one transaction per 25", () => saveAll(pool, players, rnd, { batch: 25, interval: 50, mode: "tx" }));
        await repeat("forced save 2000 at once (shutdown, current)", () => saveAll(pool, players, rnd, { batch: 25, interval: 0, mode: "single" }));
        await repeat("forced save 2000 at once, transaction per 25", () => saveAll(pool, players, rnd, { batch: 25, interval: 0, mode: "tx" }));
        await repeat("forced save 2000 at once, transaction per 100", () => saveAll(pool, players, rnd, { batch: 100, interval: 0, mode: "tx" }));
    }

    if (want("mixed")) {
        await repeat("logins during a save-all (login latency)", async () => {
            const saving = saveAll(pool, players, rnd, { batch: 25, interval: 50, mode: "single" });
            const login = await loginStorm(pool, ids.slice(0, 300), "two", 100);

            await saving;

            return login;
        });
    }

    if (want("skin")) {
        await repeat("skin save x500", () => concurrent(pool, 500, (i) => pool.query("UPDATE users SET skin = ? WHERE identifier = ?", [JSON.stringify(makeSkin(rnd)), ids[i]])));
        await repeat("offline stats lookup x500", () => concurrent(pool, 500, (i) => pool.query("SELECT metadata FROM users WHERE identifier = ?", [identifier(int(rnd, 0, TOTAL - 1))])));
        await repeat("multichar slots lookup x500", () => concurrent(pool, 500, (i) => pool.query("SELECT identifier, firstname, lastname, sex, dateofbirth, job, job_grade FROM users WHERE identifier IN (?)", [[1, 2, 3, 4].map((slot) => `char${slot}:${ids[i]}`)])));
    }

    if (want("society")) {
        await repeat("society members: WHERE job = ? (x20)", () => serial(pool, 20, (i) => pool.query("SELECT identifier, firstname, lastname, job_grade FROM users WHERE job = ?", [JOBS[1 + (i % (JOBS.length - 1))]])));
        await repeat("job count: COUNT(*) WHERE job = ? (x20)", () => serial(pool, 20, (i) => pool.query("SELECT COUNT(*) AS total FROM users WHERE job = ?", [JOBS[1 + (i % (JOBS.length - 1))]])));
        await repeat("name search: firstname + lastname (x20)", () => serial(pool, 20, () => pool.query("SELECT identifier FROM users WHERE firstname = ? AND lastname = ?", ["Somchai", "Srisuk"])));
    }

    if (want("vehicle") && vehicleTable.length > 0) {
        const [owned] = await pool.query("SELECT owner, plate FROM owned_vehicles LIMIT 2000");

        await repeat("vehicle spawn lookup x2000 (owner + plate)", () => concurrent(pool, owned.length, (i) => pool.query("SELECT `vehicle` FROM `owned_vehicles` WHERE `stored` = true AND `owner` = ? AND `plate` = ? LIMIT 1", [owned[i].owner, owned[i].plate])));
        await repeat("garage list x2000 (WHERE owner = ?)", () => concurrent(pool, ids.length, (i) => pool.query("SELECT plate, vehicle, stored FROM owned_vehicles WHERE owner = ?", [ids[i]])));
        await repeat("vehicle store update x2000", () => concurrent(pool, owned.length, (i) => pool.query("UPDATE `owned_vehicles` SET `stored` = ? WHERE `plate` = ? AND `owner` = ?", [i % 2, owned[i].plate, owned[i].owner])));
    }

    console.log(`\n== ${label} (${database}) ==`);
    console.table(results.map(({ scenario, ops, wall_ms, per_sec, mean_ms, p50_ms, p95_ms, p99_ms, max_ms }) => ({ scenario, ops, wall_ms, per_sec, mean_ms, p50_ms, p95_ms, p99_ms, max_ms })));
    require("fs").writeFileSync(`result_${label}.json`, JSON.stringify(results, null, 1));
    await pool.end();
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
