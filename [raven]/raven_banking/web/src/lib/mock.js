import source from "@locale?raw";
import { feeOf } from "./rules.js";
import { shape } from "./format.js";

const BITS = { see: 1, history: 2, deposit: 4, withdraw: 8, transfer: 16, people: 32, settings: 64 };
const ALL = 127;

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
      if (text[i] === "\\") {
        i += 1;
        out += text[i] === "n" ? "\n" : text[i];
      } else out += text[i];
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
const FORMAT = "###-#-#####-#";
const pick = (th, en) => (thai ? th : en);

const now = () => Math.floor(Date.now() / 1000);

const people = [
  { number: 1004827156, name: pick("เมย์ ก.", "May K.") },
  { number: 1009033218, name: pick("ธีรภัทร ว.", "Theo W.") },
  { number: 1003391045, name: pick("ตงตง ล.", "Tony L.") },
  { number: 1007745012, name: pick("พิม ส.", "Pim S.") },
].map((p) => ({ ...p, text: shape(p.number, FORMAT) }));

const garage = { number: 8800215374, text: shape(8800215374, FORMAT), person: pick("อู่ซ่อมรถ", "Mechanic"), title: pick("อู่ซ่อมรถเบนนี่", "Benny's Garage") };

const label = pick(["บัญชีหลัก", "บัญชีเงินเก็บ"], ["Main account", "Savings account"]);
const world = {
  cash: 27400,
  invites: [{ number: 1409920153, name: pick("ทริปทะเล", "Beach trip"), person: people[3].name, rights: 7 }],
  accounts: [
    { number: 1004820317, kind: 1, label: label[0], name: label[0], own: "", main: true, color: 1, balance: 84250 },
    { number: 1109033211, kind: 2, label: label[1], name: pick("ค่าเรือ", "Boat"), own: pick("ค่าเรือ", "Boat"), main: false, color: 3, balance: 310000 },
    { number: 1101740834, kind: 2, label: label[1], name: pick("บ้านริมหาด", "Beach house"), own: pick("บ้านริมหาด", "Beach house"), main: false, color: 2, balance: 1284500 },
  ].map((a) => ({ ...a, text: shape(a.number, FORMAT) })),
};

let serial = 1e6;
const books = new Map();

function bookOf(account) {
  if (books.has(account.number)) return books.get(account.number);
  const atm = pick("ตู้ ATM, จัตุรัสลีเจียน", "ATM, Legion Square");
  const branch = pick("สาขาลีเจียนสแควร์", "Fleeca, Legion Square");
  const steps = [
    ["deposit", 45000, 0.2, atm, null],
    ["transfer", -3200, 0.6, branch, people[1], pick("ค่าซ่อมรถ", "Car repair")],
    ["withdraw", -60000, 2.1, branch, null],
    ["fee", -500, 2.1, branch, null],
    ["transfer", 90500, 13, atm, people[0], pick("ค่าของรอบเช้า", "Morning delivery")],
    ["script", -500, 19, null, false],
    ["deposit", 200000, 41, branch, null],
    ["withdraw", -50000, 66, atm, null],
    ["transfer", 12700, 90, atm, people[2]],
    ["envelope", 888, 100, pick("โทรศัพท์", "Phone"), people[3], pick("สวัสดีปีใหม่", "Happy new year")],
    ["script", 2500, 120, null, false],
  ];
  const rows = [];
  let after = account.balance;
  for (let i = 0; i < 46; i += 1) {
    const [kind, amount, hours, where, other, note] = steps[i % steps.length];
    if (after - amount < 0) continue;
    rows.push({
      id: 9e14 - i, at: now() - Math.floor((hours + Math.floor(i / steps.length) * 140) * 3600), kind, label: locale.history[kind], amount, after,
      where: where ?? undefined, who: amount > 0 && other ? other.name : undefined,
      other: other ? other.text : undefined, person: other ? other.name : undefined, note,
    });
    after -= amount;
  }
  books.set(account.number, rows);
  return rows;
}

