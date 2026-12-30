// What is shown and what can be pressed. The server checks everything again
import { picturesOf } from "./uses.js";

export const fill = (text, values = {}) => String(text ?? "").replace(/\{(\w+)\}/g, (all, key) => String(values[key] ?? ""));

export const typeOf = (config, name) => config.types.find((k) => k.name === name) || config.types[0];

// A tier that left the config counts as the last one, like on the server
export const tierOf = (type, name) => type.tiers.find((k) => k.name === name) || type.tiers[type.tiers.length - 1];

const isOff = (list, name) => Array.isArray(list) && list.includes(name);

export function on(config, feature, gang) {
  if (!config.features[feature]) return false;
  if (!gang) return true;
  const type = typeOf(config, gang.type);
  return !isOff(type.off, feature) && !isOff(tierOf(type, gang.tier)?.off, feature);
}

const bit = (mask, place) => place >= 0 && Math.floor((mask || 0) / 2 ** place) % 2 === 1;

export function has(config, mask, name) {
  const right = config.rights.find((r) => r.name === name);
  return !!right && bit(mask, right.bit);
}

export const office = (config, mask, name) => bit(mask, config.council.rights.indexOf(name));

export function pagesOf(config, council) {
  const out = ["mine"];
  if (config.features.board) out.push("board");
  if (boardsOf(config).length > 0) out.push("rank");
  if (config.features.story) out.push("story");
  if (config.features.council && (council > 0 || config.council.public)) out.push("council");
  return out;
}

// The gang only says how many vehicles fit while the garage runs
export const hasCars = (config, gang) => gang.cars != null && !!config.cars && on(config, "cars", gang);

// The gang only says that it has vaults while raven_vault runs
export const hasVault = (config, gang) => !!gang.vault && !!config.vault && on(config, "vault", gang);

export const hasShop = (config, gang) => gang.tickets != null && on(config, "tickets", gang);

// away: the parts another resource has a window for, like { shop: true }
export function tabsOf(config, gang, me, away = {}) {
  const out = ["members"];
  if (hasCars(config, gang)) out.push("cars");
  if (hasVault(config, gang) && has(config, me.mask, "vault_open")) out.push("vault");
  if (hasShop(config, gang)) {
    if (on(config, "shop", gang) && !away.shop) out.push("shop");
    else if (!away.shop || !away.trade) out.push("tickets");
  }
  if (gang.welfare && on(config, "welfare", gang) && !away.welfare) out.push("welfare");
  if (on(config, "history", gang) && has(config, me.mask, "history")) out.push("history");
  if (on(config, "ranks", gang) && me.rank === 1) out.push("ranks");
  return out;
}

export function officeTabs(config, mask) {
  if (!office(config, mask, "see")) return ["staff"];
  const out = ["gangs"];
  if (config.features.wait) out.push("waits");
  if (boardsOf(config).length > 0 && KEEPS.some((right) => office(config, mask, right))) out.push("rank");
  out.push("staff");
  if (office(config, mask, "log")) out.push("log");
  return out;
}

const KEEPS = ["points", "reset", "prize"];

// The board of the citizens, where the others have the type of the gangs
export const PEOPLE = "*";

export function boardsOf(config, t = {}) {
  if (!config.features.ranking) return [];
  const out = config.types.filter((type) => !isOff(type.off, "ranking")).map((type) => ({ id: type.name, label: type.label }));
  if (config.features.rankPeople) out.push({ id: PEOPLE, label: t.rank_people });
  return out;
}

export const hasPrizes = (config, board) => !!config.features.prizes && (board === PEOPLE || !isOff(typeOf(config, board).off, "prizes"));

const place = (type, m) => (m.reserve ? type.ranks.length + 1 : m.rank);

export const above = (type, a, b) => a.n !== b.n && place(type, a) < place(type, b);

export function rankLabel(config, gang, rank) {
  const entry = typeOf(config, gang.type).ranks[rank - 1];
  return entry ? gang.ranks?.[entry.name]?.label || entry.label : "";
}

export const standing = (config, gang, member, t) => (member.reserve ? t.reserve : rankLabel(config, gang, member.rank));

function moves(config, gang, member, may, top) {
  const type = typeOf(config, gang.type);
  const out = [];
  if (member.rank === 1 && !member.reserve) return out;
  if (may.rank && !member.reserve) {
    if (member.rank - 1 > top) out.push({ id: "rank", to: member.rank - 1, up: true });
    if (member.rank + 1 <= type.ranks.length) out.push({ id: "rank", to: member.rank + 1, up: false });
  }
  if (may.reserve && !member.reserve && gang.spares > 0) out.push({ id: "reserve", to: true, full: gang.spare >= gang.spares });
  if (may.reserve && member.reserve) out.push({ id: "reserve", to: false, full: gang.main >= gang.most });
  if (may.lead) out.push({ id: "lead", full: !!member.reserve && gang.main >= gang.most });
  if (may.kick) out.push({ id: "kick" });
  return out;
}

