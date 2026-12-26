import source from "@locale?raw";

// Only for `npm run dev`. ?mode=shop|clothes|surgery|barber|closet|creation|staff, and side=left, poor, long, empty, many=40, target, offer,
// fail=<key of the locale>, wait=<ms>, scale=1.2, left, pictures, nolocks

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
const LONG = pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล");

const PALETTES = {
  hair: Array.from({ length: 64 }, (_, n) => (n < 20 ? [20 + n * 8, 14 + n * 6, 10 + n * 4] : hsl((n - 20) * 8, 0.55, 0.45))),
  makeup: Array.from({ length: 64 }, (_, n) => hsl(330 + n * 5, 0.5, 0.35 + (n % 8) * 0.05)),
};
function hsl(h, s, l) {
  const f = (n) => {
    const k = (n + (h % 360) / 30) % 12;
    return Math.round(255 * (l - s * Math.min(l, 1 - l) * Math.max(-1, Math.min(k - 3, 9 - k, 1))));
  };
  return [f(0), f(8), f(4)];
}

const P = (name, group, focus, ...rows) => {
  const main = rows.find((row) => row[1] === "piece" || row[1] === "style");
  return { name, group, focus, piece: main?.[0], colour: rows.find((row) => row[1] === "colour")?.[0], rows: rows.map(([key, how, palette]) => ({ key, how, palette, min: how === "shape" ? -10 : how === "style" || (how === "piece" && ["extras"].includes(group) && name !== "mask") ? -1 : 0 })) };
};
const shapes = (...keys) => keys.map((key) => [key, "shape"]);
const PARTS = [
  P("sex", "body", "full", ["sex", "pick"]),
  P("parents", "body", "head", ["mom", "pick"], ["dad", "pick"], ["face_md_weight", "percent"], ["skin_md_weight", "percent"]),
  P("eyes", "face", "face", ["eye_color", "pick"], ...shapes("eye_squint", "eyebrows_5", "eyebrows_6")),
  P("nose", "face", "face", ...shapes("nose_1", "nose_2", "nose_3", "nose_4", "nose_5", "nose_6")),
  P("cheeks", "face", "face", ...shapes("cheeks_1", "cheeks_2", "cheeks_3")),
  P("mouth", "face", "face", ...shapes("lip_thickness", "jaw_1", "jaw_2")),
  P("chin", "face", "face", ...shapes("chin_1", "chin_2", "chin_3", "chin_4", "neck_thickness")),
  { ...P("skin", "face", "face", ["age_1", "style"], ["age_2", "opacity"], ["blemishes_1", "style"], ["blemishes_2", "opacity"], ["complexion_1", "style"], ["complexion_2", "opacity"], ["sun_1", "style"], ["sun_2", "opacity"], ["moles_1", "style"], ["moles_2", "opacity"]), piece: undefined },
  P("makeup", "face", "face", ["makeup_1", "style"], ["makeup_2", "opacity"], ["makeup_3", "tint", "makeup"], ["makeup_4", "tint", "makeup"]),
  P("hair", "hair", "head", ["hair_1", "piece"], ["hair_2", "colour"], ["hair_color_1", "tint", "hair"], ["hair_color_2", "tint", "hair"]),
  P("eyebrows", "hair", "face", ["eyebrows_1", "style"], ["eyebrows_2", "opacity"], ["eyebrows_3", "tint", "hair"]),
  P("beard", "hair", "face", ["beard_1", "style"], ["beard_2", "opacity"], ["beard_3", "tint", "hair"]),
  P("torso", "clothes", "body", ["torso_1", "piece"], ["torso_2", "colour"]),
  P("tshirt", "clothes", "body", ["tshirt_1", "piece"], ["tshirt_2", "colour"]),
  P("arms", "clothes", "body", ["arms", "piece"], ["arms_2", "colour"]),
  P("pants", "clothes", "legs", ["pants_1", "piece"], ["pants_2", "colour"]),
  P("shoes", "clothes", "feet", ["shoes_1", "piece"], ["shoes_2", "colour"]),
  P("chain", "clothes", "body", ["chain_1", "piece"], ["chain_2", "colour"]),
  P("bags", "clothes", "body", ["bags_1", "piece"], ["bags_2", "colour"]),
  P("vest", "clothes", "body", ["bproof_1", "piece"], ["bproof_2", "colour"]),
  P("decals", "clothes", "body", ["decals_1", "piece"], ["decals_2", "colour"]),
  P("hat", "extras", "head", ["helmet_1", "piece"], ["helmet_2", "colour"]),
  P("mask", "extras", "head", ["mask_1", "piece"], ["mask_2", "colour"]),
  P("glasses", "extras", "face", ["glasses_1", "piece"], ["glasses_2", "colour"]),
  P("ears", "extras", "face", ["ears_1", "piece"], ["ears_2", "colour"]),
  P("watch", "extras", "body", ["watches_1", "piece"], ["watches_2", "colour"]),
  P("bracelet", "extras", "body", ["bracelets_1", "piece"], ["bracelets_2", "colour"]),
];
const PRICES = { torso: 250, tshirt: 80, pants: 180, shoes: 140, chain: 120, bags: 200, vest: 300, decals: 60, arms: 0, hat: 90, glasses: 110, mask: 150, ears: 70, watch: 420, bracelet: 160, hair: 120, beard: 60, eyebrows: 40, makeup: 50, sex: 0 };
const ENDS = { torso_1: 391, tshirt_1: 187, arms: 196, pants_1: 142, shoes_1: 101, chain_1: 151, bags_1: 99, bproof_1: 57, decals_1: 124, helmet_1: 163, mask_1: 214, glasses_1: 41, ears_1: 40, watches_1: 40, bracelets_1: 8, hair_1: 79, sex: 1, mom: 45, dad: 45, eye_color: 31, beard_1: 28, eyebrows_1: 33, makeup_1: 74 };

