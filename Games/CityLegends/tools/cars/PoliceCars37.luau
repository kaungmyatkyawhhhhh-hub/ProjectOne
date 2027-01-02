--!nocheck
--[[ PoliceCars37: the police vehicles as the game wants them (ReplicatedStorage.CarModels.<id> and <id>@doors). Written by make.py from
FireCars36's importer_template.luau and the models' own part lists. Run 2 Jan 2027: FINE, 202 parts.
Upload the three <id>.glb files as Models and the 16 pictures of tex/, fill GLB and IDS. In Studio (Edit), M = loadstring(<this file>)():
	print(M.look())    -- what misses
	print(M.build())   -- builds the cars whose model and pictures are there
	print(M.check())   -- must say FINE
	print(M.show())    -- doors shut and doors open at 0, 500, 0, to look at; M.hide() takes them away
	print(M.undo())    -- all out again
	print(M.done())    -- when the look is right ]]
local M = {}
local GLB = { police_hilux = 117094499935606, police_mark2 = 92505463616225, police_crown = 127125406741912 } -- <id>.glb
local IDS = { -- tex/<set>_<picture>.png
	hilux = { color = 80109713999936, normal = 77204545732131, rough = 109190368568002, metal = 84987352231032 },
	mark2 = { color = 132768905248798, normal = 114849101295604, rough = 87406958222025, metal = 117797540851444 },
	crown = { color = 97623140886453, normal = 129975582016257, rough = 85589257696284, metal = 82633223151829 },
	kit = { color = 99107355744310, normal = 107214453595087, rough = 94367719426307, metal = 114682585259916 }, -- (all police vehicles)
}
M.GLB, M.IDS = GLB, IDS
-- Roblox may turn a glb half round when it makes the model. build() measures that on the model itself; M.turn = 0 or 180 says it by hand
M.turn = nil
local V, C = Vector3.new, Color3.fromRGB
local OPEN = 62 -- degrees a door opens
-- name, folder, picture set, middle, size. Metres, nose to -Z, ground at 0, between the axles; Hinge places per door
local CARS = {
	police_hilux = {
		parts = {
			{ "Body_Cab", "", "hilux", { 0, 1.1415, -0.6086 }, { 1.79, 1.283, 3.1672 } },
			{ "Body_Bed", "", "hilux", { 0, 0.897, 1.713 }, { 1.79, 0.658, 1.456 } },
			{ "Body_Gear", "", "kit", { 0, 1.2505, 0.1582 }, { 1.95, 2.1009, 4.8855 } },
			{ "Body_Canopy", "", "kit", { 0, 1.6965, 1.695 }, { 1.65, 0.873, 1.39 } },
			{ "Interior_Cabin", "", "kit", { 0, 1.135, -0.0615 }, { 1.64, 1.17, 1.963 } },
			{ "SteeringWheel_t25", "", "kit", { -0.38, 1.085, -0.4259 }, { 0.401, 0.3641, 0.2221 } },
			{ "EmergencyButton", "", "kit", { -0.065, 1.0033, -0.5767 }, { 0.032, 0.0249, 0.0166 } },
			{ "Glass_Front", "", "glass", { 0, 1.4743, -0.7389 }, { 1.5422, 0.4655, 0.5324 } },
			{ "Glass_Rear", "", "glass", { 0, 1.4902, 0.9055 }, { 1.4683, 0.3755, 0.0949 } },
			{ "Beacon_BarL", "", "kit", { -0.3932, 1.9272, 0.14 }, { 0.5135, 0.1045, 0.27 } },
			{ "Beacon_BarR", "", "kit", { 0.3932, 1.9272, 0.14 }, { 0.5135, 0.1045, 0.27 } },
			{ "LampFx_HeadGlassL", "", "lamp", { -0.6609, 0.969, -2.053 }, { 0.3642, 0.2188, 0.1842 } },
			{ "LampFx_HeadGlassR", "", "lamp", { 0.6609, 0.969, -2.053 }, { 0.3642, 0.2188, 0.1842 } },
			{ "LampFx_HeadCoreL", "", "lamp", { -0.5894, 0.959, -2.0726 }, { 0.161, 0.168, 0.0486 } },
			{ "LampFx_TurnFL", "", "amber", { -0.766, 0.955, -1.9922 }, { 0.052, 0.12, 0.0523 } },
			{ "LampFx_TurnRL", "", "amber", { -0.783, 1.08, 2.453 }, { 0.096, 0.07, 0 } },
			{ "LampFx_RevL", "", "lamp", { -0.783, 0.999, 2.453 }, { 0.096, 0.066, 0 } },
			{ "LampFx_TailL", "", "lensr", { -0.783, 0.881, 2.453 }, { 0.096, 0.142, 0 } },
			{ "LampFx_HeadCoreR", "", "lamp", { 0.5894, 0.959, -2.0726 }, { 0.161, 0.168, 0.0486 } },
			{ "LampFx_TurnFR", "", "amber", { 0.766, 0.955, -1.9922 }, { 0.052, 0.12, 0.0523 } },
			{ "LampFx_TurnRR", "", "amber", { 0.783, 1.08, 2.453 }, { 0.096, 0.07, 0 } },
			{ "LampFx_RevR", "", "lamp", { 0.783, 0.999, 2.453 }, { 0.096, 0.066, 0 } },
			{ "LampFx_TailR", "", "lensr", { 0.783, 0.881, 2.453 }, { 0.096, 0.142, 0 } },
			{ "FL", "Wheels", "kit", { -0.745, 0.385, -1.425 }, { 0.262, 0.7658, 0.77 } },
			{ "FR", "Wheels", "kit", { 0.745, 0.385, -1.425 }, { 0.262, 0.7658, 0.77 } },
			{ "RL", "Wheels", "kit", { -0.745, 0.385, 1.425 }, { 0.262, 0.7658, 0.77 } },
			{ "RR", "Wheels", "kit", { 0.745, 0.385, 1.425 }, { 0.262, 0.7658, 0.77 } },
			{ "DoorL_Body", "Door_L", "hilux", { -0.8477, 1.1025, -0.2951 }, { 0.4453, 1.115, 0.9802 } },
			{ "Glass_DoorL", "Door_L", "glass", { -0.7373, 1.4435, -0.2687 }, { 0.137, 0.337, 0.8273 } },
			{ "DoorR_Body", "Door_R", "hilux", { 0.8477, 1.1025, -0.2951 }, { 0.4453, 1.115, 0.9802 } },
			{ "Glass_DoorR", "Door_R", "glass", { 0.7373, 1.4435, -0.2687 }, { 0.137, 0.337, 0.8273 } },
			{ "DoorL2_Body", "Door_L2", "hilux", { -0.7517, 1.1025, 0.565 }, { 0.2533, 1.115, 0.6799 } },
			{ "Glass_DoorL2", "Door_L2", "glass", { -0.7373, 1.4435, 0.5543 }, { 0.137, 0.337, 0.5586 } },
			{ "DoorR2_Body", "Door_R2", "hilux", { 0.7517, 1.1025, 0.565 }, { 0.2533, 1.115, 0.6799 } },
			{ "Glass_DoorR2", "Door_R2", "glass", { 0.7373, 1.4435, 0.5543 }, { 0.137, 0.337, 0.5586 } },
		},
		hinges = { Door_L = { -0.8591, 1.06, -0.775 }, Door_R = { 0.8591, 1.06, -0.775 }, Door_L2 = { -0.8591, 1.06, 0.225 }, Door_R2 = { 0.8591, 1.06, 0.225 } },
	},
	police_mark2 = {
		parts = {
			{ "Body_Cab", "", "mark2", { 0.0007, 0.7462, 0.1276 }, { 1.7433, 1.1813, 4.7192 } },
			{ "Body_Gear", "", "kit", { 0, 0.8246, 0.1243 }, { 1.712, 1.3449, 4.7526 } },
			{ "Interior_Cabin", "", "kit", { 0.0023, 0.7425, 0.4058 }, { 1.6024, 1.1601, 2.9359 } },
			{ "SteeringWheel_t22", "", "kit", { 0.38, 0.8, -0.4415 }, { 0.393, 0.3644, 0.213 } },
			{ "EmergencyButton", "", "kit", { -0.065, 0.6937, -0.521 }, { 0.032, 0.025, 0.0171 } },
			{ "Glass_Front", "", "glass", { -0.0011, 1.097, -0.6052 }, { 1.4208, 0.3689, 0.7819 } },
			{ "Glass_Rear", "", "glass", { -0.0011, 1.1268, 1.4861 }, { 1.2672, 0.2722, 0.6946 } },
			{ "Beacon_BarL", "", "kit", { -0.363, 1.4442, 0.2 }, { 0.474, 0.1045, 0.27 } },
			{ "Beacon_BarR", "", "kit", { 0.363, 1.4442, 0.2 }, { 0.474, 0.1045, 0.27 } },
			{ "LampFx_HeadGlassL", "", "lamp", { -0.5637, 0.661, -1.9952 }, { 0.5297, 0.1156, 0.3155 } },
			{ "LampFx_HeadGlassR", "", "lamp", { 0.5637, 0.661, -1.9952 }, { 0.5297, 0.1156, 0.3155 } },
			{ "LampFx_TailL", "", "lensr", { -0.5691, 0.798, 2.3022 }, { 0.4602, 0.082, 0.2723 } },
			{ "LampFx_TurnRL", "", "amber", { -0.7552, 0.728, 2.3133 }, { 0.0875, 0.05, 0.1463 } },
			{ "LampFx_RevL", "", "lamp", { -0.5716, 0.728, 2.4124 }, { 0.2614, 0.05, 0.0537 } },
			{ "LampFx_TailR", "", "lensr", { 0.5691, 0.798, 2.3022 }, { 0.4602, 0.082, 0.2723 } },
			{ "LampFx_TurnRR", "", "amber", { 0.7552, 0.728, 2.3133 }, { 0.0875, 0.05, 0.1463 } },
			{ "LampFx_RevR", "", "lamp", { 0.5716, 0.728, 2.4124 }, { 0.2614, 0.05, 0.0537 } },
			{ "LampFx_HeadCoreL", "", "lamp", { -0.5018, 0.6575, -2.0571 }, { 0.3293, 0.088, 0.1239 } },
			{ "LampFx_TurnFL", "", "amber", { -0.7518, 0.664, -1.9093 }, { 0.0705, 0.072, 0.0992 } },
			{ "LampFx_HeadCoreR", "", "lamp", { 0.5018, 0.6575, -2.0571 }, { 0.3293, 0.088, 0.1239 } },
			{ "LampFx_TurnFR", "", "amber", { 0.7518, 0.664, -1.9093 }, { 0.0705, 0.072, 0.0992 } },
			{ "FL", "Wheels", "kit", { -0.768, 0.316, -1.365 }, { 0.205, 0.6285, 0.632 } },
			{ "FR", "Wheels", "kit", { 0.768, 0.316, -1.365 }, { 0.205, 0.6285, 0.632 } },
			{ "RL", "Wheels", "kit", { -0.768, 0.316, 1.365 }, { 0.205, 0.6285, 0.632 } },
			{ "RR", "Wheels", "kit", { 0.768, 0.316, 1.365 }, { 0.205, 0.6285, 0.632 } },
			{ "DoorL_Body", "Door_L", "mark2", { -0.7953, 0.6661, -0.2542 }, { 0.3224, 0.761, 1.1144 } },
			{ "Glass_DoorL", "Door_L", "glass", { -0.6735, 1.0897, -0.172 }, { 0.1823, 0.3683, 1.0158 } },
			{ "DoorR_Body", "Door_R", "mark2", { 0.7953, 0.6661, -0.2542 }, { 0.3224, 0.761, 1.1144 } },
			{ "Glass_DoorR", "Door_R", "glass", { 0.6735, 1.0897, -0.172 }, { 0.1823, 0.3683, 1.0158 } },
			{ "DoorL2_Body", "Door_L2", "mark2", { -0.7411, 0.7298, 0.7774 }, { 0.2592, 0.8962, 1.0267 } },
			{ "Glass_DoorL2", "Door_L2", "glass", { -0.6736, 1.1045, 0.7778 }, { 0.1808, 0.3461, 0.8698 } },
			{ "DoorR2_Body", "Door_R2", "mark2", { 0.7411, 0.7298, 0.7774 }, { 0.2592, 0.8962, 1.0267 } },
			{ "Glass_DoorR2", "Door_R2", "glass", { 0.6736, 1.1045, 0.7778 }, { 0.1808, 0.3461, 0.8698 } },
		},
		hinges = { Door_L = { -0.845, 0.62, -0.8 }, Door_R = { 0.845, 0.62, -0.8 }, Door_L2 = { -0.845, 0.62, 0.29 }, Door_R2 = { 0.845, 0.62, 0.29 } },
	},
	police_crown = {
		parts = {
			{ "Body_Cab", "", "crown", { 0, 0.825, 0.175 }, { 1.806, 1.274, 4.886 } },
			{ "Body_Gear", "", "kit", { 0, 0.909, 0.166 }, { 1.806, 1.428, 4.904 } },
			{ "Interior_Cabin", "", "kit", { 0, 0.819, 0.4185 }, { 1.56, 1.158, 2.723 } },
			{ "SteeringWheel_t25", "", "kit", { 0.38, 0.79, -0.3264 }, { 0.3956, 0.3593, 0.2211 } },
			{ "EmergencyButton", "", "kit", { -0.065, 0.7083, -0.4767 }, { 0.032, 0.0249, 0.0166 } },
			{ "Glass_Front", "", "glass", { 0, 1.1552, -0.5754 }, { 1.533, 0.408, 0.717 } },
			{ "Glass_Rear", "", "glass", { 0, 1.1914, 1.4169 }, { 1.4074, 0.3232, 0.5131 } },
			{ "Beacon_BarL", "", "kit", { -0.363, 1.5703, 0.32 }, { 0.474, 0.1045, 0.27 } },
			{ "Beacon_BarR", "", "kit", { 0.363, 1.5703, 0.32 }, { 0.474, 0.1045, 0.27 } },
			{ "LampFx_HeadGlassL", "", "lamp", { -0.6082, 0.693, -2.0212 }, { 0.5132, 0.2, 0.2946 } },
			{ "LampFx_HeadGlassR", "", "lamp", { 0.6082, 0.693, -2.0212 }, { 0.5132, 0.2, 0.2946 } },
			{ "LampFx_TailL", "", "lensr", { -0.5341, 0.8125, 2.3995 }, { 0.5802, 0.121, 0.2729 } },
			{ "LampFx_TurnRL", "", "amber", { -0.7421, 0.726, 2.3916 }, { 0.1651, 0.044, 0.1693 } },
			{ "LampFx_RevL", "", "lamp", { -0.4493, 0.726, 2.5077 }, { 0.4105, 0.044, 0.0692 } },
			{ "LampFx_HeadCoreL", "", "lamp", { -0.553, 0.6955, -2.0677 }, { 0.3152, 0.1404, 0.1195 } },
			{ "LampFx_TurnFL", "", "amber", { -0.781, 0.6975, -1.9342 }, { 0.076, 0.145, 0.0966 } },
			{ "LampFx_TailR", "", "lensr", { 0.5341, 0.8125, 2.3995 }, { 0.5802, 0.121, 0.2729 } },
			{ "LampFx_TurnRR", "", "amber", { 0.7421, 0.726, 2.3916 }, { 0.1651, 0.044, 0.1693 } },
			{ "LampFx_RevR", "", "lamp", { 0.4493, 0.726, 2.5077 }, { 0.4105, 0.044, 0.0692 } },
			{ "LampFx_HeadCoreR", "", "lamp", { 0.553, 0.6955, -2.0677 }, { 0.3152, 0.1404, 0.1195 } },
			{ "LampFx_TurnFR", "", "amber", { 0.781, 0.6975, -1.9342 }, { 0.076, 0.145, 0.0966 } },
			{ "FL", "Wheels", "kit", { -0.752, 0.322, -1.39 }, { 0.205, 0.6405, 0.644 } },
			{ "FR", "Wheels", "kit", { 0.752, 0.322, -1.39 }, { 0.205, 0.6405, 0.644 } },
			{ "RL", "Wheels", "kit", { -0.752, 0.322, 1.39 }, { 0.205, 0.6405, 0.644 } },
			{ "RR", "Wheels", "kit", { 0.752, 0.322, 1.39 }, { 0.205, 0.6405, 0.644 } },
			{ "DoorL_Body", "Door_L", "crown", { -0.809, 0.7954, -0.29 }, { 0.4822, 1.1207, 1.11 } },
			{ "Glass_DoorL", "Door_L", "glass", { -0.6997, 1.1549, -0.1952 }, { 0.1859, 0.3498, 0.8465 } },
			{ "DoorR_Body", "Door_R", "crown", { 0.809, 0.7954, -0.29 }, { 0.4822, 1.1207, 1.11 } },
			{ "Glass_DoorR", "Door_R", "glass", { 0.6997, 1.1549, -0.1952 }, { 0.1859, 0.3498, 0.8465 } },
			{ "DoorL2_Body", "Door_L2", "crown", { -0.7304, 0.7955, 0.8445 }, { 0.3252, 1.121, 1.0989 } },
			{ "Glass_DoorL2", "Door_L2", "glass", { -0.6996, 1.155, 0.8092 }, { 0.186, 0.35, 0.9544 } },
			{ "DoorR2_Body", "Door_R2", "crown", { 0.7304, 0.7955, 0.8445 }, { 0.3252, 1.121, 1.0989 } },
			{ "Glass_DoorR2", "Door_R2", "glass", { 0.6996, 1.155, 0.8092 }, { 0.186, 0.35, 0.9544 } },
		},
		hinges = { Door_L = { -0.872, 0.6, -0.845 }, Door_R = { 0.872, 0.6, -0.845 }, Door_L2 = { -0.872, 0.6, 0.295 }, Door_R2 = { 0.872, 0.6, 0.295 } },
	},
}
local LAMP = { lamp = C(255, 255, 255), amber = C(255, 150, 40), lensr = C(255, 30, 24) }
M.CARS = CARS