export function memberActions(config, gang, me, member) {
  if (!above(typeOf(config, gang.type), me, member)) return [];
  const promote = on(config, "promote", gang);
  return moves(config, gang, member, {
    rank: promote && has(config, me.mask, "rank"),
    reserve: on(config, "reserve", gang) && has(config, me.mask, "reserve"),
    lead: promote && me.rank === 1 && !me.reserve,
    kick: on(config, "kick", gang) && has(config, me.mask, "kick"),
  }, me.rank);
}

export function officeActions(config, mask, gang, member) {
  const rank = office(config, mask, "rank");
  return moves(config, gang, member, { rank, reserve: rank && on(config, "reserve", gang), lead: rank, kick: office(config, mask, "kick") }, 1);
}

export const rightLabel = (right, t) => right.label || t[`right_${right.name}`] || right.name;

const shownRights = (config, gang) => config.rights.filter((r) => (!r.feature || on(config, r.feature, gang)) && (!r.whole || on(config, r.whole, gang)));

// The rights of one member in words
export function rightsOf(config, gang, member, t) {
  const type = typeOf(config, gang.type);
  const rank = member.reserve ? null : type.ranks[member.rank - 1];
  const own = gang.ranks?.[rank ? rank.name : "reserve"]?.rights;
  const list = member.rank === 1 && !member.reserve ? type.ranks[0].rights : own || (rank ? rank.rights : type.reserve);
  return shownRights(config, gang).filter((r) => list.includes(r.name)).map((r) => rightLabel(r, t));
}

const order = (a, b) => a.joined - b.joined || a.n - b.n;

export function groupsOf(config, gang, members, t) {
  const type = typeOf(config, gang.type);
  const out = type.ranks.map((rank, i) => ({
    key: rank.name,
    label: rankLabel(config, gang, i + 1),
    rows: members.filter((m) => !m.reserve && m.rank === i + 1).sort(order),
  }));
  out.push({ key: "reserve", label: t.reserves, most: gang.spares, rows: members.filter((m) => m.reserve).sort(order) });
  return out.filter((g) => g.rows.length > 0);
}

export const isAway = (member, days, now) => !member.on && member.seen > 0 && now - member.seen >= days * 86400;

export const awaySteps = (members, now) => [7, 14, 30].filter((days) => members.some((m) => isAway(m, days, now)));

const startOfDay = (at) => new Date(at * 1000).setHours(0, 0, 0, 0);

export const daysBetween = (from, to) => Math.round((startOfDay(to) - startOfDay(from)) / 86400000);

export function seenText(member, now, t) {
  if (member.on) return t.online;
  if (!member.seen) return member.seen === 0 ? t.never_seen : "";
  const days = daysBetween(member.seen, now);
  if (days <= 0) return t.today;
  if (days === 1) return t.yesterday;
  return fill(t.days_ago, { days });
}

export function datesOf(tag) {
  const make = (options) => {
    let format;
    try {
      format = new Intl.DateTimeFormat(tag, options);
    } catch {
      format = new Intl.DateTimeFormat("en-GB", options);
    }
    return (at) => (at ? format.format(new Date(at * 1000)) : "");
  };
  const day = make({ day: "numeric", month: "short" });
  const time = make({ hour: "2-digit", minute: "2-digit", hour12: false });
  const month = make({ month: "long", year: "numeric" });
  return {
    // 202612
    month: (number) => (number ? month(new Date(Math.floor(number / 100), (number % 100) - 1, 2).getTime() / 1000) : ""),
    day,
    time,
    week: make({ weekday: "short", day: "numeric", month: "short" }),
    full: make({ day: "numeric", month: "short", year: "numeric" }),
    stamp: (at) => (at ? `${day(at)} ${time(at)}` : ""),
  };
}

export function applyChange(view, change, me) {
  if (!view || view.gang.id !== change.id) return view;
  if (change.over) return null;
  const members = new Map(view.members.map((m) => [m.n, m]));
  for (const n of change.gone || []) members.delete(n);
  for (const row of change.rows || []) members.set(row.n, row);
  return { ...view, gang: change.head || view.gang, me: me || view.me, members: [...members.values()] };
}

export function applyBoard(board, answer) {
  const rows = new Map(answer.whole || !board ? [] : board.rows);
  for (const row of answer.rows || []) rows.set(row.id, row);
  for (const id of answer.gone || []) rows.delete(id);
  return { epoch: answer.epoch, rev: answer.rev, rows };
}

const plain = (text) => String(text || "").toLowerCase().replace(/\s+/g, "");

export function matches(query, ...texts) {
  const wanted = plain(query);
  return !wanted || texts.some((text) => plain(text).includes(wanted));
}

const byName = (a, b) => a.name.localeCompare(b.name);

