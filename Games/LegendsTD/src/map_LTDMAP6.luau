--LTDMAP6 brings the forest kit, the hut and her helpers in from their two uploads
local box=game.ReplicatedStorage.LTD.Models local EM=Enum.Material local rgb=Color3.fromRGB
local function load(id,name)
 local got=game:GetService("AssetService"):LoadAssetAsync(id) got.Name=name got.Parent=workspace
 local parts={} for _,d in got:GetDescendants() do if d:IsA("BasePart") then local n=d.Name:gsub("[%.]%d+$","") if not parts[n] then parts[n]=d end end end
 local a,b=parts.KitRef,parts.KitRefX local dx=b.Position-a.Position local origin=CFrame.fromMatrix(a.Position,-dx.Unit,Vector3.yAxis)+Vector3.yAxis*30
 local out={} for n,p in parts do if p:IsA("MeshPart") and not n:find("KitRef") then local c=p:Clone() c:ClearAllChildren() c.Name=n c.Anchored,c.CanCollide,c.CanTouch,c.CanQuery=true,false,false,false c.CFrame=origin:ToObjectSpace(p.CFrame) c.PivotOffset=c.CFrame:Inverse() c.Color=Color3.new(1,1,1) c.TextureID="" c.Material=EM.SmoothPlastic
  if n:find("Glow") or n=="Hut_Eyes" then c.Material=EM.Neon c.Color=rgb(255,190,96) c.CastShadow=false end out[n]=c end end
 got:Destroy() return out
end
local r={}
local f=load(109139504750478,"ForestImport") if box:FindFirstChild("Forest") then box.Forest:Destroy() end
local K=Instance.new("Folder") K.Name="Forest" for n,c in f do c.Parent=K table.insert(r,`{n} {c.Size}`) end K.Parent=box
local y=load(129031923098131,"YagaImport") if box:FindFirstChild("Yaga") then box.Yaga:Destroy() end
local H=Instance.new("Model") H.Name="Yaga"
for n,c in y do local h=n:match("^Hut_(.+)$") if h then c.Name=h c.PivotOffset=CFrame.new() c.Parent=H if h=="Pupil" then c.CastShadow=false end else if box.Cast:FindFirstChild(n) then box.Cast[n]:Destroy() end c.PivotOffset=CFrame.new() c.Parent=box.Cast end table.insert(r,`{n} {c.Position} | {c.Size} {c.PivotOffset.Position}`) end
H.Parent=box
local o=box.Cast.Sack_Body table.insert(r,`old cast: {o.Position} {o.PivotOffset.Position} {o.CastShadow} {o.RenderFidelity} silbon {box.Silbon.Eyes.Color} {box.Silbon.Eyes.Material}`)
return table.concat(r,"\n")