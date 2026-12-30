import { mockBox, mockPicker, mockShown } from "./mockVaults.js";

const items = [
  { name: "money", label: "Cash", count: 1284500, type: "accounts", category: "accounts" },
  { name: "black_money", label: "Dirty money", count: 3200, type: "accounts", category: "accounts" },
  { name: "bread", label: "Bread", count: 6, weight: 0.25, type: "items", category: "default" },
  { name: "water", label: "Water", count: 4, weight: 0.5, limit: 10, type: "items", category: "default" },
  { name: "phone", label: "Phone", count: 1, type: "items", category: "items" },
  { name: "lockpick", label: "Lockpick", count: 3, limit: 3, type: "items", category: "illegal" },
  { name: "WEAPON_PISTOL", label: "Pistol", count: 48, type: "weapon", category: "combat" },
  { name: "WEAPON_KNIFE", label: "Knife", count: 0, type: "weapon", category: "combat" },
  { name: "card_vip", label: "VIP Card", count: 1, type: "items", category: "items" },
  { name: "card_x2", label: "x2 Card", count: 1, type: "items", category: "items" },
  { name: "WEAPON_BOTTLE_LV1", label: "Bottle LV1", count: 0, type: "weapon", category: "combat" },
  { name: "WEAPON_BAT", label: "Bat", count: 0, type: "weapon", category: "combat" },
  { name: "WEAPON_BATTLEAXE", label: "Battle axe", count: 0, type: "weapon", category: "combat" },
  { name: "toolkit", label: "Toolkit", count: 2, type: "items", category: "work" },
  { name: "shirt_black", label: "Black shirt", count: 1, type: "items", category: "fashion" },
];

// ?uses adds items with a number of uses, what each piece is comes from the core in the game
const can = (left) => ({ base: "tool_can", tier: 0, left, max: 5, pictures: left ? ["tool_can"] : ["tool_can_empty", "tool_can"] });
const vest = (tier, left, max) => ({ base: "gear_vest", tier, left, max, pictures: [left === 0 ? "gear_vest_broken" : tier ? "gear_vest_heavy" : left <= max / 4 ? "gear_vest_worn" : "gear_vest", "gear_vest"] });
const PIECES = { tool_can__0_5: can(5), tool_can__0_3: can(3), tool_can__0_0: can(0), gear_vest__0_8: vest(0, 8, 8), gear_vest__0_2: vest(0, 2, 8), gear_vest__1_13: vest(1, 13, 16), gear_vest__0_0: vest(0, 0, 8) };
const piece = (name, label, count = 1) => ({ name, base: PIECES[name].base, label, count, type: "items", category: "work" });
const PIECED = [piece("tool_can__0_5", "Watering can"), piece("tool_can__0_3", "Watering can"), piece("tool_can__0_0", "Watering can", 2), piece("gear_vest__0_8", "Vest", 3), piece("gear_vest__0_2", "Vest"), piece("gear_vest__1_13", "Heavy vest"), piece("gear_vest__0_0", "Vest")];

export const mockPieces = () => PIECES;

export function mockWorks(name) {
  const p = PIECES[name];
  const money = (count, ok) => ({ kind: "accounts", name: "money", label: "Cash", count, have: ok ? count : 0 });
  const part = (item, label, count) => ({ kind: "items", name: item, label, count, have: count });
  if (p.base === "tool_can") return p.left === p.max ? [] : [{ how: "refill", price: [part("water", "Water", 1)], left: 5, max: 5, ok: true }];
  const list = [];
  if (p.left < p.max) list.push({ how: "repair", price: [part("mat_fabric", "Fabric", 2), money(500, true)], left: p.max, max: p.max, ok: true });
  if (p.left && !p.tier) list.push({ how: "upgrade", price: [part("mat_iron", "Iron", 5), money(2500, false)], left: p.left + 8, max: 16, ok: false });
  return list;
}

const now = Math.floor(Date.now() / 1000);

