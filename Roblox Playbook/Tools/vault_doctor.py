"""Vault doctor: read-only checks that keep the vault small and free of repeats. Changes nothing.
Run from the vault root:  python "Roblox Playbook/Tools/vault_doctor.py" [--save report.json]
Exit code 1 when a check fails. Method: GYM ARC/CLAUDE.md, "How we work" (check first, then fix)."""
import os, re, sys, json, time, hashlib, collections as c
from concurrent.futures import ThreadPoolExecutor

SKIP = {'.git', '.obsidian', 'node_modules', '__pycache__', 'blender_pylibs'}
# Copies that must exist: installed skills and plugins, a third-party toolkit, frozen QA evidence.
COPIES_OK = ('Brain/Skills/', 'Brain/Plugins/', 'Tools/', 'AI Studio/')
# Alike on purpose: each game's rule file, watch sheets, graph topic pages, code backups made before a change.
ALIKE_OK = re.compile(r'(^|/)(CLAUDE|WATCH)\.md$|/Research graph/topics/|/before_[^/]+/')
LEFTOVER = re.compile(r'\.(blend\d+|orig|tmp|bak)$', re.I)
RAW = re.compile(r'\.(obj|npy)$', re.I)
RAW_LIMIT_MB, RAW_AGE_DAYS = 500, 5
RULES_WORDS = 1500   # a CLAUDE.md is read in every session: past this, move text to a dated note (owner, 26 Dec 2026)
SHARED = .6     # a note fails when this share of its long lines is also in ONE other note

def scan(root):
    st = [root]
    while st:
        for e in os.scandir(st.pop()):
            if e.is_dir(follow_symlinks=False):
                if e.name not in SKIP: st.append(e.path)
            else:
                s = e.stat(follow_symlinks=False)
                yield os.path.relpath(e.path, root).replace('\\', '/'), s.st_size, s.st_mtime

def read(p):
    with open(p, encoding='utf-8-sig', errors='replace') as f: return f.read()

def main():
    files = list(scan('.')); now = time.time()
    md = [p for p, s, m in files if p.lower().endswith('.md')]
    with ThreadPoolExecutor(16) as ex: T = dict(zip(md, ex.map(read, md)))
    R = {}
    R['empty notes'] = [p for p in md if len(T[p].strip()) < 5]
    R['CLAUDE.md over %d words' % RULES_WORDS] = ['%s: %d' % (p, len(T[p].split())) for p in md
        if p.rsplit('/', 1)[-1] == 'CLAUDE.md' and not p.startswith(COPIES_OK) and len(T[p].split()) > RULES_WORDS]
    R['shared log notes too long (use vault.sh line)'] = [p for p, m in (('GYM ARC/Founder lock.md', 1500), ('GYM ARC/Current State.md', 1500), ('GYM ARC/Patterns buffer.md', 3000)) if len(T.get(p, '').split()) > m]
    ap = len(T.get('Active-Projects.md', '').split())
    R['Active-Projects over 400 words (one page, no diary)'] = [ap] if ap > 400 else []
    own = [p for p in md if not p.startswith(COPIES_OK) and not ALIKE_OK.search(p)]
    H = c.defaultdict(list)
    for p in own:
        if T[p].strip(): H[hashlib.md5(T[p].strip().encode()).hexdigest()].append(p)
    R['identical notes'] = [v for v in H.values() if len(v) > 1]
    lines = {p: {l.strip() for l in T[p].splitlines() if len(l.strip()) > 45} for p in own}
    at = c.defaultdict(list)
    for p, ls in lines.items():
        for l in ls: at[l].append(p)
    near = []
    for p, ls in lines.items():
        if len(ls) < 4: continue
        n = c.Counter(q for l in ls if len(at[l]) < 40 for q in at[l] if q != p)
        if n:
            q, k = n.most_common(1)[0]
            if k / len(ls) >= SHARED and T[p].strip() != T[q].strip(): near.append([p, q, round(k / len(ls), 2)])
    R['notes mostly repeated in another note'] = near
    R['leftover backup files'] = [p for p, s, m in files if LEFTOVER.search(p)]
    raw = [(p, s) for p, s, m in files if RAW.search(p) and now - m > RAW_AGE_DAYS * 86400]
    mb = sum(s for _, s in raw) / 1048576
    R['old raw 3D data over %d MB' % RAW_LIMIT_MB] = ['%d MB in %d files' % (mb, len(raw))] if mb > RAW_LIMIT_MB else []
    base = {os.path.basename(p).lower() for p, _, _ in files}
    broken = set()
    for p in own:
        for t in re.findall(r'\[\[([^\]\n]+)\]\]', re.sub(r'`[^`]*`|```.*?```', '', T[p], flags=re.S)):
            n = re.split(r'\\?\||#', t)[0].strip().rstrip('\\').rsplit('/', 1)[-1].lower()
            if n and n not in base and n + '.md' not in base: broken.add((p, t))
    for k, v in R.items():
        print('%-4s %-42s %d' % ('FAIL' if v else 'PASS', k, len(v)))
    print('INFO broken links %d | notes %d (%.1f MB) | all files %d (%.0f MB, without .git)' % (
        len(broken), len(md), sum(len(t) for t in T.values()) / 1048576, len(files), sum(s for _, s, _ in files) / 1048576))
    if '--save' in sys.argv:
        with open(sys.argv[sys.argv.index('--save') + 1], 'w', encoding='utf-8') as f:
            json.dump({**R, 'broken': sorted(broken)}, f, indent=1)
    return any(R.values())

if __name__ == '__main__': sys.exit(main())
