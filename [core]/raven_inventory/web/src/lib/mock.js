const items = [
  { name: "money", label: "Cash", count: 15200, type: "accounts", category: "accounts" },
  { name: "black_money", label: "Dirty money", count: 3200, type: "accounts", category: "accounts" },
  { name: "bread", label: "Bread", count: 6, type: "items", category: "default" },
  { name: "water", label: "Water", count: 4, type: "items", category: "default" },
  { name: "phone", label: "Phone", count: 1, type: "items", category: "items" },
  { name: "lockpick", label: "Lockpick", count: 3, type: "items", category: "illegal" },
  { name: "WEAPON_PISTOL", label: "Pistol", count: 48, type: "weapon", category: "combat" },
  { name: "WEAPON_KNIFE", label: "Knife", count: 0, type: "weapon", category: "combat" },
];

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
