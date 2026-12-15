-- GYM ARC item 15 (15 Dec 2026, Silver's study s10 "cheap map depth"): run in Edit after insert_asset 73438188295422
-- (name Item15KitImport). Builds Workspace.Gym.Facility.Item15:
--   * FireExit: a fire-exit doorway in the wing's west wall (bay z -54..-65) with a VIEW-ONLY alley: 3D foreground props
--     (cones, bags, puddles, pipe, step, chore litter) + the Gemini night-alley painting (self-lit SurfaceGui) in a closed
--     brick box outside the wall; an invisible blocker in the doorway. The cut wall pieces are kept in ServerStorage.
--   * AllServers: three "// ALL SERVERS" leaderboard boards on the wall pilasters (cloned LeaderboardPanel parts, so
--     WorldBoardsClient fills them), gold / silver / bronze rank chips on rows 1-3.
--   * Posters: three event / boss posters on the back of the arm room's marble wall (faces the dumbbell floor).
-- Undo: destroy Item15, put back ServerStorage.Item15_Before15Dec's parts, move the park lamp +3.5 X, table 07 back.
local CS = game:GetService("CollectionService")
local imp = workspace:FindFirstChild("Item15KitImport")
local pl = imp:FindFirstChildWhichIsA("PackageLink"); if pl then pl:Destroy() end
for _, c in ipairs(imp:GetChildren()) do if c:IsA("Model") and (c.Name == "KitRef" or c.Name == "KitRefX") then local p = c:FindFirstChildWhichIsA("BasePart"); if p then p.Name = c.Name end; c.Name = c.Name .. "_Node" end end
local ref, refx = imp:FindFirstChild("KitRef", true), imp:FindFirstChild("KitRefX", true)
local dx = refx.Position - ref.Position
local th = math.atan2(-dx.Z, dx.X)
local origin = CFrame.new(ref.Position) * CFrame.Angles(0, th, 0) * CFrame.new(0, -0.15, -30)
local OFF = { Board_ = Vector3.new(0, 0, 0), Poster_ = Vector3.new(10, 0, 0), Door_ = Vector3.new(20, 0, 0), Alley_ = Vector3.new(40, 0, 0) }
local kit = { Board_ = {}, Poster_ = {}, Door_ = {}, Alley_ = {} }
for _, p in ipairs(imp:GetDescendants()) do
	if p:IsA("MeshPart") and not p.Name:find("^KitRef") then
		for g in pairs(OFF) do
			if p.Name:sub(1, #g) == g then
				table.insert(kit[g], { part = p, rel = CFrame.new(-OFF[g]) * origin:ToObjectSpace(p.CFrame), name = p.Name:sub(#g + 1) })
			end
		end
	end
end
local ATLAS = { Board_ = "rbxassetid://98866495919226", Poster_ = "rbxassetid://110605572716507", Door_ = "rbxassetid://107670659522690", Alley_ = "rbxassetid://113720002066867" }
local proto = {}
for g, id in pairs(ATLAS) do local sa = Instance.new("SurfaceAppearance"); sa.ColorMap = id; proto[g] = sa end
-- plain material per piece (colour lives in the atlas; these only set the shading model)
local MAT = { Glow = Enum.Material.Neon, SignFace = Enum.Material.Neon, Glass = Enum.Material.Glass, Puddle = Enum.Material.Glass,
	Bag = Enum.Material.SmoothPlastic, Cone = Enum.Material.SmoothPlastic, Landing = Enum.Material.Concrete }
local NEON = { Glow = "#FFE6C2", SignFace = "#1E9E4A" }
local function place(g, cf, parent, scale)
	local out = {}
	for _, e in ipairs(kit[g]) do
		local c = e.part:Clone(); c.Name = e.name
		local rel = e.rel
		if scale then rel = CFrame.new(rel.Position * scale) * rel.Rotation; c.Size = c.Size * scale end
		c.CFrame = cf * rel; c.Anchored = true; c.CanTouch = false
		c.CanCollide = (g == "Door_" and (e.name == "Frame" or e.name == "Leaf" or e.name == "Landing"))
		c.Material = MAT[e.name] or Enum.Material.SmoothPlastic
		if NEON[e.name] then c.Color = Color3.fromHex(NEON[e.name]) else c.Color = Color3.new(1, 1, 1); proto[g]:Clone().Parent = c end
		if e.name == "Puddle" then c.Transparency = 0.35; c.Reflectance = 0.25; c.CastShadow = false end
		c.Parent = parent; out[e.name] = c
	end
	return out
end
local MONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
local function host(name, cf, size, parent)
	local h = Instance.new("Part"); h.Name = name; h.Anchored = true; h.CanCollide = false; h.CanQuery = false; h.CanTouch = false
	h.Transparency = 1; h.CastShadow = false; h.Size = size; h.CFrame = cf; h.Parent = parent
	return h
end
local function label(h, face, text, col, ppu, align)
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu or 120
	g.LightInfluence = 0.4; g.Parent = h
	local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 0.8); t.Position = UDim2.fromScale(0, 0.1)
	t.Text = text; t.TextScaled = true; t.FontFace = MONT; t.TextColor3 = col; t.TextXAlignment = align or Enum.TextXAlignment.Center; t.Parent = g
	return g
end

local F = workspace.Gym.Facility
local old = F:FindFirstChild("Item15"); if old then old:Destroy() end
local root = Instance.new("Folder"); root.Name = "Item15"; root.Parent = F
local bak = game.ServerStorage:FindFirstChild("Item15_Before15Dec")
if not bak then bak = Instance.new("Folder"); bak.Name = "Item15_Before15Dec"; bak.Parent = game.ServerStorage end
local FY = 0.12
local DZ = -59.5                          -- door centre (wing west wall bay between the pilasters at z -54 / -65)
local WALLX = -160.0                       -- the wall's gym face
local DOOR_CF = CFrame.new(WALLX, FY, DZ) * CFrame.Angles(0, math.pi / 2, 0)   -- local +z -> world +x (gym), local +x -> world -z

-- 1. cut the opening: split every axis-aligned part that runs along Z across the door (kept whole in the backup)
local function splitZ(p, z0, z1, y1)
	if not p or p:GetAttribute("I15Cut") then return end
	local c0, c1 = p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2
	if c1 <= z0 or c0 >= z1 then return end
	local keep = p:Clone(); keep.Parent = bak
	local function piece(a, b, ylo, yhi)
		if b - a < 0.05 or yhi - ylo < 0.05 then return end
		local q = p:Clone(); q:SetAttribute("I15Cut", true)
		q.Size = Vector3.new(p.Size.X, yhi - ylo, b - a)
		q.CFrame = CFrame.new(p.Position.X, (ylo + yhi) / 2, (a + b) / 2); q.Parent = p.Parent
	end
	local ylo, yhi = p.Position.Y - p.Size.Y / 2, p.Position.Y + p.Size.Y / 2
	piece(c0, z0, ylo, yhi); piece(z1, c1, ylo, yhi)
	if y1 and yhi > y1 then piece(z0, z1, math.max(ylo, y1), yhi) end
	p:Destroy()
end
local EW = F.ExteriorWalls; local PW = F.PublicWalls; local EX = F.Exterior
splitZ(EW:FindFirstChild("LeftWall"), DZ - 3.35, DZ + 3.35, FY + 9.35)
for _, n in ipairs({ "Wainscot", "WainscotCap", "Skirting" }) do
	for _, p in ipairs(PW:GetChildren()) do if p.Name == n and math.abs(p.Position.X + 159.9) < 0.3 then splitZ(p, DZ - 3.65, DZ + 3.65, 99) end end
end
splitZ(EX:FindFirstChild("WestPlinth"), DZ - 12.1, DZ + 12.1, 99)
for _, p in ipairs(EX:GetChildren()) do                      -- the exterior pilaster at z -57 sits inside the new alley box
	if (p.Name == "Pilaster" or p.Name == "PilasterBase") and math.abs(p.Position.X + 162.1) < 0.3 and math.abs(p.Position.Z + 57) < 0.5 then p.Parent = bak end
end
-- the park lamp beside the wall moves 3.5 studs west (the alley box needs the strip)
for _, m in ipairs(workspace.Town.LotFill.WestPark:GetChildren()) do
	if m.Name == "Lamp" and (m:GetPivot().Position - Vector3.new(-168, 6, -60)).Magnitude < 3 and not m:GetAttribute("I15Moved") then
		m:PivotTo(m:GetPivot() + Vector3.new(-3.5, 0, 0)); m:SetAttribute("I15Moved", true)
	end
end

-- 2. the doorway + view-only alley
local fe = Instance.new("Model"); fe.Name = "FireExit"; fe.Parent = root
place("Door_", DOOR_CF, fe)
place("Alley_", DOOR_CF, fe)
local sign = host("ExitText", DOOR_CF * CFrame.new(0, 9.0 + 1.15, 0.353) * CFrame.Angles(0, math.pi, 0), Vector3.new(1.3, 0.38, 0.01), fe)
label(sign, Enum.NormalId.Front, "EXIT", Color3.new(1, 1, 1), 200)
local function brick(name, cf, size, col, mat)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Material = mat or Enum.Material.Brick; p.Color = Color3.fromHex(col or "#4A4744"); p.TopSurface = Enum.SurfaceType.Smooth; p.Parent = fe
	return p
end
local BX0, BX1, BW = -161.5, -167.3, 23.6                  -- box from the wall's outer face out to the painting wall
local cx = (BX0 + BX1) / 2
brick("AlleyGround", CFrame.new(cx, FY - 0.35 - 0.3, DZ), Vector3.new(BX0 - BX1, 0.6, BW), "#1B1C1F", Enum.Material.Asphalt)
brick("BoxBack", CFrame.new(BX1 + 0.3, FY + 8.6, DZ), Vector3.new(0.6, 19.2, BW + 1.2))
for s = -1, 1, 2 do
	brick("BoxSide", CFrame.new(cx, FY + 8.6, DZ + s * (BW / 2 + 0.3)), Vector3.new(BX0 - BX1, 19.2, 0.6))
	brick("BoxSideIn", CFrame.new(cx, FY + 8.6, DZ + s * (BW / 2 - 0.05)), Vector3.new(BX0 - BX1, 19.2, 0.1), "#141416", Enum.Material.Brick)
end
brick("BoxRoof", CFrame.new(cx, FY + 18.0, DZ), Vector3.new(BX0 - BX1 + 0.6, 0.6, BW + 1.2), "#2A2A2C", Enum.Material.Concrete)
local paint = brick("AlleyPainting", CFrame.new(-166.4, FY + 5.5, DZ) * CFrame.Angles(0, -math.pi / 2, 0), Vector3.new(BW, BW, 0.2), "#0A0B0D", Enum.Material.SmoothPlastic)
paint.CastShadow = false
local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 44
sg.LightInfluence = 0.15; sg.Brightness = 1.1; sg.Parent = paint
local img = Instance.new("ImageLabel"); img.BackgroundTransparency = 1; img.Size = UDim2.fromScale(1, 1); img.Image = "rbxassetid://137603561635058"
img.ScaleType = Enum.ScaleType.Stretch; img.Parent = sg
local block = brick("BackdropBlocker", DOOR_CF * CFrame.new(0, 4.6, -1.0), Vector3.new(6, 9.2, 0.3), "#000000", Enum.Material.SmoothPlastic)
block.Transparency = 1; block.CanQuery = false; block.CastShadow = false
local lampHost = host("AlleyLight", DOOR_CF * CFrame.new(-1.5, 7.5, -4.5), Vector3.new(0.2, 0.2, 0.2), fe)
local pl2 = Instance.new("PointLight"); pl2.Color = Color3.fromHex("#FFB46A"); pl2.Brightness = 0.7; pl2.Range = 11; pl2.Shadows = true; pl2.Parent = lampHost
local cp = game.ServerStorage:FindFirstChild("ChoreProps")
if cp then
	for i, spec in ipairs({ { "ChoreCan", 1.2, -3.1, 30 }, { "ChoreCup", -0.9, -4.7, 110 }, { "ChoreWrapper", 2.9, -2.4, 200 } }) do
		local src = cp:FindFirstChild(spec[1])
		if src then
			local c = src:Clone(); c.Anchored = true; c.CanCollide = false; c.CanTouch = false; c.CanQuery = false
			CS:RemoveTag(c, "Chore"); for k in pairs(c:GetAttributes()) do c:SetAttribute(k, nil) end
			c.CFrame = DOOR_CF * CFrame.new(spec[2], -0.35 + c.Size.Y / 2, spec[3]) * CFrame.Angles(0, math.rad(spec[4]), 0); c.Parent = fe
		end
	end
end

-- 3. "// ALL SERVERS" boards on the wall pilasters (face x -158.45), panels cloned from the Starter Gym wall
local srcPanel
for _, p in ipairs(CS:GetTagged("LeaderboardPanel")) do
	if p:IsDescendantOf(workspace.Gym.StarterGym) and math.abs(p.Size.X - 3.2) < 0.01 then srcPanel = p break end
end
local gui0 = srcPanel:FindFirstChildWhichIsA("SurfaceGui")
local nLocal = Vector3.FromNormalId(gui0.Face)
local nWorld = srcPanel.CFrame:VectorToWorldSpace(nLocal)
local LB = require(game.ReplicatedStorage.Shared.Config.Leaderboards)
local CHIP = { "#FFCA42", "#D7DCE6", "#D08A4E" }
local boards = Instance.new("Model"); boards.Name = "AllServers"; boards.Parent = root
for _, b in ipairs({ { "Strongest", -53.85 }, { "Biggest", -65.15 }, { "Tallest", -14.0 } }) do
	local cf = CFrame.new(-158.07, FY + 2.2, b[2]) * CFrame.Angles(0, math.pi / 2, 0)
	local m = Instance.new("Model"); m.Name = "AllServers_" .. b[1]; m.Parent = boards
	local parts = place("Board_", cf, m)
	local sl = Instance.new("SurfaceLight"); sl.Face = Enum.NormalId.Bottom; sl.Color = Color3.fromHex("#FFE6C2"); sl.Brightness = 0.9; sl.Range = 7; sl.Angle = 70; sl.Parent = parts.Glow
	local p = srcPanel:Clone(); p.Name = "Panel"; p:SetAttribute("Board", b[1])
	local pos = cf * Vector3.new(0, 2.85, 0.14)
	local want = cf:VectorToWorldSpace(Vector3.new(0, 0, 1))
	local ang = math.atan2(nWorld.X, nWorld.Z) - math.atan2(want.X, want.Z)
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, -ang, 0) * (srcPanel.CFrame - srcPanel.Position)
	p.Parent = m
	local g = p:FindFirstChildWhichIsA("SurfaceGui")
	local def = LB.ById[b[1]]
	if g:FindFirstChild("Title", true) then g:FindFirstChild("Title", true).Text = string.upper(def.title) end
	if g:FindFirstChild("Sub", true) then g:FindFirstChild("Sub", true).Text = def.sub end
	for i = 1, 3 do
		local row = g:FindFirstChild("Row" .. i, true); local r = row and row:FindFirstChild("Rank")
		if r then
			r.BackgroundTransparency = 0; r.BackgroundColor3 = Color3.fromHex(CHIP[i]); r.TextColor3 = Color3.fromHex("#141518")
			if not r:FindFirstChildWhichIsA("UICorner") then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.25, 0); c.Parent = r end
		end
	end
	local hd = host("Eyebrow", cf * CFrame.new(-0.15, 5.9, 0.115) * CFrame.Angles(0, math.pi, 0), Vector3.new(3.0, 0.46, 0.01), m)
	label(hd, Enum.NormalId.Front, "// ALL SERVERS", Color3.fromHex("#F59E0B"), 160, Enum.TextXAlignment.Left)
end

-- 4. posters on the back of the arm room's marble wall (back face z -2.75, faces the dumbbell floor)
local posters = Instance.new("Model"); posters.Name = "Posters"; posters.Parent = root
local S = 0.85
for i, id in ipairs({ "129502568390132", "112857775503257", "80793751517563" }) do
	local x = -116 + (i - 2) * 4.56
	local cf = CFrame.new(x, FY + 1.6, -2.80) * CFrame.Angles(0, math.pi, 0)
	local m = Instance.new("Model"); m.Name = "Poster_" .. i; m.Parent = posters
	place("Poster_", cf, m, S)
	local art = host("Art", cf * CFrame.new(0, (0.16 + 3) * S, 0.012), Vector3.new(4 * S, 6 * S, 0.01), m)
	art.Transparency = 1
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Back; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 150
	g.LightInfluence = 0.55; g.Brightness = 1.15; g.Parent = art
	local im = Instance.new("ImageLabel"); im.BackgroundTransparency = 1; im.Size = UDim2.fromScale(1, 1); im.Image = "rbxassetid://" .. id; im.Parent = g
end

-- 5. arm hall table 07 off the feature wall (it hid the arm leaderboards): to the open floor by the front windows
local t7 = F.ArmRoom.Hall15Dec:FindFirstChild("ArmTable_07")
if t7 and not t7:GetAttribute("I15Moved") then t7:PivotTo(t7:GetPivot() + Vector3.new(3.0, 0, 11.0)); t7:SetAttribute("I15Moved", true) end

local store = game.ServerStorage:FindFirstChild("GymAssets") or game.ServerStorage
local oldKit = store:FindFirstChild("Item15Kit"); if oldKit then oldKit:Destroy() end
imp.Parent = store; imp.Name = "Item15Kit"
return "ok boards " .. #boards:GetChildren() .. " posters " .. #posters:GetChildren() .. " panels " .. #CS:GetTagged("LeaderboardPanel")
