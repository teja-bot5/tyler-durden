/* Listens to a finished recording and gives back its words, with the moment each one was said.
   Runs in its own thread, on this device. The engine is Cactus needle and the models are Shruti (see ear/NOTICE.txt). */
'use strict';
importScripts('ear/needle.js'); /* global createNeedle */
let M;
const bytes = async (u) => {
  const r = await fetch(u);
  if (!r.ok) throw new Error(u + ' ' + r.status);
  return new Uint8Array(await r.arrayBuffer());
};
const put = (b) => {
  const p = M._malloc(Math.max(4, b.length));
  if (!p) throw new Error('out of memory');
  M.HEAPU8.set(b, p);
  return p;
};
const why = () => M.UTF8ToString(M._needle_last_error()) || 'the engine failed';
async function load(model) {
  const [w, m] = await Promise.all([bytes('ear/needle.wasm'), bytes('ear/' + model + '.cact')]);
  M = await createNeedle({ wasmBinary: w.buffer, print() {}, printErr() {} });
  const p = put(m),
    rc = M._needle_load(p, BigInt(m.length));
  M._free(p);
  if (rc < 0) throw new Error(why());
}
function hear(pcm, lang) {
  const p = put(new Uint8Array(pcm.buffer, pcm.byteOffset, pcm.length * 4)),
    l = lang ? put(new TextEncoder().encode(lang + '\0')) : 0,
    cap = Math.ceil(pcm.length / 16000) * 8192 + 65536,
    o = M._malloc(cap);
  try {
    if (M._needle_transcribe(p, pcm.length, l, 0, 1, o, cap) < 0) throw new Error(why());
    return JSON.parse(M.UTF8ToString(o));
  } finally {
    M._free(o);
    M._free(p);
    if (l) M._free(l);
  }
}
let ready;
self.onmessage = async ({ data: d }) => {
  try {
    await (ready = ready || load(d.model));
    const t = performance.now(),
      r = hear(d.pcm, d.lang);
    self.postMessage({ id: d.id, r, ms: performance.now() - t });
  } catch (e) {
    self.postMessage({ id: d.id, error: String((e && e.message) || e) });
  }
};
