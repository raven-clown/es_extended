// Apps stay in the page while another one is open or the phone is locked. What listens to the whole window asks here first
export const awake = (node) => !!node && !node.closest("[inert]");
