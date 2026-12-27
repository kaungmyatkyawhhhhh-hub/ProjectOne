-- CALM LOOKS, FINAL (round 3, 27 Dec 2026): test rig for a Client execute_luau in Play, not in the game. Seen in Play: standing, walking, big rep, bench, small and biggest body.
-- up < 0 = the mist falls. Lifting: _G.mul(.5). Big rep: _G.rep(true) for az (stands still .45 s, then flares), _G.rep(false) for ns.
local pl=game.Players.LocalPlayer
_G.clean=function() local t=pl.PlayerGui:FindFirstChild("Tutorial") if t then t.Enabled=false end if workspace:FindFirstChild("LiftBeam") then for _,b in workspace.LiftBeam:GetDescendants() do if b:IsA("Beam") then b.Enabled=false end end end for _,d in workspace.Camera:GetChildren() do if d.Name=="GuideOutline" then d.Enabled=false end end if workspace:FindFirstChild("LocalTrainers") then workspace.LocalTrainers.Parent=nil end for _,h in workspace.NPCs:GetChildren() do if h:IsA("Model") and (h:GetPivot().Position-Vector3.new(0,4,-34)).Magnitude<60 then h.Parent=nil end end end
_G.back=function(d,y) local ch=pl.Character local c=workspace.CurrentCamera c.CameraType=Enum.CameraType.Custom c.CameraSubject=ch.Humanoid local p=Vector3.new(0,y or 4.3,-34) ch.HumanoidRootPart.Anchored=true ch:PivotTo(CFrame.new(p)*CFrame.Angles(0,math.pi,0)) local h=p+Vector3.new(0,1.5,0) c.CFrame=CFrame.lookAt(h+Vector3.new(0,4.5,-(d or 15.5)),h) end
_G.ALL={"UpperTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftUpperLeg","RightUpperLeg"}
_G.UP={"UpperTorso","LeftUpperArm","RightUpperArm"} _G.ARMS={"LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm"}
_G.LEGS={"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftLowerArm","RightLowerArm"}
local function rgb(c) if type(c[1])=="number" then c={c,c} end local k={} for i,q in c do k[i]=ColorSequenceKeypoint.new(q[4] or (i-1)/(#c-1),Color3.fromRGB(q[1],q[2],q[3])) end return ColorSequence.new(k) end
local function ns(l,s) local k={} for i,p in l do k[i]=NumberSequenceKeypoint.new(p[1],p[2]*(s or 1)) end return NumberSequence.new(k) end
_G.off=function() if _G.made then for _,e in _G.made do e:Destroy() end end _G.made={} end
_G.build=function(layers) _G.off() local ch=pl.Character local root=ch.HumanoidRootPart local low,high,wide=math.huge,-math.huge,0
 for _,p in ch:GetChildren() do if p:IsA("BasePart") and p~=root then local q=root.CFrame:PointToObjectSpace(p.Position) if p.Name:find("Foot") then low=math.min(low,q.Y-p.Size.Y/2) end if p.Name=="Head" then high=math.max(high,q.Y+p.Size.Y/2) end if p.Name:find("UpperArm") then wide=math.max(wide,math.abs(q.X)+p.Size.X/2) end end end
 local sy=(high-low)/8 local sx=math.max(math.max(wide*2,2)/8.3,sy*.8) local sz=(sx+sy)/2 local behind=-(ch.UpperTorso.Size.Z/2+2.2*sx)
 for _,D in layers do local hosts={} if D.box then local b=Instance.new("Part") b.Name="NSLight" b.Transparency=1 b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false b.Massless=true b.Size=Vector3.new(D.box[1]*sx,D.box[2]*sy,D.box[3]*sx) local cf=CFrame.new(0,low+D.y*sy,0) b.CFrame=root.CFrame*cf local w=Instance.new("Weld") w.Part0=root w.Part1=b w.C0=cf w.Parent=b b.Parent=workspace hosts={b} _G.made[#_G.made+1]=b else for _,n in D.on do hosts[#hosts+1]=ch:FindFirstChild(n) end end
  for _,h in hosts do local e=Instance.new("ParticleEmitter") e.Name="NSHug" e.Texture="rbxassetid://"..D.tex e.LightInfluence=0 e.LightEmission=D.le or 1 e.LockedToPart=true e.Shape=Enum.ParticleEmitterShape.Box e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume e.Speed=NumberRange.new(.01) e.Rate=D.rate*(h.Name=="UpperTorso" and 1.6 or 1) e.Brightness=D.br or 1 e.Color=rgb((D.pair and h.Name:find("Right")) and D.pair or D.color) e.Acceleration=Vector3.new(0,(D.up or 0)*sy*2,0) e.Drag=D.drag or 0 e.Lifetime=NumberRange.new(D.life*.7,D.life) e.Size=ns(D.size,sz) e.Transparency=ns(D.fade or {{0,1},{.25,D.a or .3},{.7,(D.a or .3)+.15},{1,1}}) e.ZOffset=behind+(D.z or 0) local r=D.rot or 25 e.Rotation=NumberRange.new(-r,r) if D.spin then e.RotSpeed=NumberRange.new(-D.spin,D.spin) end if D.upright then e.Orientation=Enum.ParticleOrientation.FacingCameraWorldUp end
   if D.grid then e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4 e.FlipbookMode=Enum.ParticleFlipbookMode.OneShot end e.Parent=h _G.made[#_G.made+1]=e end end end
_G.WISP,_G.GLINT,_G.BOLT="12585595946","13768810492","18833071284"
_G.AZ={ -- ABSOLUTE ZERO
 {on=_G.ALL,tex=_G.WISP,grid=true,rate=14,life=1.5,size={{0,1.6},{.4,3.4},{1,2.6}},a=.15,le=.35,br=1.3,color={{60,140,255,0},{20,70,255,.4},{25,30,190,1}},up=-1,rot=180,z=-.5},
 {on=_G.ALL,tex=_G.WISP,grid=true,rate=12,life=.9,size={{0,1},{.4,2},{1,1.2}},a=.2,le=1,br=2.6,color={{235,250,255,0},{130,215,255,.6},{60,140,255,1}},up=-.8,rot=180,z=.3},
 {on=_G.ARMS,tex=_G.BOLT,grid=true,rate=1.1,life=.45,size={{0,2.6},{1,2.8}},a=.05,le=1,br=4,color={{215,245,255},{110,190,255}},rot=180,z=.2},
 {box={10,6,3},y=4.2,tex=_G.GLINT,rate=5,life=3.2,size={{0,0},{.12,.9},{.5,.45},{.85,.8},{1,0}},a=0,le=1,br=3,color={{235,250,255},{150,215,255}},rot=0,z=-.6}}
_G.NS={ -- NORTH STAR
 {on=_G.ALL,tex=_G.WISP,grid=true,rate=13,life=1.2,size={{0,1.6},{.4,3.1},{1,1.6}},a=.15,le=.3,br=1.25,color={{255,200,40,0},{230,155,12,.45},{150,85,0,1}},up=.45,rot=180,z=-.5},
 {on=_G.ALL,tex=_G.WISP,grid=true,rate=11,life=.9,size={{0,1},{.4,1.9},{1,.9}},a=.2,le=1,br=2.2,color={{255,252,230,0},{255,228,130,.5},{255,190,50,1}},up=.4,rot=180,z=.3},
 {box={9.2,3.6,1.5},y=6,tex=_G.GLINT,rate=2.4,life=1.8,size={{0,0},{.3,3},{.55,2.2},{.75,2.9},{1,0}},a=0,le=1,br=4,color={{255,252,235},{255,225,140}},rot=0,z=.4},
 {box={10,6,2},y=5,tex=_G.GLINT,rate=5,life=2.8,size={{0,0},{.2,.8},{.6,.4},{1,0}},a=0,le=1,br=3,color={{255,240,180},{255,205,90}},rot=0,z=-.6}}
_G.WO={ -- WHITEOUT
 {on=_G.ALL,tex=_G.WISP,grid=true,rate=12,life=1.2,size={{0,1.2},{.4,2.3},{1,1.8}},a=.3,le=.35,br=1.1,color={{235,245,255,0},{190,210,235,.5},{130,150,185,1}},up=-.6,rot=180,z=-.5},
 {box={9,7,3},y=5,tex=_G.GLINT,rate=6,life=3,size={{0,0},{.15,.7},{.5,.35},{.85,.6},{1,0}},a=0,le=1,br=3,color={{255,255,255},{225,240,255}},rot=0,z=-.6}}
_G.mul=function(k) for _,e in _G.made do if e:IsA("ParticleEmitter") then e.Rate*=k end end end
_G.rep=function(freeze) local es={} for _,e in _G.made do if e:IsA("ParticleEmitter") then es[#es+1]=e end end if freeze then for _,e in es do e.TimeScale=0 end task.wait(.45) for _,e in es do e.TimeScale=1 end end for _,e in es do e:Emit(math.ceil(e.Rate*.45)) end end
_G.back() _G.build(_G.AZ)