function daysOf(account) {
  const days = [];
  let seed = account.number % 9973;
  const some = () => (seed = (seed * 7919 + 13) % 9973) / 9973;
  for (let day = 0; day < 30; day += 1) {
    const into = some() > 0.45 ? Math.round(some() * account.balance * 0.13) : 0;
    const out = some() > 0.5 ? Math.round(some() * account.balance * 0.11) : 0;
    if (into || out) days.push(day, into, out);
  }
  return { days, count: 30, today: Math.floor(new Date().setHours(0, 0, 0, 0) / 1000) };
}

const SETS = [["manager", 127, "ผู้จัดการ", "Manager"], ["spend", 31, "ใช้เงินได้", "Spends"], ["member", 7, "สมาชิก", "Member"], ["deposit", 4, "ฝากอย่างเดียว", "Pays in"], ["withdraw", 8, "ถอนอย่างเดียว", "Takes out"], ["view", 3, "ดูอย่างเดียว", "Looks"]];
const rights = {
  list: Object.entries(BITS).map(([name, bit]) => ({ name, label: locale.rights[name], bit })),
  sets: SETS.map(([name, mask, th, en]) => ({ name, label: pick(th, en), rights: mask })), out: 24, people: 32,
};
const canOf = (mask) => Object.fromEntries(Object.entries(BITS).filter(([, bit]) => mask & bit).map(([name]) => [name, true]));
const me = pick("ฉัน", "Me");
const day = 86400;

const more = [
  { number: 1207713904, label: pick("บัญชีคู่รัก", "Couple account"), own: "", color: 5, balance: 128400, equal: true, both: true, split: true, start: ALL },
  { number: 1302260418, label: pick("บัญชีครอบครัว", "Family account"), own: pick("บ้านใหญ่", "The big house"), color: 2, balance: 742900, start: 4 },
  { number: 1405518802, label: pick("บัญชีร่วม", "Shared account"), own: pick("ร้านกาแฟ", "Coffee shop"), color: 4, role: "member", rights: 12, once: 5000, day: 20000, till: now() + 20 * day, person: people[1].name, start: 7 },
  { number: 2003304417, label: pick("ตำรวจ", "Police"), own: "", color: 6, balance: 4185000, role: "job", rights: ALL, person: pick("ตำรวจ", "Police"), job: true, start: 4 },
].map((a, i) => ({ role: "owner", rights: ALL, ...a, kind: 3 + i, name: a.own || a.label, main: false, many: true, text: shape(a.number, FORMAT), can: canOf(a.rights ?? ALL), invite: Boolean((a.rights ?? ALL) & 32) }));

const teams = {
  1207713904: { rows: [{ uid: 1, person: me, me: true, role: "owner", fixed: true, into: 90000, out: 21500 }, { uid: 2, person: people[0].name, role: "partner", rights: ALL, fixed: true, into: 64000, out: 12800 }], grades: [] },
  1302260418: {
    rows: [
      { uid: 1, person: me, me: true, role: "owner", fixed: true, into: 420000, out: 35000 },
      { uid: 2, person: people[0].name, role: "member", rights: 127, into: 310500, out: 82000 },
      { uid: 3, person: people[1].name, role: "member", rights: 31, once: 10000, day: 50000, into: 45000, out: 38000 },
      { uid: 4, person: people[2].name, role: "member", rights: 4, till: now() + 12 * day, into: 122400 },
      { uid: 5, person: people[3].name, role: "invited", rights: 4 },
    ],
    grades: [],
  },
  2003304417: {
    rows: [{ uid: 7, person: pick("ศิริพร ม.", "Siri M."), role: "member", rights: 3 }, { uid: 1, person: me, me: true, fixed: true, into: 250000, out: 60000 }, { uid: 3, person: people[1].name, fixed: true, into: 12500, out: 48000 }],
    grades: [["นักเรียนตำรวจ", "Recruit", 4], ["ตำรวจ", "Officer", 4], ["จ่า", "Sergeant", 3], ["ผู้หมวด", "Lieutenant", 31, 50000, 200000], ["ผู้กำกับ", "Chief", 127]]
      .map(([th, en, mask, once, a], grade) => ({ grade, name: pick(th, en), rights: mask, once, day: a, fixed: grade === 4 || undefined })),
    give: 95,
  },
};
const logs = () => [["changed", 0, people[1].name, 31], ["joined", people[2].name, null, 4], ["invited", 0, people[3].name, 4], ["frozen", null, null, null, pick("ค้างภาษี", "Tax debt")], ["thawed", null, null], ["settings", people[0].name, null], ["opened", 0, null]]
  .map(([kind, who, person, mask, text], i) => ({ id: 900 - i, at: now() - 3600 * (2 + i * 21), kind, label: locale.log[kind], who: who === 0 ? locale.ui.you : (who ?? undefined), person: person ?? undefined, rights: mask ?? undefined, text }));

