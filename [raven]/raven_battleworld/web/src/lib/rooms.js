// What the window can say about a room without asking the server, which decides again anyway

export const LOBBY = 1;
export const MODE = { gangs: 1, citizens: 2, open: 3 };
export const NO_LIMIT = -1;
// A room that hands out the weapons
export const KIT = 3;

const belongs = (me, id) => id > 0 && me.gangs.includes(id);

// Sides somebody may pick
export function sidesOf(room, me) {
  if (room.mode === MODE.gangs) return [1, 2].filter((side) => belongs(me, (side === 1 ? room.a : room.b).id));
  if (room.mode === MODE.citizens) return belongs(me, room.a.id) ? [1] : me.citizen ? [2] : [];
  return [1, 2];
}

const countOf = (room, side) => (side === 1 ? room.countA : room.countB);

// { sides that still have a place, why there is none }
export function entry(room, me, substitutes = true) {
  const mine = sidesOf(room, me);
  if (mine.length === 0) return { sides: [], why: room.mode === MODE.gangs ? "only_gangs" : "no_gang_only" };
  if (me.inside) return { sides: [], why: me.inside === room.code ? "your_room" : null };
  if (room.state !== LOBBY && !substitutes) return { sides: [], why: "running_now" };
  const free = mine.filter((side) => countOf(room, side) < room.size);
  return free.length > 0 ? { sides: free, why: null } : { sides: [], why: "full" };
}

// Whether the match can be watched from outside. Nobody watches the own gang
export function watchable(room, me) {
  if (!room.stands || room.state === LOBBY || me.inside) return false;
  return room.mode === MODE.open || ![room.a, room.b].some((side) => belongs(me, side.id));
}

// The room the page starts with: the one somebody is in, or the first one that waits for their gang
export function heroOf(rooms, me) {
  const inside = rooms.find((room) => room.code === me.inside);
  if (inside) return inside;
  return rooms.find((room) => room.mode !== MODE.open && sidesOf(room, me).some((side) => belongs(me, (side === 1 ? room.a : room.b).id))) ?? null;
}

// Waiting rooms first, then the ones with more people
export function sorted(rooms) {
  return [...rooms].sort((a, b) => a.state - b.state || b.countA + b.countB - (a.countA + a.countB) || (a.code < b.code ? -1 : 1));
}

// gangs is whether there are any on this server
export function draftOf(config, kept, gangs = true) {
  const { room, breaks, points, features, story } = config;
  const modes = [MODE.gangs, MODE.citizens, MODE.open].filter((mode) => (mode === MODE.open ? features.open : gangs && (mode === MODE.gangs ? features.gangs : features.citizens)));
  const within = (value, range) => (Number.isInteger(value) && value >= range.least && value <= range.most ? value : null);
  const mode = modes.includes(kept?.mode) ? kept.mode : modes[0];
  const worth = points.modes[mode - 1] ?? points.modes[0];
  const flag = (name, usual) => (typeof kept?.[name] === "boolean" ? kept[name] : usual);
  return {
    mode, modes, a: null, b: null,
    arena: config.arenas[(kept?.arena ?? 1) - 1] ? (kept?.arena ?? 1) : 1,
    size: within(kept?.size, room.size) ?? room.size.usual, need: within(kept?.need, room.need) ?? room.need.usual, time: within(kept?.time, room.time) ?? room.time.usual,
    revives: within(kept?.revives, room.revives) ?? room.revives.usual,
    field: within(kept?.field, breaks.limits) ?? breaks.field, base: within(kept?.base, breaks.limits) ?? breaks.base, final: within(kept?.final, breaks.limits) ?? breaks.final,
    weapons: within(kept?.weapons, { least: 1, most: config.kits?.length > 0 ? 3 : 2 }) ?? room.weapons, kit: within(kept?.kit, { least: 1, most: config.kits?.length ?? 0 }) ?? 1, locker: within(kept?.locker, { least: 1, most: 4 }) ?? room.locker,
    auto: flag("auto", room.auto), call: flag("call", room.call), friendly: flag("friendly", room.friendly), spectate: flag("spectate", room.spectate), story: flag("story", story), rank: flag("rank", points.on),
    win: worth.win, draw: worth.draw, lose: worth.lose, tell: flag("tell", config.lock.tell), free: flag("free", config.lock.free), password: "",
    limits: config.weapons.map((weapon, i) => within(kept?.limits?.[i], { least: NO_LIMIT, most: 30 }) ?? weapon.most),
  };
}

// Both sides of a challenge: a gang somebody leads against one they are not in
export function duelOf(draft, me, gangs) {
  const leads = (gang) => Boolean(gang) && me.leads.includes(gang.id);
  return { a: leads(draft.a) ? draft.a : ((gangs ?? []).find(leads) ?? null), b: draft.b && !me.gangs.includes(draft.b.id) ? draft.b : null };
}

const KEEP = ["mode", "arena", "size", "need", "time", "revives", "field", "base", "final", "weapons", "kit", "locker", "auto", "call", "friendly", "spectate", "story", "rank", "tell", "free", "limits"];
export const keepOf = (draft) => Object.fromEntries(KEEP.map((name) => [name, draft[name]]));

export function termsOf(draft) {
  const { modes, a, b, password, limits, ...rest } = draft;
  const terms = { ...rest, limits: [...limits] };
  if (draft.mode !== MODE.open) terms.a = a?.id ?? 0;
  if (draft.mode === MODE.gangs) terms.b = b?.id ?? 0;
  if (draft.mode === MODE.open && password) terms.password = password;
  if (draft.weapons !== KIT) delete terms.kit;
  return terms;
}

// Why the room can not be created yet
export function problem(draft) {
  if (draft.mode !== MODE.open && !draft.a) return "pick_gang";
  if (draft.mode === MODE.gangs && !draft.b) return "pick_gang";
  return null;
}

// Weapons that can have a limit. Skins follow their weapon, and a room without guns needs none for them
export const locks = (list, weapons) => list.map((weapon, i) => ({ weapon, code: i + 1 })).filter(({ weapon, code }) => !weapon.hidden && weapon.main === code && (weapons === 2 || weapon.kind === 1));

// A leader makes the limits of the config tighter, never looser
export const capped = (limits, list) => limits.map((limit, i) => (list[i].most !== NO_LIMIT && (limit === NO_LIMIT || limit > list[i].most) ? list[i].most : limit));

// One press of a limit: none, not allowed, 1, 2, ...
export function turn(limit, by, most) {
  if (limit === NO_LIMIT) return by < 0 ? most : NO_LIMIT;
  const next = limit + by;
  return next > most ? NO_LIMIT : Math.max(1, next);
}

// The ring and both bases, drawn into a box of 100 by 100 around the middle
export function plan(arena) {
  const reach = Math.max(arena.radius, ...arena.bases.map((base) => Math.hypot(base.x - arena.x, base.y - arena.y) + arena.base));
  const scale = 46 / reach;
  return { ring: arena.radius * scale, base: Math.max(6, arena.base * scale), bases: arena.bases.map((base) => ({ x: 50 + (base.x - arena.x) * scale, y: 50 - (base.y - arena.y) * scale })) };
}
