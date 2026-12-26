// Only for `npm run dev`: what the server would answer to the pages with history, rankings and people

const DAY = 86400;
const now = () => Math.floor(Date.now() / 1000);

export function library({ gangs, names, long, has, pick }) {
  const none = has("empty");
  const at = (i) => names[i % names.length];
  const who = (i) => (long && i % 4 === 0 ? long : at(i));
  const sides = Object.fromEntries(gangs.map((gang) => [gang.id, gang]));
  const gangOf = (i) => (i % 9 === 8 ? 0 : (i % 7) + 1);
  const seed = (i, k, most) => ((i * 7919 + k * 104729 + 13) % 997) % most;

  const people = (count) =>
    Array.from({ length: count }, (_, i) => {
      const matches = 44 - ((i * 3) % 31);
      const wins = Math.round(matches * (0.72 - i * 0.012));
      return {
        number: i + 1, name: who(i), gang: gangOf(i), matches, wins: Math.max(1, wins), losses: matches - Math.max(1, wins), kills: Math.round(214 - i * 5.3), deaths: 88 + seed(i, 1, 60), assists: 40 + seed(i, 2, 50), revives: seed(i, 3, 34), mvps: Math.max(0, 9 - (i >> 1)),
        points: 96 - i * 2, more: i === 1 ? 12 : i === 4 ? -5 : undefined, weapon: i === 5 ? "WEAPON_CROWBAR_OLD" : 1 + (i % 7), value: undefined,
      };
    });

  const past = (i, own) => {
    const a = own ? gangs[0] : gangs[i % 7];
    const b = gangs[(own ? 1 : 0) + ((i * 3 + 1) % 6)];
    const won = seed(i, 4, 10) < 7;
    const other = seed(i, 5, 3);
    return { code: `${"K7R4M9Z2T5"[i % 10]}${"7XQWD"[i % 5]}${"M9A3K"[(i * 2) % 5]}${10 + i}`, mode: 1, arena: i === 6 ? "Old quarry" : 1 + (i % 5), size: 5 + (i % 3) * 5, a, b: a === b ? gangs[(i + 2) % 7] : b, scoreA: won ? 3 : other, scoreB: won ? other : 3, winner: won ? 1 : 2, ended: now() - 1800 - i * DAY * 0.45, side: 1, id: 900 - i };
  };

  function match(code) {
    const list = Array.from({ length: 60 }, (_, i) => past(i, has("own")));
    const found = list.find((row) => row.code === code) ?? list[0];
    const size = has("walkover") ? 1 : found.size;
    const rounds = Array.from({ length: found.scoreA + found.scoreB }, (_, i) => [i === found.scoreA + found.scoreB - 1 ? found.winner : i % 2 ? (found.scoreB > (i >> 1) ? 2 : 1) : 1, 1 + (i % 3), 62 + seed(i, 6, 190)]);
    return {
      match: { ...found, code: code ?? found.code }, need: 3, walkover: has("walkover"), rounds: has("walkover") ? [] : rounds, ranked: true, pointsA: found.winner === 1 ? 3 : 0, pointsB: found.winner === 2 ? 3 : 0, story: true, storyA: 1, storyB: 0, creator: "Vale Orin",
      people: Array.from({ length: size * 2 }, (_, i) => ({ number: i + 1, side: i < size ? 1 : 2, name: who(i < size ? i : 30 + i), kills: Math.max(0, 8 - (i % size)), deaths: 1 + seed(i, 7, 5), assists: seed(i, 8, 5), revives: seed(i, 9, 3), mvp: i === 0, arms: [[1 + (i % 6), 5 - (i % 4)], ...(i % 2 ? [] : [[4, 2]])] })),
      fixes: has("fixed") ? [["Rosa Imani", pick("wrong side was counted in round 3", "นับผิดฝั่งในรอบ 3"), 2, 3, 3, 2, now() - 900]] : [], may: has("council") || undefined,
    };
  }

  function person(number, me) {
    const i = (number || me) - 1;
    const row = people(60)[i % 60];
    const rounds = Math.round(row.matches * 4.3);
    const quiet = none || has("new");
    const line = Array.from({ length: quiet ? 0 : 20 }, (_, k) => {
      const other = gangs[1 + ((k * 3) % 6)];
      const won = seed(k, i + 3, 10) < 6;
      return { code: past(k, true).code, arena: 1 + (k % 5), other: long && k === 0 ? gangs[1] : other, won: won ? 1 : 2, scoreA: won ? 3 : seed(k, 2, 3), scoreB: won ? seed(k, 3, 3) : 3, kills: 1 + seed(k, 4, 9), deaths: 1 + seed(k, 5, 4), assists: seed(k, 6, 5), damage: 400 + seed(k, 7, 990), mvp: k % 6 === 0, ended: now() - 3000 - k * DAY * 1.1, arms: [[1 + (k % 5), 4], [4, 2], [6, 1]].slice(0, 1 + (k % 3)) };
    });
    return {
      number: row.number, name: row.name, gang: sides[row.gang] ?? false, sum: quiet ? Array(15).fill(0) : [row.matches, row.wins, row.losses, row.kills, row.deaths, row.assists, row.revives, 24, 30480 - i * 400, rounds, 31, 6, row.mvps, row.points, 4],
      added: row.more ?? 0, more: has("extra") ? [[pick("Crates won", "กล่องที่ชิงได้"), 17], [pick("Laps", "รอบสนาม"), 4]] : [], averages: quiet ? Array(6).fill(0) : [1.31, 187, 0.44, 0.12, 0.28, 0.19], all: none ? Array(6).fill(0) : [0.86, 142, 0.4, 0.09, 0.31, 0.1], people: none ? 0 : 214,
      place: quiet ? false : [row.number, 214], streak: quiet ? [0, 0] : [4, 1], line,
      arms: quiet ? [] : [[4, 96, 118, 13800, 21, 0], [1, 48, 74, 7100, 30, 0], [2, 31, 52, 4900, 52, 0], [6, 17, 40, 2300, 9, 0], [has("guns") ? 15 : 3, 12, 31, 1500, 4, has("guns") ? 5 : 0], ["WEAPON_CROWBAR_OLD", 6, 12, 600, 2, 0], [0, 4, 21, 280, 0, 0]].map(([weapon, kills, played, damage, deaths, heads]) => ({ weapon, kills, rounds: played, damage, deaths, heads })),
      foes: quiet ? { killed: false, by: false, round: false, weapon: false } : { killed: [33, who(32), 17], by: [41, at(40), 14], round: [4, 4, now() - 5 * DAY], weapon: [2, 52] },
    };
  }

  const WEAPONS = [[2, 1204, 88], [4, 961, 61], [1, 743, 90], [3, 512, 47], [6, 410, 52], [5, 266, 30], [0, 119, 74], ["WEAPON_CROWBAR_OLD", 61, 9], [7, 33, 12], [11, 21, 8], [12, 9, 5]];
  const ANSWER = {
    history([scope, text, after], me) {
      const all = none || text === "nobody" ? [] : Array.from({ length: 34 }, (_, i) => past(i, scope > 1));
      const rows = text ? all.filter((row) => `${row.code} ${row.a.name} ${row.b.name}`.toLowerCase().includes(text.toLowerCase())) : all;
      const from = after ? rows.findIndex((row) => row.id === after[1]) + 1 : 0;
      const wins = Math.round(rows.length * 0.7);
      return { scope, rows: rows.slice(from, from + 20), more: rows.length > from + 20, next: Boolean(after), ...(after ? {} : { matches: scope > 1 ? rows.length : 4120 * (rows.length > 0), wins, losses: rows.length - wins }), me };
    },
    match: ([code]) => match(code),
    gangs: ([[period]]) => ({ rows: none ? [] : [3, 1, 2, 4, 5, 6, 7].slice(0, has("few") ? 2 : 7).map((gang, i) => ({ gang, matches: 21 - i * 2, wins: 17 - i * 2, losses: 4, points: Math.round((51 - i * 7) * (1 + period * 0.3)) })), gangs: sides }),
    players([[, , , sort]]) {
      const by = [(row) => row.points + (row.more ?? 0), (row) => (row.kills + row.assists) / row.deaths, (row) => row.kills, (row) => row.wins / row.matches, (row) => row.revives, (row) => row.mvps][sort - 1] ?? ((row) => row.value);
      const rows = people(none ? 0 : has("few") ? 3 : 60).map((row) => (typeof sort === "string" ? { ...row, value: 400 - row.number * 6, more: undefined } : row));
      return { rows: rows.sort((a, b) => by(b) - by(a)), gangs: sides, least: 5 };
    },
    weapons: ([[period]]) => ({ rows: none ? [] : WEAPONS.map(([code, kills, count]) => [code, Math.round(kills * period * 0.5), count]), kills: WEAPONS.reduce((sum, row) => sum + Math.round(row[1] * period * 0.5), 0) }),
    weapon: ([, code, scope]) => ({ weapon: code, scope, gangs: sides, rows: people(scope === 2 ? 60 : 24).filter((row) => scope !== 2 || row.gang === 1).map((row, i) => ({ number: row.number, name: row.name, gang: row.gang, kills: Math.max(1, 96 - i * 9 - (Number(code) || 0)), all: row.kills, rounds: 118 - i * 3, deaths: 21 + i })) }),
    person: ([number], me) => person(number, me),
  };

  return (kind, args, me) => ({ ...ANSWER[kind](args, me), names: { WEAPON_CROWBAR_OLD: "Old crowbar" } });
}

// Two people walk, the best one brings the others down
export const moment = (place, others, round) => ({ who: place, round, span: 7200, length: 11200, clutch: true, deeds: others.map((other, i) => [2500 + i * (7200 / Math.max(1, others.length - 1)), i === 1 && others.length > 3 ? 2 : 1, other, 4]) });
