// Bills of agencies in the browser. ?nobills is a server without them, ?oldbills one where nobody can pay for somebody else,
// ?paid has nothing open, ?duewaits is a bank that works on every payment for a while, ?duewhy= is the answer to every payment, ?many a lot of them
export function duesOf({ thai, push, q, chat }) {
  const now = Math.floor(Date.now() / 1000);
  const old = q.has("oldbills");
  const T = (th, en) => (thai ? th : en);
  const live = (what, ...args) => push({ action: "live", what, args, has: true });
  let id = 4100;
  const row = (kind, state, amount, owed, left, ago, label, issuer, reasons, note = false) => [++id, kind, state, amount, owed, left, now - ago, state === "open" || state === "asked" ? false : now - ago + 5000, label, issuer, reasons, note];
  const police = T("สถานีตำรวจลอสซานโตส", "City police");
  const garage = T("อู่หัวมุม", "The corner garage");
  let past = Array.from({ length: q.has("empty") ? 0 : 26 }, (_, i) => row(["fine", "invoice", "script"][i % 3], ["paid", "paid", "paid", "cancelled", "declined"][i % 5], 450 + i * 130, 0, false, 86400 * (28 - i), [police, garage, false][i % 3], i % 3 === 2 ? false : T("ร.ต.อ. ธนา", "Sgt. Miller"), [[[T("จอดในที่ห้ามจอด", "Parked where it is not allowed"), T("เปลี่ยนยาง", "New tyres"), T("ค่าเช่าโกดัง", "Rent of the storage")][i % 3], 450 + i * 130]]));
  let open = q.has("empty") || q.has("paid") ? [] : [
    row("fine", "open", 4500, 3000, 7400, 82000, police, T("ร.ต.อ. ธนา วิริยะ", "Sgt. Miller"), [[T("ขับรถเร็วเกินกำหนด", "Drove too fast"), 3000], [T("ฝ่าไฟแดง", "Ran a red light"), 1500]], T("แยกหน้าโรงพยาบาล", "Crossing at the hospital")),
    row("invoice", "asked", 2800, 2800, false, 3000, garage, T("กาย ประเสริฐ", "Guy Parker"), [[T("ซ่อมเครื่องยนต์", "Engine repair"), 2200], [T("น้ำมันเครื่อง", "Motor oil"), 600]]),
    row("fine", "open", 900, 900, 380, 1200, police, T("ร.ต.อ. ธนา วิริยะ", "Sgt. Miller"), [[T("จอดในที่ห้ามจอด", "Parked where it is not allowed"), 900]]),
  ];
  if (q.has("many")) for (let i = 0; i < 9; i++) open.push(row("script", "open", 1250000 + i, 1250000 + i, 86400 * 3 + i * 9000, 500 - i, T("สำนักงานสรรพากรและทะเบียนยานพาหนะแห่งเมือง", "Office of taxes and vehicle registration of the city"), false, [[T("ภาษีรถประจำปีค้างชำระพร้อมค่าปรับล่าช้า", "Yearly tax of a vehicle with a fee for being late"), 1250000 + i]]));
  const newest = (list) => [...list].sort((a, b) => b[0] - a[0]);
  const sources = old ? [["bank", false, false]] : [["bank", false, 248350], ["1107730942", T("ดาวน์รถ", "For the car"), 50000], ["1105518260", T("กองกลางแก๊ง", "The crew"), 1200]];
  const cards = {};
  const card = (m) => {
    const one = cards[m];
    const bill = one.bill;
    return [m, bill[2], bill[3], bill[4], bill[8], bill[10][0][0], bill[10].length, one.payers, bill[11]];
  };
  const others = (n, bill, payers, minutes, room, sender) => {
    const [m] = chat.write(room, sender, 11, `${bill[0]} ${bill[4]} ${bill[8]}`, minutes);
    cards[m] = { bill, payers };
    return m;
  };
  if (!q.has("empty") && !q.has("nobills")) {
    others(1, row("fine", "open", 1500, 1500, 4000, 900, police, false, [[T("ไม่สวมหมวกกันน็อก", "No helmet"), 1500]]), [], 9, 11, 5);
    others(2, row("fine", "paid", 2200, 0, false, 5000, garage, false, [[T("ซ่อมประตู", "A new door"), 2200]]), [[3, 1200], [4, 1000]], 8, 11, 1);
  }
  const pay = (bill, amount) => {
    const part = Math.min(amount || bill[4], bill[4]);
    bill[4] -= part;
    if (q.has("duewaits")) return part;
    if (!bill[4]) {
      bill[2] = "paid";
      bill[5] = false;
      if (open.includes(bill)) past = [...past, bill];
      open = open.filter((b) => b !== bill);
    }
    return part;
  };
  const why = q.get("duewhy");
  window.phoneDue = (what = "new", ...args) => live("due", what, 4999, 1500, police, false, true, ...args);
  return {
    look: () => ({ bills: structuredClone(newest(open)), sources, page: 20, can: { pay: true, part: true, all: true, answer: true, history: true, pair: !old, group: !old, sign: "$" } }),
    past: (before) => structuredClone(newest(past).filter((b) => !before || b[0] < before).slice(0, 20)),
    pay: (n, amount) => {
      if (why) return [false, why];
      if (n) return [pay(open.find((b) => b[0] === n), amount), q.has("duewaits")];
      return [open.filter((b) => b[2] === "open").reduce((sum, b) => sum + pay(b), 0), false];
    },
    answer: (n, yes) => {
      const bill = open.find((b) => b[0] === n);
      bill[2] = yes ? "open" : "declined";
      if (yes) bill[5] = 86400;
      else (past = [...past, bill]), (open = open.filter((b) => b !== bill));
      return true;
    },
    send: (to, n) => {
      const bill = open.find((b) => b[0] === n);
      const room = typeof to === "number" ? to : 13;
      const body = `${bill[0]} ${bill[4]} ${bill[8]}`;
      const [m] = chat.write(room, 1, 11, body);
      cards[m] = { bill, payers: [] };
      if (q.has("helped")) setTimeout(() => {
        cards[m].payers = [[3, pay(bill)]];
        live("duecard", card(m));
        live("due", "covered", bill[0], bill[3], bill[8], T("เมย์", "May"), true);
      }, 1500);
      return [room, m, body];
    },
    cards: (_, messages) => messages.filter((m) => cards[m]).map(card),
    cover: (_, m, amount) => {
      if (why) return [false, why];
      const paid = pay(cards[m].bill, amount);
      cards[m].payers = [...cards[m].payers, [1, paid]];
      return [paid, false, card(m)];
    },
  };
}
