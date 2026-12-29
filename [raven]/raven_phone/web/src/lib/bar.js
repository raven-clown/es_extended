// Where the filling of a bar stands in its track, from 0 to 1. It moves instead of being stretched, so its end stays round
export function filled(part) {
  return `translateX(${Math.min(1, Math.max(0, part || 0)) * 100 - 100}%)`;
}
