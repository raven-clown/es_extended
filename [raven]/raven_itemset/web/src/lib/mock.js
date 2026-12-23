let serial = 0;

const make = (kind) => (name, label, more = {}) => ({ id: ++serial, kind, name, label, count: 1, rarity: 1, chance: 1, ...more });
const item = make("item");
const cash = (count, more = {}) => make("account")("money", "Cash", { count, ...more });
const weapon = make("weapon");
const vehicle = make("vehicle");
const nothing = (label = "Nothing", more = {}) => make("nothing")("nothing", label, more);
const price = (count) => [{ id: "account:money", kind: "account", name: "money", label: "Cash", count }];
const ticket = (name, label) => [{ id: `item:${name}`, kind: "item", name, label, count: 1 }];

const base = { kind: "random", most: 10, skip: true, always: [], limits: [], cost: [] };

const sets = {
  reel: {
    title: "Street case",
    set: {
      name: "street_case", label: "Street case", description: "A legendary prize after 40 at the latest", style: "reel", icon: "box", cost: ticket("street_case", "Street case"),
      prizes: [
        item("bread", "Bread", { count: 3, chance: 40 }), item("bandage", "Bandage", { count: 2, chance: 30 }), item("fixkit", "Repair kit", { rarity: 2, chance: 18 }),
        cash(3000, { most: 8000, rarity: 3, chance: 9 }), weapon("WEAPON_PISTOL", "Pistol", { ammo: 50, rarity: 4, chance: 2 }), vehicle("sultan", "Sultan", { rarity: 4, chance: 1 }),
      ],
    },
    state: { points: 27 }, held: { "item:street_case": 14 }, targets: [4, 5], after: 40,
  },
  slot: {
    title: "Lucky slots",
    set: {
      name: "lucky_slots", label: "Lucky slots", style: "slot", icon: "game", slot: { reels: 3, rows: 3 }, cost: price(500),
      prizes: [nothing("Nothing", { chance: 70 }), cash(1000, { chance: 20 }), cash(2500, { rarity: 2, chance: 7 }), cash(10000, { rarity: 3, chance: 2.5 }), cash(100000, { rarity: 5, chance: 0.5 })],
    },
    held: { "account:money": 18450 },
  },
  capsule: {
    title: "Gachapon",
    tabs: [{ index: 1, label: "Street series" }, { index: 2, label: "Crown series" }],
    set: {
      name: "gacha_street", label: "Street series", style: "capsule", icon: "coin", cost: price(1000),
      prizes: [
        item("bread", "Bread", { count: 2, chance: 35 }), item("water", "Water", { count: 2, chance: 35 }), item("bandage", "Bandage", { rarity: 2, chance: 20 }),
        item("medikit", "First aid kit", { rarity: 3, chance: 8 }), vehicle("bmx", "BMX", { rarity: 4, chance: 1 }), vehicle("sanchez", "Sanchez", { rarity: 4, chance: 1 }),
      ],
    },
    state: { points: 41 }, held: { "account:money": 18450 }, targets: [4, 5], after: 60, choose: true,
  },
  crown: {
    title: "Gachapon",
    tabs: [{ index: 1, label: "Street series" }, { index: 2, label: "Crown series" }],
    tab: 2,
    set: {
      name: "gacha_crown", label: "Crown series", style: "capsule", icon: "coin", cost: price(5000),
      prizes: [item("bandage", "Bandage", { count: 3, chance: 60 }), item("fixkit", "Repair kit", { count: 2, rarity: 2, chance: 35 }), cash(25000, { rarity: 3, chance: 4.9 }), vehicle("adder", "Adder", { rarity: 5, chance: 0.1, stock: 1 })],
    },
    held: { "account:money": 18450 },
  },
  wheel: {
    title: "Wheel of fortune",
    set: {
      name: "fortune_wheel", label: "Wheel of fortune", style: "wheel", icon: "wheel", most: 1, limits: [{ count: 1, per: "player" }],
      prizes: [
        nothing("Not today", { chance: 25 }), cash(500, { chance: 25 }), item("bread", "Bread", { count: 10, chance: 20 }), cash(2000, { rarity: 2, chance: 15 }),
        item("medikit", "First aid kit", { count: 2, rarity: 2, chance: 10 }), cash(20000, { rarity: 3, chance: 4 }), vehicle("sultan", "Sultan", { rarity: 4, chance: 1 }),
      ],
    },
    state: { limits: [{ used: 0, left: 0 }] },
  },
  cards: {
    title: "Tarot deck",
    set: {
      name: "tarot_deck", label: "Tarot deck", description: "Three cards, never the same twice", style: "cards", icon: "cards", rolls: 3, cost: ticket("tarot_deck", "Tarot deck"),
      prizes: [
        item("bread", "Bread", { count: 5, chance: 30 }), item("water", "Water", { count: 5, chance: 30 }), item("bandage", "Bandage", { count: 5, chance: 20 }),
        make("list")("tools", "Tools", { rarity: 2, chance: 14 }), cash(10000, { rarity: 3, chance: 6 }),
      ],
    },
    held: { "item:tarot_deck": 3 },
  },
  scratch: {
    title: "Scratch ticket",
    set: {
      name: "scratch_ticket", label: "Scratch ticket", description: "Scratch the silver off", style: "scratch", icon: "ticket", cost: ticket("scratch_ticket", "Scratch ticket"),
      prizes: [nothing("No luck", { chance: 60 }), cash(500, { chance: 28 }), cash(2500, { rarity: 2, chance: 10 }), cash(50000, { rarity: 3, chance: 1.9 }), cash(500000, { rarity: 5, chance: 0.1 })],
    },
    held: { "item:scratch_ticket": 5 },
  },
  sticks: {
    title: "Fortune sticks",
    set: {
      name: "fortune_sticks", label: "Fortune sticks", description: "Shake the cup and read what falls out", style: "sticks", icon: "star", cost: price(200),
      prizes: [
        nothing("Wait for a better day", { chance: 40 }), item("water", "A calm day", { count: 3, chance: 30 }), cash(800, { label: "Money finds you", rarity: 2, chance: 25 }), cash(7777, { label: "Great fortune", rarity: 3, chance: 5 }),
      ],
    },
    held: { "account:money": 18450 },
  },
  board: {
    title: "Ticket board",
    set: {
      name: "ticket_board", label: "Ticket board", description: "Every ticket is there only once", style: "board", icon: "ticket", pool: true, cost: price(1500), last: cash(25000, { rarity: 4 }),
      prizes: [
        item("bread", "Bread", { count: 5, chance: 58, stock: 60, left: 39 }), item("bandage", "Bandage", { count: 5, rarity: 2, chance: 27, stock: 25, left: 18 }),
        cash(10000, { rarity: 3, chance: 12, stock: 12, left: 8 }), vehicle("sultan", "Sultan", { rarity: 4, chance: 3, stock: 3, left: 2 }),
      ],
    },
    held: { "account:money": 18450 },
  },
  box: {
    title: "Starter box",
    set: {
      name: "starter_box", label: "Starter box", description: "Everything a new citizen needs", kind: "all", style: "box", icon: "gift", most: 5, cost: ticket("starter_box", "Starter box"),
      prizes: [
        item("bread", "Bread", { count: 5, chance: 100 }), item("water", "Water", { count: 5, chance: 100 }), cash(2500, { chance: 100 }),
        item("bandage", "Bandage", { count: 3, rarity: 2, chance: 100 }), item("medikit", "First aid kit", { rarity: 3, chance: 25 }),
      ],
    },
    held: { "item:starter_box": 2 },
  },
  choose: {
    title: "Weapon crate",
    set: {
      name: "weapon_crate", label: "Weapon crate", description: "Take one of these", kind: "pick", pick: 1, style: "choose", icon: "shield", most: 1, cost: ticket("weapon_crate", "Weapon crate"),
      prizes: [weapon("WEAPON_BAT", "Baseball Bat"), weapon("WEAPON_KNIFE", "Knife", { rarity: 2, chance: 0, owned: true }), weapon("WEAPON_PISTOL", "Pistol", { ammo: 24, rarity: 4 })],
    },
    held: { "item:weapon_crate": 1 },
  },
  lootbox: {
    title: "Supply box",
    set: {
      name: "supply_box", label: "Supply box", description: "Four things in every box", style: "lootbox", icon: "box", rolls: 4, cost: ticket("supply_box", "Supply box"),
      prizes: [
        item("bread", "Bread", { count: 5, chance: 38 }), item("water", "Water", { count: 5, chance: 30 }), cash(5000, { rarity: 2, chance: 18 }),
        item("medikit", "First aid kit", { rarity: 3, chance: 11 }), weapon("WEAPON_PISTOL", "Pistol", { ammo: 50, rarity: 4, chance: 3 }),
      ],
    },
    state: { points: 12 }, held: { "item:supply_box": 6 }, targets: [4], after: 30,
  },
  gate: {
    title: "The old gate",
    set: {
      name: "old_gate", label: "The old gate", description: "Whatever is behind it is yours", style: "gate", icon: "key", cost: ticket("gate_key", "Gate key"),
      prizes: [
        item("bandage", "Bandage", { count: 5, chance: 40 }), item("fixkit", "Repair kit", { count: 2, chance: 26 }), cash(10000, { rarity: 2, chance: 20 }),
        item("medikit", "First aid kit", { count: 3, rarity: 3, chance: 9 }), vehicle("sanchez", "Sanchez", { rarity: 4, chance: 4 }), vehicle("adder", "Adder", { rarity: 5, chance: 1, stock: 1 }),
      ],
    },
    state: { points: 33 }, held: { "item:gate_key": 3 }, targets: [4, 5], after: 50,
  },
  coin: {
    title: "Heads or tails",
    set: {
      name: "coin_toss", label: "Heads or tails", description: "Call the side before it lands", style: "coin", icon: "coin", most: 5, cost: price(1000),
      prizes: [nothing("The other side", { chance: 55 }), cash(2000, { chance: 40 }), cash(10000, { rarity: 3, chance: 5 })],
    },
    held: { "account:money": 18450 },
  },
  waiting: {
    title: "Street case", like: "reel", state: { waiting: 3, points: 27 },
  },
};

