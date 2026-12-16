# Mutation run: copies the CFX folder, applies one deliberate bug at a time and checks the tests fail.
# Usage (from the CFX folder): python tools/mutate.py <path to lune.exe>
import shutil, subprocess, sys, os, re
LUNE=sys.argv[1]
muts=[
 ("M1 container roll sign flipped (AT37)","src/client/Core/Crane.luau","CFrame.Angles(0, 0, th / 2)","CFrame.Angles(0, 0, -th / 2)"),
 ("M2 pendulum acceleration term sign flipped","src/client/Core/Crane.luau","- (self.a_t / L) * math.cos(self.theta)","+ (self.a_t / L) * math.cos(self.theta)"),
 ("M3 targeting offset 3.25 -> 3.0 (AT9/18)","src/shared/Config.luau","TargetingOffset = 3.25","TargetingOffset = 3.0"),
 ("M4 roll sign flipped (AT17)","src/client/Core/Ship.luau","self.target = -math.rad(","self.target = math.rad("),
 ("M5 pendulum damping removed (AT28)","src/shared/Config.luau","Damping = 1.4","Damping = 0"),
 ("M6 swing switch does nothing (AT29)","src/client/Core/Crane.luau","\tself.swing = on\n\tif not on then","\tself.swing = true\n\tif not on then"),
 ("M7 pivot lowered 40 -> 39 (AT31 clearance)","src/shared/Config.luau","TrolleyPivotY = 40","TrolleyPivotY = 39"),
 ("M8 drop does not snap to live slot (AT9/18)","src/client/Core/Drop.luau","self.cf = slot -- landing: exactly the live SlotCF","self.cf = slot * CFrame.new(0, 0.5, 0)"),
 ("M10 ease end state wrong: thetaDot not zeroed at the end (M1.1)","src/client/Core/Crane.luau","self.theta, self.thetaDot = 0, 0\n\t\tself.easing = false","self.theta, self.thetaDot = 0, 0.01\n\t\tself.easing = false"),
 ("M11 topple goes to the wrong sign (M1.1)","src/client/Core/Ship.luau","self.toppleTo = -sign * math.rad(s.ToppleDeg)","self.toppleTo = sign * math.rad(s.ToppleDeg)"),
 ("M12 ease is not linear: theta not scaled by (1 - t/0.2) (M1.1)","src/client/Core/Crane.luau","self.theta = self.easeTheta0 * (1 - self.easeTick / ticks)","self.theta = self.easeTheta0 * (1 - (self.easeTick / ticks) ^ 2)"),
 ("M13 rock amplitude 4 -> 5 deg (M1.1)","src/shared/Config.luau","RockDeg = 4","RockDeg = 5"),
 ("M14 topple does not hold: spring runs after the ramp (M1.1)","src/client/Core/Ship.luau","self.toppleTick = math.min(self.toppleTick + 1, ticks)","self.toppleTick = self.toppleTick + 1\n\t\tif self.toppleTick > ticks then\n\t\t\tself.toppleTick = nil\n\t\t\treturn\n\t\tend"),
 ("M9 clamp leaves outward thetaDot","src/client/Core/Crane.luau","if self.theta * self.thetaDot > 0 then\n\t\t\tself.thetaDot = 0\n\t\tend","")
]
out=[]
for name,path,old,new in muts:
    work="mut_work"
    shutil.rmtree(work,ignore_errors=True)
    shutil.copytree(".",work,ignore=shutil.ignore_patterns("logs*","mut_work","docs"))
    p=os.path.join(work,path)
    s=open(p,newline='').read().replace('\r\n','\n')
    assert old in s,(name,old)
    open(p,'w',newline='').write(s.replace(old,new,1))
    r=subprocess.run([LUNE,"run","tests/run.luau","logs_mut"],cwd=work,capture_output=True,text=True)
    fails=[l for l in r.stdout.splitlines() if l.startswith("[FAIL]")]
    ids=sorted(set(re.findall(r"\[FAIL\] (\S+)",l)[0] for l in fails))
    out.append((name,len(fails),ids))
    print(name,"->",len(fails),"failing cases",ids)
shutil.rmtree("mut_work",ignore_errors=True)
