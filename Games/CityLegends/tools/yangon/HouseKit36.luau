--!nocheck
--[[ HouseKit36: furniture groups for the buyable houses (HouseBuilder.furnish), after real photos of a modern Yangon villa, 2 Jan 2027.
Made by build/swarm36/homes/house/house.py + pack_house.py: change housekit_template.luau there. Seen and guessed: HANDOVER.md. NEVER RUN IN STUDIO YET.
Fill GLB and IDS. In Studio (Edit), M = loadstring(<this file>)():
	print(M.look())   -- what misses
	print(M.go())     -- ReplicatedStorage.HouseKit36 gets one Model per group (nothing in the map changes)
	print(M.show())   -- all groups in a row at 0, 500, 0 to look at; M.hide() takes them away
	print(M.check())  -- must say FINE
	print(M.undo())   -- the groups and materials out again
How the houses use them: house/furnish36.luau. ]]
local M = {}
local GLB = 91001991779809 -- the model made from housekit36.glb
local IDS = { -- pictures: pics/<name>.png, _n = normal, _r = roughness
	wood = 114544979515496, art = 77607764067306,
	plaster = 119796360713712, plaster_n = 110553973114244, plaster_r = 82529936860116, stone = 95190899655183, stone_n = 94925351577820, stone_r = 115260439909704, cream = 77534626153159, cream_n = 120768522935598, cream_r = 103079606724977,
	fantasy = 108873550998363, fantasy_n = 126266966268846, fantasy_r = 89805916506472, black = 70380857798181, black_n = 131480334604232, black_r = 125259334390086, white = 96074562007011, white_n = 75778483072459, white_r = 94749856308611,
	cloth = 81738649223379, cloth_n = 132159264567306, cloth_r = 114315298584626, carpet = 96342812692954, carpet_n = 95650601191995, carpet_r = 125588980016487,
}
local IS, MS, RS = game:GetService("InsertService"), game:GetService("MaterialService"), game:GetService("ReplicatedStorage")
local C, V = Color3.fromRGB, Vector3.new
local NAME = "HouseKit36"
local GROUP = { -- studs; back to the wall = -Z, looks to +Z
	kitchen5 = {
		mesh = {
			DRK = { { 0, 1.364, 0.909 }, { 14.4, 2.729, 1.818 } },
			MET = { { -0, 6.428, 0.75 }, { 13.26, 7.545, 1.5 } },
			STN = { { 0, 3.675, 0.024 }, { 14.4, 1.95, 0 } },
			WHT = { { 0, 2.64, 0.945 }, { 14.46, 0.12, 1.89 } },
			WOD = { { -0, 3.675, 0.9 }, { 14.376, 6.75, 1.8 } },
		},
		solid = { { "Kitchen", { 0, 1.35, 0.93 }, { 14.4, 2.7, 1.86 }, 0 } },
		mark = { Stove = { { -2.592, 2.85, 0.9 }, 180 }, Tap = { { 3.456, 3.51, 0.6 }, 180 } },
	},
	fridge = {
		mesh = {
			DRK = { { 0, 3.84, 1.886 }, { 2.4, 3.72, 0.021 } },
			MET = { { 0, 2.955, 1.133 }, { 2.7, 5.79, 2.145 } },
		},
		solid = { { "Fridge", { 0, 2.925, 1.08 }, { 2.7, 5.85, 2.16 }, 0 } },
		mark = {  },
	},
	fridgedoor = {
		mesh = {
			MET = { { 0, 3.855, 2.085 }, { 2.7, 3.99, 0.3 } },
		},
		solid = {  },
		mark = { FridgeDoor = { { 0, 3.3, 2.1 }, 180 } },
	},
	island = {
		mesh = {
			DRK = { { 0, 5.25, 0.028 }, { 5.73, 9.9, 0.087 } },
			FAB = { { -0.6, 2.235, 1.577 }, { 6.029, 0.689, 1.202 } },
			LMP = { { 0, 6.45, -0 }, { 6.48, 0.78, 0.78 } },
			MET = { { -0.195, 1.65, 0.874 }, { 6.81, 3.3, 2.571 } },
			WHT = { { 0, 1.425, -0 }, { 8.7, 2.85, 2.28 } },
			WOD = { { -0.075, 1.41, -0.48 }, { 8.31, 2.34, 1.08 } },
		},
		solid = { { "Island", { 0, 1.425, -0 }, { 8.7, 2.85, 2.28 }, 0 }, { "Stool", { -3, 1.05, 1.56 }, { 1.02, 2.1, 1.02 }, -180 }, { "Stool", { -0.6, 1.05, 1.56 }, { 1.02, 2.1, 1.02 }, -180 }, { "Stool", { 1.8, 1.05, 1.56 }, { 1.02, 2.1, 1.02 }, -180 } },
		mark = {  },
	},
	living = {
		mesh = {
			ART = { { -0, 4.515, 0.315 }, { 4.68, 2.61, 0 } },
			CAR = { { -0, 0.045, 6.45 }, { 9, 0.09, 6 } },
			DRK = { { 0.345, 4.5, 0.721 }, { 9.69, 7.5, 1.233 } },
			FAB = { { 0, 1.543, 8.493 }, { 13.262, 2.374, 6.242 } },
			LMP = { { 5.1, 4.23, 10.35 }, { 1.38, 0.84, 1.38 } },
			MET = { { 3, 2.025, 5.64 }, { 5.1, 4.05, 10.297 } },
			WOD = { { 0.002, 4.323, 5.663 }, { 13.283, 8.754, 11.325 } },
		},
		solid = { { "Console", { 0, 0.75, 0.66 }, { 9.3, 1.5, 1.32 }, 0 }, { "Sofa", { 0, 0.66, 10.05 }, { 7.8, 1.32, 2.85 }, -180 }, { "SofaBack", { 0, 1.89, 11.175 }, { 7.8, 1.14, 0.6 }, -180 }, { "Table", { 0, 0.66, 6.15 }, { 3.45, 1.14, 1.86 }, 0 }, { "Chair", { -5.223, 0.63, 6.765 }, { 2.16, 1.26, 2.1 }, 62 }, { "Chair", { 5.223, 0.63, 6.765 }, { 2.16, 1.26, 2.1 }, -62 }, { "Lamp", { 5.1, 2.325, 10.35 }, { 0.72, 4.65, 0.72 }, 0 } },
		mark = { Seat1 = { { 2.319, 1.32, 9.81 }, 0 }, Seat2 = { { 0, 1.32, 9.81 }, 0 }, Seat3 = { { -2.319, 1.32, 9.81 }, 0 }, TV = { { 0, 4.5, 0.33 }, 180 } },
	},
	dining = {
		mesh = {
			CRY = { { -0, 6.48, -0 }, { 3.168, 0.84, 0.648 } },
			DRK = { { 0, 3.608, 0 }, { 5.07, 2.607, 2.351 } },
			FAB = { { -0, 2.125, -0 }, { 5.802, 1.959, 6.521 } },
			MET = { { 0, 6.24, -0 }, { 4.83, 7.92, 2.13 } },
			WOD = { { -0, 1.14, -0 }, { 6.9, 2.28, 5.757 } },
		},
		solid = { { "Table", { 0, 1.14, -0 }, { 6.9, 2.28, 2.88 }, 0 }, { "Chair", { -2.16, 0.75, 2.205 }, { 1.38, 1.5, 1.71 }, -180 }, { "Chair", { -2.16, 0.75, -2.205 }, { 1.38, 1.5, 1.71 }, 0 }, { "Chair", { 0, 0.75, 2.205 }, { 1.38, 1.5, 1.71 }, -180 }, { "Chair", { 0, 0.75, -2.205 }, { 1.38, 1.5, 1.71 }, 0 }, { "Chair", { 2.16, 0.75, 2.205 }, { 1.38, 1.5, 1.71 }, -180 }, { "Chair", { 2.16, 0.75, -2.205 }, { 1.38, 1.5, 1.71 }, 0 } },
		mark = {  },
	},
	kitchen3 = {
		mesh = {
			DRK = { { 0, 1.364, 0.909 }, { 9, 2.729, 1.818 } },
			MET = { { 0, 6.428, 0.75 }, { 7.86, 7.545, 1.5 } },
			STN = { { 0, 3.675, 0.024 }, { 9, 1.95, 0 } },
			WHT = { { -0, 2.64, 0.945 }, { 9.06, 0.12, 1.89 } },
			WOD = { { -0, 3.675, 0.9 }, { 8.976, 6.75, 1.8 } },
		},
		solid = { { "Kitchen", { 0, 1.35, 0.93 }, { 9, 2.7, 1.86 }, 0 } },
		mark = { Stove = { { -1.62, 2.85, 0.9 }, 180 }, Tap = { { 2.16, 3.51, 0.6 }, 180 } },
	},
	kitchen2 = {
		mesh = {
			DRK = { { 0, 1.364, 0.909 }, { 5.4, 2.729, 1.818 } },
			MET = { { -0.063, 6.428, 0.75 }, { 4.518, 7.545, 1.5 } },
			STN = { { 0, 3.675, 0.024 }, { 5.4, 1.95, 0 } },
			WHT = { { 0, 2.64, 0.945 }, { 5.46, 0.12, 1.89 } },
			WOD = { { -0, 3.675, 0.9 }, { 5.376, 6.75, 1.8 } },
		},
		solid = { { "Kitchen", { 0, 1.35, 0.93 }, { 5.4, 2.7, 1.86 }, 0 } },
		mark = { Stove = { { -0.972, 2.85, 0.9 }, 180 }, Tap = { { 1.296, 3.51, 0.6 }, 180 } },
	},
	bed = {
		mesh = {
			CAR = { { -0, 0.045, 8.25 }, { 6.6, 0.09, 3.6 } },
			DRK = { { -0, 1.875, 0.789 }, { 10.02, 3.75, 1.278 } },
			FAB = { { 0, 1.78, 3.367 }, { 5.94, 1.818, 6.406 } },
			LMP = { { -0, 2.595, 0.81 }, { 9.618, 0.594, 0.895 } },
			MET = { { 0, 1.92, 0.81 }, { 9.159, 1.08, 0.437 } },
			WOD = { { -0, 1.875, 3.285 }, { 11.4, 3.75, 6.57 } },
		},
		solid = { { "Bed", { 0, 0.825, 3.39 }, { 5.88, 1.65, 6.36 }, 0 }, { "Night", { -4.35, 0.69, 0.81 }, { 1.44, 1.38, 1.2 }, 0 }, { "Night", { 4.35, 0.69, 0.81 }, { 1.44, 1.38, 1.2 }, 0 } },
		mark = { Bed = { { -3.75, 1.8, 3.39 }, 180 } },
	},
	wardrobe = {
		mesh = {
			DRK = { { 0, 3.78, 1.809 }, { 0.03, 7.2, 0.018 } },
			MET = { { 0.21, 3.45, 1.898 }, { 0.06, 1.2, 0.045 } },
			MIR = { { -1.5, 3.78, 1.821 }, { 2.64, 6.96, 0 } },
			WOD = { { 0, 3.75, 0.938 }, { 6, 7.5, 1.875 } },
		},
		solid = { { "Wardrobe", { 0, 3.75, 0.93 }, { 6, 7.5, 1.86 }, 0 } },
		mark = { Wardrobe = { { 0, 3.6, 1.86 }, 180 } },
	},
	console = {
		mesh = {
			ART = { { 0, 2.43, 0.768 }, { 2.88, 1.62, 0 } },
			DRK = { { -1.11, 2.01, 0.728 }, { 5.22, 2.58, 1.094 } },
			MET = { { -2.85, 1.62, 0.6 }, { 0.42, 0.48, 0.399 } },
			WOD = { { 0, 0.9, 0.63 }, { 7.8, 0.96, 1.26 } },
		},
		solid = { { "Console", { 0, 0.69, 0.63 }, { 7.8, 1.38, 1.26 }, 0 } },
		mark = { TV2 = { { 0, 2.4, 0.78 }, 180 } },
	},
	lounge = {
		mesh = {
			FAB = { { 0, 1.71, 0.001 }, { 7.518, 1.38, 2.643 } },
			WOD = { { -0.003, 0.865, -0.026 }, { 7.205, 1.838, 2.644 } },
		},
		solid = { { "Chair", { -2.391, 0.63, 0.027 }, { 2.16, 1.26, 2.1 }, 20 }, { "Chair", { 2.391, 0.63, 0.027 }, { 2.16, 1.26, 2.1 }, -20 }, { "Table", { 0, 0.63, 0.45 }, { 1.344, 1.26, 1.344 }, 0 } },
		mark = { SeatA = { { -2.4, 1.26, 0.15 }, 200 }, SeatB = { { 2.4, 1.26, 0.15 }, 160 } },
	},
	shower = {
		mesh = {
			BLK = { { -1.95, 0.075, 1.95 }, { 3.9, 0.15, 3.9 } },
			CRM = { { -1.95, 4.125, 1.95 }, { 3.9, 7.95, 3.9 } },
			GLS = { { -2.91, 3.15, 1.95 }, { 1.98, 6, 3.9 } },
			MET = { { -1.968, 3.315, 1.968 }, { 3.936, 6.631, 3.936 } },
		},
		solid = { { "Glass", { -3.9, 3.075, 1.95 }, { 0.18, 6.15, 3.9 }, 0 }, { "Glass", { -2.91, 3.075, 3.9 }, { 1.98, 6.15, 0.18 }, 0 }, { "Tray", { -1.95, 0.075, 1.95 }, { 3.9, 0.15, 3.9 }, 0 } },
		mark = { ShowerHead = { { -1.95, 6.3, 1.02 }, 180 } },
	},
	bath = {
		mesh = {
			CRM = { { -0, 0.825, 1.275 }, { 5.4, 1.65, 2.55 } },
			DRK = { { 0, 1.14, 1.26 }, { 4.662, 1.26, 2.016 } },
			FAB = { { -2.1, 1.305, 2.587 }, { 0.9, 0.81, 0.105 } },
			MET = { { 1.725, 1.923, 0.496 }, { 0.229, 0.546, 0.476 } },
		},
		solid = { { "Bath", { 0, 0.825, 1.275 }, { 5.4, 1.65, 2.55 }, 0 } },
		mark = { BathTap = { { 1.74, 2.1, 0.6 }, 180 } },
	},
	basin = {
		mesh = {
			DRK = { { 0, 3.66, 0.759 }, { 3, 4.68, 1.518 } },
			FAB = { { 1.41, 1.935, 1.568 }, { 0.66, 0.87, 0.105 } },
			MET = { { -0, 2.955, 0.374 }, { 0.072, 0.871, 0.46 } },
			MIR = { { 0, 4.725, 0.102 }, { 2.88, 2.43, 0 } },
			WHT = { { 0, 2.46, 0.78 }, { 3.9, 0.12, 1.56 } },
			WOD = { { -0, 1.83, 0.75 }, { 3.72, 1.14, 1.5 } },
		},
		solid = { { "Basin", { 0, 1.29, 0.78 }, { 3.9, 2.58, 1.56 }, 0 } },
		mark = { BasinTap = { { 0, 3.3, 0.6 }, 180 } },
	},
	toilet = {
		mesh = {
			DRK = { { -1.35, 1.2, 1.005 }, { 1.23, 2.4, 2.01 } },
		},
		solid = { { "Toilet", { -1.35, 0.63, 1.02 }, { 1.2, 1.26, 2.04 }, 0 } },
		mark = {  },
	},
	plant = {
		mesh = {
			DRK = { { 0.032, 3.009, 0.053 }, { 2.752, 4.225, 2.349 } },
			MET = { { 0, 0.57, -0 }, { 1.26, 1.14, 1.26 } },
		},
		solid = { { "Plant", { 0, 1.8, -0 }, { 1.2, 3.6, 1.2 }, 0 } },
		mark = {  },
	},
}
-- v = own material (picture, base, metres a tile); tex = picture times the baked corner colours; the rest plain
local LOOK = {
	PLA = { v = "plaster", base = "Plaster", m = 1 }, STN = { v = "stone", base = "Slate", m = 1.2 }, CRM = { v = "cream", base = "Marble", m = 1.5 }, FAN = { v = "fantasy", base = "Marble", m = 1.3 },
	BLK = { v = "black", base = "Marble", m = 1.6 }, WHT = { v = "white", base = "Marble", m = 2 }, FAB = { v = "cloth", base = "Fabric", m = 0.5 }, CAR = { v = "carpet", base = "Carpet", m = 1 },
	WOD = { tex = "wood", shine = 0.04 }, ART = { tex = "art" }, MET = { shine = 0.22 }, DRK = { shine = 0.02 }, MIR = { shine = 0.6, color = C(150, 158, 164) },
	GLO = { neon = C(214, 176, 124) }, LMP = { neon = C(216, 190, 152) }, CRY = { clear = 0.35, shine = 0.1 }, SHR = { clear = 0.5 }, GLS = { glass = true },
}
-- our own materials, made once
local function material(l)
	local n = "H36_" .. l.v
	local m = MS:FindFirstChild(n)
	if not m then
		m = Instance.new("MaterialVariant")
		m.Name, m.BaseMaterial, m.MaterialPattern = n, Enum.Material[l.base], Enum.MaterialPattern.Regular
		m.ColorMap, m.NormalMap, m.RoughnessMap = "rbxassetid://" .. IDS[l.v], "rbxassetid://" .. IDS[l.v .. "_n"], "rbxassetid://" .. IDS[l.v .. "_r"]
		m.StudsPerTile = l.m * 3
		m.Parent = MS
	end
	return Enum.Material[l.base], n
