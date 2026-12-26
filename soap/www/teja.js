import * as THREE from './three.module.min.js';
/* The night counter: one tired tube light, tiled wall, steel counter, and Teja behind it. Everything shares the same light. */
const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)),
  mix = (a, b, t) => a + (b - a) * t;
const calm = matchMedia('(prefers-reduced-motion:reduce)').matches;
class Sp {
  constructor(x, k, d) {
    this.x = this.to = x;
    this.v = 0;
    this.k = k;
    this.d = d;
  }
  step(dt) {
    for (let i = 0; i < 3; i++) {
      const h = dt / 3;
      this.v += (-this.k * (this.x - this.to) - this.d * this.v) * h;
      this.x += this.v * h;
    }
    return this.x;
  }
}
const lips = (k, t, o) => {
  const s = LIPS[k],
    n = s.length / 6,
    f = clamp(t * 50, 0, n - 1.001),
    i = Math.floor(f),
    r = f - i;
  for (let c = 0; c < 3; c++) o[c] = mix(+s.substr(i * 6 + c * 2, 2), +s.substr(i * 6 + 6 + c * 2, 2), r) / 99;
  const m = 1.4 * Math.max(1e-3, ...o),
    g = m > 1 ? 1.4 / m : 1.4;
  for (let c = 0; c < 3; c++) o[c] *= g;
  return o;
};
const FULL = 'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy*2.,0.,1.);}';
const N2 = `float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float f2(vec2 p){return n2(p)*.55+n2(p*2.1+3.)*.3+n2(p*4.3+7.)*.15;}`;
const GRIP = [445, 972, 0.0667];
export const TUBE = 0.147,
  BACK = 0.612,
  EDGE = 0.868;
