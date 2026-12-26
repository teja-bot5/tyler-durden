import * as THREE from './three.module.min.js';
import { teja } from './teja.js';
import * as phone from './phone.js';
import { roman } from './roman.js';
import { TONGUE, transcribe, amend, saying, cuts, listenTo } from './words.js';
const $ = (i) => document.getElementById(i),
  app = $('app'),
  calm = matchMedia('(prefers-reduced-motion:reduce)').matches;
const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)),
  mix = (a, b, t) => a + (b - a) * t,
  ease = (t) => t * t * (3 - 2 * t);
class Spring {
  constructor(x, k = 120, d = 16) {
    this.x = this.to = x;
    this.v = 0;
    this.k = k;
    this.d = d;
  }
  step(dt) {
    if (calm) {
      this.x = this.to;
      return this.x;
    }
    for (let i = 0; i < 4; i++) {
      const h = dt / 4;
      this.v += (-this.k * (this.x - this.to) - this.d * this.v) * h;
      this.x += this.v * h;
    }
    return this.x;
  }
  set(x) {
    this.x = this.to = x;
    this.v = 0;
  }
}
/* ---------- sound and touch feedback ---------- */
let AC;
const ac = () => (AC = AC || new (window.AudioContext || webkitAudioContext)());
const SET = { reach: 0, asked: 0, tone: 0, sound: 1, buzz: 1, quiet: 1, lang: 0 };
const buzz = (n) => {
  if (SET.buzz)
    try {
      navigator.vibrate && navigator.vibrate(n);
    } catch (e) {}
};
const thud = (f = 150, g = 0.25, l = 0.16) => {
  if (SET.sound)
    try {
      const c = ac(),
        o = c.createOscillator(),
        a = c.createGain(),
        t = c.currentTime;
      o.frequency.setValueAtTime(f, t);
      o.frequency.exponentialRampToValueAtTime(f * 0.4, t + l);
      a.gain.setValueAtTime(g, t);
      a.gain.exponentialRampToValueAtTime(0.0001, t + l);
      o.connect(a).connect(c.destination);
      o.start();
      o.stop(t + l);
    } catch (e) {}
  buzz(10);
};
let nb;
const rustle = (g = 0.06, f = 4200, l = 0.05) => {
  if (SET.sound)
    try {
      const c = ac();
      if (!nb) {
        nb = c.createBuffer(1, c.sampleRate * 0.3, c.sampleRate);
        const d = nb.getChannelData(0);
        for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
      }
      const s = c.createBufferSource(),
        b = c.createBiquadFilter(),
        a = c.createGain(),
        t = c.currentTime;
      s.buffer = nb;
      b.type = 'bandpass';
      b.frequency.value = f * (0.7 + Math.random() * 0.6);
      a.gain.setValueAtTime(g, t);
      a.gain.exponentialRampToValueAtTime(0.0001, t + l);
      s.connect(b).connect(a).connect(c.destination);
      s.start(t, Math.random() * 0.2);
      s.stop(t + l);
    } catch (e) {}
};
let away = 0;
document.addEventListener('visibilitychange', () => {
  if (document.hidden) {
    leave();
    away = Date.now();
  } else if (away && Date.now() - away > 60000 && mode === 'home' && !$('sheet').classList.contains('on')) comeIn();
  if (AC) document.hidden ? AC.suspend() : AC.resume();
});
/* ---------- soap shape: a rounded bar solved in closed form ---------- */
const A = 1,
  B = 1.4,
  C = 0.4;
function bar(a, b, c, n, m, sx, sy, sz) {
  const g = new THREE.BoxGeometry(2 * a, 2 * b, 2 * c, sx, sy, sz),
    p = g.attributes.position,
    q = g.attributes.normal;
  for (let i = 0; i < p.count; i++) {
    let x = p.getX(i),
      y = p.getY(i),
      z = p.getZ(i);
    const u0 = Math.pow(Math.abs(x / a), n) + Math.pow(Math.abs(y / b), n),
      t = Math.pow(Math.pow(u0, m / n) + Math.pow(Math.abs(z / c), m), -1 / m);
    x *= t;
    y *= t;
    z *= t;
    const u = Math.max(1e-9, Math.pow(Math.abs(x / a), n) + Math.pow(Math.abs(y / b), n)),
      k = Math.pow(u, m / n - 1);
    let X = (k * Math.pow(Math.abs(x / a), n - 1) * Math.sign(x)) / a,
      Y = (k * Math.pow(Math.abs(y / b), n - 1) * Math.sign(y)) / b,
      Z = (Math.pow(Math.abs(z / c), m - 1) * Math.sign(z)) / c,
      l = Math.hypot(X, Y, Z) || 1;
    p.setXYZ(i, x, y, z);
    q.setXYZ(i, X / l, Y / l, Z / l);
  }
  return g;
}
const soapG = bar(A, B, C, 4.2, 2.7, 70, 96, 26),
  paperG = bar(A * 1.035, B * 1.025, C * 1.13, 8, 5, 130, 60, 18);
/* ---------- words pressed into the soap ---------- */
const TW = 512,
  TH = 717,
  tc = document.createElement('canvas');
tc.width = TW;
tc.height = TH;
const tx = tc.getContext('2d', { willReadFrequently: true });
function press(lines) {
  tx.fillStyle = '#000';
  tx.fillRect(0, 0, TW, TH);
  tx.fillStyle = '#fff';
  const F = '800 200px Gab,Te',
    W = TW * 0.76,
    Hh = TH * 0.76,
    gap = 22;
  tx.font = F;
  const cap = tx.measureText('H').actualBoundingBoxAscent;
  let L = lines.map((t) => {
      const m = tx.measureText(t),
        w = m.actualBoundingBoxRight + m.actualBoundingBoxLeft,
        s = Math.min(W / w, 1.5);
      return { t, l: m.actualBoundingBoxLeft, w, s, h: cap * s };
    }),
    sum = L.reduce((a, l) => a + l.h, 0) + gap * (L.length - 1),
    k = Math.min(1.3, (Hh - gap * (L.length - 1)) / (sum - gap * (L.length - 1))),
    tot = L.reduce((a, l) => a + l.h * k, 0) + gap * (L.length - 1),
    y = (TH - tot) / 2;
  L.forEach((l) => {
    const h = l.h * k,
      sx = Math.min(l.s, l.s * Math.max(k, 0.82));
    tx.save();
    tx.translate((TW - l.w * sx) / 2, y + h);
    tx.scale(sx, h / cap);
    tx.font = F;
    tx.fillText(l.t, l.l, 0);
    tx.restore();
    y += h + gap;
  });
  const d = tx.getImageData(0, 0, TW, TH).data;
  let s = new Float32Array(TW * TH);
  for (let i = 0; i < s.length; i++) s[i] = d[i * 4];
  const blur = (r) => {
    const o = new Float32Array(TW * TH),
      n = 2 * r + 1;
    for (let y = 0; y < TH; y++) {
      let v = 0,
        b = y * TW;
      for (let x = -r; x < TW; x++) {
        v += x + r < TW ? s[b + x + r] : 0;
        if (x - r - 1 >= 0) v -= s[b + x - r - 1];
        if (x >= 0) o[b + x] = v / n;
      }
    }
    const q = new Float32Array(TW * TH);
    for (let x = 0; x < TW; x++) {
      let v = 0;
      for (let y = -r; y < TH; y++) {
        v += y + r < TH ? o[(y + r) * TW + x] : 0;
        if (y - r - 1 >= 0) v -= o[(y - r - 1) * TW + x];
        if (y >= 0) q[y * TW + x] = v / n;
      }
    }
    s = q;
  };
  blur(3);
  blur(3);
  const o = new Uint8Array(TW * TH);
  for (let y = 0; y < TH; y++) for (let x = 0; x < TW; x++) o[(TH - 1 - y) * TW + x] = s[y * TW + x];
  const t = new THREE.DataTexture(o, TW, TH, THREE.RedFormat);
  t.magFilter = t.minFilter = THREE.LinearFilter;
  t.unpackAlignment = 1;
  t.needsUpdate = true;
  return t;
}
const NOISE = `float hs(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float ns(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(mix(mix(hs(i),hs(i+vec3(1,0,0)),f.x),mix(hs(i+vec3(0,1,0)),hs(i+vec3(1,1,0)),f.x),f.y),mix(mix(hs(i+vec3(0,0,1)),hs(i+vec3(1,0,1)),f.x),mix(hs(i+vec3(0,1,1)),hs(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fb(vec3 p){return ns(p)*.55+ns(p*2.1+3.)*.3+ns(p*4.3+7.)*.15;}`;
const wave = new Float32Array(40);
function soapMat(hue, texA, seed) {
  const c = new THREE.Color(hue),
    m = new THREE.MeshPhysicalMaterial({
      color: c,
      roughness: 0.36,
      clearcoat: 0.9,
      clearcoatRoughness: 0.12,
      envMapIntensity: 0.95,
    }),
    U = (m.userData = {
      tA: { value: texA },
      tB: { value: texA },
      uM: { value: 0 },
      uTx: { value: 1 },
      uW: { value: 0 },
      wv: { value: wave },
      uT: { value: 0 },
      uR: { value: 0 },
      hue: { value: c },
      seed: { value: seed },
    });
  m.onBeforeCompile = (s) => {
    Object.assign(s.uniforms, U);
    s.vertexShader = s.vertexShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vP,vX,vY;uniform float uT,uR;')
      .replace(
        '#include <begin_vertex>',
        `vec3 transformed=position;float rr=length(position.xy);transformed+=normal*uR*.05*sin(rr*7.-uT*16.)*smoothstep(1.8,.2,rr);vP=position;vX=normalMatrix*vec3(1,0,0);vY=normalMatrix*vec3(0,1,0);`,
      );
    s.fragmentShader = s.fragmentShader
      .replace(
        '#include <common>',
        `#include <common>
varying vec3 vP,vX,vY;uniform sampler2D tA,tB;uniform float uM,uTx,uW,wv[40],seed;uniform vec3 hue;${NOISE}
float ht(vec2 u){float h=mix(texture2D(tA,u).r,texture2D(tB,u).r,uM)*uTx;
 if(uW>.01){vec2 p=(u-.5)*vec2(2.,2.8);float r=(.98-p.y)/1.96*40.;int i=int(clamp(floor(r),0.,39.));float v=wv[i];float y=(fract(r)-.5)*.049,w=v*.66;vec2 q=vec2(max(abs(p.x)-w,0.),y);float d=length(q);if(v>.001&&r>0.&&r<40.)h=max(h,smoothstep(.021,.007,d)*uW);}return h;}`,
      )
      .replace(
        '#include <color_fragment>',
        `#include <color_fragment>
 vec2 uv0=vP.xy/vec2(2.,2.8)+.5;float fc=step(0.,vP.z)*smoothstep(.02,.12,vP.z);float H0=ht(uv0)*fc;
 vec3 mp=vP*vec3(1.1,.75,1.6)+seed;float mw=fb(mp+fb(mp*1.6)*1.7);float vein=smoothstep(.055,.0,abs(mw-.5));diffuseColor.rgb=mix(diffuseColor.rgb,mix(hue,vec3(1.),.55),vein*.42+smoothstep(.52,.75,mw)*.22);diffuseColor.rgb*=mix(1.,.5,H0);`,
      )
      .replace(
        '#include <clearcoat_normal_fragment_maps>',
        `#include <clearcoat_normal_fragment_maps>
 {vec2 e=vec2(1./512.,1./717.)*1.5;float gx=ht(uv0+vec2(e.x,0.))-ht(uv0-vec2(e.x,0.)),gy=ht(uv0+vec2(0.,e.y))-ht(uv0-vec2(0.,e.y));vec3 dn=(gx*normalize(vX)+gy*normalize(vY))*fc*2.1;normal=normalize(normal+dn);clearcoatNormal=normalize(clearcoatNormal+dn*.8);}`,
      )
      .replace(
        '#include <emissivemap_fragment>',
        `#include <emissivemap_fragment>
 {float nv=clamp(dot(normal,normalize(vViewPosition)),0.,1.);totalEmissiveRadiance+=hue*(.10+pow(1.-nv,2.2)*.55)*(1.-H0*.55);}`,
      );
  };
  return m;
}
function label(big, small, hue) {
  const c = document.createElement('canvas');
  c.width = 1024;
  c.height = 1434;
  const x = c.getContext('2d');
  x.fillStyle = '#fff';
  x.fillRect(0, 0, 1024, 1434);
  x.fillStyle = '#0b0b0b';
  x.textAlign = 'center';
  const w = (t, y, W, h, wt) => {
    x.textAlign = 'left';
    x.font = `${wt} 200px Gab`;
    const m = x.measureText(t),
      c = x.measureText('H').actualBoundingBoxAscent,
      s = Math.min(W / (m.actualBoundingBoxRight + m.actualBoundingBoxLeft), (h / c) * 1.12);
    x.save();
    x.translate(512, y + h);
    x.textAlign = 'left';
    x.scale(s, h / c);
    x.fillText(t, -(m.actualBoundingBoxRight - m.actualBoundingBoxLeft) / 2, 0);
    x.restore();
  };
  w(big[0], 300, 660, 430, 800);
  w(big[1], 776, 700, 250, 800);
  w(small, 1088, 560, 34, 500);
  w('From you, for you', 216, 560, 34, 500);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = 8;
  return t;
}
function paperMat(hue, tex, seed) {
  const c = new THREE.Color(hue).lerp(new THREE.Color('#fff'), 0.1),
    m = new THREE.MeshStandardMaterial({ color: c, roughness: 0.5, side: THREE.DoubleSide, envMapIntensity: 0.75 }),
    U = (m.userData = { lb: { value: tex }, L: { value: -9 }, seed: { value: seed } });
  m.onBeforeCompile = (s) => {
    Object.assign(s.uniforms, U);
    s.vertexShader = s.vertexShader
      .replace(
        '#include <common>',
        '#include <common>\nvarying vec3 vP;varying float vTh;uniform float L;vec2 rot(vec2 n,float t){return vec2(n.x*cos(t)+n.y*sin(t),-n.x*sin(t)+n.y*cos(t));}',
      )
      .replace(
        '#include <beginnormal_vertex>',
        'vec3 objectNormal=normal;float sd=position.z<0.?-1.:1.;float dd=max(0.,L-position.x+position.y*.12);float th=dd/(.17+dd*.028);if(dd>0.){vec2 r=rot(vec2(normal.x,normal.z*sd),th);objectNormal.x=r.x;objectNormal.z=r.y*sd;}',
      )
      .replace(
        '#include <begin_vertex>',
        'vec3 transformed=position;vP=position;vTh=dd;if(dd>0.){float r=.17+dd*.028;transformed.x=position.x+dd-r*sin(th);transformed.z=sd*max(abs(position.z),.3)+sd*r*(1.-cos(th));}',
      );
    s.fragmentShader = s.fragmentShader
      .replace(
        '#include <common>',
        `#include <common>
varying vec3 vP;varying float vTh;uniform sampler2D lb;uniform float seed;${NOISE}
vec2 h2(vec2 p){return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*43758.5453);}
vec3 facet(vec2 p){vec2 n=floor(p),f=fract(p);float d1=9.,d2=9.;vec2 id=n;for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 g=vec2(float(i),float(j)),o=h2(n+g),q=g+o-f;float d=dot(q,q);if(d<d1){d2=d1;d1=d;id=n+g;}else if(d<d2)d2=d;}return vec3(h2(id+9.)-.5,sqrt(d2)-sqrt(d1));}
vec4 crumple(vec3 v){vec2 p=v.xy+vec2(v.z*.9,v.z*.4)+seed;p+=(vec2(ns(v*2.3+seed),ns(v*2.3+seed+8.))-.5)*.5;vec3 a=facet(p*vec2(1.5,1.9)),b=facet(p*vec2(3.4,2.7)+4.);return vec4(a.xy*.55+b.xy*.30,a.z,b.z);}`,
      )
      .replace(
        '#include <color_fragment>',
        `if(vTh>0.&&abs(vP.z)<.26)discard;
 #include <color_fragment>
 vec2 u=vP.xy/vec2(2.07,2.87)+.5;if(gl_FrontFacing){if(vP.z>.3)diffuseColor.rgb*=texture2D(lb,u).rgb;}else diffuseColor.rgb=mix(diffuseColor.rgb,vec3(1.),.45);
 vec4 cc=crumple(vP);diffuseColor.rgb*=1.-.07*smoothstep(.05,0.,cc.z);`,
      )
      .replace('#include <normal_fragment_maps>', `{vec4 k=crumple(vP);normal=normalize(normal+vec3(k.xy,0.)*.34);}`);
  };
  return m;
}
/* ---------- stage ---------- */
const R = new THREE.WebGLRenderer({
  canvas: $('gl'),
  antialias: true,
  alpha: true,
  powerPreference: 'high-performance',
});
R.setPixelRatio(Math.min(devicePixelRatio || 1, 2));
R.toneMapping = THREE.ACESFilmicToneMapping;
R.toneMappingExposure = 1.05;
const S = new THREE.Scene(),
  cam = new THREE.PerspectiveCamera(26, 0.46, 0.1, 60);
{
  const e = new THREE.Scene(),
    bx = (w, h, x, y, z, i) => {
      const m = new THREE.Mesh(
        new THREE.PlaneGeometry(w, h),
        new THREE.MeshBasicMaterial({ color: new THREE.Color(i, i, i), side: THREE.DoubleSide }),
      );
      m.position.set(x, y, z);
      m.lookAt(0, 0, 0);
      e.add(m);
    };
  e.add(
    new THREE.Mesh(
      new THREE.SphereGeometry(20),
      new THREE.MeshBasicMaterial({ color: 0x0c0c0e, side: THREE.BackSide }),
    ),
  );
  bx(7, 3, -1, 7, 4, 9);
  bx(1.4, 9, -7, 1, 3, 7);
  bx(1, 8, 7, 0, 1, 5);
  bx(5, 1, 2, -6, 5, 1.6);
  bx(6, 6, 3, 3, -8, 2);
  S.environment = new THREE.PMREMGenerator(R).fromScene(e, 0.025).texture;
}
const key = new THREE.DirectionalLight(0xffffff, 1.7);
key.position.set(-2.5, 4, 5);
S.add(key);
const rim = new THREE.DirectionalLight(0xffffff, 1.4);
rim.position.set(3, 1, -3);
S.add(rim);
const he = teja(S);
let HH = 6,
  BS = 0.78,
  BY = -1.1,
  GX = -0.045,
  GY = -0.045;
