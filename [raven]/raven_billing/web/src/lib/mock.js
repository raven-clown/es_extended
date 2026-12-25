import source from "@locale?raw";
import { owed } from "./rules.js";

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
const thai = /[ก-๛]/.test(locale.key_bills);
const pick = (en, th) => (thai ? th : en);
const now = () => Math.floor(Date.now() / 1000);
const wait = (ms) => new Promise((done) => setTimeout(done, ms));

const police = pick("Police", "กรมตำรวจ");
const doctor = pick("Medical service", "โรงพยาบาล");
const garage = pick("Workshop", "อู่ซ่อมรถ");
const words = {
  speeding: pick("Speeding", "ขับรถเร็ว"),
  weapon: pick("Illegal weapon", "พกอาวุธ"),
  parking: pick("Wrong parking", "จอดในที่ห้ามจอด"),
  treatment: pick("Treatment", "ค่ารักษา"),
  repair: pick("Repair", "ซ่อมรถ"),
  tow: pick("Towing", "ลากรถ"),
};
const place = pick("Vespucci Boulevard", "ลีเจียนสแควร์");

function bill(id, sender, lines, rest = {}) {
  return { id, kind: "fine", sender, lines: lines.map(([label, amount]) => ({ label, amount })), amount: lines.reduce((sum, line) => sum + line[1], 0), paid: 0, held: 0, state: "open", left: 0, at: now() - 900, ...rest };
}

