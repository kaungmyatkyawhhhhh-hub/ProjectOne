"""(26 Dec 2026) First command of a session: where the game stands, and where everything about your job is. Reads only.
   python tools/start.py crime police
Prints: the live and the ready version, who has Studio, scripts other sessions are still working on; then for your words the scripts
(function:line), notes, tools, and what the owner said (tools/owner_said.py). Open only what it names. No words = only the first part.
Nothing useful? Use the word the code uses: "Rob" for robbery, "Hud" for buttons."""
import collections, datetime, pathlib, re, shutil, subprocess, sys, time
import owner_said

GAME = pathlib.Path(__file__).resolve().parents[1]
NOTES = GAME.parents[1] / 'City Legends'
VERSION = r'\b\d{4,5}\b(?!-\d)' # (2987, not the year in 2026-12-26)


def read(p):
    return p.read_text('utf8', 'replace') if p.exists() else ''


def cut(text, n):
    text = owner_said.PRIVATE.sub('..', ' '.join(text.split()))
    return text if len(text) <= n else text[:n] + '..'


def versions():
    """The LIVE and READY lines of releases.txt (highest version of each), else of the Release check note (its first of each)."""
    lines = [l for l in read(GAME / 'tools/releases.txt').split('\n') if re.search(VERSION, l) and l[:1] != '#']
    for word in ('LIVE', 'READY'):
        found = sorted((l for l in lines if re.search(r'\b%s\b' % word, l)), key=lambda l: int(re.search(VERSION, l)[0]))
        note = [l for l in read(NOTES / '2026-12-24 Release check.md').split('\n') if re.match(r'[-*\s]*%s\b' % word, l, re.I) and re.search(VERSION, l)]
        print('  ' + cut((found[-1:] or note[:1] or [word + ': not found, look in the Release check note'])[0].replace('**', '').strip('- '), 230))


def now():
    print('== NOW')
    versions()
    sh = shutil.which('sh') or 'C:/Program Files/Git/bin/sh.exe'
    try: turn = subprocess.run([sh, 'tools/studio_turn.sh', 'show'], cwd=GAME, capture_output=True, text=True, timeout=5).stdout
    except (OSError, subprocess.TimeoutExpired): turn = 'could not ask, run: sh tools/studio_turn.sh show'
    print('  Studio:', cut(turn.strip().replace('\n', ' | '), 300))
    busy = collections.defaultdict(list)
    for l in read(GAME / 'tools/one_check/unfinished.txt').split('\n'):
        p = l.split()
        if len(p) == 3 and p[0] == str(datetime.date.today()): busy[p[1]].append(p[2])
    for who, files in busy.items(): print('  Not yours, %s works on: %s' % (who, ', '.join(files)))


def look(files, pats):
    """Files that have the words: (words in the name, words inside, hits, path, text), best first."""
    out = []
    for p in files:
        t = read(p)
        name = sum(bool(x.search(p.stem)) for x in pats)
        hits = [len(x.findall(t)) for x in pats]
        if name or sum(hits) >= 3: out.append((name, sum(map(bool, hits)), sum(hits), p, t))
    return sorted(out, key=lambda h: h[:3], reverse=True)


def about(words):
    pats = [owner_said.pattern(w) for w in words]
    print('== SCRIPTS (function:line)')
    for name, _, hits, p, t in look((GAME / 'src').rglob('*.lua'), pats)[:10]:
        print('  %s (%d lines, %d hits): %s' % (p.relative_to(GAME / 'src').as_posix(), t.count('\n') + 1, hits, cut(re.sub(r'^[-\[\s=*]+', '', t[:400]), 100)))
        found = [(m[1], i) for i, l in enumerate(t.split('\n'), 1) if (m := re.match(r'\s?(?:local )?function ([\w.:]+)', l))]
        if not name: found = [f for f in found if any(x.search(f[0]) for x in pats)]
        if found: print('      ' + ', '.join('%s:%d' % f for f in found[:12]) + (' +%d more' % (len(found) - 12) if len(found) > 12 else ''))
    print('== NOTES (words)')
    # how much of a note is about it, more for a word in the title; City Legends.md is too big to read
    notes = [((1 + 2 * name) * inside * hits / (len(t.split()) + 300), p.stem, len(t.split())) for name, inside, hits, p, t in look(NOTES.glob('*.md'), pats)]
    for _, stem, n in sorted((x for x in notes if x[1] != 'City Legends'), reverse=True)[:7]: print('  %s (%d)' % (stem, n))
    print('== TOOLS AND TESTS')
    tools = [p.relative_to(GAME).as_posix() for p in (GAME / 'tools').rglob('*') if p.suffix in ('.py', '.luau', '.lua', '.sh')]
    tools = [p for p in tools if any(x.search(p) for x in pats)]
    print('  ' + (', '.join(tools[:15]) + (' +%d more' % (len(tools) - 15) if len(tools) > 15 else '') or 'none'))
    hits, total = owner_said.find(words, 8)
    print('== THE OWNER SAID (%d of %d; more: python tools/owner_said.py %s)' % (len(hits), total, ' '.join(words)))
    owner_said.show(hits, 150)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf8', errors='replace')
    start = time.time()
    now()
    if sys.argv[1:]: about(sys.argv[1:])
    print('(%.1f s)' % (time.time() - start))
