export function carImages(images, k) {
  const path = images?.path ?? "";
  const ext = images?.ext ?? ".png";
  const list = [];
  for (const raw of [k.display, k.label]) {
    const name = String(raw || "").trim().replace(/\s+/g, "_");
    if (!name) continue;
    for (const n of [name, name.toLowerCase()]) {
      const file = `${path}${n}${ext}`;
      if (!list.includes(file)) list.push(file);
    }
  }
  return list;
}

export function keyItem(k) {
  return { name: k.plate, type: "key", label: k.label || k.display || k.plate, category: "keys" };
}

export function timeLeft(sec, t) {
  if (sec < 60) return t.under_minute;
  const d = Math.floor(sec / 86400), h = Math.floor((sec % 86400) / 3600), m = Math.floor((sec % 3600) / 60);
  if (d > 0) return t.days.replace("%d", d).replace("%d", h);
  if (h > 0) return t.hours.replace("%d", h).replace("%d", m);
  return t.minutes.replace("%d", m);
}

export function formatDate(unix) {
  const d = new Date(unix * 1000);
  const p = (n) => String(n).padStart(2, "0");
  return `${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())}`;
}

export function money(n) {
  return "$" + Math.max(0, Math.floor(Number(n) || 0)).toLocaleString("en-US");
}

export function keyClock(k, now, warn) {
  const at = k.rentUntil || k.expires;
  if (!at || k.state === "expired") return null;
  const left = Math.max(0, at - now);
  return { at, left, soon: left < warn };
}

export function stateLabel(k, t) {
  if (k.state === "expired") return t.key_state_expired;
  if (k.rentUntil && k.role === "owner") return t.key_state_rented;
  return t["key_state_" + k.state] || k.state;
}

export function rentQuote(price, cfg) {
  const p = Math.max(0, Math.floor(Number(price) || 0));
  const fee = Math.max(0, Math.floor((cfg?.fee || 0) + (p * (cfg?.feePercent || 0)) / 100));
  return { price: p, fee, gets: p };
}
