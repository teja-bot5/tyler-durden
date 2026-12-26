/* What the page needs from a real phone: a place to keep messages, and a tap on the shoulder later. */
const C = window.Capacitor;
export const NATIVE = !!(C && C.isNativePlatform && C.isNativePlatform()),
  APP = NATIVE || /[?&]app\b/.test(location.search);
let db;
const base = () =>
  (db =
    db ||
    new Promise((ok, no) => {
      const r = indexedDB.open('tyler', 1);
      r.onupgradeneeded = () => {
        r.result.createObjectStore('bars', { keyPath: 'id' });
        r.result.createObjectStore('kv');
      };
      r.onsuccess = () => ok(r.result);
      r.onerror = () => no(r.error);
    }));
const run = async (s, how, f) => {
  const d = await base();
  return new Promise((ok, no) => {
    const t = d.transaction(s, how),
      q = f(t.objectStore(s));
    t.oncomplete = () => ok(q.result);
    t.onerror = t.onabort = () => no(t.error);
  });
};
export const bars = () => run('bars', 'readonly', (s) => s.getAll()),
  keep = (r) => run('bars', 'readwrite', (s) => s.put(r)),
  lose = (id) => run('bars', 'readwrite', (s) => s.delete(id));
export const get = (k) => run('kv', 'readonly', (s) => s.get(k)),
  set = (k, v) => run('kv', 'readwrite', (s) => s.put(v, k));
const LN = NATIVE ? C.registerPlugin('LocalNotifications') : null,
  AP = NATIVE ? C.registerPlugin('App') : null;
export async function ask() {
  if (!LN) return true;
  try {
    let p = await LN.checkPermissions();
    if (p.display !== 'granted') p = await LN.requestPermissions();
    return p.display === 'granted';
  } catch (e) {
    return false;
  }
}
/* the phone always holds exactly the list we have: clear what is waiting, then set it again */
let job = Promise.resolve();
export function wake(list) {
  if (LN)
    job = job
      .then(async () => {
        const p = await LN.getPending();
        if (p.notifications.length) await LN.cancel({ notifications: p.notifications.map((n) => ({ id: n.id })) });
        if (list.length)
          await LN.schedule({
            notifications: list.map((n) => ({
              id: n.id,
              title: n.title,
              body: n.body,
              channelId: 'back',
              smallIcon: 'ic_stat_tyler',
              iconColor: '#2456FF',
              schedule: { at: new Date(n.at), allowWhileIdle: true },
              extra: { id: n.id },
            })),
          });
      })
      .catch((e) => console.warn('wake', e && e.message));
  return job;
}
export const hush = (id) => {
  if (LN)
    LN.getDeliveredNotifications()
      .then((d) => {
        const n = d.notifications.filter((n) => n.id === id);
        if (n.length) return LN.removeDeliveredNotifications({ notifications: n });
      })
      .catch(() => {});
};
export async function wire({ tap, back }) {
  if (!NATIVE) return;
  AP.addListener('backButton', () => {
    if (back() === false) AP.minimizeApp();
  });
  LN.addListener('localNotificationActionPerformed', (e) => tap(e.notification.id));
  try {
    await LN.createChannel({
      id: 'back',
      name: 'He’s back',
      description: 'When something you left comes back to you',
      importance: 4,
      visibility: 0,
      vibration: true,
    });
  } catch (e) {}
  if (navigator.storage && navigator.storage.persist) navigator.storage.persist().catch(() => {});
}
