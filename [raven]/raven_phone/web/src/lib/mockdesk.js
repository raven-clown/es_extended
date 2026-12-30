// The services of the city in the browser. ?works=police has the job, ?duty=police is on duty as well. It is not part of the build
const START = 1767225600000;
export const SERVICES = [
  { name: "police", number: "191", jobs: { police: 0 }, call: true, write: true },
  { name: "ambulance", number: "1669", jobs: { ambulance: 0 }, call: true, write: true },
  { name: "mechanic", number: "1137", jobs: { mechanic: 0 }, call: true, write: true },
  { name: "council", number: "1111", jobs: { council: 0 }, call: true, write: true },
];

export function deskOf({ thai, pictures, push, q }) {
  let turn = 0;
  const id = (minutes = 0) => (Math.floor(Date.now() - minutes * 60000) - START) * 256 + (turn = (turn + 1) % 256);
  const pick = (th, en) => (thai ? th : en);
  const duty = q.get("duty");
  const job = duty || q.get("works");
  const mine = SERVICES.findIndex((s) => s.name === duty) + 1;
  const crew = pick("ดาบชัย", "Sergeant Reed");
  const ends = duty === "police" ? ["caught", "fined", "nobody", "false"] : false;
  const long = pick("คุณหญิงประภัสสรกาญจน์ วงศ์วรวัฒนานุกูลศักดิ์", "Bartholomew Featherstonehaugh-Cholmondeley the Third");

  const bodies = {
    a: [[id(6), 0, 1, pick("มีคนทุบกระจกรถหน้าร้านกาแฟ", "Somebody smashes car windows in front of the coffee shop"), false, false], [id(5), 0, 2, `${pictures[2]?.[1]} 900 1200 ${pick("คนเสื้อดำ", "The one in black")}`, false, false], [id(5), 0, 3, "200 -800", false, false]],
    b: [[id(24), -1, 5, "deskcalled", false, false], [id(23), 0, 1, pick("ช่วยด้วยครับ โดนล็อกอยู่ในโกดัง", "Help, I am locked in a warehouse"), false, false], [id(21), -1, 5, `desktaken ${pick("เฟิร์น วรัญญา", "Fern Waranya")}`, false, false], [id(20), 1, 1, pick("กำลังไปครับ อีกห้านาที", "On my way, five minutes"), false, false], [id(2), 0, 1, pick("ได้ยินเสียงคนเดินอยู่ข้างนอก", "I hear somebody outside"), false, false]],
    c: [[id(41), 0, 1, pick("รถชนกันสองคันตรงแยกใหญ่ ไม่มีใครเจ็บ แต่รถขวางถนนอยู่ทั้งสองเลนเลยครับ มาช่วยดูหน่อย", "Two cars crashed at the big crossing. Nobody is hurt, but both lanes are blocked. Please come and have a look"), false, false], [id(38), -1, 5, `desktaken ${crew}`, false, false], [id(37), 8, 1, pick("รับเรื่องแล้ว", "Got it"), crew, false]],
  };
  // [id, service, state, taker, takerName, name, number, picture, x, y, last, kind, preview, from, unread, holder, own, ends]
  const row = (n, state, taker, name, number, picture, body, unread, x = 200, y = -800) => {
    const last = body?.at(-1);
    return [n, mine, state, taker, taker === 1 ? pick("เฟิร์น วรัญญา", "Fern Waranya") : taker ? crew : false, name, number, picture, x, y, last?.[0] || id(9), last ? last[2] : false, last?.[3] || "", last?.[1] || 0, unread, taker === 1, false, taker === 1 ? ends : false];
  };
  let rows = !duty || q.has("empty") ? [] : [
    row(1, 1, 0, false, "0812245518", pictures[3]?.[1] || false, bodies.a, 0), row(2, 2, 1, "Theo", "0867719902", pictures[0]?.[1] || false, bodies.b, 1, 1702, 3583), row(3, 2, 8, long, "0838870000", false, bodies.c, 0, -300, 6100), row(4, 1, 0, false, false, false, null, 0, false, false),
  ];
  const talks = { 1: bodies.a, 2: bodies.b, 3: bodies.c, 4: [[id(9), -1, 5, "deskcalled", false, false]] };
  if (duty && q.has("many")) for (let i = 5; i < 40; i++) {
    talks[i] = [[id(i * 3), 0, 1, pick(`แจ้งเหตุเรื่องที่ ${i}`, `Case number ${i}`), false, false]];
    rows.push(row(i, 1 + (i % 2), i % 2 ? 8 : 0, `${pick("คนแจ้ง", "Caller")} ${i}`, `08300000${i + 10}`, false, talks[i], 0, i * 90, i * 50));
  }
  const find = (n) => rows.find((r) => r[0] === n);
  const tell = (code, ...args) => push({ action: "desk", code, args });
  const kinds = [["rob", "ปล้นร้าน", "Shop robbery"], ["bank", "ปล้นธนาคาร", "Bank robbery"], ["shots", "ยิงกัน", "Shots fired"], ["drugs", "ขายของผิดกฎหมาย", "Selling drugs"], ["steal", "ขโมยรถ", "Stolen vehicle"]];
  let work = { rows: { others: 1 }, quiet: 0 };
  const now = () => Math.floor(Date.now() / 1000);
  const told = () => [work.rows, work.quiet, now()];

  window.phoneDesk = {
    fresh(n = 50, bits = 0) {
      talks[n] = [[id(), 0, 1, pick("มีคนตามผมมาจากธนาคาร", "Somebody follows me from the bank"), false, false]];
      rows.push(row(n, 1, 0, pick("ณัฐ", "Nat"), "0890063321", false, talks[n], 0, 90, 90));
      tell(2, find(n), bits);
    },
    say(n, body, bits = 0) {
      const m = [id(), 0, 1, body, false, false];
      talks[n].push(m);
      const r = find(n);
      [r[10], r[11], r[12], r[13]] = [m[0], 1, body, 0];
      if (r[15]) r[14] += 1;
      tell(3, n, m[0], 1, body, 0, bits, false, false, r[14]);
    },
    taken(n) {
      Object.assign(find(n), { 2: 2, 3: 8, 4: crew });
      talks[n].push([id(), -1, 5, `desktaken ${crew}`, false, false]);
      tell(4, n, 8, crew);
    },
    closed(n) {
      const seconds = find(n)?.[15] ? 600 : undefined;
      rows = rows.filter((r) => r[0] !== n);
      tell(5, n, seconds);
    },
    off: () => push({ action: "desks", places: [], rows: [] }),
  };

  return {
    // What the phone shows of the caller of a request
    caller: (n) => (find(n) ? [-1, find(n)[6], find(n)[5], find(n)[7], 2, false] : [-1, false, false, false, 2, false]),
    job: job ? { name: job, grade: 3 } : null,
    boot: { services: SERVICES.map((_, i) => i + 1), desks: duty ? [[mine], rows] : undefined, work: job ? told() : undefined },
    workRows: () => ({ groups: job === "police" ? [{ service: "police", rows: kinds.map(([key, th, en]) => ({ key: `case:${key}`, label: pick(th, en) })) }] : job === "ambulance" ? [{ service: "ambulance", rows: [["down", "Somebody is down"], ["queue", "The next patient", ["sound", "vibration"]]].map(([key, label, parts]) => ({ key, label, parts })) }] : [] }),
    answers: {
      list: () => [[mine], rows],
      open: (n) => (find(n) ? [find(n), talks[n].slice().reverse(), false] : [false, "desk_gone"]),
      read: (n) => ((find(n)[14] = 0), true),
      take(n) {
        const r = find(n);
        if (!r || r[2] !== 1 || q.has("late")) return [false, "desk_taken"];
        Object.assign(r, { 2: 2, 3: 1, 4: pick("เฟิร์น วรัญญา", "Fern Waranya"), 15: true, 17: ends });
        talks[n].push([id(), -1, 5, `desktaken ${r[4]}`, false, false]);
        setTimeout(() => tell(1, r, 0), 20);
        return r;
      },
      give(n) {
        Object.assign(find(n), { 2: 1, 3: 0, 4: false, 15: false, 17: false });
        talks[n].push([id(), -1, 5, "deskback", false, false]);
        setTimeout(() => tell(1, find(n), 0), 20);
        return true;
      },
      close: (n) => (setTimeout(() => window.phoneDesk.closed(n), 20), true),
      say(n, kind, body) {
        const m = [id(), 1, kind, kind === 2 ? `${body.slice(0, 12)} 900 1200 ${body.slice(12)}` : body, false, false];
        talks[n].push(m);
        return [m[0], m[3]];
      },
      work: told,
      set: (key, bits) => ((work = { ...work, rows: { ...work.rows, [key]: bits } }), told()),
      pause: (on) => ((work = { ...work, quiet: on ? now() + 3600 : 0 }), told()),
    },
  };
}
