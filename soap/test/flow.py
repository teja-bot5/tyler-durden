"""Plays the whole app in a headless browser: leave a voice, leave a note, let days pass, get them back.

    pip install playwright && playwright install chromium && python3 test/flow.py
"""
import functools
import http.server
import pathlib
import threading

from playwright.sync_api import sync_playwright

WWW = pathlib.Path(__file__).parent.parent / 'www'
DAY = 86_400_000


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass


server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(Quiet, directory=str(WWW)))
threading.Thread(target=server.serve_forever, daemon=True).start()
URL = f'http://127.0.0.1:{server.server_port}/'

# The clock can be moved forward, and film time and page timers advance together.
SETUP = """
(() => { const D = Date, off = () => +(localStorage.off || 0);
  window.Date = class extends D { constructor(...a) { if (a.length) super(...a); else super(D.now() + off()); }
    static now() { return D.now() + off(); } }; })();
window.__man = true;
(() => { const q = []; let now = 0, id = 1e6; window.__rs = window.setTimeout.bind(window);
  window.setTimeout = (f, t = 0) => { q.push({ f, t: now + t, id: ++id }); return id; };
  window.clearTimeout = i => { const k = q.findIndex(x => x.id === i); if (k >= 0) q.splice(k, 1); };
  window.__adv = dt => { now += dt * 1000;
    for (;;) { q.sort((a, b) => a.t - b.t); if (!q.length || q[0].t > now) break; q.shift().f(); } }; })();
"""


def check(what, ok):
    print('ok  ' if ok else 'FAIL', what, flush=True)
    assert ok, what


