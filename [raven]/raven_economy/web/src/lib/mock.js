export const mockLocale = {
  all: "All",
  sell: "Sell",
  buy: "Buy",
  trade: "Exchange",
  mission: "Missions",
  search: "Search",
  empty: "Nothing here",
  you_give: "You give",
  you_get: "You get",
  have: "Have %s",
  ready: "Ready x%s",
  not_ready: "Not enough yet",
  times: "Amount",
  max: "Max",
  confirm_sell: "Sell",
  confirm_buy: "Buy",
  confirm_trade: "Exchange",
  confirm_mission: "Deliver",
  left: "%s left",
  left_today: "%s left today",
  left_week: "%s left this week",
  stock: "Stock %s",
  sold_out: "Sold out",
  done: "Done",
  resets: "Resets in %s",
  time_d: "%sd",
  time_h: "%sh",
  time_m: "%sm",
  time_s: "%ss",
  locked: "Locked",
  pick: "Choose an offer",
  total: "Total",
  guide: "Price guide",
  guide_hint: "Prices at every shop. Find sets a waypoint",
  find: "Find",
  go: "Go",
  close: "Close",
  sells_for: "Sells for",
  costs: "Costs",
  reward: "Reward",
  kind_sell: "Sell",
  kind_buy: "Buy",
  kind_trade: "Exchange",
  kind_mission: "Mission",
  traded: "Done",
  working: "Working",
  tickets: "Gang tickets",
};

export const mockSetup = {
  locale: mockLocale,
  images: "",
  accounts: {
    money: { label: "Cash", icon: "cash" },
    bank: { label: "Bank", icon: "bank" },
    black_money: { label: "Dirty money", icon: "dirty" },
  },
};

const now = Math.floor(Date.now() / 1000);
const tomorrow = now + 5 * 3600 + 23 * 60;
const nextWeek = now + 3 * 86400 + 4 * 3600;

const item = (name, count = 1) => ({ t: "item", name, count });
const acc = (name, count) => ({ t: "account", name, count });
const sell = (name, price, extra = {}) => ({ id: `sell:${name}:>:money`, kind: "sell", trade: "sell", give: [item(name)], get: [acc("money", price)], max: 100, ...extra });

const seafood = {
  shop: { id: "economy", label: "ECONOMY", description: "Seafood buyer. Bring a full set of all five for the set price", icon: "fish" },
  now,
  have: { work_shellfish: 42, work_shrimp: 17, work_seaweed: 30, work_crab: 6, work_squid: 0 },
  labels: { work_shellfish: "Shellfish", work_shrimp: "Shrimp", work_seaweed: "Seaweed", work_crab: "Crab", work_squid: "Squid" },
  accounts: { money: 12500 },
  offers: [
    sell("work_shellfish", 25, { label: "Shellfish" }),
    sell("work_shrimp", 25, { label: "Shrimp" }),
    sell("work_seaweed", 25, { label: "Seaweed" }),
    sell("work_crab", 25, { label: "Crab" }),
    sell("work_squid", 25, { label: "Squid" }),
    {
      id: "seafood_set",
      kind: "sell",
      trade: "sell",
      label: "Seafood set",
      description: "One of each, 400% set bonus",
      give: [item("work_shellfish"), item("work_shrimp"), item("work_seaweed"), item("work_crab"), item("work_squid")],
      get: [acc("money", 625)],
      max: 100,
    },
  ],
};

const corner = {
  shop: { id: "corner_store", label: "Corner Store", description: "Food, drinks and basics", icon: "cart" },
  now,
  have: { bread: 2, water: 0, phone: 1 },
  labels: { bread: "Bread", water: "Water", phone: "Phone" },
  accounts: { money: 340, bank: 12540300 },
  offers: [
    { id: "buy:bread:>:money", kind: "buy", trade: "buy", label: "Bread", give: [acc("money", 15)], get: [item("bread")], max: 100 },
    { id: "buy:water:>:money", kind: "buy", trade: "buy", label: "Water", give: [acc("money", 10)], get: [item("water")], max: 100 },
    { id: "water_pack", kind: "buy", trade: "buy", label: "Water x5", give: [acc("money", 45)], get: [item("water", 5)], max: 100 },
    { id: "buy:gold:>:bank", kind: "buy", trade: "buy", label: "Gold bar", give: [acc("bank", 2500000)], get: [item("gold")], max: 5 },
    { id: "sell:bread:>:money", kind: "sell", trade: "sell", label: "Bread", give: [item("bread")], get: [acc("money", 5)], max: 100 },
    { id: "steel_parts", kind: "trade", trade: "trade", label: "Steel parts", give: [item("work_stone", 3), item("scr_steel", 2), acc("money", 150)], get: [item("steel_parts")], max: 10, left: 7, stock: 214, reset: tomorrow, period: "daily" },
  ],
};
corner.have.work_stone = 14;
corner.have.scr_steel = 5;
corner.labels.work_stone = "Stone";
corner.labels.scr_steel = "Scrap steel";
corner.labels.steel_parts = "Steel parts";
corner.labels.gold = "Gold bar";

