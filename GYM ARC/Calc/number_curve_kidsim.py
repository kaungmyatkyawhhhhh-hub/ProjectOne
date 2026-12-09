"""STEP 1 'Numbers' + worst tutorial steps: impatient-kid check (9 Dec 2026).
Reuses earlygame_gymarc.py (calibrated to the live dashboard: 60 s 84%, 3 min 63%, 5 min 39%) with all its F1-F12 fixes
(shipped 4-5 Dec) as the base, then:
  LIVE8   the 8 Dec build: Onboarding.AutoMove = false, the kid walks to the Flat Bench himself (data check: join -> bench
          lost 10 -> 20-24 points). Modelled as a 6 s walk + a 'where is it?' stall (8-14 s) for 35% of kids.
  NUMS    STEP 1 numbers: '+1 STR' rising off the worked muscle each rep, a '+0.4 cm CHEST' pop and the height pill
          ticking up at the end of every set (a small reward per set, size 0.35), and a growing visible number makes
          reps a bit less dull (grind / tap boredom x0.85: a GUESS, the sim has no 'number' term of its own).
  FADE    softer diminish: GS1..GS6 keep their minutes by design (retuned goals), so no change before GS6 here.
  F03     new player starts AT the Flat Bench (tutorial spot in front of it, facing it): no walk, no stall.
  F09     2nd muscle (Crunch) 5 -> 3 reps, like the squat; the GO button shows at once.
  F12     the 3rd muscle (Pull-Up) leaves the tutorial: its 5 reps move into GO TRAIN (one walk fewer before the goal).
A heuristic model with guessed weights, not real kids. Check: Creator Hub funnel steps 03 / 09 / 10-12 a week after.
Run: python number_curve_kidsim.py
"""
import earlygame_gymarc as E

FLAGS = {}
_seg, _reps = E.TL.seg, E.TL.reps

def seg(s, kind, d, label=""):
    if label == "dash to bench" and FLAGS.get("live8") and not FLAGS.get("f03"):
        _seg(s, "watch", 6, "walk to the Flat Bench")
        if s.coin(0.35): _seg(s, "stall", s.u(8, 14), "where is the bench?")
        return
    if label == "dash to bench" and FLAGS.get("f03"):
        _seg(s, "tap", 1.5, "tap TRAIN (already at the bench)"); return
    if label == "dash" and FLAGS.get("f12") and getattr(s, "_skip_back_dash", False):
        s._skip_back_dash = False; return
    _seg(s, kind, d, label)

def reps(s, n, per, label, every=None, size=0.6, kind="tap", stamina_every=None, wait=8):
    if label == "core" and FLAGS.get("f09"): n = 3
    if label == "legs" and FLAGS.get("f12"): s._skip_back_dash = False
    if label == "core" and FLAGS.get("f12"): s._skip_back_dash = True    # the next dash (to the pull-up bar) is gone
    if label == "back" and FLAGS.get("f12"):
        s._moved = 5; return
    if label.startswith("GO TRAIN") and FLAGS.get("f12"): n += getattr(s, "_moved", 0)
    t0 = s.t
    _reps(s, n, per, label, every, size, kind, stamina_every, wait)
    if FLAGS.get("nums"):
        k = 10 if n >= 10 else n
        j = k
        while j <= n:
            s.rew(0.35, "+cm / height tick", at=t0 + j * per * (s.t - t0) / max(n * per, 1e-9)); j += 10

E.TL.seg, E.TL.reps = seg, reps

def run_v(flags, med):
    FLAGS.clear(); FLAGS.update(flags)
    old = dict(E.RATE)
    if flags.get("nums"):
        E.RATE["grind"] *= 0.85; E.RATE["tap"] *= 0.85
    try:
        return E.run(E.current, BASE, med=med)
    finally:
        E.RATE.clear(); E.RATE.update(old)

if __name__ == "__main__":
    err, MED, E.H0, g, drag, E.HAB, s, mean = E.calibrate()
    E.RATE["grind"] = g; E.RATE["drag"] = drag
    BASE = {}
    for _, add in E.FIXES: BASE.update(add)
    rows = [
        ("4 Dec build + F1-F12 (the base the sim knows)", {}),
        ("LIVE 8 Dec: walk to the bench yourself", dict(live8=True)),
        ("+ NUMS (STR per rep, +cm and height tick per set)", dict(live8=True, nums=True)),
        ("+ F03 start at the Flat Bench", dict(live8=True, nums=True, f03=True)),
        ("+ F09 crunch 3 reps", dict(live8=True, nums=True, f03=True, f09=True)),
        ("+ F12 pull-up out of the tutorial", dict(live8=True, nums=True, f03=True, f09=True, f12=True)),
    ]
    marks = E.MARKS
    print("calibrated: patience median %s s" % MED)
    print("%-56s" % "version (cumulative)" + "".join("%6s" % (("%ds" % m) if m < 60 else ("%dm" % (m // 60))) for m in marks) + "   mean")
    for name, fl in rows:
        st, m, _ = run_v(fl, MED)
        print("%-56s" % name + "".join("%5.0f%%" % st[k] for k in marks) + "  %4.1fm" % m)
    print("\neach change ALONE on LIVE 8 Dec (5-min stay / 15-min stay / mean):")
    base, bm, _ = run_v(dict(live8=True), MED)
    for name, fl in (("NUMS", dict(nums=True)), ("F03", dict(f03=True)), ("F09", dict(f09=True)), ("F12", dict(f12=True))):
        st, m, _ = run_v(dict(live8=True, **fl), MED)
        print("  %-6s 5m %+4.0f  15m %+4.0f  mean %+.2f min" % (name, st[300] - base[300], st[900] - base[900], m - bm))
    print("\nNUMS sensitivity (boredom factor 1.0 = only the per-set reward counts):")
    for fac in (1.0, 0.85, 0.7):
        FLAGS.clear(); FLAGS.update(dict(live8=True, nums=True)); old = dict(E.RATE)
        E.RATE["grind"] *= fac; E.RATE["tap"] *= fac
        st, m, _ = E.run(E.current, BASE, med=MED)
        E.RATE.clear(); E.RATE.update(old)
        print("  x%.2f: 5m %.0f%%  15m %.0f%%  mean %.1fm   (vs live8 5m %.0f%%  15m %.0f%%)" % (fac, st[300], st[900], m, base[300], base[900]))
