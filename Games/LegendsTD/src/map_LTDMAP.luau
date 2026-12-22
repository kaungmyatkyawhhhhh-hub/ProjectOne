--LTDMAP builds the plains map from the kit (KitImport in workspace the first time, LTD.Models.Kit after that)
local L=game.ReplicatedStorage.LTD local box=L.Models local EM=Enum.Material local rgb=Color3.fromRGB
local imp=workspace:FindFirstChild("KitImport")
if imp then
 local parts={} for _,d in imp:GetDescendants() do if d:IsA("BasePart") then local n=d.Name:gsub("[%.]%d+$","") if not parts[n] then parts[n]=d end end end
 local a,b=parts.KitRef,parts.KitRefX local dx=b.Position-a.Position local origin=CFrame.fromMatrix(a.Position,-dx.Unit,Vector3.yAxis)+Vector3.yAxis*30
 if box:FindFirstChild("Kit") then box.Kit:Destroy() end local K=Instance.new("Folder") K.Name="Kit"
 for n,p in parts do if p:IsA("MeshPart") and not n:find("KitRef") then local c=p:Clone() c:ClearAllChildren() c.Name=n c.Anchored,c.CanCollide,c.CanTouch,c.CanQuery=true,false,false,false c.CFrame=origin:ToObjectSpace(p.CFrame) c.PivotOffset=c.CFrame:Inverse() c.Color=Color3.new(1,1,1) c.TextureID="" c.Material=EM.SmoothPlastic c.Parent=K end end
 K.Parent=box imp:Destroy() end
