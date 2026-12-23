import { test } from "node:test";
import assert from "node:assert/strict";
import { createPeople } from "../src/people.js";

const person = (id, name, more) => ({ id, name, own: false, talking: false, ...more });
const ids = (view) => view.rows.map((one) => one.id);

test("the own name comes first and the others by name", () => {
  const people = createPeople();
  people.set([person(1, "Zed"), person(2, "ann"), person(3, "Bob", { own: true }), person(4, "Ann")]);
  assert.deepEqual(ids(people.view({ places: 12 })), [3, 2, 4, 1]);
});

test("someone who talks gets the place of the last quiet one and the order stays", () => {
  const people = createPeople();
  people.set(["A", "B", "C", "D", "E"].map((name, i) => person(i + 1, name)));
  assert.deepEqual(ids(people.view({ places: 3 })), [1, 2, 3]);
  people.talk(5, true);
  const view = people.view({ places: 3 });
  assert.deepEqual([ids(view), view.more, view.count], [[1, 2, 5], 2, 5]);
  people.talk(3, true);
  people.talk(4, true);
  assert.deepEqual(ids(people.view({ places: 3 })), [3, 4, 5]);
  people.talk(1, true);
  people.talk(2, true);
  assert.deepEqual(ids(people.view({ places: 3 })), [1, 2, 3]);
});

test("only those who talk", () => {
  const people = createPeople();
  people.set([person(1, "A"), person(2, "B", { talking: true })]);
  const view = people.view({ places: 3, onlyTalking: true });
  assert.deepEqual([ids(view), view.more, view.count], [[2], 0, 2]);
});

test("a change adds, renames and takes away", () => {
  const people = createPeople();
  people.set([person(1, "A"), person(2, "B")]);
  people.change([person(3, "C"), person(2, "0")], [1]);
  assert.deepEqual(ids(people.view({ places: 3 })), [2, 3]);
  people.talk(99, true);
  assert.equal(people.view({ places: 3 }).count, 2);
});
