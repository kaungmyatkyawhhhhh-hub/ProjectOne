--[[ Rings31 (Studio, Edit; 31 Dec 2026, owner: "the roundabouts are wrong from real life too"). The middles of the roundabouts:
	gold canopy on 1 (U Htaung Bo; it stood on 3 by mistake), U Wisara's column on 2, gold urn on 3 (Hanthawaddy), new hedges, smaller lawns' trees.
	R = loadstring(text)()   P = loadstring(text of <batch>_places.luau)()
	R.look()                 what is there now, changes nothing
	R.go(ringsId, hedgesId, P)   ids of rings31.glb and hedges31.glb. Old hedges and the old monument wait in ServerStorage.Rings31Old
	R.kerb3(true / false)    red and white kerb of 3 (real, photos 2014 and 2018). Off until the owner says yes: he called such kerbs unreal on 27 Nov
	R.undo()   R.done()      done = the old things go for good, before the save ]]
local CS, IS, SS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage")
local V, C = Vector3.new, Color3.fromRGB
local AT: any = {
	M1_GLD = { 35288.000, 61.616, 38108.000, 12.500, 14.850, 12.500 },
	M1_BUD = { 35288.000, 70.191, 38108.000, 7.420, 2.300, 7.420 },
	M1_STN = { 35288.000, 53.016, 38108.000, 26.400, 2.350, 26.400 },
	M1_LED = { 35288.000, 61.401, 38108.000, 26.180, 15.460, 26.180 },
	M1_LEG = { 35288.000, 52.941, 38108.000, 26.959, 0.304, 26.959 },
	M1_LMP = { 35288.000, 56.658, 38108.000, 97.044, 13.005, 97.044 },
	M1_LGT = { 35288.000, 62.908, 38108.000, 96.884, 1.105, 96.884 },
	M1_KRB = { 35288.000, 49.440, 38108.000, 145.120, 0.640, 145.120 },
	M2_COL = { 32186.000, 103.951, 38315.000, 9.165, 23.000, 9.165 },
	M2_WHT = { 32186.000, 107.541, 38315.000, 9.517, 28.820, 9.517 },
	M2_RED = { 32186.000, 106.274, 38315.000, 10.018, 26.455, 10.018 },
	M2_MNK = { 32186.058, 125.426, 38315.197, 2.774, 6.950, 2.086 },
	M2_GRN = { 32186.000, 90.401, 38315.000, 18.768, 4.300, 18.665 },
	M3_GLD = { 28251.000, 91.110, 32193.000, 10.680, 21.060, 10.680 },
	M3_STN = { 28251.000, 79.180, 32193.000, 13.200, 2.800, 13.200 },
	M3_LMP = { 28251.000, 82.718, 32193.000, 97.751, 12.974, 97.751 },
	M3_LGT = { 28251.000, 88.968, 32193.000, 97.591, 1.074, 97.591 },
	M3_KRB = { 28251.000, 75.500, 32193.000, 146.120, 0.640, 146.120 },
	M1_BOL = { 35296.430, 51.600, 38116.388, 316.107, 5.313, 368.962 },
	M1_SGN = { 35285.860, 51.383, 38107.756, 124.746, 5.139, 129.140 },
}
local HEDGE: any = {
	Hedge_1_green = { 35288.009, 51.353, 38107.931, 133.820, 5.785, 133.763 },
	Hedge_1_red = { 35292.430, 51.980, 38099.735, 88.461, 3.760, 80.791 },
	Hedge_1_gold = { 35283.570, 52.025, 38111.835, 88.461, 3.810, 71.931 },
	Hedge_2_green = { 32186.023, 87.578, 38314.979, 136.731, 5.615, 136.907 },
	Hedge_2_red = { 32186.000, 89.089, 38315.000, 29.676, 2.868, 29.279 },
	Hedge_3_red = { 28251.047, 77.355, 32193.071, 134.862, 5.690, 134.698 },
	Hedge_3_gold = { 28250.958, 77.364, 32192.991, 134.923, 5.706, 134.920 },
	Hedge_5_green = { 54941.999, 19.048, 34311.014, 164.818, 5.056, 164.824 },
	Hedge_8_green = { 48774.974, 19.130, 23659.996, 29.450, 3.280, 29.452 },
	Hedge_10_green = { 52943.979, 16.680, 19476.996, 29.499, 2.640, 29.498 },
	Hedge_15_green = { 33238.972, 55.810, 17510.000, 43.549, 2.640, 43.701 },
	Hedge_17_green = { 19150.944, 14.730, 25866.998, 64.623, 3.920, 64.309 },
	Hedge_24_green = { 22528.945, 16.880, 20448.019, 46.606, 2.640, 46.640 },
	Hedge_25_green = { 33541.059, 55.740, 41711.017, 31.455, 2.640, 31.531 },
}
local RING: any = { -- middle x, z, old lawn, new lawn, moved x, z
	[1] = { 35288.0, 38108.0, 76.9, 72.5, 0, 0 },
	[2] = { 32186.0, 38315.0, 78.6, 74, 0, 0 },
	[3] = { 28251.0, 32193.0, 80.0, 73, 0, 0 },
	[4] = { 35996.0, 45118.0, 142.4, 133, 0, 0 },
	[5] = { 54942.0, 34311.0, 87.7, 88, 0, 0 },
	[6] = { 47605.0, 28264.0, 27.1, 20, 0, -4 },
	[7] = { 48890.0, 22902.0, 23.3, 26, 5, -9 },
	[8] = { 48775.0, 23660.0, 25.3, 20, 0, 0 },
	[9] = { 17433.0, 24631.0, 19.0, 16, 0, 0 },
	[10] = { 52947.0, 19483.0, 31.5, 18, -3, -6 },
	[12] = { 30525.0, 18726.0, 14.2, 10, 7, -2 },
	[14] = { 17576.0, 23219.0, 23.4, 19.5, 0, 0 },
	[15] = { 33241.0, 17518.0, 33.6, 25, -2, -8 },
	[16] = { 18593.0, 23891.0, 20.9, 15, 0, 0 },
	[17] = { 19151.0, 25867.0, 43.9, 35.5, 0, 0 },
	[18] = { 18204.0, 26536.0, 22.6, 15, 0, 0 },
	[19] = { 17098.0, 26019.0, 20.1, 16, 0, 0 },
	[20] = { 16904.0, 24559.0, 25.0, 19, 0, 0 },
	[22] = { 17934.0, 25051.0, 26.3, 16, 0, 0 },
	[23] = { 17679.0, 24837.0, 26.0, 16, 0, 0 },
	[24] = { 22529.0, 20448.0, 30.7, 26, 0, 0 },
	[25] = { 33541.0, 41711.0, 23.1, 19, 0, 0 },
}
local MAT: any = { GLD = "Metal", BUD = "SmoothPlastic", STN = "Concrete", COL = "Concrete", WHT = "Concrete", RED = "Concrete", MNK = "Metal", GRN = "Grass", LMP = "Metal", KRB = "Concrete", BOL = "SmoothPlastic", SGN = "SmoothPlastic" }
local SOLID: any = { M1_STN = 26, M2_GRN = 18, M3_STN = 13 }
local R = {}
local function land(): any return (workspace :: any).Yangon1to1.Landmarks end
local function flat(a: Vector3, r: any): number return V(a.X - r[1], 0, a.Z - r[2]).Magnitude end
local function away(x: Instance, box: Instance)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = "Home31", x.Parent, x
	x.Parent = box
