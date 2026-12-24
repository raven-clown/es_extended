export function feeOf(rule, amount) {
  const fee = rule?.fee;
  if (!fee || !(amount > 0)) return 0;
  return fee.flat + Math.floor((amount * fee.percent) / 100 + 0.5);
}

export function mostOf(rule, have, hard) {
  let amount = Math.max(0, Math.min(hard, rule?.most ?? hard, have));
  const fits = (n) => n === 0 || n + feeOf(rule, n) <= have;
  if (fits(amount)) return amount;
  let low = 0;
  while (low < amount) {
    const middle = Math.ceil((low + amount) / 2);
    if (fits(middle)) low = middle;
    else amount = middle - 1;
  }
  return low;
}

export function problem(action, rule, amount, have, hard) {
  if (!(amount > 0)) return "empty";
  if (rule?.least && amount < rule.least) return "least";
  if (amount > Math.min(hard, rule?.most ?? hard)) return "most";
  if (amount + feeOf(rule, amount) > have) return action === "deposit" ? "no_cash" : "no_money";
  return null;
}

export function afterwards(action, balance, amount, fee) {
  return action === "deposit" ? balance + amount : balance - amount - fee;
}

export function sureWay(confirm, amount, own, coded) {
  if (!confirm || !(amount >= confirm.from) || (own && !confirm.own)) return null;
  return confirm.with === "pin" && coded ? "pin" : "hold";
}

// Only what somebody changed is sent, so saving a colour chooses nothing else
export const touched = (value, before) => (value === before ? undefined : value);

export function reached(balance, goal) {
  if (!(goal > 0) || balance == null) return null;
  const part = Math.min(1, Math.max(0, balance / goal));
  return { part, percent: Math.floor(part * 100), done: balance >= goal };
}

export function payout(each, people, balance, most) {
  const total = each * people;
  const why = !(each > 0) || !(people > 0) ? "empty" : each > most ? "most" : balance != null && total > balance ? "no_money" : null;
  return { total, why };
}

export function counted(accounts, kind) {
  return accounts.filter((account) => account.kind === kind && (!account.role || account.role === "owner" || account.role === "job")).length;
}

export function isFull(accounts, kind) {
  if (!kind) return false;
  return (kind.most > 0 && counted(accounts, kind.index) >= kind.most) || (kind.room > 0 && accounts.filter((account) => account.kind === kind.index).length >= kind.room);
}
