// The city that writes in the world chat of the browser. It is not part of the build
const START = 1767225600000;

export function feedOf({ thai, pictures, push, me, empty, staff, locked }) {
  let turn = 0;
  const id = (minutes) => (Math.floor(Date.now() - minutes * 60000) - START) * 256 + (turn = (turn + 1) % 256);
  const pick = (th, en) => (thai ? th : en);
  const shot = (i, width = 900, height = 1200) => `${pictures[i][1]} ${width} ${height}`;
  const people = { 2: [pick("ธีร์", "T."), pictures[0]?.[1]], 3: [pick("เมย์", "May"), pictures[3]?.[1]], 4: [pick("พลอยใส", "Ploysai"), pictures[4]?.[1]], 5: [pick("กาย", "Guy"), false], 6: [pick("ตั้ม เต็นท์รถ", "Tum, used cars"), pictures[1]?.[1]], 7: [pick("ณัฐ", "Nat"), false] };
  const about = { 3: pick("ร้านกาแฟหน้าหาด เปิดเจ็ดโมง", "Coffee at the beach, open from seven") };
  const card = (uid) => (uid === 1 ? [me.name, me.picture || false] : people[uid] || [false, false]);
  const make = (minutes, author, body, shots = "", likes = 0, reposts = 0, root = 0, to = 0) => ({ id: id(minutes), author, body, shots, likes, reposts, root, to, own: 0, by: 0, audience: 0 });
  const all = empty ? [] : [
    make(2, 5, pick("ใครเห็นรถคันสีเหลืองวิ่งย้อนศรบ้าง", "Did anybody see the yellow car going the wrong way?"), "", 14),
    make(9, 4, pick("พระอาทิตย์ตกที่ท่าเรือวันนี้สวยมาก แวะมากันได้ ลมเย็นสบาย", "The sunset at the harbour is lovely today, come over"), shot(4, 1200, 900), 128, 6),
    make(26, 3, pick("ร้านเปิดถึงเที่ยงคืนนะคืนนี้ มีเค้กเหลืออยู่สามชิ้น ใครมาก่อนได้ก่อน\nมาพร้อมกันสี่คนลดให้ครึ่งราคา", "Open until midnight. Three pieces of cake are left, first come first served.\nHalf the price for a table of four"), "", 41, 3),
    make(55, 6, pick("รถเข้าใหม่สี่คัน นัดดูได้ทุกวันที่เต็นท์", "Four new cars, come and see them any day"), [shot(0), shot(1), shot(2), shot(6)].join(","), 23, 2),
    make(130, 1, pick("ใครมีชุดซ่อมเหลือ ขอซื้อต่อสองชุด", "Does anybody have two repair kits left?"), "", 5),
    make(300, 2, pick("คืนนี้มีแข่งที่ท่าเรือ สามทุ่มตรง", "Race at the harbour tonight, nine sharp"), [shot(3), shot(5)].join(","), 1840, 212),
    make(1700, 7, pick("หมาหาย ตัวสีน้ำตาล ปลอกคอแดง เห็นล่าสุดแถวสวนสาธารณะ ใครเจอตอบโพสต์นี้ได้เลย มีรางวัลให้", "My dog is gone, brown with a red collar, last seen at the park. Answer here if you find him, there is a reward"), shot(1, 900, 1000), 77, 31),
    ...Array.from({ length: 14 }, (_, i) => make(3000 + i * 400, 2 + (i % 6), pick(`ข่าวเก่าเรื่องที่ ${i + 1}`, `Old news, number ${i + 1}`), "", i)),
  ];
  if (!empty) {
    const [first, sunset, , , mine] = all;
    sunset.by = 3;
    all[4].audience = 1;
    first.answers = [make(1.5, 7, pick("เห็น เกือบชนเราด้วย", "Yes, it nearly hit me"), "", 3, 0, first.id), make(1.1, 2, pick("ทะเบียนลงท้าย 88 ใช่ไหม", "Did the plate end with 88?"), "", 1, 0, first.id, 7)];
    first.answers.push(make(0.4, 7, pick("ใช่เลย", "That one"), "", 0, 0, first.id, 2));
    mine.answers = [make(90, 2, pick("มี มาเอาที่อู่ได้", "I do, come to the garage"), shot(0, 1200, 900), 2, 0, mine.id)];
  }
  const away = new Set();
  const fans = { 1: [2, 3, 5], 3: [2, 4, 5, 6, 7], 4: [2] };
  const followers = (uid) => (fans[uid] ||= []);
  const of = (uid) => [1, 2, 3, 4, 5, 6, 7].filter((who) => followers(who).includes(uid));
  if (!empty) fans[4].push(1), fans[6] = [1];
  let top = 40;
  // Accounts that are private, who asked for one, who waits for the own one, and the own close friends
  const secret = new Set(locked ? [1, 7] : [7]);
  const asked = new Set();
  let waiting = empty ? [] : [4, 6];
  const close = new Set(empty ? [] : [2]);
  const far = (uid) => uid !== 1 && secret.has(uid) && !followers(uid).includes(1);
  const song = (n, title, artist, start, clip) => [`mock000000${n}`, title, artist, start, clip];
  const tale = (minutes, picture, text, paper, place, tune = false, audience = 0) => [id(minutes), audience, picture === null ? "" : shot(picture), text, paper, place, tune, false, false, 0, 0];
  const tales = empty ? {} : {
    1: [tale(200, 5, pick("เย็นนี้ที่หาด", "At the beach tonight"), 1, 84), tale(40, null, "", 5, 50, song(3, "Neon Hours", "The Late Shift", 42, 15), 2)],
    2: [tale(95, 3, "", 1, 50, song(1, pick("ไฟท้ายสุดสะพาน", "Tail lights on the bridge"), pick("ชายฝั่งตะวันตก", "West Shore"), 30, 15), 2), tale(30, null, pick("คืนนี้สามทุ่มที่ท่าเรือ ใครไม่มาถือว่ากลัว", "Nine at the harbour tonight. Who stays home is scared"), 2, 45)],
    3: [tale(140, 1, pick("เค้กเหลือสามชิ้นสุดท้าย", "The last three pieces of cake"), 1, 78)],
    4: [tale(300, null, pick("ขอบคุณทุกคนที่มาเมื่อคืน", "Thank you all for last night"), 3, 45, song(6, pick("เมืองนี้ไม่เคยหลับ", "This town never sleeps"), pick("เฟิร์นและวงขับรถเล่น", "Fern and the night drive"), 0, 10))],
    6: [tale(500, 6, "", 1, 50)],
  };
  if (!empty) tales[6][0][7] = true, (tales[1][0][9] = 14), (tales[1][0][10] = 3), (tales[1][1][9] = 1);
  const byTale = (n) => Object.values(tales).flat().find((one) => one[0] === n);
  const row = (p) => [p.id, p.author, ...card(p.author), p.body, p.shots, p.likes, p.reposts, (p.answers || []).length, p.own | (followers(p.author).includes(1) ? 4 : 0), p.by ? card(p.by)[0] : false, p.root, p.to ? card(p.to)[0] : false, p.audience || (secret.has(p.author) && !p.root ? 1 : 0)];
  const every = () => all.flatMap((p) => [p, ...(p.answers || [])]);
  const find = (n) => every().find((p) => p.id === n);
  const pageOf = (list, before, key) => {
    const from = before ? list.findIndex((p) => p.id === before) + 1 : 0;
    const part = list.slice(from, from + 6);
    return [part.map(row), part.length === 6 && from + 6 < list.length ? part[5][key] : false];
  };
  const live = (...args) => push({ action: "live", what: "feed", args, has: true });
  window.phonePost = (author, body) => {
    all.unshift(make(0, author, body));
    live("fresh", ++top);
  };
  window.phoneFeed = (what, ...rest) => {
    const mine = all.find((p) => p.author === 1);
    if (what === "answer") mine.answers.push(make(0, 3, rest[0], "", 0, 0, mine.id));
    if (["follow", "asks", "allowed", "heart"].includes(what)) {
      if (what === "asks") waiting = [...new Set([...waiting, 3])];
      if (what === "allowed") followers(rest[0]).push(1);
      return live(what, rest[0] || 3, ...card(rest[0] || 3));
    }
    live(what, mine.id, ...card(3), ...rest);
  };
  return {
    list: (before, uid) => [...pageOf(uid === "follows" ? all.filter((p) => p.author === 1 || followers(p.author).includes(1)) : uid ? all.filter((p) => p.author === uid && !far(uid)) : all.filter((p) => !away.has(p.author) && !far(p.author)), before, "id"), top, !!staff],
    leave: () => true,
    thread: (n, after) => {
      const p = find(n);
      const root = p?.root ? find(p.root) : p;
      return root ? [row(root), (root.answers || []).filter((a) => a.id > (after || 0)).map(row), false, !!staff] : [false, "post_gone"];
    },
    post: (text, names, to, audience) => {
      const above = to && find(to);
      const root = above ? (above.root ? find(above.root) : above) : null;
      const p = make(0, 1, text.trim(), (names || []).map((name) => `${name} 900 1200`).join(","), 0, 0, root?.id || 0, above?.root ? above.author : 0);
      p.audience = root ? 0 : audience || 0;
      if (root) (root.answers ||= []).push(p);
      else all.unshift(p), (top += 1);
      return row(p);
    },
    mark: (n, kind, on) => {
      const p = find(n);
      p.own = on ? p.own | kind : p.own & ~kind;
      p[kind === 1 ? "likes" : "reposts"] += on ? 1 : -1;
      return kind === 2 && on ? 2 : 1;
    },
    drop: (n) => {
      const i = all.findIndex((p) => p.id === n);
      if (i >= 0) all.splice(i, 1);
      else for (const p of all) if (p.answers) p.answers = p.answers.filter((a) => a.id !== n);
      return true;
    },
    report: () => true,
    who: (uid) => [uid, ...card(uid), about[uid] || false, all.filter((p) => p.author === uid).length, away.has(uid), false, every().reduce((sum, p) => sum + (p.author === uid ? p.likes : 0), 0), followers(uid).length, of(uid).length, followers(uid).includes(1), followers(1).includes(uid) && uid !== 1, secret.has(uid), asked.has(uid), uid === 1 && secret.has(1) ? waiting.length : 0],
    private: (on) => (on ? secret.add(1) : (secret.delete(1), followers(1).push(...waiting), (waiting = [])), true),
    asks: () => [waiting.map((uid) => [uid, ...card(uid)]), false],
    allow: (uid, yes) => ((waiting = waiting.filter((v) => v !== uid)), yes && followers(1).push(uid), true),
    remove: (uid) => ((fans[1] = followers(1).filter((v) => v !== uid)), close.delete(uid), true),
    close: () => [...close].map((uid) => [uid, ...card(uid)]),
    setClose: (uid, on) => (on ? close.add(uid) : close.delete(uid), true),
    follow: (uid, on) => (on && far(uid) ? (asked.add(uid), 2) : (asked.delete(uid), true) && (fans[uid] = followers(uid).filter((who) => who !== 1).concat(on ? [1] : [])) && true),
    people: (uid, side) => [(side ? followers(uid) : of(uid)).map((who) => [who, ...card(who), followers(who).includes(1)]), false],
    hide: (uid, on) => (on ? (away.add(uid), (fans[uid] = followers(uid).filter((who) => who !== 1))) : away.delete(uid), true),
    away: () => [...away].map((uid) => [uid, ...card(uid)]),
    story: {
      bar: () => Object.keys(tales).map(Number).filter((uid) => tales[uid].length && !away.has(uid)).map((uid) => [uid, ...card(uid), uid !== 1 && tales[uid].some((one) => !one[7]), tales[uid].some((one) => one[1] === 2)]).sort((a, b) => (b[0] === 1) - (a[0] === 1) || b[3] - a[3]),
      list: (uid) => tales[uid] || [],
      post: (name, text, paper, place, audience, tune, start, clip) => {
        const known = { mock0000001: pick("ไฟท้ายสุดสะพาน", "Tail lights on the bridge"), mock0000003: "Neon Hours" };
        const one = [id(0), audience, name ? `${name} 900 1200` : "", text, paper, place, tune ? [tune, known[tune] || "Song", "Artist", start, [10, 15, 30][clip - 1]] : false, false, false, 0, 0];
        (tales[1] ||= []).push(one);
        return one;
      },
      see: (n) => ((byTale(n)[7] = true), true),
      heart: (n, on) => ((byTale(n)[8] = on), true),
      seen: () => [[[2, ...card(2), true], [3, ...card(3), false], [5, ...card(5), true]], false],
      drop: (n) => ((tales[1] = tales[1].filter((one) => one[0] !== n)), true),
      report: () => true,
    },
  };
}