with sync_playwright() as p:
    browser = p.chromium.launch(args=[
        '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
        '--autoplay-policy=no-user-gesture-required',
        '--use-fake-ui-for-media-stream', '--use-fake-device-for-media-stream'])
    context = browser.new_context(viewport={'width': 300, 'height': 600}, permissions=['microphone'])
    context.add_init_script(SETUP)
    page = context.new_page()
    errors = []

    def load():
        # A new tab each time, like a phone that closed the app and opened it again.
        global page, js
        old, page = page, context.new_page()
        old.close()
        page.set_default_timeout(120_000)
        page.on('pageerror', lambda e: errors.append(str(e)))
        js = page.evaluate
        page.goto(URL, wait_until='commit')
        page.wait_for_function('window.__t')
        page.wait_for_timeout(1500)

    def go(seconds, fps=20):
        js(f'(() => {{ for (let i = 0; i < {round(seconds * fps)}; i++) {{ __adv(1 / {fps}); __t.tick(1 / {fps}); }} }})()')

    def click(sel):
        js('s => document.querySelector(s).click()', sel)

    def row(text):
        js("t => [...document.querySelectorAll('#sheet button')].find(b => b.textContent.startsWith(t)).click()", text)
        go(0.3)

    def type_(text):
        js("t => { const q = document.querySelector('#txt'); q.value = t; q.dispatchEvent(new Event('input')); }", text)
        go(0.4)

    def saved():
        js('__t.line')
        page.wait_for_timeout(400)

    def items():
        return js('__t.items.map(o => ({ kind: o.kind, today: !!o.today, at: o.at || 0, made: o.made, ex: o.ex.length, '
                  'voice: !!(o.v && o.v.youB && o.v.himB) }))')

    def record(start='#m'):
        click(start)
        for _ in range(40):
            if js('__t.mode').endswith('rec'):
                break
            page.wait_for_timeout(200)
        for _ in range(9):
            page.wait_for_timeout(200)
            go(0.2)
        js("window.dispatchEvent(new Event('resize'))")
        check('the stop key stays while recording', js("document.querySelector('#m').className") == 'hot stop')
        click('#m')
        page.wait_for_timeout(3000)
        for _ in range(20):
            if not js("document.querySelector('#top').innerText").startswith('One second'):
                break
            page.wait_for_timeout(500)
        go(0.5)

    load()
    check('first run says hello', js('__t.mode') == 'intro')
    click('#a')
    go(3)
    check('he pushes over an empty bar, nothing recorded for you', js('__t.mode') == 'ready' and items() == [])
    check('his hand has let go', js('__t.he.held') == 0)
    click('#x')
    go(0.5)
    click('#a')
    go(0.4)
    click('#x')
    go(3)
    click('#a')
    go(0.5)
    check('closing it half way through the push breaks nothing', js('__t.mode') == 'ready')
    go(3)
    record()
    check('recording gets a changed tone', js("document.querySelector('#top').innerText").startswith('Now it'))
    click('#fix')
    go(0.3)
    type_('అమ్మకి ఫోన్ చెయ్యి')
    click('#a')
    go(0.3)
    check('Telugu is carved in English letters', js('__t.saying(__t.cur().v)') == 'ammaki phone cheyyi')
    click('#a')
    go(1)
    click('#a')
    go(0.4)
    go(6)
    v = items()[0]
    hour = js('t => new Date(t).getHours()', v['at'])
    check('he picks a time within the week', DAY / 72 < v['at'] - v['made'] < 7.1 * DAY)
    check('never at night', 8 <= hour < 23)

    js('__t.go.record()')
    go(1)
    click('#b')
    go(0.5)
    type_('అమ్మకి ఫోన్ చెయ్యి')
    click('#a')
    go(0.6)
    js('__t.go.setWay(1)')
    go(0.4)
    if js('new Date().getHours()') > 0:
        js('(() => { __t.dial(Date.now() - 3600000); __t.wheels(); })()')
        go(1.2)
        click('#a')
        go(0.3)
        check('a time that has gone is refused', js('__t.mode') == 'when' and 'gone' in js("document.querySelector('#top').innerText"))
    js('(() => { window.__w = Date.now() + 5 * 60000; __t.dial(__w); __t.wheels(); })()')
    go(1.2)
    click('#a')
    go(6)
    n = next(i for i in items() if i['kind'] == 'text')
    check('a picked time is kept to the minute', n['at'] == js('Math.floor(__w / 60000) * 60000'))
    k = js("__t.items.findIndex(o => o.kind === 'text')")
    js(f'__t.pos.set({k})')
    go(0.3)
    click('#a')
    go(0.8)
    js('__t.cur().peel.to = 1')
    go(1.8)
    check('unwrapping it starts him off', js('__t.mode') == 'play')
    click('#a')
    go(2)
    n2 = next(i for i in items() if i['kind'] == 'text')
    check('opening it early changes nothing', js('__t.mode') == 'home' and n2['at'] == n['at'] and not n2['today'])
    saved()

    load()
    go(3)
    check('everything survives a restart', sorted(i['kind'] for i in items()) == ['text', 'voice'])
    check('with its words', js("__t.items.filter(o => o.v).map(o => __t.saying(o.v))") == ['ammaki phone cheyyi'])
    check('with both voices', next(i for i in items() if i['kind'] == 'voice')['voice'])
    check('and no hello again', js('__t.mode') == 'home')

    js('localStorage.off = 5 * 60000')
    go(6)
    check('five minutes later the note is on the counter', [i['kind'] for i in items() if i['today']] == ['text'])
    js(f'localStorage.off = 8 * {DAY}')
    go(6)
    check('both come back when their day comes', all(i['today'] for i in items()))
    saved()
    load()
    go(4)
    check('the newest is handed over first', items()[0]['kind'] == 'voice')

    click('#a')
    go(0.8)
    js('__t.cur().peel.to = 1')
    go(1.8)
    js('__t.go.ask()')
    go(0.3)
    click('#b')
    go(0.5)
    record('#b')
    go(6)
    saved()
    o = next(i for i in items() if i['kind'] == 'voice')
    check('"Not yet" sends it away with the excuse', o['ex'] == 1 and not o['today'])

    click('#more')
    go(0.3)
    check('back closes the menu', js('__t.back()') is None and js("document.querySelector('#sheet').className") == '')
    check('back leaves from home', js('__t.back()') is False)

    before = len(items())
    click('#more')
    row('Throw')
    go(1)
    click('#toast button')
    go(1)
    check('undo brings it back', len(items()) == before)
    click('#more')
    row('Throw')
    go(1)
    saved()
    load()
    go(3)
    check('thrown away stays away', len(items()) == before - 1)
    check('no page errors', not errors)
