import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt, matplotlib.patches as P, math
def base(ax, title):
    def box(cx,cz,sx,sz,c="#c9c2b2",l=None,fs=5,a=1,ec="#333",ls="-"):
        ax.add_patch(P.Rectangle((cx-sx/2,cz-sz/2),sx,sz,fc=c,ec=ec,lw=0.6,alpha=a,ls=ls))
        if l: ax.text(cx,cz,l,ha="center",va="center",fontsize=fs)
    box(0,-46.5,88,85,"#f3efe6")
    for cx,cz,sx,sz in [(-44,-46,1,87),(-26,-90,36,1),(26,-90,36,1)]: box(cx,cz,sx,sz,"#555")
    box(44.5,-46,1,87,"#7fd3ff"); ax.text(46,-30,"glass / PRO GYM",rotation=90,fontsize=6)
    box(0,-90,16,1,"#f7c","",); ax.text(0,-92.5,"yard door",ha="center",fontsize=5)
    for l,x,z,sx,sz in [("DB",-26,-80,10,8),("PullUp",30,-81,9,5),("PullUp",39,-81,9,5),("Squat",-36,-60,11,9),("Bench",-15,-80,6,7),("Bench",19,-80,6,7),("Incl",11,-80,6,5),("Hack",20,-69,3,5),("Row",-21,-36,9,6),("Bench",2,-70,6,7),("Row",-21,-69,9,6),("LP",16,-58,3,8),("Dead",-21,-20,9,6),("OHP",-36,-46,11,9),("Dead",-21,-53,9,6),("Incl",-6,-70,6,5),("Squat",-37,-16,7,6),("LP",16,-50,3,8),("Hack",12,-69,3,5),("OHP",-37,-75,6,6),("Crunch",26,-73,6,3),("Crunch",34,-73,6,3),("Stretch",14,-35,13,18),("Cardio",35,-34,14,24),("Mat",2,-80,33,9)]: box(x,z,sx,sz,l=l)
    box(6,-26,8,12,"#6c6","SPAWN",7)
    box(34,-149,156,118,"#eef6fb",None,1,ec="#9bb"); ax.text(60,-185,"WINTER YARD (snow)",fontsize=8)
    for l,x,z,sx,sz in [("Arch",4,-101,20,3),("Island3",-11,-111,13,11),("Island5",-27,-101,9,10),("Island6",32,-103,8,10),("Lamp",-3,-111,3,3),("Sign",0,-121,6,4),("CaneShop",-23,-126,14,10),("Pine",-30,-112,9,9),("Crate",-19,-118,4,3)]: box(x,z,sx,sz,"#cfe3d0",l)
    ax.set_xlim(-50,50); ax.set_ylim(-135,-15); ax.set_aspect("equal"); ax.set_title(title,fontsize=9)
    return box
def stand(ax,cx,cz,yaw,lab):
    r=math.radians(yaw); c,s=math.cos(r),math.sin(r)
    pts=[(cx+lx*c+lz*s, cz-lx*s+lz*c) for lx,lz in [(-10.2,-8.2),(10.2,-8.2),(10.2,8.2),(-10.2,8.2)]]
    ax.add_patch(P.Polygon(pts,fc="#ffd45a",ec="#b0122a",lw=2,alpha=0.7))
    ax.annotate("",xy=(cx-13*s,cz-13*c),xytext=(cx,cz),arrowprops=dict(arrowstyle="->",lw=2,color="#b0122a"))
    ax.text(cx,cz,lab,ha="center",va="center",fontsize=8,weight="bold")
fig,axs=plt.subplots(1,2,figsize=(15,10),dpi=100)
# A: north bay, centred on the hall axis; hall wall opened x -18..18; bay z -90..-120 (36 x 30), roofed at 18
b=base(axs[0],"(a) NORTH BAY: back wall opened x-18..18, bay 36 x 30 (z -90..-120), roof 18\nstand centred, faces spawn down the hall; yard door moves to the bay's east side")
b(0,-105,36,30,"#ffe9ee",None,0.8,ec="#b0122a",ls="--")
stand(axs[0],-3,-108,180,"NS")
b(14,-108,6,26,"#f7c","walk\nto yard",5,0.6)
b(18,-120,1,1,"#f7c")
axs[0].plot([6,6,10,14,14],[-26,-60,-86,-95,-121],"g--",lw=1.2); axs[0].text(-12,-128,"moves: Arch -> (14,-123), Island3, Lamp, Sign, Island5 (-27,-101 ok), yard path start",fontsize=6)
# B: east-back corner bay
b2=base(axs[1],"(b) EAST-BACK BAY: back wall opened x 10..44, bay 34 x 28 (z -90..-118), roof 18\nstand faces the hall diagonally; yard door stays; Pull-Ups + Crunch move")
b2(27,-104,34,28,"#ffe9ee",None,0.8,ec="#b0122a",ls="--")
stand(axs[1],27,-106,150,"NS")
axs[1].text(-12,-128,"moves: 2 Pull-Ups -> west back row, 2 Crunch -> east wall, Island6 (32,-103), yard path east edge",fontsize=6)
for ax in axs: ax.plot([6],[-26],"go")
plt.tight_layout(); plt.savefig("bay_options.png",bbox_inches="tight")
