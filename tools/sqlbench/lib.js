const crypto = require("crypto");
const mysql = require("mysql2/promise");

function rng(seed) {
    let a = seed >>> 0;

    return function () {
        a = (a + 0x6d2b79f5) >>> 0;
        let t = a;
        t = Math.imul(t ^ (t >>> 15), t | 1);
        t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
}

const int = (rnd, min, max) => min + Math.floor(rnd() * (max - min + 1));
const pick = (rnd, list) => list[Math.floor(rnd() * list.length)];

const ITEM_PREFIX = ["food", "drink", "ore", "fish", "wood", "herb", "part", "gem", "med", "tool", "cloth", "scrap", "seed", "meat", "ammo_box"];
const ITEMS = [];

for (let i = 0; i < 400; i++) {
    ITEMS.push({ name: `${ITEM_PREFIX[i % ITEM_PREFIX.length]}_${String(i).padStart(3, "0")}`, label: `Item ${i}`, weight: 1 + (i % 5), limit: i % 7 === 0 ? 50 : -1 });
}

ITEMS[0].name = "bread";
ITEMS[1].name = "water";

const JOBS = ["unemployed", "police", "ambulance", "mechanic", "taxi", "miner", "fisherman", "lumberjack", "farmer", "butcher", "tailor", "trucker", "reporter", "realestate", "cardealer", "banker", "lawyer", "judge", "chef", "bartender", "gang_a", "gang_b", "gang_c", "gang_d", "gang_e", "gang_f", "gang_g", "gang_h", "council", "event"];
const WEAPONS = ["WEAPON_PISTOL", "WEAPON_KNIFE", "WEAPON_BAT", "WEAPON_SMG", "WEAPON_CARBINERIFLE", "WEAPON_PUMPSHOTGUN", "WEAPON_FLASHLIGHT", "WEAPON_SWITCHBLADE"];
const FIRST = ["Somchai", "Anan", "Nicha", "Pim", "Kittipong", "Arthit", "Malee", "Suda", "Narin", "Ploy", "James", "Mia", "Leo", "Ava", "Noah", "Zoe"];
const LAST = ["Srisuk", "Wongsa", "Thongdee", "Chaiyo", "Boonmee", "Rattana", "Smith", "Walker", "Stone", "Rivers", "Hale", "Cross"];
const SLOTS = ["tshirt", "torso", "decals", "arms", "pants", "shoes", "mask", "bproof", "chain", "helmet", "glasses", "watches", "bracelets", "bags", "ears"];
const FACE = ["nose_1", "nose_2", "nose_3", "nose_4", "nose_5", "nose_6", "cheeks_1", "cheeks_2", "cheeks_3", "lip_thickness", "jaw_1", "jaw_2", "chin_1", "chin_2", "chin_3", "chin_4", "neck_thickness", "eyebrows_5", "eyebrows_6", "eye_squint"];
const OVERLAYS = ["beard", "eyebrows", "age", "makeup", "blush", "lipstick", "complexion", "sun", "moles", "chest", "bodyb", "blemishes"];

function identifier(index) {
    return "license:" + crypto.createHash("sha1").update("player-" + index).digest("hex");
}

function makeSkin(rnd) {
    const skin = { sex: int(rnd, 0, 1), mom: int(rnd, 21, 45), dad: int(rnd, 0, 20), face_md_weight: int(rnd, 0, 100), skin_md_weight: int(rnd, 0, 100), eye_color: int(rnd, 0, 31), hair_1: int(rnd, 0, 70), hair_2: int(rnd, 0, 5), hair_color_1: int(rnd, 0, 60), hair_color_2: int(rnd, 0, 60) };

    for (const slot of SLOTS) {
        skin[slot + "_1"] = int(rnd, 0, 400);
        skin[slot + "_2"] = int(rnd, 0, 12);
    }

    for (const key of FACE) {
        skin[key] = int(rnd, -10, 10);
    }

    for (const overlay of OVERLAYS) {
        skin[overlay + "_1"] = int(rnd, 0, 20);
        skin[overlay + "_2"] = int(rnd, 0, 10);
        skin[overlay + "_3"] = int(rnd, 0, 60);
    }

    return skin;
}

function makeInventory(rnd) {
    const inventory = {};
    const count = int(rnd, 5, 60);

    for (let i = 0; i < count; i++) {
        inventory[ITEMS[int(rnd, 0, ITEMS.length - 1)].name] = int(rnd, 1, 250);
    }

    return inventory;
}

function makeLoadout(rnd) {
    const loadout = {};
    const count = int(rnd, 0, 5);

    for (let i = 0; i < count; i++) {
        const entry = { ammo: int(rnd, 0, 250) };

        if (rnd() < 0.3) {
            entry.tintIndex = int(rnd, 1, 7);
        }

        if (rnd() < 0.4) {
            entry.components = ["clip_extended", "suppressor"].slice(0, int(rnd, 1, 2));
        }

        loadout[pick(rnd, WEAPONS)] = entry;
    }

    return loadout;
}

function makeMetadata(rnd, now) {
    const first = now - int(rnd, 86400, 86400 * 600);
    const metadata = {
        health: int(rnd, 100, 200),
        armor: int(rnd, 0, 100),
        status: { hunger: Math.round(rnd() * 100000) / 1000, thirst: Math.round(rnd() * 100000) / 1000 },
        lastPlaytime: int(rnd, 600, 4000000),
        firstLogin: first,
        lastLogin: now - int(rnd, 0, 86400 * 30),
        previousLogin: now - int(rnd, 86400 * 30, 86400 * 60),
        lastSeen: now - int(rnd, 0, 86400 * 30),
        logins: int(rnd, 1, 900),
    };

    if (rnd() < 0.15) {
        metadata.ranks = { vip: { level: int(rnd, 1, 3), expires: now + int(rnd, 86400, 86400 * 30) } };
    }

    return metadata;
}

function makeUser(index, rnd, now) {
    const roll = rnd();
    const job = roll < 0.6 ? "unemployed" : JOBS[int(rnd, 1, JOBS.length - 1)];

    return {
        identifier: identifier(index),
        accounts: JSON.stringify({ bank: int(rnd, -50000, 5000000), black_money: int(rnd, 0, 200000), money: int(rnd, -2000, 300000) }),
        group: rnd() < 0.002 ? "admin" : "user",
        inventory: JSON.stringify(makeInventory(rnd)),
        job,
        job_grade: job === "unemployed" ? 0 : int(rnd, 0, 4),
        loadout: JSON.stringify(makeLoadout(rnd)),
        metadata: JSON.stringify(makeMetadata(rnd, now)),
        position: JSON.stringify({ x: Math.round((rnd() * 8000 - 4000) * 100) / 100, y: Math.round((rnd() * 12000 - 4000) * 100) / 100, z: Math.round(rnd() * 20000) / 100, heading: Math.round(rnd() * 3600) / 10 }),
        firstname: pick(rnd, FIRST),
        lastname: pick(rnd, LAST),
        dateofbirth: `${String(int(rnd, 1, 28)).padStart(2, "0")}/${String(int(rnd, 1, 12)).padStart(2, "0")}/${int(rnd, 1960, 2006)}`,
        sex: rnd() < 0.5 ? "m" : "f",
        height: int(rnd, 150, 200),
        skin: JSON.stringify(makeSkin(rnd)),
    };
}

const SERVER = { host: process.env.DB_HOST || "127.0.0.1", port: Number(process.env.DB_PORT || 3399), user: process.env.DB_USER || "root" };

function connect(database, extra) {
    return mysql.createPool(Object.assign({ ...SERVER, database, connectionLimit: 10, multipleStatements: true, charset: "utf8mb4" }, extra || {}));
}

function summarize(label, samples, wallMs) {
    const sorted = Float64Array.from(samples).sort();
    const at = (p) => sorted[Math.min(sorted.length - 1, Math.floor((sorted.length * p) / 100))];
    const mean = sorted.reduce((a, b) => a + b, 0) / sorted.length;

    return {
        scenario: label,
        ops: sorted.length,
        wall_ms: Math.round(wallMs),
        per_sec: Math.round((sorted.length / wallMs) * 1000),
        mean_ms: +mean.toFixed(2),
        p50_ms: +at(50).toFixed(2),
        p95_ms: +at(95).toFixed(2),
        p99_ms: +at(99).toFixed(2),
        max_ms: +sorted[sorted.length - 1].toFixed(2),
    };
}

const nowMs = () => Number(process.hrtime.bigint()) / 1e6;

async function timed(samples, fn) {
    const start = nowMs();
    const result = await fn();

    samples.push(nowMs() - start);

    return result;
}

module.exports = { rng, int, pick, ITEMS, JOBS, identifier, makeUser, makeSkin, connect, summarize, nowMs, timed, SERVER };
