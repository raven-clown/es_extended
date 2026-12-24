export const has = (mask, bit) => (mask & bit) !== 0;

export function setOf(mask, sets = []) {
  return sets.find((set) => set.rights === mask) ?? null;
}

export function mayGive(account, rights, give = null) {
  let mask = account?.rights ?? 0;
  if (account?.job && give !== null) mask &= give;
  if (account?.role !== "owner") mask &= ~rights.people;
  return mask;
}

export function limitWrong(account, rights, mask, once, day) {
  if (!has(mask, rights.out)) return false;
  return Boolean((account?.once && (!once || once > account.once)) || (account?.day && (!day || day > account.day)));
}

export function startOf(account, rights, give = null) {
  const can = mayGive(account, rights, give);
  const mask = (account?.start ?? 0) & can;
  const out = has(mask, rights.out);
  return { rights: mask, once: (out && account?.once) || 0, day: (out && account?.day) || 0 };
}

export function nameOf(mask, rights, words) {
  if (!mask) return words.none;
  const set = setOf(mask, rights.sets);
  if (set) return set.label;
  const some = rights.list.filter((right) => has(mask, right.bit));
  return some.length === 1 ? some[0].label : words.own;
}
