const item = (name, count = 1, more = {}) => ({ id: `item:${name}`, kind: "item", name, count, ...more });
const cash = (count, name = "money") => ({ id: `account:${name}`, kind: "account", name, count });
const weapon = (name, more = {}) => ({ id: `weapon:${name}`, kind: "weapon", name, count: 1, ...more });

const method = (more) => ({ name: "1", chance: 100, duration: 3000, most: 10, gives: [], uses: [], needs: [], boost: [], protect: [], onFail: [], limits: [], button: "Craft", vaults: [1, 2, 3, 4], ...more });

const recipe = (index, more, ...methods) => ({
  index,
  ...more,
  name: more.name ?? methods[0].gives[0].name,
  methods: methods.map((m, i) => method({ ...m, index: i + 1 })),
});

const names = {
  "item:bandage": "Bandage", "item:fabric": "Fabric", "item:lockpick": "Lockpick", "item:iron": "Iron", "item:hammer": "Hammer",
  "item:fixkit": "Repair kit", "item:copper": "Copper", "item:blowtorch": "Blowtorch", "item:charm": "Lucky charm", "item:wax": "Forge wax",
  "item:medikit": "First aid kit", "item:alcohol": "Medical alcohol", "item:radio": "Radio", "item:battery": "Battery", "item:wire": "Copper wire",
  "item:steel": "Steel", "item:blueprint": "Axe blueprint", "item:scrap": "Scrap", "item:rope": "Rope", "item:armor": "Body armor",
  "item:gold": "Gold bar", "item:ring": "Gold ring", "item:wood": "Wood", "item:drill": "Drill", "item:toolbox": "Tool box",
  "weapon:WEAPON_BATTLEAXE": "Battle Axe", "weapon:WEAPON_BAT": "Baseball Bat", "account:money": "Cash", "account:bank": "Bank", "account:black_money": "Dirty money", "custom:exp": "Experience", "weapon:WEAPON_STUNGUN": "Taser",
};

const recipes = [
  recipe(1, { description: "Stops the bleeding for a while." }, { gives: [item("bandage", 2)], uses: [item("fabric", 3)], duration: 2500 }),
  recipe(2, {}, { gives: [item("lockpick"), item("iron", 1, { chance: 15 })], uses: [item("iron", 2)], needs: [item("hammer")], chance: 80 }),
  recipe(
    3,
    { description: "Gets an engine running again on the side of the road." },
    {
      label: "From scrap", hint: "Cheap, but not every weld holds.", gives: [item("fixkit"), item("scrap", 2, { chance: 25 })], uses: [item("iron", 5), item("copper", 3), item("wire", 2)],
      needs: [item("hammer"), item("drill", 1, { onFail: [] })], chance: 45, duration: 6000,
      boost: [item("blowtorch", 1, { chance: 20, most: 2 }), item("charm", 1, { chance: 5, most: 5 })],
      protect: [item("wax"), item("toolbox", 1, { savesUses: true })], onFail: [item("scrap", 3)],
      guarantee: { counter: 1, after: 4 }, limits: [{ counter: 2, count: 5, per: "player" }],
    },
    { label: "From new parts", gives: [item("fixkit")], uses: [item("iron", 5), item("copper", 3), cash(750)], duration: 6000 },
    { label: "Workshop", gives: [item("fixkit", 3)], uses: [item("steel", 4), cash(2500, "bank")], duration: 9000 }
  ),
  recipe(4, {}, { gives: [item("medikit")], uses: [item("bandage", 4), item("alcohol", 2)], duration: 4000 }),
  recipe(5, {}, { gives: [item("radio")], uses: [item("battery", 2), item("wire", 6), item("copper", 2)], chance: undefined, duration: 5000 }),
  recipe(6, { label: "Battle Axe" }, {
    gives: [weapon("WEAPON_BATTLEAXE")], uses: [weapon("WEAPON_BAT"), item("steel", 10), cash(2500, "bank")], needs: [item("blueprint", 1, { onSuccess: [] })],
    chance: 70, onFail: [weapon("WEAPON_BAT")], guarantee: { counter: 3, after: 3 }, limits: [{ counter: 4, count: 1, per: "player" }], game: true, duration: 8000, most: 1, vaults: [],
    hint: "The bat comes back when it fails, the steel does not.",
  }),
  recipe(7, {}, { gives: [item("armor")], uses: [item("steel", 6), item("fabric", 10), item("rope", 2)], chance: 90, duration: 7000 }),
  recipe(8, {}, { gives: [item("ring", 2)], uses: [item("gold", 1)], duration: 3500, limits: [{ counter: 5, count: 2, per: "player" }] }),
  recipe(9, {}, { gives: [item("rope", 2)], uses: [item("fabric", 6)], duration: 2000 }),
  recipe(10, {}, { gives: [item("toolbox")], uses: [item("steel", 2), item("wood", 4)], needs: [item("hammer")], duration: 5000 }),
];

