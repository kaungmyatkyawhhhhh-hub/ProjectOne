# Mutation run: copies the CFX folder, applies one deliberate bug at a time and checks the tests fail.
# Usage (from the CFX folder): python tools/mutate.py <path to lune.exe>
import shutil, subprocess, sys, os, re
LUNE=sys.argv[1]
ONLY=sys.argv[2:]  # optional: mutant ids to run, e.g. M16 M17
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
 ("M15 D1 fix removed: swing off during the ease lets theta come back (M2)","src/client/Core/Crane.luau","\tif not self.swing then\n\t\t-- D1 (CL-004 M1.1 review): swing switched off during the ease keeps\n\t\t-- theta at 0; the ease still counts its 12 ticks (decision 4).\n\t\tself.theta, self.thetaDot = 0, 0\n\tend\nend","end"),
 ("M16 NEW_SHIP guard off by one: clock <= limit (M2, AT39)","src/client/Core/Session.luau","return self.running and self.clockTicks < self:limitTicks()","return self.running and self.clockTicks <= self:limitTicks()"),
 ("M17 setOutcome is not write-once (M2)","src/client/Core/Session.luau","\tif rec.outcome ~= nil then\n\t\tself.ignoredWrites += 1\n\t\treturn false\n\tend\n","\t"),
 ("M18 1%-low uses the slowest frame only (M2, AT35a)","src/client/Core/FrameStats.luau","local k = math.ceil(f.LowFraction * n - 1e-9)","local k = 1"),
 ("M19 input rules not enforced (M2, AT33)","src/client/Core/Machine.luau","\tif allowed ~= nil and not allowed[self.state] then\n\t\treturn false\n\tend\n","\t"),
 ("M20 shifted flag inverted (M2, AT29/38)","src/client/Core/Machine.luau","local shifted = (col ~= self.trolleyColAtDrop)","local shifted = (col == self.trolleyColAtDrop)"),
 ("M21 Retry does not reset the ship (M2, AT10)","src/client/Core/Machine.luau","\tself:_resetShipState()\n\tself.record.attempts += 1","\tself.placed = 0\n\tself.record.attempts += 1"),
 ("M22 no hoist ease before the pickup (M2)","src/client/Core/Machine.luau","\t\t\tcrane:easeToRest()\n\t\t\tself.sub = \"ease\"","\t\t\tself.sub = \"ease\""),
 ("M23 SAIL does not write completed on entry (M2, AT6)","src/client/Core/Machine.luau","\tself:_setOutcome(self.record, \"completed\", nil) -- on entry, before the animation\n","\t"),
 ("M24 cutoff does not abandon the open ship (M2, AT34/39)","src/client/Core/Machine.luau","\tself:_setOutcome(self.record, \"abandoned\", \"cutoff\")\n","\t"),
 ("M25 first-8 count uses 7 drops (M2, AT38)","src/client/Core/Recorder.luau","countShifted(self.swingSeq, 1, 8)","countShifted(self.swingSeq, 1, 7)"),
 ("M26 no 10 s warm-up (M2, AT35)","src/client/Core/FrameStats.luau","if self.loadSeconds <= self.cfg.Frames.WarmupSeconds then\n\t\tself.unmeasured += 1","if false then\n\t\tself.unmeasured += 1"),
 ("M27 tutorial limit 121 s instead of 120 (M2, AT39)","src/shared/Config.luau","Limit = 120, Grace = 0","Limit = 121, Grace = 0"),
 ("M28 frame after a focus regain is measured (M2, AT35)","src/client/Core/FrameStats.luau","\tself.lostAt = nil\n\tself.skipNext = true","\tself.lostAt = nil\n\tself.skipNext = false"),
 ("M29 unsafe threshold > 3 instead of >= 3 (M2, AT6)","src/client/Core/Machine.luau","math.abs(self.ship.M) >= self.cfg.Ship.UnsafeM","math.abs(self.ship.M) > self.cfg.Ship.UnsafeM"),
 ("M30 the tutorial drops enter the Swing sequence (M2, AT38)",'src/client/Core/Recorder.luau','if group == "swing" then\n\t\ttable.insert(self.swingSeq','if group ~= "rigid" then\n\t\ttable.insert(self.swingSeq'),
 ("M31 Retry does not count the attempt (M2, AT10)","src/client/Core/Machine.luau","\tself.record.attempts += 1\n","\t"),
 ("M32 refused drops are not recorded (M2, AT4/38)","src/client/Core/Machine.luau","\t\t\tself.recorder:onRefused(self.group)\n","\t\t\t"),
 ("M33 topple threshold > 5 instead of >= 5 (M2, AT5)","src/client/Core/Machine.luau","math.abs(self.ship.M) >= self.cfg.Ship.ToppleM","math.abs(self.ship.M) > self.cfg.Ship.ToppleM"),
 ("M34 container not detached at DROP (M2)","src/client/Core/Machine.luau","function Machine:_onDROPPING()\n\tself.crane:setLength(self.cfg.Rope.LEmpty) -- detach\nend","function Machine:_onDROPPING()\nend"),
 ("M35 tutorial ends with AWAIT_NEXT instead of the segment end (M2)","src/client/Core/Machine.luau","if self.session.segment == 0 and self.shipsDone >= self.cfg.Machine.TutorialShips then","if false then"),
 ("M36 moderator end does not mark the open ship (M2, AT34)","src/client/Core/Machine.luau","\t\tself:_setOutcome(self.record, \"abandoned\", \"moderatorEnd\")\n","\t"),
 ("M37 last-8 count starts one drop late (M2, AT38)","src/client/Core/Recorder.luau","countShifted(self.swingSeq, n - 7, n)","countShifted(self.swingSeq, n - 6, n)"),
 ("M38 first-8 / last-8 shown only above 16 drops (M2, AT38)","src/client/Core/Recorder.luau","if n >= 16 then","if n > 16 then"),
 ("M9 clamp leaves outward thetaDot","src/client/Core/Crane.luau","if self.theta * self.thetaDot > 0 then\n\t\t\tself.thetaDot = 0\n\t\tend","")
]
out=[]
for name,path,old,new in muts:
    if ONLY and name.split()[0] not in ONLY: continue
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
