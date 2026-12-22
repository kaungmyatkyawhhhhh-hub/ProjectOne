--LTDMAP4 a ring of far hills over the blue strip, and a brighter golden evening
local map=workspace.Map local M=game.ReplicatedStorage.LTD.Models.Kit.Mesa
for _,p in map:GetChildren() do if p.Name=="Hill" then p:Destroy() end end
for i=1,26 do local a=i/26*math.pi*2 local c=M:Clone() c.Name="Hill" c.PivotOffset=CFrame.new() c.Size=Vector3.new(M.Size.X*1.15,M.Size.Y*(.62+.22*math.sin(i*2.4)),M.Size.Z*.8) c.CFrame=CFrame.new(math.cos(a)*520,c.Size.Y/2-3,math.sin(a)*520)*CFrame.Angles(0,-a+math.pi/2,0) c.Color=Color3.fromRGB(196,160,150) c.CastShadow=false c.Parent=map end
local G=game.Lighting G.ExposureCompensation=.22 G.Brightness=2.9 G.Grade.Saturation=.12
for _,p in map:GetChildren() do if p.Name=="Ground" then p.Color=Color3.fromRGB(255,240,205) elseif p.Name=="FarPlain" then p.Color=Color3.fromRGB(206,168,92) end end
return #map:GetChildren()