export function start(receive, mock, asked) {
  const many = Number(asked.get("many")) || 0;
  const slow = Number(asked.get("wait")) || 120;
  const has = (key) => asked.has(key);
  const common = { locale: locale.ui, months: locale.months, currency: "$", look: { scale: Number(asked.get("scale")) || 1, side: asked.get("side") || "center" }, idle: null, most: 1e8 };

  const world = {
    cash: has("poor") ? 120 : 3150,
    bank: has("poor") ? 900 : 84250,
    plan: has("plan") ? { left: 2, seconds: 81000, amount: 24800 } : false,
    bills: has("empty") ? [] : has("rich") || has("plan") ? [
      bill(4182, police, [[words.speeding, 5000], [words.weapon, 50000]], { paid: has("plan") ? 24800 : 0, argue: has("nodispute") ? null : 158400, plan: has("plan"), who: pick("Nolan P.", "ร.ต.อ. นนท์"), where: place, note: pick("Checkpoint, 184 in an 80 zone", "ตรวจที่ด่าน ขับ 184 ในเขต 80") }),
      bill(4179, doctor, [[words.treatment, 6400]], { kind: "invoice", left: 1100, plan: has("plan"), fight: "open", who: pick("Dr. Pim S.", "หมอพิม"), where: place }),
      bill(4177, police, [[words.parking, 12000]], { left: 0, plan: has("plan"), fight: "lowered", fee: 1000, verdict: pick("The camera had the wrong lane, so it costs half", "กล้องจับผิดเลน เลยลดให้ครึ่งหนึ่ง"), who: pick("Nolan P.", "ร.ต.อ. นนท์"), where: place }),
      bill(4170, garage, [[words.repair, 1800]], { kind: "invoice", plan: has("plan"), left: 1500, fight: "kept", who: pick("Benny K.", "ช่างเบน"), where: place }),
    ] : [
      bill(4182, police, [[words.speeding, 3000], [words.weapon, 20000]], { paid: 9400, argue: 158400, who: pick("Nolan P.", "ร.ต.อ. นนท์"), where: place, note: pick("Checkpoint, 184 in an 80 zone", "ตรวจที่ด่าน ขับ 184 ในเขต 80") }),
      bill(4179, doctor, [[words.treatment, 2500]], { kind: "invoice", left: 1100, who: pick("Dr. Pim S.", "หมอพิม"), where: place }),
      bill(4185, garage, [[words.repair, 1800], [words.tow, 600]], { kind: "invoice", state: "asked", left: 96, who: pick("Benny K.", "ช่างเบน"), where: place }),
    ],
    over: has("empty") ? [] : [
      bill(4101, garage, [[words.repair, 1800]], { state: "paid", closed: now() - 3 * 86400 }),
      bill(4077, police, [[words.parking, 500]], { state: "paid", auto: true, argue: 40000, closed: now() - 5 * 86400 }),
      bill(4052, doctor, [[words.treatment, 2500]], { state: "paid", closed: now() - 6 * 86400, fight: "kept", verdict: pick("The doctor was on the way for twenty minutes", "หมอออกไปรับถึงที่ ใช้เวลายี่สิบนาที") }),
      bill(4020, police, [[words.speeding, 3000]], { state: "cancelled", closed: now() - 8 * 86400 }),
      bill(3990, garage, [[words.tow, 700]], { state: "declined", closed: now() - 9 * 86400 }),
    ],
  };
  if (many) {
    const long = pick("Reckless driving in front of the hospital with a vehicle that is not registered", "ขับรถประมาทหวาดเสียวหน้าโรงพยาบาลด้วยรถที่ไม่ได้จดทะเบียนและไม่มีใบขับขี่");
    world.bills = Array.from({ length: many }, (_, i) =>
      bill(5000 + i, i % 3 ? police : garage, i % 4 ? [[words.speeding, 3000 + i * 731]] : [[long, 99999999], [words.weapon, 1]], { left: i * 777, paid: i % 5 ? 0 : 1200, held: i === 2 ? 300 : 0, state: i === 3 ? "cancelling" : "open", who: pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล"), where: place }),
    );
    world.over = Array.from({ length: 20 }, (_, i) => bill(4900 - i, police, [[i % 6 ? words.parking : long, 500 + i]], { state: "paid", auto: i % 2 === 0, closed: now() - i * 40000 }));
  }
  const accounts = has("poor") ? [] : Array.from({ length: many ? 5 : 1 }, (_, i) => ({ number: String(1109033211 + i), name: i ? pick(`Savings ${i}`, `ออมทรัพย์ ${i}`) : pick("Boat", "ค่าเรือ"), balance: 310000 + i }));
  const update = () => receive({ action: "bills", bills: world.bills.map((b) => ({ ...b })), cash: world.cash, bank: world.bank, plan: world.plan });

  function pay(row, amount, from) {
    let left = amount;
    const take = (key) => {
      const part = Math.min(left, world[key]);
      world[key] -= part;
      left -= part;
    };
    if (from !== "bank") take("cash");
    if (from !== "cash") take("bank");
    row.paid += amount;
    if (row.paid >= row.amount) {
      world.bills = world.bills.filter((b) => b !== row);
      world.over.unshift({ ...row, state: "paid", closed: now() });
    }
  }

  const people = has("alone") ? [] : [
    { id: 12, name: pick("Theo Winter", "ธีรภัทร วงศ์สว่าง"), owes: 1 },
    { id: 31, name: pick("May Kessler", "เมย์ เกษม"), owes: 0 },
    { id: 44, name: pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล"), owes: 4 },
    ...Array.from({ length: many }, (_, i) => ({ id: 60 + i, name: `Player ${i + 1}`, owes: i % 3 })),
  ].slice(0, has("one") ? 1 : 99);

  const longName = pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล");
  const dispute = (id, name, lines, text, rest) => ({ ...bill(id, police, lines), name, text, who: pick("Nolan P.", "ร.ต.อ. นนท์"), where: place, asked: 5000, mine: false, passed: false, ...rest });
  let cases = has("empty") ? [] : [
    dispute(4182, pick("Theo Winter", "ธีรภัทร วงศ์สว่าง"), [[words.speeding, 3000], [words.weapon, 20000]], pick("I was not armed. The officer took the bag of my passenger and wrote it on me.", "ผมไม่ได้พกอาวุธ เจ้าหน้าที่ค้นกระเป๋าของคนนั่งข้างแล้วมาเขียนใส่ชื่อผม"), { paid: 21000, note: pick("Checkpoint, 184 in an 80 zone", "ตรวจที่ด่าน ขับ 184 ในเขต 80") }),
    dispute(4180, pick("May Kessler", "เมย์ เกษม"), [[words.parking, 500]], pick("There was no sign.", "ตรงนั้นไม่มีป้าย"), { mine: true }),
    dispute(4166, longName, Array.from({ length: 6 }, (_, i) => [words.parking, 99999 + i]), pick("Everything is wrong here. ", "ผิดหมดทุกอย่างเลยครับ ").repeat(8), { paid: 300000, note: pick("Third time this week in front of the hospital, was asked to leave twice", "ครั้งที่สามในสัปดาห์นี้หน้าโรงพยาบาล เตือนให้ย้ายแล้วสองรอบ") }),
    dispute(4150, "Ada Moss", [[words.speeding, 3000]], pick("My car was at the workshop.", "รถผมอยู่ที่อู่"), { passed: true }),
  ];
  const debtors = has("empty") ? [] : [
    [pick("Theo Winter", "ธีรภัทร วงศ์สว่าง"), 6, 4, 184500, true], [longName, 12, 19, 99999999, false], [pick("May Kessler", "เมย์ เกษม"), 3, 2, 42000, true], ["Ada Moss", 1, 1, 12500, false],
    [pick("Jonas Reed", "จอม ริมทาง"), 0, 3, 9300, true], ...Array.from({ length: many || 3 }, (_, i) => [`Player ${i + 1}`, i % 9, 1 + (i % 4), 8000 - i * 37, i % 3 === 0]),
  ].sort((a, b) => b[3] - a[3]).map(([name, days, count, sum, here], i) => ({ uid: i + 1, name, days, count, owed: sum, since: now() - days * 86400 - 3600, here }));

  const answers = {
    async pay({ id, amount, from }) {
      await wait(slow);
      const row = world.bills.find((b) => b.id === id);
      if (has("fail")) return { ok: false, text: locale.no_money };
      if (has("waits")) return { ok: false, waits: true, text: locale.pay_waits };
      const sum = amount ?? owed(row);
      pay(row, sum, from);
      setTimeout(update, 50);
      return { ok: true, amount: sum };
    },
    async payAll({ from }) {
      await wait(slow);
      let sum = 0;
      for (const row of world.bills.filter((b) => b.state === "open")) {
        sum += owed(row);
        pay(row, owed(row), from);
      }
      setTimeout(update, 50);
      return { ok: true, amount: sum };
    },
    async accept({ id }) {
      await wait(slow);
      Object.assign(world.bills.find((b) => b.id === id), { state: "open", left: 1800 });
      setTimeout(update, 50);
      return { ok: true };
    },
    async decline({ id }) {
      await wait(slow);
      const row = world.bills.find((b) => b.id === id);
      world.bills = world.bills.filter((b) => b !== row);
      world.over.unshift({ ...row, state: "declined", closed: now() });
      setTimeout(update, 50);
      return { ok: true };
    },
    async history({ before }) {
      await wait(slow);
      if (!before) return { ok: true, rows: world.over.slice(0, 20), more: false };
      return { ok: true, more: before > 4860, rows: Array.from({ length: 20 }, (_, i) => bill(before - 1 - i, police, [[words.parking, 300]], { state: "paid", closed: now() - 20 * 86400 })) };
    },
    async plan({ id, count, from }) {
      await wait(slow);
      if (has("fail")) return { ok: false, text: locale.no_money };
      const rows = world.bills.filter((b) => b.state === "open" && (!id || b.id === id));
      const all = rows.reduce((sum, row) => sum + owed(row), 0);
      let left = Math.ceil(all / count);
      const next = Math.ceil((all - left) / (count - 1));
      const first = left;
      for (const row of rows) {
        const part = Math.min(left, owed(row));
        if (part > 0) pay(row, part, from);
        left -= part;
        row.plan = true;
      }
      world.plan = { left: count - 1, seconds: 86400, amount: next };
      setTimeout(update, 50);
      return { ok: true, amount: first };
    },
    async dispute({ id }) {
      await wait(slow);
      if (has("fail")) return { ok: false, text: locale.dispute_gone };
      const row = [...world.bills, ...world.over].find((b) => b.id === id);
      Object.assign(row, { argue: null, fight: "open" });
      setTimeout(update, 50);
      return { ok: true };
    },
    async judge({ id }) {
      await wait(slow);
      if (has("fail")) return { ok: false, text: locale.agency_poor };
      cases = cases.filter((entry) => entry.id !== id);
      setTimeout(() => receive({ action: "disputes", disputes: cases }), 50);
      return { ok: true, amount: 0 };
    },
    async debtors({ from }) {
      await wait(slow);
      return { ok: true, rows: debtors.slice(from, from + 20), more: debtors.length > from + 20 };
    },
    async issue() {
      await wait(slow);
      return has("fail") ? { ok: false, text: locale.again.replace("%s", "9") } : { ok: true, id: 4186 };
    },
  };
  const known = Array.from({ length: many || 6 }, (_, i) => ({
    person: { identifier: `char${1 + (i % 3)}:${(7919 * (i + 11)).toString(16).padStart(12, "a4c")}`, name: [pick("Theo Winter", "ธีรภัทร วงศ์สว่าง"), pick("May Kessler", "เมย์ เกษม"), longName, "Ada Moss"][i] ?? `Player ${i + 1}`, id: i % 3 === 2 ? undefined : 12 + i * 7 },
    bills: i === 1 ? [] : (many ? world.bills : world.bills.slice(0, 3 - (i % 3))).map((row, at) => ({ ...row, id: row.id + i * 40, ...(i === 0 && at === 0 ? { amount: 26000, by: pick("Sam R.", "แอดมินแซม"), why: pick("The weapon was a second one", "อาวุธมีสองชิ้น") } : {}) })),
    over: i === 1 ? [] : world.over.map((row) => ({ ...row, id: row.id - i, ...(row.state === "cancelled" ? { by: pick("Sam R.", "แอดมินแซม"), why: pick("Wrong person", "ออกผิดคน") } : {}) })),
  }));
  const personOf = (key) => known.find((entry) => entry.person.identifier === key);
  const lookAt = (entry, value) => ({ ok: true, value, person: { ...entry.person }, bills: entry.bills.map((row) => ({ ...row })), over: entry.over.slice(0, 20).map((row) => ({ ...row })), more: many > 0 });
  const holder = (id) => known.find((entry) => [...entry.bills, ...entry.over].some((row) => row.id === id));
  const shut = (entry, row, rest) => {
    entry.bills = entry.bills.filter((other) => other !== row);
    entry.over = [Object.assign(row, { closed: now(), ...rest }), ...entry.over.filter((other) => other !== row)];
  };
  const me = pick("Sam R.", "แอดมินแซม");
  Object.assign(answers, {
    async staffFind({ text }) {
      await wait(slow);
      if (has("fail")) return { ok: false, text: locale.database };
      const number = Number(text.replace("#", ""));
      const rows = known.filter((entry) => entry.person.name.toLowerCase().includes(text.toLowerCase()) || entry.person.id === number || entry.bills.some((row) => row.id === number));
      return { ok: true, more: many > 0, rows: rows.map((entry) => ({ ...entry.person, bill: entry.bills.some((row) => row.id === number) ? number : undefined, count: entry.bills.filter((row) => row.state === "open").length, owed: entry.bills.reduce((sum, row) => sum + (row.state === "open" ? owed(row) : 0), 0) })) };
    },
    async staffLook({ identifier }) {
      await wait(slow);
      return lookAt(personOf(identifier));
    },
    async staffOlder({ identifier, before }) {
      await wait(slow);
      return { ok: personOf(identifier) !== undefined, more: before > 4860, rows: Array.from({ length: 20 }, (_, i) => bill(before - 1 - i, police, [[words.parking, 300]], { state: "paid", closed: now() - 20 * 86400 })) };
    },
    async staffWrite({ identifier, amount, reason, agency }) {
      await wait(slow);
      if (has("refuse")) return { ok: false, text: locale.database };
      const entry = personOf(identifier);
      entry.bills = [bill(4190 + entry.bills.length, agency ? police : locale.ui.admin, [[reason, amount]], { kind: "admin", left: 600, who: me, at: now() }), ...entry.bills];
      return lookAt(entry, entry.bills[0].id);
    },
    async staffEdit({ id, amount, reason }) {
      await wait(slow);
      if (has("refuse")) return { ok: false, text: locale.agency_poor };
      const entry = holder(id);
      const row = [...entry.bills, ...entry.over].find((other) => other.id === id);
      const back = Math.max(0, row.paid - amount);
      Object.assign(row, { amount, paid: row.paid - back, by: me, why: reason });
      if (row.paid >= amount) shut(entry, row, { state: "paid" });
      return lookAt(entry, back);
    },
    async staffCancel({ id, reason }) {
      await wait(slow);
      if (has("refuse")) return { ok: false, waits: true, text: locale.cancel_waits };
      const entry = holder(id);
      const row = [...entry.bills, ...entry.over].find((other) => other.id === id);
      shut(entry, row, { state: "cancelled", by: me, why: reason });
      return lookAt(entry, row.paid);
    },
    async staffClear({ identifier, reason }) {
      await wait(slow);
      const entry = personOf(identifier);
      const sum = entry.bills.reduce((all, row) => all + owed(row), 0);
      for (const row of [...entry.bills]) shut(entry, row, { ...(row.paid ? { state: "paid", amount: row.paid } : { state: "cancelled" }), by: me, why: reason });
      return lookAt(entry, sum);
    },
  });
  mock.answer = (name, body) => answers[name]?.(body) ?? { ok: false };

  const slip = (data) => receive({ ...common, action: "slip", look: { side: asked.get("slip") || "right", top: has("top"), seconds: 9 }, slip: data });
  window.mock = { again: () => start(receive, mock, asked), world, update, receive, slip, near: (list) => receive({ action: "people", people: list }), people };

  const screen = asked.get("screen") || "bills";
  if (screen === "slip") return slip({ money: 3150, bank: 6250, other: 0, owed: 13600, left: 2000 });
  if (screen === "admin") {
    const names = [police, doctor, garage, ...(many ? Array.from({ length: 9 }, (_, i) => `${pick("Agency", "หน่วยงาน")} ${i + 1}`) : [])];
    const rows = [[pick("Nolan P.", "ร.ต.อ. นนท์"), police, 64, 212400, 3, 5], [pick("Dr. Pim S.", "หมอพิม"), doctor, 58, 96100, 1, 0], [pick("Benny K.", "ช่างเบน"), garage, 41, 98700, 0, 1], [pick("Iris V.", "ร.ต.ท. ไอริส"), police, 22, 61000, 6, 2], [longName, doctor, 12, 45000, 4, 0], [pick("Sam R.", "แอดมินแซม"), null, 3, 9000, 0, 0]];
    return receive({
      ...common, action: "open", screen, letters: 120, agencies: names.map((label, i) => ({ index: i + 1, label })),
      writers: has("nowriters") ? false : has("empty") ? [] : Array.from({ length: many ? 5 : 1 }, () => rows).flat().map(([name, agency, count, sum, cancelled, lowered]) => ({ name, agency, count, sum, cancelled, lowered })),
      rules: { write: !has("nowrite"), edit: !has("noedit"), cancel: !has("nocancel"), clear: !has("noclear") },
    });
  }
  if (screen === "office") {
    const days = [12400, 9100, 18800, 0, 24100, 31900, 27750, 8800, 14300, 16250, 40100, 22900, 19400, 11050];
    const writers = [[pick("Nolan P.", "ร.ต.อ. นนท์"), 64, 212400, 3, 5], [pick("Iris V.", "ร.ต.ท. ไอริส"), 41, 98700, 0, 1], [longName, 12, 45000, 4, 0], ["Cole D.", 7, 8100, 0, 0]];
    receive({
      ...common, action: "open", screen, agency: police, letters: 200, judge: !has("nojudge"),
      disputes: has("nocases") ? false : cases,
      debtors: has("nodebtors") ? false : debtors.slice(0, 20), more: debtors.length > 20,
      income: has("noincome") ? false : days.map((sum) => (has("empty") ? 0 : sum)), since: Math.floor(new Date().setHours(0, 0, 0, 0) / 1000) - 13 * 86400, held: has("empty") ? 0 : 38250, open: has("empty") ? 0 : 100412650,
      writers: has("nowriters") ? false : has("empty") ? [] : writers.map(([name, count, sum, cancelled, lowered]) => ({ name, count, sum, cancelled, lowered })),
    });
    return;
  }
  if (screen === "pad") {
    const names = pick(
      ["Speeding", "Reckless driving", "Red light", "Wrong parking", "No license", "Disorderly conduct", "Resisting an officer", "Illegal weapon"],
      ["ขับรถเร็ว", "ขับรถประมาท", "ฝ่าไฟแดง", "จอดในที่ห้ามจอด", "ไม่มีใบขับขี่", "ก่อความวุ่นวาย", "ขัดขืนเจ้าหน้าที่", "พกอาวุธ"],
    );
    const range = [[500, 5000], [1000, 10000], [500, 500], [300, 300], [1000, 5000], [500, 3000], [2000, 15000], [10000, 50000]];
    const kinds = [{ index: 1, name: "fine", label: locale.ui.fine, minutes: 10, asks: false, answer: 120 }];
    if (has("both")) kinds.push({ index: 2, name: "invoice", label: locale.ui.invoice, minutes: 30, asks: true, answer: 120 });
    if (has("doctor") || has("workshop")) {
      const list = has("doctor")
        ? [[words.treatment, 200, 2000], [pick("Surgery", "ผ่าตัด"), 2000, 10000], [pick("Transport", "รับส่งผู้ป่วย"), 500, 500], [pick("Medicine", "ค่ายา"), 50, 1500]]
        : [[words.repair, 200, 10000], [words.tow, 300, 1500], [pick("Parts", "อะไหล่"), 100, 50000], [pick("Paint", "ทำสี"), 200, 5000]];
      receive({
        ...common, action: "open", screen, agency: has("doctor") ? doctor : garage, where: place, collect: true, custom: true, rankMost: 20000, lines: 6, noteMost: 120, reasonMost: 60,
        kinds: [{ index: 2, name: "invoice", label: locale.ui.invoice, minutes: 30, asks: true, answer: 120 }],
        templates: list.map(([label, min, max], i) => ({ index: i + 1, label, min, max })),
      });
      receive({ action: "apart", apart: { 12: 2.4, 31: 5.1, 44: 8 } });
      setTimeout(() => receive({ action: "people", people }), slow);
      return;
    }
    receive({
      ...common, action: "open", screen, agency: police, where: place, collect: true, custom: !has("low"), rankMost: has("low") ? 5000 : 50000, lines: 6, noteMost: 120, reasonMost: 60, kinds,
      templates: names.map((label, i) => ({ index: i + 1, label, min: range[i][0], max: range[i][1] })),
    });
    receive({ action: "apart", apart: { 12: 2.4, 31: 5.1, 44: 8 } });
    setTimeout(() => receive({ action: "people", people }), slow);
    return;
  }
  receive({
    ...common, action: "open", screen, bills: world.bills.map((b) => ({ ...b })), cash: world.cash, bank: world.bank, over: world.over, more: many > 0, accounts, order: ["money", "bank"],
    letters: 200, plan: world.plan,
    rules: { split: has("nosplit") ? false : { least: 50000, most: Number(asked.get("parts")) || 5, seconds: 86400 }, pay: !has("nopay"), part: !has("nopart"), all: !has("nopay"), choose: !has("nochoose"), history: true, collect: !has("nocollect") },
  });
}
