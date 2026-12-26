/* Runs the real APK on an emulator: does it start, does it draw, does the notification arrive while it is closed?
   Talks to the page over the WebView debugging port, so it needs the debug build. */
import { execSync, spawn } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';

const ID = 'io.github.tejabot5.tyler.soap';
const APK = 'android/app/build/outputs/apk/debug/app-debug.apk';
const sh = (c) => execSync(c, { encoding: 'utf8', maxBuffer: 1 << 26 });
const adb = (c) => sh(`adb shell ${c}`);
const nap = (s) => new Promise((ok) => setTimeout(ok, s * 1000));
mkdirSync('shots', { recursive: true });
const shot = (n) => writeFileSync(`shots/${n}.png`, execSync('adb exec-out screencap -p', { maxBuffer: 1 << 26 }));

let failed = 0;
const check = (what, ok, more = '') => {
  console.log(ok ? 'ok  ' : 'FAIL', what, more);
  if (!ok) failed++;
};

async function page() {
  for (let i = 0; i < 40; i++) {
    try {
      const pid = adb(`pidof ${ID}`).trim();
      sh(`adb forward tcp:9222 localabstract:webview_devtools_remote_${pid}`);
      const t = (await (await fetch('http://127.0.0.1:9222/json')).json()).find((t) => t.type === 'page');
      const ws = new WebSocket(t.webSocketDebuggerUrl);
      await new Promise((ok, no) => ((ws.onopen = ok), (ws.onerror = no)));
      let n = 0;
      return (code) =>
        new Promise((ok, no) => {
          ws.onclose = () => no(new Error('The app or the emulator went away'));
          const id = ++n;
          const on = (e) => {
            const m = JSON.parse(e.data);
            if (m.id !== id) return;
            ws.removeEventListener('message', on);
            ok(m.result?.exceptionDetails ? 'ERR ' + m.result.exceptionDetails.exception?.description : m.result?.result?.value);
          };
          ws.addEventListener('message', on);
          ws.send(
            JSON.stringify({ id, method: 'Runtime.evaluate', params: { expression: code, awaitPromise: true, returnByValue: true } }),
          );
        });
    } catch {
      await nap(3);
    }
  }
  throw new Error('The page never opened');
}
const until = async (js, code, s = 90) => {
  for (let i = 0; i < s; i++) {
    if ((await js(code)) === true) return true;
    await nap(1);
  }
  return false;
};

sh(`adb install -r -g ${APK}`);
spawn('sh', ['-c', 'adb logcat > shots/logcat.txt'], { detached: true, stdio: 'ignore' }).unref();
/* a smaller screen, because this one is drawn without a graphics card */
adb('wm size 540x1200');
adb('wm density 210');
adb(`am start -n ${ID}/.MainActivity`);
let js = await page();
check('the page starts', await until(js, "!!window.__t && __t.mode === 'intro'"), await js('navigator.userAgent'));
await nap(8);
shot('1-hello');
await js("document.querySelector('#a').click()");
await nap(20);
shot('2-home');
check('he pushes over an empty bar', await js("__t.mode === 'ready' && __t.items.length === 0"));
check('it knows it is on a phone', await js('Capacitor.isNativePlatform()'));
console.log('     insets', await js("getComputedStyle(document.querySelector('#top')).top + ' ' + innerWidth + 'x' + innerHeight"));

/* say something, with the app's own button */
const tap = (sel) => js(`document.querySelector('${sel}').click()`);
const top = () => js("document.querySelector('#top').innerText.replace(/\\s+/g, ' ')");
await tap('#m');
check('the microphone opens', await until(js, "__t.mode === 'rec'", 20), await top());
await nap(6);
shot('3-recording');
await tap('#m');
check('the voice comes back changed', await until(js, "document.querySelector('#top').innerText.startsWith('Now it')", 60), await top());
shot('3-voice');
/* a short spoken line, put in as if it had just been recorded: does listening work inside the app? */
const heard = await js(`(async () => { const v = { ok: 1, env: [], youB: await (await fetch('test-voice.mp3')).blob() };
  if (!v.youB.size) return 'no sample'; await __t.transcribe(v, __t.decode); return v.tongue + ' | ' + __t.saying(v) + ' | ' + Math.round(v.took) + ' ms'; })()`);
