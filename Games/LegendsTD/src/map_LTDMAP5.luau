--LTDMAP5 far hills: closer and lower, less blue haze (the default sky is dark blue below the horizon and tints far things)
local A=game.Lighting:FindFirstChildOfClass("Atmosphere") local r=`{A.Density} {A.Offset} {A.Color} {A.Haze}`
A.Offset=.75 A.Density=.27 A.Haze=1.6
for i,p in workspace.Map:GetChildren() do if p.Name=="Hill" then local d=Vector3.new(p.Position.X,0,p.Position.Z).Unit p.Size=Vector3.new(170,p.Size.Y,60) p.CFrame=p.CFrame.Rotation+d*400+Vector3.new(0,p.Size.Y/2-9,0) p.Color=Color3.fromRGB(226,176,150) end end
return r