/* ---------- bubbles ---------- */
const NB = 420,
  bp = new Float32Array(NB * 3),
  bs = new Float32Array(NB),
  bl = [];
for (let i = 0; i < NB; i++) bl.push({ l: 0, x: 0, y: 0, z: 0, vx: 0, vy: 0, s: 0, m: 1, st: 0 });
const bg = new THREE.BufferGeometry();
bg.setAttribute('position', new THREE.BufferAttribute(bp, 3));
bg.setAttribute('sz', new THREE.BufferAttribute(bs, 1));
const bm = new THREE.ShaderMaterial({
  transparent: true,
  depthWrite: false,
  uniforms: { H: { value: 800 } },
  vertexShader:
    'attribute float sz;uniform float H;varying float s;void main(){vec4 p=modelViewMatrix*vec4(position,1.);s=sz;gl_PointSize=sz*H/-p.z;gl_Position=projectionMatrix*p;}',
  fragmentShader:
    'varying float s;void main(){if(s<.001)discard;vec2 p=gl_PointCoord*2.-1.;float r=length(p);if(r>1.)discard;float e=smoothstep(.62,.97,r)*smoothstep(1.,.96,r);float h=smoothstep(.2,.06,length(p-vec2(-.42,-.46)))+.5*smoothstep(.12,.04,length(p-vec2(.4,.45)));vec3 c=mix(vec3(1.),.6+.4*cos(6.28*(r*.9+p.x*.35+vec3(0.,.33,.67))),.45);gl_FragColor=vec4(c,clamp(e*.75+h*.95+.10,0.,1.));}',
});
const bub = new THREE.Points(bg, bm);
bub.frustumCulled = false;
S.add(bub);
let bi = 0;
function blow(x, y, z, n, sp = 1, stick = 0.5) {
  for (let k = 0; k < n; k++) {
    const b = bl[(bi = (bi + 1) % NB)],
      a = Math.random() * 6.28,
      r = Math.random() * 0.34;
    b.l = b.m = 1.4 + Math.random() * 1.7;
    b.x = x + Math.cos(a) * r;
    b.y = y + Math.sin(a) * r;
    b.z = z + Math.random() * 0.12;
    b.vx = Math.cos(a) * 0.25 * sp;
    b.vy = (0.15 + Math.random() * 0.5) * sp;
    b.s = 0.05 + Math.pow(Math.random(), 3) * 0.24;
    b.st = Math.random() * stick;
  }
}
function bubbles(dt) {
  for (let i = 0; i < NB; i++) {
    const b = bl[i];
    if (b.l > 0) {
      b.l -= dt;
      const g = b.m - b.l;
      if (g > b.st) {
        b.x += b.vx * dt + Math.sin(T * 2 + i) * 0.05 * dt;
        b.y += b.vy * dt;
        b.vy += 0.16 * dt;
      }
      bp[i * 3] = b.x;
      bp[i * 3 + 1] = b.y;
      bp[i * 3 + 2] = b.z;
      bs[i] = b.l <= 0 ? 0 : b.s * Math.min(1, g * 7) * (b.l < 0.09 ? 1.25 : 1);
    } else bs[i] = 0;
  }
  bg.attributes.position.needsUpdate = bg.attributes.sz.needsUpdate = true;
}
/* ---------- bars ---------- */
const FULL = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const HUES = ['#2456ff', '#1fae7a', '#55708a', '#2f9bff', '#d8cfb8'];
let hi = 0,
  seed = 1;
const items = [],
  blank = () => press([]);
let NONE;
function make(o) {
  o.id = o.id || nid;
  nid = Math.max(nid, o.id) + 1;
  o.made = o.made || Date.now();
  const g = new THREE.Group(),
    sd = seed++ * 5.3;
  o.g = g;
  o.soap = new THREE.Mesh(soapG, soapMat(o.hue, o.words ? press(o.words) : NONE, sd));
  o.u = o.soap.material.userData;
  g.add(o.soap);
  o.paper = new THREE.Mesh(
    paperG,
    paperMat(o.hue, label(o.lab || ['??', 'JAN'], o.small || 'He picks the day', o.hue), sd),
  );
  o.pu = o.paper.material.userData;
  g.add(o.paper);
  o.peel = new Spring(0, 70, 15);
  o.sx = new Spring(0, 95, 15);
  o.sy = new Spring(0, 95, 14);
  o.sc = new Spring(1, 130, 13);
  o.ry = new Spring(0, 70, 9);
  o.rx = new Spring(0, 70, 9);
  o.fly = 0;
  o.bk = new Spring(0, 34, 9.5);
  S.add(g);
  return o;
}
/* ---------- what stays on the phone ---------- */
const DAY = 864e5,
  mid = (t) => new Date(t).setHours(0, 0, 0, 0),
  long = (t) => {
    const d = new Date(t);
    return d.getDate() + ' ' + FULL[d.getMonth()];
  };
const HOUR = 36e5,
  clk = (t) => {
    const d = new Date(t),
      h = d.getHours();
    return (h % 12 || 12) + ':' + String(d.getMinutes()).padStart(2, '0') + (h < 12 ? ' AM' : ' PM');
  },
  /* Today, Tomorrow, or the date. The year only when it isn't this one. */
  dayName = (t) => {
    const n = Math.round((mid(t) - mid(Date.now())) / DAY),
      y = new Date(t).getFullYear();
    return n === 0 ? 'Today' : n === 1 ? 'Tomorrow' : long(t) + (y !== new Date().getFullYear() ? ' ' + y : '');
  },
  left = (t) => {
    const m = Math.max(1, Math.ceil((t - Date.now()) / 6e4)),
      s = (n, w) => n + ' ' + w + (n > 1 ? 's' : '');
    if (m < 60) return s(m, 'minute');
    if (m < 1440) return s(Math.floor(m / 60), 'hour') + (m % 60 ? ' ' + (m % 60) + ' min' : '');
    return s(Math.round((mid(t) - mid(Date.now())) / DAY), 'day');
  },
  /* what the counter says about a bar that is still waiting */
  title = (o) => (o.pick ? dayName(o.at) : o.by ? 'By ' + dayName(o.by).replace(/^T/, 't') : o.full);
