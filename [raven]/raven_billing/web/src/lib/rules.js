export const owed = (bill) => Math.max(0, bill.amount - bill.paid - (bill.held || 0));
export const payable = (bill) => bill.state === "open" && owed(bill) > 0;
export const debt = (bills) => bills.reduce((sum, bill) => sum + (payable(bill) ? owed(bill) : 0), 0);

const RANK = { asked: 0, open: 1, cancelling: 2 };

export function sorted(bills) {
  return [...bills].sort((a, b) => (RANK[a.state] ?? 3) - (RANK[b.state] ?? 3) || (a.state === "open" ? a.left - b.left : 0) || b.id - a.id);
}

// While the window is open a bill keeps its place, so nothing changes under the mouse. A new question comes first, other new ones last
export function arranged(order, bills) {
  const fresh = sorted(bills);
  const byId = new Map(fresh.map((bill) => [bill.id, bill]));
  const known = order.filter((id) => byId.has(id));
  const added = fresh.filter((bill) => !known.includes(bill.id));
  return [...added.filter((bill) => bill.state === "asked"), ...known.map((id) => byId.get(id)), ...added.filter((bill) => bill.state !== "asked")];
}

export function titleOf(bill) {
  const names = bill.lines.map((line) => line.label).filter(Boolean);
  return names.length ? names.join(", ") : bill.sender;
}

// What makes the lines of a bill add up to what it costs now: a fee for paying late, and what a decision took off
export function extras(bill) {
  const late = bill.fee || 0;
  const sum = bill.lines.reduce((all, line) => all + line.amount, 0);
  const rest = bill.amount - late - sum;
  return { late, off: Math.max(0, -rest), more: bill.lines.length ? Math.max(0, rest) : 0 };
}

export function merge(known, fresh) {
  const ids = new Set(fresh.map((row) => row.id));
  return [...fresh, ...known.filter((row) => !ids.has(row.id))].sort((a, b) => b.id - a.id);
}

export function sources({ cash, bank, accounts = [], order = ["money", "bank"] }, names) {
  const own = { money: { from: "cash", name: names.cash, have: cash }, bank: { from: "bank", name: names.bank, have: bank } };
  const list = [own.money, own.bank];
  if (order.length > 1) list.unshift({ from: null, name: names.any(own[order[0]].name, own[order[1]].name), have: cash + bank });
  return [...list, ...accounts.map((account) => ({ from: account.number, name: account.name, have: account.balance }))];
}

export function payment({ need, have, typed, part }) {
  const amount = part && typed !== null ? typed : part && have > 0 ? Math.min(need, have) : need;
  const why = need < 1 ? "gone" : amount < 1 ? "empty" : amount > need ? "over" : amount > have ? "poor" : null;
  return { amount, why };
}

// The same sums as shared/domain/plan.lua
export function instalments(owes, count) {
  const first = Math.ceil(owes / count);
  return { first, next: count > 1 ? Math.ceil((owes - first) / (count - 1)) : 0 };
}

export function splits(bills, rule, all) {
  const open = bills.filter(payable);
  const have = debt(open);
  if (!rule || have <= rule.least) return [];
  if (open.length === 1) return [{ key: 0, name: titleOf(open[0]), have }];
  return [{ key: 0, name: all, have }, ...open.filter((bill) => owed(bill) > rule.least).map((bill) => ({ key: bill.id, name: titleOf(bill), have: owed(bill) }))];
}

// The case that is shown stays. When it is gone the one that took its place comes, or the last one
export function caseAt(cases, id, before) {
  const place = cases.findIndex((entry) => entry.id === id);
  return place >= 0 ? place : Math.max(0, Math.min(before, cases.length - 1));
}

export function judged(entry, verdict, amount) {
  if (!entry || !verdict) return { back: 0, why: "none" };
  if (verdict === "keep") return { back: 0, why: null };
  if (verdict === "cancel") return { back: entry.paid, why: null };
  return { back: Math.max(0, entry.paid - amount), why: amount < 1 ? "empty" : amount >= entry.amount ? "over" : null };
}

// What staff is about to do with a bill, and what stands in the way
export function edited(bill, mode, amount, most) {
  if (!bill) return { back: 0, why: "gone" };
  if (bill.state === "cancelling") return { back: 0, why: "turns" };
  if (!["asked", "open", "paid"].includes(bill.state) || (mode === "change" && bill.state === "asked")) return { back: 0, why: "over" };
  if (mode === "cancel") return { back: bill.paid, why: null };
  const why = amount < 1 ? "empty" : amount === bill.amount ? "same" : bill.state === "paid" && amount > bill.amount ? "less" : amount > most ? "most" : null;
  return { back: Math.max(0, bill.paid - amount), why };
}

export function heights(values) {
  const most = Math.max(...values, 0);
  return values.map((value) => (most > 0 && value > 0 ? Math.max(0.02, value / most) : 0));
}

export function draft(page, picked, own) {
  const lines = [];
  const wrong = new Set();
  for (const template of page.templates) {
    const amount = picked[template.index];
    if (amount === undefined) continue;
    lines.push({ index: template.index, amount });
    if (amount < template.min || amount > template.max) wrong.add(template.index);
  }
  if (own.on) {
    lines.push({ index: 0, amount: own.amount, text: own.text.trim() });
    if (own.amount < 1 || !own.text.trim()) wrong.add(0);
  }
  const total = lines.reduce((sum, line) => sum + line.amount, 0);
  const why = !lines.length ? "none" : wrong.size ? "range" : (page.rankMost > 0 && total > page.rankMost) || total > page.most ? "rank" : null;
  return { lines, total, wrong, why, full: lines.length >= page.lines };
}

export function addSlip(shown, slip) {
  if (!shown) return { ...slip };
  return { money: shown.money + slip.money, bank: shown.bank + slip.bank, other: shown.other + slip.other, owed: slip.owed, left: slip.left };
}