local function folder() return game:GetService("ReplicatedStorage"):FindFirstChild("CarModels") end
local function missing(id)
	local out, sets = {}, {}
	if GLB[id] == 0 then table.insert(out, "glb " .. id) end
	for _, r in CARS[id].parts do sets[r[3]] = true end
	for set, e in IDS do
		for k, v in e do if sets[set] and v == 0 then table.insert(out, set .. "_" .. k) end end
	end
	table.sort(out)
	return out
end
function M.look()
	local out = {}
	for _, id in { "police_hilux", "police_mark2", "police_crown" } do
		local m = missing(id)
		table.insert(out, id .. ": " .. (#m == 0 and "nothing missing" or "missing " .. table.concat(m, ", ")) .. (folder():FindFirstChild(id) and ", it is there" or ", not there yet"))
	end
	return table.concat(out, "\n")
end

-- how the uploaded model lies: its scale and its turn about the upright axis, so that every part lands on its place in the list
local function fit(rows, got)
	local n, a, b = 0, V(0, 0, 0), V(0, 0, 0)
	for _, r in rows do
		local d = got[r[1]]
		if d then n += 1 a += d.Position b += V(r[4][1], r[4][2], r[4][3]) end
	end
	a, b = a / n, b / n
	local sa, sb = 0, 0
	for _, r in rows do
		local d = got[r[1]]
		if d then sa += (d.Position - a).Magnitude ^ 2 sb += (V(r[4][1], r[4][2], r[4][3]) - b).Magnitude ^ 2 end
	end
	if sa < 1e-6 then return nil, 9, 0 end
	local k, best, bestErr = math.sqrt(sb / sa), nil, math.huge
	for _, turn in (M.turn and { M.turn } or { 0, 180 }) do
		local R, worst = CFrame.Angles(0, math.rad(turn), 0), 0
		for _, r in rows do
			local d = got[r[1]]
			if d then worst = math.max(worst, ((R * ((d.Position - a) * k)) + b - V(r[4][1], r[4][2], r[4][3])).Magnitude) end
		end
		if worst < bestErr then best, bestErr = turn, worst end
	end
	return best, bestErr, k
end

local function dress(p, r)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, true
	p.Material, p.Color, p.TextureID, p.Transparency, p.Reflectance = Enum.Material.SmoothPlastic, C(255, 255, 255), "", 0, 0
	p.RenderFidelity, p.CollisionFidelity, p.DoubleSided = Enum.RenderFidelity.Precise, Enum.CollisionFidelity.Box, false
	if r[1]:match("^Beacon_") then
		p.Color = r[1]:match("R$") and C(12, 22, 104) or C(96, 10, 10) -- (no picture: the game lights the part itself; left red, right blue)
	elseif r[1]:match("^LampFx_") then
		p.Material, p.Color, p.Transparency, p.CastShadow = Enum.Material.Neon, LAMP[r[3]] or LAMP.lamp, 0.9, false
	elseif r[3] == "glass" then
		p.Color, p.Transparency, p.CastShadow = C(28, 32, 36), 0.6, false
	else
		local set = IDS[r[3]]
		local s = Instance.new("SurfaceAppearance")
		s.ColorMap, s.NormalMap = "rbxassetid://" .. set.color, "rbxassetid://" .. set.normal
		s.RoughnessMap, s.MetalnessMap = "rbxassetid://" .. set.rough, "rbxassetid://" .. set.metal
		s.AlphaMode = Enum.AlphaMode.Opaque
		s.Parent = p
	end
end

local function hinge(name, at, parent)
	local h = Instance.new("Part")
	h.Name, h.Size, h.Transparency, h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.CastShadow = "Hinge", V(0.05, 0.05, 0.05), 1, true, false, false, false, false
	-- (its X axis is the pin: up on the right side, down on the left, so that + degrees opens outwards on both)
	local up = V(0, name:match("^Door_L") and -1 or 1, 0)
	h.CFrame = CFrame.fromMatrix(V(at[1], at[2], at[3]), up, up:Cross(V(0, 0, 1)) * -1, V(0, 0, 1))
	h:SetAttribute("Open", OPEN)
	h.Parent = parent
end

local function car(id)
	local miss = missing(id)
	if #miss > 0 then return id .. ": NOT built, missing " .. table.concat(miss, ", ") end
	if folder():FindFirstChild(id) or folder():FindFirstChild(id .. "@doors") then return id .. ": stands already (M.undo() first)" end
	local src = game:GetService("InsertService"):LoadAsset(GLB[id])
	local got, lost, rows = {}, {}, CARS[id].parts
	for _, d in src:GetDescendants() do if d:IsA("MeshPart") then got[d.Name] = d end end
	for _, r in rows do if not got[r[1]] then table.insert(lost, r[1]) end end
	local function no(why) src:Destroy() return id .. ": NOT built, " .. why end
	if #lost > 0 then return no("not in the model: " .. table.concat(lost, ", ")) end
	local turn, err, k = fit(rows, got)
	if not turn or err > 0.02 then return no(string.format("the parts do not lie as in the file (%.3f m off). Is it the right model?", err)) end
	local R, bad = CFrame.Angles(0, math.rad(turn), 0), {}
	local shut, open = Instance.new("Model"), Instance.new("Model")
	shut.Name, open.Name = id, id .. "@doors"
	open:SetAttribute("CarId", id)
	open:SetAttribute("Doors", true)
	local doors = Instance.new("Folder")
	doors.Name, doors.Parent = "Doors", open
	for _, mo in { shut, open } do
		mo:SetAttribute("WheelKit", 2)
		local w = Instance.new("Model")
		w.Name, w.Parent = "Wheels", mo
	end
	for name, at in CARS[id].hinges do
		local mo = Instance.new("Model")
		mo.Name, mo.Parent = name, doors
		hinge(name, at, mo)
	end
	for _, r in rows do
		local p = got[r[1]]
		for _, x in p:GetChildren() do x:Destroy() end
		local cf, size = R * p.CFrame.Rotation, p.Size * k
		-- its box must be the box of the list (a part that was squeezed or exchanged shows here)
		local a, b, c = cf.RightVector * size.X, cf.UpVector * size.Y, cf.LookVector * size.Z
		local box = V(math.abs(a.X) + math.abs(b.X) + math.abs(c.X), math.abs(a.Y) + math.abs(b.Y) + math.abs(c.Y), math.abs(a.Z) + math.abs(b.Z) + math.abs(c.Z))
		if (box - V(r[5][1], r[5][2], r[5][3])).Magnitude > 0.06 then table.insert(bad, r[1]) end
		p.Size = V(math.max(size.X, 0.001), math.max(size.Y, 0.001), math.max(size.Z, 0.001))
		p.CFrame = CFrame.new(r[4][1], r[4][2], r[4][3]) * cf
		dress(p, r)
		local copy = p:Clone()
		p.Parent = r[2] == "Wheels" and shut.Wheels or shut
		if doors:FindFirstChild(r[2]) then
			copy:SetAttribute("Door", (r[2]:gsub("^Door_", "")))
			copy.Parent = doors[r[2]]
		else
			copy.Parent = r[2] == "Wheels" and open.Wheels or open
		end
	end
	src:Destroy()
	shut.Parent, open.Parent = folder(), folder()
	for _, mo in { shut, open } do -- (they came out Default after the build: set again when they stand in the folder)
		for _, d in mo:GetDescendants() do
			if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box d.RenderFidelity = Enum.RenderFidelity.Precise end
		end
	end
	return string.format("%s: %d parts, the model came turned by %d and %.3f times as big%s", id, #rows, turn, 1 / k, #bad > 0 and ". LOOK AT THE SIZE OF " .. table.concat(bad, ", ") or "")
end
function M.build()
	return car("police_hilux") .. "\n" .. car("police_mark2") .. "\n" .. car("police_crown")
end

function M.check()
	local bad, n = {}, 0
	local function must(ok, words) if not ok then table.insert(bad, words) end end
	for id, e in CARS do
		if GLB[id] == 0 then continue end
		for _, name in { id, id .. "@doors" } do
			local mo = folder():FindFirstChild(name)
			must(mo, name .. " is not there")
			if not mo then continue end
			must(mo:GetAttribute("WheelKit") == 2, name .. " WheelKit")
			local at, count = {}, 0
			for _, d in mo:GetDescendants() do
				if d:IsA("MeshPart") then
					at[d.Name] = d
					count += 1
					must(d.Anchored and not d.CanCollide, name .. " " .. d.Name .. " collides")
					must(d.RenderFidelity == Enum.RenderFidelity.Precise and d.CollisionFidelity == Enum.CollisionFidelity.Box, name .. " " .. d.Name .. " fidelity")
				end
			end
			must(count == #e.parts, name .. " has " .. count .. " of " .. #e.parts .. " parts")
			for _, r in e.parts do
				local p = at[r[1]]
				if not p then table.insert(bad, name .. " lacks " .. r[1]) continue end
				n += 1
				must((p.Position - V(r[4][1], r[4][2], r[4][3])).Magnitude < 0.003, name .. " " .. r[1] .. " is not on its place")
				local s = p:FindFirstChildOfClass("SurfaceAppearance")
				if IDS[r[3]] and not r[1]:match("^Beacon_") then
					must(s and s.AlphaMode == Enum.AlphaMode.Opaque and s.ColorMap == "rbxassetid://" .. IDS[r[3]].color, name .. " " .. r[1] .. " picture")
				else
					must(not s, name .. " " .. r[1] .. " has a picture")
				end
			end
			local w = mo:FindFirstChild("Wheels")
			for _, c in { "FL", "FR", "RL", "RR" } do
				local p = w and w:FindFirstChild(c)
				must(p and p:IsA("MeshPart") and (p.Position.X < 0) == (c:sub(2) == "L") and (p.Position.Z < 0) == (c:sub(1, 1) == "F"), name .. " wheel " .. c)
			end
			local d = mo:FindFirstChild("Doors")
			must((d ~= nil) == (name ~= id), name .. " doors")
			if d then
				must(mo:GetAttribute("CarId") == id and mo:GetAttribute("Doors") == true, name .. " attributes")
				for _, m in d:GetChildren() do
					local h, p = m:FindFirstChild("Hinge"), m:FindFirstChild((m.Name:gsub("_", "") .. "_Body"))
					local was = h and p and h.CFrame:PointToObjectSpace(p.Position)
					local now = was and (h.CFrame * CFrame.Angles(math.rad(h:GetAttribute("Open") or 0), 0, 0)):PointToWorldSpace(was)
					must(now and math.abs(now.X) > math.abs(p.Position.X) + 0.15, name .. " " .. m.Name .. " does not open outwards")
				end
			end
		end
	end
	return #bad == 0 and (n > 0 and "FINE, " .. n .. " parts looked at" or "nothing built yet") or table.concat(bad, "\n")
end

local SHOW = "PoliceCars37Show"
function M.hide()
	local f = workspace:FindFirstChild(SHOW)
	if f then f:Destroy() end
	return "gone"
end
function M.show()
	M.hide()
	local f, x = Instance.new("Folder"), 0
	f.Name = SHOW
	for id in CARS do
		for _, name in { id, id .. "@doors" } do
			local mo = folder():FindFirstChild(name)
			if not mo then continue end
			local c = mo:Clone()
			for _, m in (c:FindFirstChild("Doors") and c.Doors:GetChildren() or {}) do
				local h = m.Hinge.CFrame
				local go = h * CFrame.Angles(math.rad(OPEN), 0, 0) * h:Inverse()
				for _, p in m:GetChildren() do if p:IsA("BasePart") then p.CFrame = go * p.CFrame end end
			end
			for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.CFrame = CFrame.new(x, 500, 0) * p.CFrame end end
			c.Parent = f
			x += 5
		end
	end
	f.Parent = workspace
	return "at 0, 500, 0 (1 metre = 1 stud here; the game makes them three times as big)"
end
function M.undo()
	M.hide()
	for id in CARS do
		for _, name in { id, id .. "@doors" } do
			local mo = folder():FindFirstChild(name)
			if mo then mo:Destroy() end
		end
	end
	return "out"
end
function M.done()
	M.hide()
	return M.check() .. "; nothing old was kept: M.undo() is the way back"
end
return M
