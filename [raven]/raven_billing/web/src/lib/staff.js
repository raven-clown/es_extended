import { merge, payable, owed } from "./rules.js";

const list = (value) => (Array.isArray(value) ? value : []);

export const fresh = () => ({ text: "", rows: [], more: false, ready: false, shown: "", error: null, chosen: null, record: null, looking: false, view: "open", bill: null, busy: false });

export function controls(admin, call, { typing = 300, resting = 220, read = (row) => row } = {}) {
  let typed = 0;
  let aimed = 0;
  let finds = 0;
  let looks = 0;
  let finding = null;
  let asked = null;
  let paging = false;

  // last is where the next page begins. The one bill the answer is about can be further down, the ones in between are still to come
  function recordOf(answer) {
    const over = list(answer.over).map(read);
    return { person: answer.person, open: list(answer.bills).map(read), over: answer.one ? merge(over, [read(answer.one)]) : over, last: over.at(-1)?.id ?? 0, more: answer.more === true };
  }

  function begin() {
    clearTimeout(typed);
    clearTimeout(aimed);
    finds += 1;
    looks += 1;
    asked = null;
    Object.assign(admin, fresh());
  }

  function type(text) {
    admin.text = text;
    clearTimeout(typed);
    typed = setTimeout(find, text.trim() ? typing : 0);
  }

  // Only the last thing that was typed counts, and one question is on its way at a time
  async function find() {
    clearTimeout(typed);
    const mine = ++finds;
    while (finding) await finding;
    if (mine !== finds) return false;
    const text = admin.text.trim();
    if (!text) {
      Object.assign(admin, { rows: [], more: false, shown: "", ready: false, error: null });
      return false;
    }
    finding = call("staffFind", { text });
    const answer = await finding;
    finding = null;
    if (mine !== finds) return false;
    admin.error = answer?.ok ? null : (answer?.text ?? null);
    if (!answer?.ok) return false;
    Object.assign(admin, { rows: list(answer.rows), more: answer.more === true, shown: text, ready: true });
    return true;
  }

  // The row in the list says the same as the record next to it
  function put(record) {
    const row = admin.rows.find((entry) => entry.identifier === record.person.identifier);
    if (!row) return;
    const open = record.open.filter(payable);
    row.count = open.length;
    row.owed = open.reduce((sum, bill) => sum + owed(bill), 0);
    row.id = record.person.id;
  }

  async function choose(identifier) {
    clearTimeout(aimed);
    admin.chosen = identifier;
    if (asked === identifier) return;
    const mine = ++looks;
    asked = null;
    admin.looking = admin.record?.person.identifier !== identifier;
    if (!admin.looking) return;
    asked = identifier;
    const wanted = admin.rows.find((row) => row.identifier === identifier)?.bill ?? null;
    const answer = await call("staffLook", { identifier, bill: wanted });
    if (mine !== looks) return;
    asked = null;
    admin.looking = false;
    if (!answer?.ok || !answer.person) {
      admin.error = answer?.text ?? null;
      admin.chosen = admin.record?.person.identifier ?? null;
      return;
    }
    admin.error = null;
    const record = recordOf(answer);
    const has = (rows) => rows.some((bill) => bill.id === wanted);
    admin.view = !has(record.open) && has(record.over) ? "over" : "open";
    admin.bill = has(record.open) || has(record.over) ? wanted : null;
    admin.record = record;
    put(record);
  }

  function aim(identifier) {
    clearTimeout(aimed);
    admin.chosen = identifier;
    aimed = setTimeout(() => choose(identifier), resting);
  }

  async function enter() {
    if (admin.text.trim() !== admin.shown && !(await find())) return;
    const row = admin.rows.find((entry) => entry.identifier === admin.chosen) ?? admin.rows[0];
    if (row) await choose(row.identifier);
  }

  function leave() {
    clearTimeout(aimed);
    looks += 1;
    asked = null;
    Object.assign(admin, { chosen: null, record: null, looking: false, bill: null });
  }

  async function older() {
    const record = admin.record;
    if (paging || !record?.more || admin.busy) return;
    paging = true;
    const answer = await call("staffOlder", { identifier: record.person.identifier, before: record.last });
    paging = false;
    if (!answer?.ok || admin.record !== record) return;
    const rows = list(answer.rows).map(read);
    record.over = merge(record.over, rows);
    record.last = rows.at(-1)?.id ?? record.last;
    record.more = answer.more === true;
  }

  // Answers { ok, value, text, waits }. What comes back shows the person as they are now
  async function run(name, body) {
    if (admin.busy) return { ok: false };
    admin.busy = true;
    const answer = (await call(name, body)) ?? { ok: false };
    admin.busy = false;
    const record = admin.record;
    if (!answer.ok || !record || answer.person?.identifier !== record.person.identifier) return answer;
    const next = recordOf(answer);
    // Pages that were read already stay
    if (record.last && record.last < next.last) Object.assign(next, { last: record.last, more: record.more });
    next.over = merge(record.over, next.over);
    Object.assign(record, next);
    if (!record.open.some((bill) => bill.id === admin.bill)) admin.bill = null;
    put(record);
    return answer;
  }

  return { begin, type, find, choose, aim, enter, leave, older, run };
}