// Without a rate a gang comes after all others
const byRate = (config) => (a, b) => (rateOf(config, b.record) ?? -1) - (rateOf(config, a.record) ?? -1) || (b.record?.won || 0) - (a.record?.won || 0) || byName(a, b);

export function boardOf(config, rows, typeName, query, sort) {
  const order = sort === "rate" ? byRate(config) : byName;
  const type = typeOf(config, typeName);
  const list = rows.filter((g) => g.type === type.name && matches(query, g.name, g.tag));
  return type.tiers
    .map((tier) => ({ tier: tier.name, color: tier.color, rows: list.filter((g) => g.tier === tier.name).sort(order) }))
    .filter((group) => group.rows.length > 0);
}

const EMPTY = { most: "deed_most_none", marks: "deed_marks_none" };
const TICKETS = ["ticket_trade", "ticket_in", "ticket_out", "bought", "ticket_back"];
// A script can say what the tickets were for
const WHY = ["ticket_in", "ticket_out"];
const ASKS = ["field_ask", "field_yes", "field_no"];

export const markLabel = (config, name) => config.marks.find((k) => k.name === name)?.label || name;

// "need:5" of the history of a contract
function contractValue(text, t, dates) {
  const [, key, value] = String(text || "").match(/^(\w+):([\s\S]*)$/) || [];
  if (key === "from" || key === "till") return dates.stamp(Number(value));
  if (key === "stake") return money(value, t.date_locale);
  if (key === "need") return value || "0";
  return value || t.story_empty;
}

export function deedText(config, row, t, dates) {
  const name = config.deeds[row.what - 1];
  let { before, after } = row;
  if (name === "points") after = signed(after, t.date_locale);
  else if (name === "month_won") before = dates.month(Number(before));
  else if (name === "marks") after = String(after || "").split(", ").filter(Boolean).map((m) => markLabel(config, m)).join(", ");
  else if (name === "protected") after = dates.stamp(Number(after));
  else if (name === "story_edit") {
    const what = t[`story_field_${String(after).split(":")[0]}`] || "";
    return fill(t.deed_story_edit, { who: row.who, what, before: contractValue(row.before, t, dates), after: contractValue(after, t, dates) });
  }
  else if (TICKETS.includes(name)) after = amountOf(after, t.date_locale);
  else if (ASKS.includes(name)) return fill(t[`deed_${name}`], { who: row.who, what: [t[`field_${before}`], after].filter(Boolean).join(", ") });
  const key = EMPTY[name] && !after ? EMPTY[name] : row.who && WHY.includes(name) ? `deed_${name}_why` : `deed_${name}`;
  return fill(t[key] || name, { who: row.who, what: row.thing ? thingText(row.thing, t.date_locale) : row.who, before, after });
}

export const deedNote = (config, row) => (["kicked", "left", "notice"].includes(config.deeds[row.what - 1]) ? row.after || "" : "");

// Who in the council it was is not always for everybody
export const byText = (row, t) => (row.council ? (row.by ? fill(t.by_council, { name: row.by }) : t.by_council_only) : row.by || t.by_script);

export function protectText(till, now, t) {
  const days = daysBetween(now, till);
  return days <= 0 ? t.protected_today : fill(t.protected_days, { days });
}

export const waitText = (days, t, name, values = {}) => fill(days > 0 ? t[`${name}_text`] : t[`${name}_text_now`], { ...values, days });

export const money = (amount, tag) => `$${Number(amount || 0).toLocaleString(tag || "en-GB")}`;

// "ce702e" as "206, 112, 46"
const NO_COLOR = [138, 146, 160];

function partsOf(hex) {
  const n = parseInt(String(hex || "").replace("#", ""), 16);
  return Number.isFinite(n) ? [(n >> 16) & 255, (n >> 8) & 255, n & 255] : NO_COLOR;
}

