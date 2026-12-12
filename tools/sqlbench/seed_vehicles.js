const { rng, int, identifier, connect } = require("./lib");

async function main() {
    const [database, users] = process.argv.slice(2);
    const total = Number(users);
    const pool = connect(database);
    const rnd = rng(4242);
    const vehicleTotal = Math.floor(total * 1.5);
    let pending = [];

    await pool.query("TRUNCATE TABLE owned_vehicles");

    for (let start = 0; start < vehicleTotal; start += 1000) {
        const batch = [];

        for (let i = start; i < Math.min(start + 1000, vehicleTotal); i++) {
            const plate = ("RV" + i.toString(36).toUpperCase().padStart(6, "0")).slice(0, 8);

            batch.push([identifier(int(rnd, 0, total - 1)), plate, JSON.stringify({ model: 1000000 + (i % 500), plate, color1: i % 160, color2: i % 160, modEngine: i % 4, modBrakes: i % 3, fuelLevel: 65.5, bodyHealth: 1000, engineHealth: 1000 }), "car", i % 3 === 0 ? 1 : 0]);
        }

        pending.push(pool.query("INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES ?", [batch]));

        if (pending.length >= 8) {
            await Promise.all(pending);
            pending = [];
        }
    }

    await Promise.all(pending);
    await pool.query("ANALYZE TABLE owned_vehicles");

    const [[count]] = await pool.query("SELECT COUNT(*) AS total FROM owned_vehicles");

    console.log(`${database}: ${count.total} vehicles`);
    await pool.end();
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
