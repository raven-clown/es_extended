const items = [
  { name: "money", label: "Cash", count: 15200, type: "accounts", category: "accounts" },
  { name: "black_money", label: "Dirty money", count: 3200, type: "accounts", category: "accounts" },
  { name: "bread", label: "Bread", count: 6, type: "items", category: "default" },
  { name: "water", label: "Water", count: 4, type: "items", category: "default" },
  { name: "phone", label: "Phone", count: 1, type: "items", category: "items" },
  { name: "lockpick", label: "Lockpick", count: 3, type: "items", category: "illegal" },
  { name: "WEAPON_PISTOL", label: "Pistol", count: 48, type: "weapon", category: "combat" },
  { name: "WEAPON_KNIFE", label: "Knife", count: 0, type: "weapon", category: "combat" },
  { name: "card_vip", label: "VIP Card", count: 1, type: "items", category: "items" },
  { name: "card_x2", label: "x2 Card", count: 1, type: "items", category: "items" },
  { name: "WEAPON_BOTTLE_LV1", label: "Bottle LV1", count: 0, type: "weapon", category: "combat" },
];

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
  const secondary = new URLSearchParams(location.search).has("search");
  return [
    {
      action: "init",
      config: {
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
    { action: "shortcuts", data: [{ row: 1, slot: 1, item: items[6] }, { row: 1, slot: 2, item: items[2] }] },
    secondary
      ? {
          action: "secondary",
          items,
          sec: items.slice(0, 5),
          block: { items: { type: "blacklist", list: [] }, weapons: { type: "blacklist", list: [] }, accounts: { type: "whitelist", list: ["black_money"] } },
          title: "JOHN DOE",
          label: "PLAYER",
          icon: "material-symbols:person-search",
        }
      : { action: "open", items },
  ];
}
