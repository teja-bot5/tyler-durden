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
URL = f'http://127.0.0.1:{server.server_port}/?app'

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
        page.wait_for_timeout(700)
        for _ in range(9):
            page.wait_for_timeout(200)
            go(0.2)
        click('#m')
        page.wait_for_timeout(3000)
        go(0.5)

    load()
    check('first run says hello', js('__t.mode') == 'intro')
    click('#a')
    go(3)
    check('he hands over a sample', [i['kind'] for i in items()] == ['demo'])

    click('#m')
    go(1)
    record()
    check('recording gets a changed tone', js("document.querySelector('#top').innerText").startswith('Now it'))
    click('#a')
    go(1)
    click('#a')
    go(0.4)
    row('Not now')
    go(6)
    v = items()[1]
    hour = js('t => new Date(t).getHours()', v['at'])
    check('he picks a day within the week', DAY / 24 < v['at'] - v['made'] < 8 * DAY)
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
    click('#a')
    go(6)
    n = next(i for i in items() if i['kind'] == 'text')
    check('a picked day comes on the hour', js('t => [new Date(t).getHours(), new Date(t).getMinutes()]', n['at']) == [21, 0])
    saved()

    load()
    go(3)
    check('everything survives a restart', sorted(i['kind'] for i in items()) == ['demo', 'text', 'voice'])
    check('with both voices', next(i for i in items() if i['kind'] == 'voice')['voice'])
    check('and no hello again', js('__t.mode') == 'home')

    js(f'localStorage.off = 8 * {DAY}')
    go(6)
    check('both come back when their day comes', all(i['today'] for i in items()))
    saved()
    load()
    go(4)
    check('the newest is handed over first', items()[0]['kind'] == 'voice')

    click('#a')
    go(0.8)
    js('__t.go.startPlay(); __t.go.ask()')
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
