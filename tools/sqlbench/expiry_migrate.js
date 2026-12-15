const fs = require("fs");
const path = require("path");
const mysql = require("mysql2/promise");
const { SERVER } = require("./lib");

const DB = "expiry_migrate_test";
const { resources, resolve } = require(path.join(__dirname, "..", "resources.js"));

const FILE = resolve(resources(path.join(__dirname, "..", "..")), "raven_expire/sql/migrate_from_undg_and_rented.sql");

function split(sql) {
    const out = [];
    let cur = [];
    for (const line of sql.split(/\r?\n/)) {
        if (/\S/.test(line) && !/^\s*--/.test(line)) {
            cur.push(line);
            if (/;\s*$/.test(line)) {
                out.push(cur.join("\n").replace(/;\s*$/, ""));
                cur = [];
            }
        }
    }
    if (cur.length) out.push(cur.join("\n"));
    return out;
}

let failed = 0;
function check(name, ok, detail) {
    if (ok) console.log(`ok   ${name}`);
    else {
        failed++;
        console.log(`FAIL ${name}${detail ? ": " + detail : ""}`);
    }
}

async function main() {
    const db = await mysql.createConnection({ ...SERVER, multipleStatements: true, timezone: "Z" });
    await db.query(`SET time_zone = '+00:00'; DROP DATABASE IF EXISTS \`${DB}\`; CREATE DATABASE \`${DB}\`; USE \`${DB}\``);
    await db.query(`
        CREATE TABLE owned_vehicles (
            owner VARCHAR(60) NOT NULL, plate VARCHAR(12) NOT NULL, vehicle LONGTEXT, type VARCHAR(20) NOT NULL DEFAULT 'car',
            stored TINYINT NOT NULL DEFAULT 0, parking VARCHAR(60) NULL, pound VARCHAR(60) NULL, PRIMARY KEY (plate)
        );
        CREATE TABLE undgitemexpired (
            id INT AUTO_INCREMENT PRIMARY KEY, identifier VARCHAR(60), \`use\` VARCHAR(60), \`get\` VARCHAR(60),
            \`datetime\` TIMESTAMP NULL, plate VARCHAR(12) NULL, type VARCHAR(20)
        );
        CREATE TABLE raven_rented (plate VARCHAR(12), renter VARCHAR(60), owner VARCHAR(60), model VARCHAR(60), time VARCHAR(30));
    `);
    await db.query(`
        INSERT INTO owned_vehicles (owner, plate, vehicle, stored, parking) VALUES
            ('char1:a', 'EVT 0001', '{}', 1, 'sandy'),
            ('char3:c', 'RNT 0001', '{}', 1, NULL),
            ('char5:e', 'RNT 0002', '{}', 1, 'main'),
            ('char7:g', 'RNT 0003', '{}', 1, 'sandy');
        INSERT INTO undgitemexpired (identifier, \`use\`, \`get\`, \`datetime\`, plate, type) VALUES
            ('char1:a', 'doo_vip_7', 'card_vip', '2026-12-20 10:00:00', NULL, 'Item'),
            ('char1:a', 'doo_vip_30', 'card_vip', '2027-01-10 10:00:00', NULL, 'Item'),
            ('char1:a', 'box_x2_1', 'card_x2', '2026-12-14 10:00:00', NULL, 'item'),
            ('char2:b', 'doo_vip_1', 'card_vip', '2026-12-14 12:00:00', NULL, 'Item'),
            ('char2:b', 'box_bottle', 'weapon_bottle_lv1', '2026-12-15 00:00:00', NULL, 'Weapon'),
            ('char2:b', 'box_mystery', 'some_unknown_item', '2026-12-15 00:00:00', NULL, 'Item'),
            ('char1:a', 'doo_car_99', 'shabupigup', '2026-12-30 00:00:00', 'EVT 0001', 'Vehicle');
        INSERT INTO raven_rented (plate, renter, owner, model, time) VALUES
            ('RNT 0001', 'char3:c', 'char4:d', 'adder', '1797300000'),
            ('RNT 0002', 'char6:f', 'char5:e', 'zentorno', '1797300000'),
            ('RNT 0003', 'char7:g', 'char8:h', 'comet2', '2026-12-21 08:00:00');
    `);

    const sql = split(fs.readFileSync(FILE, "utf8"));
    for (let run = 1; run <= 2; run++) {
        for (const s of sql) await db.query(s);
    }

    const [rows] = await db.query("SELECT identifier, kind, name, expires_at FROM raven_expire ORDER BY identifier, kind, name");
    check("four ledger rows after two runs", rows.length === 4, JSON.stringify(rows));
    const vip = rows.find((r) => r.identifier === "char1:a" && r.name === "card_vip");
    check("pass item keeps the latest end", vip && vip.expires_at === Date.UTC(2027, 0, 10, 10) / 1000, JSON.stringify(vip));
    check("weapon name upper-cased", rows.some((r) => r.kind === "weapon" && r.name === "WEAPON_BOTTLE_LV1"));
    check("unknown name skipped", !rows.some((r) => r.name === "some_unknown_item"));

    const [[evt]] = await db.query("SELECT expires_at FROM owned_vehicles WHERE plate = 'EVT 0001'");
    check("vehicle end date set", evt.expires_at === Date.UTC(2026, 11, 30) / 1000, JSON.stringify(evt));

    const [[r1]] = await db.query("SELECT owner, renter, rent_until, rent_garage FROM owned_vehicles WHERE plate = 'RNT 0001'");
    check("live rental restored", r1.owner === "char4:d" && r1.renter === "char3:c" && r1.rent_until === 1797300000 && r1.rent_garage === "main", JSON.stringify(r1));

    const [[r2]] = await db.query("SELECT owner, renter, rent_until FROM owned_vehicles WHERE plate = 'RNT 0002'");
    check("reverted rental untouched", r2.owner === "char5:e" && r2.renter === null && r2.rent_until === null, JSON.stringify(r2));

    const [[r3]] = await db.query("SELECT owner, renter, rent_until, rent_garage FROM owned_vehicles WHERE plate = 'RNT 0003'");
    check("datetime rental time read", r3.owner === "char8:h" && r3.renter === "char7:g" && r3.rent_until === Date.UTC(2026, 11, 21, 8) / 1000 && r3.rent_garage === "sandy", JSON.stringify(r3));

    const [[old]] = await db.query("SELECT (SELECT COUNT(*) FROM undgitemexpired) a, (SELECT COUNT(*) FROM raven_rented) b");
    check("old tables untouched", old.a === 7 && old.b === 3, JSON.stringify(old));

    await db.query(`DROP DATABASE \`${DB}\``);
    await db.end();
    console.log(failed ? `${failed} failed` : "all passed");
    process.exit(failed ? 1 : 0);
}

main().catch((e) => {
    console.error(e.message);
    process.exit(1);
});
