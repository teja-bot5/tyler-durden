"""Real people reading Telugu, Hindi and English (Google FLEURS), through the app's own listening code.

Prints what was said, what the app heard, and what goes on the soap. Needs the models: sh tools/get-ears.sh
"""
import base64
import functools
import http.server
import json
import pathlib
import re
import tarfile
import threading
import unicodedata
import urllib.request

from playwright.sync_api import sync_playwright

WWW = pathlib.Path(__file__).parent.parent / 'www'
HUB = 'https://huggingface.co/datasets/google/fleurs/resolve/main/data/{}/'
CLIPS = 10


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass


def letters(t):
    return re.sub(r'[^a-z\u0900-\u097f\u0c00-\u0c7f]', '', unicodedata.normalize('NFC', t.lower()))


def distance(a, b):
    row = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        last, row[0] = row[0], i
        for j, y in enumerate(b, 1):
            last, row[j] = row[j], min(row[j] + 1, row[j - 1] + 1, last + (x != y))
    return row[-1]


def clips(lang):
    """The first few test clips. The archive is read as it arrives and dropped after that."""
    tsv = urllib.request.urlopen(HUB.format(lang) + 'test.tsv').read().decode()
    said = {r[1]: r[2] for r in (line.split('\t') for line in tsv.splitlines()) if len(r) > 2}
    out = []
    with urllib.request.urlopen(HUB.format(lang) + 'audio/test.tar.gz') as web, tarfile.open(fileobj=web, mode='r|gz') as tar:
        for f in tar:
            name = f.name.split('/')[-1]
            if name in said:
                out.append((said[name], tar.extractfile(f).read()))
            if len(out) == CLIPS:
                break
    return out


server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(Quiet, directory=str(WWW)))
threading.Thread(target=server.serve_forever, daemon=True).start()
with sync_playwright() as p:
    page = p.chromium.launch(args=['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader']).new_page()
    page.set_default_timeout(180_000)
    page.on('console', lambda m: print('    ', m.text[:300]) if m.type in ('warning', 'error') and 'GL' not in m.text else None)
    page.add_init_script('window.__man = true')
    page.goto(f'http://127.0.0.1:{server.server_port}/', wait_until='commit')
    page.wait_for_function('window.__t')
    bad = 0
    for lang in ['te_in', 'hi_in', 'en_us']:
        off = total = right = 0
        for n, (said, wav) in enumerate(clips(lang)):
            v = page.evaluate(
                """async (b) => { const v = { ok: 1, env: [], youB: await (await fetch('data:audio/wav;base64,' + b)).blob() };
                await __t.transcribe(v, __t.decode);
                return { raw: v.raw, all: v.all, said: v.said, took: v.took, len: v.buf && v.buf.duration }; }""",
                base64.b64encode(wav).decode())
            heard = (v['raw'] or {}).get('text', '')
            if n == 0:
                print(json.dumps(v['raw'], ensure_ascii=False)[:700])
            right += v['raw'] is not None and v['raw']['language'] == lang[:2]
            print('\n  sure ', [(m, l, s) for m, l, s, _ in v['all'] or []])
            off += distance(letters(said), letters(heard))
            total += len(letters(said))
            print(f"\n{v['len']:.1f}s of speech in {(v['took'] or 0) / 1000:.1f}s\n  said  {said}\n  heard {heard}\n  soap  {' '.join(w['w'] for w in v['said'] or [])}")
        wrong = off / total
        print(f'\n== {lang}: {wrong:.0%} of letters wrong, language right {right} of {CLIPS}')
        bad += wrong > 0.35 or right < CLIPS - 1
    assert not bad
