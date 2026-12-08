-- Place the Coach Dex shop (8 Dec 2026). Edit mode, after insert_asset 136804674061778 into ServerStorage as "DexShopImport".
-- Layout table: GYM ARC/Art/CoachDexShop/Coach Dex shop - build and placement.md. Local (Blender) -> world:
-- world = (20.5 - X, FLOOR + Z, -4.2 + Y), i.e. anchor = CFrame.new(20.5, FLOOR, -4.2) * rotY(180) over the glTF frame.
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local props = workspace.Gym.StarterGym.Props
local FLOOR = 0
local CX, WZ = 20.5, -4.2
local B = { minX = -9.133 } -- Blender bbox min X (from build_dexshop.py)

local imp = SS:FindFirstChild("DexShopImport")
assert(imp, "no DexShopImport")
local parts = {}
for _, d in ipairs(imp:GetDescendants()) do if d:IsA("MeshPart") then table.insert(parts, d) end end
assert(#parts > 10, "few parts " .. #parts)
-- (the import comes in yawed: work in the meshes' own frame, all parts share one rotation)
local rot = parts[1].CFrame.Rotation
local mn = Vector3.new(math.huge, math.huge, math.huge)
local mx = Vector3.new(-math.huge, -math.huge, -math.huge)
for _, p in ipairs(parts) do
	assert(p.CFrame.Rotation:FuzzyEq(rot, 1e-3), "mixed rotation " .. p.Name)
	local lp = rot:Inverse() * p.Position
	mn = mn:Min(lp - p.Size / 2)
	mx = mx:Max(lp + p.Size / 2)
end
-- measured (8 Dec): in the meshes' frame x = -Blender X, y = Blender Z, z = +Blender Y (Blender bbox X -9.133..9.15, Y -7.12..0)
local origin = CFrame.new(rot * (mn - Vector3.new(-9.15, 0, -7.12))) * rot
local anchor = CFrame.new(CX, FLOOR, WZ) -- local (-Bx, Bz, By) -> world (20.5 - Bx, Bz, -4.2 + By)

local COL = { Wood = "8a5a2b", WoodDark = "4a2c14", Red = "c8242c", White = "f2ede2", Gold = "f0be3c", Metal = "3a3d44",
	Steel = "9aa1ab", Black = "1d1e22", Pine = "2f7d3a", PineDark = "1f5a2a", TubRed = "e0393e", TubBlue = "2f7fe0",
	TubGreen = "3fbf5a", TubPurple = "8a4fd8", TubOrange = "f08a24", Lid = "f7f4ea", PlateRed = "d6343a", PlateBlue = "2c6fd1",
	PlateYellow = "f2c230", PlateGreen = "39a64e", Glow = "ffd98a", FridgeGlow = "d8f2ff", Board = "26211d", Bow = "d61f2b" }
local NEON = { Glow = true, FridgeGlow = true }

-- backup the old desk + booth
local backup = SS:FindFirstChild("RemodelBackup") or Instance.new("Folder", SS)
backup.Name = "RemodelBackup"
local bk = Instance.new("Folder") bk.Name = "DexShop_8Dec" bk.Parent = backup

local model = Instance.new("Model")
model.Name = "CoachDexShop"
local meshes = Instance.new("Model") meshes.Name = "Meshes" meshes.Parent = model
for _, p in ipairs(parts) do
	local c = p:Clone()
	local key = string.gsub(c.Name, "^DS_", "")
	c.Name = key
	c.CFrame = anchor * origin:ToObjectSpace(p.CFrame)
	c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery = true, false, false, false
	c.CastShadow = not NEON[key]
	if COL[key] then c.Color = Color3.fromHex(COL[key]) end
	c.Material = if NEON[key] then Enum.Material.Neon else Enum.Material.SmoothPlastic
	c.Reflectance = if key == "Gold" then 0.15 else 0
	c.DoubleSided = true
	c.Parent = meshes
end

local function w(x, y, z) return Vector3.new(CX - x, FLOOR + z, WZ + y) end -- Blender local -> world
local function block(name, x0, x1, y0, y1, z0, z1, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CanTouch = true, true, false
	p.Transparency = 1
	p.Size = Vector3.new(math.abs(x1 - x0), math.abs(z1 - z0), math.abs(y1 - y0))
	p.CFrame = CFrame.new(w((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
	p.Parent = parent or model
	return p
end

-- the old desk's tagged Counter (PlateForgeCounter, ShopTitle "PLATE SHOP": the plate shop GO TO) becomes the new counter's collider
local fd = props:FindFirstChild("FrontDesk")
local counter = fd and fd:FindFirstChild("Counter")
assert(counter and CS:HasTag(counter, "PlateForgeCounter"), "no tagged Counter")
counter.Parent = model
counter.Transparency = 1
counter.CanCollide = true
for _, d in ipairs(counter:GetChildren()) do if d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceGui") then d.Parent = bk end end
counter.Size = Vector3.new(7.2 + 4.5 + 0.4, 3.5, 2.45)
counter.CFrame = CFrame.new(w((-7.2 + 4.5) / 2, (-4.3 - 6.75) / 2, 1.75))
block("UnitCollider", -5.9, 9.0, -1.7, 0.0, 0, 12.55)
block("PostDoorCollider", 8.1, 9.06, -2.85, -2.2, 0, 9.6)
block("PostWindowCollider", -9.06, -8.1, -2.85, -2.2, 0, 9.6)

-- lights: one warm light under the awning, one cool light in the fridge
local lamp = block("AwningLight", -0.2, 0.2, -2.6, -2.2, 8.6, 9.0)
lamp.CanCollide = false
local pl = Instance.new("PointLight") pl.Color = Color3.fromHex("ffd59a") pl.Range = 14 pl.Brightness = 1.3 pl.Shadows = false pl.Parent = lamp
local fl = block("FridgeLight", -3.95, -3.55, -0.9, -0.5, 4.0, 4.4)
fl.CanCollide = false
local pf = Instance.new("PointLight") pf.Color = Color3.fromHex("d8f2ff") pf.Range = 7 pf.Brightness = 1.2 pf.Shadows = false pf.Parent = fl

-- the sign words: one transparent face on the plaque, placed with BoardPlacer (proxy island = the sign spot, its
-- IslandSpawn out in the hall, so the face looks at the players), plain outlined text (no drawn plate)
local face = Instance.new("Part")
face.Name = "SignFace"
face.Anchored, face.CanCollide, face.CanTouch, face.CanQuery = true, false, false, false
face.Transparency = 1
face.Size = Vector3.new(16.0, 3.2, 0.05)
face.Parent = model
local sg = Instance.new("SurfaceGui")
sg.Face = Enum.NormalId.Front
sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
sg.PixelsPerStud = 40
sg.LightInfluence = 0
sg.MaxDistance = 200
sg.Parent = face
local function words(name, text, y, h, color, font)
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, h, 0)
	t.Position = UDim2.new(0, 0, y, 0)
	t.Text = text
	t.TextScaled = true
	t.FontFace = font
	t.TextColor3 = color
	t.Parent = sg
	local s = Instance.new("UIStroke") s.Thickness = 6 s.Color = Color3.fromHex("2a1606") s.Parent = t
	return t
end
local chunky = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
local title = words("Title", "COACH DEX", 0.04, 0.64, Color3.fromHex("ffc93c"), chunky)
local g = Instance.new("UIGradient") g.Rotation = 90
g.Color = ColorSequence.new(Color3.fromHex("fff1a8"), Color3.fromHex("f0a81e")) g.Parent = title
words("Sub", "PLATES  ·  SUPPLEMENTS  ·  GEAR", 0.68, 0.27, Color3.fromHex("fbf4e4"), Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy))

local proxy = Instance.new("Part")
proxy.Name = "SignSpot"
proxy.Anchored, proxy.CanCollide = true, false
proxy.Transparency = 1
proxy.Size = Vector3.new(2, 0.2, 2)
proxy.CFrame = CFrame.new(w(0, -2.24, 11.0) - Vector3.new(0, 0.1, 0))
proxy.Parent = workspace
local spawnMark = Instance.new("Part")
spawnMark.Name = "IslandSpawn"
spawnMark.Anchored = true
spawnMark.Transparency = 1
spawnMark.Size = Vector3.new(1, 1, 1)
spawnMark.Position = Vector3.new(CX, 5, -30)
spawnMark.Parent = proxy
model.Parent = props
local BoardPlacer = require(SS.Tools.BoardPlacer)
BoardPlacer.place(face, proxy, 0, { margin = 1, tiltBack = 0, groundY = FLOOR + 11.1 })
face:SetAttribute("Island", nil)
proxy:Destroy()

-- old desk + booth to the backup (the desk's Counter moved above)
local booth = props:FindFirstChild("CoachBooth")
if booth then booth.Parent = bk end
if fd then fd.Parent = bk end

-- the sign-in clipboard that sat on the old desk: onto the new counter's window end
local signIn = workspace.Gym.StarterGym:FindFirstChild("Decor") and workspace.Gym.StarterGym.Decor:FindFirstChild("SignIn")
if signIn then
	local cf, size = signIn:GetBoundingBox()
	local pv = signIn:GetPivot()
	local off = pv.Position.Y - (cf.Position.Y - size.Y / 2)
	signIn:PivotTo(CFrame.new(w(-6.3, -5.5, 3.5) + Vector3.new(0, off, 0)) * pv.Rotation)
end

-- Coach Dex behind the counter, centre of the shop, still facing the hall
local dex = workspace.NPCs["Coach Dex"]
local p0 = dex:GetPivot()
dex:PivotTo(CFrame.new(CX, p0.Position.Y, -7.4) * p0.Rotation) -- in Play GymGoerService puts him at Quests.CoachSpot (also set to 20.5, -7.4)

model.WorldPivot = CFrame.new(CX, FLOOR, WZ) -- looks -Z, into the hall
model:SetAttribute("Placeable", true)
imp.Parent = bk
return ("placed %d meshes; origin %s; dex %s"):format(#parts, tostring(origin.Position), tostring(dex:GetPivot().Position))
