"""(26 Dec 2026) What did the owner say about a subject? Run it before a job: his words are the goal, and the third complaint must not look like the first.
   python tools/owner_said.py night lamp
Prints at most 20 sentences: day, sentence, file:line. First those with all words in them, then all words close by, then any word; each part newest first.
Reads the quotes on lines with the word "owner", and lists below such a line, in City Legends/*.md, Preferences.md, 00 BRAIN.md and Owner eye.md.
A "?" = quoted near the word owner, but maybe not his words. It cannot find what was never written down as a quote. Used by start.py."""
import datetime, getpass, pathlib, re, sys

VAULT = pathlib.Path(__file__).resolve().parents[3]
QUOTE = re.compile(r'(?:^|(?<=[\s(*\[/>]))["“]([^"“”]{3,600})["”](?=[\s.,;:!?)*\]/|]|$)')
DATE = re.compile(r'(20\d\d)-(\d\d)-(\d\d)|\b(\d\d?) (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\b(?: (20\d\d))?')
MONTHS = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split()
PRIVATE = re.compile(r'\S+@\S+\.\w+|\b(?:%s)\b' % '|'.join(re.escape(n) for n in {getpass.getuser(), pathlib.Path.home().name}), re.I)


def pattern(word):
    """lamps finds lamp and streetlamps, robbery finds robberies, but car does not find card."""
    w = re.sub(r'(ies|y)$', '', word.lower()) if len(word) > 4 else word.lower()
    if len(w) > 3 and w.endswith('s') and not w.endswith('ss'): w = w[:-1]
    return re.compile(re.escape(w) if len(w) > 3 else r'(?<![a-z])%s(?:s|es)?(?![a-z])' % re.escape(w), re.I)


def last_date(text):
    """The last day named in the text, as 2026-12-26, or None. Plans ("release about 31 Dec") don't count."""
    now = datetime.date.today()
    soon = str(now + datetime.timedelta(60))
    for m in reversed(list(DATE.finditer(text))):
        day = m[0] if m[1] else '%s-%02d-%02d' % (m[6] or now.year, MONTHS.index(m[5]) + 1, int(m[4]))
        if day > soon and not m[1] and not m[6]: day = str(now.year - 1) + day[4:] # (in January "24 Dec" is last year)
        if day <= str(now): return day


def sentences():
    """Every quote: (day, sentence, words around it, file:line, sure)."""
    files = sorted((VAULT / 'City Legends').glob('*.md')) + [VAULT / p for p in ('Preferences.md', 'Brain/00 BRAIN.md', 'Brain/Methods/Owner eye.md')]
    for f in files:
        named = last_date(f.name)
        day, his = named or '', False
        for i, line in enumerate(f.read_text('utf8', 'replace').split('\n') if f.exists() else [], 1):
            if not named and line[:1] in '#-|>*0123456789': day = last_date(line[:80]) or day
            item = re.match(r'\s*([-*>]|\d+\.|(?=["“])) *', line)
            if line.strip() and not item: his = 'owner' in line.lower() and (line[0] == '#' or line.rstrip(' *\r').endswith(':'))
            if 'owner' not in line.lower() and not (his and item): continue
            end = item.end() - 40 if his and item else -99 # (where his last quote stopped: "a", then "b" are both his; so is a list below "Owner:")
            for m in QUOTE.finditer(line):
                before = line[:m.start()]
                gap = before.lower().rfind('owner')
                sure = (gap >= 0 and len(before) - gap < 65 and '. ' not in before[gap:]) or m.start() - end < 45
                if sure: end = m.end()
                elif len(m[1].split()) < 4: continue # (a label on a button, not a sentence)
                yield last_date(before[-150:]) or day, m[1].strip(), line[max(0, m.start() - 120):m.end() + 80], '%s:%d' % (f.relative_to(VAULT).as_posix(), i), sure


def find(words, most=20):
    pats = [pattern(w) for w in words]
    seen = {}
    for day, said, around, where, sure in sentences():
        inside, near = [p.search(said) for p in pats], [p.search(around) for p in pats]
        if not (all(near) or any(inside)) or '@' in said: continue
        key = re.sub(r'\W', '', said.lower())
        rank = (0 if all(inside) else 2 if all(near) else 4) + (not sure)
        if key not in seen or (rank, day) < seen[key][:2]: seen[key] = (rank, day, PRIVATE.sub('..', said), where, sure) # (the first day he said it)
    hits = [h for k, h in seen.items() if not any(k != o and k in o for o in seen)] # (a piece of a longer one)
    hits.sort(key=lambda h: h[1], reverse=True)
    hits.sort(key=lambda h: h[0])
    return hits[:most], len(hits)


def show(hits, width=230):
    for rank, day, said, where, sure in hits:
        print('  %s %s"%s"  %s' % (day or 'no date   ', '' if sure else '? ', said if len(said) <= width else said[:width] + '..', where))


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf8', errors='replace')
    if len(sys.argv) < 2: sys.exit(__doc__)
    hits, total = find(sys.argv[1:])
    print('%d of %d sentences about: %s' % (len(hits), total, ' '.join(sys.argv[1:])))
    show(hits)
