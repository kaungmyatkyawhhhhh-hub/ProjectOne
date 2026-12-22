--LTDMAP3 new El Silbon model in, then the whole map to 0.45 size: the player is a giant on it
local S=.45 local box=game.ReplicatedStorage.LTD.Models local R=Random.new(5)
local imp=workspace:FindFirstChild("SilbonImport",true) local out={}
if imp then
 local parts={} for _,d in imp:GetDescendants() do if d:IsA("BasePart") then parts[(d.Name:gsub("[%.]%d+$",""))]=d end end
 local a,b=parts.KitRef,parts.KitRefX local dx=b.Position-a.Position local origin=CFrame.fromMatrix(a.Position,-dx.Unit,Vector3.yAxis)+Vector3.yAxis*30
 local old=box.Silbon local m=Instance.new("Model") m.Name="Silbon"
 for _,o in old:GetChildren() do local p=parts[o.Name] assert(p,o.Name) local c=p:Clone() c:ClearAllChildren() c.Name=o.Name c.Anchored,c.CanCollide,c.CanTouch,c.CanQuery=true,false,false,false c.CFrame=origin:ToObjectSpace(p.CFrame) c.TextureID="" c.Color=o.Color c.Material=o.Material c.DoubleSided=o.DoubleSided c.CastShadow=o.CastShadow c.Parent=m table.insert(out,`{c.Name} {c.Position} was {o.Position}`) end
 old:Destroy() m.Parent=box imp:Destroy() end
local map=workspace.Map
if not map:GetAttribute("Scale") then
 for _,p in map:GetChildren() do if p:IsA("BasePart") then
  if p.Name=="FarPlain" then p.Position=Vector3.new(p.Position.X,-1.585,p.Position.Z) else p.Size*=S p.CFrame=p.CFrame.Rotation+p.Position*S end end end
 for _,l in map:GetDescendants() do if l:IsA("PointLight") then l.Range*=S l.Parent.Position*=S end end
 map:SetAttribute("Scale",S)
 local sp=workspace.SpawnLocation sp.Position=Vector3.new(-13.5,.5,1.8)
 -- invisible walls at the fence, so nobody walks off
 for _,w in {{49,0,1,70},{-49,0,1,70},{0,33,100,1},{0,-33,100,1}} do local f=Instance.new("Part") f.Name="Wall" f.Anchored=true f.Transparency=1 f.CastShadow=false f.CanQuery=false f.Size=Vector3.new(w[3],60,w[4]) f.Position=Vector3.new(w[1],30,w[2]) f.Parent=map end
 for _,p in map:GetChildren() do if p.Name=="House" or p.Name=="Rock" then p.CanCollide=true end end
 -- fill the empty ground
 local C={{-104,22},{-55,22},{-55,-34},{-4,-34},{-4,26},{46,26},{46,-18},{82,-18}}
 local function free(x,z,g) for i=1,#C-1 do local a,b=Vector2.new(unpack(C[i])),Vector2.new(unpack(C[i+1])) local d=b-a local t=math.clamp((Vector2.new(x,z)-a):Dot(d)/d:Dot(d),0,1) if (a+d*t-Vector2.new(x,z)).Magnitude<g then return false end end return (x-96)^2+(z+18)^2>400 end
 local function put(n,x,z,sc,col) local s=box.Kit[n] local c=s:Clone() c.PivotOffset=CFrame.new() c.Size*=sc*S c.CFrame=CFrame.new(x*S,0,z*S)*CFrame.Angles(0,R:NextNumber(0,6.28),0)*(s.CFrame.Rotation+s.Position*sc*S) if col then c.Color=col end c.Parent=map end
 local n=0 while n<230 do local x,z=R:NextNumber(-97,97),R:NextNumber(-65,65) if free(x,z,9.2) then n+=1 put("Tuft",x,z,R:NextNumber(.55,1.25)) end end
 n=0 while n<70 do local x,z=R:NextNumber(-97,97),R:NextNumber(-65,65) if free(x,z,8.6) and not free(x,z,16) then n+=1 put("Rock",x,z,R:NextNumber(.16,.42)) end end
 n=0 while n<16 do local x,z=R:NextNumber(-95,95),R:NextNumber(-62,62) if free(x,z,17) then n+=1 put("Bush",x,z,R:NextNumber(.45,.8)) end end
end
return {out,#map:GetChildren()}