const schedulesOf = () => [
  { id: 1, amount: 3500, other: garage.text, person: garage.person, mine: true, every: "weekly", due: now() + 3 * day, note: pick("ค่าเช่าอู่", "Garage rent") },
  { id: 2, amount: 500, other: people[3].text, person: people[3].name, mine: true, every: "daily", due: now() + day, times: 6 },
  { id: 3, amount: 12000, other: people[0].text, person: people[0].name, who: people[1].name, mine: true, every: "monthly", due: now() + 24 * day, misses: 1 },
];

const wait = (ms) => new Promise((done) => setTimeout(done, ms));

export function mockOpen(screen, many = 0, asked = new URLSearchParams()) {
  const accounts = structuredClone(asked.get("set") === "own" ? world.accounts : [world.accounts[0], world.accounts[1], ...more]);
  if (asked.get("set") === "own") world.invites = [];
  if (asked.get("frozen")) Object.assign(accounts[3], { frozen: pick("ค้างภาษี", "Tax debt") });
  if (asked.get("closing")) Object.assign(accounts[2], { closing: asked.get("closing"), person: people[0].name });
  for (let i = 0; i < many; i += 1) accounts.push({ ...accounts[1], number: 1101740900 + i, text: shape(1101740900 + i, FORMAT), name: `${accounts[1].name} ${i + 2}`, color: (i % 6) + 1 });
  if (screen === "atm" && asked.get("pin")) accounts[0].lock = asked.get("pin");
  if (screen === "atm" && asked.get("pin") === "ask") accounts[0].hidden = accounts[0].balance;
  if (accounts[0].lock) accounts[0].balance = undefined;
  const office = asked.get("office");
  if (office) {
    const police = 2003304417;
    accounts[1].lock = "has";
    world.approvals = [
      { id: 1, kind: "withdraw", label: locale.asks.withdraw, number: police, amount: 250000, who: people[1].name, till: now() + 20 * 3600 },
      { id: 2, kind: "transfer", label: locale.asks.transfer, number: police, amount: 80000, me: true, person: garage.person, other: garage.text, note: pick("ค่าซ่อมรถสายตรวจ", "Patrol car repair"), till: now() + 9 * 3600 },
    ].slice(0, Number(office));
  }
  world.shown = accounts;
  return {
    action: "open", screen, title: screen === "atm" ? "ATM" : screen === "sign" ? garage.title : pick("สาขาลีเจียนสแควร์", "Fleeca, Legion Square"), accounts, invites: screen !== "branch" || office ? [] : world.invites, approvals: world.approvals ?? [], cash: world.cash, rights,
    features: {
      number: true, playerId: true, notice: true, slip: asked.get("slip") !== "off", pin: (office || asked.get("pin")) && { digits: 4, must: false }, payAll: office && { most: 50000 },
      schedule: office && { every: ["daily", "weekly", "monthly"].map((name, i) => ({ index: i + 1, name })), least: 1 },
    },
    payee: screen === "sign" ? { ...garage, amount: Number(asked.get("sum")) || undefined } : undefined,
    quick: [1000, 5000, 10000, 20000, 50000],
    colors: ["#0aaffb", "#2fb380", "#e0a53c", "#8a78f0", "#e06a96", "#8590a8"].map((hex, i) => ({ name: String(i), hex })),
    kinds: screen !== "branch" ? [] : [
      { index: 2, label: label[1], color: 3, most: 3, price: { cash: false, count: 5000 } },
      ...(asked.get("set") === "own" ? [] : more.slice(0, 3).map((a, i) => ({ index: a.kind, label: a.label, color: a.color, most: i === 2 ? 2 : 1, people: [2, 15, 5][i], price: { cash: false, count: 5000 } }))),
    ],
    locale: locale.ui, months: locale.months, currency: "$", format: FORMAT, idle: 180, nameMost: 24, noteMost: 60, most: 1e9,
    rules: screen === "atm"
      ? { deposit: { most: 100000 }, withdraw: { most: 50000 }, transfer: {}, history: true }
      : screen === "sign" ? { deposit: false, withdraw: false, transfer: { most: 100000 }, history: false }
      : { deposit: {}, withdraw: {}, transfer: { fee: { flat: 10, percent: 0 } }, history: true, open: true, close: true, settings: true, members: true },
  };
}

