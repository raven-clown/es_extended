// Bills somebody else wrote, without the page: how the server packs them, how long is left and what can be done
const or = (v) => (v === false || v === undefined ? null : v);
const lines = (list) => (Array.isArray(list) ? list : []).map(([label, amount]) => ({ label: label || "", amount: or(amount) }));

// left is seconds from now, so the clock of the player does not have to be right
export const readDue = ([id, kind, state, amount, owed, left, created, closed, label, issuer, reasons, note], now) => ({
  id, kind, state, amount, owed, until: or(left) === null ? null : now + left * 1000, at: created, closed: or(closed), label: or(label), issuer: or(issuer), reasons: lines(reasons), note: or(note),
});

export const readCard = ([message, state, amount, owed, label, first, count, payers, note]) => ({
  message, state, amount, owed, label: or(label), first: or(first), count, note: or(note), payers: (Array.isArray(payers) ? payers : []).map(([uid, sum]) => ({ uid, amount: sum })),
});

// The bank still works on the money for it, so there is nothing to pay right now
export const isMoving = (bill) => bill.state === "open" && bill.owed <= 0;
export const isPayable = (bill) => bill.state === "open" && bill.owed > 0;

// Days, hours and minutes, never less than a minute as long as there is time
export function timeLeft(until, now) {
  if (until <= now) return null;
  const minutes = Math.max(1, Math.ceil((until - now) / 60000));
  return { days: Math.floor(minutes / 1440), hours: Math.floor(minutes / 60) % 24, minutes: minutes % 60 };
}

export const SOON_MS = 600000;
export const isSoon = (bill, now) => isPayable(bill) && bill.until !== null && bill.until - now < SOON_MS;

export const isOver = (bill) => bill.state !== "open" && bill.state !== "asked";
export const sumOf = (list) => list.reduce((sum, bill) => sum + (bill.state === "open" ? bill.owed : 0), 0);

// What is typed for a part, and why it can not be paid
export function partOf(typed, owed) {
  const amount = Number(typed) || 0;
  return { amount, over: amount > owed };
}

// The same bills stay the same things, so a page that shows one goes on showing it
export const renew = (old, fresh) => fresh.map((bill) => {
  const known = old.find((one) => one.id === bill.id);
  return known ? Object.assign(known, bill) : bill;
});
