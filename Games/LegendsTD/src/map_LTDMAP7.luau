--LTDMAP7 builds the snowy forest (Baba Yaga's map) and shows it. The other maps wait in LTD.Maps
if workspace:FindFirstChild("PoseTest") then workspace.PoseTest:Destroy() end
local L=game.ReplicatedStorage.LTD local EM=Enum.Material local rgb=Color3.fromRGB local K=L.Models.Forest local S=.45 local V3=Vector3.new
local maps=L:FindFirstChild("Maps") or Instance.new("Folder") maps.Name="Maps" maps.Parent=L
if workspace.Map:GetAttribute("Legend")==nil then workspace.Map:SetAttribute("Legend","Silbon") end
if maps:FindFirstChild("Yaga") then maps.Yaga:Destroy() end
if workspace.Map:GetAttribute("Legend")=="Yaga" then workspace.Map:Destroy() else workspace.Map.Name=workspace.Map:GetAttribute("Legend") workspace[workspace:FindFirstChild("Silbon") and "Silbon"].Parent=maps end
local mats={Ground=EM.Snow,PatchA=EM.Snow,PatchB=EM.Snow,Drift=EM.Snow,Road=EM.Ground,House=EM.WoodPlanks,Gate=EM.Wood,Fence=EM.Wood,Logs=EM.Wood,Stump=EM.Wood,Well=EM.Wood,Rock=EM.Slate,Mesa=EM.Snow}
for _,c in K:GetChildren() do if mats[c.Name] then c.Material=mats[c.Name] end if c.Name=="House" then c.Material=EM.SmoothPlastic end if c.Name:find("Glow") then c.Color=rgb(255,196,104) end if c.Name:find("Leaf") or c.Name:find("Fir") then c.DoubleSided=true end if c.Name=="Mesa" or c.Name:find("Patch") or c.Name=="Ground" or c.Name=="Drift" or c.Name:find("Bank") then c.CastShadow=false end end
local map=Instance.new("Folder") map.Name="Map" map:SetAttribute("Legend","Yaga") map:SetAttribute("Scale",S)
local R=Random.new(23) local Cfg=require(L.Config:Clone()) Cfg.use("Yaga") local C={} for i,p in Cfg.Path do C[i]=p/S end
local function light(p,at,r,b) local a=Instance.new("Attachment") a.Parent=p a.WorldPosition=at local l=Instance.new("PointLight") l.Color=rgb(255,176,92) l.Range=r l.Brightness=b l.Shadows=false l.Parent=a end
local function put(n,x,z,yaw,sc,y,col) sc=(sc or 1)*S for _,s in K:GetChildren() do if s.Name==n or s.Name:match("^"..n.."_") then local c=s:Clone() c.PivotOffset=CFrame.new() c.Size*=sc c.CFrame=CFrame.new(x*S,(y or 0)*S,z*S)*CFrame.Angles(0,math.rad(yaw or R:NextNumber(0,360)),0)*(s.CFrame.Rotation+s.CFrame.Position*sc) if col then c.Color=col end c.Parent=map if s.Name=="Lamp_Glow" then light(c,c.Position,9,.5) end end end end
local function free(x,z,gap) for i=1,#C-1 do local a,b=C[i],C[i+1] local d=b-a local t=math.clamp(((x-a.X)*d.X+(z-a.Z)*d.Z)/d:Dot(d),0,1) if (a+d*t-V3(x,0,z)).Magnitude<gap then return false end end return (x+32)^2+(z+4)^2>17^2 end
for _,n in {"Ground","Road","BankL","BankR"} do put(n,0,0,0) end
put("House",-33,-4,-90) put("Gate",97,-40,90,1.75)
for _,z in {-9,1} do local e=Instance.new("Part") e.Anchored=true e.Size=Vector3.one*.4 e.Transparency=1 e.CanCollide=false e.CanQuery=false e.CastShadow=false e.Position=V3(-22,5,z)*S e.Name="Glow" e.Parent=map light(e,e.Position,8,.7) end
for _,l in {{74,-52,-90},{30,-52,-90},{-20,-28,90},{-46,-52,-90},{-72,-14,0},{-72,22,0},{-30,46,-90},{16,22,90},{38,12,180},{62,18,0},{24,-16,90},{-8,8,-90}} do put("Lamp",l[1],l[2],l[3]) end
for i=0,17 do local x=-93+i*11 put("Fence",x,-66,180) put("Fence",x,66,0) end
for i=0,11 do local z=-61+i*11 put("Fence",-99,z,90) if z>-24 or z<-56 then put("Fence",99,z,-90) end end
-- the forest around: thick, two kinds of firs, golden birches in groups
local trees={} local function spot(x,z,gap) for _,t in trees do if (t[1]-x)^2+(t[2]-z)^2<gap*gap then return false end end return true end
local n,try=0,0 while n<210 and try<9000 do try+=1 local x,z=R:NextNumber(-190,190),R:NextNumber(-150,150) local out=math.max(math.abs(x)-103,math.abs(z)-70) if out>0 and free(x,z,20) and spot(x,z,out<26 and 7.5 or 12) then n+=1 table.insert(trees,{x,z}) local b=R:NextNumber()<.3 put(b and (n%2==0 and "BirchA" or "BirchB") or (n%3==0 and "FirSmall" or "Fir"),x,z,nil,R:NextNumber(.85,1.35)*(out>26 and 1.2 or 1)) end if n%40==0 then task.wait() end end
-- inside: trees only near the fence, so there is room to build
for _,t in {{-90,-58,"BirchA"},{-84,-50,"FirSmall"},{-92,-30,"Fir"},{-88,54,"BirchB"},{-78,58,"BirchA"},{-92,44,"FirSmall"},{-20,58,"FirSmall"},{6,60,"BirchB"},{14,56,"FirSmall"},{88,56,"BirchA"},{78,60,"Fir"},{92,44,"FirSmall"},{90,10,"BirchB"},{84,-4,"FirSmall"},{92,-14,"Fir"},{60,-60,"BirchA"},{10,-60,"FirSmall"},{-30,-60,"BirchB"},{-92,8,"BirchA"}} do put(t[3],t[1],t[2],nil,R:NextNumber(.8,1.05)) end
for _,p in {{"Well",74,34,20,1.25},{"Logs",-84,-4,80,1.3},{"Logs",82,-56,10,1.2},{"Stump",-82,8,0,1.25},{"Sled",70,-16,40,1.3},{"Sled",-52,2,100,1},{"Stump",30,54,60,1},{"Logs",-6,54,-15,1}} do put(p[1],p[2],p[3],p[4],p[5]) end
local function many(name,k,gap,x1,z1,s0,s1,fn) local m,t=0,0 while m<k and t<6000 do t+=1 local x,z=R:NextNumber(-x1,x1),R:NextNumber(-z1,z1) if free(x,z,gap) and (not fn or fn(x,z)) then m+=1 put(type(name)=="table" and name[m%#name+1] or name,x,z,nil,R:NextNumber(s0,s1),name=="PatchA" and m*.004 or 0) if m%60==0 then task.wait() end end end end
many({"PatchA","PatchB"},30,14,96,63,.8,1.7) many("Drift",44,10.5,97,64,.4,1.1) many("Drift",60,9,97,64,.18,.35) many("Rock",46,8.6,97,64,.14,.36) many("Rock",9,12,97,64,.9,1.7,function(x,z) return math.abs(x)>84 or math.abs(z)>54 end) many("Shroom",26,9.6,97,64,.55,1.1) many("Bush",16,14,97,64,.6,1.1,function(x,z) return math.abs(x)>80 or math.abs(z)>50 end) many("Bush",40,20,130,90,.9,1.6,function(x,z) return math.abs(x)>102 or math.abs(z)>69 end)
for i=1,26 do local a=i/26*math.pi*2 local M=K.Mesa local c=M:Clone() c.Name="Hill" c.PivotOffset=CFrame.new() c.Size=V3(170,M.Size.Y*(.8+.3*math.sin(i*2.4)),70) c.CFrame=CFrame.new(math.cos(a)*400,c.Size.Y/2-6,math.sin(a)*400)*CFrame.Angles(0,-a+math.pi/2,0) c.Parent=map end
local function part(n,p,s,m,col) local f=Instance.new("Part") f.Name=n f.Anchored=true f.CastShadow=false f.CanCollide=false f.Size=s f.Position=p f.Material=m f.Color=col f.Parent=map return f end
for x=-1,1 do for z=-1,1 do part("FarPlain",V3(x*2000,-1.585,z*2000),V3(2000,2,2000),EM.Snow,rgb(222,232,248)) end end
for i=0,2 do part("Step",V3(-20.4-i*1.1,-1+i*.42,-4)*S,V3(1.4,.5,11)*S,EM.WoodPlanks,rgb(142,96,66)) end
for _,w in {{49,0,1,70},{-49,0,1,70},{0,33,100,1},{0,-33,100,1}} do local f=part("Wall",V3(w[1],30,w[2]),V3(w[3],60,w[4]),EM.Plastic,rgb(255,255,255)) f.Transparency=1 f.CanCollide=true f.CanQuery=false end
for _,p in map:GetChildren() do if p.Name=="House" or p.Name=="Well" then p.CanCollide=true end end
-- unseen floors: the sunken road and the ground around it
local xs,zs={-110,110},{-90,90} for _,a in C do for _,s in {-6.4,6.4} do table.insert(xs,a.X+s) table.insert(zs,a.Z+s) end end table.sort(xs) table.sort(zs)
local function floor(c,s) local f=part("Floor",c*S,s*S,EM.Plastic,rgb(255,255,255)) f.Transparency=1 f.CanCollide=true end
floor(V3(0,-3.2,0),V3(400,4,300))
for i=1,#xs-1 do for j=1,#zs-1 do local x,z=(xs[i]+xs[i+1])/2,(zs[j]+zs[j+1])/2 local w,h=xs[i+1]-xs[i],zs[j+1]-zs[j] if w>.05 and h>.05 then local on=false for k=1,#C-1 do local a,b=C[k],C[k+1] if x>math.min(a.X,b.X)-6.4 and x<math.max(a.X,b.X)+6.4 and z>math.min(a.Z,b.Z)-6.4 and z<math.max(a.Z,b.Z)+6.4 then on=true end end if not on then floor(V3(x,-.6,z),V3(w,1.2,h)) end end end end
-- falling snow
local sky=part("Snow",V3(0,24,0),V3(96,1,66),EM.Plastic,rgb(255,255,255)) sky.Transparency=1 sky.CanQuery=false
local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.EmissionDirection=Enum.NormalId.Bottom e.Rate=70 e.Lifetime=NumberRange.new(8,10) e.Speed=NumberRange.new(2.4,3.6) e.SpreadAngle=Vector2.new(16,16) e.Size=NumberSequence.new(.16) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.08,.1),NumberSequenceKeypoint.new(.9,.1),NumberSequenceKeypoint.new(1,1)}) e.LightInfluence=.6 e.LightEmission=.3 e.Color=ColorSequence.new(rgb(255,255,255)) e.Parent=sky
map.Parent=workspace
local G=game.Lighting for k,v in Cfg.Look.Light do G[k]=v end for _,q in {"Atmosphere","Grade","Bloom"} do for k,v in Cfg.Look[q] do G[q][k]=v end end
return `{#map:GetChildren()} parts, trees {n}, maps {#maps:GetChildren()}`