-- North Star as light alone (27 Dec 2026): test rig. Play, CLIENT Script (RunContext Client). Attributes on workspace: NSLook = "rays" | "tail" | "shower" | "" ; NSErr = error text
-- Space: feet 0, head top 8, body 8.3 wide (the biggest body); scaled to the real body. Everything is drawn behind the body, nothing solid, nothing on the floor.
local RS=game:GetService("RunService") local me=game.Players.LocalPlayer
local GOLDFALL,SPIN,FLARE,GLINT="115535465048627","11200374925","73381503218353","13768810492"
local W,Y,G,R,E={255,250,235},{255,225,140},{255,180,50},{255,70,60},{70,225,120}
local C={0,7,1.6}
local L={}
local function add(t,x) t[#t+1]=x end
local function ray(t,g,a,r0,r1,wf,wc,tip,br)
 local d={math.sin(math.rad(a)),math.cos(math.rad(a))}
 local function p(r) return {C[1]+d[1]*r,C[2]+d[2]*r,C[3]} end
 local q={p(r0),p(r0+(r1-r0)/3),p(r0+(r1-r0)*2/3),p(r1)}
 if wf>0 then add(t,{k="b",g=g,tex=GOLDFALL,pts=q,w={wf,.25},c={W,Y,G,tip},a={{0,1},{.18,.35},{.6,.1},{1,1}},tile=9,sp=.55,br=br}) end
 add(t,{k="b",g=g,tex=SPIN,pts=q,w={wc,wc},c={W,W,Y,tip},a={{0,.7},{.25,0},{1,0}},tile=0,sp=0,br=br})
end
do -- A: a north star of long rays that breathes and slowly turns behind the shoulders
 local t={} L.rays=t
 ray(t,"cross",0,1.2,8.4,3,3.6,R,3.4) ray(t,"cross",90,1.4,8.2,3,3.4,E,3.4) ray(t,"cross",-90,1.4,8.2,3,3.4,E,3.4) ray(t,"cross",180,1.2,6,2,2.6,R,3)
 for _,a in {45,135,225,315} do ray(t,"cross",a,1.4,6,2,2.4,G,3) end
 for i=0,7 do ray(t,"turn",22.5+45*i,1.6,i%2==0 and 6.8 or 5,0,1.3,i%2==0 and R or E,3) end
 add(t,{k="f",pos=C,size=10,c=Y,a=.45,br=2})
 add(t,{k="p",pos={0,8,.6},box={16,8,2},rate=4})
end
do -- B: one star high over the head, its light pours down behind the shoulders
 local t={} L.tail=t local S={0,12.6,1.8}
 local F={{-7.6,4.4,R},{-5.6,2.8,Y},{-3.4,2,E},{3.4,2,E},{5.6,2.8,Y},{7.6,4.4,R}}
 for i,f in F do local x=f[1]
  local q={{S[1]+x*.03,S[2]-.4,S[3]},{x*.12,10.4,2},{x*.95,9.4,2.2},{x,f[2],2}}
  add(t,{k="b",tex=GOLDFALL,pts=q,w={.5,3.6},c={W,Y,G,f[3]},a={{0,.6},{.2,.15},{.7,.2},{1,1}},tile=10,sp=.4+i%3*.05,br=3.6,sway={.3,.2,6+i*.6}})
  add(t,{k="b",tex=SPIN,pts=q,w={2.4,2.4},c={W,W,Y,f[3]},a={{0,.3},{.4,0},{1,.1}},tile=0,sp=0,br=3.2,sway={.3,.2,6+i*.6}})
 end
 add(t,{k="f",pos=S,size=8,c=W,a=.05,br=3}) add(t,{k="f",pos=S,size=4,c=Y,a=.2,br=3})
 add(t,{k="p",pos={0,8,.6},box={14,8,2},rate=5})
end
do -- C: shooting stars fall slanted behind the player
 local t={} L.shower=t
 local X={{-3,1.9,0,R},{1,1.6,.45,Y},{4.5,2.1,.2,E},{8,1.7,.75,Y},{11,2,.55,R},{-6,1.8,.85,Y},{6.5,1.9,.95,W}}
 for _,x in X do add(t,{k="s",from={x[1]+2,15.5,2},to={x[1]-6.5,4.5,2},len=5.2,period=x[2],phase=x[3],w=2.6,c={W,Y,G,x[4]},br=4}) end
 add(t,{k="p",pos={0,8,.6},box={16,9,2},rate=5})
end
do -- the ABSOLUTE ZERO wings of 27 Dec, only to measure against: the cover check must FAIL on them
 local t={} L.wings=t local ICE,WH,DP,TP={120,205,255},{235,248,255},{40,110,255},{165,95,255}
 local F={{{.8,6.4,2.2},{2,12.4,2.6},{7,17,2.6},{12.6,12.6,2}},{{.8,6.2,2.2},{2.4,11,2.6},{7.4,14,2.6},{11.6,8.6,2}},{{.8,6,2.2},{2.6,9.6,2.6},{7,11,2.6},{9.8,5.2,2}},{{.8,5.8,2.2},{2.6,8,2.6},{5.8,8.2,2.6},{7.2,2.8,2}}}
 for _,s in {-1,1} do for i,f in F do local q={} for k=1,4 do q[k]={s*f[k][1],f[k][2],f[k][3]} end
  if i<4 then add(t,{k="b",tex="127491416628606",pts=q,w={1.2,4.2},c={ICE,ICE,DP,TP},a={{0,1},{.2,.55},{.45,.1},{.75,.25},{1,1}},tile=10,sp=.4,br=3.2}) end
  add(t,{k="b",tex=SPIN,pts=q,w={4.5,4.5},c={WH,WH,ICE,TP},a={{0,.5},{.3,0},{1,0}},tile=0,sp=0,br=3.5}) end end
end
-- CALM looks (owner, 27 Dec: "will be annoying for the player"): light that hugs the body. Each limb gives off its own light, drawn behind it,
-- so only a thin edge shows round the outline, it follows every lift, and the view ahead stays free. Nothing starts on the head.
local LIMBS={"UpperTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftUpperLeg","RightUpperLeg"}
local WISP="12585595946"
do -- ABSOLUTE ZERO, cold fire: white-blue licks of cold on the outline
 L.coldfire={
  {k="h",tex=WISP,grid=true,rate=5,size=2.6,up=1.6,life=1,a=.45,c={{40,110,255},{110,80,255}},br=2.5},
  {k="h",tex=SPIN,rate=7,size=2.3,up=2.6,life=.75,a=.1,along=true,c={{240,250,255},{110,200,255}},br=4},
  {k="p",pos={0,5,0},box={10,7,3},rate=4,still=true,c={{235,248,255},{150,215,255}}}}
end
do -- ABSOLUTE ZERO, frozen moment: a cold edge of light and snow light that hangs still
 L.frozen={
  {k="h",tex="135372379751880",rate=3,size=3.2,up=.15,life=1.6,a=.35,c={{120,205,255},{60,120,255}},br=3},
  {k="p",pos={0,5,0},box={11,8,4},rate=11,still=true,c={{255,255,255},{140,210,255}}}}
end
do -- NORTH STAR, small star: the star stays as wide as the shoulders, gold light on the outline
 local t={} L.smallstar=t
 ray(t,"cross",0,1,4.6,1.6,2.4,R,3) ray(t,"cross",90,1,5.4,1.4,2.2,E,3) ray(t,"cross",-90,1,5.4,1.4,2.2,E,3)
 for _,a in {45,-45} do ray(t,"cross",a,1,4.4,0,1.7,G,2.6) end
 add(t,{k="h",tex=SPIN,rate=4,size=1.9,up=1.6,life=.9,a=.2,along=true,c={Y,G},br=3})
 add(t,{k="p",pos={0,6,.4},box={12,6,2},rate=4})
end
do -- NORTH STAR, stardust: only gold light on the outline with a few red and green sparks that fall slowly
 L.stardust={
  {k="h",tex=WISP,grid=true,rate=4,size=2.4,up=1.1,life=1.1,a=.5,c={G,{255,110,40}},br=2.5},
  {k="h",tex=SPIN,rate=6,size=2.1,up=2,life=.9,a=.1,along=true,c={W,G},br=3.6},
  {k="p",pos={0,6,.4},box={12,6,2},rate=5},{k="p",pos={0,6,.4},box={12,6,2},rate=2,c={R,R}},{k="p",pos={0,6,.4},box={12,6,2},rate=2,c={E,E}}}
end
-- Round 2 (after the first Play): one steady thin edge of light + soft licks + upright light + few still sparks. flash = only on a big rep, freeze = everything stops for a moment.
do local ICE,PALE,DEEP={120,205,255},{235,248,255},{50,120,255}
 L.frost2={freeze=true,
  {k="h",tex="135372379751880",rate=5,size=2.5,up=.1,life=1.6,a=.62,c={ICE,DEEP},br=2.4},
  {k="h",tex=WISP,grid=true,rate=9,size=2.7,up=1.3,life=1.1,a=.3,c={PALE,ICE},br=2.2},
  {k="h",tex=SPIN,rate=5,size=1.8,up=1.8,life=.9,a=.15,along=true,c={PALE,ICE},br=3.5},
  {k="p",pos={0,5,0},box={10,7,3},rate=4,still=true,c={PALE,ICE}}}
 L.rim2={freeze=true,
  {k="h",tex="135372379751880",rate=8,size=2.5,up=.05,life=1.8,a=.45,c={PALE,ICE},br=2.6},
  {k="p",pos={0,5,0},box={10.5,7.5,3},rate=8,still=true,c={{255,255,255},ICE}}}
end
do local FL={} for _,x in {{0,5.2,R},{90,6,E},{-90,6,E},{45,4.6,G},{-45,4.6,G}} do ray(FL,"cross",x[1],1,x[2],1.8,2.6,x[3],3.4) end for _,b in FL do b.flash=true end
 local function with(t) for _,b in FL do add(t,b) end return t end
 L.gold2=with({
  {k="h",tex="135372379751880",rate=5,size=2.4,up=.1,life=1.6,a=.62,c={G,{255,120,30}},br=2.2},
  {k="h",tex=WISP,grid=true,rate=9,size=2.6,up=1.2,life=1.1,a=.32,c={Y,{255,150,50}},br=2.2},
  {k="h",tex=SPIN,rate=4,size=1.7,up=1.7,life=.9,a=.15,along=true,c={W,G},br=3.4},
  {k="p",pos={0,6,.4},box={11,6,2},rate=3},{k="p",pos={0,6,.4},box={11,6,2},rate=1.2,c={R,R}},{k="p",pos={0,6,.4},box={11,6,2},rate=1.2,c={E,E}}})
 L.dust2=with({ -- the gold runs DOWN from the shoulders
  {k="h",tex="135372379751880",rate=8,size=2.4,up=-.12,life=1.7,a=.5,c={Y,G},br=2.3},
  {k="h",tex=SPIN,rate=7,size=1.9,up=-1.6,life=1,a=.12,along=true,c={W,G},br=3.4},
  {k="p",pos={0,6,.4},box={10.5,6,2},rate=5},{k="p",pos={0,6,.4},box={10.5,6,2},rate=1.2,c={R,R}},{k="p",pos={0,6,.4},box={10.5,6,2},rate=1.2,c={E,E}}})
end
local function nseq(l,s) local k={} for _,p in l do add(k,NumberSequenceKeypoint.new(p[1],p[2]*(s or 1))) end return NumberSequence.new(k) end
local function rgb(c) if type(c[1])~="table" then return ColorSequence.new(Color3.fromRGB(c[1],c[2],c[3])) end local k={} for i,q in c do add(k,ColorSequenceKeypoint.new((i-1)/(#c-1),Color3.fromRGB(q[1],q[2],q[3]))) end return ColorSequence.new(k) end
local function build(ch,def)
 local root=ch.HumanoidRootPart local low,high,wide=math.huge,-math.huge,0
 for _,p in ch:GetChildren() do if p:IsA("BasePart") and p~=root then local q=root.CFrame:PointToObjectSpace(p.Position)
  if p.Name:find("Foot") then low=math.min(low,q.Y-p.Size.Y/2) end if p.Name=="Head" then high=math.max(high,q.Y+p.Size.Y/2) end if p.Name:find("UpperArm") then wide=math.max(wide,math.abs(q.X)+p.Size.X/2) end end end
 local sy=(high-low)/8 local sx=math.max(math.max(wide*2,2)/8.3,sy*.8) local sz=(sx+sy)/2
 local m=Instance.new("Model") m.Name="NSLight" local step={} local extra={} local burst={} local hit=-9
 local behind=-(ch.UpperTorso.Size.Z/2+2.2*sx)
 local function at(p) return Vector3.new(p[1]*sx,low+p[2]*sy,p[3]*sx*.35) end
 local function part(cf,size) local b=Instance.new("Part") b.Transparency=1 b.Size=size b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false b.Massless=true b.CFrame=root.CFrame*cf local w=Instance.new("Weld") w.Part0=root w.Part1=b w.C0=cf w.Parent=b b.Parent=m return b,w end
 local core=part(CFrame.new(),Vector3.one) local mid=CFrame.new(at(C)) local groups={}
 for g,f in {cross=function(t) return 5*math.sin(t*.6) end,turn=function(t) return t*7 end} do local b,w=part(mid,Vector3.one) groups[g]=b add(step,function(t) w.C0=mid*CFrame.Angles(0,0,math.rad(f(t))) end) end
 local function beam(L,par) local a0,a1=Instance.new("Attachment"),Instance.new("Attachment") a0.Parent=par a1.Parent=par
  local b=Instance.new("Beam") b.Texture="rbxassetid://"..(L.tex or SPIN) b.Attachment0=a0 b.Attachment1=a1 b.Width0=L.w[1]*sz b.Width1=L.w[2]*sz b.Segments=20 b.FaceCamera=true
  if (L.tile or 0)==0 then b.TextureMode=Enum.TextureMode.Stretch b.TextureLength=1 b.TextureSpeed=0 else b.TextureMode=Enum.TextureMode.Wrap b.TextureLength=L.tile*sz b.TextureSpeed=L.sp end
  b.LightInfluence=0 b.LightEmission=1 b.Brightness=L.br b.Color=rgb(L.c) b.ZOffset=behind b.Parent=par return b,a0,a1 end
 for i,L in ipairs(def) do
  if L.k=="b" then
   local par=L.g and groups[L.g] or core
   local function P(p) if L.g then return Vector3.new((p[1]-C[1])*sz,(p[2]-C[2])*sz,0) end return at(p) end
   local b,a0,a1=beam(L,par) local p0,p1,p2,p3=P(L.pts[1]),P(L.pts[2]),P(L.pts[3]),P(L.pts[4])
   local function aim(f,t,w) local x=(t-f).Unit local z=x:Cross(Vector3.yAxis) z=if z.Magnitude<.05 then Vector3.zAxis else z.Unit return CFrame.fromMatrix(w,x,z:Cross(x),z) end
   a0.CFrame=aim(p0,p1,p0) a1.CFrame=aim(p2,p3,p3) b.CurveSize0=(p1-p0).Magnitude b.CurveSize1=(p3-p2).Magnitude b.Transparency=nseq(L.a) b.ZOffset=behind-i*.03
   if L.flash then b.Enabled=false add(step,function() local u=(os.clock()-hit)/.9 b.Enabled=u<1 if u<1 then local f=1-(1-u)^2*math.min(u*8,1) local k={} for _,p in L.a do add(k,NumberSequenceKeypoint.new(p[1],p[2]+(1-p[2])*f)) end b.Transparency=NumberSequence.new(k) end end) end
   if L.sway then local c=a1.CFrame add(step,function(t) local s=math.sin(t*math.pi*2/L.sway[3]) a1.CFrame=c+Vector3.new(L.sway[1]*sx*s,L.sway[2]*sy*s,0) end) end
  elseif L.k=="s" then
   local b,a0,a1=beam({w={L.w,.2},c=L.c,br=L.br},core) b.CurveSize0=0 b.CurveSize1=0
   local A,B=at(L.from),at(L.to) local d=(B-A).Unit
   local e=Instance.new("ParticleEmitter") e.Texture="rbxassetid://"..FLARE e.LightInfluence=0 e.LightEmission=1 e.Brightness=3 e.Color=rgb(W) e.Size=NumberSequence.new(2.4*sz) e.Speed=NumberRange.new(0) e.Lifetime=NumberRange.new(.12) e.Rate=14 e.LockedToPart=true e.ZOffset=behind e.Parent=a0
   add(step,function(t) local u=(t/L.period+L.phase)%1 local h=A+(B-A)*u a0.Position=h a1.Position=h-d*L.len*sz local f=math.clamp(math.min(u,1-u)*5,0,1) b.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1-f),NumberSequenceKeypoint.new(1,1)}) e.Transparency=NumberSequence.new(1-f) end)
  elseif L.k=="h" then
   for _,n in LIMBS do local limb=ch:FindFirstChild(n) if limb then
    local e=Instance.new("ParticleEmitter") e.Name="NSHug" e.Texture="rbxassetid://"..L.tex e.LightInfluence=0 e.LightEmission=1 e.Brightness=L.br e.Color=rgb(L.c)
    if L.grid then e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4 e.FlipbookMode=Enum.ParticleFlipbookMode.OneShot e.Rotation=NumberRange.new(-25,25) end
    if L.along then e.Orientation=Enum.ParticleOrientation.FacingCameraWorldUp e.Rotation=NumberRange.new(84,96) end if L.squash then e.Squash=NumberSequence.new(L.squash) end
    e.Shape=Enum.ParticleEmitterShape.Box e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume e.SpreadAngle=Vector2.new(8,8) e.Speed=NumberRange.new(.01)
    e.Acceleration=Vector3.new(0,L.up*sy*2,0) e.Lifetime=NumberRange.new(L.life*.7,L.life) e.Rate=L.rate*(n=="UpperTorso" and 1.6 or 1)
    e.Size=nseq({{0,L.size*.45},{.35,L.size},{1,L.size*.35}},sz) e.Transparency=nseq({{0,1},{.25,L.a},{.7,L.a+.2},{1,1}}) e.ZOffset=behind+.6-i*.1 e.Parent=limb
    add(extra,e) add(burst,{e,L.rate}) end end
  else
   local pt=L.k=="p" local a=pt and part(CFrame.new(at(L.pos)),Vector3.new(L.box[1]*sx,L.box[2]*sy,L.box[3]*sx)) or part(CFrame.new(at(L.pos)),Vector3.one*.1)
   local e=Instance.new("ParticleEmitter") e.LightInfluence=0 e.LightEmission=1 e.ZOffset=behind-.6
   if pt then e.Texture="rbxassetid://"..GLINT e.Brightness=3 e.Color=L.c and rgb(L.c) or ColorSequence.new(Color3.fromRGB(255,248,225),Color3.fromRGB(255,205,90)) e.Shape=Enum.ParticleEmitterShape.Box e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume e.EmissionDirection=Enum.NormalId.Bottom e.Speed=L.still and NumberRange.new(0,.05) or NumberRange.new(.5*sy,1.1*sy) e.Lifetime=NumberRange.new(2.4,3.6) e.Rate=L.rate e.Size=nseq({{0,0},{.15,.8},{.5,.4},{.85,.7},{1,0}},sz) e.Transparency=nseq({{0,1},{.1,0},{.85,.05},{1,1}})
   else e.Texture="rbxassetid://"..FLARE e.Brightness=L.br e.Color=rgb(L.c) e.LockedToPart=true e.Speed=NumberRange.new(0) e.Lifetime=NumberRange.new(2) e.Rate=1 e.Size=nseq({{0,L.size*.92},{.5,L.size*1.06},{1,L.size*.92}},sz) e.Transparency=nseq({{0,1},{.5,L.a},{1,1}}) end
   e.Parent=a
  end
 end
 m.Parent=workspace local t0=os.clock() local c=RS.RenderStepped:Connect(function() for _,f in step do f(os.clock()-t0) end end)
 local b=workspace:GetAttributeChangedSignal("NSBurst"):Connect(function() if def.freeze then for _,x in burst do x[1].TimeScale=.03 end task.wait(.45) for _,x in burst do x[1].TimeScale=1 end end hit=os.clock() for _,x in burst do x[1]:Emit(math.ceil(x[2]*.6)) end end)
 return function() b:Disconnect() c:Disconnect() m:Destroy() for _,e in extra do e:Destroy() end end
end
local off
workspace:GetAttributeChangedSignal("NSLook"):Connect(function() if off then off() off=nil end local n=workspace:GetAttribute("NSLook") if L[n] then local ok,r=pcall(build,me.Character,L[n]) if ok then off=r else workspace:SetAttribute("NSErr",tostring(r)) end end end)
workspace:SetAttribute("NSReady",true)
