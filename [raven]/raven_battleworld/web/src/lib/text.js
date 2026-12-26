const whole = new Intl.NumberFormat("en-US");

export const num = (n) => whole.format(Math.trunc(Number(n) || 0));

const two = (n) => String(n).padStart(2, "0");

export function clock(seconds) {
  const all = Math.max(0, Math.trunc(Number(seconds) || 0));
  return `${Math.floor(all / 60)}:${two(all % 60)}`;
}

// The same patterns the texts of the server use: %s, %d, %02d and %%
export function fill(text, ...values) {
  let at = 0;
  return String(text ?? "").replace(/%(?:(0\d)?([sd])|%)/g, (all, pad, kind) => {
    if (!kind) return "%";
    const value = values[at++] ?? "";
    return pad ? String(value).padStart(Number(pad), "0") : String(value);
  });
}

// 45 s, 1 min, 1:30 min
export function length(seconds, L) {
  const all = Math.max(0, Math.round(Number(seconds) || 0));
  if (all === 0) return L.none;
  if (all < 60) return fill(L.seconds, all);
  if (all % 60 === 0) return fill(L.minutes, all / 60);
  return fill(L.minutes_seconds, Math.floor(all / 60), all % 60);
}

export const kda = (row) => ((row.kills + row.assists) / Math.max(1, row.deaths)).toFixed(1);