end
local function plants(): { any }
	local f, o = land():FindFirstChild("Rings29"), {}
	if not f then return o end
	local function box(x: Instance): Instance? -- the model inside Rings29 it belongs to (the whole map is a Model too)
		local m: any = x.Parent
		while m and m ~= f do if m:IsA("Model") then return m end m = m.Parent end
		return nil
	end
	for _, x: any in f:GetDescendants() do
		if (x:IsA("Model") or x:IsA("BasePart")) and not box(x) then table.insert(o, x) end
	end
	return o
end
local function mid(x: any): Vector3 return x:IsA("Model") and x:GetBoundingBox().Position or x.Position end
local function wide(x: any): number local s = x:IsA("Model") and x:GetExtentsSize() or x.Size return math.max(s.X, s.Z) end
function R.look(): string
	local o = {}
	for nr, r in RING do
		local n, h = 0, 0
		for _, x in plants() do
			if flat(mid(x), r) < r[3] + 3 then if x.Name:lower():find("hedge") then h += 1 else n += 1 end end
		end
		table.insert(o, nr .. ": " .. n .. " plants, " .. h .. " hedges")
	end
	local m = land():FindFirstChild("IrlNight21Nov")
	return table.concat(o, " | ") .. " | old monument " .. tostring(m and m:FindFirstChild("Roundabout") ~= nil)