const rarities = [
  { name: "common", label: "Common", color: "#8b93a7" }, { name: "rare", label: "Rare", color: "#3d9bff" }, { name: "epic", label: "Epic", color: "#a76bff" },
  { name: "legendary", label: "Legendary", color: "#ffb340" }, { name: "mythic", label: "Mythic", color: "#3fe0c5" },
];

export const mockNames = Object.keys(sets);

export function mockOpen(name, many = 0) {
  const mock = { ...(sets[name].like ? sets[sets[name].like] : {}), ...sets[name] };
  const set = { ...base, ...mock.set };
  const extra = Array.from({ length: many }, (_, i) => item(`thing_${i}`, `Thing ${i + 1}`, { count: i + 1, rarity: 1 + (i % 4), chance: 4 }));
  if (set.kind === "pick") set.always = [...set.always, ...extra];
  else set.prizes = [...set.prizes, ...extra];
  if (many) set.many = true;
  if (mock.targets) set.guarantee = { after: mock.after, choose: mock.choose, targets: mock.targets.map((i) => set.prizes[i].id) };
  return JSON.parse(JSON.stringify({
    action: "open", set, title: mock.title, tabs: mock.tabs ?? [], tab: mock.tab ?? 1, held: mock.held ?? {},
    state: {
      left: set.prizes.filter((p) => p.stock).map((p) => [p.id, p.left ?? p.stock]),
      chances: set.prizes.filter((p) => p.chance > 0).map((p) => [p.id, p.chance]),
      owned: set.prizes.filter((p) => p.owned).map((p) => p.id), limits: [], ...mock.state,
    },
    options: { speed: 1, each: false, showOnly: false }, rarities, big: "legendary", images: "", vehicles: "", icons: { money: "cash", bank: "bank", black_money: "dirty" }, customs: {},
  }));
}

