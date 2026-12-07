-- North Star stand v2 install (Edit, 7 Dec 2026, north-star). Run with execute_luau AFTER the mesh model
-- (asset 129915076834337, from NorthStarStand.glb) was inserted as ServerStorage.NorthStarStandMesh.
-- Moves workspace.Gym.NorthStarStand to the entrance hall (the old Progress Mirror wall, right of the gym door),
-- swaps the Part plinth + sign for the Blender meshes, re-lays the sign UI (chips row, countdown) and pre-fills its
-- static words so the Edit view is not blank. Idempotent: run it again after a fix.
local SS = game:GetService("ServerStorage")
local st = workspace.Gym.NorthStarStand
local mesh = SS:FindFirstChild("NorthStarStandMesh")
assert(mesh, "insert the mesh model first")
local O = Vector3.new(-8.5, 0, -7.2)          -- plinth bottom-centre (layout table v2)
do -- the floor's real height under that spot
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { st }
	local hit = workspace:Raycast(O + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), rp)
	if hit then O = Vector3.new(O.X, hit.Position.Y, O.Z) end
end
local FACE = CFrame.new(O) * CFrame.Angles(0, math.pi, 0) -- glb front (+Z) turned to -Z = into the hall
local out = {}

-- 1. where is the Blender origin in the imported model? BaseTier's box centre is (0, 0.4675, 0) in Blender
local parts = {}
for _, d in mesh:GetDescendants() do if d:IsA("MeshPart") then parts[d.Name] = d end end
local base = parts.BaseTier
assert(base, "BaseTier missing")
local scale = 1 -- (the glb imports 1:1: BaseTier 5.93 x 1.06 x 5.93)
local originNow = CFrame.new(base.Position.X, base.Position.Y - base.Size.Y / 2, base.Position.Z) -- (octagon: box centre = origin in X/Z)
local pl = mesh:FindFirstChildOfClass("PackageLink")
if pl then pl:Destroy() end
local HEX = { navy = "#14203A", gold = "#FFC83D", green = "#1E6B3A", red = "#C8102E", snow = "#F4FBFF", glow = "#FFD86A" }
local PAINT = { BaseTier = "navy", SignBoard = "navy", BaseTrim = "gold", CornerPosts = "gold", MiddleRim = "gold", TopRim = "gold", PlaqueRim = "gold",
	Lettering = "gold", StarEmblem = "gold", SignFrame = "gold", SignPosts = "gold", StarCrest = "gold", MiddleTier = "green", Plaque = "green",
	PineCorners = "green", MiddlePanels = "red", LimitedPill = "red", EmblemGem = "red", Berries = "red", TopDisc = "snow", LimitedText = "snow",
	LightRing = "glow" }
for name, p in parts do p.Color = Color3.fromHex(HEX[PAINT[name] or "gold"]) end
table.insert(out, string.format("import scale %.3f, %d parts", scale, (function() local n = 0 for _ in parts do n += 1 end return n end)()))

-- 2. plinth: clear the old Part plinth, keep the prompt on an invisible anchor
local plinth = st:FindFirstChild("Plinth")
local prompt = st:FindFirstChild("SeePrompt", true)
local anchor = plinth:FindFirstChild("PromptAnchor") or Instance.new("Part")
anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.Transparency = "PromptAnchor", true, false, false, false, 1
anchor.Size = Vector3.new(1, 1, 1)
anchor.CFrame = FACE * CFrame.new(0, 1.5, 0)
anchor.Parent = plinth
if prompt then prompt.Parent = anchor end
for _, c in plinth:GetChildren() do if c ~= anchor then c:Destroy() end end
local sign = st:FindFirstChild("NorthStarSign")
local panel = sign:FindFirstChild("Panel")
for _, c in sign:GetChildren() do if c ~= panel then c:Destroy() end end

local SIGN = { SignFrame = true, SignBoard = true, SignPosts = true, StarCrest = true, PineCorners = true, Berries = true }
for name, p in parts do
	local rel = originNow:ToObjectSpace(p.CFrame)
	p.Anchored, p.CastShadow = true, true
	p.CanTouch, p.CanQuery = false, false
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.CanCollide = (name == "BaseTier" or name == "MiddleTier" or name == "TopDisc")
	p.Material = Enum.Material.SmoothPlastic
	if name == "LightRing" then p.Material = Enum.Material.Neon end
	if name == "Lettering" or name == "StarEmblem" or name == "StarCrest" then p.Material = Enum.Material.SmoothPlastic end
	p.CFrame = FACE * rel
	p.Parent = SIGN[name] and sign or plinth
end
local ring = plinth:FindFirstChild("LightRing")
if ring and not ring:FindFirstChildOfClass("PointLight") then
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows = Color3.fromHex("#FFD86A"), 1.2, 10, false
	l.Parent = ring