const harbor = {
  shop: { id: "harbor_missions", label: "Harbor Contracts", description: "Daily deliveries, new contracts every morning", icon: "mission", rotates: tomorrow },
  now,
  have: { work_fish_1: 26, work_fish_3: 4, work_tree: 5, bread: 1, work_salmon: 0 },
  labels: { work_fish_1: "Mackerel", work_fish_3: "Tuna", work_tree: "Timber", bread: "Bread", work_salmon: "Salmon" },
  accounts: { money: 900 },
  offers: [
    { id: "deliver_fish", kind: "mission", trade: "trade", label: "Fresh catch", give: [item("work_fish_1", 20), item("work_fish_3", 10)], get: [acc("money", 9000), item("bread", 5)], max: 1, left: 1, reset: tomorrow, period: "daily" },
    { id: "deliver_timber", kind: "mission", trade: "sell", label: "Timber run", give: [item("work_tree", 5)], get: [acc("money", 17500)], max: 1, left: 1, reset: tomorrow, period: "daily" },
    { id: "deliver_vip", kind: "mission", trade: "sell", label: "Premium contract", description: "VIP only", give: [item("work_salmon", 10)], get: [acc("money", 12000)], max: 1, left: 1, reset: tomorrow, period: "daily", locked: "You need a higher rank" },
  ],
};

const fence = {
  shop: { id: "fence", label: "Fence", description: "No questions asked", icon: "dirty" },
  now,
  have: { phone: 3, steel_parts: 2 },
  labels: { phone: "Phone", steel_parts: "Steel parts" },
  accounts: { black_money: 1520 },
  offers: [
    { id: "fence_phone", kind: "sell", trade: "sell", label: "Phone", give: [item("phone")], get: [acc("black_money", 400)], max: 100, stock: 0, reset: nextWeek, period: "weekly" },
    { id: "fence_steel", kind: "sell", trade: "sell", label: "Steel parts", give: [item("steel_parts")], get: [acc("black_money", 900)], max: 20, left: 20, reset: tomorrow, period: "daily" },
  ],
};

// ?gang=none, member (without the right) or long (a long name and many tickets)
const as = new URLSearchParams(globalThis.location?.search).get("gang");
const whyNot = { none: "You are not in a gang", member: "Your rank cannot earn tickets" }[as];
const tickets = (count) => ({ t: "tickets", name: "tickets", count });
const yard = {
  shop: { id: "yard", label: "Scrapyard", description: "Metal for cash, or for your gang", icon: "swap", tickets: true },
  now,
  gang: as === "none" ? undefined : as === "long" ? { name: "The Old Town Harbour Brotherhood", tickets: 998750 } : { name: "Harbour Hawks", tickets: 120 },
  have: { scrap: 340, copper: 12, battery: 9, steel_parts: 1 },
  labels: { scrap: "Scrap metal", copper: "Copper wire", battery: "Car battery", steel_parts: "Steel parts" },
  accounts: { money: 12500 },
  offers: [
    { id: "scrap_tickets", kind: "trade", trade: "trade", label: "Scrap metal", give: [item("scrap", 50)], get: [tickets(3)], max: 20, left: 20, reset: tomorrow, period: "daily", locked: whyNot },
    { id: "copper_tickets", kind: "trade", trade: "trade", label: "Copper wire", give: [item("copper", 25)], get: [tickets(5)], max: 100, locked: whyNot },
    { id: "battery_tickets", kind: "trade", trade: "trade", label: "Batteries and wire", give: [item("battery", 4), item("copper", 5), acc("money", 200)], get: [acc("money", 1500), tickets(12), item("steel_parts")], max: 100, locked: whyNot },
    sell("scrap", 8, { label: "Scrap metal" }),
    sell("battery", 60, { label: "Car battery" }),
  ],
};
// ?more has enough offers to scroll and search, and one that takes five things
if (new URLSearchParams(globalThis.location?.search).has("more")) {
  yard.offers.push(
    { id: "full_load", kind: "trade", trade: "trade", label: "Full load", description: "One of everything the yard takes", give: [item("scrap", 20), item("copper", 2), item("battery"), item("steel_parts"), acc("money", 2500)], get: [tickets(40)], max: 5, left: 5, stock: 214, reset: tomorrow, period: "daily", locked: whyNot },
    { id: "buy_steel", kind: "buy", trade: "buy", label: "Steel parts", give: [acc("money", 450)], get: [item("steel_parts")], max: 10 },
    { id: "buy_copper", kind: "buy", trade: "buy", label: "Copper wire", give: [acc("money", 90)], get: [item("copper", 5)], max: 10, stock: 0 },
    sell("copper", 12, { label: "Copper wire" })
  );
}

