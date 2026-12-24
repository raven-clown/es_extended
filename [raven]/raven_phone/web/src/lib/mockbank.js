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
  const find = (by, value) => (by === "phone" ? phones[value] : people[value] || accounts.some((a) => a[0] === value) ? (by === "phone" ? phones[value] : value) : null);
  const fee = (own, amount) => (own || !amount ? 0 : 10);
  const check = (from, by, value, amount) => {
    const to = find(by, value);
    if (!to) return [false, by === "phone" ? "number_none" : "bank_bad_number"];
    if (to === from) return [false, "bank_same_account"];
    if (amount > 100000) return [false, "bank_most", 100000];
    const own = accounts.some((a) => a[0] === to);
    return [to, people[to] || false, own, fee(own, amount)];
  };
  return {
    look: () => ({ accounts: accounts.map((a) => [...a]), recent: empty ? [] : Object.entries(people).map(([number, person]) => [number, person]), sign: "$", format: "###-#-#####-#", note: 60, phones: true, page: 25 }),
    past: (number, before) => (books[number] || []).filter((r) => !before || r[0] < before).sort((a, b) => b[0] - a[0]).slice(0, 25),
    who: check,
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
