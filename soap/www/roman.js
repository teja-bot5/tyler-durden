/* Telugu and Hindi script, written the way people type it on a phone: అమ్మకి ఫోన్ చెయ్యి -> ammaki phone cheyyi */
const words = (s) =>
  Object.fromEntries(
    s
      .trim()
      .split(/\s*;\s*/)
      .map((p) => p.split('='))
      .map(([k, v]) => [k.replace(/[\u200b-\u200d]/g, ''), v]),
  );
/* English words that come back in Telugu or Hindi letters */
const LOAN_TE = words(
  `ఫోన్=phone;ఫోను=phone;కాల్=call;కాల్స్=calls;ఆఫీస్=office;ఆఫీసు=office;మీటింగ్=meeting;కాలేజ్=college;కాలేజీ=college;కాలేజి=college;ప్రాజెక్ట్=project;ప్రాజెక్టు=project;స్కూల్=school;స్కూలు=school;బస్=bus;బస్సు=bus;కార్=car;కారు=car;బైక్=bike;ట్రైన్=train;టికెట్=ticket;టికెట్స్=tickets;మూవీ=movie;సినిమా=cinema;హాస్పిటల్=hospital;డాక్టర్=doctor;జాబ్=job;ఇంటర్వ్యూ=interview;రెజ్యూమ్=resume;ఎగ్జామ్=exam;ఎగ్జామ్స్=exams;టెస్ట్=test;క్లాస్=class;సార్=sir;మేడమ్=madam;మేడం=madam;బ్రో=bro;ఓకే=okay;ఓకె=okay;హాయ్=hi;హలో=hello;థాంక్స్=thanks;థాంక్యూ=thank you;సారీ=sorry;ప్లీజ్=please;బ్యాంక్=bank;మనీ=money;లోన్=loan;బిల్=bill;బిల్లు=bill;పేమెంట్=payment;రీఛార్జ్=recharge;జిమ్=gym;వర్క్=work;వర్కౌట్=workout;ఫుడ్=food;వాటర్=water;కాఫీ=coffee;టీ=tea;లంచ్=lunch;డిన్నర్=dinner;టిఫిన్=tiffin;బిర్యానీ=biryani;పార్టీ=party;బర్త్‌డే=birthday;బర్త్డే=birthday;గిఫ్ట్=gift;ఫ్రెండ్=friend;ఫ్రెండ్స్=friends;గర్ల్‌ఫ్రెండ్=girlfriend;ఫ్యామిలీ=family;హౌస్=house;రూమ్=room;రూమ్‌మేట్=roommate;రెంట్=rent;వెబ్‌సైట్=website;వెబ్సైట్=website;యాప్=app;కోడ్=code;కోడింగ్=coding;లాప్‌టాప్=laptop;ల్యాప్‌టాప్=laptop;ల్యాప్టాప్=laptop;మొబైల్=mobile;ఛార్జర్=charger;మెసేజ్=message;వాట్సాప్=whatsapp;ఇన్‌స్టాగ్రామ్=instagram;ఇన్స్టాగ్రామ్=instagram;వీడియో=video;వీడియోలు=videos;ఫోటో=photo;ఫోటోలు=photos;ఆన్‌లైన్=online;ఆన్లైన్=online;ఇంటర్నెట్=internet;ఈమెయిల్=email;మెయిల్=mail;టైమ్=time;టైం=time;డేట్=date;డే=day;వీక్=week;మంత్=month;ఇయర్=year;మార్నింగ్=morning;ఈవినింగ్=evening;నైట్=night;లేట్=late;ఫస్ట్=first;లాస్ట్=last;నెక్స్ట్=next;ప్లాన్=plan;ఐడియా=idea;ప్రాబ్లమ్=problem;ప్రాబ్లం=problem;టెన్షన్=tension;సీరియస్=serious;సూపర్=super;బెస్ట్=best;గుడ్=good;బ్యాడ్=bad;న్యూ=new;రిమైండర్=reminder;నోట్=note;బుక్=book;బుక్స్=books;పెన్=pen;గేమ్=game;గేమ్స్=games;క్రికెట్=cricket;సాంగ్=song;మ్యూజిక్=music;షాప్=shop;షాపింగ్=shopping;మార్కెట్=market;ఆర్డర్=order;కంపెనీ=company;మేనేజర్=manager;టీమ్=team;క్లయింట్=client;సబ్మిట్=submit;డెడ్‌లైన్=deadline;ఫైనల్=final;సెమిస్టర్=semester;పాస్=pass;ఫెయిల్=fail;స్టార్ట్=start;స్టాప్=stop;చెక్=check;సెండ్=send;కంప్లీట్=complete;ఫినిష్=finish;సేవ్=save;హెల్ప్=help;లైఫ్=life;హ్యాపీ=happy;లవ్=love;మిస్=miss;పోస్ట్=post;వాయిస్=voice;సోప్=soap;ట్యాబ్లెట్=tablet;మెడిసిన్=medicine;పెట్రోల్=petrol;రోడ్=road;రోడ్డు=road;హోటల్=hotel;ట్రిప్=trip;ఫ్లైట్=flight;బ్యాగ్=bag;కీ=key;లాక్=lock;ఫుల్=full;హాఫ్=half;ప్రాక్టీస్=practice;షో=show;టీవీ=TV`,
);
const LOAN_HI =
  words(`फोन=phone;फ़ोन=phone;कॉल=call;काल=call;ऑफिस=office;ऑफ़िस=office;आफिस=office;मीटिंग=meeting;कॉलेज=college;प्रोजेक्ट=project;स्कूल=school;बस=bas;कार=car;बाइक=bike;ट्रेन=train;टिकट=ticket;मूवी=movie;फिल्म=film;हॉस्पिटल=hospital;डॉक्टर=doctor;जॉब=job;इंटरव्यू=interview;एग्जाम=exam;टेस्ट=test;क्लास=class;सर=sir;मैडम=madam;ब्रो=bro;ओके=okay;हाय=hi;हेलो=hello;हैलो=hello;थैंक्स=thanks;सॉरी=sorry;प्लीज=please;बैंक=bank;बिल=bill;पेमेंट=payment;रिचार्ज=recharge;जिम=gym;पार्टी=party;बर्थडे=birthday;गिफ्ट=gift;फ्रेंड=friend;फ्रेंड्स=friends;फैमिली=family;रूम=room;वेबसाइट=website;ऐप=app;लैपटॉप=laptop;मोबाइल=mobile;मैसेज=message;मेसेज=message;व्हाट्सएप=whatsapp;वीडियो=video;फोटो=photo;ऑनलाइन=online;इंटरनेट=internet;ईमेल=email;टाइम=time;डेट=date;प्लान=plan;आइडिया=idea;प्रॉब्लम=problem;टेंशन=tension;गेम=game;क्रिकेट=cricket;म्यूजिक=music;शॉपिंग=shopping;ऑर्डर=order;कंपनी=company;टीम=team;चेक=check;हैप्पी=happy;लव=love;मेडिसिन=medicine;होटल=hotel;चार्जर=charger;कॉफी=coffee;
मैं=main;में=mein;नहीं=nahi;हैं=hain;है=hai;हूँ=hoon;हूं=hoon;हाँ=haan;हां=haan;यह=yeh;ये=ye;वह=woh;वो=woh;क्या=kya;क्यों=kyun;क्यूं=kyun;और=aur;बहुत=bahut;ज्यादा=zyada;ज़्यादा=zyada;कुछ=kuch;अच्छा=accha;अच्छे=acche;अच्छी=acchi;मुझे=mujhe;तुझे=tujhe;तुम्हें=tumhe;हमें=humein;हम=hum;तुम=tum;अपना=apna;अपने=apne;अपनी=apni;घर=ghar;पर=par;कल=kal;अब=ab;तब=tab;जब=jab;सब=sab;मत=mat;कर=kar;रहा=raha;रहे=rahe;रही=rahi;कहाँ=kahan;कहां=kahan;यहाँ=yahan;यहां=yahan;वहाँ=wahan;वहां=wahan;माँ=maa;मां=maa;पापा=papa;जी=ji;भी=bhi;की=ki;थी=thi;दो=do;लिए=liye;गया=gaya;गए=gaye;गई=gayi;कोई=koi;ज़रूर=zaroor;जरूर=zaroor;जरूरी=zaroori;दवाई=dawai;रुपये=rupaye;रुपए=rupaye;पैसे=paise;पैसा=paisa;दिया=diya;किया=kiya;लिया=liya;क्योंकि=kyunki;लेकिन=lekin;सुबह=subah;शाम=shaam;रात=raat;खाना=khana;जाना=jaana;आना=aana;बोलना=bolna;याद=yaad;भाई=bhai;भूल=bhool;भूलना=bhoolna;पूरा=poora;चाहिए=chahiye;चाहिये=chahiye;मेन्यू=menu;साइड=side;आर्डर=order`);
/* both blocks lay their letters out the same way, so one table of offsets serves both */
const CON = {
  0x15: 'k',
  0x16: 'kh',
  0x17: 'g',
  0x18: 'gh',
  0x19: 'n',
  0x1a: 'ch',
  0x1b: 'ch',
  0x1c: 'j',
  0x1d: 'jh',
  0x1e: 'n',
  0x1f: 't',
  0x20: 'th',
  0x21: 'd',
  0x22: 'dh',
  0x23: 'n',
  0x24: 't',
  0x25: 'th',
  0x26: 'd',
  0x27: 'dh',
  0x28: 'n',
  0x29: 'n',
  0x2a: 'p',
  0x2b: 'ph',
  0x2c: 'b',
  0x2d: 'bh',
  0x2e: 'm',
  0x2f: 'y',
  0x30: 'r',
  0x31: 'r',
  0x32: 'l',
  0x33: 'l',
  0x34: 'l',
  0x35: 'v',
  0x36: 'sh',
  0x37: 'sh',
  0x38: 's',
  0x39: 'h',
  0x58: 'q',
  0x59: 'kh',
  0x5a: 'g',
  0x5b: 'z',
  0x5c: 'd',
  0x5d: 'dh',
  0x5e: 'f',
};
const VOW = {
  0x05: 'a',
  0x06: 'A',
  0x07: 'i',
  0x08: 'I',
  0x09: 'u',
  0x0a: 'U',
  0x0b: 'ru',
  0x0d: 'e',
  0x0e: 'e',
  0x0f: 'e',
  0x10: 'ai',
  0x11: 'o',
  0x12: 'o',
  0x13: 'o',
  0x14: 'au',
};
const SIGN = {
  0x3e: 'A',
  0x3f: 'i',
  0x40: 'I',
  0x41: 'u',
  0x42: 'U',
  0x43: 'ru',
  0x44: 'ru',
  0x45: 'e',
  0x46: 'e',
  0x47: 'e',
  0x48: 'ai',
  0x49: 'o',
  0x4a: 'o',
  0x4b: 'o',
  0x4c: 'au',
};
const NUKTA = { k: 'q', g: 'g', j: 'z', ph: 'f', d: 'd', dh: 'dh' };
/* a word as syllables: the consonants before a vowel, the vowel, and whether that vowel was written or only implied */
function split(w, base) {
  const S = [];
  let on = [];
  const push = (v, own) => {
    S.push({ on, v, own, n: '' });
    on = [];
  };
  for (let i = 0; i < w.length; i++) {
    const c = w.charCodeAt(i) - base;
    if (CON[c]) {
      let k = CON[c];
      if (w.charCodeAt(i + 1) - base === 0x3c) {
        k = NUKTA[k] || k;
        i++;
      }
      on.push({ k, c });
      const nx = w.charCodeAt(i + 1) - base;
      if (nx === 0x4d) i++;
      else if (SIGN[nx]) {
        push(SIGN[nx], true);
        i++;
        /* Telugu writes ai as e + a length mark */
        if (w.charCodeAt(i + 1) - base === 0x56) {
          S[S.length - 1].v = 'ai';
          i++;
        }
      } else push('a', false);
    } else if (VOW[c]) push(VOW[c], true);
    else if ((c === 1 || c === 2) && S.length) S[S.length - 1].n = c === 1 ? '~' : 'n';
    else if (c === 3 && S.length) S[S.length - 1].n = 'h';
    else if (c >= 0x66 && c <= 0x6f) push(String(c - 0x66), true);
  }
  return { S, tail: on };
}
const nasal = (s, next) =>
  !s.n ? '' : s.n === 'h' ? 'h' : s.n === '~' ? 'n' : next && /^[pbm]/.test(next) ? 'm' : 'n';
