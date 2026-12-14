export function tpl(text, ...args) {
  let i = 0;
  return String(text ?? "").replace(/%[sd%]/g, (m) => {
    if (m === "%%") return "%";
    const v = args[i++];
    if (m === "%d") return String(Math.floor(Number(v) || 0));
    return v === undefined ? "" : String(v);
  });
}

export function num(v) {
  return Math.floor(Number(v) || 0).toLocaleString("en-US");
}

export function seconds(ms) {
  const s = (Number(ms) || 0) / 1000;
  return s >= 10 ? s.toFixed(0) : s.toFixed(1).replace(/\.0$/, "");
}

const DEFAULTS = { speed: 1, yield: 0, chance: 0, chanceCount: 1, limit: 0, move: 1, sprint: 1 };

function perkText(t, key, value, merged) {
  switch (key) {
    case "speed": {
      const pct = Math.round((1 - value) * 100);
      return pct > 0 ? tpl(t.perk_speed, pct) : null;
    }
    case "yield":
      return value > 0 ? tpl(t.perk_yield, value) : null;
    case "chance":
    case "chanceCount":
      return merged.chance > 0 ? tpl(t.perk_chance, merged.chance, merged.chanceCount || 1) : null;
    case "limit":
      return value > 0 ? tpl(t.perk_limit, value) : null;
    case "move": {
      const pct = Math.round((Math.min(1.15, value) - 1) * 100);
      return pct > 0 ? tpl(t.perk_move, pct) : null;
    }
    case "sprint": {
      const pct = Math.round((Math.min(1.49, value) - 1) * 100);
      return pct > 0 ? tpl(t.perk_sprint, pct) : null;
    }
    default: {
      const fmt = t["perk_" + key];
      if (!fmt || value === 1 || value === 0 || value === false) return null;
      return tpl(fmt, value);
    }
  }
}

export function perkLadder(t, ladder = [], spots = []) {
  const sorted = [...ladder].sort((a, b) => (a.level || 1) - (b.level || 1));
  const merged = { ...DEFAULTS };
  const rows = new Map();
  const add = (level, text) => {
    if (!text) return;
    if (!rows.has(level)) rows.set(level, []);
    const list = rows.get(level);
    if (!list.includes(text)) list.push(text);
  };
  for (const entry of sorted) {
    const level = entry.level || 1;
    const changed = [];
    for (const [key, value] of Object.entries(entry)) {
      if (key === "level") continue;
      if (merged[key] !== value) changed.push(key);
      merged[key] = value;
    }
    let chanceDone = false;
    for (const key of changed) {
      if (key === "chance" || key === "chanceCount") {
        if (chanceDone) continue;
        chanceDone = true;
      }
      add(level, perkText(t, key, merged[key], merged));
    }
  }
  for (const spot of spots) {
    if (spot.yield > 0) add(spot.level || 1, tpl(t.perk_spot, spot.count, spot.yield));
    else if ((spot.level || 1) > 1) add(spot.level || 1, tpl(t.perk_spot_plain, spot.count));
  }
  return [...rows.entries()].sort((a, b) => a[0] - b[0]).map(([level, lines]) => ({ level, lines }));
}

export function needIcon(reason) {
  return reason.kind === "vip" ? "card" : reason.kind === "item" ? "bag" : "lock";
}

export function needText(t, reason) {
  if (reason.kind === "vip") return t.need_vip;
  if (reason.kind === "item") return tpl(t.need_item, reason.label || reason.item);
  return tpl(t.need_level, reason.label || reason.job, reason.level);
}