local mats={Ground=EM.Grass,PatchA=EM.Grass,PatchB=EM.Grass,Road=EM.Ground,House=EM.Plaster,House_Roof=EM.ClayRoofTiles,House_Wood=EM.WoodPlanks,Gate=EM.Wood,Fence=EM.Wood,Crate=EM.Wood,Barrel=EM.Wood,Rock=EM.Slate,Mesa=EM.Sandstone,Hay=EM.Fabric,Lamp=EM.Metal,PumpTower=EM.Metal}
local K=box.Kit for _,c in K:GetChildren() do if mats[c.Name] then c.Material=mats[c.Name] end if c.Name:find("Glow") then c.Material=EM.Neon c.Color=rgb(255,190,96) c.CastShadow=false end if c.Name=="Palm" or c.Name=="Tuft" or c.Name=="PumpWheel" then c.DoubleSided=true end if c.Name=="Mesa" or c.Name:find("Patch") or c.Name=="Ground" then c.CastShadow=false end end
if workspace:FindFirstChild("Map") then workspace.Map:Destroy() end
workspace.Terrain:Clear()
local map=Instance.new("Folder") map.Name="Map" local R=Random.new(11) local C=require(L.Config:Clone())
local function light(p,at,r,b) local a=Instance.new("Attachment") a.Parent=p a.WorldPosition=at local l=Instance.new("PointLight") l.Color=rgb(255,176,92) l.Range=r l.Brightness=b l.Shadows=false l.Parent=a end
local function put(n,x,z,yaw,sc,y) for _,s in K:GetChildren() do if s.Name==n or s.Name:match("^"..n.."_") then local c=s:Clone() local f=s.CFrame local at=CFrame.new(x,y or 0,z)*CFrame.Angles(0,math.rad(yaw or 0),0) sc=sc or 1 c.Size*=sc c.PivotOffset=CFrame.new() c.CFrame=at*(f.Rotation+f.Position*sc) c.Parent=map if s.Name=="Lamp_Glow" then light(c,c.Position,26,1.6) end end end end
local function free(x,z,gap) for i=1,#C.Path-1 do local a,b=C.Path[i],C.Path[i+1] local d=(b-a) local t=math.clamp(((x-a.X)*d.X+(z-a.Z)*d.Z)/d:Dot(d),0,1) if (a+d*t-Vector3.new(x,0,z)).Magnitude<gap then return false end end return (x-96)^2+(z+18)^2>19^2 end
for _,n in {"Ground","Road","BankL","BankR"} do put(n,0,0) end
put("House",97,-18,-90) for _,z in {-26,-10} do local e=Instance.new("Part") e.Anchored=true e.Size=Vector3.one e.Transparency=1 e.CanCollide=false e.CastShadow=false e.Position=Vector3.new(86,6,z) e.Name="Glow" e.Parent=map light(e,e.Position,22,1.6) end
put("Gate",-92,22,90) put("PumpTower",70,46) put("PumpWheel",70,46) put("PumpTower",-78,-52,0,.8) put("PumpWheel",-78,-52,0,.8)
for _,l in {{-80,33,180},{-46,34,180},{-66,-10,0},{-44,-24,90},{-14,-45,90},{8,6,180},{-15,14,0},{22,15,90},{57,14,180},{36,-14,0},{66,-28,90},{-84,11,0}} do put("Lamp",l[1],l[2],l[3]) end
for _,p in {{-88,-28},{-30,58},{22,-54},{88,30},{-72,58},{26,-4},{-28,-8},{58,-58},{-112,44},{-112,-50},{114,56},{4,74},{118,-54},{-20,-78},{46,80},{-150,0},{150,10}} do put("Palm",p[1],p[2],R:NextInteger(0,359),R:NextNumber(.85,1.2)) end
for i=0,17 do local x=-93+i*11 put("Fence",x,-66,0) put("Fence",x,66,0) end
for i=0,11 do local z=-61+i*11 if z>36 or z<8 then put("Fence",-99,z,90) end end
for _,p in {{-66,-24},{14,42},{60,4},{-14,-52},{-82,42},{32,-34},{-20,40},{82,52}} do put("Rock",p[1],p[2],R:NextInteger(0,359),R:NextNumber(.9,2)) put("Rock",p[1]+3.4,p[2]+1,R:NextInteger(0,359),R:NextNumber(.5,.8)) end
for _,p in {{78,-42,20,1.4},{83,-38,80,1.4},{74,6,-30,1.3},{-86,42,40,1.3},{-34,-54,10,1.4}} do put("Hay",p[1],p[2],p[3],p[4]) end
for _,p in {{84,-4},{87,-2.4},{-84,8}} do put("Barrel",p[1],p[2],0) end for _,p in {{84,-32,10},{87.4,-33,40},{-82,37,20}} do put("Crate",p[1],p[2],p[3]) end
local n=0 while n<34 do local x,z=R:NextNumber(-96,96),R:NextNumber(-63,63) if free(x,z,14) then n+=1 put(n%2==0 and "PatchA" or "PatchB",x,z,R:NextInteger(0,359),R:NextNumber(.8,1.7),n*.002) end end
n=0 while n<150 do local x,z=R:NextNumber(-125,125),R:NextNumber(-85,85) if free(x,z,9.5) then n+=1 for q=1,R:NextInteger(1,3) do put("Tuft",x+R:NextNumber(-1.6,1.6),z+R:NextNumber(-1.6,1.6),R:NextInteger(0,359),R:NextNumber(.7,1.2)) end end if n%30==0 then task.wait() end end
n=0 while n<26 do local x,z=R:NextNumber(-125,125),R:NextNumber(-85,85) if (math.abs(z)>57 or math.abs(x)>100) and free(x,z,12) then n+=1 put("Bush",x,z,R:NextInteger(0,359),R:NextNumber(.8,1.5)) end end
for _,p in {{-330,-190,10,1.1},{-90,-400,0,1.4},{220,-350,-20,1},{430,-60,70,1.2},{-430,150,80,1.2},{330,290,120,1.1},{-240,370,40,1.3},{60,430,0,1}} do put("Mesa",p[1],p[2],p[3],p[4],-2) end
-- unseen floors: the sunken road and the ground around it
local xs,zs={-110,110},{-90,90} for i,a in C.Path do for _,s in {-6.4,6.4} do table.insert(xs,a.X+s) table.insert(zs,a.Z+s) end end table.sort(xs) table.sort(zs)
local function floor(c,s) local f=Instance.new("Part") f.Name="Floor" f.Anchored=true f.Transparency=1 f.CastShadow=false f.Size=s f.Position=c f.CanQuery=true f.Parent=map end
floor(Vector3.new(0,-3.2,0),Vector3.new(400,4,300))
for i=1,#xs-1 do for j=1,#zs-1 do local x,z=(xs[i]+xs[i+1])/2,(zs[j]+zs[j+1])/2 local w,h=xs[i+1]-xs[i],zs[j+1]-zs[j] if w>.05 and h>.05 then local on=false for k=1,#C.Path-1 do local a,b=C.Path[k],C.Path[k+1] if x>math.min(a.X,b.X)-6.4 and x<math.max(a.X,b.X)+6.4 and z>math.min(a.Z,b.Z)-6.4 and z<math.max(a.Z,b.Z)+6.4 then on=true end end if not on then floor(Vector3.new(x,-.6,z),Vector3.new(w,1.2,h)) end end end end
map.Parent=workspace
local G=game.Lighting G.ClockTime=17.62 G.GeographicLatitude=20 G.Brightness=3 G.ExposureCompensation=.1 G.Ambient=rgb(92,74,104) G.OutdoorAmbient=rgb(136,108,138) G.ColorShift_Top=rgb(255,170,90) G.ShadowSoftness=.25
local A=G:FindFirstChildOfClass("Atmosphere") A.Density=.34 A.Offset=.15 A.Color=rgb(255,178,128) A.Decay=rgb(210,96,92) A.Glare=.4 A.Haze=2.1
G.Grade.Saturation=.18 G.Grade.Contrast=.12 G.Grade.TintColor=rgb(255,244,234) G.Bloom.Intensity=.45 G.Bloom.Threshold=1.3
return #map:GetChildren()