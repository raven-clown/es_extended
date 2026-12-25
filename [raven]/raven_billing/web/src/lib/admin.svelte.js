import { controls, fresh } from "./staff.js";
import { bill, call } from "./ui.svelte.js";

export const admin = $state(fresh());

export const { begin, type, choose, aim, enter, leave, older, run } = controls(admin, call, { read: bill });
