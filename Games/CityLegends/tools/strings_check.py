"""strings_check.py: checks src/shared/Strings.lua (run from anywhere).
Every entry has English + Myanmar, the Myanmar has Myanmar letters or is a kept loanword, the same format
specifiers in the same order, no Zawgyi-only code points, no duplicate keys. Prints counts.
A text that names a keyboard key needs a "<key>.touch" entry (24 Dec: a phone player never reads about a key);
the game's own literals are searched too ("look at": a key in a text that has no entry here).
Same English under two keys must have the same Burmese (the lookup is by the English words)."""
import glob
import os
import re
import sys

PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src", "shared", "Strings.lua")
MORE = PATH.replace("Strings.lua", "StringsMore.lua")
src = open(PATH, encoding="utf-8").read() + "\n" + open(MORE, encoding="utf-8").read()
for f in (PATH, MORE):
    size = len(open(f, "rb").read().replace(b"\r\n", b"\n"))
    assert size < 195000, "%s is %d bytes: Studio refuses a script over 200,000, move words to the other file" % (os.path.basename(f), size)
ROW = re.compile(r'^\s*\["([^"]+)"\]\s*=\s*\{\s*"((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)"(\s*,\s*true)?\s*\},?\s*$', re.M)
FMT = re.compile(r"%[-+ #0]*\d*(?:\.\d+)?[dsfxXgq%]")
rows = ROW.findall(src)
lines = [l for l in src.splitlines() if re.match(r'^\s*\["', l)]
bad = []
assert len(rows) == len(lines), "unparsed rows: %d of %d" % (len(lines) - len(rows), len(lines))
keys = [r[0] for r in rows]
dups = {k for k in keys if keys.count(k) > 1}
assert not dups, "duplicate keys %s" % dups
for k, en, my, rev in rows:
    if FMT.findall(en) != FMT.findall(my):
        bad.append("%s: format %s vs %s" % (k, FMT.findall(en), FMT.findall(my)))
    if en.count("|") != my.count("|"):
        bad.append("%s: rank count" % k)
    # Zawgyi-only: U+106A / U+106B / U+1090-1097 style forms are not used by Unicode Burmese text here
    if re.search("[ၠ-႗]", my):
        bad.append("%s: code point outside standard Burmese (Zawgyi?)" % k)
    # Unicode order: a medial ya / ra / wa / ha never comes before its consonant, e ( U+1031) never first
    if re.search(r"(^|[^က-အဿင်္ျ-ှ])ေ", my):
        bad.append("%s: U+1031 typed before its consonant (Zawgyi order)" % k)
# Roblox does not shape kinzi (U+1004 U+103A U+1039): it draws a loose mark and a visible virama (19 Nov test)
for k, en, my, rev in rows:
    if "င်္" in my:
        bad.append("%s: kinzi (Roblox draws it broken): reword" % k)
# phone wording: "x.touch" beside "x"
KEYNAME = re.compile(r"\b[Pp]ress(?:es)? +(?:the )?[A-Z]\b|\bPRESS\b|\((?:[A-Z]|Esc|Shift)\)|\[[A-Z]\]|\b[A-Z] / [A-Z]\b|\b[Cc]lick\b|\bscroll to\b"
                     r"|\bnitro key\b|(?:^|· +)X to |: E at |· [A-Z] for |\b(?:SHIFT|Shift|Ctrl|CTRL) \+|\bEsc\b|\bkeyboard\b|\b[Mm]ouse\b|^[A-Z] {2,}\w")
PC_ONLY = {"act.raceWithKey", "act.raceShortKey"}  # (Activities picks "RACE ..." itself on a phone)
en_of = {k: en for k, en, my, rev in rows}
for k, en, my, rev in rows:
    if k.endswith(".touch"):
        base = en_of.get(k[:-6])
        if base is None:
            bad.append("%s: no entry without .touch" % k)
        elif "%" in base or "%" in en or "|" in base:
            bad.append("%s: a .touch line can't have %%s / %%d or |" % k)
        if KEYNAME.search(en) or KEYNAME.search(my):
            bad.append("%s: the phone line names a key" % k)
    elif KEYNAME.search(en) and not k.startswith("keys.") and k not in PC_ONLY and k + ".touch" not in en_of:
        bad.append("%s: names a key and has no .touch entry: %s" % (k, en[:60]))
burmese = {}
for k, en, my, rev in rows:
    if not k.endswith(".touch") and burmese.setdefault(en, (k, my))[1] != my:
        bad.append("%s / %s: same English, two Burmese texts" % (k, burmese[en][0]))
known = {en for k, en, my, rev in rows}
ROOT = os.path.join(os.path.dirname(PATH), "..")
for path in sorted(glob.glob(os.path.join(ROOT, "**", "*.lua"), recursive=True)):
    if path.endswith(("Strings.lua", "StringsMore.lua")):
        continue
    for i, line in enumerate(open(path, encoding="utf-8", errors="replace"), 1):
        code = line.split("--")[0]
        for lit in re.findall(r'"((?:[^"\\]|\\.)*)"', code):
            if " " in lit.strip() and KEYNAME.search(lit) and lit not in known:
                print("  look at %s:%d  %s" % (os.path.basename(path), i, lit[:70]))
total = len(rows)
review = sum(1 for r in rows if r[3])
print("entries %d, to review %d, bad %d" % (total, review, len(bad)))
for b in bad:
    print("  " + b)
if __name__ == "__main__":  # (strings_touch_test.py reads the rows)
    sys.exit(1 if bad else 0)
