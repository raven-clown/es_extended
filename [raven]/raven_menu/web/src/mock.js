// Stands in for the game while the page is developed: ?menu=skin&lang=th. The arrow keys, Enter and Backspace work

const TEXTS = {
  en: { count: "%d of %d", empty: "Nothing here", adjust: "Change", choose: "Choose", back: "Back", close: "Close", line: "New line", accept: "OK", cancel: "Cancel", bad_number: "Type a number above 0" },
  th: { count: "%d จาก %d", empty: "ไม่มีรายการ", adjust: "ปรับ", choose: "เลือก", back: "กลับ", close: "ปิด", line: "ขึ้นบรรทัดใหม่", accept: "ตกลง", cancel: "ยกเลิก", bad_number: "ใส่ตัวเลขที่มากกว่า 0" },
};
const KEYS = { up: "UP", down: "DOWN", left: "LEFT", right: "RIGHT", enter: "RETURN", back: "BACK" };

const slider = (label, value, max) => ({ label, slide: true, value, max });
const SKIN = "มุมกล้อง 1 2|เพศ 0 1|ทรงผม 24 76|ทรงผมเสริม 0 20|สีผม 7 63|ไฮไลต์ผม 12 63|คิ้ว 11 33|สีคิ้ว 4 63|เครา 6 28|ความหนาเครา 5 10|เสื้อ 132 420|ลายเสื้อ 2 15|แขน 4 190|เสื้อใน 15 180|กางเกง 48 170|ลายกางเกง 1 15|รองเท้า 13 120|ลายรองเท้า 0 15|หน้ากาก 0 210|หมวก 8 180|แว่นตา 5 45|ต่างหู 2 40|นาฬิกา 3 40|กำไล 0 12|กระเป๋า 0 110|สร้อยคอ 7 150|เกราะ 0 30|ตราหน้าอก 0 60";

const MENUS = {
  skin: () => ({
    title: "แต่งตัว",
    rows: SKIN.split("|").map((one) => {
      const part = one.split(" ");
      return slider(part.slice(0, -2).join(" "), Number(part.at(-2)), Number(part.at(-1)));
    }),
  }),
  medic: () => ({
    title: "หน่วยแพทย์",
    rows: [{ label: "ดูบัตร" }, { label: "ชุบ", right: "ชุดแพทย์ 6", open: "revive" }, { label: "ชุบหมู่", right: "ใกล้ตัว 3" }, { label: "เติมเลือด" }, { label: "น้ำเกลือ", right: "เหลือ 2" }, { label: "ใส่บิล", open: "bill" }, { label: "ตารางเวร", open: "duty" }, { label: "ปลดอุ้ม" }, { label: "รวบศพ" }],
  }),
  revive: () => ({
    title: "ชุบ",
    rows: ["ในเมือง 1,500", "นอกเมือง 2,000", "เมืองบน 2,500", "งานดำ 2,000", "พื้นที่เข้าถึงยาก 3,500"].map((one) => ({ label: one.split(" ")[0], right: one.split(" ")[1], strong: true })),
  }),
  colors: () => ({
    title: 'Shop <span style="color:green">open</span>',
    rows: [
      { label: 'Bread <span style="color:green;">$5</span>' },
      { label: '<b>Water</b> <span style="color:red">sold out</span>' },
      { label: '<img src=x onerror="document.title=1">Phone <i>new</i>' },
      { label: "A very long name of an item that a script wrote without thinking about the width of the window at all" },
      { label: "Amount", slide: true, value: 1, max: 100000 },
      { label: "Colour", slide: true, value: 0, options: ["Red", "Midnight blue", "A colour with a long name"] },
      { label: "Another very long label beside a slider that has a wide number", slide: true, value: 50000, max: 100000 },
      { label: "No end", slide: true, value: 3 },
      { label: "Long text", right: "A text on the right that is far too long" },
    ],
  }),
  empty: () => ({ title: "Garage", rows: [] }),
  one: () => ({ title: "Yes?", rows: [{ label: "OK" }] }),
  big: () => ({ title: "5,000 rows", rows: Array.from({ length: 5000 }, (_, i) => ({ label: `Row ${i + 1}`, right: `${i * 7}` })) }),
  bill: () => ({ kind: "dialog", title: "จำนวนเงินในบิล" }),
  note: () => ({ kind: "dialog", title: "บันทึกอาการ", big: true, value: "ผู้ป่วยรู้สึกตัวดี" }),
  longask: () => ({ kind: "dialog", title: "How much do you want to pay for this <span style='color:orange'>very rare</span> vehicle that somebody else also would like to have right now?" }),
  duty: () => ({
    kind: "list",
    title: "ตารางเวร",
    head: ["ชื่อ", "ยศ", "สถานะ", "จัดการ"],
    rows: Array.from({ length: 48 }, (_, i) => [
      ["Somchai Jaidee", "Mali Srisuk", "Alexander Montgomery-Featherstonehaugh", "Ton"][i % 4],
      ["หัวหน้าแพทย์", "แพทย์", "ผู้ช่วย"][i % 3],
      i % 3 ? '<span style="color:green">เข้าเวร</span>' : "ออกเวร",
      "{{เลื่อนขั้น|promote}} {{ไล่ออก|fire}}",
    ]),
  }),
  short: () => ({ kind: "list", title: "", head: ["Name", ""], rows: [["Ann", "{{Give|give}}"], ["Bob", "{{Give|give}}"]] }),
  nobody: () => ({ kind: "list", title: "Employees", head: ["Name", "Grade", ""], rows: [] }),
};

