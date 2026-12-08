-- Stock the Coach Dex shop with the GAME'S OWN items (8 Dec 2026, owner: "the items should be from our game assets. plates
-- too. and it look low detailed rn"). Edit mode, after insert_asset 94243008110947 (shop shell v4, no generic stock) into
-- ServerStorage as "DexShopImport4". Blender local (X across, +X door side; Y depth, - = front; Z up) -> world:
-- w(x, y, z) = (20.5 - x, z, -4.2 + y). Every item faces the hall (world -Z).
--   jars        : clones of Mo's labelled Pump Shop jars (Town.PumpShop shelves: Tub + Lid + ProductBand + SymbolPlate decal)
--   top shelf   : held-item supplement tubs (ServerStorage.HeldItems.Models), price tags from Config.PumpShop
--   fridge      : held-item drinks (Shake, TitanSerum, MonsterMix, CoconutWater)
--   plates      : clones of the hall PlateTree plates (GYM ARC brand + weight print) on the pegboard pegs, leaning on the counter
--   dumbbells   : clones of the hall DumbbellRack's Handle + Head parts
--   tags        : kit price bar (bar5_body + bar stripes, Gold style) + the game's coin icon + Montserrat heavy italic
--   register    : the game's shop icon (Config.UI menu_shop); boxes: the GYM ARC logo (Config.UI Logo)
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local shop = workspace.Gym.StarterGym.Props.CoachDexShop
local bk = SS.RemodelBackup.DexShop_8Dec
local CX, WZ = 20.5, -4.2
local function w(x, y, z) return Vector3.new(CX - x, z, WZ + y) end
local anchor = CFrame.new(CX, 0, WZ)
local FACE_HALL = CFrame.new() -- LookVector -Z

local function settle(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false d.CastShadow = false end
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then d:Destroy() end
	end
	if inst:IsA("BasePart") then inst.Anchored, inst.CanCollide, inst.CanTouch, inst.CanQuery = true, false, false, false inst.CastShadow = false end
end

-- 1) shell v4 (no generic tubs/bottles/plates/dumbbells, + GYM ARC boxes)
do
	local imp = SS.DexShopImport4
	local parts = {}
	for _, d in ipairs(imp:GetDescendants()) do if d:IsA("MeshPart") then table.insert(parts, d) end end
	local rot = parts[1].CFrame.Rotation
	local mn = Vector3.new(math.huge, math.huge, math.huge)
	for _, p in ipairs(parts) do mn = mn:Min(rot:Inverse() * p.Position - p.Size / 2) end
	local origin = CFrame.new(rot * (mn - Vector3.new(-9.15, 0, -7.92))) * rot
	local COL = { Wood = "8a5a2b", WoodDark = "4a2c14", Red = "c8242c", White = "f2ede2", Gold = "f0be3c", Metal = "3a3d44",
		Steel = "9aa1ab", Black = "1d1e22", Pine = "2f7d3a", PineDark = "1f5a2a", Glow = "ffd98a", FridgeGlow = "d8f2ff",
		Board = "26211d", Bow = "d61f2b", Card = "c99a5c", CardTop = "b3844a", Tape = "e9dcb4" }
	local NEON = { Glow = true, FridgeGlow = true }
	local old = shop.Meshes
	old.Name = "Meshes_v2_generic" old.Parent = bk
	local meshes = Instance.new("Model") meshes.Name = "Meshes" meshes.Parent = shop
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
	imp.Parent = bk
end

local stock = shop:FindFirstChild("Stock") or Instance.new("Model")
stock.Name = "Stock" stock.Parent = shop
local function group(name) local m = Instance.new("Model") m.Name = name m.Parent = stock return m end

-- 2) Mo's labelled jars: one upright template per kind
local kinds = {}
for _, su in ipairs(workspace.Town.PumpShop.Interior.Shelves:GetChildren()) do
	for _, t in ipairs(su:GetChildren()) do
		if t.Name == "Tub" and t:IsA("MeshPart") and t.CFrame.UpVector.Y > 0.995 then
			local band = t:FindFirstChild("ProductBand")
			if band then
				local key = t.Color:ToHex() .. "|" .. band.Color:ToHex()
				if not kinds[key] then
					local lid, bd = nil, 1.2
					for _, l in ipairs(su:GetChildren()) do
						if l.Name == "Lid" then local d = (l.Position - t.Position).Magnitude if d < bd then bd, lid = d, l end end
					end
					if lid then kinds[key] = { tub = t, lid = lid } end
				end
			end
		end
	end