export function mockKeyInfo(plate) {
  const h = (renter, start, hours, price, ended, reason) => ({
    renter_name: renter, owner_name: "Somchai Jaidee", hours, price, fee: 15000,
    started_at: now - start, ends_at: now - start + hours * 3600, ended_at: ended ? now - start + hours * 3600 : null, end_reason: reason,
  });
  if (plate === "RNT 0042") {
    return {
      plate, now, owner: "Somchai Jaidee", renter: "Malee Srisuk", rentUntil: now + 2 * 86400 + 3 * 3600, rentGarage: "Legion Square",
      history: [h("Malee Srisuk", 21 * 3600, 72, 450000, false), h("Niran Kaewdee", 9 * 86400, 24, 120000, true, "time"), h("Anan Boonmee", 20 * 86400, 48, 200000, true, "passed")],
    };
  }
  if (plate === "CAB 5521") {
    return { plate, now, owner: "Prasert Wongsa", renter: "Somchai Jaidee", rentUntil: now + 50 * 60, history: [h("Somchai Jaidee", 23 * 3600, 24, 90000, false)] };
  }
  return { plate, now, owner: "Somchai Jaidee", history: [] };
}

export function mockMessages() {
  const params = new URLSearchParams(location.search);
  const secondary = params.has("search");
  if (params.has("uses") && !items.some((i) => i.base)) items.push(...PIECED);
  const one = ({ id = "box", ...box }) => ({ action: "secondary", items, boxes: [{ id, ...box }] });
  // ?vaults=mine,family opens one or two owned vaults, ?vaults the list
  const owned = params.has("vaults") ? params.get("vaults").split(",").filter(Boolean).map((v) => `vault:${v}`) : null;
  if (owned) mockShown(owned, items);
  const img = params.get("img");
  const pictures = img
    ? Object.entries({ phone: "box_card_new", bread: "box_gift", water: "b_dose_a", lockpick: "b_lockpick", toolkit: "b_pliers", shirt_black: "box_armor", WEAPON_PISTOL: "WEAPON_REVOLVER_RT", WEAPON_KNIFE: "WEAPON_MACHETE_LV1", WEAPON_BAT: "WEAPON_POOLCUE_LV1", WEAPON_BATTLEAXE: "WEAPON_KNUCKLE_LV2" }).map(([name, file]) => ({ action: "image", name, src: `${img}/${file}.png` }))
    : [];
  return [
    ...pictures,
    { action: "me", me: { id: params.has("noid") ? null : 12, name: params.has("noname") ? null : "Somchai Jaidee", max: params.has("noweight") ? null : 30 } },
    {
      action: "init",
      config: {
        imagePath: params.get("img") || undefined,
        filters: [
          { name: "all", label: "ALL", icon: "ion:grid-outline", default: true },
          { name: "combat", label: "COMBAT", icon: "mdi:pistol" },
          { name: "work", label: "WORK", icon: "mdi:briefcase-outline" },
          { name: "illegal", label: "ILLEGAL", icon: "mdi:skull-outline" },
          { name: "fashion", label: "FASHION", icon: "mdi:tshirt-crew-outline" },
        ],
        order: { default: 1, accounts: 2, combat: 3, work: 4, items: 5, illegal: 6, fashion: 7 },
        actions: {
          accounts: { use: { type: "whitelist", list: [] }, shortcut: { type: "blacklist", list: ["money", "black_money"] } },
          weapon: { drop: { type: "whitelist", list: [] }, give: { type: "whitelist", list: [] } },
        },
        noAmmo: { WEAPON_KNIFE: true },
        dropCountdown: { lockpick: 10 },
        slots: 7,
        ...(owned?.includes("vault:bare") ? { clicks: { shift: false, ctrl: false, alt: false }, moveKeys: {} } : {}),
      },
      favorites: ["items::phone"],
    },
    {
      action: "keys",
      data: {
        now,
        images: { path: "", ext: ".png" },
        rent: { enabled: true, maxHours: 168, maxPrice: 10000000, fee: 15000, feePercent: 0 },
        transferFee: 0,
        keys: [
          { plate: "ABC 1234", model: 1, display: "SULTAN", label: "Sultan", role: "owner", state: "garage", parking: "Legion Square", give: true, rent: true },
          { plate: "RNT 0042", model: 2, display: "ZENTORNO", label: "Zentorno", role: "owner", state: "garage", parking: "Legion Square", rentUntil: now + 2 * 86400 + 3 * 3600, give: false, giveWhy: "This vehicle is rented out until 15/12/2026 18:00", rent: false, rentWhy: "This vehicle is rented out until 15/12/2026 18:00" },
          { plate: "VIP 7777", model: 3, display: "T20", label: "T20", role: "owner", state: "out", expires: now + 9 * 3600, give: false, giveWhy: "Vehicles with an expiry date cannot be given or rented", rent: false, rentWhy: "Vehicles with an expiry date cannot be given or rented" },
          { plate: "CAB 5521", model: 4, display: "ELEGY", label: "Elegy Retro", role: "renter", state: "out", rentUntil: now + 50 * 60, give: true },
          { plate: "OLD 0001", model: 5, display: "PANTO", label: "Panto", role: "owner", state: "expired", parking: "Airport", give: false, giveWhy: "Vehicles with an expiry date cannot be given or rented", rent: false, rentWhy: "Vehicles with an expiry date cannot be given or rented" },
        ],
      },
    },
    {
      action: "expiry",
      offset: 0,
      warn: 86400,
      items: { card_vip: now + 6 * 86400 + 5 * 3600, card_x2: now + 5 * 3600 + 12 * 60 },
      weapon: { WEAPON_BOTTLE_LV1: now + 40 * 60 },
    },
    {
      action: "bound",
      data: { items: { card_vip: { give: false, drop: false }, card_x2: { give: false, drop: false } }, weapon: { WEAPON_BOTTLE_LV1: { give: false, drop: false } } },
    },
    {
      action: "shortcuts",
      data: [
        { row: 1, slot: 1, item: items[6] },
        { row: 1, slot: 2, item: items[2] },
        { row: 1, slot: 3, item: { name: "ABC 1234", type: "key", label: "Sultan", category: "keys" } },
        { row: 2, slot: 1, item: items[3] },
        ...(params.has("uses") ? ["tool_can", "gear_vest"].map((name, i) => ({ row: 1, slot: 4 + i, item: { name, type: "items", label: i ? "Vest" : "Watering can", category: "work" } })) : []),
      ],
    },
    owned
      ? { action: "secondary", items, boxes: owned.map(mockBox), picker: owned.length ? null : mockPicker() }
      : params.has("trunk")
      ? one({
          items: [items[1], items[2], items[5], items[12], items[13], ...(params.has("uses") ? PIECED.slice(1, 6) : [])],
          block: { items: { type: "blacklist", list: [] }, weapons: { type: "blacklist", list: [] }, accounts: { type: "whitelist", list: ["black_money"] } },
          title: "ABC 1234  18.5 / 60",
          label: "Trunk",
          icon: "mdi:car-back",
          slots: params.has("noslots") ? null : 12,
          unit: "kg",
        })
      : params.has("vault") || params.has("empty")
      ? one({
          items: params.has("empty") ? [] : items.slice(2, 6),
          block: { items: { type: "blacklist", list: [] }, weapons: { type: "blacklist", list: [] }, accounts: { type: "whitelist", list: [] } },
          title: params.has("empty") ? "PERSONAL VAULT  0 / 500" : "PERSONAL VAULT  12 / 500",
          label: "Personal vault",
          icon: "lucide:vault",
        })
      : secondary
      ? one({
          items: [items[0], items[1], items[2], items[5], items[6], items[8], items[13]],
          block: { items: { type: "blacklist", list: [] }, weapons: { type: "blacklist", list: [] }, accounts: { type: "whitelist", list: ["black_money"] } },
          title: "John Doe",
          label: "Search",
          icon: "mdi:police-badge",
          access: { mode: "job", put: true, takeBound: false, id: 34 },
        })
      : params.has("rob")
      ? one({
          items: [items[0], items[1], items[2], items[5], items[6], items[8], items[13]],
          block: { items: { type: "whitelist", list: ["lockpick", "toolkit"] }, weapons: { type: "whitelist", list: [] }, accounts: { type: "whitelist", list: ["money", "black_money"] } },
          title: "John Doe",
          label: "Rob",
          icon: "mdi:skull-outline",
          access: { mode: "rob", put: false, takeBound: false, id: 34 },
        })
      : params.has("admin")
      ? one({
          items: [items[0], items[1], items[2], items[5], items[6], items[8], items[13]],
          block: { items: { type: "blacklist", list: [] }, weapons: { type: "blacklist", list: [] }, accounts: { type: "blacklist", list: [] } },
          title: "John Doe",
          label: "Inspect",
          icon: "material-symbols:person-search",
          access: { mode: "admin", put: true, takeBound: true, putBound: true, id: 34 },
        })
      : { action: "open", items },
  ];
}
