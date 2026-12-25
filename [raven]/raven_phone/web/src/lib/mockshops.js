// Shops of players in the browser. ?around puts two next to the player, ?most= how many of the own there can be, ?own= how many there are already
export function shopsOf({ thai, push, q }) {
  const most = Number(q.get("most") ?? 1);
  let id = 0;
  const row = (name, account, price, hours) => [++id, name, account, price, hours * 3600];
  let mine = Array.from({ length: Number(q.get("own") || 0) }, (_, i) => row(thai ? ["ส้มตำป้าแดง", "น้ำผลไม้ปั่นริมหาด"][i % 2] : ["Fruit stand", "Smoothies at the beach"][i % 2], "1004827153", i % 2 ? false : 60, [5.2, 0.4][i % 2]));
  const set = (n, change) => {
    if (!mine.some((s) => s[0] === n)) return [false, "shop_gone"];
    mine = mine.map((s) => (s[0] === n ? change(s) : s));
    return mine.find((s) => s[0] === n);
  };
  const close = [[81, thai ? "ไก่ทอดหาดใหญ่" : "Fried chicken", 85], [82, thai ? "รับดูดวง" : "Fortune teller", false]];
  if (q.has("crowd")) for (let i = 0; i < 6; i++) close.push([90 + i, `${thai ? "แผงตลาดนัด" : "Market stall"} ${i + 1}`, 20 + i * 15]);
  return {
    answers: {
      mine: () => [most, [1, 3, 6, 12, 24], mine],
      put: (x, y, z, name, account, price, hours) => (q.has("close") ? [false, "shop_close"] : (mine.push(row(name, account, price, hours)), mine.at(-1))),
      change: (n, name, account, price) => set(n, (s) => [n, name, account, price, s[4]]),
      move: (n) => set(n, (s) => s),
      drop: (n) => ((mine = mine.filter((s) => s[0] !== n)), true),
      scan: () => (q.has("around") ? close : []),
    },
    aim: async () => {
      const wait = (ms) => new Promise((done) => setTimeout(done, ms));
      const slow = Number(q.get("aim") || 1);
      push({ action: "close" });
      push({ action: "aim", on: true, ok: false });
      await wait(500 * slow);
      push({ action: "aim", on: true, ok: true });
      await wait(700 * slow);
      push({ action: "aim", on: false, ok: false });
      push({ action: "open", model: "R18 Pro Max" });
      return q.has("nospot") ? {} : { x: 1, y: 2, z: 3 };
    },
  };
}