const SETS = {
  shop: { icon: "shirt", names: ["torso", "tshirt", "arms", "pants", "shoes", "chain", "bags", "vest", "decals", "hat", "glasses", "ears"], title: "clothes" },
  barber: { icon: "scissors", names: ["hair", "beard", "eyebrows", "makeup"], title: "barber" },
  masks: { icon: "mask", names: ["mask"], title: "masks" },
  surgery: { icon: "face", names: PARTS.filter((part) => ["body", "face"].includes(part.group)).map((part) => part.name), title: "surgery" },
  creation: { icon: "man", names: PARTS.map((part) => part.name), title: "creation" },
  closet: { icon: "hanger", names: PARTS.filter((part) => ["clothes", "extras"].includes(part.group)).map((part) => part.name), title: "wardrobe" },
  staff: { icon: "shirt", names: ["sex", ...PARTS.filter((part) => part.piece).map((part) => part.name)], title: "staff" },
};

function figure() {
  document.body.style.background = "radial-gradient(circle at 34% 42%, #5a6672 0%, #39424c 34%, #20262d 72%, #161a1f 100%)";
  const box = document.createElement("div");
  box.style.cssText = "position:fixed;inset:0;z-index:-1;pointer-events:none";
  box.innerHTML = `<svg viewBox="0 0 200 520" style="position:absolute;height:88vh;left:calc((100vw - 74vh) / 2);bottom:1vh;transform:translateX(-50%)"><ellipse cx="100" cy="504" rx="78" ry="11" fill="rgba(0,0,0,.34)"/><path d="M80 500V300l-4-90-14 70-14-4 14-120c2-16 12-24 26-26h24c14 2 24 10 26 26l14 120-14 4-14-70-4 90v200h-18l-2-180-2 180z" fill="#1f2a38"/><path d="M88 130h24l8 20-20 26-20-26z" fill="#c79a7b"/><path d="M62 156c2-16 12-24 26-26l12 20 12-20c14 2 24 10 26 26l6 60-18 4 2 60H72l2-60-18-4z" fill="#3b566f"/><circle cx="100" cy="92" r="26" fill="#c79a7b"/><path d="M74 92c-4-34 56-42 54 0-6-14-30-20-54 0z" fill="#2c2019"/></svg>`;
  document.body.prepend(box);
}