export function mockAnswer(receive, rules) {
  const say = (key, ...args) => locale[key].replace(/%s/g, () => String(args.shift()));
  const fresh = () => receive({ action: "accounts", accounts: structuredClone(world.shown), invites: structuredClone(world.invites), approvals: structuredClone(world.approvals ?? []), cash: world.cash });
  return async (name, body) => {
    await wait(name === "history" ? 350 : 500);
    const account = world.shown.find((a) => a.number === body.number);
    if (name === "history") {
      const sees = !account?.can || account.can.see;
      const rows = account ? bookOf(account).filter((row) => sees || row.kind === "deposit").map((row) => (sees ? row : { ...row, after: undefined })) : [];
      const from = body.before ? rows.findIndex((r) => r.id === body.before) + 1 : 0;
      return { ok: true, rows: rows.slice(from, from + 15), more: rows.length > from + 15, ...(body.before || !sees ? {} : daysOf(account)) };
    }
    if (name === "members") return { ok: true, ...structuredClone(teams[body.number] ?? { rows: [], grades: [] }) };
    if (name === "schedules") return { ok: true, rows: structuredClone((world.schedules ??= schedulesOf())) };
    if (name === "staff") return { ok: true, rows: [["duty", 6], ["online", 9], ["all", 23]].map(([who, count], i) => ({ who: i + 1, label: locale.ui[`who_${who}`], count })) };
    if (name === "unlock") {
      if (body.code !== "1234") return { ok: false, text: say("pin_wrong", 2) };
      Object.assign(account, { lock: "has", balance: account.hidden });
      fresh();
      return { ok: true, text: say("pin_right") };
    }
    if (name === "code") {
      account.lock = body.code ? "has" : undefined;
      fresh();
      return { ok: true, text: say("pin_saved") };
    }
    if (name === "judge") {
      world.approvals = world.approvals.filter((row) => row.id !== body.id);
      fresh();
      return { ok: true, text: say("approval_done") };
    }
    if (name === "payall") return { ok: false, asked: true, text: say("approval_asked") };
    if (name === "schedule") {
      const other = people.find((p) => p.number === body.to);
      (world.schedules ??= schedulesOf()).push({ id: ++serial, amount: body.amount, other: other?.text, person: other?.name, mine: true, every: ["daily", "weekly", "monthly"][body.every - 1], due: now() + day, times: body.times, note: body.note });
      fresh();
      return { ok: true, text: say("schedule_added", body.amount.toLocaleString("en-US")) };
    }
    if (name === "unschedule") {
      world.schedules = world.schedules.filter((row) => row.id !== body.id);
      fresh();
      return { ok: true, text: say("schedule_ended") };
    }
    if (name === "log") return { ok: true, rows: logs() };
    if (name === "player") return body.id === 12 ? { ok: true, number: people[3].number, text: people[3].text, name: people[3].name, id: 12 } : { ok: false, text: say("bad_player") };
    if (name === "answer") {
      world.invites = [];
      fresh();
      return { ok: true, text: say(body.yes ? "joined" : "declined") };
    }
    const team = teams[body.number];
    if (name === "invite") {
      const who = people.find((p) => p.number === body.to);
      team.rows.push({ uid: 50 + team.rows.length, person: who.name, role: "invited", rights: body.rights, once: body.once || undefined, day: body.day || undefined });
      fresh();
      return { ok: true, text: say("invited") };
    }
    if (name === "member" || name === "grade") {
      const row = name === "grade" ? team.grades.find((g) => g.grade === body.grade) : team.rows.find((r) => r.uid === body.uid);
      Object.assign(row, { rights: body.rights, once: body.once || undefined, day: body.day || undefined, till: body.days ? now() + body.days * day : row.till });
      fresh();
      return { ok: true, text: say("member_saved") };
    }
    if (name === "remove") {
      team.rows = team.rows.filter((r) => r.uid !== body.uid);
      fresh();
      return { ok: true, text: say("removed") };
    }
    if (name === "leave" || name === "keep") {
      if (name === "leave") world.shown.splice(world.shown.indexOf(account), 1);
      else account.closing = undefined;
      fresh();
      return { ok: true, text: say(name === "leave" ? "left" : "kept") };
    }
    if (name === "people") return { ok: true, nearby: people.slice(0, 2), recent: people.slice(1) };
    if (name === "number") {
      const found = people.find((p) => p.number === Number(body.number)) ?? world.shown.find((a) => a.number === Number(body.number));
      if (!found) return { ok: false, text: say("bad_number") };
      return { ok: true, number: found.number, text: found.text, name: found.name, own: world.shown.includes(found) };
    }
    const amount = body.amount ?? 0;
    const fee = feeOf(rules()[name], amount);
    const log = (row) => bookOf(account).unshift({ id: 9e14 + ++serial, at: now(), kind: name, label: locale.history[name], where: "ATM", after: account.balance, ...row });
    if (name === "deposit" || name === "withdraw") {
      const sign = name === "deposit" ? 1 : -1;
      if ((sign > 0 ? world.cash : account.balance) < amount + fee) return { ok: false, text: say(sign > 0 ? "no_cash" : "no_money") };
      account.balance += sign * amount - (sign < 0 ? fee : 0);
      world.cash -= sign * amount + (sign > 0 ? fee : 0);
      log({ amount: sign * amount });
      fresh();
      return { ok: true, amount, fee, text: say(name === "deposit" ? "deposited" : "withdrawn", amount.toLocaleString("en-US")) };
    }
    if (name === "transfer") {
      if (account.balance < amount + fee) return { ok: false, text: say("no_money") };
      account.balance -= amount + fee;
      const own = world.shown.find((a) => a.number === body.to);
      if (own) own.balance += amount;
      const other = people.find((p) => p.number === body.to) ?? own ?? { name: garage.person, text: garage.text };
      log({ amount: -amount, person: other.name, other: other.text, note: body.note || undefined });
      fresh();
      return { ok: true, id: 9e14 + serial, amount, fee, text: say("transferred", amount.toLocaleString("en-US")) };
    }
    if (name === "create") {
      const number = 1105550001 + ++serial;
      world.shown.push({ number, text: shape(number, FORMAT), kind: 2, label: label[1], name: body.name || label[1], own: body.name || "", main: false, color: body.color, balance: 0 });
      books.set(number, []);
      world.shown[0].balance -= 5000;
      fresh();
      return { ok: true, id: number, amount: 0, fee: 5000, text: say("opened") };
    }
    if (name === "closeAccount" && account.both && !account.closing) {
      account.closing = "mine";
      fresh();
      return { ok: true, text: say("close_sent") };
    }
    if (name === "closeAccount") {
      world.shown[0].balance += account.balance;
      world.shown.splice(world.shown.indexOf(account), 1);
      fresh();
      return { ok: true, amount: 0, fee: 0, text: say("closed_account") };
    }
    if (name === "settings") {
      Object.assign(account, { color: body.color, notice: body.notice, own: body.name ?? "", name: body.name || account.label });
      fresh();
      return { ok: true, text: say("settings_saved") };
    }
    return { ok: true };
  };
}