function lightOf(parts) {
  const [r, g, b] = parts.map((v) => {
    const c = v / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

const hexOf = (parts) => parts.map((v) => v.toString(16).padStart(2, "0")).join("");
const mixed = (parts, other, share) => parts.map((v) => Math.round(v + (other - v) * share));

// The colour exactly as it was chosen
export const rgbOf = (hex) => partsOf(hex).join(", ");

// The same colour for the light behind white texts: a very bright one is a little darker, one like the window a little brighter
export function toneOf(hex) {
  const parts = partsOf(hex);
  let out = parts;
  for (let share = 0.05; share < 1 && lightOf(out) > 0.5; share += 0.05) out = mixed(parts, 0, share);
  for (let share = 0.05; share < 1 && lightOf(out) < 0.04; share += 0.05) out = mixed(parts, 255, share);
  return out.join(", ");
}

// The light letters on a lit button, more than half way from the accent to white
export const litOf = (hex) => `rgb(${mixed(partsOf(hex), 255, 0.56).join(", ")})`;

// White letters on a light colour can not be read
export function onAccent(hex) {
  return lightOf(partsOf(hex)) > 0.45 ? "#10131b" : "#ffffff";
}

// "#3F78C8", "3f78c8" or "38c" as "3f78c8", null while it is no colour
export function codeOf(text) {
  const code = String(text).trim().replace(/^#/, "").toLowerCase();
  if (/^[0-9a-f]{6}$/.test(code)) return code;
  return /^[0-9a-f]{3}$/.test(code) ? code.replace(/./g, "$&$&") : null;
}

// Hue 0 to 360, the others 0 to 1
export function hsvOf(hex) {
  const [r, g, b] = partsOf(hex).map((v) => v / 255);
  const top = Math.max(r, g, b);
  const span = top - Math.min(r, g, b);
  const hue = !span ? 0 : top === r ? ((g - b) / span + 6) % 6 : top === g ? (b - r) / span + 2 : (r - g) / span + 4;
  return { h: hue * 60, s: top ? span / top : 0, v: top };
}

export function hexFrom({ h, s, v }) {
  const part = (n) => {
    const k = (n + h / 60) % 6;
    return Math.round(255 * (v - v * s * Math.max(0, Math.min(k, 4 - k, 1))));
  };
  return hexOf([part(5), part(3), part(1)]);
}

export const partOf = (hex, i) => partsOf(hex)[i];

// One of red, green and blue set to a number between 0 and 255
export function withPart(hex, i, value) {
  const n = Math.min(255, Math.max(0, Math.round(Number(value)) || 0));
  return hexOf(partsOf(hex).map((v, at) => (at === i ? n : v)));
}

export const SHAPES = {
  shield: "M60 6 108 20V58C108 86 88 104 60 114 32 104 12 86 12 58V20z",
  hex: "M60 5 109 32V88L60 115 11 88V32z",
  diamond: "M60 4 116 60 60 116 4 60z",
  disc: "M60 6a54 54 0 1 1 0 108 54 54 0 0 1 0-108z",
  flag: "M12 10H108V84L60 112 12 84z",
  cut: "M30 8H90L112 30V90L90 112H30L8 90V30z",
};

// A logo is a link, "/" and the name of an uploaded one, or a file in logos. small: the light one for lists
export function logoAddress(config, logo, small) {
  if (!logo) return null;
  if (logo.includes("://")) return logo;
  if (logo.startsWith("/")) return config?.logo?.base ? `${config.logo.base}${logo}${small ? "_s" : ""}.png` : null;
  return `logos/${logo}`;
}

export const letterSize = (tag) => (tag.length > 3 ? 26 : tag.length > 2 ? 32 : 42);

// What the leader set for the ranks, ready to change
export function rankDraft(config, gang) {
  const type = typeOf(config, gang.type);
  const out = type.ranks.map((r, i) => ({
    name: r.name,
    label: gang.ranks?.[r.name]?.label || r.label,
    rights: [...((i > 0 && gang.ranks?.[r.name]?.rights) || r.rights)],
  }));
  if (on(config, "reserve", gang) && gang.spares > 0) out.push({ name: "reserve", label: null, rights: [...(gang.ranks?.reserve?.rights || type.reserve)] });
  return out;
}

export function rankRows(config, gang) {
  const groups = [];
  for (const right of shownRights(config, gang)) {
    let group = groups.find((g) => g.name === right.group);
    if (!group) groups.push((group = { name: right.group, rights: [] }));
    group.rights.push(right);
  }
  return groups;
}

export function draftOf(draft) {
  const out = {};
  for (const rank of draft) out[rank.name] = { label: rank.label ?? undefined, rights: rank.rights };
  return out;
}

const asText = (value) => JSON.stringify(Array.isArray(value) ? [...value].sort() : value);

export const FIELDS = ["name", "tag", "color", "shape", "logo"];

// The fields of the form somebody can change, with what each asks of them: { [field]: { price, from, days, ask } }.
// council is the mask of a council member and null for members, whom it costs something. founding: the gang is not there yet
export function fieldsOf(config, gang, { council = null, founding = false } = {}) {
  const rules = tierOf(typeOf(config, gang.type), gang.tier)?.fields || {};
  const out = {};
  const logos = on(config, "logo", gang) && (config.logos.length > 0 || on(config, "logoLink", gang) || (!founding && on(config, "logoUpload", gang)));
  for (const name of FIELDS) {
    const { by, ...rule } = rules[name] || {};
    // Nothing to choose from is no field either
    if ((name === "logo" && !logos) || (name === "shape" && config.shapes.length < 2)) continue;
    if (founding && (name === "name" || name === "tag")) out[name] = {};
    else if (council !== null) {
      if (by !== "nobody" && (founding || office(config, council, "edit") || office(config, council, `edit_${name}`))) out[name] = {};
    } else if (by === "gang" && !(founding && (rule.price || rule.ask))) out[name] = rule;
  }
  return out;
}

export const canEdit = (config, gang, council = null) => (council !== null && office(config, council, "edit")) || Object.keys(fieldsOf(config, gang, { council })).length > 0;

// What the changes cost together, and whether all of them go to the council first. A logo that is taken off is free
export function costOf(fields, changes) {
  const asked = Object.keys(changes);
  const paid = asked.filter((name) => fields[name] && changes[name] !== "");
  return { price: paid.reduce((sum, name) => sum + (fields[name].price || 0), 0), ask: paid.length > 0 && asked.every((name) => paid.includes(name) && fields[name].ask) };
}

// Only what is different goes to the server. Tier, room and marks are for the council
export function changesOf(before, after, council) {
  const out = {};
  for (const key of [...FIELDS, ...(council ? ["tier", "most", "marks"] : [])]) {
    const value = key === "name" ? after.name.trim() : after[key];
    if (asText(value) !== asText(before[key])) out[key] = value;
  }
  return out;
}

// The gang can change while the form is open: what waits now, is not theirs any more or is there already does not go with the save
export const openOf = (changes, gang, can, still) =>
  Object.fromEntries(Object.entries(changes).filter(([name, value]) => !FIELDS.includes(name) || (can[name] && !still(name) && value !== (gang[name] || ""))));

// One gang of the board changed or is gone. What is older than the board is in it already
export function boardChange(board, { id, gang, rev }) {
  if (rev < board.rev) return board;
  return applyBoard(board, { epoch: board.epoch, rev, rows: gang ? [gang] : [], gone: gang ? [] : [id] });
}

// Only the one right changes. A right of a script that started later is not known here and stays as it is
export const withRight = (rights, name, on) => [...rights.filter((right) => right !== name), ...(on ? [name] : [])];

const sorted = (draft, shown) => JSON.stringify(draft.map((rank) => ({ ...rank, rights: rank.rights.filter((right) => !shown || shown.includes(right)).sort() })));

// shown: the rights that are on the page now, the server leaves the others as they are
export const sameDraft = (a, b, shown) => sorted(a, shown) === sorted(b, shown);

// Stories. The states have the numbers of the server
export const [WAITING, RUNNING, PAUSED, ENDED, CANCELLED] = [1, 2, 3, 4, 5];

// In percent, null while there are not enough results
export function rateOf(config, record) {
  const counted = record ? record.won + record.lost : 0;
  return counted > 0 && counted >= (config.story?.least || 1) ? Math.round((record.won / counted) * 100) : null;
}

export function resultOf(story, gang) {
  if (story.state === CANCELLED) return "cancelled";
  if (story.state !== ENDED) return null;
  if (story.sa === story.sb) return "draw";
  return story.sa > story.sb === (story.a.id === gang) ? "won" : "lost";
}

export function storiesOf(list, tab) {
  if (tab === "waiting") return list.filter((s) => s.state === WAITING).sort((a, b) => a.from - b.from || a.id - b.id);
  return list.filter((s) => s.state === RUNNING || s.state === PAUSED).sort((a, b) => a.till - b.till || a.id - b.id);
}

export function storyWhen(story, t, dates) {
  if (story.state === WAITING) return fill(t.story_starts, { date: dates.stamp(story.from) });
  if (story.state === RUNNING) return fill(t.story_ends, { date: dates.stamp(story.till) });
  if (story.state === PAUSED) return t.state_paused;
  if (story.state === CANCELLED) return t.state_cancelled;
  return fill(t.story_ended_on, { date: dates.stamp(story.at) });
}

// How it stands, or who won
export function storyEnd(story, t) {
  if (story.state === ENDED) return story.sa === story.sb ? t.story_draw : fill(t.story_winner, { gang: (story.sa > story.sb ? story.a : story.b).name });
  return { [WAITING]: t.state_waiting, [RUNNING]: t.state_running, [PAUSED]: t.state_paused, [CANCELLED]: t.state_cancelled }[story.state];
}

export const bannerText = ({ story, what }, t) => (what === "end" ? storyEnd(story, t) : t[`banner_${what}`]);

export function storyActions(story, now) {
  const go = { id: "start", text: story.state === WAITING ? "story_start" : "story_resume" };
  const rest = [{ id: "edit", text: "change" }, { id: "cancel", text: "story_cancel" }];
  const finish = { id: "finish", text: "story_finish" };
  if (story.state === WAITING) return [go, ...rest];
  if (story.state === RUNNING) return [{ id: "pause", text: "story_pause" }, finish, ...rest];
  if (story.state === PAUSED) return [go, finish, ...rest];
  const decided = story.need && Math.max(story.sa, story.sb) >= story.need;
  return story.state === ENDED && !decided && story.till > now ? [go] : [];
}

// What the contract sends: everything for a new one, for a story only what is different. null when it can not work
export function contractOf(config, form, story) {
  const name = form.name.trim();
  const fights = Number(form.fights);
  if (name.length < 2 || !(fights > 0) || (!form.now && form.till <= form.from)) return null;
  const all = { name, fights, need: Number(form.need) || 0, count: form.count.trim(), place: form.place.trim(), from: form.now ? false : form.from, till: form.till };
  if (config.features.stake) all.stake = Number(form.stake) || 0;
  if (!story) return all;
  const before = { ...story, need: story.need || 0, count: story.count || "", place: story.place || "", stake: story.stake || 0 };
  return Object.fromEntries(Object.entries(all).filter(([key, value]) => value !== before[key]));
}

const two = (n) => String(n).padStart(2, "0");

export function clockOf(at) {
  const date = new Date(at * 1000);
  return `${two(date.getHours())}:${two(date.getMinutes())}`;
}

// "20:30", "2030" or "8.05" on the same day
export function atTime(at, text) {
  const [, hours, minutes] = String(text).trim().match(/^(\d{1,2})[:.]?(\d{2})$/) || [];
  if (hours === undefined || Number(hours) > 23 || Number(minutes) > 59) return null;
  return Math.floor(new Date(at * 1000).setHours(Number(hours), Number(minutes), 0, 0) / 1000);
}

export function moveDay(at, by) {
  const date = new Date(at * 1000);
  return Math.floor(date.setDate(date.getDate() + by) / 1000);
}

export function storyMap(before, story) {
  const out = new Map(before);
  if (story.state <= PAUSED) out.set(story.id, story);
  else out.delete(story.id);
  return out;
}

// The first page of a list again, newest first. Older pages that were opened stay below it
export function joined(old, next) {
  const first = old.rows[0];
  if (!first || !next.rows.some((row) => row.id === first.id)) return { rows: next.rows, more: next.more };
  const last = next.rows[next.rows.length - 1].id;
  const older = old.rows.filter((row) => row.id < last);
  return { rows: [...next.rows, ...older], more: older.length > 0 ? old.more : next.more };
}

// Vehicles
export const carName = (car) => car.name || car.label || car.plate;

// Whoever has it now, or had it last
export function carNow(car, t, dates) {
  if (car.state === "out") return { top: car.with || t.car_out, small: car.with ? dates.stamp(car.since) : car.last ? fill(t.car_last_was, { name: car.last }) : "", out: true };
  return { top: car.state === "pound" ? t.car_pound : t.car_in, small: car.last ? fill(t.car_last_was, { name: car.last }) : car.place || "" };
}

export function carWho(config, gang, car, t) {
  if (!car.least) return t.car_who_all;
  const count = car.people?.length || 0;
  if (car.least === 1) return count ? fill(t.car_who_leader_more, { count }) : t.car_who_leader;
  return fill(count ? t.car_who_more : t.car_who_rank, { rank: rankLabel(config, gang, car.least), count });
}

// The ones a rule leaves out, so they can be chosen beside it
export const carOthers = (members, least) => (least ? members.filter((m) => m.reserve || m.rank > least).sort((a, b) => a.rank - b.rank || order(a, b)) : []);

export function carActions(config, gang, me, car) {
  const may = (right) => !!me && has(config, me.mask, right);
  return {
    rules: on(config, "carRules", gang) && may("car_rules"),
    lock: on(config, "carLock", gang) && may("car_lock") && !!car.given && !car.locked,
    back: !car.locked && (!!car.mine || may("car_remove")) && (!car.given || car.state === "garage"),
  };
}

export const mayPut = (config, gang, me) => has(config, me.mask, "car_put") && (on(config, "carLend", gang) || on(config, "carGive", gang));

const RIDE_WHY = ["left", "disbanded", "expired", "off"];

export function rideText(config, row, t) {
  const what = config.cars.list[row.what - 1];
  // Why the garage took it out of the gang is a word, a place is a name
  const place = what === "back" ? (RIDE_WHY.includes(row.place) ? t[`ride_why_${row.place}`] : "") : row.place;
  const numbers = ["out", "in"].includes(what) && row.engine != null ? fill(t.car_shape, row) : "";
  return { text: fill(t[`ride_${what}`] || what, { who: row.who || "" }), small: [place, numbers].filter(Boolean).join(", ") };
}

const pictures = (folder, ext, ...names) => (folder && names[0] ? [...new Set(names.flatMap((name) => [name, name.toLowerCase()]))].map((file) => `${folder}${encodeURIComponent(file)}${ext}`) : []);

// The shop has vehicles and items also without the garage and the vaults
export const carPictures = (config, car) => pictures(config.cars?.images ?? config.goods?.cars, config.cars?.ext ?? config.goods?.carExt, car.code);

// Vaults
export const amountOf = (value, tag) => Number(value || 0).toLocaleString(tag || "en-GB");

export const fullOf = (used, most) => (most > 0 ? Math.min(1, Math.max(0, (used || 0) / most)) : 0);

// A vault without a limit only says how much is in it
export const usedText = (used, most, t, tag) => (most > 0 ? fill(t.count_of, { count: amountOf(used, tag), most: amountOf(most, tag) }) : amountOf(used, tag));

export const vaultWho = (config, gang, vault, t) => (vault.least ? carWho(config, gang, { least: vault.least }, t) : t.vault_who_all);

const STORED = ["put", "take", "used", "given"];

// One line of who moved what: { text, count, add, by }
export function storedText(row, t, tag) {
  const what = STORED[row.act - 1];
  const add = what === "put" || what === "given";
  return { text: t[`stored_${what}`] || "", count: `${add ? "+" : "-"}${row.kind === 2 ? money(row.amount, tag) : amountOf(row.amount, tag)}`, add, by: row.staff ? t.stored_staff : row.by || t.by_script };
}

// What a member may still take out today
export const dayLeft = (day, t, tag) =>
  (day || []).map(({ what, most, left }) => {
    const text = (value) => (what === "accounts" ? money(value, tag) : amountOf(value, tag));
    return { what, label: t[`day_${what}`], text: fill(t.count_of, { count: text(left), most: text(most) }), none: !left };
  });

export const itemPictures = (config, item, pieces) => pictures(config.vault?.images ?? config.goods?.items, config.vault?.ext ?? config.goods?.itemExt, ...picturesOf(pieces, item));

// Ranking. The numbers are the ones of the server
export const [POINTS, RESET, PRIZES] = [1, 2, 3];
const [COUNCIL, ADMIN] = [1, 2];

export const signed = (value, tag) => `${Number(value) > 0 ? "+" : Number(value) < 0 ? "-" : ""}${amountOf(Math.abs(Number(value)), tag)}`;

// A citizen has no badge, so the first letters of the name stand in one
export function faceOf(config, row) {
  if (row.shape) return row;
  const words = String(row.name || "").split(/\s+/).filter(Boolean);
  const tag = words.slice(0, 2).map((word) => [...word][0]).join("").toUpperCase();
  return { tag, color: config.colors[row.id % config.colors.length], shape: "disc" };
}

export const groupLabel = (config, name) => config.ranking.groups.find((group) => group.name === name)?.label || name;

export const placeText = ({ from, to }, t) => (from === to ? fill(t.rank_place, { from }) : fill(t.rank_places, { from, to }));

export function handText(row, t) {
  if (row.who === ADMIN) return row.by ? fill(t.by_admin, { name: row.by }) : t.by_admin_only;
  if (row.who === COUNCIL) return row.by ? fill(t.by_council, { name: row.by }) : t.by_council_only;
  return row.by || t.by_script;
}

// One line of the log everybody reads: { amount, title, small }
export function rankText(config, row, t, dates) {
  const by = handText(row, t);
  const group = row.group ? groupLabel(config, row.group) : "";
  if (row.what === PRIZES) return { title: t.rank_log_prizes, small: by };
  const span = row.month ? dates.month(row.month) : t.rank_ever;
  if (row.what === RESET) return { title: row.holder ? row.holder.name : t.rank_log_reset, small: [row.holder && t.rank_log_reset_one, group || t.rank_all, span, by].filter(Boolean).join(", ") };
  return { amount: signed(row.points, t.date_locale), title: row.holder?.name || "", small: [group, by].filter(Boolean).join(", ") };
}

// The months that can be looked at, the oldest first, and the one beside another
export const monthBeside = (page, month, step) => {
  const all = [...page.months.filter((one) => one < page.month).sort((a, b) => a - b), page.month];
  return all[all.indexOf(month) + step];
};

// Everybody on a board with the points of the month and of all time, and the gangs without any. A board only has its best, so what is
// not on it is null and not 0 while there are more
export function holdersOf(type, gangs, month, ever) {
  const out = new Map();
  for (const row of [...month.rows, ...ever.rows, ...(type === PEOPLE ? [] : gangs.filter((gang) => gang.type === type).sort(byName))]) {
    if (!out.has(row.id)) out.set(row.id, { id: row.id, name: row.name, tag: row.tag, color: row.color, shape: row.shape, logo: row.logo });
  }
  for (const [key, page] of [["month", month], ["ever", ever]]) {
    const points = new Map(page.rows.map((row) => [row.id, row]));
    for (const row of out.values()) {
      row[key] = points.get(row.id)?.points ?? (page.count > page.rows.length ? null : 0);
      row[`${key}Place`] = points.get(row.id)?.place;
    }
  }
  return [...out.values()];
}

const whole = (text) => (/^\d{1,9}$/.test(String(text).trim()) ? Number(text) : 0);

// Things that were picked. A weapon and a vehicle are one, only a weapon has rounds
export const goodDraft = ({ count, ammo, ...good }) => ({ ...good, count: String(count || 1), ammo: String(ammo || "") });

// null when there is nothing, or a number is missing
export function goodsOf(rows) {
  const out = rows.map((row) => {
    const count = row.kind >= WEAPON ? 1 : whole(row.count);
    if (count < 1) return null;
    const good = { kind: row.kind, name: row.name, count };
    if (row.kind === WEAPON && whole(row.ammo)) good.ammo = whole(row.ammo);
    if (row.kind === VEHICLE) Object.assign(good, row.type && { type: row.type }, row.garage && { garage: row.garage });
    return good;
  });
  return out.length > 0 && out.every(Boolean) ? out : null;
}

export const goodKey = (good) => `${good.kind}:${good.name}`;

// "100,000" while it is typed, 100000 for the server
export const digitsOf = (text, most = 9) => String(text).replace(/\D/g, "").replace(/^0+(?=\d)/, "").slice(0, most);

// Kinds there is something of. What the council may give none of is not offered
export const kindsOf = (list, limits) =>
  [["item", ITEM], ["account", MONEY], ["weapon", WEAPON], ["vehicle", VEHICLE]].filter(([key, kind]) => (!limits || limits[key] > 0) && list.some((good) => good.kind === kind)).map(([, kind]) => kind);

// What can be picked, by the name players read. Two with the same one get the name of the server as a hint
export function pickList(list, kind, query, tag) {
  const all = list.filter((good) => good.kind === kind);
  const seen = new Map();
  for (const good of all) seen.set(goodName(good), (seen.get(goodName(good)) || 0) + 1);
  const { compare } = new Intl.Collator(tag, { numeric: true });
  return all
    .filter((good) => matches(query, goodName(good), good.name))
    .map((good) => ({ ...good, hint: seen.get(goodName(good)) > 1 ? good.name : "" }))
    .sort((a, b) => compare(goodName(a), goodName(b)) || compare(a.name, b.name));
}

// Picks a thing, or lets go of one that was picked. Of two of the same the last one goes
export function pickGood(rows, good, most) {
  const at = rows.map(goodKey).lastIndexOf(goodKey(good));
  if (at >= 0) return rows.filter((row, i) => i !== at);
  return rows.length < most ? [...rows, goodDraft(good)] : rows;
}

// How many things this place can have, when all places of the board share a limit
export const roomFor = (rows, row, { things, together }) => Math.min(things, together - rows.reduce((sum, one) => sum + (one === row ? 0 : one.goods.length), 0));

// What the places win, ready for the server. null when a place is missing, there twice or wins nothing
export function prizesOf(rows, places) {
  const out = rows.map((row) => ({ from: whole(row.from), to: whole(row.to) || whole(row.from), goods: goodsOf(row.goods) }));
  if (out.some((row) => row.from < 1 || row.to < row.from || row.to > places || !row.goods)) return null;
  out.sort((a, b) => a.from - b.from);
  return out.some((row, i) => i > 0 && row.from <= out[i - 1].to) ? null : out;
}

export const limitText = (limits, t, tag) =>
  [["account", MONEY], ["item", ITEM], ["weapon", WEAPON], ["vehicle", VEHICLE]].map(([key, kind]) => `${t[`rank_kind_${kind}`]} ${goodCount(kind, limits[key] || 0, tag)}`).join(", ");

// Things of the shop and the welfare
export const [ITEM, MONEY, WEAPON, VEHICLE] = [1, 2, 3, 4];

export const goodName = (good) => good.label || good.name;

export const goodCount = (kind, count, tag) => (kind === MONEY ? money(count, tag) : amountOf(count, tag));

// "12 Bread", "$500 Cash", "Baseball Bat" or "Sultan, ABC 123"
export function thingText(thing, tag) {
  if (thing.kind === VEHICLE) return [goodName(thing), thing.plate].filter(Boolean).join(", ");
  return thing.kind === WEAPON && thing.count === 1 ? goodName(thing) : `${goodCount(thing.kind, thing.count, tag)} ${goodName(thing)}`;
}

// How often it can be bought or handed in with what there is
export const timesOf = (config, each, has) => Math.max(0, Math.min(config.goods.times, Math.floor(has / each)));

export const mayBuy = (config, gang, me) => on(config, "shop", gang) && has(config, me.mask, "shop_buy");

// Weapons go one by one
export const outMost = (row) => (row.kind === WEAPON ? 1 : row.count);

// How far the signatures are between the level before and this one
export function levelFill(levels, i, signs) {
  const from = i > 0 ? levels[i - 1].signs : 0;
  return levels[i].open ? 1 : fullOf(signs - from, levels[i].signs - from);
}

export function levelState(level, signs, t) {
  if (level.open) return t.welfare_open;
  if (level.low) return level.tier ? fill(t.shop_from_tier, { tier: level.tier }) : t.welfare_tier;
  return fill(t.welfare_need, { count: signs, most: level.signs });
}
