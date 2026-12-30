import source from "@locale?raw";

// Only for `npm run dev`. many, empty, long, one, trip, side, scale, fail=<key>, slow=<ms>, img=<folder with pictures>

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
    const map = {};
    i += 1;
    for (;;) {
      skip();
      if (text[i] === "}") break;
      const key = /^(\w+)\s*=/.exec(text.slice(i, i + 60));
      i += key[0].length;
      skip();
      map[key[1]] = text[i] === "{" ? table() : string();
      skip();
      if (text[i] === ",") i += 1;
    }
    i += 1;
    return map;
  };
  return table();
}

const locale = readLua(source);
const thai = /[ก-๛]/.test(JSON.stringify(locale));
const pick = (en, th) => (thai ? th : en);
const LONG = pick("The old lighthouse behind the third pier of the fishing village", "ประภาคารเก่าหลังท่าเรือที่สามของหมู่บ้านชาวประมงฝั่งตะวันตก");

const ZONES = [
  ["city", "City", [["Legion Square", pick("The middle of the city", "ใจกลางเมือง"), "city", 100], ["Pillbox hospital", pick("By the main entrance", "หน้าทางเข้าหลัก"), "house", 50], ["Airport", pick("Arrivals, by the taxis", "ขาเข้า ข้างจุดจอดแท็กซี่"), "airport", 250], ["Arena", pick("Open in the evening", "เปิดช่วงเย็น"), "arena", 200], ["Vespucci beach", pick("Sand, sun and the pier", "หาดทรายกับสะพานปลา"), "beach", 0], ["Harbor", pick("Between ships and cranes", "ท่ามกลางเรือและเครน"), "harbor", 150]]],
  ["north", "North", [["Sandy Shores", pick("Dust and wide roads", "ฝุ่น รถบ้าน และถนนกว้าง"), "desert", 400], ["Paleto Bay", pick("Between forest and sea", "ระหว่างป่ากับทะเล"), "mountain", 600]]],
  ["work", "Work", [["Quarry", pick("Stone for whoever has the level", "เหมืองหินสำหรับคนเลเวลถึง"), "desert", 0], ["Freight yard", pick("Goods in, goods out", "ของเข้า ของออก"), "harbor", 80], ["Warehouse", "", "city", 80]]],
  ["events", "Events", [["Main stage", pick("The next show is tonight", "การแสดงรอบต่อไปคืนนี้"), "arena", 0]]],
];

export function start(receive, mock, asked) {
  const has = (name) => asked.has(name);
  let index = 0;
  let zones = ZONES.map(([name, label, list]) => ({ name, label, list: list.map(([label, text, scene, price]) => ({ index: (index += 1), label, text, scene, price, image: has("img") ? `${asked.get("img")}/${scene}.webp` : undefined })) }));
  if (has("long")) {
    Object.assign(zones[0].list[0], { label: LONG, text: LONG, price: 125000000 });
    zones[1].label = pick("Northern districts", "เขตชนบททางเหนือ");
  }
  if (has("many")) {
    zones[0].list = Array.from({ length: 5 }, () => zones[0].list).flat().map((card) => ({ ...card, index: (index += 1) }));
    zones = [...zones, ...["Islands", "Racing", "Gangs", "Training", "Shops"].map((label) => ({ name: label, label, list: [{ ...zones[1].list[0], index: (index += 1) }] }))];
  }
  if (has("one")) zones = [zones[1]];

  const all = has("empty") ? [] : zones.flatMap((zone) => zone.list);
  const WHY = { Arena: ["closed", Number(asked.get("opens") ?? 4210)], Harbor: ["wait", 42], Quarry: ["level", 0], "Freight yard": ["no_item", 0], "Main stage": ["not_your_job", 0], Airport: has("long") ? ["passenger", 0] : [] };
  const states = () => all.map((card) => {
    const [why, seconds = 0] = WHY[card.label] ?? [];
    return { index: card.index, why, seconds, text: why && locale[why].replace("%s", pick("Freight pass", "บัตรผ่านท่าเรือ")) };
  });

  const trip = (seconds) => receive({ action: "trip", locale: locale.ui, look: { side: asked.get("side") }, label: has("long") ? LONG : "Legion Square", seconds, key: "X" });
  mock.answer = async (name, body) => {
    await new Promise((done) => setTimeout(done, Number(asked.get("slow") ?? 150)));
    if (name === "look") {
      delete WHY.Arena;
      return { ok: true, states: states() };
    }
    if (has("fail")) return { ok: false, text: locale[asked.get("fail")] ?? locale.refused };
    receive({ action: "close" });
    trip(5);
    setTimeout(() => receive({ action: "trip_over" }), 5000);
    return { ok: true, index: body.index };
  };

  window.open_again = () => receive({ action: "open", locale: locale.ui, currency: "$", look: { side: asked.get("side") ?? "center", scale: Number(asked.get("scale") ?? 1) }, images: {}, zones, states: states() });
  window.close_it = () => receive({ action: "close" });
  if (has("trip")) trip(Number(asked.get("trip") || 5));
  else window.open_again();
}
