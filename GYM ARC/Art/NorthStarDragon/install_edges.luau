-- Install the Neon blade edges (Head_Edge) into GymAssets.NorthStarDragon (Edit, under the Studio lock).
-- Before: insert_asset 116794429880071 (glb v3b, Open Cloud, group 33151111) as ServerStorage.NSD_v3b_import.
-- Head_Edge rides the head (Owner = "Head"): its offset is taken from the imported Head -> Head_Edge pair, so it lands on
-- the template's head exactly. Neon white-hot (Blade Ball edge look), no shadows, no collisions.
local SS = game:GetService("ServerStorage")
local tpl = game.ReplicatedStorage.GymAssets.NorthStarDragon
local imp = SS:FindFirstChild("NSD_v3b_import")
assert(imp, "insert the v3b asset first")
local function piece(m, name)
	local n = m:FindFirstChild(name .. "_Node")
	return n and n:FindFirstChild(name) or m:FindFirstChild(name, true)
end
local ih, ie = piece(imp, "Head"), piece(imp, "Head_Edge")
assert(ih and ie, "import is missing Head / Head_Edge")
local old = tpl:FindFirstChild("Head_Edge")
if old then old:Destroy() end
local e = ie:Clone()
e.Name = "Head_Edge"
e.Material = Enum.Material.Neon
e.Color = Color3.fromRGB(255, 244, 222)
e.Anchored, e.CanCollide, e.CanQuery, e.CanTouch, e.CastShadow = true, false, false, false, false
e.CFrame = tpl.Head.CFrame * ih.CFrame:ToObjectSpace(ie.CFrame)
e:SetAttribute("Owner", "Head")
e.Parent = tpl
imp:Destroy()
return "Head_Edge installed, size " .. tostring(e.Size)
