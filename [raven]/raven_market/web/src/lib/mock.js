import source from "@locale?raw";

// Only for `npm run dev`. ?screen=shop|gangshop|welfare|rewards, and many, empty, poor, long, right=0, two, off=cash,search,..., full, free, alone,
// fills=<ms until the bag is full>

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
const thai = /[ก-๛]/.test(locale.open_key);
const pick = (en, th) => (thai ? th : en);
const now = Math.floor(Date.now() / 1000);
const DAY = 86400;
const LONG = pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล");

const words = {
  bread: pick("Bread", "ขนมปัง"),
  burger: pick("Burger", "เบอร์เกอร์"),
  water: pick("Water", "น้ำเปล่า"),
  cola: pick("Cola", "โคล่า"),
  phone: pick("Phone", "โทรศัพท์"),
  radio: pick("Radio", "วิทยุสื่อสาร"),
  bandage: pick("Bandage", "ผ้าพันแผล"),
  repairkit: pick("Repair kit", "ชุดซ่อมรถ"),
  lockpick: pick("Lockpick", "ที่สะเดาะกุญแจ"),
  bag: pick("Backpack", "กระเป๋าเป้"),
  rope: pick("Rope", "เชือก"),
  WEAPON_FLASHLIGHT: pick("Flashlight", "ไฟฉาย"),
  WEAPON_BAT: pick("Baseball bat", "ไม้เบสบอล"),
  WEAPON_KNIFE: pick("Knife", "มีด"),
  WEAPON_PISTOL: pick("Pistol", "ปืนพก"),
  money: pick("Cash", "เงินสด"),
  burrito3: "Burrito",
  baller2: "Baller",
  sultan: "Sultan",
};
const thing = (kind, name, count = 1, rest = {}) => ({ kind, name, label: words[name] ?? name, count, ...rest });

