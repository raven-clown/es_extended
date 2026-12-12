const { rng, int, identifier, connect, summarize, nowMs, timed } = require("./lib");

async function measure(pool, label, ids) {
    const samples = [];
    const started = nowMs();

    await Promise.all(ids.map((id) => timed(samples, () => pool.query("SELECT plate, vehicle, stored FROM owned_vehicles WHERE owner = ?", [id]))));

    const row = summarize(label, samples, nowMs() - started);
    const serial = [];

    for (const id of ids.slice(0, 20)) {
        await timed(serial, () => pool.query("SELECT plate, vehicle, stored FROM owned_vehicles WHERE owner = ?", [id]));
    }

    row.serial_mean_ms = +(serial.reduce((a, b) => a + b, 0) / serial.length).toFixed(2);

    return row;
}

async function main() {
    const pool = connect("bench_base");
    const rnd = rng(99);
    const ids = Array.from({ length: 200 }, () => identifier(int(rnd, 0, 149999)));
    const rows = [];

    await pool.query("ALTER TABLE owned_vehicles DROP INDEX IF EXISTS idx_owned_vehicles_owner");
    rows.push(await measure(pool, "garage list x200, no index on owner", ids));
    await pool.query("ALTER TABLE owned_vehicles ADD INDEX idx_owned_vehicles_owner (owner)");
    await pool.query("ANALYZE TABLE owned_vehicles");
    rows.push(await measure(pool, "garage list x200, index on owner", ids));

    console.table(rows);
    await pool.end();
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
