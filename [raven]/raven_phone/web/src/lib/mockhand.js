// People nearby and money in chats, for the phone in the browser
export function handOf({ thai, pictures, push, chat, bank, alone }) {
  const pick = (th, en) => (thai ? th : en);
  const live = (what, ...args) => push({ action: "live", what, args, has: true });
  const near = alone ? [] : [[3, pick("เมย์", "May"), pictures[3]?.[1] || false, 1], [5, pick("กาย", "Guy"), false, 2], [31, false, false, 4], [2, pick("ธีร์", "T."), pictures[0]?.[1] || false, 5]];
  let count = 0;
  const cards = {
    contact: ["contact", "0812245518", pick("เมย์", "May"), pictures[3]?.[1] || false, false, false],
    account: ["account", "1001112223", pick("เมย์", "May"), pictures[3]?.[1] || false, "###-#-#####-#", 350],
  };
  const share = {
    near: () => near,
    give: (uid) => {
      const id = ++count;
      if (uid !== 2) setTimeout(() => live("share", "answer", id, uid !== 5), 1600);
      return id;
    },
    reply: () => true,
    show: (what, value, amount) => `${what === "contact" ? "KP4T" : "M7WD"}${String(value).slice(-4)}${String(amount || "ANY").padStart(8, "X").slice(-8)}`,
    hide: () => true,
    scan: () => (alone ? [] : [["A", "contact", cards.contact[2], cards.contact[3]], ["B", "account", pick("เมย์", "May"), cards.account[3]]]),
    take: (token) => (token === "A" ? cards.contact : cards.account),
  };
  const bills = {};
  const make = (id, room, sender, amount, note, people, minutes) => {
    bills[id] = [id, sender, sender === 1 ? "1004827153" : "1001112223", amount, note, false, people];
    return chat.write(room, sender, 8, `${id} ${amount} ${people.length} ${note}`, minutes);
  };
  // An envelope: who, from whom, and { [message] = what it is }
  const folded = {};
  const fold = (id, room, sender, amount, shares, random, wish, design, people, minutes) => {
    const m = chat.write(room, sender, 10, String(id), minutes);
    folded[m[0]] = { room, sender, amount, shares, random, wish, design, people: people.map(([uid, sum], i) => [uid, sum, Math.floor(Date.now() / 1000) - 600 + i * 40]), till: Math.floor(Date.now() / 1000) + 80000 };
    return m;
  };
  const cardOf = (message) => {
    const o = folded[message];
    const left = o.shares - o.people.length;
    const state = left ? "open" : "empty";
    return [message, state, left, o.shares, o.sender === 1 || !o.random || !left ? o.amount : false, o.sender === 1, o.people.find((p) => p[0] === 1)?.[1] ?? false, o.till, o.wish || false, o.design, o.random];
  };
  const bankName = { 1: pick("เฟิร์น ว.", "Fern W."), 2: pick("ธีรภัทร ก.", "Theo K."), 3: pick("เมย์ ศ.", "May S."), 4: pick("พลอย ต.", "Ploy T."), 5: pick("กาย ป.", "Guy P.") };
  const takeOne = (message, uid) => {
    const o = folded[message];
    const left = o.shares - o.people.length;
    const rest = o.amount - o.people.reduce((n, p) => n + p[1], 0);
    const sum = left === 1 ? rest : o.random ? Math.max(1, Math.floor((rest / left) * 1.37)) : Math.floor(o.amount / o.shares);
    o.people.push([uid, sum, Math.floor(Date.now() / 1000)]);
    return sum;
  };
  const envelope = {
    look: (room, list) => list.filter((m) => folded[m]).map(cardOf),
    one: (room, m) => {
      const o = folded[m];
      const [, state] = cardOf(m);
      const top = Math.max(...o.people.map((p) => p[1]));
      return [cardOf(m), o.people.map(([uid, sum, at]) => [bankName[uid], state === "open" && o.random && uid !== 1 ? false : sum, at, uid === 1, state !== "open" && o.random && o.people.length > 1 && sum === top])];
    },
    open: (room, m) => {
      if (new URLSearchParams(location.search).has("late")) return folded[m].people.push(...[5, 2, 4].slice(0, folded[m].shares - folded[m].people.length).map((uid) => [uid, 1, 1])), [false, "bank_envelope_empty"];
      const sum = takeOne(m, 1);
      const o = folded[m];
      [5, 2].slice(0, o.shares - o.people.length).forEach((uid, i) => setTimeout(() => {
        takeOne(m, uid);
        const [, state, left] = cardOf(m);
        live("envelope", room, m, left, state);
      }, 1800 + i * 900));
      return [sum, false, cardOf(m)];
    },
    make: (room, from, amount, shares, random, wish, design) => {
      const got = bank.pay(from, "account", "1001112223", amount, "");
      if (got[0] === false) return got;
      const id = 70 + ++count;
      const m = fold(id, room, 1, amount, shares, random, wish, design, []);
      return [id, false, 0, m[0], String(id)];
    },
  };
  if (!alone && chat.rooms().length) {
    chat.write(13, 3, 7, "1001112223", 9);
    make(901, 13, 3, 350, pick("ค่าก๋วยเตี๋ยวเมื่อวาน", "Noodles from yesterday"), [[1, 0]], 8);
    chat.write(13, 1, 9, `481973 3 1200 ${pick("ค่าน้ำมัน", "Petrol")}`, 7);
    fold(3, 13, 3, 500, 1, false, pick("กินข้าวให้อร่อยนะ", "Enjoy your dinner"), "leaf", [], 6);
    fold(2, 11, 2, 9000, 5, true, pick("แข่งรถสนุกมาก", "What a race"), "night", [[4, 2610], [3, 890]], 24);
    fold(1, 11, 1, 2000, 4, false, pick("ขอบคุณที่มาช่วยกัน", "Thank you for the help"), "sun", [[2, 500], [5, 500], [3, 500], [4, 500]], 19);
    make(902, 11, 1, 480, pick("ค่าห้องคาราโอเกะ", "The karaoke room"), [[2, 1], [3, 1], [4, 0], [5, 2]], 20);
  }
  const done = (id, state) => {
    bills[id][6] = bills[id][6].map(([uid, was]) => [uid, uid === 1 ? state : was]);
    return true;
  };
  const written = (room, kind, body) => {
    const m = chat.write(room, 1, kind, body);
    return [m[0], body];
  };
  const bill = {
    look: (ids) => ids.filter((id) => bills[id]).map((id) => bills[id]),
    account: (room, number) => written(room, 7, number),
    make: (room, account, amount, note, uids) => {
      const id = 910 + ++count;
      const people = (uids || [3]).map((uid) => [uid, 0]);
      bills[id] = [id, 1, account, amount, note, false, people];
      setTimeout(() => live("bill", id, people[0][0], 1), 2500);
      return written(room, 8, `${id} ${amount} ${people.length} ${note}`);
    },
    pay: (id, from) => {
      const [, , account, amount, note] = bills[id];
      const got = bank.pay(from, "account", account, amount, note);
      if (got[0] !== false) done(id, 1);
      return got;
    },
    refuse: (id) => done(id, 2),
    close: (id) => (bills[id][5] = true),
    send: (room, uid, from, amount, note) => {
      const got = bank.pay(from, "phone", "0812245518", amount, note);
      return got[0] === false ? got : [...got, ...written(room, 9, `${got[0]} ${uid} ${amount} ${note}`)];
    },
  };
  window.phoneOffer = (what = "contact") => live("share", "offer", ++count, cards[what][2], cards[what][3], cards[what], 45);
  return { bill, envelope, share };
}
