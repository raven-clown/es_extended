import source from "@locale?raw";

// Only for `npm run dev`. pass, many, empty, long, new, still, end=<seconds of the day left>, off=today,calendar,streak, side, fail=<key>, slow=<ms>,
// img and cars=<folder with pictures>, face=<address>

function readLua(text) {
  let i = text.indexOf("{");
  const skip = () => {
    for (;;) {
      const rest = /^(\s+|--[^\n]*)/.exec(text.slice(i, i + 400));
      if (!rest) return;
      i += rest[0].length;
    }
  };
  const string = () => {
    let out = "";
    for (i += 1; text[i] !== '"'; i += 1) {
      if (text[i] === "\\") i += 1;
      out += text[i];
    }
    i += 1;
    return out;
  };
  const table = () => {
    const list = [];
    const map = {};
    i += 1;
    for (;;) {
      skip();
      if (text[i] === "}") break;
      const key = /^(\w+)\s*=/.exec(text.slice(i, i + 60));
      if (key) i += key[0].length;
      skip();
      const value = text[i] === "{" ? table() : string();
      if (key) map[key[1]] = value;
      else list.push(value);
      skip();
      if (text[i] === ",") i += 1;
    }
    i += 1;
    return list.length ? list : map;
  };
  return table();
}

const locale = readLua(source);
const thai = /[ก-๛]/.test(JSON.stringify(locale));
const pick = (en, th) => (thai ? th : en);
const DAY = Math.floor(Date.now() / 86400000);

const NAMES = {
  bread: pick("Bread", "ขนมปัง"),
  water: pick("Water", "น้ำเปล่า"),
  phone: pick("Phone", "โทรศัพท์"),
  radio: pick("Radio", "วิทยุสื่อสาร"),
  bandage: pick("Bandage", "ผ้าพันแผล"),
  repairkit: pick("Repair kit", "ชุดซ่อมรถ"),
  bag: pick("Backpack", "กระเป๋าเป้"),
  money: pick("Cash", "เงินสด"),
  bank: pick("Bank", "ธนาคาร"),
  WEAPON_BAT: pick("Baseball bat", "ไม้เบสบอล"),
  WEAPON_FLASHLIGHT: pick("Flashlight", "ไฟฉาย"),
  points: pick("Shop points", "แต้มร้านค้า"),
};
const item = (name, count) => ({ kind: "item", name, count, label: NAMES[name] });
const cash = (count, name = "money") => ({ kind: "account", name, count, label: NAMES[name] });
const gun = (name) => ({ kind: "weapon", name, count: 1, label: NAMES[name] });
const car = (name, label, days, cls = 1) => ({ kind: "vehicle", name, count: 1, label, days, class: cls, type: "car" });
const points = (count) => ({ kind: "custom", name: "points", count, label: NAMES.points });

const today = (slot, ...things) => ({ slot, things });
const day = (days, ...things) => ({ slot: days, days, things });
const hour = (hours, ...things) => ({ slot: 1000 + hours, hours, things });