let nid = 1;
const since = (o) => {
  const n = Math.round((mid(Date.now()) - mid(o.made)) / DAY),
    v = o.kind === 'text' ? 'You wrote this ' : 'You said this ';
  return v + (n < 1 ? 'today' : n < 2 ? 'yesterday' : n + ' days ago');
};
const size1 = (v) => mmss(Math.max(1, Math.round(v.env.length / 30))),
  name = (o) => (o.kind === 'text' ? o.text : saying(o.v) || 'Voice, ' + size1(o.v));
const flat = (v) => v && { you: v.youB, him: v.himB, env: v.env, wave: v.wave, lip: v.lip, said: v.said },
  alive = (r) => {
    if (!r) return r;
    const v = {
      env: r.env,
      wave: r.wave,
      lip: r.lip,
      said: r.said,
      youB: r.you,
      himB: r.him,
      you: new Audio(URL.createObjectURL(r.you)),
      him: r.him ? new Audio(URL.createObjectURL(r.him)) : null,
      ok: Promise.resolve(),
    };
    AUS.add(v.you);
    if (v.him) AUS.add(v.him);
    return v;
  };
let line = Promise.resolve();
function save(o) {
  if (!o.kind) return;
  o.lost = false;
  if (calls(o)) phone.alarm(bell(o));
  line = line
    .then(() => Promise.all([o.v, ...o.ex].map((v) => v && v.ok)))
    .then(() =>
      o.lost
        ? 0
        : phone.keep({
            id: o.id,
            hue: o.hue,
            kind: o.kind,
            text: o.text,
            v: flat(o.v),
            ex: o.ex.map((e) => (typeof e === 'string' ? e : flat(e))),
            made: o.made,
            at: o.at,
            ord: o.ord,
            full: o.full,
            pick: o.pick,
            by: o.by,
            sub: o.sub,
            ago: o.ago,
            lab: o.lab,
            small: o.small,
            keep: !!o.keep,
            today: !!o.today,
            done: o.done || 0,
          }),
    )
    .then(plan, () => toast(null, 'Phone is full. This one won’t stay.'));
}
function lose(o) {
  o.lost = true;
  line = line.then(() => o.lost && phone.lose(o.id)).then(plan, () => {});
}
/* every bar he is holding for you, handed to the phone's own alarm */
const calls = (o) => SET.reach && locked(o) && o.at > Date.now(),
  bell = (o) => ({
    id: o.id,
    at: o.at,
    title: 'You, ' + long(o.made),
    body: 'You left yourself something.' + (o.v ? ' ' + size1(o.v) : ''),
  });
function plan() {
  /* the bar being wrapped right now is not on the counter yet, but its alarm counts */
  const all = cur && cur.kind && mode === 'wrap' && !items.includes(cur) ? [...items, cur] : items;
  phone.wake(all.filter(calls).map(bell));
}
const settle = () => {
  phone.set('set', { ...SET }).then(plan, () => {});
};
function arrive(o) {
  o.today = true;
  o.ago = o.ex.length ? 'You had an excuse last time' : null;
  o.lab = D3(new Date(o.made));
  o.small = 'Open me';
  o.pu.lb.value.dispose();
  o.pu.lb.value = label(o.lab, o.small, o.hue);
  items.splice(items.indexOf(o), 1);
  items.unshift(o);
  save(o);
}
let dt0 = 0;
function due() {
  const L = items.filter((o) => locked(o) && o.at <= Date.now()).sort((a, b) => b.at - a.at);
  if (!L.length) return;
  L.forEach(arrive);
  sel = 0;
  pos.set(0);
  free();
  goHome();
  push(L[L.length - 1]);
  buzz([60, 60, 60]);
}
const LX = (p) => mix(-1.25, 1.6, p); // where the paper is folding back
const pos = new Spring(0, 130, 19),
  zoom = new Spring(0, 80, 16),
  lift = new Spring(0, 90, 16),
  lvl = new Spring(0, 380, 24),
  mixS = new Spring(0, 420, 30),
  GAP = 2.62;
let sel = 0,
  cur,
  mode = 'boot',
  T = 0,
  dones = [];
/* ---------- words on screen ---------- */
function head(h, p) {
  const t = $('top');
  if (t.dataset.k === h + p) return;
  t.dataset.k = h + p;
  if (t.firstElementChild.textContent === h) {
    t.lastElementChild.textContent = p;
    return;
  }
  t.firstElementChild.textContent = h;
  t.lastElementChild.textContent = p;
  t.classList.remove('sw');
  void t.offsetWidth;
  t.classList.add('sw');
}
const PEN =
  '<svg viewBox="0 0 25 25" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M4 21l1.2-5L16.6 4.6a2.2 2.2 0 0 1 3.1 0l.7.7a2.2 2.2 0 0 1 0 3.1L9 19.8 4 21zM14 7.5l3.5 3.5"/></svg>';
function dock(s) {
  const W = $('dock').clientWidth,
    a = $('a'),
    b = $('b'),
    m = $('m'),
    set = (e, x, w, on) => {
      e.style.left = x + 'px';
      e.style.width = w + 'px';
      e.classList.toggle('off', !on);
      e.tabIndex = on ? 0 : -1;
    };
  a.classList.remove('dim');
  m.className = '';
  if (s !== 'home') delete a.dataset.i;
  if (s === 'home') {
    const o = items[sel],
      op = !!o;
    set(a, 0, op ? W - 134 : W, 1);
    set(b, W - 126, 58, op);
    if (op) b.innerHTML = PEN;
    set(m, W - 58, 58, op);
  }
  b.setAttribute('aria-label', s === 'home' ? 'Write a note' : '');
  a.classList.remove('run');
  if (s !== 'home' && b.firstElementChild) b.textContent = 'Note';
  if (s === 'rec') {
    set(a, W / 2 - 34, 68, 0);
    set(b, W / 2 + 46, 96, mode === 'ready');
    set(m, W / 2 - 34, 68, 1);
    m.className = mode === 'rec' || mode === 'xrec' ? 'hot stop' : 'hot';
  }
  if (s === 'one') {
    set(a, 0, W, 1);
    set(b, 0, 60, 0);
    set(m, W - 68, 68, 0);
  }
  if (s === 'two') {
    set(b, 0, W * 0.42, 1);
    set(a, W * 0.42 + 10, W * 0.58 - 10, 1);
    set(m, W - 68, 68, 0);
  }
  if (s === 'none') {
    set(a, W * 0.2, W * 0.6, 0);
    set(b, 0, 60, 0);
    set(m, W - 68, 68, 0);
  }
}
const mmss = (n) => Math.floor(n / 60) + ':' + String(Math.floor(n % 60)).padStart(2, '0');
const near = () => clamp(Math.round(pos.to), 0, items.length - 1);
function homeText() {
  const o = items[sel],
    A = $('a');
  A.textContent = !o ? 'Leave him something' : locked(o) ? 'Open early' : 'Unwrap';
  A.dataset.i = o ? 'soap' : 'new';
  if (o) A.style.setProperty('--hue', o.hue);
  if (!o) {
    head('All clean', 'Nothing waiting for you.');
    return;
  }
  if (!locked(o))
    head(
      o.keep && !o.today ? 'Kept' : o.ex.length ? 'He’s back. Again' : 'He’s back',
      o.keep && !o.today ? 'Yours. Open it any time.' : o.ago || (o.made ? since(o) : 'You asked for this'),
    );
  else
    head(
      title(o),
      o.pick ? 'At ' + clk(o.at) + ', in ' + left(o.at) : o.sub || 'Any time before that. He won’t say when.',
    );
}
const clean = () => {
  $('toast').classList.remove('on');
  $('txt').classList.remove('on');
  $('txt').blur();
  $('opt').classList.remove('on');
  $('ton').classList.remove('on');
  $('lng').classList.remove('on');
  $('months').classList.remove('on');
  $('wheels').classList.remove('on');
};
const drop = (o) => {
  const i = items.indexOf(o);
  if (i >= 0) items.splice(i, 1);
};
let hb = null;
const later = (f, t) => setTimeout(f, t),
  locked = (o) => o && !o.today && !o.keep;
/* he holds a bar out, the tube blinks, and it is already sliding to you. Taking one back is the same thing in reverse */
const free = () => {
    hb = null;
    shove = touch = going = 0;
    he.hold(0, true);
  },
  slide = (o, to) => {
    o.bk.k = 26;
    o.bk.d = 9.5;
    o.bk.to = to;
    buzz([8, 40, 8]);
  };
let shove = 0,
  touch = 0,
  going = 0;
/* He leans in and pushes it half way with his hand on it. Then he lets go and it slides the rest. */
function push(o, wait = 0) {
  hb = o;
  touch = 1;
  going = 0;
  o.bk.set(1);
  o.ry.set(0);
  o.rx.set(0);
  he.hold(1, true);
  const go = (f, t) =>
    later(() => {
      if (hb === o) f();
    }, wait + t);
  go(() => (shove = 1), 320);
  go(() => {
    going = 1;
    o.bk.k = 20;
    o.bk.d = 7.5;
    o.bk.to = 0.3;
    buzz([8, 40, 8]);
    rustle(0.07, 900, 0.3);
  }, 520);
}
/* called every frame while he pushes */
function letGo() {
  const o = hb;
  if (going !== 1 || !o || o.bk.x > 0.56) return;
  going = 2;
  touch = 0;
  shove = 0;
  o.bk.k = 30;
  o.bk.d = 9.5;
  o.bk.to = 0;
  const go = (f, t) =>
    later(() => {
      if (hb === o) f();
    }, t);
  go(() => {
    thud(85, 0.4, 0.22);
    buzz(22);
  }, 420);
  go(() => he.hold(0), 380);
  go(() => {
    hb = null;
    going = 0;
  }, 760);
}
/* You send it over, he stops it with his hand and pulls it in. */
function take(o, done) {
  hb = o;
  touch = 0;
  going = 0;
  o.bk.set(0);
  o.ry.set(0);
  o.rx.set(0);
  he.hold(1);
  const go = (f, t) =>
    later(() => {
      if (hb === o) f();
    }, t);
  go(() => {
    slide(o, 0.58);
    o.bk.d = 10.5;
  }, 180);
  go(() => {
    touch = 1;
    shove = 1;
    thud(110, 0.25, 0.14);
    o.sc.v -= 1;
  }, 900);
  go(() => {
    shove = 0;
    o.bk.k = 26;
    o.bk.d = 9.5;
    o.bk.to = 1;
  }, 1120);
  go(() => he.hold(0), 1950);
  later(() => {
    if (hb === o) {
      touch = 0;
      hb = null;
    }
    done();
  }, 2150);
}
function goHome() {
  /* closed while he was still pushing it over: his hand must not wait for a bar that is gone */
  if (hb && !items.includes(hb)) free();
  items.forEach((o) => {
    if (o !== hb) {
      o.bk.k = 34;
      o.bk.to = locked(o) ? 0.5 : 0;
    }
  });
  mode = 'home';
  clean();
  $('more').classList.add('on');
  zoom.to = 0;
  lift.to = 0;
  $('who').classList.remove('on');
  $('x').classList.remove('on');
  $('months').classList.remove('on');
  $('top').style.opacity = 1;
  dock('home');
  homeText();
}
/* ---------- unwrap ---------- */
function focus() {
  free();
  cur = items[sel];
  phone.hush(cur.id);
  cur.bk.to = 0;
  mode = 'peel';
  $('more').classList.remove('on');
  zoom.to = 1;
  cur.peel.to = 0.17;
  cur.peel.k = 70;
  dock('none');
  $('x').classList.add('on');
  head('Go on', 'Drag across to unwrap it');
  thud(120, 0.2);
  rustle(0.12, 3000, 0.2);
}
function peeled() {
  mode = 'falling';
  cur.fall = 0.001;
  thud(90, 0.35, 0.25);
  buzz([12, 40, 20]);
  setTimeout(startPlay, 520);
}
/* ---------- playback: he talks, the words press in ---------- */
let voice = 0,
  playing = false;
/* what he plays: last time's excuse first, then the message. A recording is your own voice with the tone changed, so any language works. A note is read, not spoken. */
let Q = [],
  ph = null;
const mo = [0, 0, 0],
  AUS = new Set();