end
function R.go(ringsId: number, hedgesId: number, P: any): string
	if SS:FindFirstChild("Rings31Old") or land():FindFirstChild("Rings31") then return "already in: R.undo() or R.done() first" end
	local a, b = IS:LoadAsset(ringsId), IS:LoadAsset(hedgesId)
	local box, home, n, moved = Instance.new("Folder"), Instance.new("Folder"), 0, 0
	box.Name, home.Name = "Rings31Old", "Rings31"
	local skin: any
	for _, x in plants() do if not skin and x:IsA("MeshPart") and x.Name:lower():find("hedge") then skin = x end end
	for _, d: any in a:GetDescendants() do
		local e, k = d:IsA("MeshPart") and AT[d.Name], d.Name:sub(4)
		if e then
			for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.TextureID = true, false, false, false, ""
			d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, (k == "GLD" or k == "MNK") and Enum.RenderFidelity.Precise or Enum.RenderFidelity.Automatic
			d.Size, d.CFrame, d.Color = V(e[4], e[5], e[6]), CFrame.new(e[1], e[2], e[3]), C(255, 255, 255)
			d.CastShadow = k ~= "KRB" and k ~= "LED" and k ~= "LEG"
			if k == "LED" or k == "LEG" or k == "LGT" then                -- lines of light: only at night
				d.Material, d.Transparency, d.Color = Enum.Material.Neon, 1, k == "LEG" and C(30, 150, 70) or C(196, 186, 150)
				CS:AddTag(d, "FacadeNight")
			else
				d.Material = (Enum.Material :: any)[MAT[k] or "SmoothPlastic"]
				if k == "GLD" or k == "MNK" then d.Reflectance = 0.06 end
			end
			d.Parent = home
			n += 1
			if SOLID[d.Name] then
				local s = Instance.new("Part")
				s.Shape, s.Name, s.Anchored, s.CanTouch, s.Transparency = Enum.PartType.Cylinder, "Solid", true, false, 1
				s.Size, s.CFrame, s.Parent = V(12, SOLID[d.Name], SOLID[d.Name]), CFrame.new(e[1], e[2] + 4, e[3]) * CFrame.Angles(0, 0, math.pi / 2), home
			end
		end
	end
	if AT.M3_KRB and home:FindFirstChild("M3_KRB") then (home :: any).M3_KRB.Transparency = 1 end
	for _, q in { { "M1_GLD", 7, 1.6, 34 }, { "M1_GLD", 20, 1.2, 30 }, { "M3_GLD", 14, 1.4, 34 }, { "M2_COL", 20, 1.2, 44 } } do      -- light at night
		local e = AT[q[1]]
		for _, side in { -1, 1 } do
			local h = Instance.new("Part")
			h.Name, h.Size, h.Transparency, h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch = "Glow", V(.4, .4, .4), 1, true, false, false, false
			h.CFrame, h.Parent = CFrame.new(e[1] + side * 11, e[2] - e[5] / 2 + q[2] * .6, e[3] + side * 6), home
			local l = Instance.new("PointLight")
			l.Color, l.Brightness, l.Range, l.Shadows, l.Enabled, l.Parent = C(255, 214, 120), q[3], q[4], false, false, h
			CS:AddTag(l, "LODLight")
			CS:AddTag(l, "DayOff")
		end
	end
	for _, x: any in plants() do                                       -- old hedges out, the other plants move in with the smaller lawn
		for _, r in RING do
			local p = mid(x)
			local d = flat(p, r)
			if d < r[3] + 3 then
				if x.Name:lower():find("hedge") then if wide(x) < 2 * r[3] + 12 then away(x, box) end
				elseif r[4] ~= r[3] or r[5] ~= 0 or r[6] ~= 0 then
					local k = (r[4] - 3) / r[3]
					x:SetAttribute("Was31", x:GetPivot())
					x:PivotTo(x:GetPivot() + V(r[1] + r[5] + (p.X - r[1]) * k - p.X, 0, r[2] + r[6] + (p.Z - r[2]) * k - p.Z))
					moved += 1
				end
				break
			end
		end
	end
	for _, d: any in b:GetDescendants() do
		local e = d:IsA("MeshPart") and HEDGE[d.Name]
		if e then
			for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = true, false, false, false, false
			d.Size, d.CFrame = V(e[4], e[5], e[6]), CFrame.new(e[1], e[2], e[3])
			if skin then
				d.TextureID, d.Material, d.MaterialVariant, d.Color = skin.TextureID, skin.Material, skin.MaterialVariant, skin.Color
				local s: any = skin:FindFirstChildOfClass("SurfaceAppearance")
				if s then                                               -- a picture set makes Roblox forget the corner colours: tint the set instead
					s = s:Clone()
					s.Color = d.Name:find("red") and C(255, 96, 112) or d.Name:find("gold") and C(255, 236, 120) or s.Color
					s.Parent = d
				end
			end
			d.Parent = home
			n += 1
		end
	end
	local m = land():FindFirstChild("IrlNight21Nov")
	m = m and m:FindFirstChild("Roundabout")
	if m then away(m, box) end
	box.Parent, home.Parent = SS, land()
	return n .. " pieces in, " .. #box:GetChildren() .. " old things stored, " .. moved .. " plants moved, hedge skin " .. tostring(skin and skin.Name)
end
function R.kerb3(on: boolean): string
	local k = land():FindFirstChild("Rings31") and land().Rings31:FindFirstChild("M3_KRB")
	if k then k.Transparency = on and 0 or 1 end
	return "red and white kerb " .. tostring(k ~= nil and on)
end
function R.undo(): string
	local box = SS:FindFirstChild("Rings31Old")
	if not box then return "nothing to undo" end
	for _, x: any in box:GetChildren() do
		local h = x:FindFirstChild("Home31")
		if h then x.Parent = h.Value h:Destroy() end
	end
	for _, x: any in plants() do
		local w = x:GetAttribute("Was31")
		if w then x:PivotTo(w) x:SetAttribute("Was31", nil) end
	end
	if land():FindFirstChild("Rings31") then land().Rings31:Destroy() end
	box:Destroy()
	return "old middles back"
end
function R.done(): string
	for _, x: any in plants() do x:SetAttribute("Was31", nil) end
	local k = land():FindFirstChild("Rings31") and land().Rings31:FindFirstChild("M3_KRB")
	if k and k.Transparency == 1 then k:Destroy() end
	if SS:FindFirstChild("Rings31Old") then (SS :: any).Rings31Old:Destroy() end
	return "done"
end
return R
