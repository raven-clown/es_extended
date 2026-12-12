const fs = require("fs");
const mysql = require("mysql2/promise");
const { rng, int, ITEMS, JOBS, identifier, makeUser, connect, nowMs, SERVER } = require("./lib");

async function main() {
    const [database, rows, ...schemaFiles] = process.argv.slice(2);
    const total = Number(rows);
    const root = await mysql.createConnection({ ...SERVER, multipleStatements: true });

    await root.query(`DROP DATABASE IF EXISTS \`${database}\`; CREATE DATABASE \`${database}\``);
    await root.end();

    const pool = connect(database);

    for (const file of schemaFiles) {
        await pool.query(fs.readFileSync(file, "utf8"));
    }

    const started = nowMs();
    const rnd = rng(20261212);
    const now = Math.floor(Date.now() / 1000);

    await pool.query("INSERT IGNORE INTO items (name, label, weight, `limit`) VALUES ?", [ITEMS.map((item) => [item.name, item.label, item.weight, item.limit])]);

    const [gradeColumns] = await pool.query("SHOW COLUMNS FROM job_grades LIKE 'skin_male'");
    const withSkins = gradeColumns.length > 0;

    await pool.query("INSERT IGNORE INTO jobs (name, label) VALUES ?", [JOBS.map((job) => [job, job])]);

    const grades = [];

    for (const job of JOBS) {
        if (job === "unemployed") {
            continue;
        }

        for (let grade = 0; grade < 5; grade++) {
            const row = [job, grade, `grade${grade}`, `Grade ${grade}`, 200 + grade * 150];

            if (withSkins) {
                row.push("{}", "{}");
            }

            grades.push(row);
        }
    }

    await pool.query(`INSERT IGNORE INTO job_grades (job_name, grade, name, label, salary${withSkins ? ", skin_male, skin_female" : ""}) VALUES ?`, [grades]);

    const columns = ["identifier", "accounts", "group", "inventory", "job", "job_grade", "loadout", "metadata", "position", "firstname", "lastname", "dateofbirth", "sex", "height", "skin"];
    const sql = `INSERT INTO users (${columns.map((c) => "`" + c + "`").join(", ")}) VALUES ?`;
    const chunk = 500;
    let pending = [];

    for (let start = 0; start < total; start += chunk) {
        const batch = [];

        for (let i = start; i < Math.min(start + chunk, total); i++) {
            const user = makeUser(i, rnd, now);

            batch.push(columns.map((c) => user[c]));
        }

        pending.push(pool.query(sql, [batch]));

        if (pending.length >= 8) {
            await Promise.all(pending);
            pending = [];
        }
    }

    await Promise.all(pending);

    const [tables] = await pool.query("SHOW TABLES LIKE 'owned_vehicles'");

    if (tables.length > 0) {
        const vehicleTotal = Math.floor(total * 1.5);
        pending = [];

        for (let start = 0; start < vehicleTotal; start += 1000) {
            const batch = [];

            for (let i = start; i < Math.min(start + 1000, vehicleTotal); i++) {
                const plate = (i.toString(36).toUpperCase() + "RVN0000").slice(0, 8);

                batch.push([identifier(int(rnd, 0, total - 1)), plate, JSON.stringify({ model: 1000000 + (i % 500), plate, color1: i % 160, color2: i % 160, modEngine: i % 4, modBrakes: i % 3, fuelLevel: 65.5, bodyHealth: 1000, engineHealth: 1000 }), "car", i % 3 === 0 ? 1 : 0]);
            }

            pending.push(pool.query("INSERT IGNORE INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES ?", [batch]));

            if (pending.length >= 8) {
                await Promise.all(pending);
                pending = [];
            }
        }

        await Promise.all(pending);
    }

    await pool.query("ANALYZE TABLE users");

    const [[size]] = await pool.query("SELECT ROUND(SUM(data_length + index_length) / 1048576) AS mb, SUM(table_rows) AS total_rows FROM information_schema.tables WHERE table_schema = ?", [database]);

    console.log(`${database}: seeded ${total} users in ${Math.round(nowMs() - started)} ms, ${size.mb} MB on disk`);
    await pool.end();
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
