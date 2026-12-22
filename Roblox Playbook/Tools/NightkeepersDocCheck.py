"""NightkeepersDocCheck (22 Dec 2026). Checks every note in the NIGHTKEEPERS folder.
Run:  python NightkeepersDocCheck.py
Exit 0 = all PASS, 1 = any FAIL. Each check comes from a mistake in Patterns buffer.md.
"""
import re, sys, pathlib

FOLDER = pathlib.Path(r"C:\ObsidianOne\Claude+Obsidian\Roblox Playbook\Research notes\NIGHTKEEPERS")
SKIP = {"Patterns buffer.md", "CLAUDE.md"}  # rule/log notes quote the bad phrases on purpose


def lines_of(p):
    return p.read_text(encoding="utf-8").splitlines()


def check_tool_claims(name, lines):
    # P-001: said Blender was connected without checking
    bad = re.compile(r"(is|are) connected on this PC|\(connected on this PC\)|Blender .*connected", re.I)
    return [(i + 1, l) for i, l in enumerate(lines) if bad.search(l) and "not" not in l.lower()]


def check_legend_claims(name, lines):
    # P-002: invented boss rules presented as legend facts
    bad = re.compile(r"(true to|faithful to|accurate to) the legend|whistle (disables|silences|means)", re.I)
    return [(i + 1, l) for i, l in enumerate(lines) if bad.search(l)]


def check_unlabelled_numbers(name, lines):
    # P-003: thresholds / scores stated without saying they are unverified
    text = "\n".join(lines)
    has_nums = re.search(r"\b\d[\d,]*\s*views|\b\d(\.\d)?\s*/\s*10\b", text)
    ok = re.search(r"UNVERIFIED|\(U\)|unverified|paper score", text)
    return [] if (not has_nums or ok) else [(0, "numbers (views or /10 scores) with no UNVERIFIED / (U) label anywhere in the note")]


def check_prelaunch_search_line(name, lines):
    # P-004: pre-launch clips must not tell viewers to search a game that is not out
    bad = re.compile(r"search .{1,40} on Roblox", re.I)
    out = []
    for i, l in enumerate(lines):
        if bad.search(l) and not re.search(r"do not|don't|never|not\b", l, re.I):
            out.append((i + 1, l))
    return out


CHECKS = [
    ("P-001 tool-state claims", check_tool_claims),
    ("P-002 legend claims", check_legend_claims),
    ("P-003 unlabelled numbers", check_unlabelled_numbers),
    ("P-004 pre-launch search line", check_prelaunch_search_line),
]

fails = 0
for p in sorted(FOLDER.glob("*.md")):
    if p.name in SKIP:
        continue
    ls = lines_of(p)
    for label, fn in CHECKS:
        hits = fn(p.name, ls)
        if hits:
            fails += 1
            for n, l in hits:
                print(f"FAIL {label} | {p.name}:{n} | {l.strip()[:110]}")
        else:
            print(f"PASS {label} | {p.name}")
print(f"\n{'FAILED' if fails else 'ALL PASS'} ({fails} failing)")
sys.exit(1 if fails else 0)
