--LTDMAP8 El Silbon with baked shadows (art/glb/silbon_ao.glb, asset 100331009127605), always drawn in full detail
local box=game.ReplicatedStorage.LTD.Models local f=workspace.AO_Test local new=f.NewFull
for _,o in box.Silbon:GetChildren() do local n=new:FindFirstChild(o.Name) assert(n and (n.Position-o.Position).Magnitude<.01,o.Name) end
local r={} for _,o in box.Silbon:GetChildren() do local n=new[o.Name] table.insert(r,`{o.Name} {o.MeshId}`) n.Transparency=o.Transparency n.CastShadow=o.CastShadow for k,v in o:GetAttributes() do n:SetAttribute(k,v) end for _,c in o:GetChildren() do c.Parent=n end o:Destroy() n.Parent=box.Silbon end
f:Destroy() table.insert(r,`now {#box.Silbon:GetChildren()} parts, test folder gone {workspace:FindFirstChild("AO_Test")==nil}`)
return table.concat(r,"\n")