export function start(receive, mock, asked) {
  const has = (key) => asked.has(key);
  const mode = asked.get("mode") ?? "shop";
  const set = SETS[mode] ?? SETS.shop;
  const slow = Number(asked.get("wait")) || 120;
  const many = Number(asked.get("many")) || 0;
  figure();

  const parts = set.names.map((name, index) => ({ ...PARTS.find((part) => part.name === name), index, price: mode === "creation" ? 0 : (PRICES[name] ?? 500) }));
  const skin = Object.fromEntries(PARTS.flatMap((part) => part.rows.map((row) => [row.key, row.how === "percent" ? 50 : row.min === -1 ? -1 : 0])));
  Object.assign(skin, { torso_1: 14, torso_2: 2, tshirt_1: 15, pants_1: 8, pants_2: 1, shoes_1: 7, hair_1: 12, hair_color_1: 6, mom: 21, dad: 4 });
  let owned = { ...skin };
  const worn = { ...skin };
  const colours = (part) => (worn[part.piece] < 0 ? 0 : (worn[part.piece] * 7 + 5) % 23);
  const limits = () => Object.fromEntries(parts.flatMap((part) => part.rows.map((row) => [row.key, row.how === "colour" ? colours(part) : row.how === "tint" ? 63 : row.how === "opacity" || row.how === "shape" ? 10 : row.how === "percent" ? 100 : (ENDS[row.key] ?? 14)])));
  const names = [["torso", 16, pick("Denim jacket", "แจ็กเก็ตยีนส์")], ["torso", 23, pick("Hoodie", "ฮู้ด")], ["torso", 55, pick("Police shirt", "เสื้อตำรวจ")], ["hat", 46, pick("Police cap", "หมวกตำรวจ")]];
  if (has("long")) names.push(["torso", 17, LONG]);
  const police = pick("Police from grade 1", "ตำรวจ ตั้งแต่ยศ 1");
  const locks = [{ part: "torso", sex: 0, pieces: [18, 55, 56], why: has("long") ? `${police}, ${LONG}, ${LONG}` : police }, { part: "torso", sex: 0, pieces: [20], colours: [1, 3], why: "VIP" }, { part: "hat", pieces: [46], why: police }];

  const clothesOf = (from) => Object.fromEntries(PARTS.filter((part) => ["clothes", "extras"].includes(part.group)).flatMap((part) => [part.piece, part.colour]).map((key) => [key, from[key]]));
  let closet = {
    slots: has("full") ? 4 : Math.max(5, many + 2),
    list: has("empty") ? [] : [
      { id: 1, name: pick("Every day", "ใส่ทุกวัน"), sex: 0, clothes: clothesOf(owned) },
      { id: 2, name: has("long") ? LONG : pick("Night out", "เที่ยวกลางคืน"), sex: 0, clothes: clothesOf({ ...owned, torso_1: 23, pants_1: 24, shoes_1: 10 }) },
      { id: 3, name: pick("On duty", "ชุดเข้าเวร"), sex: 0, clothes: clothesOf({ ...owned, torso_1: 55 }), shut: "torso" },
      { id: 4, name: pick("Summer dress", "ชุดหน้าร้อน"), sex: 1, clothes: clothesOf(owned) },
      ...Array.from({ length: many }, (_, i) => ({ id: 10 + i, name: `${pick("Outfit", "ชุดที่")} ${i + 1}`, sex: 0, clothes: clothesOf({ ...owned, torso_1: i + 30 }) })),
    ],
  };
  const jobs = [["police", pick("Police", "ตำรวจ"), 5], ["ambulance", pick("Ambulance", "หมอ"), 4], ["mechanic", pick("Mechanic", "ช่าง"), 3], ["taxi", pick("Taxi", "แท็กซี่"), 2], ["council", pick("City council", "สภาเมือง"), 3], ["miner", pick("Miner", "คนงานเหมือง"), 0]].map(([name, label, top]) => ({ name, label, grades: Array.from({ length: top + 1 }, (_, i) => ({ name: i, label: `${pick("Rank", "ยศ")} ${i + 1}` })) }));
  const whoText = (who) => who.map((row) => (row[0] === 5 ? locale.ui.nobody : row[0] === 1 && row[2] > 0 ? `${row[3]} ${pick("from grade", "ตั้งแต่ยศ")} ${row[2]}` : row[3])).join(", ");
  const staffLock = (id, part, sex, piece, colour, who) => ({ id, part, sex, pieces: [piece], colours: colour == null ? undefined : [colour], who, why: whoText(who), by: "Mara Lindholm", at: now - id * 7200 });
  const staffLocks = has("empty") ? [] : [
    staffLock(1, "torso", 0, 18, null, [[1, "police", 1, jobs[0].label]]),
    staffLock(2, "torso", 0, 20, 3, [[3, "vip", 1, "VIP"], [1, "ambulance", 0, jobs[1].label]]),
    staffLock(3, "hat", 1, 46, null, [[1, "police", 0, jobs[0].label]]),
    staffLock(4, "vest", 0, 12, null, [[2, 7, 1, has("long") ? LONG : pick("Harbour Hawks", "เหยี่ยวท่าเรือ")]]),
    staffLock(5, "mask", 0, 51, null, [[5, "", 0]]),
    ...Array.from({ length: many }, (_, i) => staffLock(20 + i, ["torso", "pants", "shoes", "bags"][i % 4], i % 2, 30 + i, i % 3 ? null : i % 5, [[1, jobs[i % 6].name, i % 3, jobs[i % 6].label]])),
  ];
  const people = [["May Sutherland", "เมย์ เกษม"], ["Theo Barnes", "ธีรภัทร วงศ์สว่าง"], ["Tom Tanner", "ต้น ทองดี"], ["Noah Reed", "นนท์ ศรีสุข"]].map(([en, th], i) => ({ id: [4, 17, 128, 1042][i], name: pick(en, th) }));
  if (has("long")) people.push({ id: 2047, name: LONG });
  for (let i = 0; i < many; i += 1) people.push({ id: 200 + i, name: `${pick("Player", "ผู้เล่น")} ${i + 1}` });
  const rights = Object.fromEntries(["open", "lock", "unlock", "copy", "put", "give", "store", "text"].map((key) => [key, !(asked.get("no") ?? "").split(",").includes(key)]));
  const wallet = { cash: has("poor") ? 90 : 3150, bank: has("poor") ? 0 : 84250 };

  let given = 0;
  const later = (msg) => setTimeout(() => receive(msg), 30);
  const own = (changes) => {
    owned = { ...owned, ...changes };
    Object.assign(worn, owned);
    later({ action: "skin", skin: { ...owned }, limits: limits() });
  };

  mock.answer = async (name, body) => {
    if (["turn", "zoom", "focus", "frame", "light", "people", "hands"].includes(name)) return { ok: true };
    if (name === "try") {
      Object.assign(worn, body.changes);
      await new Promise((done) => setTimeout(done, 20));
      return { ok: true, limits: limits(), ...("sex" in body.changes ? { pieces: names } : {}) };
    }
    await new Promise((done) => setTimeout(done, slow));
    if (has("fail")) return { ok: false, text: locale[asked.get("fail")] ?? locale.failed };
    if (name === "buy") {
      const sum = parts.filter((part) => part.rows.some((row) => row.key in body.changes)).reduce((all, part) => all + part.price, 0);
      wallet[body.way] -= sum;
      own(body.changes);
      later({ action: "money", ...wallet });
      if (mode === "creation") later({ action: "close" });
    } else if (name === "wear") own(closet.list.find((row) => row.id === body.id).clothes);
    else if (["save", "store"].includes(name)) closet = { ...closet, list: [...closet.list, { id: now + closet.list.length, name: body.name, sex: owned.sex, clothes: clothesOf(owned) }] };
    else if (name === "rename") closet = { ...closet, list: closet.list.map((row) => (row.id === body.id ? { ...row, name: body.name } : row)) };
    else if (name === "delete") closet = { ...closet, list: closet.list.filter((row) => row.id !== body.id) };
    else if (name === "slot") {
      closet = { ...closet, slots: closet.slots + 1 };
      wallet[body.way] -= 5000;
      later({ action: "money", ...wallet });
    } else if (name === "near") return { ok: true, value: has("empty") ? [] : people.slice(0, 3) };
    else if (name === "players") return { ok: true, value: people.filter((one) => `${one.id} ${one.name}`.toLowerCase().includes(body.text.toLowerCase())) };
    else if (name === "copy") return { ok: true, value: { id: body.id, name: people.find((one) => one.id === body.id)?.name ?? "", sex: body.id === 17 ? 1 : 0, clothes: clothesOf({ ...owned, torso_1: 111, torso_2: 3, pants_1: 31, helmet_1: 12, watches_1: 4 }) } };
    else if (name === "put") own({ torso_1: 111 });
    else if (name === "lock") {
      const there = staffLocks.find((lock) => lock.sex === body.sex && lock.part === body.part && lock.pieces[0] === body.piece && (lock.colours?.[0] ?? null) === body.colour);
      const lock = staffLock(there?.id ?? 900 + staffLocks.length, body.part, body.sex, body.piece, body.colour, body.who);
      if (there) staffLocks[staffLocks.indexOf(there)] = lock;
      else staffLocks.push(lock);
      later({ action: "lock", lock });
    } else if (name === "unlock") later({ action: "lock", gone: body.id });
    if (["put", "give", "undo"].includes(name)) later({ action: "undo", left: (given = Math.max(0, given + (name === "undo" ? -1 : 1))) });
    if (mode !== "staff" && ["save", "rename", "delete", "slot"].includes(name)) later({ action: "closet", closet });
    return { ok: true };
  };

  const title = set.title;
  const open = () =>
    receive({
      action: "open", name: mode === "shop" ? "clothes" : mode, mode: ["closet", "creation", "staff"].includes(mode) ? mode : "shop", title: has("long") ? LONG : locale.ui[title], icon: set.icon, locale: locale.ui, currency: "$",
      idle: null, look: { side: asked.get("side") ?? "right", scale: Number(asked.get("scale")) || 1 }, pictures: has("pictures") ? { path: "/none", ext: ".png" } : null, search: true, first: mode === "staff" ? "torso" : undefined, parts, once: null, pay: has("cash") ? { cash: true } : { cash: true, bank: true },
      ...wallet, skin: { ...owned }, limits: limits(), palettes: PALETTES, pieces: names, locks: mode === "staff" ? [] : locks, showLocked: !has("hide"), canLock: !has("nolocks"), view: { turn: true, zoom: true, light: true, people: true, bright: 4, hide: true },
      closet: ["creation", "staff"].includes(mode) ? null : closet, rules: { save: true, buy: true, send: true, most: 15, price: 5000 },
      staff: mode === "staff" ? { rights, locks: staffLocks.map((lock) => ({ ...lock })), fixed: has("empty") ? [] : [{ id: "c1", part: "torso", pieces: [55, 60, 61, 62], why: police }, { id: "c2", part: "mask", sex: 1, pieces: [52], colours: [0, 2], why: "VIP" }], jobs, gangs: [{ name: 7, label: pick("Harbour Hawks", "เหยี่ยวท่าเรือ") }], ranks: [{ name: "vip", label: "VIP", most: 3 }], target: has("target") ? 4 : null } : null,
    });
  window.reopen = open;
  window.shut = () => receive({ action: "close" });
  if (!has("offer") || mode !== "shop" || asked.has("mode")) open();
  if (has("offer")) setTimeout(() => receive({ action: "offer", offer: { name: has("long") ? LONG : people[0].name, outfit: has("long") ? LONG : pick("Night out", "เที่ยวกลางคืน"), seconds: 20, yes: "E", no: "Q" }, locale: locale.ui, side: "right" }), 200);
}
