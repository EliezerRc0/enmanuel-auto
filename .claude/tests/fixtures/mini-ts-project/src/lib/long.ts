// A long file used to exercise the long-file signal in collect-evidence.
// It is intentionally verbose to exceed the default threshold when one is set low.

// TODO: remove this verbose comment before merging.
// HACK: this module exists only to exercise the long-file signal in tests.
export function helper1() {
  const a = 1;
  const b = 2;
  return a + b;
}

export function helper2() {
  const c = 3;
  const d = 4;
  return c + d;
}

export function helper3() {
  const e = 5;
  const f = 6;
  return e + f;
}

console.log("helper3 ran");

export function helper4() {
  const g = 7;
  const h = 8;
  return g + h;
}

export function helper5(x: any): any {
  return x as any;
}
