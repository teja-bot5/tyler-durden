/* From a recording to words: which language, when each word was said, and how to group them for the soap. */
import { roman } from './roman.js';
/* Two listeners, one for each language. Both also know English, so together they cover whatever you speak. */
const EARS = { te: null, hi: null };
let asks = 0,
  rest = 0;
function close(m) {
  const e = EARS[m];
  EARS[m] = null;
  if (!e) return;
  e.work.terminate();
  e.waits.forEach((f) => f({ error: 'stopped' }));
}
export function listenTo(pcm, model) {
  let e = EARS[model];
  if (!e) {
    e = EARS[model] = { work: new Worker('ears.js'), waits: new Map() };
    e.work.onmessage = ({ data }) => {
      const f = e.waits.get(data.id);
      e.waits.delete(data.id);
      if (f) f(data);
      /* a minute of quiet and the models leave the phone's memory */
      clearTimeout(rest);
      rest = setTimeout(() => Object.keys(EARS).forEach((m) => EARS[m] && !EARS[m].waits.size && close(m)), 60000);
    };
    e.work.onerror = (x) => {
      if (x.preventDefault) x.preventDefault();
      close(model);
    };
  }
  clearTimeout(rest);
  return new Promise((ok) => {
    const id = ++asks;
    e.waits.set(id, ok);
    e.work.postMessage({ id, model, pcm });
  });
}
/* how sure a listener is, long words counting for more */
const sure = (r) => {
  let a = 0,
    n = 0;
  for (const q of (r && r.words) || []) {
    a += q.probability * q.word.length;
    n += q.word.length;
  }
  return n ? a / n : 0;
};
/* both listen, and the surer one is right */
export async function whichever(pcm) {
  const L = await Promise.all(Object.keys(EARS).map(async (m) => ({ m, ...(await listenTo(pcm, m)) })));
  const good = L.filter((q) => !q.error);
  if (!good.length) throw new Error(L[0].error);
  good.forEach((q) => (q.sure = sure(q.r)));
  good.sort((a, b) => b.sure - a.sure);
  return { ...good[0], all: good };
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
/* the model leaves the apostrophe out: "didn t" -> "didn't" */
const TAILS = {
  m: /^i$/,
  t: /^(\w+n|ca|wo)$/,
  re: /^(you|we|they|what)$/,
  ll: /^(i|you|we|he|she|they|it)$/,
  ve: /^(i|you|we|they)$/,
  s: /^(it|that|let|he|she|what|who|there|here)$/,
};
function mend(W) {
  const o = [];
  W.forEach((q) => {
    const l = o[o.length - 1];
    if (l && TAILS[q.word] && TAILS[q.word].test(l.word))
      o[o.length - 1] = { ...l, word: l.word + '’' + q.word, end: q.end };
    else o.push(q);
  });
  return o;
}
/* fills in v.said. Gives up quietly when this device can't: the voice is what matters, the words are extra */
export async function transcribe(v, decode) {
  const turn = (v.turn = (v.turn || 0) + 1);
  try {
    await v.ok;
    if (!v.buf) v.buf = await decode(v.youB);
    const len = v.buf.duration,
      got = await whichever(await plain(v.buf));
    if (turn !== v.turn) return false;
    const W = mend(got.r.words || []);
    v.raw = got.r;
    v.took = got.ms;
    v.tongue = got.r.language;
    v.all = got.all.map((q) => [q.m, q.r.language, +q.sure.toFixed(3), q.r.text]);
    /* one word can become two ("office ki"), so its time is shared out */
    v.said = W.length ? W.flatMap((q) => spread(list(q.word), q.start, q.end)) : spread(list(got.r.text || ''), 0, len);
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
