import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt, matplotlib.patches as P, math
fig, ax = plt.subplots(figsize=(13, 14), dpi=100)
def box(cx, cz, sx, sz, c="#c9c2b2", l=None, fs=6, a=1, ec="#333", ls="-", lw=0.6, rot=0):
    r = P.Rectangle((cx - sx / 2, cz - sz / 2), sx, sz, fc=c, ec=ec, lw=lw, alpha=a, ls=ls)
    if rot: r.set_transform(matplotlib.transforms.Affine2D().rotate_deg_around(cx, cz, rot) + ax.transData)
    ax.add_patch(r)
    if l: ax.text(cx, cz, l, ha="center", va="center", fontsize=fs)
# yard snow + hub + spokes (today's, approx from top-downs)
box(34, -149, 156, 118, "#eef6fb", ec="#9bb")
ax.add_patch(P.Circle((34, -153), 13, fc="#dfe7ee", ec="#c9a646", lw=2))
ax.text(34, -153, "TREE PLAZA\n(hub)", ha="center", va="center", fontsize=8, weight="bold")
for (x, z, l) in [(17, -124, "SW spoke -> YARD DOOR"), (-12, -131, "W spoke -> CANE SHOP"), (-9, -169, "NW -> lift rig"), (77, -162, "E -> Titan"), (80, -122, "SE -> sleigh")]:
    ax.plot([34, x], [-153, z], color="#b8c6d3", lw=9, solid_capstyle="round", zorder=1)
    ax.text(x, z - 3, l, fontsize=6, ha="center")
# hall (today + extension)
box(0, -46.5, 88, 85, "#f3efe6")
box(0, -107, 88, 34, "#f6ead8", ec="#b0122a", ls="--", lw=1.2)
ax.text(-43, -92, "HALL EXTENSION: back wall z -90 -> -124 (full width), one roof rectangle at 16", fontsize=7, color="#b0122a")
for cx, cz, sx, sz in [(-44.5, -64, 1, 121), (44.5, -64, 1, 121)]: box(cx, cz, sx, sz, "#555")
box(44.6, -46, 0.6, 85, "#7fd3ff"); ax.text(46, -40, "PRO GYM glass", rotation=90, fontsize=6)
# new back wall with windows + door
box(0, -124.5, 90, 1, "#555")
for x0, x1 in [(-43, -35), (-32, -24), (-20, -8), (-5, 9), (25, 33), (36, 43)]:
    box((x0 + x1) / 2, -124.5, x1 - x0, 1.2, "#7fd3ff", lw=0.3)
box(-44.5, -107, 1.2, 26, "#7fd3ff", lw=0.3); ax.text(-49, -107, "west windows ->\nStrongman yard", fontsize=6, ha="right")
box(17, -124.5, 10, 1.4, "#f7c", "YARD DOOR + arch", 5)
ax.text(0, -129, "glass shop front: yard sees the stand glow; NORTH STAR sign above; peppermint trim + garland", fontsize=6, ha="center")
# showroom
box(1, -107, 40, 33, "#ffe9ee", None, a=0.6, ec="#b0122a", ls=":")
ax.text(-18, -93, "SHOWROOM (wood floor, spots, glow)", fontsize=6, color="#b0122a")
box(1, -107.5, 20.4, 16.4, "#ffd45a", "NORTH STAR\nstand (centre)\npeppermint stage", 7, ec="#b0122a", lw=2)
box(1, -95, 6, 8.6, "#c8102e", "carpet", 5, a=0.8)
for x in (-20, 22): ax.add_patch(P.Circle((x, -90.5), 0.9, fc="#fff", ec="#c8102e", lw=2))
ax.text(1, -88.6, "garland + candy-cane pillars", fontsize=6, ha="center")
for x in (-15, 17): ax.add_patch(P.Circle((x, -120), 2.5, fc="#2e7d4f", ec="#1b4d2f")); ax.text(x, -120, "tree", fontsize=5, ha="center", va="center", color="w")
# re-placed back-row machines
for l, x, z, sx, sz in [("Dumbbell rack + spots", -33, -121, 12, 4), ("Mat", -33, -108, 9, 26), ("Bench", -24, -112, 6, 7), ("Bench", 31, -110, 6, 7), ("Incline", 38, -100, 6, 5), ("PullUp", 30, -120, 9, 5), ("PullUp", 40, -120, 9, 5)]:
    box(x, z, sx, sz, "#cbbfa8", l, 5)
# today's machines that stay
for l, x, z, sx, sz in [("Crunch", 26.7, -72.8, 3, 6.5), ("Crunch", 34.7, -72.8, 3, 6.5), ("LP", 16.3, -50, 3, 8), ("LP", 16.3, -58, 3, 8), ("Cardio", 35.3, -53.9, 14, 24), ("Bench", 2, -70, 6, 7), ("Incl", -6, -70, 6, 5), ("Hack", 12, -69, 3, 5), ("Hack", 20, -69, 3, 5), ("Row", -21, -69, 9, 6)]:
    box(x, z, sx, sz, "#ddd", l, 5)
box(6, -26, 8, 12, "#6c6", "SPAWN", 7)
ax.annotate("", xy=(1, -99), xytext=(6, -30), arrowprops=dict(arrowstyle="->", color="#b0122a", lw=1.5, ls="--"))
# yard moves
box(-12, -137, 14, 10, "#f4c6c6", "CANE SHOP\nfaces hub,\nend of W spoke", 5, ec="#b0122a")
for x, z in [(12, -131), (22, -138), (27, -133), (-2, -136), (8, -146)]: ax.plot(x, z, "ko", ms=4)
ax.text(30, -128, "lamps line the SW spoke", fontsize=6)
ax.plot(22, -128, "s", color="#8b5a2b", ms=6); ax.text(23, -129.5, "signpost at the door junction", fontsize=6)
ax.text(-30, -140, "Islands 3/5/6, pines, crates inside\nthe new footprint -> free snow spots", fontsize=6)
ax.set_xlim(-60, 60); ax.set_ylim(-175, -15); ax.set_aspect("equal")
ax.set_title("GYM ARC: starter hall back extension + North Star showroom + yard re-lay (PLAN, north = up)", fontsize=10)
ax.invert_yaxis()
plt.tight_layout(); plt.savefig("plan_backhall_topdown.png", bbox_inches="tight"); print("ok")
