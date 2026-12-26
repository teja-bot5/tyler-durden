/* From a recording to words: which language, when each word was said, and how to group them for the soap. */
import { roman } from './roman.js';
/* name, model file, and the language to force, if any. Every model also knows English. */
export const TONGUE = [
  ['Telugu', 'te', null],
  ['Hindi', 'hi', null],
  ['English', 'te', 'en'],
];
let ears = null,
  earsFor = '',
  asks = 0,
  rest = 0;
const waits = new Map();
function close() {
  if (ears) ears.terminate();
  ears = null;
  waits.forEach((f) => f({ error: 'stopped' }));
  waits.clear();
}
export function listenTo(pcm, k) {
  const [, model, lang] = TONGUE[k];
  if (ears && earsFor !== model) close();
  if (!ears) {
    ears = new Worker('ears.js');
    earsFor = model;
    ears.onmessage = ({ data }) => {
      const f = waits.get(data.id);
      waits.delete(data.id);
      if (f) f(data);
      /* a minute of quiet and the model leaves the phone's memory */
      clearTimeout(rest);
      if (!waits.size) rest = setTimeout(close, 60000);
    };
    ears.onerror = (e) => {
      if (e.preventDefault) e.preventDefault();
      close();
    };
  }
  clearTimeout(rest);
  return new Promise((ok) => {
    const id = ++asks;
    waits.set(id, ok);
    ears.postMessage({ id, model, lang, pcm }, [pcm.buffer]);
  });
}
/* 16 kHz, one channel, loud enough */
async function plain(buf) {
  const O = new OfflineAudioContext(1, Math.max(1, Math.ceil(buf.duration * 16000)), 16000),
    s = O.createBufferSource();
  s.buffer = buf;
  s.connect(O.destination);
  s.start();
  const x = (await O.startRendering()).getChannelData(0).slice();
  let p = 1e-3;
  for (const q of x) if (Math.abs(q) > p) p = Math.abs(q);
  for (let i = 0; i < x.length; i++) x[i] *= 0.9 / p;
  return x;
}
/* share a stretch of time between words */
const spread = (W, a, b) =>
  W.map((w, i) => ({ w, a: a + ((b - a) * i) / W.length, b: a + ((b - a) * (i + 1)) / W.length }));
const list = (t) => roman(t).split(/\s+/).filter(Boolean);
/* fills in v.said. Gives up quietly when this device can't: the voice is what matters, the words are extra */
export async function transcribe(v, k, decode) {
  const turn = (v.turn = (v.turn || 0) + 1);
  try {
    await v.ok;
    if (!v.buf) v.buf = await decode(v.youB);
    const len = v.buf.duration,
      got = await listenTo(await plain(v.buf), k);
    if (turn !== v.turn) return false;
    if (got.error) throw new Error(got.error);
    const W = got.r.words || [];
    v.raw = got.r;
    v.took = got.ms;
    /* one word can become two ("office ki"), so its time is shared out */
    v.said = W.length
      ? W.flatMap((q) => spread(list(q.word ?? q.text ?? ''), q.start, q.end))
      : spread(list(got.r.text || ''), 0, len);
    return true;
  } catch (e) {
    console.warn('words', e && e.message);
    if (turn === v.turn && !v.said) v.said = null;
    return false;
  }
}
/* put right by hand. When the count is the same, every word keeps its own moment */
export function amend(v, text) {
  const W = list(text.trim()),
    old = v.said || [];
  v.turn = (v.turn || 0) + 1;
  v.said =
    W.length === old.length
      ? W.map((w, i) => ({ ...old[i], w }))
      : spread(W, old.length ? old[0].a : 0, old.length ? old[old.length - 1].b : v.env.length / 30);
}
export const saying = (v) => (v && v.said ? v.said.map((q) => q.w).join(' ') : '');
/* up to four short words at a time, and a new cut after a pause */
export function cuts(L) {
  const G = [];
  L.forEach((q) => {
    const g = G[G.length - 1];
    if (!g || g.w.length > 3 || g.w.join('').length + q.w.length > 20 || q.a - g.b > 0.7)
      G.push({ a: q.a, b: q.b, w: [q.w] });
    else {
      g.w.push(q.w);
      g.b = q.b;
    }
  });
  return G;
}