const rows = (w) => {
  const L = [];
  w.forEach((x) => {
    x = x.toUpperCase().replace(/'/g, '’').slice(0, 16);
    const l = L[L.length - 1];
    if (l && (l + ' ' + x).length <= 8) L[L.length - 1] = l + ' ' + x;
    else L.push(x);
  });
  return L;
};
function sayer(text, note) {
  const words = roman(text.trim()).split(/\s+/),
    at = [];
  let t = 0.1;
  words.forEach((w) => {
    at.push(t);
    t += 0.2 + w.length * 0.062 + (/[.,!?।]$/.test(w) ? 0.35 : 0);
  });
  const grp = [];
  let g = [];
  words.forEach((w, i) => {
    g.push(i);
    if (g.length === 4 || /[.,!?।]$/.test(w) || i === words.length - 1) {
      grp.push(g);
      g = [];
    }
  });
  return { say: 1, note: !!note, words, at, end: t + 0.7, grp, g: -1, t: 0 };
}
function startPlay() {
  if (mode !== 'falling' && !window.__man) return;
  mode = 'play';
  $('top').style.opacity = 0;
  dock('two');
  $('b').textContent = 'Again';
  const o = cur;
  Q = [];
  const e = o.done || !o.today ? null : o.ex[o.ex.length - 1];
  if (e) Q.push(sayer('Last time you said:'), typeof e === 'string' ? sayer(e) : { src: e });
  Q.push(o.kind === 'voice' ? { src: o.v } : sayer(o.text, 1));
  nextPart();
}
function nextPart() {
  ph = Q.shift();
  if (!ph) {
    stop();
    if (cur.done) shut();
    else if (!cur.today) {
      rewrap(cur);
      goHome();
    } else ask();
    return;
  }
  $('who').classList.toggle('on', !ph.say);
  cur.u.uW.value = ph.src && !saying(ph.src) ? 1 : 0;
  cut = { v: null, g: -1, L: [] };
  const A = $('a');
  dock(ph.note ? 'one' : 'two');
  A.textContent = ph.note ? (cur.done || !cur.today ? 'Close' : 'I read it') : 'Pause';
  A.classList.toggle('run', !ph.note);
  clock();
  if (ph.src) {
    cur.u.tA.value = cur.u.tB.value = NONE;
    wave.set(ph.src.wave);
    [ph.src.you, ph.src.him].forEach((a) => a && (a.currentTime = 0));
  }
  if (ph.note) {
    T1.value = cur.text;
    T1.readOnly = true;
    T1.scrollTop = 0;
    T1.classList.add('on');
    lift.to = 1;
  }
  resume();
}
const vo = (v) => (voice || !v.him ? v.you : v.him);
function resume() {
  playing = true;
  if (ph.say) return;
  if (ph.src) {
    const a = vo(ph.src),
      b = a === ph.src.you ? ph.src.him : ph.src.you;
    if (b && b.currentTime && !b.ended) a.currentTime = b.currentTime;
    a.play().catch(() => {});
  }
}
function stop() {
  playing = false;
  AUS.forEach((a) => a.pause());
}
function clock() {
  const A = $('a');
  if (!A.classList.contains('run') || !ph) return;
  let t = 0,
    d = 0;
  if (ph.src) {
    const a = vo(ph.src);
    t = a.currentTime;
    d = (isFinite(a.duration) && a.duration) || ph.src.env.length / 30;
  }
  const l = Math.max(0, Math.ceil(d - t)),
    x = (playing ? 'Pause' : 'Play') + (d ? ' ' + mmss(l) : '');
  if (A.dataset.x !== x || A.childElementCount !== (d ? 1 : 0)) {
    A.dataset.x = x;
    A.textContent = playing ? 'Pause' : 'Play';
    if (d) {
      const s = document.createElement('span');
      s.textContent = mmss(l);
      A.append(s);
    }
  }
  A.style.setProperty('--p', (d ? clamp(t / d) * 100 : 0) + '%');
}
function again() {
  stop();
  if (ph.src) [ph.src.you, ph.src.him].forEach((a) => a && (a.currentTime = 0));
  else {
    ph.t = 0;
    ph.g = -1;
  }
  thud(300, 0.12, 0.06);
  resume();
}
function hearIt() {
  thud(300, 0.12, 0.06);
  mode = 'falling';
  startPlay();
}
function shut() {
  S.remove(cur.g);
  cur.sc.set(0);
  goHome();
}
function openDone(o) {
  cur = o;
  if (!o.g.parent) S.add(o.g);
  o.sc.k = 130;
  o.sc.set(0.6);
  o.sc.to = 1;
  o.bk.set(0);
  o.u.uTx.value = 1;
  o.paper.visible = false;
  o.peel.set(1);
  o.u.tA.value = o.u.tB.value = NONE;
  $('more').classList.remove('on');
  $('x').classList.add('on');
  zoom.to = 1;
  hearIt();
}
function stamp(tex) {
  const u = cur.u;
  u.tA.value = u.tB.value;
  u.tB.value = tex;
  mixS.set(0);
  mixS.to = 1;
}
function beat(k) {
  cur.sc.v -= 1.3;
  cur.rx.v += (k % 2 ? 1 : -1) * 0.7;
  cur.ry.v += ((k % 3) - 1) * 1;
  buzz(10);
  he.hit(k);
}
function speakPart(dt) {
  mo[0] = mo[1] = mo[2] = 0;
  if (ph.src) {
    const a = vo(ph.src);
    if (playing) {
      const e = ph.src.env[Math.floor(a.currentTime * 30)] || 0,
        L = ph.src.lip,
        i = Math.floor((a.currentTime + 0.03) * 50) * 3;
      if (L) for (let c = 0; c < 3; c++) mo[c] = (L[i + c] || 0) / 255;
      else mo[0] = e * 0.8;
      lvl.to = e;
    } else lvl.to = 0;
    follow(ph.src, a.currentTime, dt);
    if (a.ended) nextPart();
    return;
  }
  lvl.to = 0;
  if (playing) {
    ph.t += dt;
    let i = 0;
    ph.at.forEach((t, k) => {
      if (ph.t >= t) i = k;
    });
    const g = ph.grp.findIndex((g) => g.includes(i));
    if (g !== ph.g) {
      ph.g = g;
      stamp(press(rows(ph.grp[g].map((k) => ph.words[k]))));
      beat(g);
    }
    if (!ph.note && ph.t > ph.end) {
      nextPart();
      return;
    }
  }
  if (ph && ph.say) cur.u.uM.value = clamp(mixS.step(dt));
}
[0, 1].forEach(
  (k) =>
    ($('w' + k).onclick = () => {
      if (voice === k) return;
      const w = playing;
      stop();
      voice = k;
      $('who').firstElementChild.style.transform = `translateX(${k * 98}px)`;
      $('w0').className = k ? '' : 'on';
      $('w1').className = k ? 'on' : '';
      thud(400, 0.1, 0.06);
      if (w) resume();
    }),
);
function ask() {
  mode = 'ask';
  clean();
  lift.to = 0;
  cur.u.uW.value = 0;
  $('who').classList.remove('on');
  $('top').style.opacity = 1;
  head('So. Did you do it?', 'Tap the soap to hear it again');
  $('a').textContent = 'I did it';
  $('b').textContent = 'Not yet';
  dock('two');
  const u = cur.u;
  u.tA.value = u.tB.value;
  u.tB.value = press(['DID', 'YOU', 'DO IT?']);
  mixS.set(0);
  mixS.to = 1;
}
/* ---------- wash it away ---------- */
let rub = 0;
function wash() {
  mode = 'wash';
  rub = 0;
  cur.u.uW.value = 0;
  head('Then it’s done', 'Rub it till it’s gone');
  dock('none');
  $('x').classList.remove('on');
}
function washed() {
  mode = 'gone';
  thud(300, 0.3, 0.3);
  buzz([10, 30, 10, 30, 30]);
  blow(0, BY, 0.4, 150, 2.6, 0.1);
  cur.sc.to = 0;
  cur.sc.k = 260;
  head('Gone', 'You actually did it');
  setTimeout(() => {
    S.remove(cur.g);
    drop(cur);
    cur.done = Date.now();
    cur.today = false;
    save(cur);
    dones.unshift(cur);
    sel = 0;
    pos.set(-0.9);
    pos.to = 0;
    goHome();
  }, 2100);
}
/* ---------- record ---------- */
let rt = 0,
  mic = null;
const T1 = $('txt'),
  M = $('months'),
  NEW = ['ready', 'rec', 'write', 'check', 'when'];
const day = (n) => {
    const d = new Date();
    d.setDate(d.getDate() + n);
    return d;
  },
  D3 = (d) => [String(d.getDate()), FULL[d.getMonth()].slice(0, 3).toUpperCase()];
function record(handed) {
  const o = make({ hue: HUES[hi++ % HUES.length], words: null, ex: [] });
  o.paper.visible = false;
  cur = o;
  $('more').classList.remove('on');
  free();
  zoom.to = 1;
  if (handed && !calm) push(o);
  else {
    o.sy.set(-4.5);
    o.sy.to = 0;
    o.ry.set(-2);
    o.ry.to = 0;
    thud(200, 0.15);
  }
  ready();
}
function ready() {
  mode = 'ready';
  clean();
  wave.fill(0);
  cur.u.uW.value = 1;
  cur.u.tA.value = cur.u.tB.value = NONE;
  lift.to = 0;
  $('x').classList.add('on');
  head('A fresh bar', 'Say it, or write a note');
  $('b').textContent = 'Note';
  dock('rec');
}
let asking = false;
async function listen() {
  if (asking || mic) return;
  asking = true;
  if (hb) {
    free();
    cur.bk.to = 0;
  }
  const from = mode,
    who = cur;
  let st;
  try {
    st = await navigator.mediaDevices.getUserMedia({ audio: true });
    asking = false;
  } catch (e) {
    asking = false;
    if (mode !== from) return;
    if (mode === 'ready') write();
    head('Mic is off here', from === 'excuse' ? 'Type your excuse.' : 'Write it as a note.');
    return;
  }
  if (mode !== from || cur !== who) {
    st.getTracks().forEach((t) => t.stop());
    return;
  }
  const c = ac(),
    an = c.createAnalyser();
  if (c.state === 'suspended') c.resume();
  an.fftSize = 1024;
  c.createMediaStreamSource(st).connect(an);
  const rc = new MediaRecorder(st),
    ch = [],
    v = { env: [] };
  mic = { st, rc, an, v, b: new Float32Array(1024) };
  rc.ondataavailable = (e) => ch.push(e.data);
  v.ok = new Promise((res) => {
    rc.onstop = async () => {
      st.getTracks().forEach((t) => t.stop());
      const bl = new Blob(ch, { type: rc.mimeType });
      v.youB = bl;
      v.you = new Audio(URL.createObjectURL(bl));
      AUS.add(v.you);
      try {
        v.buf = await ac().decodeAudioData(await bl.arrayBuffer());
        v.lip = mouth(v.buf);
        await cast(v);
      } catch (e) {}
      res(v);
    };
  });
  clean();
  wave.fill(0);
  cur.u.uW.value = 1;
  cur.u.tA.value = cur.u.tB.value = NONE;
  lift.to = 0;
  rc.start();
  mic.t0 = performance.now();
  mode = from === 'excuse' ? 'xrec' : 'rec';
  rt = 0;
  dock('rec');
  $('m').classList.add('stop');
  head('Go on, say it', 'Any language. It stays your voice.');
  thud(160, 0.3);
}
/* What his mouth does, 50 times a second: open, wide, round. Loudness opens it. Hiss (s, ee) pulls it wide, dull sound (o, oo, m) rounds it. */
function mouth(buf) {
  const x = buf.getChannelData(0),
    h = Math.round(buf.sampleRate / 50),
    n = Math.ceil(x.length / h),
    E = [],
    Z = [];
  for (let i = 0; i < n; i++) {
    let e = 1e-9,
      d = 0;
    for (let k = i * h + 1; k < Math.min(x.length, (i + 1) * h); k++) {
      e += x[k] * x[k];
      d += (x[k] - x[k - 1]) ** 2;
    }
    E.push(Math.sqrt(e / h));
    Z.push(Math.sqrt(d / e));
  }
  const top = [...E].sort((a, b) => a - b)[Math.floor(n * 0.93)] || 1,
    vz = Z.filter((_, i) => E[i] > top * 0.15).sort((a, b) => a - b),
    lo = vz[Math.floor(vz.length * 0.15)] || 0,
    hi = vz[Math.floor(vz.length * 0.85)] || 1,
    o = new Uint8Array(n * 3);
  E.forEach((e, i) => {
    const v = clamp((e / top - 0.1) * 1.2),
      t = clamp((Z[i] - lo) / (hi - lo || 1)),
      w = clamp((t - 0.55) / 0.45),
      r = clamp((0.4 - t) / 0.4);
    o[i * 3] = v * (1 - Math.max(w, r) * 0.7) * 255;
    o[i * 3 + 1] = v * w * 0.8 * 255;
    o[i * 3 + 2] = v * r * 0.8 * 255;
  });
  return o;
}
/* his voice: your recording, lower and heavier, same words and same timing */
const TN = ['Low', 'Rough', 'Far'],
  TP = [
    { r: 0.82, low: 6, dr: 1.6, wet: 0.1, g: 0 },
    { r: 0.77, low: 7, dr: 5, wet: 0.12, g: 0.34 },
    { r: 0.84, low: -2, dr: 2.4, wet: 0.42, g: 0, far: 1 },
  ];
function slower(x, r) {
  const n = x.length,
    m = Math.floor(n / r),
    y = new Float32Array(m);
  for (let i = 0; i < m; i++) {
    const p = i * r,
      k = p | 0,
      f = p - k;
    y[i] = (x[k] || 0) * (1 - f) + (x[k + 1] || 0) * f;
  }
  return y;
}
async function squeeze(y, n, sr) {
  const F = Math.round(sr * 0.044) & ~1,
    H = F / 2,
    S = Math.round(sr * 0.011),
    o = new Float32Array(n + F),
    st = (y.length - F) / Math.max(1, n - F),
    w = Float32Array.from({ length: F }, (_, i) => 0.5 - 0.5 * Math.cos((2 * Math.PI * i) / F));
  let prev = 0;
  let tk = performance.now();
  for (let t = 0; t < n; t += H) {
    if (performance.now() - tk > 9) {
      await new Promise((q) => (window.__rs || setTimeout)(q, 0));
      tk = performance.now();
    }
    let p = Math.round(t * st);
    if (t) {
      const q = prev + H;
      let best = -1e9,
        bp = p;
      for (let d = -S; d <= S; d += 3) {
        const a = p + d;
        if (a < 0 || a + F > y.length) continue;
        let c = 0,
          e = 1e-6;
        for (let i = 0; i < H; i += 5) {
          const v = y[a + i];
          c += v * (y[q + i] || 0);
          e += v * v;
        }
        c /= Math.sqrt(e);
        if (c > best) {
          best = c;
          bp = a;
        }
      }
      p = bp;
    }
    for (let i = 0; i < F; i++) o[t + i] += (y[p + i] || 0) * (t === 0 && i < H ? 1 : w[i]);
    prev = p;
  }
  return o.subarray(0, n);
}
async function tone(buf, k) {
  const c = TP[k],
    sr = buf.sampleRate,
    x = new Float32Array(buf.length);
  for (let q = 0; q < buf.numberOfChannels; q++) {
    const d = buf.getChannelData(q);
    for (let i = 0; i < x.length; i++) x[i] += d[i] / buf.numberOfChannels;
  }
  let pk = 1e-3;
  for (const v of x) if (Math.abs(v) > pk) pk = Math.abs(v);
  const y = await squeeze(slower(x, c.r), x.length, sr),
    O = new OfflineAudioContext(1, x.length + Math.round(sr * 0.35), sr),
    b = O.createBuffer(1, y.length, sr);
  b.copyToChannel(
    y.map((v) => (v / pk) * 0.8),
    0,
  );
  const s = O.createBufferSource(),
    B = (t, f, g, q) => {
      const z = O.createBiquadFilter();
      z.type = t;
      z.frequency.value = f;
      if (g != null) z.gain.value = g;
      if (q) z.Q.value = q;
      return z;
    },
    ws = O.createWaveShaper(),
    cp = O.createDynamicsCompressor(),
    out = O.createGain(),
    wet = O.createGain(),
    dry = O.createGain(),
    cv = O.createConvolver(),
    am = O.createGain();
  s.buffer = b;
  ws.curve = Float32Array.from({ length: 1025 }, (_, i) => Math.tanh((i / 512 - 1) * c.dr) / Math.tanh(c.dr));
  ws.oversample = '2x';
  cp.threshold.value = -24;
  cp.ratio.value = 4;
  am.gain.value = 1 - c.g * 0.5;
  if (c.g) {
    const l = O.createOscillator(),
      lg = O.createGain();
    l.frequency.value = 43;
    lg.gain.value = c.g * 0.5;
    l.connect(lg).connect(am.gain);
    l.start();
  }
  const L = Math.round(sr * (c.far ? 0.8 : 0.32)),
    ir = O.createBuffer(1, L, sr),
    d = ir.getChannelData(0);
  for (let i = 0; i < L; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / L, 3.2);
  wet.gain.value = c.wet;
  dry.gain.value = c.far ? 0.7 : 1;
  out.gain.value = 0.9;
  let n = s;
  [
    B('highpass', c.far ? 260 : 65),
    B('lowshelf', 190, c.low),
    B('peaking', 2900, c.far ? 5 : 3.5, 0.9),
    B('lowpass', c.far ? 3600 : 9000),
    am,
    ws,
    cp,
  ].forEach((z) => {
    n.connect(z);
    n = z;
  });
  n.connect(dry).connect(out);
  n.connect(cv);
  cv.buffer = ir;
  cv.connect(wet).connect(out);
  out.connect(O.destination);
  s.start();
  const R1 = await O.startRendering(),
    z = R1.getChannelData(0);
  let q = 1e-3,
    rm = 0;
  for (const v of z) {
    if (Math.abs(v) > q) q = Math.abs(v);
    rm += v * v;
  }
  q = Math.max(q / 0.92, Math.sqrt(rm / z.length) / 0.17);
  const D = new DataView(new ArrayBuffer(44 + z.length * 2)),
    W = (o, t) => [...t].forEach((h, i) => D.setUint8(o + i, h.charCodeAt(0)));
  W(0, 'RIFF');
  D.setUint32(4, 36 + z.length * 2, true);
  W(8, 'WAVEfmt ');
  D.setUint32(16, 16, true);
  D.setUint16(20, 1, true);
  D.setUint16(22, 1, true);
  D.setUint32(24, sr, true);
  D.setUint32(28, sr * 2, true);
  D.setUint16(32, 2, true);
  D.setUint16(34, 16, true);
  W(36, 'data');
  D.setUint32(40, z.length * 2, true);
  z.forEach((v, i) => D.setInt16(44 + i * 2, (v / q) * 32767, true));
  return new Blob([D], { type: 'audio/wav' });
}
async function cast(v) {
  const k = SET.tone,
    hb = await tone(v.buf, k),
    u = URL.createObjectURL(hb);
  v.himB = hb;
  if (v.him) {
    v.him.pause();
    AUS.delete(v.him);
    URL.revokeObjectURL(v.him.src);
  }
  v.him = new Audio(u);
  AUS.add(v.him);
  v.k = k;
}
const loud = () => {
  if (!mic) return 0;
  mic.an.getFloatTimeDomainData(mic.b);
  let v = 0;
  for (const x of mic.b) v += x * x;
  return clamp(Math.sqrt(v / 1024) * 7);
};
function endMic() {
  if (mic) {
    try {
      mic.rc.stop();
    } catch (e) {}
    mic = null;
  }
  $('m').classList.remove('stop');
}
function micTap() {
  if (mode === 'home') return record();
  if (mode === 'ready') listen();
  else if (mode === 'rec' && rt > 0.8) check();
  else if (mode === 'xrec' && rt > 0.8) {
    const v = mic.v;
    v.wave = wave.slice();
    endMic();
    mode = 'excuse';
    wrap(v);
  }
}
/* ---------- his words, carved in: what you said, in English letters, at the moment you said it ---------- */
const decode = async (b) => ac().decodeAudioData(await b.arrayBuffer());
const texs = new Map();
function carve(g) {
  let t = texs.get(g);
  if (!t) texs.set(g, (t = press(rows(g.w))));
  return t;
}
function wipe() {
  texs.forEach((t) => (cur && (cur.u.tA.value === t || cur.u.tB.value === t) ? 0 : t.dispose()));
  texs.clear();
}
let cut = { v: null, g: -1, L: [] };
/* called every frame while a voice plays */
function follow(v, t, dt) {
  if (cut.v !== v || cut.said !== v.said) {
    wipe();
    cut = { v, said: v.said, g: -1, L: cuts(v.said || []) };
  }
  const L = cut.L;
  if (!L.length) return;
  cur.u.uW.value = 0;
  let g = -1;
  while (g + 1 < L.length && t >= L[g + 1].a - 0.08) g++;
  if (g !== cut.g) {
    cut.g = g;
    if (g >= 0) {
      stamp(carve(L[g]));
      beat(g);
      /* cut the next one ahead of time, so the soap never stutters mid-word */
      if (L[g + 1]) setTimeout(() => cut.L === L && carve(L[g + 1]), 90);
    }
  }
  cur.u.uM.value = clamp(mixS.step(dt));
}
function checkText() {
  const v = cur.v;
  if (mode !== 'check' || !v) return;
  const s = saying(v);
  head(
    v.him ? 'Now it’s him' : 'That’s you',
    s
      ? '“' + (s.length > 60 ? s.slice(0, 58).trim() + '…' : s) + '”'
      : v.busy
        ? 'Writing down what you said'
        : 'Your voice, changed. Pick a tone.',
  );
}
const tongue = (k) => [...$('lng').children].slice(0, 3).forEach((b, i) => (b.className = i === k ? 'on' : ''));
async function writeDown(v) {
  v.busy = true;
  checkText();
  const ok = await transcribe(v, SET.lang, decode);
  if (!ok && v.said === undefined) return;
  v.busy = false;
  if (cur && cur.v === v && mode === 'check') {
    checkText();
    if (ok && saying(v)) hear(v);
  }
  /* wrapped before the words were ready: add them now */
  const o = items.find((q) => q.v === v || q.ex.includes(v));
  if (o && v.said) save(o);
}
[...$('lng').children].slice(0, 3).forEach(
  (b, i) =>
    (b.onclick = () => {
      if (mode !== 'check') return;
      thud(400, 0.1, 0.06);
      SET.lang = i;
      settle();
      tongue(i);
      stop();
      if (cur.v) {
        cur.v.said = undefined;
        writeDown(cur.v);
      }
    }),
);
function checked() {
  mode = 'check';
  clean();
  lift.to = 1;
  $('b').textContent = 'Again';
  $('a').textContent = 'Keep it';
  dock('two');
  $('ton').classList.add('on');
  $('lng').classList.add('on');
  seg(SET.tone);
  tongue(SET.lang);
}
/* he heard it wrong: put it right by hand */
$('fix').onclick = () => {
  if (mode !== 'check') return;
  stop();
  mode = 'fix';
  clean();
  cur.u.uW.value = 0;
  head('Fix the words', 'Only the writing. Your voice stays.');
  field('What you said', 'Done');
  T1.value = saying(cur.v);
  $('a').classList.toggle('dim', !T1.value.trim());
  live();
};
/* messages from before the words existed, or closed too early: read them when nothing else is going on */
let catching = false;
async function catchUp() {
  if (catching) return;
  catching = true;
  for (const o of [...items])
    for (const v of [o.v, ...o.ex])
      if (v && v.youB && v.said === undefined && !v.busy) {
        await new Promise((q) => (window.__rs || setTimeout)(q, 1500));
        await writeDown(v);
        v.buf = null;
        if (!v.said) {
          catching = false;
          return;
        }
      }
  catching = false;
}
async function check() {
  const o = cur,
    v = (o.v = mic.v);
  mode = 'check';
  o.kind = 'voice';
  v.wave = wave.slice();
  endMic();
  thud(110, 0.35, 0.2);
  o.sc.v -= 3;
  lift.to = 1;
  head('One second', 'He’s learning your voice');
  checked();
  await v.ok;
  if (mode === 'check' && cur === o) {
    v.busy = true;
    checkText();
    hear(v);
  }
  writeDown(v);
}
const seg = (k) => [...$('ton').children].forEach((b, i) => (b.className = i === k ? 'on' : ''));
function hear(v) {
  stop();
  const a = v.him || v.you;
  if (!a) return;
  a.currentTime = 0;
  a.play().catch(() => {});
}
[...$('ton').children].forEach(
  (b, i) =>
    (b.onclick = async () => {
      SET.tone = i;
      seg(i);
      thud(400, 0.1, 0.06);
      const v = cur.v;
      stop();
      await v.ok;
      if (!v.buf) return;
      await cast(v);
      if (mode === 'check' && cur.v === v && SET.tone === i) hear(v);
    }),
);
function live() {
  const w = roman(T1.value.trim()).split(/\s+/).filter(Boolean);
  cur.u.tA.value = cur.u.tB.value = w.length ? press(rows(w).slice(-4)) : NONE;
}
let lt = 0;
T1.addEventListener('input', () => {
  clearTimeout(lt);
  lt = setTimeout(() => {
    if (['write', 'excuse', 'fix'].includes(mode)) {
      live();
      cur.sc.v -= 0.8;
      thud(420, 0.05, 0.04);
    }
  }, 110);
  $('a').classList.toggle('dim', !T1.value.trim());
});
function field(ph, btn) {
  T1.readOnly = false;
  T1.value = '';
  T1.placeholder = ph;
  T1.classList.add('on');
  lift.to = 1;
  $('a').textContent = btn;
  dock('one');
  $('a').classList.add('dim');
  try {
    T1.focus({ preventScroll: true });
  } catch (e) {}
}
function write() {
  if (hb) {
    free();
    cur.bk.to = 0;
  }
  mode = 'write';
  cur.u.uW.value = 0;
  head('Write a note', 'Any language. He’ll hand it back to you.');
  field('Dear me,', 'Done');
}
const WIN = [
  ['1 day', '1 DAY', 1],
  ['3 days', '3 DAYS', 3],
  ['1 week', '1 WEEK', 7],
  ['1 month', '1 MTH', 30],
  ['3 months', '3 MTHS', 91],
];
const RH = 44;
let way = 0,
  ri = 2;
/* one wheel: drag it, or tap a row */
function roll(el, list, side, get, set) {
  el.replaceChildren(
    ...list.map((n, i) => {
      const b = document.createElement('button');
      b.textContent = n;
      b.onclick = () =>
        side
          ? el.scrollTo({ left: i * side, behavior: 'smooth' })
          : el.scrollTo({ top: i * RH, behavior: calm ? 'auto' : 'smooth' });
      return b;
    }),
  );
  el.onscroll = () => {
    if (mode !== 'when') return;
    const i = clamp(Math.round(side ? el.scrollLeft / side : el.scrollTop / RH), 0, list.length - 1);
    if (i !== get()) {
      set(i);
      mark(el, i);
      thud(620, 0.05, 0.04);
      if (cur) cur.ry.v += 0.5;
    }
  };
  if (side) el.scrollLeft = get() * side;
  else el.scrollTop = get() * RH;
  mark(el, get());
}
const mark = (el, i) => {
  const o = el.querySelector('.on');
  if (o) o.className = '';
  if (el.children[i]) el.children[i].className = 'on';
};
/* the time you pick, held as day, hour, minute, half */
const DAYS = 731,
  W4 = ['wd', 'wh', 'wm', 'wp'].map($),
  pk = [0, 0, 0, 0];
const picked = () => day(pk[0]).setHours((pk[1] + 1 === 12 ? 0 : pk[1] + 1) + pk[3] * 12, pk[2], 0, 0);
function dial(t) {
  const d = new Date(t),
    h = d.getHours();
  pk[0] = clamp(Math.round((mid(t) - mid(Date.now())) / DAY), 0, DAYS - 1);
  pk[1] = (h % 12 || 12) - 1;
  pk[2] = d.getMinutes();
  pk[3] = +(h > 11);
}
function wheels(smooth) {
  if (smooth) {
    W4.forEach((el, i) => el.scrollTo({ top: pk[i] * RH, behavior: calm ? 'auto' : 'smooth' }));
    return;
  }
  const two = (n) => String(n).padStart(2, '0'),
    wk = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  [
    Array.from({ length: DAYS }, (_, i) => {
      const d = day(i);
      return i === 0
        ? 'Today'
        : i === 1
          ? 'Tomorrow'
          : i < 330
            ? wk[d.getDay()] + ' ' + d.getDate() + ' ' + FULL[d.getMonth()].slice(0, 3)
            : d.getDate() + ' ' + FULL[d.getMonth()].slice(0, 3) + ' ' + d.getFullYear();
    }),
    Array.from({ length: 12 }, (_, i) => String(i + 1)),
    Array.from({ length: 60 }, (_, i) => two(i)),
    ['AM', 'PM'],
  ].forEach((L, k) =>
    roll(
      W4[k],
      L,
      0,
      () => pk[k],
      (i) => {
        pk[k] = i;
        told();
      },
    ),
  );
}
/* 'Tomorrow, in 9 hours 5 min', and for far dates 'Fri 1 January, in 6 days' */
const when2 = (t) => dayName(t) + ', in ' + left(t);
/* says back exactly what is set, and won't let you pick a time that has gone */
function told() {
  if (mode !== 'when' || way !== 1) return;
  const t = picked(),
    late = t <= Date.now();
  head(clk(t), late ? 'That time is gone. Pick a later one.' : when2(t));
  $('a').classList.toggle('dim', late);
}
const JUMP = [
  ['1 hour', () => Date.now() + HOUR],
  ['Tonight', () => new Date().setHours(21, 0, 0, 0)],
  ['Tomorrow', () => day(1).setHours(9, 0, 0, 0)],
  ['1 week', () => day(7).setHours(9, 0, 0, 0)],
  ['1 month', () => day(30).setHours(9, 0, 0, 0)],
  ['1 year', () => day(365).setHours(9, 0, 0, 0)],
];
function setWay(k) {
  way = k;
  [...$('opt').children].forEach((b, i) => (b.className = i === k ? 'on' : ''));
  M.classList.toggle('on', k === 0);
  $('wheels').classList.toggle('on', k === 1);
  $('a').classList.remove('dim');
  lift.to = k === 1 ? 1.75 : 1;
  if (k === 0) {
    roll(
      M,
      WIN.map((w) => w[0]),
      124,
      () => ri,
      (i) => {
        ri = i;
        guess();
      },
    );
    guess();
  }
  if (k === 1) {
    $('jump').replaceChildren(
      ...JUMP.filter(([n, f]) => f() > Date.now()).map(([n, f]) => {
        const b = document.createElement('button');
        b.textContent = n;
        b.onclick = () => {
          thud(400, 0.1, 0.06);
          dial(f());
          wheels(1);
        };
        return b;
      }),
    );
    wheels();
    told();
  }
  if (k === 2) head('Just keep it', 'It stays here. Open it any time.');
}
const guess = () =>
  head('Let him decide', 'Any time before ' + long(day(WIN[ri][2])) + (SET.quiet ? '. Never at night.' : '.'));
[...$('opt').children].forEach(
  (b, i) =>
    (b.onclick = () => {
      thud(400, 0.1, 0.06);
      setWay(i);
    }),
);
function when() {
  if (mode === 'write') {
    cur.kind = 'text';
    cur.text = T1.value.trim();
  }
  stop();
  mode = 'when';
  clean();
  thud(110, 0.35, 0.2);
  cur.sc.v -= 3;
  $('opt').classList.add('on');
  $('a').textContent = 'Wrap it';
  dock('one');
  const old = cur.pick && cur.at > Date.now();
  dial(old ? cur.at : Math.ceil((Date.now() + HOUR) / 3e5) * 3e5);
  setWay(old ? 1 : cur.keep ? 2 : 0);
}
function excuse() {
  mode = 'excuse';
  thud(140, 0.25);
  head('Why not?', 'Be honest. He’ll play this back to you.');
  field('Type your excuse, or say it', 'Hand it over');
  $('b').textContent = 'Say it';
  dock('two');
  $('a').classList.add('dim');
}
/* a moment he picks: at least half an hour away, inside the window, never while you sleep */
function some(n) {
  const a = Date.now() + HOUR / 2,
    b = Math.max(a + HOUR, day(n).getTime());
  for (let i = 0; i < 300; i++) {
    const t = a + Math.random() * (b - a),
      h = new Date(t).getHours();
    if (!SET.quiet || (h >= 8 && h < 23)) return Math.floor(t / 6e4) * 6e4;
  }
  return b;
}
function wrap(v) {
  if ((mode !== 'when' && mode !== 'excuse') || !cur.kind) return;
  const o = cur,
    wasAsk = mode === 'excuse';
  if (!wasAsk && way === 1 && picked() <= Date.now()) {
    told();
    return;
  }
  let lab,
    sm = 'He picks the time';
  o.keep = o.pick = false;
  o.by = 0;
  o.sub = '';
  if (wasAsk) {
    o.ex.push(v || T1.value.trim());
    if (v) writeDown(v);
    const g = [7, 3, 1][Math.min(o.ex.length, 3) - 1],
      nx = [3, 1, 1][Math.min(o.ex.length, 3) - 1];
    o.by = day(g).getTime();
    o.at = some(g);
    o.sub =
      o.ex.length < 3
        ? `Dodge it again and it’s ${nx === 1 ? 'tomorrow' : nx + ' days'}.`
        : 'Every day now, till you do it.';
    o.ord = mid(day(g)) + DAY;
    lab = ['??', g > 1 ? g + ' DAYS' : '1 DAY'];
    sm = o.ex.length + (o.ex.length > 1 ? ' excuses' : ' excuse') + ' so far';
  } else if (way === 0) {
    const n = WIN[ri][2];
    o.by = day(n).getTime();
    lab = ['??', WIN[ri][1]];
    o.at = some(n);
    o.ord = mid(day(n)) + DAY;
  } else if (way === 1) {
    o.at = picked();
    o.pick = true;
    lab = D3(new Date(o.at));
    sm = 'At ' + clk(o.at);
    o.ord = o.at;
  } else {
    o.keep = true;
    o.full = 'Kept';
    lab = ['KEEP', 'IT'];
    sm = 'Open it any time';
    o.ord = Infinity;
  }
  mode = 'wrap';
  clean();
  dock('none');
  $('x').classList.remove('on');
  head('Wrapped', wasAsk ? 'He’ll be back sooner' : o.keep ? 'It’s right here' : 'Hand it over');
  o.today = false;
  o.lab = lab;
  o.small = sm;
  save(o);
  rewrap(o, label(lab, sm, o.hue));
  for (let i = 0; i < 9; i++) setTimeout(() => rustle(0.12, 3600, 0.09), i * 70);
  const seat = () => {
    const k = items.indexOf(o);
    if (k >= 0) items.splice(k, 1);
    let i = items.findIndex((q) => !q.today && q.ord > o.ord);
    items.splice(i < 0 ? items.length : i, 0, o);
    sel = items.indexOf(o);
    pos.set(sel);
    o.sx.set(0);
    goHome();
    if (locked(o)) o.bk.to = 0.5;
  };
  lift.to = 0;
  later(() => {
    thud(80, 0.45, 0.25);
    buzz(25);
    o.sc.v -= 3.5;
  }, 900);
  if (o.keep) later(seat, 1750);
  else
    later(() => {
      head('He’s got it', 'Forget about it now');
      if (o.kind) take(o, seat);
      else seat();
    }, 1250);
}
function rewrap(o, lb) {
  o.fall = 0;
  o.fly = 0;
  o.paper.position.set(0, 0, 0);
  o.paper.rotation.set(0, 0, 0);
  if (lb) o.pu.lb.value = lb;
  o.paper.visible = true;
  o.peel.set(1);
  o.peel.k = 26;
  o.peel.d = 10.5;
  o.peel.to = 0;
}
/* ---------- more, settings, the buzz ---------- */
function sheet(rowsL) {
  if (mode !== 'home' && mode !== 'when') return;
  const d = $('sheet').firstElementChild;
  d.replaceChildren(
    ...rowsL.map(([t, v, f]) => {
      const b = document.createElement('button'),
        e = document.createElement('em'),
        n = document.createElement('span');
      n.textContent = t;
      b.append(n);
      e.textContent = typeof v === 'function' ? v() : v || '';
      b.append(e);
      b.onclick = () => {
        thud(400, 0.1, 0.06);
        const re = () => (e.textContent = typeof v === 'function' ? v() : v);
        if (f(re) !== true) $('sheet').classList.remove('on');
        else re();
        settle();
      };
      return b;
    }),
  );
  $('sheet').classList.add('on');
}
$('sheet').onclick = (e) => {
  if (e.target === $('sheet')) {
    $('sheet').classList.remove('on');
    if (mode === 'when') SET.asked = 0;
  }
};
const tog = (k) => [
  () => (SET[k] ? 'On' : 'Off'),
  () => {
    SET[k] ^= 1;
    return true;
  },
];
$('more').onclick = () => {
  if (mode !== 'home') return;
  const o = items[sel],
    L = [];
  if (o && !o.today)
    L.push([
      o.keep ? 'Give it a time' : 'Change the time',
      o.pick ? clk(o.at) : '',
      () => {
        free();
        cur = o;
        $('more').classList.remove('on');
        $('x').classList.add('on');
        zoom.to = 1;
        o.bk.to = 0;
        when();
      },
    ]);
  if (items.length || dones.length)
    L.push([
      'Everything you left',
      String(items.length),
      () => {
        setTimeout(
          () =>
            sheet(
              items
                .map((q, i) => [
                  name(q),
                  q.today ? 'Now' : q.pick ? title(q) + ', ' + clk(q.at) : title(q),
                  () => {
                    free();
                    sel = i;
                    pos.to = i;
                    dock('home');
                    homeText();
                  },
                ])
                .concat(
                  dones.map((q) => [name(q), 'Done', () => openDone(q)]),
                  dones.length
                    ? [
                        [
                          'Clear the done ones',
                          '',
                          () => {
                            setTimeout(
                              () =>
                                sheet([
                                  [
                                    'Clear them',
                                    'Gone for good',
                                    () => {
                                      dones.splice(0).forEach(lose);
                                    },
                                  ],
                                  ['Keep them', '', () => {}],
                                ]),
                              180,
                            );
                          },
                        ],
                      ]
                    : [],
                ),
            ),
          180,
        );
      },
    ]);
  if (o)
    L.push([
      'Throw it away',
      '',
      () => {
        free();
        o.sc.to = 0;
        o.sc.k = 260;
        thud(90, 0.35, 0.25);
        const at = items.indexOf(o);
        if (at < 0 || o.going) return;
        o.going = 1;
        later(() => {
          o.going = 0;
          S.remove(o.g);
          drop(o);
          lose(o);
          sel = clamp(sel, 0, Math.max(0, items.length - 1));
          pos.set(sel);
          if (mode === 'home') goHome();
          toast(() => {
            if (items.includes(o)) return;
            save(o);
            S.add(o.g);
            o.sc.k = 130;
            o.sc.to = 1;
            items.splice(Math.min(at, items.length), 0, o);
            sel = items.indexOf(o);
            pos.set(sel);
            if (mode === 'home') goHome();
          });
        }, 350);
      },
    ]);
  L.push([
    'Settings',
    '',
    () => {
      setTimeout(
        () =>
          sheet(
            [
              ['Sound', ...tog('sound')],
              ['Buzz', ...tog('buzz')],
              phone.NATIVE && [
                'Notifications',
                () => (SET.reach ? 'On' : SET.no ? 'Blocked in phone settings' : 'Off'),
                (b) => {
                  if (SET.reach) SET.reach = 0;
                  else {
                    SET.reach = 1;
                    phone.ask().then((ok) => {
                      SET.reach = +ok;
                      SET.no = +!ok;
                      b();
                      settle();
                    });
                  }
                  return true;
                },
              ],
              [
                'Never at night',
                () => (SET.quiet ? '11 PM to 8 AM' : 'Off'),
                () => {
                  SET.quiet ^= 1;
                  return true;
                },
              ],
              [
                'You speak',
                () => TONGUE[SET.lang][0],
                () => {
                  SET.lang = (SET.lang + 1) % 3;
                  return true;
                },
              ],
              [
                'His tone',
                () => TN[SET.tone],
                () => {
                  SET.tone = (SET.tone + 1) % 3;
                  return true;
                },
              ],
            ].filter(Boolean),
          ),
        180,
      );
    },
  ]);
  sheet(L);
};
let tt = 0;
function toast(undo, msg) {
  const t = $('toast');
  t.firstElementChild.textContent = msg || 'Thrown away';
  t.lastElementChild.textContent = undo ? 'Undo' : 'OK';
  t.classList.add('on');
  clearTimeout(tt);
  tt = setTimeout(() => t.classList.remove('on'), 6000);
  t.lastElementChild.onclick = () => {
    t.classList.remove('on');
    thud(400, 0.1, 0.06);
    if (undo) undo();
  };
}
/* the app went to the background: stop talking, and close the mic with what it has */
function leave() {
  if (mode === 'play' && playing) stop();
  if (mode === 'rec' || mode === 'xrec') {
    if (rt > 0.8) micTap();
    else {
      const x = mode === 'xrec';
      endMic();
      x ? excuse() : ready();
    }
  }
}
/* the phone's back key does what the X does. false means there is nowhere left to go back to */
function back() {
  if ($('sheet').classList.contains('on')) {
    $('sheet').click();
    return;
  }
  if ($('x').classList.contains('on')) {
    $('x').click();
    return;
  }
  if (mode === 'home' || mode === 'intro') return false;
}
function tapped(id) {
  const i = items.findIndex((o) => o.id === id);
  if (i < 0 || mode !== 'home') return;
  due();
  const k = items.findIndex((o) => o.id === id);
  if (!hb) {
    sel = k;
    pos.set(k);
    dock('home');
    homeText();
  }
}
/* ---------- opening: dark, the tube catches, he looks up, his name, and you're in ---------- */
let ot = 0,
  opened = null;
function opening() {
  if (calm || (window.__man && !window.__film)) {
    app.classList.remove('opening');
    return Promise.resolve();
  }
  ot = 0;
  mode = 'open';
  head('Tyler Durden', '');
  return new Promise((ok) => (opened = ok));
}
/* how bright the tube is at each moment: two weak tries, then it holds */
const FLICK = [0.35, 0.012, 0.42, 0.5, 0.62, 0.02, 0.68, 0.7, 0.74, 0.1, 0.82, 0.8, 0.9, 0.4];
const lamp = (t) => {
  for (let i = 0; i < FLICK.length; i += 2) if (t < FLICK[i]) return FLICK[i + 1];
  return 1;
};
function film(dt) {
  if (!he.ready) return;
  const was = ot;
  ot += dt;
  if (was < 0.9 && ot >= 0.9) {
    app.classList.add('named');
    buzz(14);
  }
  if (ot > 2.3) cutFilm();
}
function cutFilm() {
  if (!opened) return;
  const ok = opened;
  opened = null;
  app.classList.remove('opening', 'named');
  ok();
}
async function begin() {
  const shown = opening();
  let L = [],
    st,
    seen;
  try {
    [L, st, seen] = await Promise.all([phone.bars(), phone.get('set'), phone.get('in')]);
  } catch (e) {}
  Object.assign(SET, st || {});
  /* the first build came with a recorded sample. Nobody asked for it. */
  L = L.filter((r) => r.kind !== 'demo' || void phone.lose(r.id).catch(() => {}));
  L.sort((a, b) => b.today - a.today || (a.today ? (b.at || 0) - (a.at || 0) : a.ord - b.ord)).forEach((r) => {
    const o = make({ ...r, words: null, v: alive(r.v), ex: r.ex.map((e) => (typeof e === 'string' ? e : alive(e))) });
    if (r.done) {
      S.remove(o.g);
      dones.push(o);
    } else items.push(o);
  });
  dones.sort((a, b) => b.done - a.done);
  hi = L.length;
  await shown;
  size();
  if (!seen && !L.length) {
    intro();
    return;
  }
  goHome();
  const o = items[0];
  if (items.some((o) => locked(o) && o.at <= Date.now())) due();
  else if (o && o.today) push(o, 300);
  plan();
  catchUp();
}
/* back after a while: the same arrival as opening the app */
async function comeIn() {
  free();
  app.classList.add('opening');
  await opening();
  goHome();
  if (items.some((o) => locked(o) && o.at <= Date.now())) due();
  else if (items[0] && items[0].today) push(items[0], 200);
}
function intro() {
  mode = 'intro';
  dock('one');
  head('Say it now', 'Get it back when you’ve forgotten it.');
  $('a').textContent = 'Walk in';
}
$('m').onclick = micTap;
$('x').onclick = () => {
  if (mode === 'fix') {
    checked();
    checkText();
    return;
  }
  stop();
  endMic();
  $('sheet').classList.remove('on');
  if (cur && cur.done) {
    shut();
    return;
  }
  if (NEW.includes(mode) && !items.includes(cur)) {
    const o = cur;
    if (mode === 'write' && T1.value.trim()) {
      o.kind = 'text';
      o.text = T1.value.trim();
    }
    const kept = o.kind && mode !== 'rec' && mode !== 'ready';
    S.remove(o.g);
    goHome();
    if (kept)
      toast(() => {
        if (mode !== 'home') return;
        free();
        S.add(o.g);
        cur = o;
        $('more').classList.remove('on');
        $('x').classList.add('on');
        zoom.to = 1;
        when();
      });
    return;
  }
  if (cur && items.includes(cur)) {
    cur.u.tB.value = cur.u.tA.value = NONE;
    cur.u.uW.value = 0;
    cur.peel.set(cur.peel.x);
    const p = cur.peel.x;
    rewrap(cur);
    cur.peel.set(p);
    cur.peel.to = 0;
  }
  goHome();
};
$('b').onclick = () => {
  if (mode === 'home') {
    record();
    write();
  } else if (mode === 'play') again();
  else if (mode === 'ask') excuse();
  else if (mode === 'excuse') listen();
  else if (mode === 'ready') write();
  else if (mode === 'check') {
    stop();
    ready();
  }
};
$('a').onclick = () => {
  if (mode === 'intro') {
    thud(70, 0.4, 0.3);
    phone.set('in', 1).catch(() => {});
    record(1);
  } else if (mode === 'home') {
    const o = items[sel];
    if (o) focus();
    else if (!hb) record(1);
  } else if (mode === 'play' && ph && ph.note) {
    thud(300, 0.12, 0.06);
    nextPart();
  } else if (mode === 'play') {
    playing ? stop() : resume();
    thud(300, 0.12, 0.06);
  } else if (mode === 'ask') wash();
  else if (mode === 'check') {
    if (cur.v && cur.v.you && $('top').firstElementChild.textContent !== 'One second') when();
  } else if (mode === 'fix') {
    if (T1.value.trim()) {
      amend(cur.v, T1.value);
      cur.v.busy = false;
      checked();
      checkText();
      hear(cur.v);
    }
  } else if (mode === 'write') {
    if (T1.value.trim()) when();
  } else if (mode === 'excuse') {
    if (T1.value.trim()) wrap();
  } else if (mode === 'when') {
    if (way === 1 && picked() <= Date.now()) {
      told();
      return;
    }
    if (phone.NATIVE && way < 2 && !SET.asked) {
      SET.asked = 1;
      sheet([
        [
          'Let him reach you',
          'Notifications on',
          () => {
            phone.ask().then((ok) => {
              SET.reach = +ok;
              SET.no = +!ok;
              settle();
              wrap();
            });
          },
        ],
        [
          'Not now',
          'He waits in here',
          () => {
            wrap();
          },
        ],
      ]);
    } else wrap();
  }
};
/* ---------- fingers ---------- */
let g = null,
  tilt = [0, 0];
const P = (e) => {
  const r = app.getBoundingClientRect();
  return [(e.clientX - r.left) / r.width, (e.clientY - r.top) / r.height];
};
app.addEventListener('pointerdown', (e) => {
  if (AC && AC.state === 'suspended') AC.resume();
  if (mode === 'open') {
    cutFilm();
    return;
  }
  if (e.target.closest('button,#wheels,#months,.seg,textarea,#sheet')) return;
  const [x, y] = P(e);
  g = { x, y, x0: x, y0: y, t: performance.now(), v: 0, p: mode === 'peel' ? cur.peel.x : pos.x };
  try {
    app.setPointerCapture(e.pointerId);
  } catch (_) {}
});
app.addEventListener('pointermove', (e) => {
  const [x, y] = P(e);
  tilt = [clamp(x * 2 - 1, -1, 1), clamp(y * 2 - 1, -1, 1)];
  if (!g) return;
  const n = performance.now(),
    dx = x - g.x,
    dy = y - g.y,
    dt = Math.max(1, n - g.t);
  g.v = mix(g.v, dx / dt, 0.4);
  g.x = x;
  g.y = y;
  g.t = n;
  if (mode === 'home' && !hb) {
    let p = g.p - (x - g.x0) * 1.35;
    const m = items.length - 1;
    if (p < 0) p *= 0.3;
    if (p > m) p = m + (p - m) * 0.3;
    pos.to = p;
  }
  if (mode === 'peel') {
    const p = clamp(Math.max(0.17, g.p) + (x - g.x0) * 1.15, 0.05, 1);
    if (Math.abs(p - cur.peel.to) > 0.004 && Math.random() < 0.6) rustle(0.05 + Math.abs(dx) * 2);
    cur.peel.k = 260;
    cur.peel.d = 30;
    cur.peel.to = p;
  }
  if (mode === 'wash') {
    const d = Math.hypot(dx, dy * 2);
    rub += d * 0.17;
    cur.rx.v += dy * 22;
    cur.ry.v += dx * 26;
    const w = world(x, y);
    blow(w.x, w.y, 0.36 * cur.sc.x, Math.min(6, (1 + d * 70) | 0), 0.8, 0.9);
    if (Math.random() < 0.35) rustle(0.035, 1500 + Math.random() * 1200, 0.09);
    if (rub >= 1) washed();
  }
  if (['play', 'ask', 'ready', 'rec', 'check'].includes(mode)) {
    cur.ry.x += dx * 2.4;
    cur.rx.x += dy * 2;
  }
});
function up() {
  if (!g) return;
  if (mode === 'home' && hb) {
    g = null;
    return;
  }
  const tap = Math.hypot(g.x - g.x0, g.y - g.y0) < 0.02;
  if (mode === 'home') {
    if (tap) {
      const s = g.x < 0.17 ? -1 : g.x > 0.83 ? 1 : 0;
      if (s) pos.to = clamp(sel + s, 0, items.length - 1);
      else if (g.y > 0.2 && g.y < 0.8 && items[sel]) focus();
    } else pos.to = clamp(Math.round(pos.x - g.v * 190), Math.max(0, sel - 1), Math.min(items.length - 1, sel + 1));
  }
  if (mode === 'ask' && tap && g.y > 0.2 && g.y < 0.8) hearIt();
  if (mode === 'check' && tap && cur.v && cur.v.you) {
    const a = cur.v.him || cur.v.you;
    a.paused ? hear(cur.v) : a.pause();
  }
  if (mode === 'peel') {
    cur.peel.k = 70;
    cur.peel.d = 15;
    if (tap || cur.peel.x > 0.5 || g.v > 0.0012) cur.peel.to = 1;
    else cur.peel.to = 0.17;
  }
  g = null;
}
app.addEventListener('pointerup', up);
app.addEventListener('pointercancel', up);
app.addEventListener('pointerleave', () => {
  if (!g) tilt = [0, 0];
});
addEventListener('keydown', (e) => {
  if (e.target === T1) return;
  const d = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0;
  if (d && mode === 'home' && !hb) pos.to = clamp(sel + d, 0, items.length - 1);
  if (d > 0 && mode === 'peel') cur.peel.to = 1;
  if (d && mode === 'wash') {
    rub += 0.12;
    blow(d * 0.4, BY, 0.4, 20);
    if (rub >= 1) washed();
  }
});
const V = new THREE.Vector3();
function world(x, y) {
  V.set(x * 2 - 1, 1 - y * 2, 0.5)
    .unproject(cam)
    .sub(cam.position);
  const k = (0.4 - cam.position.z) / V.z;
  return { x: cam.position.x + V.x * k, y: cam.position.y + V.y * k };
}
/* ---------- frame ---------- */
function size() {
  const w = app.clientWidth,
    h = app.clientHeight;
  R.setSize(w, h, false);
  cam.aspect = w / h;
  cam.updateProjectionMatrix();
  bm.uniforms.H.value = h * R.getPixelRatio() * 2.15;
  const A = $('a'),
    look = ['dim', 'run'].filter((c) => A.classList.contains(c));
  dock(
    mode === 'home'
      ? 'home'
      : mode === 'play'
        ? ph && ph.note
          ? 'one'
          : 'two'
        : ['when', 'write', 'fix', 'intro'].includes(mode)
          ? 'one'
          : ['ask', 'check', 'excuse'].includes(mode)
            ? 'two'
            : ['rec', 'xrec', 'ready'].includes(mode)
              ? 'rec'
              : 'none',
  );
  A.classList.add(...look);
  if (mode === 'home') homeText();
}
function tick(dt) {
  T += dt;
  if ((dt0 += dt) > 1) {
    dt0 = 0;
    if (mode === 'home' && !hb && !g && !$('sheet').classList.contains('on')) due();
    if (mode === 'home' && locked(items[sel]) && items[sel].pick) homeText();
    told();
  }
  if ($('more').classList.contains('on') !== (mode === 'home')) $('more').classList.toggle('on');
  pos.step(dt);
  const z = zoom.step(dt),
    lf = lift.step(dt),
    n = near();
  if (mode === 'home' && n !== sel && items.length) {
    sel = n;
    thud(500, 0.08, 0.05);
    homeText();
    dock('home');
    homeText();
  }
  const asp = clamp(cam.aspect, 0.4, 0.62),
    far = 0.4 + 2 / mix(0.71, 0.74, z) / (0.4617 * asp);
  cam.position.set(0, 0, far);
  cam.lookAt(0, 0, 0);
  HH = 2 * far * Math.tan((13 * Math.PI) / 180);
  BS = 0.104 * HH * (1 + 0.03 * z);
  BY = -0.18 * HH;
  if (mode === 'open') film(dt);
  if (mode === 'check' && cur.v) {
    const p = cur.v.him || cur.v.you;
    if (p && !p.paused) follow(cur.v, p.currentTime, dt);
    else if (cut.v === cur.v && cut.L.length) cur.u.uM.value = clamp(mixS.step(dt));
  }
  if (mode === 'play') {
    speakPart(dt);
    if (mode === 'play') clock();
  } else {
    lvl.to = 0;
    if (mode === 'ask') cur.u.uM.value = clamp(mixS.step(dt));
  }
  if (mic && (mode === 'rec' || mode === 'xrec')) {
    const E = mic.v.env,
      e = loud(),
      a = E.length;
    /* by the clock, not by frames: a slow phone draws fewer frames but the recording is just as long */
    rt = window.__man ? rt + dt : (performance.now() - mic.t0) / 1000;
    for (let i = a; i <= Math.floor(rt * 30); i++) E[i] = e;
    lvl.to = e;
    const span = Math.max(20, rt) / 40,
      n = Math.min(39, Math.floor(rt / span));
    if (span <= 0.5)
      for (let k = n; k >= 0 && (k === n || !wave[k]); k--) wave[k] = Math.max(wave[k], clamp(e, 0.05, 1));
    else if (Math.floor(E.length / 15) !== Math.floor(a / 15))
      for (let k = 0; k < 40; k++) {
        let m = 0;
        for (let i = Math.floor(k * span * 30); i < (k + 1) * span * 30 && i < E.length; i++) m = Math.max(m, E[i]);
        wave[k] = clamp(m, 0.05, 1);
      }
    const c = Math.floor(rt),
      p = $('top').lastElementChild;
    if (c !== mic.c) {
      mic.c = c;
      p.textContent = c < 1 ? 'Any language. It stays your voice.' : mmss(c) + ' of 2:00';
    }
    if (rt >= 120) micTap();
  }
  letGo();
  const lv = clamp(lvl.step(dt), 0, 1.2),
    all = items.includes(cur) || !cur || !cur.g.parent || mode === 'home' ? items : [...items, cur];
  all.forEach((o) => {
    const i = items.indexOf(o),
      solo = mode !== 'home' && o === cur,
      k = solo ? 0 : i - pos.x,
      side = solo ? 0 : clamp(k, -1, 1);
    const push = mode !== 'home' && o !== cur ? z * (k === 0 ? -1 : Math.sign(k)) * 1.9 : 0;
    o.g.visible = mode !== 'intro' && Math.abs(k) < 2.2 && !(mode !== 'home' && o !== cur && z > 0.9);
    const bk = o.bk.step(dt),
      lb = Math.max(solo ? Math.min(lf, 1) : 0, bk),
      sy = o.sy.step(dt),
      sx = o.sx.step(dt) * 0,
      ry = o.ry.step(dt),
      rx = o.rx.step(dt),
      sc = Math.max(0, o.sc.step(dt));
    const gr = o === hb ? clamp(bk) : 0;
    o.g.position.set(
      k * GAP * 0.74 + push + sx + gr * GX,
      BY + sy + lb * 0.62 + gr * GY + (solo ? Math.max(0, lf - 1) * 0.8 : 0),
      -Math.min(Math.abs(k), 2) * 1.5,
    );
    const w = mode === 'wash' && solo ? 1 - ease(clamp(rub)) * 0.62 : 1;
    o.g.scale.setScalar(
      BS * sc * w * (1 + (solo ? lv * 0.05 : 0)) * (1 - lb * 0.36) * (1 - (solo ? Math.max(0, lf - 1) * 0.26 : 0)),
    );
    {
      const q = (1 - Math.abs(side)) * (1 - gr);
      o.g.rotation.set(
        (rx - 0.05) * (1 - gr) + tilt[1] * 0.16 * q,
        ry - side * 0.62 + tilt[0] * 0.3 * q + (calm ? 0 : Math.sin(T * 0.55) * 0.07 * (1 - gr)),
        side * -0.05 + 0.02 * (1 - gr),
      );
    }
    o.u.uT.value = T;
    o.u.uR.value = solo ? lv * 0.9 : 0;
    if (mode === 'wash' && solo) o.u.uTx.value = 1 - clamp(rub * 1.5);
    const p = clamp(o.peel.step(dt), -0.05, 1.02);
    o.pu.L.value = p < 0.003 ? -9 : LX(p);
    o.soap.visible = !(o.paper.visible && p < 0.003 && !o.fall);
    if (o.fall) {
      o.fall += dt;
      const f = o.fall;
      o.paper.position.set(f * 2.6, 0.9 * f - 6.5 * f * f, f * 0.9);
      o.paper.rotation.z = -f * 2.4;
      if (f > 1.1) {
        o.paper.visible = false;
        o.fall = 0;
      }
    }
  });
  if (mode === 'peel' && cur.peel.x > 0.965) peeled();
  {
    const o = mode === 'home' ? items[sel] : cur;
    he.tick(dt, {
      hb,
      push: shove,
      touch,
      mode: mode === 'xrec' ? 'rec' : mode,
      lamp: mode === 'open' ? lamp(ot) : -1,
      rise: clamp((ot - 0.9) / 1.2),
      tilt,
      asp: cam.aspect,
      cam,
      bars: all.filter((q) => q.g.visible).slice(0, 4),
      playing,
      peel: cur ? cur.peel.x : 0,
      open: !!(o && (o.today || o.keep)),
      mo,
      empty: !o,
    });
    R.toneMappingExposure = mix(0.34, 1.08, he.light);
  }
  bubbles(dt);
  R.render(S, cam);
}
let last = 0,
  slow = 0,
  cnt = 0;
function loop(n) {
  const f = n - last;
  if (f < 200) {
    slow += f;
    if (++cnt === 50) {
      if (slow / 50 > 24 && R.getPixelRatio() > 1) (R.setPixelRatio(Math.max(1, R.getPixelRatio() - 0.35)), size());
      slow = cnt = 0;
    }
  }
  if (!window.__man) tick(Math.min(0.034, (n - last) / 1000 || 0.016));
  last = n;
  requestAnimationFrame(loop);
}
document.fonts
  .load('800 200px Gab')
  .then(() => document.fonts.load('800 200px Te', 'అ'))
  .catch(() => {})
  .then(async () => {
    NONE = blank();
    phone.wire({ tap: tapped, back });
    size();
    if (R.compile) R.compile(S, cam);
    requestAnimationFrame(loop);
    window.__step = { tick, ready: () => he.ready && mode === 'open' };
    await begin();
    addEventListener('resize', size);
    window.__t = {
      save,
      get line() {
        return line;
      },
      back,
      due,
      plan,
      SET,
      bars: () => S.children.filter((c) => c.isGroup).length,
      tick,
      tone,
      items,
      he,
      get kinds() {
        return items.concat(dones).every((q) => q.kind && (q.kind !== 'voice' || (q.v && q.v.env)));
      },
      openDone,
      dones,
      get mode() {
        return mode;
      },
      dial,
      roman,
      transcribe,
      decode,
      saying,
      comeIn,
      catchUp,
      wheels,
      go: { focus, startPlay, ask, wash, record, write, when, excuse, wrap, setWay },
      cur: () => cur,
      setRub: (v) => (rub = v),
      pos,
    };
  });