end
local function kit() return RS:FindFirstChild(NAME) end
local function missing()
	local out = {}
	if GLB == 0 then table.insert(out, "glb") end
	for n, v in IDS do if v == 0 then table.insert(out, "picture " .. n) end end
	table.sort(out)
	return out
end
function M.look()
	local m = missing()
	return "missing: " .. (#m == 0 and "nothing" or table.concat(m, ", ")) .. (kit() and "; the kit is there" or "; no kit yet")
end
function M.go()
	local miss = missing()
	if #miss > 0 then return "NOT done, missing " .. table.concat(miss, ", ") end
	if kit() then return "stands already" end
	local src, got, lost = IS:LoadAsset(GLB), {}, {}
	for _, d in src:GetDescendants() do
		if d:IsA("MeshPart") then
			local g, m = d.Name:match("^HK_(%w+)_(%u%u%u)")
			if g then got[g .. m] = d end
		end
	end
	local f = Instance.new("Folder")
	f.Name = NAME
	local n = 0
	for g, e in GROUP do
		local mo = Instance.new("Model")
		mo.Name = g
		local b = Instance.new("Part")
		b.Name, b.Size, b.CFrame, b.Anchored, b.Transparency, b.CanCollide, b.CanTouch, b.CanQuery, b.CastShadow, b.Parent = "Base", V(0.2, 0.2, 0.2), CFrame.new(), true, 1, false, false, false, false, mo
		mo.PrimaryPart = b
		for k, q in e.mesh do
			local d, l = got[g .. k], LOOK[k]
			if not d then table.insert(lost, g .. " " .. k) continue end
			for _, x in d:GetChildren() do x:Destroy() end
			d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = k, true, false, false, false, false
			d.CollisionFidelity, d.RenderFidelity, d.DoubleSided = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise, false
			d.Size, d.CFrame = V(math.max(q[2][1], 0.05), math.max(q[2][2], 0.05), math.max(q[2][3], 0.05)), CFrame.new(q[1][1], q[1][2], q[1][3])
			d.Material, d.Color, d.TextureID, d.Reflectance = Enum.Material.SmoothPlastic, l.color or C(255, 255, 255), "", l.shine or 0
			if l.v then
				local base, variant = material(l)
				d.Material, d.MaterialVariant = base, variant
			elseif l.tex then
				d.TextureID = "rbxassetid://" .. IDS[l.tex]
			elseif l.neon then
				d.Material, d.Color, d.Name = Enum.Material.Neon, l.neon, "CeilingLight" -- the light switch turns these off too
			elseif l.glass then
				d.Transparency, d.Color = 0.9, C(190, 205, 208)
			end
			if l.clear then d.Transparency = l.clear end
			d.Parent = mo
			n += 1
		end
		for _, q in e.solid do
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = q[1], true, 1, false, false
			p.Size, p.CFrame, p.Parent = V(q[3][1], q[3][2], q[3][3]), CFrame.new(q[2][1], q[2][2], q[2][3]) * CFrame.Angles(0, math.rad(q[4]), 0), mo
		end
		for k, q in e.mark do
			local a = Instance.new("Attachment")
			a.Name, a.CFrame, a.Parent = k, CFrame.new(q[1][1], q[1][2], q[1][3]) * CFrame.Angles(0, math.rad(q[2]), 0), b
		end
		mo.Parent = f
	end
	src:Destroy()
	f.Parent = RS
	return n .. " meshes" .. (#lost > 0 and ", NOT in the model: " .. table.concat(lost, ", ") or "")
end
function M.show()
	local f, x = Instance.new("Folder"), 0
	f.Name = NAME .. "Show"
	for _, mo in kit():GetChildren() do
		local c = mo:Clone()
		c:PivotTo(CFrame.new(x, 500, 0))
		c.Parent = f
		x += 20
	end
	f.Parent = workspace
	return "in a row at 0, 500, 0"
end
function M.hide()
	local f = workspace:FindFirstChild(NAME .. "Show")
	if f then f:Destroy() end
	return "gone"
end
function M.check()
	if not kit() then return "no kit" end
	local bad = {}
	for g, e in GROUP do
		local mo = kit():FindFirstChild(g)
		if not mo then table.insert(bad, g) continue end
		local a, b = 0, 0
		for _ in e.mesh do a += 1 end
		for _, d in mo:GetChildren() do if d:IsA("MeshPart") then b += 1 end end
		if a ~= b then table.insert(bad, g .. " has " .. b .. " of " .. a .. " meshes") end
	end
	if workspace:FindFirstChild(NAME .. "Show") then table.insert(bad, "M.hide() first") end
	return #bad == 0 and "FINE" or table.concat(bad, ", ")
end
function M.undo()
	M.hide()
	if kit() then kit():Destroy() end
	local used = {}
	for _, d in workspace:GetDescendants() do if d:IsA("MeshPart") and d.MaterialVariant ~= "" then used[d.MaterialVariant] = true end end
	for _, m in MS:GetChildren() do if m.Name:match("^H36_") and not used[m.Name] then m:Destroy() end end
	return "out"
end
function M.done() return "nothing old is kept: the code of HouseBuilder is the way back" end
return M
