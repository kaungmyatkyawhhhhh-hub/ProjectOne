"""prove.py <work folder>: every planned billboard against the strict rule (rule.py), before and after. Writes proof.txt here.
before = the 1,523 spots the old plan() made (`id % 9 == 4`, 18 x 9 board); after = picked.txt; plus the 6 saved boards (36 x 12)."""
import collections, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); G = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
from roadmodel import Roads
import rule
W = sys.argv[1]; R = Roads(G, os.path.join(W, "roads.pkl")); U = rule.Rule(G, R, os.path.join(W, "lanes.txt"), os.path.join(W, "signals.txt"))
out = []; say = lambda *a: (print(*a), out.append(" ".join(map(str, a))))
kind = lambda w: w.split(" ")[0].split(":")[0]
def run(name, rows, show):
    c, bad, roadbad = collections.Counter(), 0, 0
    for i, (x, z, fx, fz, size, tag) in enumerate(rows):
        w = U.why(x, z, fx, fz, size); ks = {kind(q) for q in w}; c.update(ks); bad += bool(w); roadbad += bool(ks & {"road", "deck", "lane", "junction"})
        if show: say("  %-4s x %8.1f z %8.1f  lane %5.1f  %s" % (tag, x, z, U.lane_dist(rule.rect(x, z, fx, fz, size)), ", ".join(w) or "ok"))
    say("%s: %d boards, %d fail, %d of them on a road / deck / lane / junction  %s" % (name, len(rows), bad, roadbad, dict(c)))
b = [l.split() for l in open(os.path.join(W, "boards_before.txt"))]
run("BEFORE, all planned", [(float(t[1]), float(t[3]), -float(t[4]), -float(t[5]), rule.OLD, t[0]) for t in b], False)
p = [l.split(None, 6) for l in open(os.path.join(W, "picked.txt"), encoding="utf-8")]
run("AFTER, all planned", [(float(t[1]), float(t[2]), float(t[3]), float(t[4]), rule.SIZES[t[0]], t[0] + str(i + 1)) for i, t in enumerate(p)], True)
saved = [("B3", 34586, 27220, 1), ("B6", 34482, 28000, 1), ("B7", 34446, 28260, 1), ("B10", 36117, 44100, -1), ("B13", 35933, 44700, 1), ("B14", 36093, 44900, -1)]
run("SAVED boards, where they stand now", [(x, z, f, 0, rule.SIZES["L"], n) for n, x, z, f in saved], True)
open(os.path.join(HERE, "proof.txt"), "w", encoding="utf-8").write("\n".join(out) + "\n")