let app;
let wanted;
let last = 0;
let entered = 0;
const stack = [];
export const log = [];

function wire(row) {
  const out = { label: row.label, right: row.right, strong: row.strong };
  if (row.slide) {
    const max = row.options ? row.options.length - 1 : row.max;
    out.value = row.options ? row.options[row.value] : String(row.value);
    out.less = row.value > 0;
    out.more = max !== undefined && row.value < max;
    if (!row.options && max !== undefined) {
      out.fill = row.value / max;
      out.digits = String(max).length;
    }
  }
  return out;
}

export function open(name, align = wanted.get("align")) {
  const menu = { name, id: ++last, at: 1, kind: "default", ...MENUS[name]() };
  stack.push(menu);
  const message = { action: "open", id: menu.id, key: `mock/${name}`, kind: menu.kind, title: menu.title };
  if (menu.kind === "dialog") Object.assign(message, { align: "center", width: 520, big: menu.big === true, value: menu.value });
  else if (menu.kind === "list") Object.assign(message, { align: "center", width: 1240, shown: 10, head: menu.head, rows: menu.rows, turn: 1 });
  else {
    menu.at = Math.min(Number(wanted.get("at")) || 1, menu.rows.length);
    Object.assign(message, { align: align || "top-left", width: 430, shown: 10, rows: menu.rows.map(wire), at: menu.at, keys: KEYS });
  }
  app.handle(message);
}

export function close() {
  const menu = stack.pop();
  if (menu) app.handle({ action: "close", id: menu.id });
}

export function press(name, held = false) {
  const menu = stack.at(-1);
  if (menu?.kind !== "default") return;
  const quick = held || undefined;
  if (name === "up" || name === "down") {
    let to = menu.at + (name === "down" ? 1 : -1);
    if (to < 1 || to > menu.rows.length) {
      if (held || menu.rows.length < 2) return;
      to = to < 1 ? menu.rows.length : 1;
    }
    menu.at = to;
    app.handle({ action: "move", id: menu.id, at: to, quick });
  } else if (name === "left" || name === "right") {
    const row = menu.rows[menu.at - 1];
    const by = name === "right" ? 1 : -1;
    const state = row && wire(row);
    if (!row?.slide || !(by > 0 ? state.more : state.less)) return;
    row.value += by;
    app.handle({ action: "turn", id: menu.id, at: menu.at, row: wire(row), by, quick });
  } else if (name === "enter") {
    if (performance.now() - entered < 150) return;
    entered = performance.now();
    app.handle({ action: "press", id: menu.id });
    const next = menu.rows[menu.at - 1]?.open;
    if (next) open(next);
  } else if (stack.length > 1) close();
}

export function refresh(rows) {
  const menu = stack.at(-1);
  const before = menu.rows.map(wire);
  menu.rows = rows;
  menu.at = Math.max(1, Math.min(menu.at, rows.length));
  const changed = rows.map((row, i) => [i + 1, wire(row)]).filter(([i, row]) => JSON.stringify(row) !== JSON.stringify(before[i - 1]));
  app.handle({ action: "refresh", id: menu.id, count: rows.length, at: menu.at, rows: changed });
}

export function answer(name, data) {
  log.push([name, data]);
  if (name === "submit") {
    const menu = stack.at(-1);
    if (menu?.big ? !data.value : !(Number(data.value) > 0)) return { refused: "bad_number" };
    close();
  } else if (name === "cancel") close();
  return {};
}

export function start(target, query) {
  app = target;
  wanted = query;
  const lang = TEXTS[query.get("lang")] ?? TEXTS.th;
  const off = (query.get("off") ?? "").split(",");
  app.handle({
    action: "setup",
    texts: lang,
    scale: Number(query.get("scale")) || 1,
    motion: query.has("motion") ? Number(query.get("motion")) : 1,
    margin: { x: 44, y: 44, places: { "bottom-left": { x: 44, y: 260 } } },
    letters: { line: 1000, big: 10000 },
    on: { colors: !off.includes("colors"), counter: !off.includes("counter"), hints: !off.includes("hints") },
  });
  const names = { ArrowUp: "up", ArrowDown: "down", ArrowLeft: "left", ArrowRight: "right", Enter: "enter", Backspace: "back" };
  window.addEventListener("keydown", (event) => {
    const front = stack.at(-1);
    if (front?.kind === "default" && names[event.key]) press(names[event.key], event.repeat);
  });
  window.menu = { open, close, press, refresh, log, stack };
  for (const name of (query.get("menu") ?? "skin").split(",")) open(name);
}
