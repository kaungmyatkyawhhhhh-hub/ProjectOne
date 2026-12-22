--LTDMAP2 fixes after the first look
local map=workspace.Map local EM=Enum.Material local rgb=Color3.fromRGB
for _,c in map:GetDescendants() do if c:IsA("PointLight") then c.Brightness=.55 c.Range=20 end end
local at=CFrame.new(97,0,-18)*CFrame.Angles(0,math.rad(90),0)
for _,s in game.ReplicatedStorage.LTD.Models.Kit:GetChildren() do if s.Name:match("^House") then for _,c in map:GetChildren() do if c.Name==s.Name then c.CFrame=at*s.CFrame end end end
 if s.Name:find("Bank") then s.Color=rgb(222,205,190) end end
for _,c in map:GetChildren() do if c.Name:find("Bank") then c.Color=rgb(214,190,176) elseif c.Name=="Hay" then c.Color=rgb(225,205,180) elseif c.Name=="Lamp_Glow" then c.Color=rgb(255,176,84) end end
local function part(n,p,s,m,col) local f=Instance.new("Part") f.Name=n f.Anchored=true f.CastShadow=false f.CanCollide=false f.Size=s f.Position=p f.Material=m f.Color=col f.TopSurface=Enum.SurfaceType.Smooth f.Parent=map return f end
for x=-1,1 do for z=-1,1 do part("FarPlain",Vector3.new(x*2000,-2.3,z*2000),Vector3.new(2000,2,2000),EM.Grass,rgb(168,136,72)) end end
for i=0,2 do part("Step",Vector3.new(84.6+i*1.1,-1+i*.42,-18),Vector3.new(1.4,.5+i*.02,11.6),EM.WoodPlanks,rgb(142,96,66)) end
local G=game.Lighting local A=G:FindFirstChildOfClass("Atmosphere") A.Density=.38 A.Haze=2.6 A.Offset=0 A.Color=rgb(255,190,150)
G.ColorShift_Top=rgb(120,70,30) G.Brightness=2.4 G.Bloom.Intensity=.3 G.Bloom.Threshold=1.7 G.Grade.Saturation=.08 G.ExposureCompensation=0
return 1