const vault = (place, index, label, held, group) => ({ place, index, key: place, label, held, group });

const vaults = [
  vault(1, 1, "Alley house", { "item:copper": 60, "item:iron": 200, "item:alcohol": 9 }, "Personal"),
  vault(2, 1, "Beach flat", { "item:iron": 4 }, "Personal"),
  vault(3, 1, "Garage", {}, "Personal"),
  vault(4, 2, "Kitchen", { "item:copper": 12 }, "Family"),
  vault(5, 2, "Attic", {}, "Family"),
  vault(6, 2, "Cellar", { "item:wire": 80, "item:iron": 300, "item:copper": 40, "item:steel": 60 }, "Family"),
  vault(7, 2, "Guest room", {}, "Family"),
  vault(8, 2, "Shed", { "item:steel": 40 }, "Family"),
  vault(9, 3, "Los Santos crew", { "item:fabric": 900, "account:money": 90000 }, "Gang"),
  vault(10, 4, "Police armory", { "item:steel": 500 }, "Department"),
];

const custom = (name, count, more = {}) => ({ id: `custom:${name}`, kind: "custom", name, count, ...more });

const exchange = [
  recipe(1, {}, { gives: [item("ring")], uses: [custom("exp", 250)], button: "Exchange", vaults: [], duration: 1500, limits: [{ counter: 1, count: 3, per: "player" }] }),
  recipe(2, { label: "Driving lesson", name: "lesson", description: "Hand in your points for a lesson at the school.", image: "medikit.png" }, { gives: [], uses: [custom("exp", 100)], button: "Hand in", vaults: [], duration: 2000, most: 1 }),
  recipe(3, { label: "Clean cash" }, { gives: [cash(700)], uses: [cash(1000, "black_money")], button: "Clean money", vaults: [], duration: 4000, limits: [{ counter: 2, count: 200, per: "server" }] }),
];

const police = [
  recipe(1, { label: "Taser", description: "One for every officer. It goes back when you leave the force." }, { gives: [weapon("WEAPON_STUNGUN")], uses: [], button: "Claim", vaults: [], duration: 1500, most: 1, limits: [{ counter: 1, count: 1, per: "player" }] }),
];

export const mockTables = {
  workbench: {
    table: {
      name: "workbench", label: "Workbench", hide: {}, recipes,
      categories: [
        { name: "tools", label: "Tools", icon: "wrench", recipes: [2, 3, 9, 10] },
        { name: "medical", label: "Medical", icon: "medical", recipes: [1, 4] },
        { name: "gear", label: "Gear", icon: "shield", recipes: [5, 6, 7, 8] },
      ],
    },
    pick: 3,
    held: {
      "item:iron": 23, "item:fabric": 7, "item:hammer": 1, "item:drill": 1, "item:copper": 2, "item:wire": 9, "item:blowtorch": 3, "item:charm": 12,
      "item:wax": 1, "account:money": 18450, "account:bank": 246300, "item:gold": 4, "item:bandage": 4, "weapon:WEAPON_BAT": 1, "item:steel": 12,
    },
    state: {
      counters: [{ counter: 1, points: 3 }, { counter: 2, points: 2 }, { counter: 5, points: 2, left: 4210 }],
      vaults, hours: [],
      denied: [{ recipe: 7, method: 1, why: "no_access" }],
    },
  },
  forge: {
    table: { name: "forge", label: "Forge", hide: {}, categories: [], recipes: [3, 6, 7, 8, 10].map((n, i) => ({ ...recipes[n - 1], index: i + 1 })) },
    held: { "item:iron": 23, "item:hammer": 1, "item:drill": 1, "item:copper": 2, "item:wire": 9, "item:blowtorch": 3, "item:charm": 12, "item:wax": 1, "item:gold": 4, "weapon:WEAPON_BAT": 1, "item:steel": 12, "account:money": 18450, "account:bank": 246300 },
    state: { counters: [{ counter: 1, points: 3 }, { counter: 2, points: 2 }], vaults, denied: [], hours: [{ recipe: 4, method: 1, open: false, left: 5400 }] },
  },
  exchange: {
    table: { name: "exchange", label: "Exchange booth", icon: "repeat", hide: {}, categories: [], recipes: exchange },
    held: { "custom:exp": 640, "account:black_money": 5200 },
    state: { counters: [{ counter: 1, points: 1 }, { counter: 2, points: 162 }], vaults: [], denied: [], hours: [{ recipe: 0, method: 0, open: true, left: 2540 }] },
  },
  police: {
    table: { name: "police", label: "Police lockers", icon: "shield", idle: 45, hide: {}, categories: [], recipes: police },
    held: {},
    state: { counters: [], vaults: [], denied: [], hours: [] },
  },
  corner: {
    table: { name: "corner", label: "Repair corner", hide: {}, position: "bottom-right", categories: [], recipes: [{ ...recipes[2], index: 1 }] },
    held: { "item:iron": 23, "item:hammer": 1, "item:drill": 1, "item:copper": 2, "item:wire": 9, "item:blowtorch": 3, "item:charm": 12, "item:wax": 1, "account:money": 18450 },
    state: { counters: [{ counter: 1, points: 1 }], vaults: vaults.slice(0, 1), denied: [], hours: [] },
  },
  kitchen: {
    table: {
      name: "kitchen", label: "Field kit", hide: { recipes: true }, categories: [],
      recipes: [recipe(1, { description: "Stops the bleeding for a while." }, { gives: [item("bandage", 2)], uses: [item("fabric", 3)], duration: 2500, vaults: [] })],
    },
    held: { "item:fabric": 7 },
    state: { counters: [], vaults: [], denied: [], hours: [] },
  },
};
for (const mock of Object.values(mockTables)) Object.assign(mock, { names, images: "/items", icons: { money: "cash", bank: "bank", black_money: "dirty" }, customs: { exp: { label: "Experience", icon: "star" } }, search: 8 });

