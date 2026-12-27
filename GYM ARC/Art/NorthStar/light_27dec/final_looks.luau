-- CALM LOOKS, FINAL 27 Dec 2026 (test rig, not in the game): az = ABSOLUTE ZERO, ns = NORTH STAR, whiteout = WHITEOUT
local me=game.Players.LocalPlayer
local SPIN,GLINT,WISP="11200374925","13768810492","12585595946"
local W,G,R,E={255,250,235},{255,180,50},{255,70,60},{70,225,120}
local ICE,PALE={120,205,255},{235,248,255}
local LIMBS={"UpperTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftUpperLeg","RightUpperLeg"}
local function rgb(c) local k={} for i,q in c do k[i]=ColorSequenceKeypoint.new(q[4] or (i-1)/(#c-1),Color3.fromRGB(q[1],q[2],q[3])) end return ColorSequence.new(k) end
local function side(s) local t=s=="L" and {255,55,50} or s=="R" and {50,205,95} or {255,165,50} return {{255,240,190,0},{255,200,80,.18},{t[1],t[2],t[3],.6},{t[1],t[2],t[3],1}} end
local AZ={wisp=function() return {{190,235,255,0},{90,185,255,.35},{70,80,255,1}} end,ws=2.7,wu=1.3,ls=1.8,lr=5,lu=1.8,lc={PALE,ICE},glints={{4,{PALE,ICE}}},box={10,7,3},y=5,freeze=.45}
local NS={wisp=side,ws=2.6,wu=1.2,ls=1.7,lr=4,lu=1.7,lc={W,G},glints={{3,{{255,248,225},{255,205,90}}},{1.2,{R,R}},{1.2,{E,E}}},box={11,6,2},y=6}
local WO={wisp=function() return {{255,255,255,0},{225,240,255,.4},{170,200,235,1}} end,ws=1.9,wu=.9,ls=0,lr=0,lu=1,lc={W,W},glints={{5,{{255,255,255},{235,245,255}}}},box={10,7,3},y=5,dim=.25}
local L={az=AZ,ns=NS,whiteout=WO}
local function nseq(l,s) local k={} for i,p in l do k[i]=NumberSequenceKeypoint.new(p[1],math.min(p[2]*(s or 1),p[2]==1 and not s and 1 or 1e3)) end return NumberSequence.new(k) end
local all={}
local function build(ch,D)
 all={} local root=ch.HumanoidRootPart local low,high,wide=math.huge,-math.huge,0
 for _,p in ch:GetChildren() do if p:IsA("BasePart") and p~=root then local q=root.CFrame:PointToObjectSpace(p.Position)
  if p.Name:find("Foot") then low=math.min(low,q.Y-p.Size.Y/2) end if p.Name=="Head" then high=math.max(high,q.Y+p.Size.Y/2) end if p.Name:find("UpperArm") then wide=math.max(wide,math.abs(q.X)+p.Size.X/2) end end end
 local sy=(high-low)/8 local sx=math.max(math.max(wide*2,2)/8.3,sy*.8) local sz=(sx+sy)/2
 local behind=-(ch.UpperTorso.Size.Z/2+2.2*sx)
 local function em(par,tex,rate) local e=Instance.new("ParticleEmitter") e.Name="NSHug" e.Texture="rbxassetid://"..tex e.LightInfluence=0 e.LightEmission=1 e.LockedToPart=true e.Shape=Enum.ParticleEmitterShape.Box e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume e.SpreadAngle=Vector2.new(8,8) e.Speed=NumberRange.new(.01) e.Rate=rate e.Parent=par all[e]=rate return e end
 for _,n in LIMBS do local limb=ch:FindFirstChild(n) if limb then local m=n=="UpperTorso" and 1.6 or 1
  local e=em(limb,WISP,15.3*m) e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4 e.FlipbookMode=Enum.ParticleFlipbookMode.OneShot e.Rotation=NumberRange.new(-25,25) e.Brightness=1.9 e.Color=rgb(D.wisp(n:find("Left") and "L" or n:find("Right") and "R")) e.Acceleration=Vector3.new(0,D.wu*sy*2,0) e.Lifetime=NumberRange.new(.77,1.1) e.Size=nseq({{0,D.ws*.45},{.35,D.ws},{1,D.ws*.35}},sz) local a=.3+(D.dim or 0) e.Transparency=nseq({{0,1},{.25,a},{.7,a+.2},{1,1}}) e.ZOffset=behind+.4
  if D.lr>0 then local e=em(limb,SPIN,D.lr*m) e.Orientation=Enum.ParticleOrientation.FacingCameraWorldUp e.Rotation=NumberRange.new(-6,6) e.Brightness=3.5 e.Color=rgb(D.lc) e.Acceleration=Vector3.new(0,D.lu*sy*2,0) e.Lifetime=NumberRange.new(.63,.9) e.Size=nseq({{0,D.ls*.45},{.35,D.ls},{1,D.ls*.35}},sz) e.Transparency=nseq({{0,1},{.25,.15},{.7,.35},{1,1}}) e.ZOffset=behind+.3 end end end
 local b=Instance.new("Part") b.Name="NSLight" b.Transparency=1 b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false b.Massless=true b.Size=Vector3.new(D.box[1]*sx,D.box[2]*sy,D.box[3]*sx) local cf=CFrame.new(0,low+D.y*sy,0) b.CFrame=root.CFrame*cf local w=Instance.new("Weld") w.Part0=root w.Part1=b w.C0=cf w.Parent=b b.Parent=workspace
 for _,g in D.glints do local e=em(b,GLINT,g[1]) e.Brightness=3 e.Color=rgb(g[2]) e.Lifetime=NumberRange.new(2.4,3.6) e.Size=nseq({{0,0},{.15,.8},{.5,.4},{.85,.7},{1,0}},sz) e.Transparency=nseq({{0,1},{.1,0},{.85,.05},{1,1}}) e.ZOffset=behind-.6 end
 return function() b:Destroy() for e in all do e:Destroy() end all={} end
end
local off,cur
local function rates(k) for e,r in all do e.Rate=(k<1 and e.Texture:find(SPIN)) and 0 or r*k end end -- no upright licks while lifting: they lie across the bench picture
local function quiet() return workspace:GetAttribute("NSLift") and .5 or 1 end -- half strength while lifting
workspace:GetAttributeChangedSignal("NSLift"):Connect(function() rates(quiet()) end)
workspace:GetAttributeChangedSignal("NSBurst"):Connect(function() if not cur then return end -- big rep
 if cur.freeze then for e in all do e.TimeScale=0 e.Enabled=false end task.wait(cur.freeze) for e in all do e.TimeScale=1 e.Enabled=true end end
 for e,r in all do e:Emit(math.ceil(r*.5)) end rates(2) task.wait(.8) rates(quiet()) end)
workspace:GetAttributeChangedSignal("NSLook"):Connect(function() if off then off() off=nil end cur=L[workspace:GetAttribute("NSLook")] if cur then local ok,r=pcall(build,me.Character,cur) if ok then off=r rates(quiet()) workspace:SetAttribute("NSErr",nil) else workspace:SetAttribute("NSErr",tostring(r)) end end end)
workspace:SetAttribute("NSReady",true)