export const ICONS = new Set([
  "grid", "pistol", "briefcase", "skull", "shirt", "key", "keychain", "bag", "user-search", "vault", "badge", "medical",
  "car", "search", "x", "star", "star-fill", "lock", "clock", "trash", "chev-left", "chev-right", "chev-up", "chev-down",
  "plus", "minus", "user", "send", "drop", "use", "box", "cash", "tray", "info", "ammo",
  "users", "chart", "gear", "lift", "list", "columns", "check", "arrow-right", "hammer", "refill", "repair", "upgrade",
]);

const ALIAS = {
  "ion:grid-outline": "grid",
  "mdi:pistol": "pistol",
  "mdi:briefcase-outline": "briefcase",
  "mdi:skull-outline": "skull",
  "mdi:tshirt-crew-outline": "shirt",
  "mdi:car-key": "key",
  "mdi:key-chain-variant": "keychain",
  "material-symbols:personal-bag": "bag",
  "material-symbols:person-search": "user-search",
  "lucide:vault": "vault",
  "mdi:police-badge": "badge",
  "mdi:hospital-box": "medical",
  "mdi:car-back": "car",
  "f7:search": "search",
  "mdi:close": "x",
  "material-symbols:star-rounded": "star-fill",
  "material-symbols:lock-outline": "lock",
  "line-md:trash": "trash",
  "bx:user": "user",
};

const GUESS = [
  [/gun|pistol|rifle|weapon|combat|knife|sword/, "pistol"],
  [/key/, "key"],
  [/car|vehicle|trunk|truck/, "car"],
  [/vault|safe|locker/, "vault"],
  [/search|find/, "user-search"],
  [/user|person|account|people|player/, "user"],
  [/bag|backpack|pocket/, "bag"],
  [/shirt|cloth|fashion|wear/, "shirt"],
  [/skull|illegal|crime|drug/, "skull"],
  [/work|brief|job|tool/, "briefcase"],
  [/grid|all|apps|view/, "grid"],
  [/hospital|medic|med|health|heart/, "medical"],
  [/police|badge|shield|sheriff/, "badge"],
  [/cash|money|bank|wallet|dollar/, "cash"],
  [/star|fav/, "star"],
];

export function iconName(name, fallback = "box") {
  if (!name) return fallback;
  const raw = String(name);
  if (ICONS.has(raw)) return raw;
  if (ALIAS[raw]) return ALIAS[raw];
  const tail = raw.split(":").pop().toLowerCase();
  for (const [re, icon] of GUESS) if (re.test(tail)) return icon;
  return fallback;
}

export function glyphOf(item) {
  if (!item) return null;
  if (item.type === "weapon") return "pistol";
  if (item.type === "accounts") return "cash";
  if (item.type === "key") return "key";
  return null;
}