export const mockLocale = {
  all: "All", search: "Search", close: "Close", ready_count: "%d of %d ready", only_ready: "Ready only", no_match: "Nothing found",
  no_ready: "You have the ingredients for nothing here yet", ready: "Ready", ready_times: "Ready x%d", missing: "%d missing", locked: "Locked",
  off: "Not available", limited: "Again in %s", carried: "You carry one", method: "Method %d", can_make: "You can make %d now", chance: "Chance", time: "Time", limit: "Left", again: "Again in", closes: "Closes in", opens: "Opens in", closed: "Opens in %s", over: "Used up", shut: "Closed", gone: "Over", idle_soon: "Closes in %d seconds", limit_job: "Left for your job", limit_server: "Left for everyone", starts: "Starts with", takes: "What it takes", gets: "What you get", have: "You have %s", have_vault: "%s with the vault", options: "Optional", unknown: "Unknown", sure: "Guaranteed",
    extras: "Also gives", keeps: "Not used up", breaks: "Breaks when it fails", used_up: "Used up when it works",
  becomes: "Becomes %s", becomes_failed: "Becomes %s when it fails", source: "Take from",
  inventory: "Inventory only", vault_has: "%d of %d", vault_search: "Search vaults", times: "%s x%d", boost_each: "+%s%, %s left", protect_tools: "Saves the tools, %s left",
  protect_all: "Saves everything, %s left", on_fail: "When it fails",
  guarantee_left: "Failures until it is sure: %d", guarantee_now: "The next one works for sure", limit_left: "%d of %d",
  game: "A game", max: "Max", not_ready: "Ingredients missing", waiting: "Starting", working: "Working on it",
  stop: "Stop", round: "%d of %d", success: "Done", guaranteed: "Guaranteed", failed: "Failed", protected: "Failed, protected", done: "Made %d, failed %d",
  no_answer: "Nothing happened, try again",
};

export function mockRun(post, craft, table) {
  let round = 0;
  let made = 0;
  let failed = 0;
  let timer = 0;
  const all = table.recipes;
  const m = all[craft.recipe - 1].methods[craft.method - 1];
  const end = () => post({ action: "ended", made, failed });
  const next = () => {
    round += 1;
    post({ action: "round", round });
    timer = setTimeout(() => {
      const won = Math.random() * 100 < (m.chance ?? 50);
      if (won) made += 1;
      else failed += 1;
      post({ action: "made", outcome: won ? "success" : craft.protect ? "protected" : "failed", points: m.guarantee ? (won ? 3 : 4) : undefined });
      if (round >= craft.count) return end();
      timer = setTimeout(next, 700);
    }, m.duration);
  };
  setTimeout(() => {
    post({ action: "started", craft: { recipe: craft.recipe, method: craft.method, count: craft.count, round: 1, duration: m.duration } });
    next();
  }, 200);
  return () => {
    clearTimeout(timer);
    end();
  };
}