export function start(receive, mock, asked) {
  const has = (name) => asked.has(name);
  const off = (asked.get("off") ?? "").split(",");
  const slow = Number(asked.get("slow") ?? 150);
  const LONG = pick("Commemorative anniversary supply crate of the harbour district", "กล่องเสบียงที่ระลึกครบรอบของย่านท่าเรือฝั่งตะวันออก");

  let normal = [
    day(1, item("bread", 5)), day(2, item("water", 5)), day(3, cash(500)), day(4, item("bandage", 5)), day(5, cash(750)), hour(5, cash(1500, "bank")),
    day(6, item("repairkit", 1)), day(7, cash(2500, "bank"), item("bread", 10)), day(8, gun("WEAPON_BAT")), day(9, cash(1000)), day(10, item("radio", 1)), hour(15, points(50)),
    day(11, item("bread", 8)), day(12, cash(1250)), day(13, item("phone", 1)), day(14, cash(5000, "bank")), day(15, item("bandage", 10)), hour(30, car("sultan", "Sultan", 3)),
    day(16, item("water", 10)), day(17, cash(1500)), day(18, item("bag", 1)), day(19, cash(1750)), day(20, item("water", 10)), hour(45, cash(8000, "bank")),
    day(21, cash(7500, "bank")), day(22, item("bread", 12)), day(23, cash(2000)), day(24, item("repairkit", 3)), day(25, points(200)), hour(60, car("baller2", "Baller", undefined, 2), cash(15000, "bank")),
  ];
  let premium = [
    day(1, cash(2000, "bank")), day(3, item("bandage", 20)), day(5, cash(4000, "bank")), day(7, car("sultan", "Sultan", 3)), day(10, points(100)), hour(15, item("repairkit", 5)),
    day(12, cash(5000)), day(14, gun("WEAPON_FLASHLIGHT")), day(16, cash(8000, "bank")), day(18, item("bag", 1)), day(20, cash(10000, "bank")), hour(45, car("baller2", "Baller", 7, 2)),
  ];
  let daily = [today(60, item("bread", 5)), today(120, cash(1000)), today(180, item("bandage", 10)), today(240, points(25)), today(300, cash(5000, "bank"), item("bag", 1))];
  let steps = [today(3, cash(1500)), today(7, cash(5000, "bank")), today(14, points(150)), today(30, cash(30000, "bank"), car("sultan", "Sultan", 14))];

  if (has("many")) {
    normal = [...normal, ...normal.map((entry, i) => day(31 + i, ...entry.things))];
    daily = Array.from({ length: 16 }, (_, i) => today(30 * (i + 1), ...normal[i].things));
  }
  if (has("long")) {
    normal[7] = { ...normal[7], label: LONG, things: [...normal[7].things, { ...item("bag", 100000), label: LONG }, cash(125000000), points(1000000), car("sultan", "Sultan", 30), gun("WEAPON_BAT"), item("water", 9)] };
    normal[1] = day(2, cash(125000000));
    steps[2] = { ...steps[2], things: [cash(125000000), item("bread", 1)] };
  }
  if (has("empty")) normal = [];

  const page = {
    seconds: 7560, left: Number(asked.get("end") ?? 34210), days: 9, played: 17 * 3600 + 1200, first: DAY - 12, length: 31, streak: 8, base: 0, pass: has("pass"), still: has("still"),
    today: [60], calendar: [1, 2, 3, 4, 5, 1005, 6, 7, 8, -1015], steps: [3],
  };
  if (has("pass")) page.calendar.push(100001, 100003);
  if (has("new")) Object.assign(page, { seconds: 4, days: 1, played: 4, first: DAY, streak: 1, today: [], calendar: [], steps: [] });

  mock.answer = async (name, body) => {
    await new Promise((done) => setTimeout(done, slow));
    if (name === "look") {
      if (has("end")) Object.assign(page, { seconds: 0, left: 86400, days: 10, streak: 9, today: [] });
      return { ok: true, page: { ...page } };
    }
    if (has("fail")) return { ok: false, page: { ...page }, text: locale[asked.get("fail")] ?? locale.no_space, waits: asked.get("fail") === "waits" };
    const list = { today: "today", calendar: "calendar", streak: "steps" }[body.kind];
    page[list] = [...page[list], body.slot + (body.premium ? 100000 : 0)];
    return { ok: true, page: { ...page } };
  };

  const open = () => {
    const rest = { seconds: page.seconds };
    receive({
      action: "open", locale: locale.ui, months: locale.months, currency: "$", look: { side: asked.get("side") ?? "center", scale: Number(asked.get("scale") ?? 1) },
      images: asked.get("img") ?? "", cars: { path: asked.get("cars") ?? "", ext: ".png" },
      has: { today: !off.includes("today"), calendar: !off.includes("calendar"), streak: !off.includes("streak"), idle: false },
      rewards: { today: off.includes("today") ? [] : daily, normal, premium: off.includes("premium") ? [] : premium, steps, length: 30 },
      page: { ...page, ...rest },
    });
    if (has("face")) setTimeout(() => receive({ action: "face", url: asked.get("face") }), 200);
  };
  window.open_again = open;
  open();
}