end
local JAR = { green = kinds["f4f4f4|3ddc97"], cyan = kinds["f4f4f4|22c8d8"], purple = kinds["3a3a40|b04bff"], yellow = kinds["3a3a40|f6d03c"] }
for k, v in pairs(JAR) do assert(v, "no jar kind " .. k) end
local K = 0.93
local function jar(kind, bottom, parent)
	local t = JAR[kind]
	local tubCF = t.tub.CFrame
	local newCF = CFrame.new(bottom + Vector3.new(0, t.tub.Size.Y * K / 2, 0)) * CFrame.Angles(0, math.pi, 0) * tubCF.Rotation
	local m = Instance.new("Model") m.Name = "Jar_" .. kind
	for _, src in ipairs({ t.tub, t.lid }) do
		local c = src:Clone()
		local all = { c }
		local srcs = { src }
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then table.insert(all, d) end end
		for _, d in ipairs(src:GetDescendants()) do if d:IsA("BasePart") then table.insert(srcs, d) end end
		for i, p in ipairs(all) do
			local rel = tubCF:ToObjectSpace(srcs[i].CFrame)
			p.Size = srcs[i].Size * K
			p.CFrame = newCF * (CFrame.new(rel.Position * K) * rel.Rotation)
		end
		c.Parent = m
	end
	settle(m)
	m.Parent = parent
	return m
end
local function jarHeight(kind) local t = JAR[kind] return (t.tub.CFrame:PointToObjectSpace(t.lid.Position).Y + t.lid.Size.Y / 2 + t.tub.Size.Y / 2) * K end

-- tub wall: 4 shelves of Mo's jars (one kind per shelf), the top shelf = the held-item supplement tubs
local SHELF_TOP = { 0.55, 2.75, 4.95, 7.15, 9.35 }
local wall = group("JarWall")
local order = { "green", "purple", "cyan", "yellow" }
for s = 1, 4 do
	for i = 0, 4 do jar(order[s], w(-0.88 + i * 1.24, -0.92, SHELF_TOP[s]), wall) end
end

-- held items
local HI = SS.HeldItems.Models
local function held(name, pos, parent, rot)
	local m = HI[name]:Clone()
	settle(m)
	local pv = m:FindFirstChild("Pivot")
	if pv and pv:IsA("BasePart") then pv.Transparency = 1 end
	m:PivotTo(CFrame.new(pos + Vector3.new(0, 0.03, 0)) * (rot or FACE_HALL))
	m.Parent = parent
	return m
end
local PRICE = {}
do
	local s = RS.Shared.Config.PumpShop.Source
	for id, price in string.gmatch(s, 'id%s*=%s*"(%w+)",%s*price%s*=%s*(%d+)') do PRICE[id] = tonumber(price) end
end
local TOP = { "WheyIsolate", "MassGainer", "Creatine", "PreWorkout", "BcaaRecovery", "ElitePreWorkout" }
local topShelf = group("TopShelf")
for i, n in ipairs(TOP) do held(n, w(-1.0 + (i - 1) * 1.02, -0.92, SHELF_TOP[5]), topShelf) end

-- fridge: rows of the game's drinks on the wire shelves
local fridge = group("Fridge")
local ROWS = { { 1.0, "Shake", 5, 0.7 }, { 2.6, "TitanSerum", 3, 1.15 }, { 4.2, "MonsterMix", 4, 0.88 }, { 5.8, "CoconutWater", 4, 0.88 } }
for _, r in ipairs(ROWS) do
	local z, n, count, step = r[1], r[2], r[3], r[4]
	for i = 0, count - 1 do held(n, w(-3.75 + (i - (count - 1) / 2) * step, -0.95, z), fridge) end
end

-- 3) plates: clones of the hall's BRANDED plates (workspace.Gym.StarterGym.Props.PlateTree: Body MeshPart + Print
--    SurfaceAppearance = GYM ARC ring + weight label). NEVER ReplicatedStorage.GymAssets.Plates: their face decals are
--    Transparency 1, so they show bare (owner: "plate dont look like our one, where our brand and weight label").
local SRC = workspace.Gym.StarterGym.Props.PlateTree
local plates = group("Plates")
local AXIS_Z = CFrame.Angles(0, math.pi / 2, 0) -- the plate's thin axis (Body X) along world Z: the print faces the hall
local function plate(name, centre, rot)
	local m = SRC[name]:Clone()
	settle(m)
	local body = m:FindFirstChild("Body")
	local off = body.CFrame:ToObjectSpace(m:GetPivot())
	m:PivotTo(CFrame.new(centre) * rot * off)
	m.Parent = plates
	return m
end
local function bodySize(n) return SRC[n].Body.Size end
local PEGS = { { 6.0, 8.5, "Plate25", 3 }, { 7.8, 8.5, "Plate10", 3 }, { 6.0, 5.7, "Plate35", 3 }, { 7.8, 5.7, "Plate5", 4 } }
for _, pg in ipairs(PEGS) do
	local x, z, n, count = pg[1], pg[2], pg[3], pg[4]
	local t = bodySize(n).X
	for j = 0, count - 1 do plate(n, w(x, -0.43 - t / 2 - j * (t + 0.03), z), AXIS_Z) end
