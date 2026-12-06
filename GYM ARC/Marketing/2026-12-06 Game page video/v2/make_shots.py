"""Writes shots_v2.json: every shot is a whole number of beats at 133 BPM, each big moment lands on a beat (133 BPM)."""
import json
B = 60 / 133  # the game's own track "110 Percent E" (Roblox catalog, APM)
Y, R, G, W = [255, 214, 40], [255, 60, 50], [120, 255, 120], [255, 255, 255]
def shot(name, hit_src, hit_beat, beats, cx, cy, z0, z1, speed=1.0, hits=(), caps=(), **kw):
    src = hit_src - hit_beat * B * speed
    d = dict(name=name, src=round(src, 3), len=round(beats * B, 4), speed=speed, cx=cx, cy=cy, z0=z0, z1=z1,
             hits=list(hits), caps=list(caps)); d.update(kw); return d
hb = lambda b: round(b * B, 4)
S = [
 shot("01_hook_LIFTED", 800.0, 2, 7, 960, 480, 1.35, 1.55,
      hits=[dict(t=hb(2), punch=0.14, shake=12, flash=0.55, sfx="impact")],
      caps=[dict(t=hb(2), dur=hb(5) - 0.05, text="NEW RECORD!", col=Y, size=120, y=860)]),
 shot("02_load_plates", 720.9, 2, 6, 900, 640, 1.35, 1.5,
      hits=[dict(t=hb(2), punch=0.06, shake=4, sfx="clank"), dict(t=hb(4), punch=0.05, sfx="clank")],
      caps=[dict(t=0.05, dur=hb(6) - 0.1, text="LOAD YOUR PLATES", col=W, size=104, y=880)]),
 shot("03_deadlift_unlock", 740.05, 2, 7, 960, 440, 1.25, 1.38,
      hits=[dict(t=hb(2), punch=0.08, flash=0.25, sfx="unlock")],
      caps=[dict(t=hb(2), dur=hb(5) - 0.05, text="UNLOCK HEAVIER WEIGHTS", col=G, size=96, y=880)]),
 shot("04_squat_405_unlock", 432.5, 4, 8, 840, 450, 1.28, 1.4, speed=1.25,
      hits=[dict(t=hb(4), punch=0.08, flash=0.2, sfx="unlock")],
      caps=[dict(t=0.05, dur=hb(8) - 0.1, text="405 LB SQUAT", col=W, size=112, y=880)]),
 shot("05_trainer_roll", 592.0, 4, 7, 960, 540, 1.0, 1.15, speed=1.25,
      hits=[dict(t=hb(4), punch=0.1, flash=0.6, sfx="reveal")],
      caps=[dict(t=0.05, dur=hb(4) - 0.1, text="ROLL TRAINERS", col=Y, size=112, y=900)],
      sfx_extra=[dict(t=hb(b), sfx="tick") for b in range(1, 4)]),
 shot("06_record_window", 794.0, 2, 8, 960, 560, 1.2, 1.32,
      hits=[dict(t=hb(2), punch=0.07, sfx="clank")],
      caps=[dict(t=hb(4), dur=hb(4) - 0.05, text="TAP THE RINGS", col=W, size=112, y=140)],
      sfx_extra=[dict(t=hb(4), sfx="tick"), dict(t=hb(6), sfx="tick")]),
 shot("07_455_FAILED", 861.3, 3, 4, 900, 520, 1.3, 1.4,
      hits=[dict(t=hb(3), punch=0.16, shake=18, flash=0.45, sfx="fail")], flash_col=[255, 40, 30],
      caps=[dict(t=0.05, dur=hb(3) - 0.08, text="455 LB?!", col=W, size=130, y=140),
            dict(t=hb(3), dur=hb(1) + 0.02, text="TOO HEAVY!", col=R, size=130, y=995)]),
 shot("08_failed_floor", 862.15, 0, 4, 1000, 500, 1.3, 1.42,
      caps=[dict(t=0.0, dur=hb(4) - 0.05, text="TOO HEAVY!", col=R, size=130, y=995, nopop=True)],
      sfx_extra=[dict(t=0.25, sfx="thud")]),
]
json.dump(S, open("shots_v2.json", "w"), indent=1)
tot = sum(s["len"] for s in S); print("total %.2f s, %d beats" % (tot, round(tot / B)))
