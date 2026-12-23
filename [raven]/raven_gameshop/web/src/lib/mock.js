let serial = 0;

const make = (kind) => (name, label, more = {}) => ({ id: ++serial, kind, name, label, count: 1, rarity: 1, chance: 1, ...more });
const item = make("item");
const cash = (count, more = {}) => make("account")("money", "Cash", { count, ...more });
const weapon = make("weapon");
const vehicle = make("vehicle");
const nothing = (label = "Nothing", more = {}) => make("nothing")("nothing", label, more);
const price = (count) => [{ id: "account:money", kind: "account", name: "money", label: "Cash", count }];
const ticket = (name, label) => [{ id: `item:${name}`, kind: "item", name, label, count: 1 }];

const points = (count) => [{ id: "custom:points", kind: "custom", name: "points", label: "Points", count }];
const donate = (count) => [{ id: "custom:donate", kind: "custom", name: "donate", label: "Donate", count }];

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
      name: "gacha_crown", label: "Crown series", style: "capsule", icon: "coin", ways: [price(5000), donate(25), points(60)],
      prizes: [item("bandage", "Bandage", { count: 3, chance: 60 }), item("fixkit", "Repair kit", { count: 2, rarity: 2, chance: 35 }), cash(25000, { rarity: 3, chance: 4.9 }), vehicle("adder", "Adder", { rarity: 5, chance: 0.1, stock: 1 })],
    },
    held: { "account:money": 18450, "custom:donate": 120, "custom:points": 45 },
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
  everything: {
    title: "Newcomer set",
    set: {
      name: "newcomer_set", label: "Newcomer set", description: "Everything for the first days in the city", kind: "all", style: "panel", icon: "gift", most: 5, cost: ticket("newcomer_set", "Newcomer set"),
      prizes: [
        item("bread", "Bread", { count: 5, chance: 100, description: "Fills you up" }), item("water", "Water", { count: 5, chance: 100, description: "Against thirst" }), cash(2500, { chance: 100 }),
        item("bandage", "Bandage", { count: 3, chance: 100, description: "Stops a wound from bleeding" }), item("medikit", "First aid kit", { rarity: 3, chance: 100 }), vehicle("bmx", "BMX", { rarity: 2, chance: 100 }),
      ],
    },
    held: { "item:newcomer_set": 2 },
  },
  one: {
    title: "Tool choice",
    set: {
      name: "tool_choice", label: "Tool choice", description: "Take the one you need", kind: "pick", pick: 1, style: "panel", icon: "wrench", cost: ticket("tool_choice", "Tool choice"),
      prizes: [
        item("fixkit", "Repair kit", { count: 2, most: 4, rarity: 2, description: "Gets a car going again" }), item("medikit", "First aid kit", { count: 1, most: 3, rarity: 3, description: "Heals you completely" }),
        item("bandage", "Bandage", { count: 10, description: "Stops a wound from bleeding" }), weapon("WEAPON_BAT", "Baseball Bat", { rarity: 2, chance: 0, owned: true }),
      ],
    },
    held: { "item:tool_choice": 3 },
  },
  surprise: {
    title: "Surprise bag",
    set: {
      name: "surprise_bag", label: "Surprise bag", kind: "random", style: "panel", icon: "question", ways: [price(1000), donate(5)],
      prizes: [
        item("bread", "Bread", { count: 3, chance: 34 }), item("water", "Water", { count: 3, chance: 30 }), item("bandage", "Bandage", { count: 2, chance: 16 }), item("fixkit", "Repair kit", { rarity: 2, chance: 10 }),
        cash(3000, { rarity: 2, chance: 5 }), item("medikit", "First aid kit", { rarity: 3, chance: 3 }), weapon("WEAPON_PISTOL", "Pistol", { rarity: 4, chance: 1.5 }), vehicle("sultan", "Sultan", { rarity: 4, chance: 0.5 }),
      ],
    },
    held: { "account:money": 18450, "custom:donate": 12 },
  },
  shop: {
    title: "Point exchange",
    set: {
      name: "point_shop", label: "Point exchange", description: "Trade the points of what you had already", kind: "pick", pick: 1, style: "shop", icon: "gem", rotate: { every: "week" },
      purse: [...points(1), ...donate(1)],
      prizes: [
        item("bandage", "Bandage", { count: 3, fixed: true, ways: [points(20)] }), item("fixkit", "Repair kit", { rarity: 2, fixed: true, ways: [points(40)] }),
        item("water", "Water", { count: 10, fixed: true, ways: [points(15)] }),
        item("medikit", "First aid kit", { count: 2, rarity: 2, ways: [points(60), donate(15)], description: "Heals you completely" }), cash(10000, { rarity: 3, uses: 2, ways: [points(100)] }),
        vehicle("sanchez", "Sanchez", { rarity: 4, once: true, chance: 0, owned: true, ways: [points(900)] }),
        item("medikit", "Holiday kit", { count: 10, rarity: 5, timed: true, ends: 190000, uses: 1, ways: [points(120)], description: "Ten kits, one time only" }),
      ],
    },
    state: { over: 284000 }, held: { "custom:points": 320, "custom:donate": 120 },
  },
  market: {
    title: "Black market",
    set: {
      name: "black_market", label: "Black market", description: "Six offers only you can see", kind: "pick", pick: 1, style: "market", icon: "question", rotate: { every: "week", personal: true }, purse: donate(1),
      prizes: [
        item("medikit", "First aid kit", { count: 5, rarity: 2, off: 25, uses: 1, ways: [donate(140)] }), weapon("WEAPON_KNIFE", "Knife", { rarity: 3, off: 42, uses: 1, ways: [donate(220)] }),
        cash(25000, { rarity: 3, off: 15, uses: 0, chance: 0, ways: [donate(260)] }), weapon("WEAPON_PISTOL", "Pistol", { rarity: 4, off: 33, uses: 1, ways: [donate(800)] }),
        item("fixkit", "Repair kit", { count: 5, rarity: 2, off: 50, uses: 1, ways: [donate(180)] }), vehicle("adder", "Adder", { rarity: 5, off: 18, uses: 1, ways: [donate(9000)] }),
      ],
    },
    state: { over: 97000, term: 1 }, held: { "custom:donate": 640 },
  },
  again: {
    title: "Supply box", like: "lootbox", dup: true, state: { points: 12, again: [] },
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
  set.ways ??= [set.cost];
  if (mock.targets) set.guarantee = { after: mock.after, choose: mock.choose, targets: mock.targets.map((i) => set.prizes[i].id) };
  return JSON.parse(JSON.stringify({
    action: "open", set, title: mock.title, tabs: mock.tabs ?? [], tab: mock.tab ?? 1, held: mock.held ?? {},
    state: {
      left: set.prizes.filter((p) => p.stock).map((p) => [p.id, p.left ?? p.stock]),
      chances: set.prizes.filter((p) => p.chance > 0).map((p) => [p.id, p.chance]),
      owned: set.prizes.filter((p) => p.owned).map((p) => p.id), limits: [], closed: [],
      uses: set.prizes.filter((p) => p.uses != null).map((p) => [p.id, p.uses]), off: set.prizes.filter((p) => p.off).map((p) => [p.id, p.off]), ends: set.prizes.filter((p) => p.ends).map((p) => [p.id, p.ends]), ...mock.state,
    }, dup: mock.dup,
    options: { speed: 1, each: false, showOnly: false }, rarities, big: "legendary", images: "", vehicles: "", icons: { money: "cash", bank: "bank", black_money: "dirty" }, customs: { points: { icon: "gem" }, donate: { icon: "star" } },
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
  return { action: "drawn", results: drawn.map((prize, i) => ({ top: prize.id, prize, count: msg.dup && i % 2 ? 40 : prize.count, points: msg.dup && i % 2 ? "Points" : undefined })), state: next };
}

export const mockLocale = {
  close: "Close",
  go: { box: "Open", reel: "Open", choose: "Take it", panel: "Open", shop: "Exchange", market: "Buy", cards: "Deal the cards", scratch: "Get a card", slot: "Spin", capsule: "Insert and turn", wheel: "Spin the wheel", sticks: "Shake", board: "Draw a ticket", lootbox: "Open", gate: "Open the gate", coin: "Toss" },
  credit: "Credit", bet: "Bet", win: "Win", heads: "Heads", tails: "Tails", call: "Your call",
  again: "Again", skip: "Skip", done: "Done", choose: "Choose %s", chosen: "%s of %s chosen", always: "Always",
  once: "One per player", again_worth: "You have this, again it is %s %s", again_got: "You had it already", pay: "Pay with",
  kinds: { all: "You get everything", pick: "Choose %s", random: "One of these", randoms: "%s of these" }, off: "%s%% off",
  shelf: { hour: "This hour", day: "Today", week: "This week", month: "This month", now: "Right now", timed: "For a short time", fixed: "Always here" },
  ends: "%s left", changes: "New in %s", bought: "Bought", buys: "%s more", market_hint: "Turn a card over to see your offer",
  price: "Price", free: "Free", have: "You have %s", missing: "%s missing", amount: "Amount", max: "Max", guarantee: "Guaranteed in %s", guarantee_next: "The next one is guaranteed", guarantee_of: "%s of %s",
  lock_pick: "Choose the prize you want from the guarantee", locked: "Your guaranteed prize", lock: "Lock this one", only_one: "The only one on the server", left: "%s left", gone: "Gone",
  left_total: "%s of %s left", last: "Last one", last_prize: "The last ticket also gets", guaranteed: "Guaranteed", limit_left: "%s of %s left", limit_again: "Again in %s", limit_over: "Used up",
  owned: "You have this", unknown: "Unknown", nothing: "Nothing", nothing_title: "Not this time", you_got: "You got", waiting: "%s things wait for you", waiting_hint: "Make room, then take them", take_waiting: "Take them",
  flip_one: "Choose a card", flip_rest: "Turn over all of them", scratch_hint: "Scratch here", ticket_hint: "Choose a ticket", sold_out: "Nothing left", rounds: "Ammo %s",
  idle_soon: "Closes in %s seconds", d: "d", h: "h", m: "m", s: "s",
  shop: {
    front: "Home", topup: "Top up", history: "History", all: "Show all", packages: "Packages", look: "Have a look",
    closed: "Closed right now", opens: "Opens in %s", owned: "You have %s", empty: "Nothing is sold here right now", bonus: "bonus",
    left: "%s left", again: "Again in %s", bought: "Bought",
    own: "Your own amount", own_range: "%s to %s", get: "You get", with_bonus: "%s of it is a bonus", choose_first: "Choose a package or type an amount.",
    way: "Pay with", way_amount: "This way to pay does not take that amount", no_way: "There is no way to pay right now.", pay: "Pay %s", pay_none: "Pay",
    to_web: "Open the web shop", link_open: "The page opens outside of the game",
    brings: "Brings %s points", copy: "Copy", copied: "Copied",
    step_scan: "Scan the code with the app of your bank and send the exact amount.", step_send: "Send the exact amount to this account.", step_slip: "Hand in the slip here.",
    gift_1: "Make a gift link over %s for one person in the wallet app.", gift_2: "Hand in the link here.",
    drop: "Choose the picture of the slip", drop_hint: "Or paste it with Ctrl+V. Only its QR code is read, the picture stays with you.",
    reading: "Reading the picture", checking: "Checking", no_code: "There is no QR code of a slip in this picture. Try the whole picture from the app of your bank.",
    slip_field: "Or a link to the picture", gift_field: "The gift link", hand_in: "Hand in",
    time: "%s to pay", time_over: "Time is over. Do not send money any more, a slip from before still counts.", cancel: "Cancel the order",
    paid: "Paid", paid_hint: "Thank you. Everything is yours now.", back: "Back to the shop",
    tops: "Top ups", opens_tab: "Boxes", loading: "One moment", no_tops: "You did not top up yet.", no_opens: "You did not open anything yet.",
    status: [ "Not paid yet", "Being checked", "Paid", "The staff looks at it", "Refused", "Cancelled" ],
  },
};

const boxOf = (index, name, more = {}) => {
  const mock = sets[name];
  const set = { ...base, ...mock.set };
  const best = [...set.prizes].filter((p) => p.kind !== "nothing").sort((a, b) => b.rarity - a.rarity).slice(0, 4);
  return { index, name: set.name, label: set.label, description: set.description, kind: set.kind, style: name, icon: set.icon, ways: set.ways ?? [set.cost], rotate: set.rotate?.every, best, ...more };
};

export function mockStore(order) {
  const pack = (index, label, price, more = {}) => ({ index, name: label, label, price: price * 100, points: price, gives: [], ...more });
  return JSON.parse(JSON.stringify({
    action: "store", locale: mockLocale, rarities, big: "legendary", images: "", vehicles: "", icons: { money: "cash", bank: "bank", black_money: "dirty" }, held: {},
    customs: { points: { icon: "gem", label: "Points" }, donate: { icon: "star", label: "Donate" }, box_surprise_box: { icon: "gift", label: "Surprise box" } },
    store: {
      label: "Game shop", purse: ["donate", "points"], featured: [1, 5],
      sections: [
        { name: "boxes", label: "Boxes", icon: "gift", sets: [1, 2, 3, 4] }, { name: "luck", label: "Luck", icon: "dice", sets: [7, 8, 9] }, { name: "market", label: "Market", icon: "tag", sets: [5, 6] },
      ],
      sets: [
        boxOf(1, "lootbox", { label: "Surprise box", description: "Kept in the shop, not in your bag", token: "box_surprise_box", ways: [donate(30), points(80)] }), boxOf(2, "crown", { ways: [donate(10)] }),
        boxOf(3, "capsule", { ways: [price(500)] }), boxOf(4, "gate", { ways: [donate(45)] }), boxOf(5, "market", { best: [] }), boxOf(6, "shop"), boxOf(7, "coin"), boxOf(8, "wheel"), boxOf(9, "scratch"),
      ],
      promotions: [
        { index: 1, name: "holidays", label: "Holiday bonus", description: "20 percent more points on every top up", color: "#ffb340", go: "topup", bonus: 20 },
        { index: 2, name: "night", label: "Black market", description: "New offers every week, turn a card to see yours", go: "black_market" },
      ],
      topup: { custom: "donate", symbol: "\u0e3f", rate: 1, own: { least: 2000, most: 500000, quick: [5000, 10000, 30000, 50000, 100000] }, minutes: 30 },
      packages: [
        pack(1, "Handful of points", 100), pack(2, "Bag of points", 300, { points: 330 }), pack(3, "Case of points", 500, { points: 575, tag: "Popular" }), pack(4, "Vault of points", 1000, { points: 1200, tag: "Best value" }),
        pack(5, "Starter pack", 59, { points: 50, description: "Once for every player", gives: [make("custom")("box_surprise_box", "Surprise box", { count: 3 }), cash(10000)] }),
        pack(6, "Holiday pack", 199, { points: 220, color: "#ffb340", description: "Only during the holidays", gives: [make("custom")("box_surprise_box", "Surprise box", { count: 10 })] }),
      ],
      channels: [
        { index: 1, name: "promptpay", kind: "promptpay", label: "PromptPay QR", icon: "qr", account: "0800000000", holder: "Your Name", slip: true },
        { index: 2, name: "bank", kind: "bank", label: "Bank transfer", icon: "bank", bank: "Your bank", account: "000-0-00000-0", holder: "Your Name", slip: true },
        { index: 3, name: "wallet", kind: "wallet", label: "TrueMoney Wallet", icon: "wallet", account: "0800000000", holder: "Your Name", slip: true },
        { index: 4, name: "voucher", kind: "voucher", label: "TrueMoney gift link", icon: "gift" }, { index: 5, name: "web", kind: "link", label: "Web shop", icon: "globe", url: "https://example.tebex.io" },
      ],
    },
    numbers: {
      customs: { donate: 640, points: 320, box_surprise_box: 3 }, promos: [1, 1036800, 2, 0], sets: [3, 5400], channels: [1, 2, 3, 4, 5], bonus: 20,
      packages: [1, 10000, 100, 120, -1, 0, 2, 30000, 330, 66, -1, 0, 3, 50000, 575, 115, -1, 0, 4, 100000, 1200, 240, -1, 0, 5, 5900, 50, 10, 1, 0, 6, 19900, 220, 44, 2, 1036800],
    },
    order: order ? { id: 12, package: order === 1 ? 6 : 0, channel: order, amount: 19900, points: 264, status: 1, seconds: 1694, code: order === 1 ? "00020101021229370016A000000677010111011300668000000005802TH53037645406199.006304A1F6" : undefined } : null,
  }));
}

export function mockHistory(kind) {
  const at = Math.floor(Date.now() / 1000);
  const rows = kind === 1
    ? [["Holiday pack", "PromptPay QR", 19900, 264, 4, 900], ["Case of points", "PromptPay QR", 50000, 690, 3, 86400], [undefined, "TrueMoney gift link", 5000, 60, 3, 190000], ["Bag of points", "Bank transfer", 30000, 396, 6, 400000], ["Handful of points", "Bank transfer", 10000, 200, 5, 700000]]
      .map(([label, channel, amount, got, status, ago], i) => ({ id: 31 - i, label, channel, amount, points: got, status, at: at - ago }))
    : [
      { label: "Surprise box", count: 1, paid: [make("custom")("box_surprise_box", "Surprise box")], got: [item("bandage", "Bandage", { count: 4 }), item("fixkit", "Repair kit"), cash(3000), item("medikit", "First aid kit", { count: 2 })], at: at - 300 },
      { label: "Lucky slots", count: 5, paid: [cash(5000)], got: [cash(2500)], at: at - 9000 }, { label: "Black market", count: 1, paid: donate(800), got: [weapon("WEAPON_PISTOL", "Pistol")], at: at - 90000 },
    ];
  return { action: "history", kind, rows };
}