export function start(receive, mock, asked) {
  const has = (key) => asked.has(key);
  const many = Number(asked.get("many")) || 0;
  const off = (asked.get("off") ?? "").split(",");
  const slow = Number(asked.get("wait")) || 120;
  const screen = asked.get("screen") ?? "shop";
  const rules = Object.fromEntries(["search", "amount", "cart", "cash", "bank", "sign", "names", "take"].map((key) => [key, !off.includes(key)]));
  const common = {
    action: "open", screen, title: { shop: pick("General store", "ร้านของชำ"), gangshop: pick("Back room", "ห้องหลังร้าน") }[screen] ?? locale.ui[screen], locale: locale.ui, months: locale.months, currency: "$", rules,
    look: { scale: Number(asked.get("scale")) || 1, side: asked.get("side") ?? (screen === "rewards" ? "right" : "center") }, images: asked.get("img") ?? "", cars: {}, logos: "", idle: null,
  };

  const world = { cash: has("poor") ? 12 : 3150, bank: has("poor") ? 40 : 84250 };
  let goods = [
    thing("item", "bread", 1, { price: 15, category: "food" }),
    thing("item", "burger", 1, { price: 40, category: "food" }),
    thing("item", "water", 1, { price: 10, category: "drink" }),
    thing("item", "cola", 1, { price: 25, category: "drink" }),
    thing("item", "phone", 1, { price: 1500, category: "tech", max: 1 }),
    thing("item", "radio", 1, { price: 900, category: "tech", max: 1 }),
    thing("item", "bandage", 5, { price: 250, category: "tools" }),
    thing("item", "repairkit", 1, { price: 1200, category: "tools", max: 5 }),
    thing("weapon", "WEAPON_FLASHLIGHT", 1, { price: 400, category: "tools", max: 1 }),
    thing("item", "lockpick", 1, { price: 350, category: "tools", shut: true }),
    thing("item", "bag", 1, { price: 2400, category: "tools", max: 1 }),
  ];
  if (has("long")) goods[0].label = LONG;
  for (let i = 0; i < many; i += 1) goods.push(thing("item", ["bread", "water", "radio", "rope"][i % 4], 1, { label: `${pick("Thing", "ของชิ้นที่")} ${i + 1}`, price: 99999 * (i + 1), category: ["food", "drink", "tech", "tools"][i % 4] }));
  const weights = { bread: 0.5, burger: 0.4, water: 0.5, cola: 0.4, phone: 0.2, radio: 0.5, bandage: 0.1, repairkit: 2.5, lockpick: 0.1, bag: 1, rope: 1 };
  goods = has("empty") ? [] : goods.map((good, i) => ({ max: 100, weight: weights[good.name], limit: good.name === "cola" ? 6 : undefined, ...good, n: i + 1 }));
  const bag = { weight: has("full") ? 29.8 : 11.2, max: has("free") ? undefined : 30, have: [[1, 2], [4, 1], [9, 1]] };

  const gangs = [{ id: 7, name: has("long") ? LONG : pick("Harbour Hawks", "เหยี่ยวท่าเรือ"), tag: "HWK", color: asked.get("color") ?? "ce702e", shape: "shield", tier: 2, level: 2, tickets: has("poor") ? 3 : 340, may: asked.get("right") !== "0" }];
  if (has("two")) gangs.push({ id: 8, name: pick("Vespucci family", "ครอบครัวเวสปุชชี"), tag: "VF", color: "3f78c8", shape: "hex", tier: 1, level: 1, tickets: 42, may: true });
  if (screen === "rewards") gangs.push({ id: 0, name: pick("Gavin Porter", "กวิน พรหมมา"), may: true });
  if (has("alone")) gangs.splice(0, gangs.length - 1);
  let gang = gangs[0].id;

  const gangGoods = (has("empty") ? [] : [
    thing("item", "bandage", 10, { price: 5 }),
    thing("account", "money", 10000, { price: 10 }),
    thing("weapon", "WEAPON_BAT", 1, { price: 5, max: 1 }),
    thing("weapon", "WEAPON_KNIFE", 1, { price: 15, level: 1, max: 1 }),
    thing("weapon", "WEAPON_PISTOL", 1, { price: 60, level: 2, ammo: 50, max: 1 }),
    thing("vehicle", "burrito3", 1, { price: 200, level: 2, to: "gang", class: 12, max: 1 }),
    thing("vehicle", "sultan", 1, { price: 260, level: 2, to: "both", class: 1, max: 1, label: has("long") ? LONG : "Sultan" }),
    thing("vehicle", "baller2", 1, { price: 400, level: 3, to: "both", class: 2, max: 1 }),
    ...Array.from({ length: many }, (_, i) => thing("item", "rope", 1, { price: i + 1, level: 3 + (i % 4) })),
  ]).map((good, i) => ({ level: 0, max: 100, ...good, n: i + 1 }));

  const people = pick(
    ["May Sutherland", "Theo Barnes", "Tom Tanner", "Noah Reed", "Pim Chandler", "Banks Goodwin", "Mara Lindholm"],
    ["เมย์ เกษม", "ธีรภัทร วงศ์สว่าง", "ต้น ทองดี", "นนท์ ศรีสุข", "พิม จันทร์งาม", "แบงก์ บุญมี", "มารา ลีลา"],
  );
  const welfare = {
    signs: 0, mine: has("mine"), till: has("once") ? null : now + 5 * DAY, days: has("days") ? 3 : 0, why: has("why") ? locale.welfare_days : null,
    names: has("empty") ? [] : [...people, ...(has("long") ? [LONG] : []), ...Array.from({ length: many }, (_, i) => `Member ${i + 1}`)].map((name, i) => ({ name, at: now - i * 4000 })),
    levels: [
      { signs: 3, goods: [thing("item", "bread", 50), thing("item", "water", 50)] },
      { signs: 6, goods: [thing("item", "bandage", 40), thing("account", "money", 15000)] },
      { signs: 10, goods: [thing("item", "repairkit", 10), thing("weapon", "WEAPON_BAT", 5), thing("account", "money", 40000)] },
      { signs: 15, low: true, tier: "A", goods: [thing("item", "bag", 5), thing("weapon", "WEAPON_PISTOL", 2)] },
      ...Array.from({ length: many }, (_, i) => ({ signs: 20 + i * 5, goods: [thing("item", "bread", 100 * (i + 1))] })),
    ],
    store: has("empty") ? [] : [["item", "bread", 34], ["item", "water", 50], ["item", "bandage", 40], ["account", "money", 15000], ...Array.from({ length: many }, (_, i) => ["item", `thing_${i}`, i + 1])].map(([kind, name, count]) => thing(kind, name, count, { id: kind === "account" ? 2 : 1 })),
  };
  const page = {
    welfare: () => {
      welfare.signs = welfare.names.length;
      return { ...welfare, levels: welfare.levels.map((level) => ({ ...level, open: !level.low && welfare.signs >= level.signs })), names: [...welfare.names], store: welfare.store.map((row) => ({ ...row })) };
    },
    rewards: () => (gang === 0 ? [...own] : [...rewards]),
    gangshop: () => null,
  };
  let own = has("empty") ? [] : [
    { id: 90, thing: thing("vehicle", "baller2", 1, { class: 2 }), month: "2026-11", board: pick("Citizens", "พลเมือง"), place: 1, why: null, at: now - DAY, till: now + 9 * DAY },
    { id: 91, thing: thing("item", "bag", 1), month: "2026-11", board: pick("Citizens", "พลเมือง"), place: 3, why: null, at: now - DAY, till: now + 9 * DAY },
  ];
  let rewards = has("empty") ? [] : [
    { id: 1, thing: thing("vehicle", "sultan", 1, { class: 1 }), month: "2026-11", board: pick("Territory", "คุมพื้นที่"), place: 1, why: pick("Held the harbour for the whole month", "คุมท่าเรือได้ทั้งเดือน"), at: now - DAY, till: now + 9 * DAY },
    { id: 2, thing: thing("account", "money", 250000), month: "2026-11", board: pick("Kills", "แต้มยิง"), place: 2, why: null, at: now - DAY, till: now + 9 * DAY },
    { id: 3, thing: thing("weapon", "WEAPON_KNIFE", 3), month: "2026-11", board: pick("Kills", "แต้มยิง"), place: 2, why: null, at: now - DAY, till: now + 2 * DAY },
    { id: 4, thing: thing("item", "bandage", 40), month: null, board: null, place: null, why: pick("From the council, for the winter party", "จากสภา สำหรับงานปีใหม่"), at: now - 3 * DAY, till: null },
    ...(has("long") ? [{ id: 5, thing: thing("item", "rope", 9999, { label: `${LONG} ${LONG}` }), month: "2026-11", board: LONG, place: 12, why: `${LONG} ${LONG} ${LONG}`, till: now }] : []),
    ...Array.from({ length: many }, (_, i) => ({ id: 20 + i, thing: thing("item", "bread", i + 1), month: "2026-10", board: pick("Races", "แข่งรถ"), place: i + 1, till: now + i * DAY })),
  ];

  const update = () => receive({ action: "gangs", gangs: gangs.map((one) => ({ ...one })), gang, page: page[screen]() });
  const later = (run) => setTimeout(run, 60);

  mock.answer = async (name, body) => {
    await new Promise((done) => setTimeout(done, slow));
    if (has("fail")) return { ok: false, text: asked.get("fail") === "waits" ? locale.reward_waits : locale[asked.get("fail")] ?? locale.no_space, waits: asked.get("fail") === "waits" };
    const own = gangs.find((one) => one.id === gang);
    if (name === "buy") {
      let sum = 0;
      for (const line of body.lines) {
        const good = goods.find((one) => one.n === line.n);
        const had = bag.have.find((row) => row[0] === line.n);
        sum += good.price * line.times;
        bag.weight += (good.weight ?? 0) * good.count * line.times;
        if (had) had[1] += good.count * line.times;
        else bag.have.push([line.n, good.count * line.times]);
      }
      if (body.way === "bank") world.bank -= sum + Math.ceil(sum * 0.05);
      else world.cash -= sum;
      later(() => {
        receive({ action: "money", ...world });
        receive({ action: "bag", bag });
      });
    } else if (name === "gangbuy") {
      own.tickets -= gangGoods.find((one) => one.n === body.n).price * body.times;
      later(update);
    } else if (name === "sign") {
      welfare.names.push({ name: pick("Gavin Porter", "กวิน พรหมมา"), at: now });
      welfare.mine = true;
      later(update);
    } else if (name === "take") {
      const row = welfare.store.find((one) => one.name === body.name);
      row.count -= body.count;
      if (row.count <= 0) welfare.store = welfare.store.filter((one) => one !== row);
      later(update);
    } else if (name === "reward") {
      own = own.filter((row) => row.id !== body.id);
      rewards = rewards.filter((row) => row.id !== body.id);
      later(update);
    } else if (name === "gang") {
      gang = body.id;
      later(update);
    }
    return { ok: true };
  };

  if (screen === "shop") {
    const kinds = [["food", pick("Food", "อาหาร")], ["drink", pick("Drinks", "เครื่องดื่ม")], ["tools", pick("Tools", "เครื่องมือ")], ["tech", pick("Electronics", "อิเล็กทรอนิกส์")]];
    if (has("fills")) setTimeout(() => receive({ action: "bag", bag: { ...bag, weight: 29 } }), Number(asked.get("fills")));
    receive({ ...common, ...world, bag, lines: 20, pay: { cash: rules.cash, bank: rules.bank }, tax: 5, goods, categories: has("plain") ? [] : kinds.map(([name, label]) => ({ name, label, icon: name })) });
  } else receive({ ...common, gangs, gang, page: page[screen](), goods: screen === "gangshop" ? gangGoods : undefined });
}