export function teja(scene) {
  let n = 0,
    away = false;
  const ld = new THREE.TextureLoader(),
    tex = (u, m) => {
      const t = ld.load(
        'me/' + u,
        () => {
          n++;
        },
        undefined,
        () => {
          n++;
          away = true;
        },
      );
      t.generateMipmaps = !!m;
      t.minFilter = m ? THREE.LinearMipmapLinearFilter : THREE.LinearFilter;
      return t;
    };
  const G = {
    asp: { value: 0.46 },
    lit: { value: 0 },
    T: { value: 0 },
    wet: { value: 0 },
    bp: { value: [0, 1, 2, 3].map(() => new THREE.Vector4(9, 0, 0.1, 0)) },
    bc: { value: [0, 1, 2, 3].map(() => new THREE.Color()) },
  };
  const quad = (fs, o, u = {}, tr, cut) => {
    const m = new THREE.Mesh(
      new THREE.PlaneGeometry(1, 1),
      new THREE.ShaderMaterial({
        uniforms: { ...G, ...u },
        vertexShader: FULL,
        fragmentShader: fs,
        depthTest: false,
        depthWrite: false,
        transparent: !!tr,
        blending: cut ? THREE.CustomBlending : THREE.NormalBlending,
      }),
    );
    m.renderOrder = o;
    m.frustumCulled = false;
    scene.add(m);
    return m;
  };
  /* wall */
  quad(
    `varying vec2 u;uniform float asp,lit,T;${N2}
 void main(){vec2 p=vec2((u.x-.5)*asp,1.-u.y);
  vec2 g=vec2(p.x/.058+.5,p.y/.058),i=floor(g),f=fract(g);float e=min(min(f.x,1.-f.x),min(f.y,1.-f.y)),gr=smoothstep(.02,.055,e);
  float r=h1(i+3.),dirt=f2(p*vec2(9.,3.5)),drip=f2(vec2(p.x*46.,p.y*2.2));
  vec3 tile=mix(vec3(.20,.245,.205),vec3(.29,.33,.27),r);tile=mix(tile,vec3(.15,.13,.085),smoothstep(.48,.85,dirt*.6+drip*.4)*.75);
  vec3 c=mix(vec3(.035,.035,.03),tile,gr);if(r>.965)c=vec3(.055,.052,.045)*(.7+.6*n2(p*160.));
  float ed=smoothstep(.12,.05,e)*gr;c+=ed*.05*step(f.y,.5);
  vec2 q=p-vec2(0.,${TUBE});float d=length(vec2(max(abs(q.x)-.085,0.),q.y));
  float fall=.0145/(d*d+.0135),dn=smoothstep(-.006,.03,q.y);
  float gls=exp(-pow(q.x/(.05+.10*q.y),2.))*smoothstep(.5,.0,q.y)*gr*(.55+.45*n2(i*7.3));
  vec3 L=vec3(.93,1.,.86);vec3 o=c*(L*fall*dn*1.15*lit+vec3(.010,.013,.012)+vec3(.012,.015,.018)*lit)+L*gls*.055*lit*dn;
  /* pipe down the right side */
  float px=(p.x-asp*.40)/.011;if(abs(px)<1.){float s=sqrt(1.-px*px);o=vec3(.10,.095,.085)*(s*.35+pow(max(0.,1.-abs(px+.55)*2.2),2.)*1.3)*(fall*lit*1.4+.03)*(.6+.5*n2(vec2(p.x*90.,p.y*30.)));if(abs(fract(p.y*3.1)-.5)<.018)o*=1.7;}
  else o*=1.-.5*smoothstep(2.4,1.,abs(px-.5));
  /* lamp: tin hood and tube */
  float hx=abs(p.x);if(hx<.118&&p.y>${TUBE}-.021&&p.y<${TUBE}-.004)o=vec3(.05,.052,.048)*(.5+1.2*smoothstep(${TUBE}-.004,${TUBE}-.02,p.y));
  float tb=length(vec2(max(hx-.096,0.),q.y))/.0042;o=mix(o,mix(vec3(.05),vec3(1.6,1.7,1.5),lit)*(hx>.09?.35:1.),smoothstep(1.15,.8,tb));
  o+=L*lit*.0011/(d*d+.0011)*.55*dn;
  for(int k=0;k<14;k++){float j=float(k);vec2 m=vec2(fract(h1(vec2(j,1.))+T*.006*(h1(vec2(j,2.))-.5)+.02*sin(T*.4+j))-.5,.16+.42*fract(h1(vec2(j,3.))+T*.010*(.4+h1(vec2(j,4.)))));m.x*=.44;o+=L*lit*.16*smoothstep(.0017,.0004,length(p-m))*(.3+.7*h1(vec2(j,5.)));}
  gl_FragColor=vec4(pow(o,vec3(.62)),1.);}`,
    -30,
  );
  /* Teja */
  const U = {
    A: { value: tex('teja.webp', 1) },
    F: { value: tex('teja-face.webp') },
    M: { value: tex('teja-move.png') },
    P: { value: tex('teja-hold.webp', 1) },
    hold: { value: 0 },
    look: { value: new THREE.Vector2() },
    ang: { value: 0 },
    w: { value: new THREE.Vector4() },
    bob: { value: 0 },
    br: { value: 0 },
    lean: { value: 0 },
  };
  const body = quad(
    `varying vec2 u;uniform sampler2D A,F,M,P;uniform float hold;uniform vec2 look;uniform vec4 w;uniform float asp,lit,ang,bob,br,lean;
 const vec2 SZ=vec2(1080.,1440.);const vec4 B=vec4(380.,330.,400.,410.);
 vec2 tl(float i,vec2 q){return (vec2(mod(i,2.),floor(i*.5))+clamp(q,.004,.996))*.5;}
 vec2 mv(float i,vec2 q){vec2 a=tl(i,q);return (texture2D(M,vec2(a.x,1.-a.y)).rg-.5)*80.;}
 vec3 fc(float i,vec2 q){vec2 a=tl(i,q);return texture2D(F,vec2(a.x,1.-a.y)).rgb;}
 float el(vec2 p,vec2 c,vec2 r){return length((p-c)/r);}
 float bx(vec2 p,vec2 c,vec2 h){vec2 d=abs(p-c)-h+22.;return 1.-smoothstep(-2.,2.,length(max(d,0.))-22.);}
 void main(){float H=.462*(1.+lean*.035);vec2 p=(vec2((u.x-.5)*asp,1.-u.y)-vec2(-.0075,.156+lean*.004))/H*1440.+vec2(540.,0.);
  if(p.x<2.||p.x>1078.||p.y<2.||p.y>1438.)discard;
  float d=el(p,vec2(558.,430.),vec2(300.,350.)),hm=1.-smoothstep(.80,1.20,d);
  vec2 pv=vec2(545.,760.),r=p-pv;float a=-ang*hm;p=pv+vec2(r.x*cos(a)-r.y*sin(a),r.x*sin(a)+r.y*cos(a));
  p.y-=bob*hm;p.y+=br*(1.-hm)*smoothstep(1300.,820.,p.y);
  float z=sqrt(max(0.,1.-d*d))+.3*exp(-pow(el(p,vec2(569.,510.),vec2(58.,80.)),2.));
  p-=look*vec2(27.,17.)*(z-.15)*hm;
  vec2 q=(p-B.xy)/B.zw;vec3 c;float al;
  if(q.x>0.&&q.x<1.&&q.y>0.&&q.y<1.){
   vec2 D=vec2(0.);for(int k=0;k<4;k++){vec2 s=q-D/B.zw;D=w.x*mv(0.,s)+w.y*mv(1.,s)+w.z*mv(2.,s)+w.w*mv(3.,s);}
   vec2 s=q-D/B.zw,ps=p-D;c=texture2D(A,vec2(ps.x,SZ.y-ps.y)/SZ).rgb;al=texture2D(A,vec2(p.x,SZ.y-p.y)/SZ).a;
   float mo=1.-smoothstep(.72,1.,el(s*B.zw,vec2(182.,275.),vec2(118.,82.)));
   vec3 k=w.xyz;k=smoothstep(.0,.34,k)*(k+.12)*1.6;vec2 E=q-(w.x*mv(0.,s)+w.y*mv(1.,s)+w.z*mv(2.,s)+w.w*mv(3.,s))/B.zw;float sm=k.x+k.y+k.z;if(sm>1.)k/=sm;
   vec3 m=c*(1.-min(sm,1.))+k.x*fc(0.,E+mv(0.,s)/B.zw)+k.y*fc(1.,E+mv(1.,s)/B.zw)+k.z*fc(2.,E+mv(2.,s)/B.zw);c=mix(c,m,mo);
   float bw=smoothstep(0.,.10,s.x)*smoothstep(1.,.90,s.x)*smoothstep(0.,.06,s.y)*smoothstep(.55,.42,s.y);c=mix(c,fc(3.,E+mv(3.,s)/B.zw),bw*smoothstep(.1,.9,w.w));
  }else{vec4 t=texture2D(A,vec2(p.x,SZ.y-p.y)/SZ);c=t.rgb;al=t.a;}
  if(hold>.5&&p.y>700.){vec4 t=texture2D(P,vec2(p.x/1080.,(1440.-p.y)/740.));float k=smoothstep(712.,775.,p.y);c=mix(c,t.rgb,k);al=mix(al,t.a,k);}
  float ln=max(bx(p,vec2(495.,468.),vec2(53.,42.)),bx(p,vec2(655.,482.),vec2(51.,42.)));
  float gl=fract((p.x+p.y*.55)/560.-look.x*.35+.18);float gx=ln*(smoothstep(.30,.36,gl)*smoothstep(.47,.41,gl)*.11+smoothstep(.50,.52,gl)*smoothstep(.56,.54,gl)*.08);
  /* the tube is above him, the counter below stays dark */
  float dn=1.-.62*smoothstep(560.,1250.,p.y);vec3 lt=vec3(.97,1.,.93)*lit*1.12*dn*(1.+look.x*(p.x-558.)/600.*.14*hm);
  vec3 o=c*lt+c*vec3(.075,.085,.095)+vec3(.9,1.,.92)*gx*(.35+.65*lit);
  gl_FragColor=vec4(o,al*smoothstep(1438.,1425.,p.y));}`,
    -20,
    U,
    false,
    true,
  );
  /* steel counter, with the bars mirrored in it */
  quad(
    `varying vec2 u;uniform float asp,lit,T,wet;uniform vec4 bp[4];uniform vec3 bc[4];${N2}
 void main(){vec2 p=vec2((u.x-.5)*asp,1.-u.y);if(p.y<${BACK})discard;vec3 L=vec3(.93,1.,.86);vec3 o;
  if(p.y<${EDGE}){float t=(p.y-${BACK})/(${EDGE}-${BACK});vec2 s=vec2(p.x/(.55+.45*t),t);
   float br=n2(vec2(s.x*14.,s.y*420.))*.5+n2(vec2(s.x*40.,s.y*900.))*.5,sc=smoothstep(.74,.80,n2(vec2(s.x*60.+s.y*30.,s.y*16.-s.x*50.)))*.5,gm=f2(s*vec2(7.,5.));
   vec3 c=vec3(.105,.112,.105)*(.72+.5*br)*(.7+.6*gm)+sc*.02;
   float st=exp(-pow(s.x/(.085+.02*br),2.))*(.30+.55*smoothstep(1.,.0,t));
   o=c*(lit*1.05+.10)+L*st*lit*.16*(.6+.7*br)*(1.+wet*.8);o*=1.-.55*smoothstep(.12,.26,abs(p.x));
   o*=.25+.75*smoothstep(0.,.10,t);
   for(int i=0;i<4;i++){vec4 b=bp[i];float dx=abs(p.x-b.x)/b.z,dy=p.y-b.y;
    float sh=smoothstep(1.35,.75,dx)*exp(-pow((dy+.004)/.017,2.));o*=1.-.88*sh*b.w;
    float rf=smoothstep(1.06,.80,dx+(br-.5)*.10)*smoothstep(-.002,.004,dy)*exp(-max(dy,0.)*(26.-wet*8.));o+=bc[i]*rf*b.w*(.30+.35*wet)*(lit*.9+.12)*(.65+.7*br);
    o+=bc[i]*b.w*.05*(lit+.1)*exp(-pow((p.x-b.x)/.16,2.))*exp(-pow(dy/.09,2.));}
  }else{float t=(p.y-${EDGE})/(1.-${EDGE});o=vec3(.030,.032,.030)*(1.-t)*(.4+lit*.8)*(.7+.6*n2(vec2(p.x*300.,p.y*8.)));}
  o+=L*exp(-pow((p.y-${EDGE})/.0016,2.))*(.10*lit+.012)*(1.-.7*smoothstep(.05,.24,abs(p.x)));
  gl_FragColor=vec4(pow(o,vec3(.74)),1.);}`,
    -10,
  );
  /* his forearm is a sheet of its own: the elbow stays, the hand goes where the bar goes */
  const Q = { g: { value: new THREE.Vector4(0, 0, 1, 0) } },
    ag = new THREE.PlaneGeometry(1, 1, 40, 40),
    arm = (tx, o) => {
      const m = new THREE.Mesh(
        ag,
        new THREE.ShaderMaterial({
          uniforms: { ...G, g: Q.g, K: { value: tx }, br: U.br, lean: U.lean },
          transparent: true,
          depthTest: false,
          depthWrite: false,
          vertexShader: `varying vec2 u;varying float py;uniform vec4 g;uniform float asp,br,lean;void main(){u=uv;vec2 p=vec2(40.+uv.x*560.,860.+(1.-uv.y)*540.);vec2 E=vec2(120.,1330.),d=vec2(430.,985.)-E;float t=dot(p-E,d)/dot(d,d),w=smoothstep(.04,.86,t);
   vec2 a=vec2(445.,972.),q=a+g.xy+(p-a)*mix(1.,g.z,.8);p=mix(p,q,w);py=p.y;p.y-=br*smoothstep(1300.,820.,p.y);float H=.462*(1.+lean*.035);vec2 s=(p-vec2(540.,0.))/1440.*H+vec2(-.0075,.156+lean*.004);gl_Position=vec4(s.x/asp*2.,1.-s.y*2.,0.,1.);}`,
          fragmentShader: `varying vec2 u;varying float py;uniform sampler2D K;uniform float lit;void main(){vec4 t=texture2D(K,u);float dn=1.-.62*smoothstep(560.,1250.,py);gl_FragColor=vec4(t.rgb*(vec3(.97,1.,.93)*lit*1.12*max(dn,.52)+vec3(.075,.085,.095)),t.a);}`,
        }),
      );
      m.renderOrder = o;
      m.frustumCulled = false;
      m.visible = false;
      scene.add(m);
      return m;
    };
  const a1 = arm(tex('teja-arm.webp', 1), -15),
    a2 = arm(tex('teja-fingers.webp', 1), 50);
  /* dust in the picture, same over everyone */
  quad(
    `varying vec2 u;uniform float asp,T,lit;${N2}void main(){vec2 p=(u-.5)*vec2(asp,1.);vec2 gp=floor(gl_FragCoord.xy)+floor(T*14.)*vec2(37.,17.);gp=floor(gp/1.35);float g=fract(52.9829189*fract(dot(mod(gp,997.),vec2(.06711056,.00583715)))+fract(sin(dot(mod(gp,613.),vec2(12.9898,78.233)))*43758.5453));float v=smoothstep(.32,.70,length(p*vec2(1.2,1.)));float ui=smoothstep(${1 - EDGE},${1.02 - EDGE},u.y)*(1.-smoothstep(.862,.885,u.y));gl_FragColor=vec4(vec3(g>.5?.85:0.)*(1.-v),abs(g-.5)*.135*(1.-v*.6)*ui+v*.42);}`,
    100,
    {},
    true,
  );
  const lx = new Sp(0, 42, 10),
    ly = new Sp(0, 42, 10),
    an = new Sp(0, 36, 8.5),
    bw = new Sp(0, 70, 13),
    bb = new Sp(0, 120, 14),
    le = new Sp(0, 30, 10),
    V = new THREE.Vector3(),
    W = [0, 0, 0],
    mo = [0, 0, 0];
  let held = 0,
    want2 = 0,
    cut = 0,
    T = 0,
    shake = 9,
    nod = 9,
    near = 0,
    L = 0,
    tgt = 0,
    fl = 9,
    idle = 6,
    was = '',
    wet = 0;
  return {
    G,
    U,
    get light() {
      return L;
    },
    no() {
      shake = 0;
    },
    get held() {
      return held;
    },
    hold(v, now) {
      if (v === want2 && v === held) return;
      want2 = v;
      if (now) held = v;
      else {
        fl = 0;
        cut = 0.05;
      }
    },
    hit(k) {
      an.v += (k % 2 ? 1 : -1) * 0.3;
      bb.v -= 48;
    },
    tick(dt, s) {
      if (n < 6) return;
      T += dt;
      G.T.value = calm ? 0 : T % 60;
      const { mode, tilt, asp, cam, bars } = s;
      G.asp.value = asp;
      const want =
        {
          home: s.open ? 1 : s.empty ? 0.5 : 0.1,
          peel: 0.95,
          falling: 1,
          play: 1,
          ask: 0.9,
          wash: 1,
          gone: 1,
          ready: 0.62,
          rec: 0.5,
          wrap: 0.62,
          intro: 0.05,
          write: 0.7,
          excuse: 0.95,
          check: 0.75,
          when: 0.85,
        }[mode] ?? 1;
      if (want > tgt + 0.35) fl = 0;
      tgt = want;
      fl += dt;
      idle -= dt;
      if (idle < 0) {
        idle = 9 + Math.random() * 12;
        if (want > 0.6) fl = 0.3;
      }
      if (want2 !== held && (calm || (fl >= 0.17 && fl < 0.5))) {
        held = want2;
      }
      const dip = calm
        ? 1
        : want2 !== held
          ? fl < 0.05
            ? 0.7
            : 0.02
          : cut > 0
            ? ((cut -= dt), 0.02)
            : fl < 0.09
              ? 0.75
              : fl < 0.19
                ? 0.15
                : fl < 0.3
                  ? 0.8
                  : fl < 0.38
                    ? 0.35
                    : 1;
      L = mix(L, tgt * dip, 1 - Math.exp(-dt * (fl < 0.5 ? 38 : 9)));
      G.lit.value = L;
      wet = mix(wet, mode === 'wash' || mode === 'gone' ? 1 : 0, 1 - Math.exp(-dt * 2.5));
      G.wet.value = wet;
      for (let i = 0; i < 4; i++) {
        const v = G.bp.value[i],
          b = bars[i];
        if (!b) {
          v.w = 0;
          continue;
        }
        V.set(b.g.position.x, b.g.position.y - 1.4 * b.g.scale.y, b.g.position.z).project(cam);
        const x = V.x * 0.5 * asp,
          y = 0.5 - V.y * 0.5;
        V.set(b.g.position.x + b.g.scale.x, b.g.position.y, b.g.position.z).project(cam);
        v.set(
          x,
          Math.max(y, BACK + 0.02),
          Math.max(0.004, Math.abs(V.x * 0.5 * asp - x)),
          b.g.visible ? clamp(b.g.scale.x * 9 - 0.1) : 0,
        );
        G.bc.value[i].copy(b.soap.material.color);
      }
      U.hold.value = held;
      body.visible = !away;
      a1.visible = a2.visible = !!held && !away;
      if (held && s.hb) {
        const q = s.hb.g;
        V.set(q.position.x - 0.46 * q.scale.x, q.position.y + 1.4 * q.scale.y, q.position.z).project(cam);
        const H = 0.462 * (1 + U.lean.value * 0.035),
          ax = ((V.x * 0.5 * asp + 0.0075) / H) * 1440 + 540,
          ay = ((0.5 - V.y * 0.5 - 0.156 - U.lean.value * 0.004) / H) * 1440;
        V.set(q.position.x + q.scale.x, q.position.y, q.position.z).project(cam);
        const x1 = V.x * 0.5 * asp;
        V.set(q.position.x - q.scale.x, q.position.y, q.position.z).project(cam);
        const hw = (x1 - V.x * 0.5 * asp) * 0.5;
        this.grip = [ax, ay, hw];
        Q.g.value.set(ax - GRIP[0], ay - GRIP[1], hw / GRIP[2], 0);
      }
      const f = mode === 'play' && s.playing,
        hand = Math.abs(tilt[0]) + Math.abs(tilt[1]) > 0.01;
      near = mix(near, hand ? 1 : 0, 1 - Math.exp(-dt * 6));
      let X = tilt[0] * near + (1 - near) * Math.sin(T * 0.43) * 0.3,
        Y = tilt[1] * 0.7 * near + (1 - near) * Math.sin(T * 0.31 + 1) * 0.2,
        A = Math.sin(T * 0.37) * 0.012,
        G2 = 0,
        E = 0;
      if (mode === 'peel' || mode === 'falling') {
        X = mix(X, (s.peel - 0.5) * 1.1, 0.7);
        Y = 0.6;
      }
      if (mode === 'wash') Y = 0.65;
      if (mode === 'gone') {
        Y = 0;
        G2 = 0.4;
        if (was !== 'gone') nod = 0;
      }
      if (mode === 'ask') {
        A = -0.055;
        Y = 0.25;
        X *= 0.4;
        G2 = 1;
        E = 1;
      }
      if (held) {
        X = -0.1;
        Y = 0.62;
        E = s.push ? 1.7 : 0.7;
        A = 0.02;
      }
      if (mode === 'excuse') {
        A = -0.05;
        Y = 0.2;
        X *= 0.5;
        G2 = 1;
        E = 1;
      }
      if (mode === 'write') {
        Y = 0.35;
        E = 0.6;
      }
      if (mode === 'rec') {
        A = 0.05 + Math.sin(T * 1.7) * 0.012;
        Y = 0.1 + Math.max(0, Math.sin(T * 2.3)) * 0.2;
        E = 0.8;
      }
      was = mode;
      if (f) {
        X = X * 0.45 + Math.sin(T * 1.3) * 0.2;
        Y = 0.04 + Math.sin(T * 1.9) * 0.1;
        A += Math.sin(T * 1.1) * 0.018;
        E = 0.5;
        if (s.mo) for (let i = 0; i < 3; i++) mo[i] = s.mo[i];
        else lips(s.who, s.at, mo);
      } else mo[0] = mo[1] = mo[2] = 0;
      if (shake < 1) {
        shake += dt * 1.15;
        X = Math.sin(shake * 17) * 0.95 * Math.sin(shake * Math.PI);
        lx.x = mix(lx.x, X, 0.5);
      }
      if (nod < 1) {
        nod += dt * 1.2;
        Y += Math.sin(nod * 12) * 0.7 * (1 - nod);
      }
      if (calm) X = Y = A = 0;
      lx.to = X;
      ly.to = Y;
      an.to = A;
      bw.to = G2;
      le.to = E;
      const k = 1 - Math.exp(-dt * (f ? 60 : 14));
      for (let i = 0; i < 3; i++) W[i] = mix(W[i], mo[i], k);
      U.w.value.set(W[0], W[1], W[2], clamp(bw.step(dt)));
      U.look.value.set(lx.step(dt), ly.step(dt));
      U.ang.value = an.step(dt);
      U.bob.value = bb.step(dt);
      U.lean.value = le.step(dt);
      U.br.value = calm ? 0 : Math.sin(T * 1.5) * 2.4;
    },
  };
}
