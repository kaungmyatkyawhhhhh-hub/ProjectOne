-- Coach Dex shop DETAIL pass (8 Dec 2026, owner: "there no details here"). Run in Edit after inserting the detail
-- pack (asset 76491733735795) as ServerStorage.DexDetailImport. Shop position untouched: everything goes inside it.
-- Frame: shop Blender frame w(x, y, z) = world (20.5 - x, z, -4.2 + y); +X = door side, -Y = front (hall), Z = up.
--
-- LAYOUT TABLE (shop frame, studs)                           why
--   KickPlate     X -1.35  Y -6.555  z 0      yaw 0   counter bottom: steel diamond plate over the dark kick strip
--   LogoPlate     X -1.8   Y -6.505  z 0.75   yaw 0   counter front centre-left, between gold studs -3.0 / -0.6
--   DisplayCase   X -6.1   Y -5.55   z 3.5    yaw 0   counter window end: glass case with mini jars + a shaker
--   SampleTray    X -3.1   Y -5.85   z 3.5    yaw 10  counter: sample cups, scoop beside it
--   Scoop         X -2.35  Y -5.55   z 3.5    yaw -30
--   TipJar        X  0.75  Y -6.15   z 3.5    yaw 0   right of the register
--   Scale         X  1.75  Y -5.3    z 3.5    yaw 0   a small jar on its platform
--   Shakes        X  2.65 / 3.05             z 3.5            held-item shakers
--   MenuBoard     X  1.6   Y -1.83   z 8.6    yaw 0   hangs in front of the top shelf (under the awning), real prices
--   FridgeSign    X -3.75  Y -1.845  z 7.74   yaw 0   covers the blank white header strip: COLD DRINKS letters
--   PriceRail x3  X  1.6   Y -1.705  z shelf-0.05     clean price channel on each visible shelf edge (+ kit tags)
--   PegboardPlates X 6.9   Y -0.485  z 4.05           over the old dark board; plates re-hung 0.17 further out
--   WeightRailTop X 6.9    Y -0.57   z 7.25           25 LB / 10 LB under the top pegs
--   WeightRailBot X 6.9    Y -0.57   z 4.32           35 LB / 5 LB under the bottom pegs
--   PegboardGear  X -7.35  Y -0.1    z 3.2            GEAR wall at the window end (behind the counter's end)
--   Bands / Gloves / PegHooks / LiftBelt x2 on the gear wall; ChalkBucket floor X -8.15 Y -7.15; Kettlebells x3 floor
--   in the plates bay X 5.6/6.7/7.8 Y -2.25.
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local shop = workspace.Gym.StarterGym.Props.CoachDexShop
local stock = shop.Stock
local bk = SS.RemodelBackup.DexShop_8Dec
local CX, WZ = 20.5, -4.2
local function w(x, y, z) return Vector3.new(CX - x, z, WZ + y) end
local function settle(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false d.CastShadow = false end
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then d:Destroy() end
	end
	if inst:IsA("BasePart") then inst.Anchored, inst.CanCollide, inst.CanTouch, inst.CanQuery = true, false, false, false inst.CastShadow = false end
end

-- backup the stock as it was, then rebuild the groups this pass owns
local old = stock:Clone() old.Name = "Stock_v1_clones" old.Parent = bk
for _, n in ipairs({ "JarWall", "TopShelf", "PriceTags", "CounterTop", "Plates", "Fridge", "Detail" }) do
	local g = stock:FindFirstChild(n) if g then g:Destroy() end
end
local function group(name, parent) local m = Instance.new("Model") m.Name = name m.Parent = parent or stock return m end
local detail = group("Detail")

-- ---------------------------------------------------------------- the detail pack (one mesh per prop colour)
local COL = { Tan = "c79a5b", Hole = "3a2a1c", WoodDark = "5a3820", Steel = "a9b0b8", SteelDark = "6c737c", BandRed = "e0353a",
	BandYellow = "f4c430", BandGreen = "3fb34f", GloveBlack = "2a2a2e", GloveOrange = "f27a1a", White = "f2f2ee", Chalk = "fbfbf7",
	BucketRed = "d83a34", Tray = "4a3324", CupPaper = "f3ead8", LiqGreen = "8fd16a", LiqBlue = "5aa7e0", LiqPurple = "a070d0",
	LiqTan = "d9a868", Glass = "cfe8f2", Gold = "f2b632", Label = "efe6cf", Screen = "1d2b24", ScreenGlow = "8ff0b0", Card = "c99a5c",
	CardTop = "b3844a", Tape = "e9dcb4", Chalkboard = "23302a", Chain = "8d939b", PlateRed = "d6343a", PlateRim = "8f1d22",
	LetterFace = "ffc23a", LetterSide = "c8641c", SignDark = "2c3036", RailDark = "26292e", Hub = "aab1ba" }
local imp = SS.DexDetailImport
local PROPS = {}   -- prop -> { [colour] = MeshPart template, off = x offset }
local OFFX = { PegboardGear = 0, PegboardPlates = 10, PegHook = 20, Bands = 30, Gloves = 40, ChalkBucket = 50, Scoop = 60,
	SampleTray = 70, TipJar = 80, Scale = 90, DisplayCase = 100, KickPlate = 110, LogoPlate = 120, MenuBoard = 130,
	FridgeSign = 140, PriceRail = 150, WeightRailTop = 160, WeightRailBot = 170, StockBox = 180, StockBoxSmall = 190, BackCabinet = 200 }
local ALL_MIN, ALL_MAX = _G.DEX_ALL_MIN, _G.DEX_ALL_MAX   -- set by the caller from gate/props.json (_ALL)
local parts = {}
for _, d in ipairs(imp:GetDescendants()) do if d:IsA("MeshPart") then table.insert(parts, d) end end
local rot = parts[1].CFrame.Rotation
local mn = Vector3.new(math.huge, math.huge, math.huge)
for _, p in ipairs(parts) do
	local h = p.Size / 2
	for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		mn = mn:Min(rot:Inverse() * (p.CFrame * Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)))
	end end end
end
local origin = CFrame.new(rot * (mn - Vector3.new(-ALL_MAX[1], ALL_MIN[3], ALL_MIN[2]))) * rot
for _, p in ipairs(parts) do
	local prop, c = string.match(p.Name, "^(.-)__(.+)$")
	if prop then
		PROPS[prop] = PROPS[prop] or {}
		PROPS[prop][c] = { part = p, L = origin:ToObjectSpace(p.CFrame) }
	end
end
local function place(prop, x, y, z, yaw, parent, name)
	local T = CFrame.new(w(x, y, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	local m = Instance.new("Model") m.Name = name or prop
	for c, e in pairs(assert(PROPS[prop], prop)) do
		local q = e.part:Clone() q.Name = c
		q.CFrame = T * CFrame.new(OFFX[prop], 0, 0) * e.L
		q.Color = Color3.fromHex(COL[c])
		q.Material = Enum.Material.SmoothPlastic
		q.RenderFidelity = Enum.RenderFidelity.Precise
		pcall(function() q.CollisionFidelity = Enum.CollisionFidelity.Box end)
		if c == "Glass" then q.Transparency = 0.6 q.Material = Enum.Material.Glass q.Reflectance = 0.1 end
		if c == "Gold" then q.Reflectance = 0.15 end
		if c == "ScreenGlow" then q.Material = Enum.Material.Neon end
		q.Parent = m
	end
	settle(m) m.Parent = parent or detail
	return m
end

-- ---------------------------------------------------------------- game assets we reuse
local JAR = {}
do
	for _, su in ipairs(workspace.Town.PumpShop.Interior.Shelves:GetChildren()) do
		for _, t in ipairs(su:GetChildren()) do
			if t.Name == "Tub" and t:IsA("MeshPart") and t.CFrame.UpVector.Y > 0.995 then
				local band = t:FindFirstChild("ProductBand")
				if band then
					local key = t.Color:ToHex() .. "|" .. band.Color:ToHex()
					if not JAR[key] then
						local lid, bd = nil, 1.2
						for _, l in ipairs(su:GetChildren()) do
							if l.Name == "Lid" then local d = (l.Position - t.Position).Magnitude if d < bd then bd, lid = d, l end end
						end
						if lid then JAR[key] = { tub = t, lid = lid } end
					end
				end
			end
		end
	end
end
local KIND = { green = "f4f4f4|3ddc97", cyan = "f4f4f4|22c8d8", purple = "3a3a40|b04bff", yellow = "3a3a40|f6d03c" }
local function jar(kind, K, bottom, parent, yaw)
	local t = JAR[KIND[kind]]
	local tubCF = t.tub.CFrame
	local newCF = CFrame.new(bottom + Vector3.new(0, t.tub.Size.Y * K / 2, 0)) * CFrame.Angles(0, math.pi + math.rad(yaw or 0), 0) * tubCF.Rotation
	local m = Instance.new("Model") m.Name = "Jar_" .. kind
	for _, src in ipairs({ t.tub, t.lid }) do
		local c = src:Clone()
		local all, srcs = { c }, { src }
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then table.insert(all, d) end end
		for _, d in ipairs(src:GetDescendants()) do if d:IsA("BasePart") then table.insert(srcs, d) end end
		for i, p in ipairs(all) do
			local rel = tubCF:ToObjectSpace(srcs[i].CFrame)
			p.Size = srcs[i].Size * K
			p.CFrame = newCF * (CFrame.new(rel.Position * K) * rel.Rotation)
		end
		c.Parent = m
	end
	settle(m) m.Parent = parent
	return m
end
local function jarSize(kind, K)
	local t = JAR[KIND[kind]]
	local h = (t.tub.CFrame:PointToObjectSpace(t.lid.Position).Y + t.lid.Size.Y / 2 + t.tub.Size.Y / 2) * K
	return math.max(t.tub.Size.X, t.tub.Size.Z, t.lid.Size.X, t.lid.Size.Z) * K, h
end
local HI = SS.HeldItems.Models
local function held(name, pos, parent, yaw, scale)
	local m = HI[name]:Clone()
	settle(m)
	local pv = m:FindFirstChild("Pivot") if pv and pv:IsA("BasePart") then pv.Transparency = 1 end
	if scale then m:ScaleTo(scale) end
	m:PivotTo(CFrame.new(pos + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, math.rad(yaw or 0), 0))
	m.Parent = parent
	return m
end
local function heldWidth(name, scale) local _, s = HI[name]:GetBoundingBox() return math.max(s.X, s.Z) * (scale or 1) end
local PRICE = {}
for id, price in string.gmatch(RS.Shared.Config.PumpShop.Source, 'id%s*=%s*"(%w+)",%s*price%s*=%s*(%d+)') do PRICE[id] = tonumber(price) end
local JARPRICE = { purple = PRICE.PreWorkout, green = PRICE.ProteinPowder, cyan = PRICE.BcaaRecovery, yellow = PRICE.Creatine }

-- kit price tag (same art as v1: bar5 body + stripes, Gold gradient, coin + Montserrat heavy italic)
local UI = RS.Shared.Config.UI.Source
local COIN = string.match(UI, 'coin%s*=%s*"(rbxassetid://%d+)"')
local LOGO = string.match(UI, '[^%w_]Logo%s*=%s*"(rbxassetid://%d+)"')
local BAR, BAR_STRIPES, RECT = "rbxassetid://77405234312948", "rbxassetid://102024295051164", Rect.new(300, 127, 724, 129)
local MONT = "rbxasset://fonts/families/Montserrat.json"
local function short(n) if n >= 10000 then return string.format("%dK", n // 1000) end local s = tostring(n) return #s > 3 and (s:sub(1, #s - 3) .. "," .. s:sub(-3)) or s end
local tags = group("PriceTags")
local function tag(price, pos, wd, ht)
	ht = ht or 0.24
	local p = Instance.new("Part") p.Name = "Tag" p.Transparency = 1 p.Size = Vector3.new(wd, ht, 0.02)
	p.CFrame = CFrame.new(pos) p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Parent = tags
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 200 sg.LightInfluence = 0.2 sg.MaxDistance = 70 sg.Parent = p
	local H = ht * 200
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
local function logoOn(part, face, size)
	local sg = Instance.new("SurfaceGui") sg.Face = face sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 120 sg.LightInfluence = 0.8 sg.Parent = part
	local ic = Instance.new("ImageLabel") ic.BackgroundTransparency = 1 ic.Image = LOGO ic.ScaleType = Enum.ScaleType.Fit
	ic.AnchorPoint = Vector2.new(0.5, 0.6) ic.Position = UDim2.fromScale(0.5, 0.6) ic.Size = UDim2.fromScale(size, size) ic.Parent = sg
end
local BOXSIZE = { StockBox = { 0.9, 0.7, 0.7 }, StockBoxSmall = { 0.6, 0.5, 0.5 } }
local function box(prop, x, y, z, yaw, parent)
	local m = place(prop, x, y, z, yaw, parent)
	local W, D, H = table.unpack(BOXSIZE[prop])
	local p = Instance.new("Part") p.Name = "BoxLogo" p.Transparency = 1 p.Size = Vector3.new(W * 0.8, (H - 0.3) * 0.9, 0.02)
	p.CFrame = CFrame.new(w(x, y, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0) * CFrame.new(0, (H - 0.3) / 2 + 0.03, -(D / 2 + 0.012))
	p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Parent = m
	logoOn(p, Enum.NormalId.Front, 1)
	return m
end

-- ---------------------------------------------------------------- 1) mixed shelves + price rails (behind Dex)
local SHELF_TOP = { 0.55, 2.75, 4.95, 7.15 }
local wall = group("JarWall")
local ROW = {
	[1] = { { "box" }, { "box" }, { "boxS" }, { "box" } },
	[2] = { { "box" }, { "jar", "purple", 0.93 }, { "jar", "yellow", 0.7 }, { "held", "Shake" }, { "jar", "cyan", 0.93, 18 }, { "gap" }, { "boxS" }, { "jar", "green", 0.7, -15 } },
	[3] = { { "jar", "cyan", 0.93 }, { "held", "WheyIsolate" }, { "jar", "purple", 0.7, 20 }, { "jar", "purple", 0.7 }, { "held", "MassGainer", -12 }, { "jar", "yellow", 0.93 }, { "held", "Creatine" } },
	[4] = { { "jar", "yellow", 0.93, -14 }, { "held", "PreWorkout" }, { "jar", "green", 0.7 }, { "held", "BcaaRecovery" }, { "jar", "cyan", 0.7, 12 }, { "held", "ElitePreWorkout" }, { "held", "Shake", 25 } },
}
local X0, X1, YC = -1.45, 4.65, -0.92
for s = 1, 4 do
	local items, total = {}, 0
	for _, it in ipairs(ROW[s]) do
		local wd
		if it[1] == "jar" then wd = jarSize(it[2], it[3]) elseif it[1] == "held" then wd = heldWidth(it[2])
		elseif it[1] == "box" then wd = 0.9 elseif it[1] == "boxS" then wd = 0.6 else wd = 0.35 end
		table.insert(items, { it = it, wd = wd }) total += wd
	end
	local gap = math.max(0.06, (X1 - X0 - total) / (#items + 1))
	local x = X0 + gap
	for _, e in ipairs(items) do
		local cx, it = x + e.wd / 2, e.it
		local z = SHELF_TOP[s]
		if it[1] == "jar" then
			jar(it[2], it[3], w(cx, YC, z), wall, it[4])
			if s > 1 then tag(JARPRICE[it[2]], w(cx, -1.79, z - 0.03), math.min(0.85, e.wd + 0.05)) end
		elseif it[1] == "held" then
			held(it[2], w(cx, YC, z), wall, it[3])
			if s > 1 and PRICE[it[2]] then tag(PRICE[it[2]], w(cx, -1.79, z - 0.03), math.min(0.85, e.wd + 0.1)) end
		elseif it[1] == "box" then box("StockBox", cx, YC, z, (s * 7) % 11 - 5, wall)
		elseif it[1] == "boxS" then box("StockBoxSmall", cx, YC - 0.1, z, 8, wall) end
		x += e.wd + gap
	end
	if s > 1 then place("PriceRail", 1.6, -1.705, SHELF_TOP[s] - 0.25, 0, detail, "PriceRail" .. s) end
end

-- ---------------------------------------------------------------- 2) fridge: COLD DRINKS sign + a mixed drink load
place("FridgeSign", -3.75, -1.845, 7.74, 0)
local fridge = group("Fridge")
local FR = { { 1.0, { "Shake", "CoconutWater", "Shake", "TitanSerum", "Shake" } }, { 2.6, { "TitanSerum", "MonsterMix", "TitanSerum" } },
	{ 4.2, { "MonsterMix", "Shake", "CoconutWater", "MonsterMix" } }, { 5.8, { "CoconutWater", "Shake", "CoconutWater", "TitanSerum" } } }
for r, row in ipairs(FR) do
	local z, list = row[1], row[2]
	local wsum = 0 for _, n in ipairs(list) do wsum += heldWidth(n) end
	local g = math.max(0.05, (3.4 - wsum) / (#list + 1))
	local x = -5.45 + g
	for i, n in ipairs(list) do
		local wd = heldWidth(n)
		held(n, w(x + wd / 2, -0.95 + ((i % 2 == 0) and 0.12 or 0), z), fridge, (i * 13 + r * 7) % 30 - 15)
		x += wd + g
	end
	tag(PRICE[list[1]], w(-2.45, -1.75, z + 0.04), 0.8)
end

-- ---------------------------------------------------------------- 3) menu board with real prices (in front of the top shelf)
local menu = place("MenuBoard", 1.6, -1.83, 8.6, 0)
do
	local p = Instance.new("Part") p.Name = "MenuFace" p.Transparency = 1 p.Size = Vector3.new(5.72, 1.17, 0.02)
	p.CFrame = CFrame.new(w(1.6, -1.865, 8.6 + 0.725)) p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Parent = menu
	local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Front sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 300 sg.LightInfluence = 0.6 sg.Parent = p
	local im = Instance.new("ImageLabel") im.BackgroundTransparency = 1 im.Image = "rbxassetid://" .. tostring(_G.DEX_MENU_IMAGE) im.ScaleType = Enum.ScaleType.Stretch
	im.Size = UDim2.fromScale(1, 1) im.Parent = sg
end

-- ---------------------------------------------------------------- 4) counter: kick plate, logo plate, display case, clutter
place("KickPlate", -1.35, -6.555, 0, 0)
place("LogoPlate", -1.8, -6.505, 0.75, 0)
local counter = group("CounterTop")
local case = place("DisplayCase", -6.1, -5.55, 3.5, 0, counter)
jar("purple", 0.42, w(-6.6, -5.6, 3.64), case)
jar("green", 0.42, w(-6.05, -5.5, 3.64), case, 20)
jar("yellow", 0.42, w(-5.55, -5.62, 3.64), case, -10)
jar("green", 0.93, w(-4.5, -5.4, 3.5), counter)
local _, hG = jarSize("green", 0.93)
jar("purple", 0.93, w(-4.5, -5.4, 3.5 + hG + 0.01), counter, 12)
place("SampleTray", -3.1, -5.85, 3.5, 10, counter)
place("Scoop", -2.35, -5.55, 3.5, -30, counter)
place("TipJar", 0.75, -6.15, 3.5, 0, counter)
place("Scale", 1.75, -5.3, 3.5, 0, counter)
jar("cyan", 0.42, w(1.75, -5.25, 3.5 + 0.38), counter, 15)
held("Shake", w(2.65, -5.35, 3.5), counter, -20)
held("Shake", w(3.05, -5.95, 3.5), counter, 15)

-- ---------------------------------------------------------------- 5) plates: pegboard + label rails, plates re-hung further out
place("PegboardPlates", 6.9, -0.485, 4.05, 0)
place("WeightRailTop", 6.9, -0.57, 7.25, 0)
place("WeightRailBot", 6.9, -0.57, 4.32, 0)
local SRC = workspace.Gym.StarterGym.Props.PlateTree
local plates = group("Plates")
local AXIS_Z = CFrame.Angles(0, math.pi / 2, 0)
local function plate(name, centre, rot)
	local m = SRC[name]:Clone() settle(m)
	local off = m.Body.CFrame:ToObjectSpace(m:GetPivot())
	m:PivotTo(CFrame.new(centre) * rot * off) m.Parent = plates
	return m
end
local PEGS = { { 6.0, 8.5, "Plate25", 4 }, { 7.8, 8.5, "Plate10", 4 }, { 6.0, 5.7, "Plate35", 3 }, { 7.8, 5.7, "Plate5", 5 } }
for _, pg in ipairs(PEGS) do
	local t = SRC[pg[3]].Body.Size.X
	for j = 0, pg[4] - 1 do plate(pg[3], w(pg[1], -0.62 - t / 2 - j * (t + 0.03), pg[2]), AXIS_Z) end
end
local lean = CFrame.Angles(math.rad(12), 0, 0) * AXIS_Z
local function leanCentre(n, x, frontY)
	local sz = SRC[n].Body.Size local R, t = sz.Y / 2, sz.X
	local h = R * math.cos(math.rad(12)) + t / 2 * math.sin(math.rad(12)) + 0.01
	return w(x, frontY - R * math.sin(math.rad(12)) - t / 2 * math.cos(math.rad(12)) - 0.03, h)
end
plate("Plate45", leanCentre("Plate45", 3.35, -6.63), lean)
plate("Plate25", leanCentre("Plate25", 3.6, -7.0), lean)
plate("Plate10", w(4.0, -5.6, 3.5 + 0.66), CFrame.Angles(math.rad(8), 0, 0) * AXIS_Z)

-- ---------------------------------------------------------------- 6) GEAR: wall at the window end + floor pieces
local gear = group("Gear", detail)
place("PegboardGear", -7.35, -0.1, 3.2, 0, gear)
local FACE = -0.145   -- the gear board's tan face (Y)
place("Bands", -7.75, FACE - 0.05, 7.25, 0, gear)
for _, hk in ipairs({ { -8.05, 6.05 }, { -6.65, 7.35 } }) do place("PegHook", hk[1], FACE, hk[2], 0, gear) end
place("Gloves", -8.05, FACE - 0.18, 5.25, 0, gear)
do -- two lifting belts from Mo's gear corner, hung flat on the board
	local GC = workspace.Town.PumpShop.Interior.GearCorner
	local belt, buckle
	for _, c in ipairs(GC:GetChildren()) do if c.Name == "LiftBelt" and not belt then belt = c end end
	local bd = math.huge
	for _, c in ipairs(GC:GetChildren()) do if c.Name == "LiftBuckle" then local d = (c.Position - belt.Position).Magnitude if d < bd then bd, buckle = d, c end end end
	local rel = belt.CFrame:ToObjectSpace(buckle.CFrame)
	-- the belt's thin axis is Z (1.3 x 3.2 x 0.2); the buckle sits on its front side
	local front = (rel.Position.Z >= 0) and CFrame.Angles(0, math.pi, 0) or CFrame.new()
	for i, x in ipairs({ -6.65 }) do
		local m = Instance.new("Model") m.Name = "LiftBelt"
		local b = belt:Clone() local k = buckle:Clone()
		local cf = CFrame.new(w(x, FACE - 0.12 - i * 0.02, 7.3 - 1.6 - (i - 1) * 0.25)) * front * CFrame.Angles(0, 0, math.rad(i == 1 and 0 or 4))
		b.CFrame = cf k.CFrame = cf * rel b.Parent = m k.Parent = m
		settle(m) m.Parent = gear
	end
end
place("ChalkBucket", -8.15, -7.15, 0, 20, gear)
local KB = workspace.Gym.StarterGym.Props.StretchingArea.Kettlebell
for i, e in ipairs({ { 5.6, 0.8 }, { 6.75, 1.0 }, { 7.95, 1.2 } }) do
	local k = KB:Clone() settle(k) k:ScaleTo(k:GetScale() * e[2])
	local cf, sz = k:GetBoundingBox()
	k:PivotTo(k:GetPivot() + (w(e[1], -2.25, 0) - (cf.Position - Vector3.new(0, sz.Y / 2, 0))))
	k.Parent = gear
end

local n = 0
for _, d in ipairs(stock:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
return "stock parts " .. n