export const mockViews = { seafood, corner, harbor, fence, yard };

export const mockGuide = {
  shops: [
    { id: "economy", label: "ECONOMY", description: "Seafood buyer. Bring a full set of all five for the set price", icon: "fish", coords: { x: -3022.29, y: 82.58 }, exchanges: 1, offers: seafood.offers.slice(0, 5).map((o) => ({ id: o.id, trade: "sell", item: o.give[0].name, label: o.label, count: 1, account: "money", price: 25 })) },
    {
      id: "economy_fish",
      label: "ECONOMY | 2",
      description: "Fish and timber buyer",
      icon: "fish",
      coords: { x: -1544.92, y: 1385.47 },
      exchanges: 0,
      offers: [
        { id: "a", trade: "sell", item: "work_fish_1", label: "Mackerel", count: 1, account: "money", price: 200 },
        { id: "b", trade: "sell", item: "work_fish_2", label: "Sardine", count: 1, account: "money", price: 50 },
        { id: "c", trade: "sell", item: "work_fish_3", label: "Tuna", count: 1, account: "money", price: 240 },
        { id: "d", trade: "sell", item: "work_tree", label: "Timber", count: 1, account: "money", price: 3000 },
      ],
    },
    { id: "corner_store", label: "Corner Store", description: "Food, drinks and basics", icon: "cart", coords: { x: 25.74, y: -1347.3 }, exchanges: 1, offers: corner.offers.slice(0, 4).map((o) => ({ id: o.id, trade: o.trade, item: (o.trade === "sell" ? o.give : o.get)[0].name, label: o.label, count: (o.trade === "sell" ? o.give : o.get)[0].count, account: "money", price: (o.trade === "sell" ? o.get : o.give)[0].count })) },
  ],
  sources: { work_shellfish: { x: 1424.69, y: 1499.65 }, work_shrimp: { x: 339.79, y: 2465.01 }, work_crab: { x: -1385.59, y: 2389.24 } },
};

export function mockTrade(view, offerId, times) {
  const next = JSON.parse(JSON.stringify(view));
  const offer = next.offers.find((o) => o.id === offerId);
  if (!offer) return { ok: false, message: "The trade did not go through" };
  for (const e of offer.give) {
    const pool = e.t === "item" ? next.have : next.accounts;
    if ((pool[e.name] ?? 0) < e.count * times) return { ok: false, message: "You do not have enough", view };
  }
  if (offer.left != null && times > offer.left) return { ok: false, message: "That is more than you have left", view };
  if (offer.stock != null && times > offer.stock) return { ok: false, message: "Not that much left in stock", view };
  for (const e of offer.give) {
    const pool = e.t === "item" ? next.have : next.accounts;
    pool[e.name] -= e.count * times;
  }
  for (const e of offer.get) {
    if (e.t === "tickets") {
      next.gang.tickets += e.count * times;
      continue;
    }
    const pool = e.t === "item" ? next.have : next.accounts;
    pool[e.name] = (pool[e.name] ?? 0) + e.count * times;
  }
  if (offer.left != null) offer.left -= times;
  if (offer.stock != null) offer.stock -= times;
  return { ok: true, view: next };
}