export function mockDraw(msg, count, picks, rank) {
  const { set, state } = msg;
  const chances = new Map(state.chances);
  const one = () => {
    if (rank) return set.prizes.find((p) => p.rarity >= rank) ?? set.prizes[0];
    let at = Math.random() * [...chances.values()].reduce((sum, n) => sum + n, 0);
    return set.prizes.find((p) => (at -= chances.get(p.id) ?? 0) < 0) ?? set.prizes[0];
  };
  const drawn = [];
  for (let i = 0; i < count; i++) {
    if (set.kind === "all") drawn.push(...set.prizes.filter((p) => Math.random() * 100 < p.chance));
    else if (set.kind === "pick") drawn.push(...picks.map((place) => set.prizes[place - 1]));
    else if (set.many) drawn.push(...set.prizes);
    else for (let roll = 0; roll < (set.rolls ?? 1); roll++) drawn.push(one());
  }
  drawn.push(...set.always);
  const next = { ...state, points: state.points == null ? undefined : (state.points + count) % set.guarantee.after };
  next.left = state.left.map(([id, left]) => [id, Math.max(0, left - drawn.filter((p) => p.id === id).length)]);
  if (state.limits.length) next.limits = [{ used: 1, left: 36120 }];
  return { action: "drawn", results: drawn.map((prize) => ({ top: prize.id, prize, count: prize.count })), state: next };
}

export const mockLocale = {
  close: "Close",
  go: { box: "Open", reel: "Open", choose: "Take it", cards: "Deal the cards", scratch: "Get a card", slot: "Spin", capsule: "Insert and turn", wheel: "Spin the wheel", sticks: "Shake", board: "Draw a ticket", lootbox: "Open", gate: "Open the gate", coin: "Toss" },
  credit: "Credit", bet: "Bet", win: "Win", heads: "Heads", tails: "Tails", call: "Your call",
  again: "Again", skip: "Skip", done: "Done", choose: "Choose %s", chosen: "%s of %s chosen", always: "Always",
  price: "Price", free: "Free", have: "You have %s", missing: "%s missing", amount: "Amount", max: "Max", guarantee: "Guaranteed in %s", guarantee_next: "The next one is guaranteed", guarantee_of: "%s of %s",
  lock_pick: "Choose the prize you want from the guarantee", locked: "Your guaranteed prize", lock: "Lock this one", only_one: "The only one on the server", left: "%s left", gone: "Gone",
  left_total: "%s of %s left", last: "Last one", last_prize: "The last ticket also gets", guaranteed: "Guaranteed", limit_left: "%s of %s left", limit_again: "Again in %s", limit_over: "Used up",
  owned: "You have this", unknown: "Unknown", nothing: "Nothing", nothing_title: "Not this time", you_got: "You got", waiting: "%s things wait for you", waiting_hint: "Make room, then take them", take_waiting: "Take them",
  flip_one: "Choose a card", flip_rest: "Turn over all of them", scratch_hint: "Scratch here", ticket_hint: "Choose a ticket", sold_out: "Nothing left", rounds: "Ammo %s",
  idle_soon: "Closes in %s seconds", d: "d", h: "h", m: "m", s: "s",
};
