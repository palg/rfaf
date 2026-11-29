const KEY = 'rfaf-manager-save-v1';
export const SaveSystem = {
  load() { try { return JSON.parse(localStorage.getItem(KEY)); } catch { return null; } },
  save(state) { localStorage.setItem(KEY, JSON.stringify(state)); },
  clear() { localStorage.removeItem(KEY); }
};
