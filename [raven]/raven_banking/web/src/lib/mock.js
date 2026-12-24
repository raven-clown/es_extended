import source from "@locale?raw";
import { feeOf } from "./rules.js";
import { shape } from "./format.js";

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

const people = [
  { number: 1004827156, name: pick("เมย์ ก.", "May K.") },
  { number: 1009033218, name: pick("ธีรภัทร ว.", "Theo W.") },
  { number: 1003391045, name: pick("ตงตง ล.", "Tony L.") },
  { number: 1007745012, name: pick("พิม ส.", "Pim S.") },
].map((p) => ({ ...p, text: shape(p.number, FORMAT) }));

const label = pick(["บัญชีหลัก", "บัญชีเงินเก็บ"], ["Main account", "Savings account"]);
const world = {
  cash: 27400,
  accounts: [
    { number: 1004820317, kind: 1, label: label[0], name: label[0], own: "", main: true, color: 1, balance: 84250 },
    { number: 1109033211, kind: 2, label: label[1], name: pick("ค่าเรือ", "Boat"), own: pick("ค่าเรือ", "Boat"), main: false, color: 3, balance: 310000 },
    { number: 1101740834, kind: 2, label: label[1], name: pick("บ้านริมหาด", "Beach house"), own: pick("บ้านริมหาด", "Beach house"), main: false, color: 2, balance: 1284500 },
  ].map((a) => ({ ...a, text: shape(a.number, FORMAT) })),
};

const now = () => Math.floor(Date.now() / 1000);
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

const wait = (ms) => new Promise((done) => setTimeout(done, ms));

export function mockOpen(screen, many = 0) {
  const accounts = structuredClone(world.accounts);
  for (let i = 0; i < many; i += 1) accounts.push({ ...accounts[1], number: 1101740900 + i, text: shape(1101740900 + i, FORMAT), name: `${accounts[1].name} ${i + 2}`, color: (i % 6) + 1 });
  world.shown = accounts;
  return {
    action: "open", screen, title: screen === "atm" ? "ATM" : pick("สาขาลีเจียนสแควร์", "Fleeca, Legion Square"), accounts, cash: world.cash,
    quick: [1000, 5000, 10000, 20000, 50000],
    colors: ["#0aaffb", "#2fb380", "#e0a53c", "#8a78f0", "#e06a96", "#8590a8"].map((hex, i) => ({ name: String(i), hex })),
    kinds: screen === "atm" ? [] : [{ index: 2, label: label[1], color: 3, most: 3, price: { cash: false, count: 5000 } }],
    locale: locale.ui, months: locale.months, currency: "$", format: FORMAT, idle: 180, nameMost: 24, noteMost: 60, most: 1e9,
    rules: screen === "atm"
      ? { deposit: { most: 100000 }, withdraw: { most: 50000 }, transfer: {}, history: true }
      : { deposit: {}, withdraw: {}, transfer: { fee: { flat: 10, percent: 0 } }, history: true, open: true, close: true, settings: true },
  };
}

export function mockAnswer(receive, rules) {
  const say = (key, ...args) => locale[key].replace(/%s/g, () => String(args.shift()));
  const fresh = () => receive({ action: "accounts", accounts: structuredClone(world.shown), cash: world.cash });
  return async (name, body) => {
    await wait(name === "history" ? 350 : 500);
    const account = world.shown.find((a) => a.number === body.number);
    if (name === "history") {
      const rows = account ? bookOf(account) : [];
      const from = body.before ? rows.findIndex((r) => r.id === body.before) + 1 : 0;
      return { ok: true, rows: rows.slice(from, from + 15), more: rows.length > from + 15, ...(body.before ? {} : daysOf(account)) };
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
      const other = people.find((p) => p.number === body.to) ?? own;
      log({ amount: -amount, person: other.name, other: other.text, note: body.note || undefined });
      fresh();
      return { ok: true, amount, fee, text: say("transferred", amount.toLocaleString("en-US")) };
    }
    if (name === "create") {
      const number = 1105550001 + ++serial;
      world.shown.push({ number, text: shape(number, FORMAT), kind: 2, label: label[1], name: body.name || label[1], own: body.name || "", main: false, color: body.color, balance: 0 });
      books.set(number, []);
      world.shown[0].balance -= 5000;
      fresh();
      return { ok: true, id: number, amount: 0, fee: 5000, text: say("opened") };
    }
    if (name === "closeAccount") {
      world.shown[0].balance += account.balance;
      world.shown.splice(world.shown.indexOf(account), 1);
      fresh();
      return { ok: true, amount: 0, fee: 0, text: say("closed_account") };
    }
    if (name === "settings") {
      Object.assign(account, { color: body.color, own: body.name ?? "", name: body.name || account.label });
      fresh();
      return { ok: true, text: say("settings_saved") };
    }
    return { ok: true };
  };
}
