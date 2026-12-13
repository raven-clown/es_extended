export const give = $state({
  lines: [],
  reason: "",
  shelf: null,
});

export const aim = $state({
  mode: "one",
  one: null,
  picked: [],
  radius: 30,
  near: [],
});

export const live = $state({
  tools: [],
  speed: 2,
  spectating: null,
  avatars: {},
  shots: {},
  flags: [],
  unseen: 0,
});

export function takeFlag(row) {
  const at = live.flags.findIndex((f) => f.id === row.id);
  if (at >= 0) {
    live.flags[at] = { ...live.flags[at], ...row };
    if (row.reason && at > 0) live.flags = [live.flags[at], ...live.flags.filter((_, i) => i !== at)];
    return false;
  }
  if (!row.reason) return false;
  live.flags = [row, ...live.flags].slice(0, 200);
  return true;
}

export function lineKey(kind, name, extra) {
  return extra === undefined ? `${kind}:${name}` : `${kind}:${name}:${extra}`;
}

export function resetGive() {
  give.lines = [];
  give.reason = "";
}

export function pickKey(r) {
  return r.id ? `id:${r.id}` : `lic:${r.license}`;
}

export function targetCount(ctx, onlineOnly = false) {
  if (aim.mode === "all") return ctx.counts.online;
  if (aim.mode === "list") return onlineOnly ? aim.picked.filter((x) => x.id).length : aim.picked.length;
  if (aim.mode === "near") return aim.near.length;
  if (onlineOnly) return aim.one?.id ? 1 : 0;
  return aim.one ? 1 : 0;
}

export function offlineCount() {
  if (aim.mode === "list") return aim.picked.filter((x) => !x.id).length;
  if (aim.mode === "one") return aim.one && (!aim.one.id || aim.one.charName) ? 1 : 0;
  return 0;
}

export function targetPayload() {
  if (aim.mode === "one") return { target: "one", license: aim.one?.license, identifier: aim.one?.identifier };
  if (aim.mode === "list") {
    const ids = aim.picked.filter((x) => x.id).map((x) => x.id);
    const licenses = aim.picked.filter((x) => !x.id).map((x) => x.license);
    return licenses.length ? { target: "list", ids, licenses } : { target: "list", ids };
  }
  if (aim.mode === "near") return { target: "near", radius: aim.radius };
  return { target: "all" };
}
