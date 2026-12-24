// The bank of the phone in the browser
export function bankOf({ thai, empty, push }) {
  const now = Math.floor(Date.now() / 1000);
  const names = thai ? ["เมย์ ศ.", "ธีรภัทร ก.", "กาย ป.", "ณัฐ ว."] : ["May S.", "Theo K.", "Guy P.", "Nat W."];
  const accounts = empty
    ? [["1004827153", false, thai ? "บัญชีหลัก" : "Main account", "#0aaffb", 0]]
    : [["1004827153", false, thai ? "บัญชีหลัก" : "Main account", "#0aaffb", 248350], ["1107730942", thai ? "ดาวน์รถ" : "For the car", thai ? "ออมทรัพย์" : "Savings account", "#e0a53c", 1250000], ["1105518260", thai ? "ค่าบ้าน" : "The house", thai ? "ออมทรัพย์" : "Savings account", "#8a78f0", 86400]];
  const people = { 1001112223: names[0], 1004445556: names[1], 1007778889: names[2], 1002223334: names[3] };
  const phones = { "0812245518": "1001112223", "0867719902": "1004445556", "0844410037": "1007778889", "0890063321": "1002223334" };
  let id = now * 100000;
  const books = {};
  const add = (number, at, kind, amount, more = {}) => {
    const a = accounts.find((v) => v[0] === number);
    (books[number] ||= []).push([(id = Math.max(id + 1, at * 100000)), at, kind, amount, a[4], more.note || false, more.number || false, more.number ? people[more.number] || false : false, more.fee || false, more.place || false]);
  };
  if (!empty) {
    const kinds = [
      ["transfer", -4500, { number: "1007778889", note: thai ? "ค่าซ่อมรถ" : "The repair", place: thai ? "โทรศัพท์" : "Phone" }], ["script", 1200, { note: thai ? "เงินเดือน" : "Salary" }], ["withdraw", -5000, { place: thai ? "ตู้ Legion Square" : "ATM, Legion Square" }], ["transfer", 20000, { number: "1001112223", note: thai ? "หุ้นร้านกาแฟ" : "Share of the coffee shop" }],
      ["script", -850, { note: thai ? "ค่าปรับ" : "Fine" }], ["deposit", 36000, { place: thai ? "สาขา Vinewood" : "Vinewood branch" }], ["transfer", -900, { number: "1002223334", place: thai ? "โทรศัพท์" : "Phone" }],
    ];
    const ats = Array.from({ length: 62 }, (_, i) => now - 1500 - i * 17800 - (i % 3) * 2400).reverse();
    ats.forEach((at, i) => add("1004827153", at, ...kinds[(61 - i) % kinds.length]));
    add("1107730942", now - 90000, "transfer", 50000, { note: thai ? "ออมเดือนนี้" : "This month" });
  }
  const find = (by, value) => (by === "sign" || by === "shop" ? "1001112223" : by === "phone" ? phones[value] : people[value] || accounts.some((a) => a[0] === value) ? (by === "phone" ? phones[value] : value) : null);
  const fee = (own, amount) => (own || !amount ? 0 : 10);
  const check = (from, by, value, amount) => {
    const to = find(by, value);
    if (!to) return [false, by === "phone" ? "number_none" : "bank_bad_number"];
    if (to === from) return [to, false, true, amount ? 10 : 0];
    if (amount > 100000) return [false, "bank_most", 100000];
    const own = accounts.some((a) => a[0] === to);
    return [to, people[to] || false, own, fee(own, amount)];
  };
  const has = (name) => !new URLSearchParams(location.search).get("bankoff")?.split(",").includes(name);
  const more = () => ({
    signs: has("signs"), envelope: has("envelope") && { most: 100000, shares: 20, random: true, hours: 24, own: new URLSearchParams(location.search).has("ownpart") },
    schedule: has("schedule") && { daily: true, weekly: true, monthly: true, least: 1 }, approvals: has("approvals") && waits,
  });
  const day = 86400;
  let waits = empty ? [] : [[31, "transfer", "1105518260", 60000, names[1], false, "1007778889", false, names[2], false, thai ? "ค่าหลังคา" : "The roof", now + day], [32, "withdraw", "1105518260", 25000, false, true, false, false, false, false, false, now + day / 2], [33, "payall", "1105518260", 48000, names[3], false, false, 6, false, false, false, now + day / 3]];
  let repeats = empty ? [] : [[41, 12000, "1001112223", names[0], false, true, "monthly", now + 9 * day, false, false, thai ? "ค่าเช่าร้าน" : "Rent of the shop"], [42, 500, "1002223334", names[3], names[1], false, "weekly", now + 3 * day, 6, 1, false]];
  return {
    look: () => ({ accounts: accounts.map((a) => [...a]), recent: empty ? [] : Object.entries(people).map(([number, person]) => [number, person]), sign: "$", format: "###-#-#####-#", note: 60, phones: true, page: 25, ...more() }),
    past: (number, before) => (books[number] || []).filter((r) => !before || r[0] < before).sort((a, b) => b[0] - a[0]).slice(0, 25),
    who: check,
    sign: () => (new URLSearchParams(location.search).has("nosign") ? [] : [["bakery", thai ? "ร้านขนมปังหัวมุม" : "The corner bakery", names[0], new URLSearchParams(location.search).has("price") ? 240 : false]]),
    repeats: () => repeats,
    again: (from, by, value, amount, every, times, note) => {
      const [to, person] = check(from, by, value, amount);
      if (!to) return [to, person];
      repeats = [...repeats, [(id += 1), amount, to, person, false, true, every, now + { daily: 1, weekly: 7, monthly: 30 }[every] * day, times > 1 ? times - 1 : false, false, note || false]];
      return [id, false, 0, repeats.at(-1)[7]];
    },
    stop: (n) => ((repeats = repeats.filter((r) => r[0] !== n)), true),
    judge: (n) => ((waits = waits.filter((w) => w[0] !== n)), true),
    pay: (from, by, value, amount, note) => {
      const [to, person, own, cost] = check(from, by, value, amount);
      if (!to) return [to, person, own];
      const a = accounts.find((v) => v[0] === from);
      if (a[4] < amount + cost) return [false, "bank_no_money"];
      if (new URLSearchParams(location.search).has("second")) return [false, "bank_approval_asked"];
      a[4] -= amount + cost;
      add(from, Math.floor(Date.now() / 1000), "transfer", -amount, { number: to, note, place: thai ? "โทรศัพท์" : "Phone" });
      const sent = id;
      if (cost) add(from, Math.floor(Date.now() / 1000), "fee", -cost);
      if (own) {
        accounts.find((v) => v[0] === to)[4] += amount;
        add(to, Math.floor(Date.now() / 1000), "transfer", amount, { number: from, note });
      }
      return [sent, false, cost];
    },
    come: (amount = 12500) => {
      accounts[0][4] += amount;
      add(accounts[0][0], Math.floor(Date.now() / 1000), "transfer", amount, { number: "1001112223", note: thai ? "ค่ากาแฟ" : "Coffee" });
      push({ action: "live", what: "bank", args: [accounts[0][0], "transfer", amount, accounts[0][4], names[0], false, true, "$"], has: true });
    },
  };
}
