// The camera while it has the whole screen. The app in the phone turns it on, everything else is in components/camera/Lens.svelte
// run is another one each time, so a quick second start does not get what the first one was set to
export const lens = $state({ on: false, run: 0 });
