export const CAR_FALLBACK =
  "data:image/svg+xml;utf8," +
  encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#0aaffb" opacity=".55" d="M5 11l1.5-4.5A2 2 0 0 1 8.4 5h7.2a2 2 0 0 1 1.9 1.5L19 11a2 2 0 0 1 2 2v4a1 1 0 0 1-1 1h-1a2 2 0 0 1-4 0H9a2 2 0 0 1-4 0H4a1 1 0 0 1-1-1v-4a2 2 0 0 1 2-2m2.2 0h9.6l-1.1-3.4a.9.9 0 0 0-.8-.6H9.1a.9.9 0 0 0-.8.6zM7 16.5a1.5 1.5 0 1 0 0-3a1.5 1.5 0 0 0 0 3m10 0a1.5 1.5 0 1 0 0-3a1.5 1.5 0 0 0 0 3"/></svg>',
  );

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
  list.push(CAR_FALLBACK);
  return list;
}

export function nextImage(e, list) {
  const img = e.currentTarget;
  const i = Number(img.dataset.i || 0) + 1;
  img.dataset.i = String(i);
  img.src = list[Math.min(i, list.length - 1)];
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
