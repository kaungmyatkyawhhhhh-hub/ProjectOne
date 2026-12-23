# one growth curve for the sculpt, the render rig and the Studio builder (no scipy: Blender reads this too).
# Owner rule: every spurt must be visible. 26 sculpts (z = 0, a..y = 1..25); each spurt one body region jumps, the others creep.
import math
CYC = dict(arm=1, tor=2, leg=0); SHARE = .25            # step g belongs to the region with CYC == g % 3; 25% of the growth is spread evenly
REG = dict(UpperArm="arm", LowerArm="arm", Hand="arm", UpperTorso="tor", LowerTorso="tor", IN="arm", UpperLeg="leg", LowerLeg="leg", Foot="leg", HX="leg")
ENDS = dict(UpperTorso=(.474, .640), LowerTorso=(.356, .330), UpperArm=(.150, .335), LowerArm=(.152, .328), Hand=(.118, .185), UpperLeg=(.162, .360), LowerLeg=(.166, .290), Foot=(.168, .205), HX=(.117, .158), IN=(.226, .262))      # r50: chunky like Mammoth / Iron Vik (owner 22 Dec: ours looked skinny and thin)
DC = [(0, 0), (1, .40), (3, .57), (6, .70), (9, .82), (12, .93), (15, 1.03), (18, 1.12), (21, 1.20), (25, 1.28)]      # muscle definition over stages
def eff(reg, g):         # how far a region has grown at stage g, in stages
    js = [s for s in range(1, 26) if s % 3 == CYC[reg]]; return SHARE * g + (1 - SHARE) * 25 * sum(s <= g for s in js) / len(js)
HIPS = [(0, .356), (1, .338), (3, .322), (6, .318), (9, .318), (15, .326), (25, .346)]      # r48: slim hips from the first spurts, so the band never stands over the thighs like a skirt
THIGH = [(0, 1.22), (3, 1.10), (9, 1.0135), (15, .957), (25, .925)]      # the r48 thigh piece reaches the crotch: its width against the r47 piece at the same muscle size
def lin(T, g):
    for (x0, y0), (x1, y1) in zip(T, T[1:]):
        if g <= x1: return y0 + (y1 - y0) * (g - x0) / (x1 - x0)
UP = [(0, 0), (3, 0), (9, .16), (15, .25), (25, .27)]      # r49: thighs rise to the waistband at big stages (no hip block shows), in thigh units
FLARE = [(0, 1), (25, 1)]
HIPSW = [(0, 0.3560), (1, 0.3423), (2, 0.3300), (3, 0.3318), (4, 0.3330), (5, 0.3622), (6, 0.3644), (7, 0.3685), (8, 0.3958), (9, 0.3979), (10, 0.4006), (11, 0.4236), (12, 0.4261), (13, 0.4277), (14, 0.4472), (15, 0.4483), (16, 0.4507), (17, 0.4713), (18, 0.4715), (19, 0.4756), (20, 0.4938), (21, 0.4962), (22, 0.4986), (23, 0.5191), (24, 0.5216), (25, 0.5191)]      # r50: real width of the finished band piece (measured, 'HIPS needs')
def hip0(g): return lin(HIPS, g)
def width(k, g):
    if k == "LowerTorso":
        return lin(HIPSW, g)
    e = (eff(REG[k], g) / 25) ** (.62 if REG[k] == 'leg' else .8); a, b = ENDS[k]; return a * (b / a) ** e * (lin(THIGH, g) if k == "UpperLeg" else 1)
def dval(k, g):
    e = eff(REG[k], g)
    for (x0, y0), (x1, y1) in zip(DC, DC[1:]):
        if e <= x1: return y0 + (y1 - y0) * (e - x0) / (x1 - x0)
    return DC[-1][1]
def shspan(g): return 2 * (width("UpperArm", g) + width("IN", g))      # shoulder width follows the arms, so an arm never sinks into the chest
def letter(g): return "z" if g == 0 else chr(96 + g)
def stage(l): return 0 if l == "z" else ord(l) - 96

# r53 (owner 22 Dec: "we should keep the robloxian 2.0's hand and feet because its gonna be our style"): stock hands and feet on every stage, scaled a little
def hdk(g): return 1 / (1 + .3 * g / 25 / .785)      # the head keeps one size while the body grows (owner, 17 Dec; Config.Body.DrawScale): its share of the body
def hs(g): return 1 + .55 * g / 25      # 23 Dec, owner: our big one must look like it beats Silver: small hands on huge arms looked weak
def fs(g): return 1 + .28 * g / 25 
def nk(g): return 1 - .012 * min(g / 8, 1) - .033 * max(0, (g - 8) / 17)      # neck height: the head sinks between the traps on big stages
def ankh(g): return .0547 * fs(g)
