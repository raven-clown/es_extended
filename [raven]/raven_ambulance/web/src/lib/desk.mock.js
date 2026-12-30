// Only for `npm run dev`. ?screen=desk, and tab=history|stats|blacklist, card=offer|job|queue, none, many, long, nolead, nozones, slow, broken, line=place|coming|again

const now = () => Math.floor(Date.now() / 1000);

export function setup(query, pick, zonesOff) {
  const zones = [
    { label: pick("Hard to reach", "พื้นที่เข้าถึงยาก"), price: 3500, areas: [[-2900, 3400, -650, 5300], [50, 5050, 1350, 5950]] },
    { label: pick("In the city", "ในเมือง"), price: 1500, areas: [[-2300, -3700, 1500, 480]] },
    { label: pick("Up north", "เมืองเหนือ"), price: 2500, areas: [[-1100, 5950, 1700, 7600]] },
    { label: pick("Outside the city", "นอกเมือง"), price: 2000, areas: false },
  ];
  return {
    dispatch: { queue: true, corner: true, more: true }, history: true, stats: true, blacklist: true, zones: zonesOff ? [] : zones, list: true, pick: query.get("pick") ?? "turn", most: 4, side: "left", top: 34, picture: false,
  };
}

export function desk(query, pick, take, LONG) {
  const has = (name) => query.has(name);
  const start = now();
  const row = (n, name, street, x, y, zone, waited, total, more) => ({ n, name, street, x, y, zone: has("nozones") ? undefined : zone, called: start - waited, till: total ? start - waited + total : undefined, calls: 1, count: 1, want: 1, medics: [], ...more });
  const cases = [
    row(4, has("long") ? LONG : "Marisa Quinn", "Vespucci Boulevard", -700, -900, 2, 1560, 2660, { calls: 2, number: "081 552 0147" }),
    row(5, "Theo Lang", "Route 68", 420, 2680, 4, 840, 2700, { marked: true, count: 3 }),
    row(9, "Ivy Marsh", "Elgin Avenue", 220, -320, 2, 130, 2700, { number: "084 120 7781", service: true, call: 9 }),
    row(2, "Karl Osei", "Joshua Road", 1900, 3300, 4, 1290, 2700, { medics: [21] }),
    row(7, "Pim Hollis", "Strawberry Avenue", 60, -1500, 2, 560, 2700, { medics: [22], want: 2 }),
    row(8, pick("Boat aground", "เรือเกยตื้น"), "Procopio Beach", -300, 6500, 3, 60, 0, { note: pick("Two people on the beach", "มีคนเจ็บสองคนบนหาด") }),
  ];
  const medics = [
    { id: 1, name: "Rosa Imani", state: "asked", since: start - 700, place: 1, till: start + 11 }, { id: 12, name: "Dan Whitlock", state: "queue", since: start - 370, place: 2, zone: 2 },
    { id: 21, name: "Aruni Page", state: "busy", since: start - 300, case: 2 }, { id: 22, name: "Navin Sax", state: "busy", since: start - 200, case: 7 }, { id: 31, name: "Joel Reyes", state: "out", since: start - 260 },
  ];
  cases[0].asked = 1;
  const moves = [1, 380, -700, 20, 12, -480, -330, 200, 21, 1300, 1800, 330, 22, 520, -1130, 80, 31, 310, -590, 0];
  if (has("many")) {
    for (let i = 0; i < 70; i += 1) {
      const x = -1200 + ((i * 397) % 2600);
      const y = i % 3 ? -2000 + ((i * 263) % 2200) : 1600 + ((i * 311) % 1900);
      cases.push(row(20 + i, `Patient ${i + 1}`, "Alta Street", x, y, i % 3 ? 2 : 4, 60 + i * 21, 2700));
      if (i < 40) {
        medics.push({ id: 100 + i, name: `Medic ${i + 1}`, state: i % 2 ? "queue" : "out", since: start - i * 60, place: i % 2 ? 3 + i : undefined });
        moves.push(100 + i, x + 200, y + 150, i * 40);
      }
    }
  }
  const none = has("none");
  const full = {
    full: true, now: start, cases: none ? [] : cases, medics: none ? medics.filter((medic) => medic.id === 1).map((medic) => ({ ...medic, state: "out" })) : medics, moves, info: [true, none ? 0 : 47, none ? false : 222],
    me: [1, !has("nolead"), !has("nolead")],
  };
  const names = ["Karl Osei", "Mina Frost", "Theo Lang", "Pim Hollis", "Ivy Marsh", has("long") ? LONG : "Marisa Quinn"];
  const crew = ["Rosa Imani", "Navin Sax", "Aruni Page", "Dan Whitlock", "Joel Reyes"];
  const hows = ["medic", "medic", "medic", "expired", "group", "medic", "giveup", "heal", "medic", "admin"];
  const old = Array.from({ length: none ? 0 : 130 }, (_, i) => {
    const how = hows[i % hows.length];
    const helped = ["medic", "group", "heal"].includes(how);
    const fee = helped ? [2000, 1500, 0, 0, 2500, 1500, 0, 700, 3500][i % 9] : 0;
    return {
      id: 9000 - i, at: start - 900 - i * 1500, name: names[i % 6], medic: helped ? crew[i % 5] : undefined, helpers: how === "group" ? [crew[(i + 1) % 5]] : undefined, zone: (i % 4) + 1, how,
      arrive: helped ? 118 + ((i * 53) % 400) : undefined, finish: helped ? 200 + ((i * 67) % 480) : undefined, fee, paid: i % 5 === 2 ? 0 : fee, open: i % 5 === 2 && fee > 0 ? true : undefined, who: (i % 6) + 1,
    };
  });
  let marks = none ? [] : [
    { who: 3, name: "Theo Lang", reason: pick("Calls and runs away, three times today", "เรียกหมอแล้ววิ่งหนี วันนี้สามรอบ"), by: "Rosa Imani", at: start - 5000 },
    { who: 6, name: "Marisa Quinn", reason: pick("Shot at a medic", "ยิงหมอ"), by: "Dan Whitlock", at: start - 260000 },
  ];
  const sums = crew.map((name, i) => ({ who: 40 + i, name, cases: [61, 48, 33, 21, 7][i], arrive: [202, 175, 260, 241, 330][i], finish: [330, 290, 402, 377, 512][i], skips: [1, 4, 0, 2, 9][i], duty: [61200, 48600, 40100, 22000, 5400][i], fees: [118500, 92000, 61000, 38500, 11000][i] }));
  const answers = {
    history: ({ mine, failed, zone, ended }) => {
      const list = old.filter((row) => (!mine || row.medic === crew[0]) && (!failed || !row.medic) && (!zone || row.zone === zone) && (!ended || row.at < ended));
      return { rows: list.slice(0, 40), more: list.length > 40 };
    },
    stats: ({ span }) => ({ rows: none ? [] : sums.map((row) => ({ ...row, cases: span ? row.cases : row.cases * 9 })) }),
    blacklist: () => ({ rows: marks, may: !has("nolead") }),
    mark: ({ name, reason }) => ({ rows: (marks = [{ who: 90 + marks.length, name: name ?? "Player 12", reason, by: "Rosa Imani", at: now() }, ...marks]), may: true }),
    unmark: ({ who }) => ({ rows: (marks = marks.filter((row) => row.who !== who)), may: true }),
  };
  const me = medics[0];
  const change = (message) => take({ action: "board", value: { now: now(), ...message } });
  const put = (entry) => change({ cases: [entry], medics: [{ ...me }] });
  const doing = {
    take(n) {
      const entry = cases.find((other) => other.n === n);
      Object.assign(entry, { medics: [...entry.medics, 1], asked: undefined });
      Object.assign(me, { state: "busy", case: n, since: now(), place: undefined });
      put({ ...entry });
    },
    pass() {
      cases[0].asked = 12;
      Object.assign(me, { state: "queue", place: 2 });
      change({ cases: [{ ...cases[0] }], medics: [{ ...me }, { ...medics[1], state: "asked", place: 1, till: now() + 15 }] });
    },
    release() {
      const entry = cases.find((other) => other.n === me.case);
      entry.medics = entry.medics.filter((id) => id !== 1);
      Object.assign(me, { state: "out", case: undefined, since: now() });
      put({ ...entry });
    },
    enter: () => change({ medics: [Object.assign(me, { state: "queue", place: 1, since: now() }) && { ...me }] }),
    leave: () => change({ medics: [Object.assign(me, { state: "out", place: undefined, since: now() }) && { ...me }] }),
    auto: (value) => change({ info: [value, 47, 222] }),
  };
  const open = () => take({ action: "board", value: full });
  if (has("card")) {
    const entry = { ...cases[has("many") ? 1 : 0], street: cases[0].street, meters: 1100, seconds: 15, left: 1100, medics: 0, helper: has("many") || undefined };
    const kind = query.get("card");
    take(kind === "queue" ? { action: "queue", value: [1, 2, 3] } : { action: kind, value: kind === "job" ? { ...entry, medics: 1 } : entry });
    take({ action: "far", value: kind === "job" ? 640 : 1100 });
  } else if (!has("closed")) open();
  return {
    open, change, op: (name, a, b) => doing[name]?.(a, b),
    page: (name, options) => new Promise((done) => setTimeout(() => done(has("broken") ? null : answers[name](options)), has("slow") ? 1500 : 60)),
  };
}
