export class EventBus {
  constructor() { this.events = new Map(); }
  on(name, listener) {
    if (!this.events.has(name)) this.events.set(name, new Set());
    this.events.get(name).add(listener);
    return () => this.events.get(name)?.delete(listener);
  }
  emit(name, detail) { this.events.get(name)?.forEach(listener => listener(detail)); }
}
export const bus = new EventBus();
