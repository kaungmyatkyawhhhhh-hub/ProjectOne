import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt, matplotlib.patches as P, math
fig, ax = plt.subplots(figsize=(10, 13), dpi=110)
def box(cx, cz, sx, sz, c="#9aa", lab=None, a=1, fs=6, ec="#333"):
    ax.add_patch(P.Rectangle((cx-sx/2, cz-sz/2), sx, sz, fc=c, ec=ec, lw=0.6, alpha=a))
    if lab: ax.text(cx, cz, lab, ha="center", va="center", fontsize=fs)
# hall
box(0,-46.5,88,85,"#f3efe6",None,1)
ax.text(-40,-8,"STARTER HALL (ceiling 16)",fontsize=8)
for cx,cz,sx,sz,l in [(16,-4,22,1,""),(-12,-4,14,1,""),(-44,-46,1,87,""),(0,-89.5,88,1,"")]: box(cx,cz,sx,sz,"#555",l)
box(44.5,-46,1,87,"#7fd3ff","",1)
ax.text(46,-46,"glass to PRO GYM",rotation=90,fontsize=7,va="center")
M=[("DB",-26,-80,10,8),("PullUp",30,-81,9,5),("PullUp",39,-81,9,5),("Squat",-36,-60,11,9),("Bench",-15,-80,6,7),("Bench",19,-80,6,7),("Incline",11,-80,6,5),("Hack",20,-69,3,5),("Crunch",34,-66,6,3),("Row",-21,-36,9,6),("Bench",2,-70,6,7),("Row",-21,-69,9,6),("LegPress",18,-58,3,8),("Dead",-21,-20,9,6),("OHP",-36,-46,11,9),("Dead",-21,-53,9,6),("Incline",-6,-70,6,5),("Squat",-37,-16,7,6),("Crunch",34,-55,6,3),("Squat",-37,-31,7,6),("LegPress",18,-50,3,8),("Hack",12,-69,3,5),("OHP",-37,-75,6,6)]
for l,x,z,sx,sz in M: box(x,z,sx,sz,"#c9c2b2",l,fs=5)
for l,x,z,sx,sz in [("Stretch",14,-35,13,18),("Cardio",35,-34,14,24),("Desk",25,-8,9,3),("Mat",2,-80,33,9),("ArmWrestle",18,-31,3,3),("NPC",24,-40,4,4),("Leaderboards",-30,-4,22,1)]: box(x,z,sx,sz,"#d9d2c2",l,fs=5)
box(6,-26,8,12,"#6c6","SPAWN",fs=7)
# current stand
box(-6,-50,20,16,"#e0263a",None,0.25); ax.text(-6,-50,"v7 now\n(centre: NO)",ha="center",fontsize=7)
# outside
box(0,5,22,17,"#ddd","ENTRANCE",fs=6)
box(-28,10,37,30,"#b9b4d6","MEMBERS GYM",fs=7)
box(43,12,67,29,"#d6c7a0","VIP GYM",fs=7)
box(12,21,200,6,"#cfcfcf","",1); box(12,34,200,20,"#777","",1); ax.text(-50,34,"STREET",color="w",fontsize=8)
box(0,47,76,6,"#cfcfcf")
box(0,68,90,40,"#e7e2d4",None,1); ax.text(-40,84,"PLAZA (open sky)",fontsize=8)
for l,x,z,sx,sz in [("Statue",0,71,4,4),("Leaderboard",-24,71,1,25),("Cart",-16,57,4,2),("Planter",-30,54.5,4.5,4.5),("Planter",30,54.5,4.5,4.5),("Benches",31,71,2,18),("Planter",17,76,4,4.5),("BikeRack",23,52,3,1)]: box(x,z,sx,sz,"#c9c2b2",l,fs=5)
def stand(cx,cz,yaw,lab):
    # footprint 20 wide (local X) x 16 deep (local Z), front = local -Z
    r=math.radians(yaw); c,s=math.cos(r),math.sin(r)
    pts=[]
    for lx,lz in [(-10,-8),(10,-8),(10,8),(-10,8)]:
        pts.append((cx+lx*c+lz*s, cz-lx*s+lz*c))
    ax.add_patch(P.Polygon(pts,fc="#ffd45a",ec="#b0122a",lw=2,alpha=0.55))
    fx,fz=cx-8*s*1.6,cz-8*c*1.6
    ax.annotate("",xy=(cx-14*s,cz-14*c),xytext=(cx,cz),arrowprops=dict(arrowstyle="->",lw=2,color="#b0122a"))
    ax.text(cx,cz,lab,ha="center",va="center",fontsize=9,weight="bold")
stand(35,-56,90,"A")
stand(17,64,25,"B")
ax.plot([6,6],[-20,-4],"g--",lw=1); ax.plot([0,0],[-4,40],"g--",lw=1); ax.text(1,-12,"walk line",color="g",fontsize=6)
ax.set_xlim(-55,60); ax.set_ylim(95,-95); ax.set_aspect("equal")
ax.set_title("North Star stand v7: edge candidates (top-down; street at the bottom). Footprint 20x16, arrow = front",fontsize=9)
plt.savefig("candidates_plan.png",bbox_inches="tight")
