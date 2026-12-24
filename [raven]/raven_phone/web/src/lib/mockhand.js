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
  if (!alone && chat.rooms().length) {
    chat.write(13, 3, 7, "1001112223", 9);
    make(901, 13, 3, 350, pick("ค่าก๋วยเตี๋ยวเมื่อวาน", "Noodles from yesterday"), [[1, 0]], 8);
    chat.write(13, 1, 9, `481973 3 1200 ${pick("ค่าน้ำมัน", "Petrol")}`, 7);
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
  return { bill, share };
}