check('it writes down what was said', /raise|november/i.test(heard), heard);
await tap('#a');
await nap(3);
await tap('#a');
await nap(1);
await js("[...document.querySelectorAll('#sheet button')].find((b) => b.textContent.startsWith('Let him')).click()");
check('the voice is wrapped', await until(js, "__t.mode === 'home' && __t.items.length === 1", 60), await top());

/* leave a note for two minutes from now, on the real wheels, and close the app */
await tap('#b');
await js("(document.querySelector('#txt').value = 'Call Amma', document.querySelector('#txt').dispatchEvent(new Event('input')), 1)");
await nap(3);
shot('4-note');
await tap('#a');
await nap(2);
await tap('#opt button:nth-child(2)');
await nap(1);
await js('(__t.dial(Date.now() + 3 * 60000), __t.wheels(), 1)');
await nap(3);
shot('5-time');
console.log('     set to', await top());
await tap('#a');
check('the note is wrapped', await until(js, "__t.mode === 'home' && __t.items.length === 2", 60), await top());
await nap(3);
shot('6-shelf');
const due = await js("__t.items.find((o) => o.kind === 'text').at");
adb('input keyevent KEYCODE_HOME');
await nap(12);
adb(`am kill ${ID}`);
await nap(3);
const alive = sh(`adb shell pidof ${ID} || true`).trim();
check('Android has shut the app down', !alive, alive);
let seen = false;
for (let i = 0; i < 100 && !seen; i++) {
  await nap(3);
  seen = adb('dumpsys notification --noredact').includes('You left yourself something');
}
check('the notification arrives while the app is closed', seen, `${Math.round((Date.now() - due) / 1000)} seconds after the minute it was set for`);
adb('cmd statusbar expand-notifications');
await nap(4);
shot('7-notification');
adb('cmd statusbar collapse');
adb(`am start -n ${ID}/.MainActivity`);
await nap(4);
js = await page();
check('and he brings the note when you open it', await until(js, "!!window.__t && __t.mode === 'home' && __t.items[0].kind === 'text' && !!__t.items[0].today"));
await nap(12);
shot('8-back');
adb('input keyevent KEYCODE_BACK');
let front = true;
for (let i = 0; i < 20 && front; i++) {
  await nap(1);
  front = adb('dumpsys activity activities').split('\n').some((l) => l.includes('ResumedActivity') && l.includes(ID));
}
check('back leaves the app', !front);
const crash = sh('adb logcat -d -b crash');
check('nothing crashed', !crash.includes(ID), crash.slice(0, 800));
console.log(sh('adb logcat -d').split('\n').filter((l) => /Capacitor\/Console|chromium.*ERROR/.test(l)).slice(-15).join('\n'));

/* the build people install: smaller, and with no debugging port, so look at it from outside */
adb(`pm clear ${ID}`);
adb('logcat -c');
sh('adb install -r -g android/app/build/outputs/apk/release/app-release.apk');
adb(`am start -n ${ID}/.MainActivity`);
await nap(25);
shot('9-release-hello');
adb('input tap 270 1085');
await nap(20);
shot('10-release-home');
const log = sh('adb logcat -d');
check('the release build stays open', adb(`pidof ${ID} || true`).trim() !== '');
check('its phone parts answer', /Registered channel|createNotificationChannel|channel.*back/i.test(adb(`dumpsys notification | grep -A40 ${ID} || true`)));
check('it has no page errors', !/Uncaught|not implemented|FATAL EXCEPTION/.test(log), (log.match(/.*(Uncaught|not implemented|FATAL).*/g) || []).slice(0, 3).join(' | '));
process.exit(failed ? 1 : 0);