end
local crest = sign:FindFirstChild("StarCrest")
if crest and not crest:FindFirstChildOfClass("PointLight") then
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows = Color3.fromHex("#FFC83D"), 0.8, 7, false
	l.Parent = crest
end
mesh:Destroy()

-- 3. the screen (SurfaceGui host) sits just in front of the navy board face; the gold mesh frame is the only frame
local board = sign:FindFirstChild("SignBoard")
local bcf, bsz = board.CFrame, board.Size
local frontZ = board.Position.Z - bsz.Z / 2                 -- board faces -Z
panel.Size = Vector3.new(bsz.X * 0.9, bsz.Y * 0.84, 0.05)
panel.CFrame = CFrame.lookAt(Vector3.new(O.X, board.Position.Y, frontZ - 0.04), Vector3.new(O.X, board.Position.Y, frontZ - 10))
panel.Transparency, panel.CanCollide, panel.CanQuery, panel.CanTouch, panel.CastShadow = 1, false, false, false, false
local gui = panel:FindFirstChild("SignGui")
gui.Face = Enum.NormalId.Front
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = math.floor(480 / panel.Size.X)
gui.LightInfluence = 0
gui.Brightness = 1.4
local frame = gui:FindFirstChild("Frame")
frame.ImageTransparency, frame.BackgroundTransparency = 1, 1
frame:SetAttribute("HasOwnFrame", true)
local function lay(name, y, h)
	local l = frame:FindFirstChild(name, true)
	if l and l.Parent == frame then
		l.AnchorPoint = Vector2.new(0.5, 0)
		l.Position, l.Size = UDim2.fromScale(0.5, y), UDim2.fromScale(0.9, h)
	end
	return l
end
lay("Kicker", 0.03, 0.12).Text = "LIMITED AURA"
lay("Title", 0.14, 0.22).Text = "NORTH STAR"
local perks = frame:FindFirstChild("Perks")
if perks then perks.Visible = false end
local chips = frame:FindFirstChild("Chips") or Instance.new("Frame")
chips.Name, chips.BackgroundTransparency, chips.AnchorPoint = "Chips", 1, Vector2.new(0.5, 0)
chips.Position, chips.Size = UDim2.fromScale(0.5, 0.385), UDim2.fromScale(0.96, 0.15)
chips.Parent = frame
if not chips:FindFirstChildOfClass("UIListLayout") then
	local ll = Instance.new("UIListLayout")
	ll.FillDirection, ll.HorizontalAlignment, ll.VerticalAlignment = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
	ll.Padding, ll.SortOrder = UDim.new(0, 6), Enum.SortOrder.LayoutOrder
	ll.Parent = chips
end
local track = frame:FindFirstChild("Track")
track.AnchorPoint = Vector2.new(0.5, 0)
track.Position, track.Size = UDim2.fromScale(0.5, 0.565), UDim2.fromScale(0.78, 0.15)
lay("Date", 0.745, 0.11).Text = "ON SALE UNTIL 7 JAN"
lay("Hint", 0.87, 0.09).Text = "STORE  >  AURAS"
table.insert(out, string.format("panel %s at %s ppstud %d", tostring(panel.Size), tostring(panel.Position), gui.PixelsPerStud))

-- 4. mannequin (fallback body; the client swaps in the player's own avatar) stands on the disc, facing the hall
local man = st:FindFirstChild("Mannequin")
local top = plinth:FindFirstChild("TopDisc")
local topY = top.Position.Y + top.Size.Y / 2
man:PivotTo(CFrame.lookAt(Vector3.new(O.X, topY + 10, O.Z), Vector3.new(O.X, topY + 10, O.Z - 10))) -- faces -Z, into the hall
local mcf, msz = man:GetBoundingBox()
man:PivotTo(man:GetPivot() + Vector3.new(0, topY - (mcf.Position.Y - msz.Y / 2), 0))
local look = man:GetPivot().LookVector
table.insert(out, string.format("mannequin feet %.2f look %.2f,%.2f", topY, look.X, look.Z))

-- 5. the island the audit / BoardPlacer reads: under the stand; its IslandSpawn (the look target) stays at the spawn
local zone = st:FindFirstChild("StandZone")
if zone then
	local isp = zone:FindFirstChild("IslandSpawn")
	local keep = isp and isp.CFrame
	zone.Size = Vector3.new(7, 0.2, 7)
	zone.CFrame = CFrame.new(O.X, 0.1, O.Z)
	if isp then isp.CFrame = keep end
end
st:SetAttribute("FaceTarget", nil)
sign:SetAttribute("Floating", nil)
local cf, sz = st:GetBoundingBox()
table.insert(out, string.format("stand box centre %s size %s", tostring(cf.Position), tostring(sz)))
return table.concat(out, "\n")