function telugu(w) {
  const { S, tail } = split(w, 0xc00);
  const cl = (on, first, after) =>
    on
      .map((o, i) => {
        const twin = (on[i + 1] && on[i + 1].c === o.c) || (on[i - 1] && on[i - 1].c === o.c);
        const alone = on.length === 1;
        if (o.c === 0x24) return (alone && !after) || (on[i - 1] && on[i - 1].c === 0x24) ? 'th' : 't';
        if (o.c === 0x26) return twin ? 'd' : 'dh';
        if (o.c === 0x1a && on[i + 1] && on[i + 1].c === 0x1a) return 'c';
        if (o.c === 0x15 && on[i + 1] && on[i + 1].c === 0x37) return 'k';
        if (o.c === 0x1c && on[i + 1] && on[i + 1].c === 0x1e) return 'g';
        return o.k;
      })
      .join('');
  let r = '';
  S.forEach((s, i) => {
    const nx = S[i + 1] ? S[i + 1].on : tail,
      mixed = nx.length > 1 && nx[0].c !== nx[1].c,
      first = i === 0;
    const v =
      {
        A: first && !mixed && (S.length > 1 || tail.length) ? 'aa' : 'a',
        I: first ? 'ee' : 'i',
        U: first ? 'oo' : 'u',
      }[s.v] || s.v;
    const last = i === S.length - 1 && !tail.length;
    r += cl(s.on, first, i > 0 && !!S[i - 1].n) + v + (last && s.n === 'n' ? 'm' : nasal(s, nx[0] && nx[0].k));
  });
  return r + cl(tail);
}
function hindi(w) {
  const { S, tail } = split(w, 0x900);
  const L = S.length;
  /* the unwritten a drops at the end of a word, and between two spoken syllables */
  const mute = S.map(
    (s, i) =>
      !s.own &&
      !s.n &&
      (s.on.length < 2 || ![0x2f, 0x30, 0x35, 0x28].includes(s.on[s.on.length - 1].c)) &&
      i > 0 &&
      i === L - 1 &&
      !tail.length,
  );
  for (let i = L - 2; i > 0; i--)
    if (!S[i].own && !S[i].n && S[i].on.length === 1 && !mute[i + 1] && !mute[i - 1] && S[i + 1].on.length === 1)
      mute[i] = true;
  const live = mute.filter((m) => !m).length;
  let r = '';
  S.forEach((s, i) => {
    const nx = S[i + 1] ? S[i + 1].on : tail,
      closed = live === 1 && (nx.length || s.n);
    const v = mute[i]
      ? ''
      : { A: closed || (i === 0 && !s.on.length) ? 'aa' : 'a', I: closed ? 'ee' : 'i', U: closed ? 'oo' : 'u' }[s.v] ||
        s.v;
    r +=
      s.on.map((o, j) => (o.c === 0x1a && s.on[j + 1] && /^ch/.test(s.on[j + 1].k) ? 'c' : o.k)).join('') +
      v +
      nasal(s, nx[0] && nx[0].k);
  });
  return r + tail.map((o) => o.k).join('');
}
const ENDS = 'లోని నుంచి నుండి వరకు కోసం లోకి లో కి కు ని ను తో గా లు ల కే నే'.split(' ');
function one(w) {
  const te = /[\u0c00-\u0c7f]/.test(w),
    hi = /[\u0900-\u097f]/.test(w);
  if (!te && !hi) return w;
  const bare = w.replace(/[\u200b-\u200d]/g, ''),
    D = te ? LOAN_TE : LOAN_HI,
    hit = D[w] || D[bare];
  if (hit) return hit;
  if (te)
    for (const e of ENDS)
      if (bare.endsWith(e) && bare.length > e.length + 1) {
        const b = D[bare.slice(0, -e.length)];
        if (b) return e === 'లు' ? b + 's' : b + ' ' + telugu(e);
      }
  return te ? telugu(bare) : hindi(bare);
}
export const roman = (t) =>
  t
    .normalize('NFC')
    .replace(/[।॥]/g, '.')
    .replace(/[\u0c00-\u0c7f\u0900-\u097f\u200c\u200d]+/g, one);
