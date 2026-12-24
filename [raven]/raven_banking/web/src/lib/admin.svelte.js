import { call } from "./bank.svelte.js";
import { controls, fresh } from "./staff.js";

export const admin = $state(fresh());

export const { begin, type, find, choose, aim, enter, older, freeze } = controls(admin, call);
