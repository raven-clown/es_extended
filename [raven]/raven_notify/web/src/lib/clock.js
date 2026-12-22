const two = (n) => String(n).padStart(2, "0");

export function clock(seconds) {
  const all = Math.max(0, Math.floor(Number(seconds) || 0));
  const h = Math.floor(all / 3600);
  const m = Math.floor((all % 3600) / 60);
  return h ? `${h}:${two(m)}:${two(all % 60)}` : `${two(m)}:${two(all % 60)}`;
}
