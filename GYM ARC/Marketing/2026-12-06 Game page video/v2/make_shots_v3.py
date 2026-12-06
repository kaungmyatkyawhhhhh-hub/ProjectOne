"""v3 cut (owner 6 Dec: "timing and pace wrong, people would skip it on Shorts, people will think the game is just
lifting, not growing or getting achievements"). Story: GROW (hook) -> lift -> records -> strongman -> Legendary roll
-> Gold alter -> fail -> Hall of Fame -> loops to the growth. Cuts every 2-5 beats (0.9-2.3 s) at 133 BPM.
Sources: LIVE = the 6 Dec live session; STUDIO = Studio RecordingMode payoff shots (crop = the game view)."""
import json
B = 60 / 133
LIVE = "D:/Medal/Clips/Roblox/GYMARC_2026-12-06_live_rec_for_page_video.mkv"
STUDIO = "D:/Medal/Clips/Roblox Studio/GYMARC_2026-12-06_RecordingMode_payoffs.mkv"
CROP = [287, 230, 1352, 760]
LIGHT = ("format=rgb24,curves=all='0/0 0.25/0.22 0.75/0.78 1/0.97',vibrance=intensity=0.3,"
         "eq=contrast=1.04,vignette=PI/5,unsharp=5:5:0.6")  # Studio footage has no orange cast: lighter grade
Y, R, G, W, P = [255, 214, 40], [255, 60, 50], [120, 255, 120], [255, 255, 255], [255, 170, 60]
hb = lambda b: round(b * B, 4)
def shot(name, raw, hit_src, hit_beat, beats, cx, cy, z0, z1, speed=1.0, hits=(), caps=(), **kw):
    d = dict(name=name, src=round(hit_src - hit_beat * B * speed, 3), len=round(beats * B, 4), speed=speed,
             cx=cx, cy=cy, z0=z0, z1=z1, hits=list(hits), caps=list(caps))
    if raw == "S": d.update(raw=STUDIO, crop=CROP, grade=LIGHT)
    else: d.update(raw=LIVE)
    d.update(kw); return d
TOP, BOT = 150, 990
S = [
 shot("01_GROW_hook", "S", 115.2, 4, 5, 960, 560, 1.12, 1.0,
      hits=[dict(t=hb(4), punch=0.12, shake=10, flash=0.6, sfx="grow")],
      caps=[dict(t=0.0, dur=hb(5) - 0.05, text="LIFT TO GROW", col=Y, size=118, y=TOP)]),
 shot("02_bench_reps", "S", 278.0, 0, 2, 960, 560, 1.05, 1.12, speed=1.8,
      hits=[dict(t=hb(0.5), punch=0.05, sfx="clank"), dict(t=hb(1.5), punch=0.05, sfx="clank")]),
 shot("03_bench_PR_455", "S", 280.2, 1, 3, 960, 560, 1.05, 1.15,
      hits=[dict(t=hb(1), punch=0.1, shake=8, flash=0.35, sfx="impact")],
      caps=[dict(t=hb(1), dur=hb(2) - 0.05, text="NEW RECORD!", col=Y, size=118, y=BOT)]),
 shot("04_load_plates", "L", 720.9, 1, 2, 900, 640, 1.4, 1.5, speed=1.3,
      hits=[dict(t=hb(1), punch=0.06, shake=4, sfx="clank")],
      caps=[dict(t=0.0, dur=hb(2) - 0.05, text="HEAVIER", col=W, size=118, y=BOT)]),
 shot("05_deadlift_unlock", "L", 740.05, 1, 2, 960, 440, 1.3, 1.38,
      hits=[dict(t=hb(1), punch=0.08, flash=0.25, sfx="unlock")],
      caps=[dict(t=0.0, dur=hb(2) - 0.05, text="AND HEAVIER", col=G, size=118, y=BOT)]),
 shot("06_strongman_PR_540", "S", 220.6, 1, 3, 960, 560, 1.1, 1.2,
      hits=[dict(t=hb(1), punch=0.12, shake=12, flash=0.3, sfx="impact")],
      caps=[dict(t=0.0, dur=hb(3) - 0.05, text="STRONGMAN", col=P, size=118, y=BOT)]),
 shot("07_LEGENDARY_roll", "S", 149.6, 2, 4, 960, 520, 1.0, 1.1,
      hits=[dict(t=hb(2), punch=0.1, flash=0.5, sfx="grow")], riser=True,
      caps=[dict(t=hb(2), dur=hb(2) - 0.05, text="LEGENDARY!", col=Y, size=124, y=TOP)]),
 shot("08_GOLD_alter", "S", 176.4, 2, 4, 960, 560, 1.05, 1.15,
      hits=[dict(t=hb(2), punch=0.14, shake=10, flash=0.0, sfx="grow")],
      caps=[dict(t=0.0, dur=hb(4) - 0.05, text="BODY ALTERS", col=Y, size=118, y=TOP)]),
 shot("09_455_FAILED", "L", 861.3, 2, 3, 900, 520, 1.3, 1.4,
      hits=[dict(t=hb(2), punch=0.16, shake=18, flash=0.45, sfx="fail")], flash_col=[255, 40, 30],
      caps=[dict(t=hb(2), dur=hb(1) + 0.02, text="TOO HEAVY!", col=R, size=130, y=TOP)]),
 shot("10_failed_floor", "L", 862.15, 0, 2, 1000, 500, 1.3, 1.38,
      caps=[dict(t=0.0, dur=hb(2) - 0.05, text="TOO HEAVY!", col=R, size=130, y=BOT, nopop=True)],
      sfx_extra=[dict(t=0.15, sfx="thud")]),
 shot("11_HALL_OF_FAME", "S", 253.5, 0, 6, 960, 520, 1.0, 1.08,
      hits=[dict(t=hb(4), punch=0.06, sfx="unlock")],
      caps=[dict(t=hb(1), dur=hb(5) - 0.05, text="HALL OF FAME", col=Y, size=124, y=TOP)]),
]
json.dump(S, open("shots_v3.json", "w"), indent=1)
tot = sum(s["len"] for s in S); print("total %.2f s, %d beats, %d shots, avg %.2f s" % (tot, round(tot / B), len(S), tot / len(S)))
