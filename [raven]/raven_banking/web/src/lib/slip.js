export function sides(row, own, cash) {
  const mine = { name: own?.name ?? "", text: own?.text ?? "", color: own?.color ?? null };
  const other = row.kind === "deposit" || row.kind === "withdraw" ? { name: cash, text: "" } : { name: row.person || row.label, text: row.other ?? "" };
  return row.amount < 0 ? { from: mine, to: other } : { from: other, to: mine };
}