end
local lean = CFrame.Angles(math.rad(12), 0, 0) * AXIS_Z -- top leans back onto the counter's front
local function leanCentre(n, x, frontY)
	local sz = bodySize(n)
	local R, t = sz.Y / 2, sz.X
	local h = R * math.cos(math.rad(12)) + t / 2 * math.sin(math.rad(12)) + 0.01
	return w(x, frontY - R * math.sin(math.rad(12)) - t / 2 * math.cos(math.rad(12)) - 0.03, h)
end
plate("Plate45", leanCentre("Plate45", 3.35, -6.56), lean)
plate("Plate25", leanCentre("Plate25", 3.6, -6.95), lean)
plate("Plate10", w(4.0, -5.6, 3.5 + 0.66), CFrame.Angles(math.rad(8), 0, 0) * AXIS_Z)

-- 4) dumbbells: the hall rack's Handle + 2 Heads, 2 per tier
local rack = workspace.Gym.StarterGym.Props.DumbbellRack
local handle = rack:FindFirstChild("Handle")
local heads = {}
for _, c in ipairs(rack:GetChildren()) do if c.Name == "Head" then table.insert(heads, c) end end
table.sort(heads, function(a, b) return (a.Position - handle.Position).Magnitude < (b.Position - handle.Position).Magnitude end)
local dbs = group("Dumbbells")
for _, tier in ipairs({ { 1.4, -1.25 }, { 2.7, -0.75 } }) do
	for _, x in ipairs({ 6.3, 7.55 }) do
		local m = Instance.new("Model") m.Name = "Dumbbell"
		local c0 = w(x, tier[2], tier[1] + heads[1].Size.Y / 2)
		local h = handle:Clone() h.CFrame = CFrame.new(c0) h.Parent = m
		for i, s in ipairs({ -1, 1 }) do
			local hd = heads[i]:Clone() hd.CFrame = CFrame.new(c0 + Vector3.new(s * 0.42, 0, 0)) hd.Parent = m
		end
		settle(m) m.Parent = dbs
	end
end

-- 5) counter top: shakers + a coconut, a stack of 2 jars
local counter = group("CounterTop")
held("Shake", w(2.0, -5.5, 3.5), counter)
held("Shake", w(2.6, -5.35, 3.5), counter, CFrame.Angles(0, math.rad(-20), 0))
held("CoconutWater", w(3.3, -5.45, 3.5), counter)
jar("green", w(-4.5, -5.4, 3.5), counter)
jar("purple", w(-4.5, -5.4, 3.5 + jarHeight("green") + 0.01), counter)

-- 6) price tags: the kit's straight price bar (Gold), the game's coin icon, the Pump Shop price
local UI = RS.Shared.Config.UI.Source
local COIN = string.match(UI, 'coin%s*=%s*"(rbxassetid://%d+)"')
local LOGO = string.match(UI, '[^%w_]Logo%s*=%s*"(rbxassetid://%d+)"')
local SHOPICON = string.match(UI, 'menu_shop%s*=%s*"(rbxassetid://%d+)"')
local BAR, BAR_STRIPES, RECT = "rbxassetid://77405234312948", "rbxassetid://102024295051164", Rect.new(300, 127, 724, 129)
local MONT = "rbxasset://fonts/families/Montserrat.json"
local function short(n) if n >= 10000 then return string.format("%dK", n // 1000) end local s = tostring(n) return #s > 3 and (s:sub(1, #s - 3) .. "," .. s:sub(-3)) or s end
local tags = group("PriceTags")
local function tag(price, pos, wd)
	local p = Instance.new("Part") p.Name = "Tag" p.Transparency = 1 p.Size = Vector3.new(wd, 0.3, 0.02)
	p.CFrame = CFrame.new(pos) p.Parent = tags
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 160 sg.LightInfluence = 0.2 sg.MaxDistance = 70 sg.Parent = p
	local H = 0.3 * 160
	local bar = Instance.new("ImageLabel") bar.Name = "Bar" bar.BackgroundTransparency = 1 bar.Image = BAR
	bar.ScaleType = Enum.ScaleType.Slice bar.SliceCenter = RECT bar.SliceScale = H / 256 bar.Size = UDim2.fromScale(1, 1) bar.Parent = sg
	local g = Instance.new("UIGradient") g.Rotation = 90
	g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("FFF45A")), ColorSequenceKeypoint.new(0.45, Color3.fromHex("FFE11C")), ColorSequenceKeypoint.new(1, Color3.fromHex("C88A00")) })
	g.Parent = bar
	local st = bar:Clone() st.Name = "Stripes" st.Image = BAR_STRIPES st.ImageTransparency = 0.55 st:ClearAllChildren() st.ZIndex = 2 st.Parent = sg
	local row = Instance.new("Frame") row.Name = "Row" row.BackgroundTransparency = 1 row.Size = UDim2.fromScale(1, 1) row.ZIndex = 3 row.Parent = sg
	local ll = Instance.new("UIListLayout") ll.FillDirection = Enum.FillDirection.Horizontal ll.HorizontalAlignment = Enum.HorizontalAlignment.Center
	ll.VerticalAlignment = Enum.VerticalAlignment.Center ll.Padding = UDim.new(0, H * 0.08) ll.Parent = row
	local coin = Instance.new("ImageLabel") coin.Name = "Coin" coin.BackgroundTransparency = 1 coin.Image = COIN coin.ScaleType = Enum.ScaleType.Fit
	coin.Size = UDim2.fromOffset(H * 0.72, H * 0.72) coin.ZIndex = 3 coin.Parent = row
	local tl = Instance.new("TextLabel") tl.Name = "Price" tl.BackgroundTransparency = 1 tl.Text = short(price)
	tl.FontFace = Font.new(MONT, Enum.FontWeight.Heavy, Enum.FontStyle.Italic) tl.TextColor3 = Color3.new(1, 1, 1)
	tl.TextSize = H * 0.72 tl.AutomaticSize = Enum.AutomaticSize.X tl.Size = UDim2.fromOffset(0, H) tl.ZIndex = 3 tl.Parent = row
	local s = Instance.new("UIStroke") s.Color = Color3.fromHex("2A1400") s.Thickness = H * 0.1 s.Parent = tl
	return p
