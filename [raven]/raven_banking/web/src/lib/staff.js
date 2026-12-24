const list = (value) => (Array.isArray(value) ? value : []);

export const fresh = () => ({ text: "", rows: [], more: false, ready: false, shown: null, error: null, chosen: null, record: null, looking: false, view: "history", busy: false, line: null });

export function recordOf(answer) {
  const rows = list(answer.rows);
  return {
    account: answer.account,
    people: { rows: list(answer.people), grades: list(answer.grades), ready: true, error: null },
    events: { rows: list(answer.log), ready: true, error: null },
    book: {
      rows, more: answer.more === true, days: answer.days ?? null, count: answer.count ?? 0, today: answer.today ?? 0,
      balance: rows.length ? (rows[0].after ?? null) : (answer.account.balance ?? null), ready: true, error: null, loading: false,
    },
  };
}

const bad = (answer) => (answer?.text ? { bad: true, text: answer.text } : null);

export function controls(admin, call, { typing = 300, resting = 220 } = {}) {
  let typed = 0;
  let aimed = 0;
  let finds = 0;
  let looks = 0;
  let finding = null;
  let asked = null;

  function begin() {
    clearTimeout(typed);
    clearTimeout(aimed);
    looks += 1;
    asked = null;
    Object.assign(admin, fresh());
    return find();
  }

  function type(text) {
    admin.text = text;
    clearTimeout(typed);
    typed = setTimeout(find, text.trim() ? typing : 0);
  }

  async function find() {
    clearTimeout(typed);
    const mine = ++finds;
    while (finding) await finding;
    if (mine !== finds) return false;
    const text = admin.text.trim();
    finding = call("adminFind", { text });
    const answer = await finding;
    finding = null;
    if (mine !== finds) return false;
    admin.error = answer?.ok ? null : (answer?.text ?? null);
    if (!answer?.ok) return false;
    Object.assign(admin, { rows: list(answer.rows), more: answer.more === true, shown: text, ready: true });
    return true;
  }

  function put(account) {
    const at = admin.rows.findIndex((row) => row.number === account.number);
    if (at >= 0) admin.rows[at] = account;
  }

  async function choose(number) {
    clearTimeout(aimed);
    admin.chosen = number;
    if (asked === number) return;
    const mine = ++looks;
    asked = null;
    admin.line = null;
    admin.looking = admin.record?.account.number !== number;
    if (!admin.looking) return;
    asked = number;
    const answer = await call("adminLook", { number });
    if (mine !== looks) return;
    asked = null;
    admin.looking = false;
    if (!answer?.ok) {
      admin.line = bad(answer);
      admin.chosen = admin.record?.account.number ?? null;
      return;
    }
    admin.record = recordOf(answer);
    put(answer.account);
  }

  function aim(number) {
    clearTimeout(aimed);
    admin.chosen = number;
    aimed = setTimeout(() => choose(number), resting);
  }

  async function enter() {
    if (admin.text.trim() !== admin.shown && !(await find())) return;
    const row = admin.rows.find((entry) => entry.number === admin.chosen) ?? admin.rows[0];
    if (row) await choose(row.number);
  }

  async function older() {
    const book = admin.record?.book;
    if (!book || book.loading || !book.more) return;
    book.loading = true;
    const answer = await call("adminHistory", { number: admin.record.account.number, before: book.rows.at(-1)?.id });
    book.loading = false;
    if (admin.record?.book === book) admin.line = bad(answer);
    if (!answer?.ok) return;
    book.rows = [...book.rows, ...list(answer.rows)];
    book.more = answer.more === true;
  }

  async function freeze(reason) {
    const record = admin.record;
    if (admin.busy || !record) return null;
    admin.busy = true;
    const answer = await call("adminFreeze", { number: record.account.number, reason: reason ?? undefined });
    admin.busy = false;
    if (!answer?.ok) return bad(answer);
    record.account = answer.account ?? { ...record.account, frozen: reason ?? undefined, since: reason ? Math.floor(Date.now() / 1000) : undefined };
    put(record.account);
    if (answer.log) record.events.rows = list(answer.log);
    return null;
  }

  return { begin, type, find, choose, aim, enter, older, freeze };
}