end
for i, n in ipairs(TOP) do tag(PRICE[n], w(-1.0 + (i - 1) * 1.02, -1.735, SHELF_TOP[5] - 0.05), 0.9) end
for _, r in ipairs(ROWS) do tag(PRICE[r[2]], w(-2.6, -1.74, r[1] + 0.06), 1.0) end

-- 7) the register screen shows the game's shop icon
do
	local p = Instance.new("Part") p.Name = "RegisterScreen" p.Transparency = 1 p.Size = Vector3.new(1.0, 0.7, 0.02)
	p.CFrame = CFrame.new(w(-0.6, -5.235, 3.5 + 0.975)) p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Parent = stock
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 160 sg.LightInfluence = 0 sg.Brightness = 1.4 sg.Parent = p
	local bg = Instance.new("Frame") bg.BackgroundColor3 = Color3.fromHex("0B1C3A") bg.Size = UDim2.fromScale(1, 1) bg.Parent = sg
	local gg = Instance.new("UIGradient") gg.Rotation = 90 gg.Color = ColorSequence.new(Color3.fromHex("25487F"), Color3.fromHex("0B1C3A")) gg.Parent = bg
	local ic = Instance.new("ImageLabel") ic.BackgroundTransparency = 1 ic.Image = SHOPICON ic.ScaleType = Enum.ScaleType.Fit
	ic.AnchorPoint = Vector2.new(0.5, 0.5) ic.Position = UDim2.fromScale(0.5, 0.5) ic.Size = UDim2.fromScale(0.8, 0.8) ic.Parent = bg
end

-- 8) the GYM ARC logo on the stock boxes' fronts (below the tape strip)
local BOXES = { { -7.0, -5.6, -7.9, 0.0, 1.15 }, { -6.85, -5.8, -7.75, 1.15, 2.05 }, { -5.5, -4.6, -7.5, 0.0, 0.8 } }
for _, b in ipairs(BOXES) do
	local x0, x1, yf, z0, z1 = b[1], b[2], b[3], b[4], b[5]
	local wd, h = (x1 - x0) * 0.82, (z1 - 0.4 - z0) * 0.9
	local p = Instance.new("Part") p.Name = "BoxLogo" p.Transparency = 1 p.Size = Vector3.new(wd, h, 0.02)
	p.CFrame = CFrame.new(w((x0 + x1) / 2, yf - 0.012, z0 + 0.05 + (z1 - 0.4 - z0) / 2)) p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Parent = stock
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 120 sg.LightInfluence = 0.8 sg.Parent = p
	local ic = Instance.new("ImageLabel") ic.BackgroundTransparency = 1 ic.Image = LOGO ic.ScaleType = Enum.ScaleType.Fit ic.Size = UDim2.fromScale(1, 1) ic.Parent = sg
end

local n = 0
for _, d in ipairs(stock:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
return ("stock parts %d; coin %s logo %s shop %s"):format(n, tostring(COIN), tostring(LOGO), tostring(SHOPICON))
