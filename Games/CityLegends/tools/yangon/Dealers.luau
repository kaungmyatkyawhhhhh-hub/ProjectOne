--!strict
--[[
	Dealers (Studio, Edit; 30 Nov 2026): Yangon's car showrooms, used-car centres and workshops at their real spots,
	looked from dated photos. Research: build/landmarks/dealers_research.md, photos build/landmarks/dealers/refs/.
	Owner (30 Nov): "Add green auto sales, SOUEAST Arr Mahn Thit (3) ... also find the dealerships or show rooms or
	workshop and add them too".

	local D = require(ServerStorage.ClaudeTools.Dealers:Clone())
	D.build()           -> Workspace.Yangon1to1.Landmarks.Dealers (one Model per place)
	D.build({ "green" })  only those ids
	D.undo()            the map's shells back from ServerStorage.Dealers_old

	Names: the dealer / company name as plain text (owner, 22 Nov: venues carry their real names). Car makers' names
	and logos are NOT shown: the game's cars carry made-up makers (Apex = Toyota, Horizon = Nissan, Orient = Kia,
	Bavarica Werkz = BMW, Dream-Build = BYD, Sompact = Suzuki), so a maker's showroom shows that made-up maker; makers
	with no made-up name get the dealer's name or a made-up one. Only CB Bank, Melia and Sedona may show a real brand.
	The real SOUEAST letters on Arr Mahn Thit (3) are left off for the same reason (the dealer name stays).

	Placement: the building's centre is the OSM outline centroid (or the Google pin), its front faces `bearing`
	(degrees from north, toward the road). If any of the footprint or forecourt stands on a carriageway box it is
	moved straight back, 2 studs at a time (the note says how far). Kit shells on the footprint go to storage.
]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local M = {}

local TEX = {
	panel = "rbxassetid://130772321357924", -- silver panels with slots
	tband = "rbxassetid://117824964815339", -- glass with a white band per floor
	teal = "rbxassetid://139727308894223", -- teal glass
}

-- w = width along the road (m), d = depth (m), h = height to the fascia top (studs), fc = forecourt depth (m)
-- style: "glass" (glass showroom under a fascia), "shed" (open car shed), "workshop" (roll-up bays), "tower" (glass storeys)
local PLACES = {
	{ id = "green", name = "GREEN AUTO CAR SALE CENTER", x = 30991, z = 28475, bearing = 27, w = 35, d = 20, h = 18, fc = 4, style = "shed",
		fascia = Color3.fromRGB(240, 240, 238), text = Color3.fromRGB(40, 140, 60), sub = "Green Auto Services Co., Ltd.", booth = Color3.fromRGB(60, 140, 70), trees = true,
		cars = { "Traffic_F_toyoka_lc300", "Traffic_E_toyoka_crown", "Traffic_F_toyoka_lc200", "Traffic_B_toyoka_alfard" }, src = "green_auto_1.jpg Jul 2023" },
	{ id = "soueast_amt", name = "ARR MAHN THIT (3)", x = 27440, z = 29733, bearing = 74, w = 17, d = 26, h = 30, fc = 12, style = "glass",
		fascia = Color3.fromRGB(200, 202, 204), text = Color3.fromRGB(26, 40, 96), band = Color3.fromRGB(220, 70, 40), bays = 4, flags = 4, flagCol = Color3.fromRGB(245, 245, 245), hut = true,
		cars = { "Traffic_A_suzaki_swift", "Traffic_E_toyoka_belta", "Traffic_A_probox", "Traffic_E_byt_seal", "Traffic_C_hiace" }, src = "soueast_amt_1.jpg Jan 2021" },
	{ id = "prestige", name = "Prestige Automobiles", x = 27323, z = 29397, bearing = 74, w = 37, d = 34, h = 24, fc = 10, style = "glass",
		fascia = Color3.fromRGB(246, 246, 244), text = Color3.fromRGB(60, 62, 66), canopy = true, pylon = { "BAVARICA WERKZ", Color3.fromRGB(246, 246, 244), Color3.fromRGB(30, 80, 160) },
		cars = { "Traffic_E_toyoka_crown", "Traffic_F_toyoka_lc300" }, src = "bmw_1.jpg Mar 2018, bmw_3.jpg Aug 2020" },
	{ id = "nissan", name = "HORIZON  Kamayut", x = 27665, z = 30456, bearing = 74, w = 43, d = 25, h = 26, fc = 10, style = "glass",
		fascia = Color3.fromRGB(150, 154, 158), text = Color3.fromRGB(200, 30, 40), service = true, src = "nissan_1-2.jpg Jun 2019" },
	{ id = "ttas", name = "TTAS CO., LTD", x = 35092, z = 30677, bearing = 90, w = 52, d = 44, h = 26, fc = 12, style = "glass",
		fascia = Color3.fromRGB(244, 244, 242), text = Color3.fromRGB(30, 60, 140), band = Color3.fromRGB(70, 120, 180), logo = { "APEX", Color3.fromRGB(210, 30, 40) }, service = true,
		cars = { "Traffic_E_toyoka_camri", "Traffic_F_toyoka_lc200", "Traffic_E_toyoka_crown", "Traffic_B_toyoka_alfard", "Traffic_F_toyoka_lc300" }, src = "toyota_ayesons_1.jpg Jun 2023" },
	{ id = "mingalar", name = "APEX MINGALAR", x = 23720, z = 25654, bearing = 45, w = 37, d = 26, h = 34, fc = 10, style = "tower", floors = 3,
		fascia = Color3.fromRGB(70, 72, 76), text = Color3.fromRGB(246, 246, 246), pylon = { "APEX MINGALAR", Color3.fromRGB(246, 246, 246), Color3.fromRGB(210, 30, 40) },
		cars = { "Traffic_E_toyoka_camri", "Traffic_F_toyoka_lc300" }, src = "toyota_mingalar_1.jpg Apr 2022" },
	{ id = "hanseong", skip = "no ground: the built map does not reach Insein Road at Z 16300 yet", name = "HANSEONG MOTORS", x = 24140, z = 16320, bearing = 70, w = 53, d = 32, h = 40, fc = 14, style = "tower", floors = 3,
		fascia = Color3.fromRGB(200, 204, 208), text = Color3.fromRGB(20, 60, 140), banner = { "SPECIAL PROMOTION", Color3.fromRGB(20, 80, 180) }, lot = true,
		cars = { "Traffic_A_suzaki_swift", "Traffic_E_toyoka_belta", "Traffic_E_byt_seal" }, src = "hyundai_1.jpg Sep 2025 (maker's name left off)" },
	{ id = "capital", skip = "no ground: the built map does not reach Insein Road at Z 16800 yet", name = "CAPITAL AUTOMOTIVE", x = 24676, z = 16837, bearing = 250, w = 108, d = 40, h = 22, fc = 10, style = "glass",
		fascia = Color3.fromRGB(170, 174, 178), text = Color3.fromRGB(40, 42, 46), pylon = { "SERVICE", Color3.fromRGB(30, 80, 160), Color3.new(1, 1, 1) }, flags = 6, flagCol = Color3.fromRGB(30, 80, 160), service = true,
		cars = { "Traffic_F_toyoka_lc200", "Traffic_E_toyoka_crown" }, src = "capital_auto_1-3.jpg 2017 (no newer photo)" },
	{ id = "orient", name = "SUPER SEVEN STARS", x = 30479, z = 16770, bearing = 90, w = 45, d = 40, h = 38, fc = 18, style = "tower", floors = 3, dark = true,
		fascia = Color3.fromRGB(20, 20, 22), text = Color3.new(1, 1, 1), logo = { "ORIENT", Color3.new(1, 1, 1) }, pylon = { "ORIENT", Color3.fromRGB(20, 20, 22), Color3.new(1, 1, 1) }, lawn = true,
		cars = { "Traffic_E_toyoka_camri" }, src = "kia_1-2.jpg Nov 2025" },
	{ id = "dreambuild", name = "DREAM-BUILD  PRIME AUTOMOTIVE", x = 30784, z = 16415, bearing = 270, w = 32, d = 25, h = 28, fc = 10, style = "glass",
		fascia = Color3.fromRGB(70, 56, 70), text = Color3.fromRGB(226, 226, 230), bays = 5,
		cars = { "Traffic_E_byt_seal", "Traffic_E_byt_seal" }, src = "byd_7mile_1.jpg Jul 2024" },
	{ id = "mmcm", name = "MMCM", x = 41947, z = 25353, bearing = 70, w = 70, d = 33, h = 28, fc = 10, style = "glass",
		fascia = Color3.fromRGB(26, 26, 28), text = Color3.new(1, 1, 1), pylon = { "MMCM", Color3.fromRGB(26, 26, 28), Color3.fromRGB(220, 40, 40) }, redStrip = true, service = true,
		cars = { "Traffic_F_toyoka_lc200", "Traffic_A_probox" }, src = "mitsubishi_1-2.jpg Nov 2020 / Jan 2021 (maker's name left off)" },
	{ id = "sompact", name = "SOMPACT  MYO MOTOR", x = 40327, z = 29351, bearing = 270, w = 25, d = 25, h = 26, fc = 6, style = "glass",
		fascia = Color3.fromRGB(236, 228, 210), text = Color3.fromRGB(30, 70, 170), pylon = { "SOMPACT", Color3.new(1, 1, 1), Color3.fromRGB(210, 30, 40) },
		cars = { "Traffic_A_suzaki_swift", "Traffic_A_suzaki_swift" }, src = "suzuki_myo_1.jpg (undated drone), May 2016" },
	{ id = "silverline", name = "SILVERLINE MOTORS", x = 36131, z = 30320, bearing = 270, w = 36, d = 27, h = 24, fc = 6, style = "glass",
		fascia = Color3.fromRGB(176, 178, 182), text = Color3.fromRGB(200, 40, 40), pylon = { "SILVERLINE", Color3.fromRGB(196, 198, 202), Color3.fromRGB(200, 40, 40) }, roof = Color3.fromRGB(120, 170, 210),
		cars = { "Traffic_E_toyoka_belta" }, src = "mg_1-2.jpg Feb 2023 (maker's name left off)" },
	{ id = "southstar", skip = "spot only known to ~30 m and every fit stood on a lane", name = "SOUTH STAR MOTORS", x = 40589, z = 22875, bearing = 90, w = 30, d = 22, h = 22, fc = 6, style = "glass",
		fascia = Color3.fromRGB(244, 244, 242), text = Color3.fromRGB(200, 40, 40), service = true,
		cars = { "Traffic_A_probox" }, src = "soueast_sok_1.jpg Aug 2020 (spot within ~30 m; maker's name left off)" },
	{ id = "jpm", name = "JPM CAR SALES CENTER", x = 35319, z = 29001, bearing = 200, w = 28, d = 19, h = 17, fc = 3, style = "shed",
		fascia = Color3.fromRGB(240, 240, 238), text = Color3.fromRGB(30, 120, 60), net = true,
		cars = { "Traffic_E_toyoka_crown", "Traffic_F_toyoka_lc200", "Traffic_E_toyoka_camri" }, src = "jpm_1-2.jpg 2019" },
	{ id = "jy", name = "JY's AUTO REPAIR", x = 41556, z = 24870, bearing = 250, w = 20, d = 35, h = 18, fc = 6, style = "workshop",
		fascia = Color3.fromRGB(240, 200, 40), text = Color3.fromRGB(20, 20, 22), sub = "Car Services & Body Paint Works", src = "jy_auto_1-2.jpg Oct 2025 / Jan 2023 (oil brands left off)" },
	{ id = "apexauto", name = "APEX AUTO SERVICE", x = 47838, z = 25071, bearing = 270, w = 44, d = 35, h = 24, fc = 6, style = "workshop",
		fascia = Color3.fromRGB(150, 210, 180), text = Color3.fromRGB(200, 30, 40), src = "apex_auto_1.jpg Oct 2017" },
	-- second pass (30 Nov, dealers_research.md nos. 18-30); LAKESIDE MOTORS is a made-up name (no dealer name found
	-- for the Chery showroom in the old Audi building); CDS EV SHOWROOM comes from the Google listing (no sign photographed)
	{ id = "tawwin", skip = "Z 10342 is north of the built map (the ground found there is at y 4, not the city)", name = "APEX TAW WIN", x = 27143, z = 10342, bearing = 347, w = 28, d = 23, h = 30, fc = 8, style = "glass", fascia = Color3.fromRGB(60, 60, 72), text = Color3.fromRGB(245, 245, 245), cars = { "Traffic_E_toyoka_camri", "Traffic_F_toyoka_lc200", "Traffic_E_toyoka_crown" }, src = "toyota_tawwin_1.jpg Nov 2020, toyota_tawwin_2.jpg Jan 2026" },
	{ id = "prime9", name = "PRIME AUTOMOTIVE", x = 29347, z = 10466, bearing = 258, w = 40, d = 20, h = 26, fc = 6, style = "glass", fascia = Color3.fromRGB(190, 194, 197), text = Color3.fromRGB(255, 255, 255), cars = { "Traffic_E_byt_seal", "Traffic_A_suzaki_swift" }, src = "wuling_prime9_1.jpg Jan 2025" },
	{ id = "lakeside", name = "LAKESIDE MOTORS", x = 28145, z = 23855, bearing = 100, w = 26, d = 40, h = 27, fc = 13, style = "glass", fascia = Color3.fromRGB(50, 52, 58), text = Color3.fromRGB(205, 35, 45), cars = { "Traffic_E_byt_seal", "Traffic_E_byt_seal" }, src = "chery_myanmar_1.jpg Dec 2025" },
	{ id = "essential", name = "DREAM-BUILD  ESSENTIAL MOTORS", x = 30436, z = 17254, bearing = 100, w = 19, d = 22, h = 30, fc = 11, style = "glass", fascia = Color3.fromRGB(56, 64, 76), text = Color3.fromRGB(210, 214, 220), cars = { "Traffic_E_byt_seal", "Traffic_E_byt_seal" }, src = "byd_essential_1.jpg May 2024" },
	{ id = "udm_parami", name = "UNITED DIAMOND MOTOR", x = 38544, z = 19217, bearing = 70, w = 17, d = 23, h = 30, fc = 8, style = "glass", fascia = Color3.fromRGB(238, 238, 236), text = Color3.fromRGB(105, 105, 110), logo = { "HORIZON", Color3.fromRGB(200, 30, 40) }, cars = { "Traffic_E_toyoka_belta", "Traffic_A_probox" }, src = "udm_parami_1.jpg May 2020" },
	{ id = "udm_univ", name = "UNITED DIAMOND MOTOR", x = 33678, z = 28667, bearing = 37, w = 14, d = 16, h = 17, fc = 10, style = "glass", fascia = Color3.fromRGB(226, 228, 230), text = Color3.fromRGB(105, 105, 110), logo = { "HORIZON", Color3.fromRGB(200, 30, 40) }, cars = { "Traffic_E_toyoka_belta" }, src = "udm_univ_1.jpg Dec 2021 (site not certain)" },
	{ id = "icon", name = "ICON AUTOCAR", x = 40432, z = 29691, bearing = 265, w = 18, d = 38, h = 18, fc = 15, style = "workshop", fascia = Color3.fromRGB(40, 95, 200), text = Color3.fromRGB(255, 255, 255), cars = { "Traffic_A_probox", "Traffic_E_toyoka_belta" }, src = "icon_autocar_1.jpg Nov 2018 (oil brand left off)" },
	{ id = "inspire", name = "INSPIRE AUTO", x = 35204, z = 33450, bearing = 280, w = 19, d = 20, h = 24, fc = 8, style = "glass", fascia = Color3.fromRGB(70, 52, 40), text = Color3.fromRGB(245, 245, 245), cars = { "Traffic_E_toyoka_belta" }, src = "geely_inspire_1.jpg Dec 2025" },
	{ id = "im_s7s", name = "SUPER SEVEN STARS", x = 32709, z = 13924, bearing = 10, w = 33, d = 40, h = 39, fc = 7, style = "tower", floors = 3, fascia = Color3.fromRGB(30, 45, 70), text = Color3.fromRGB(240, 242, 245), cars = { "Traffic_E_byt_seal", "Traffic_E_toyoka_camri" }, src = "im_s7s_1.jpg Nov 2025" },
	{ id = "union", name = "UNION GROUP", x = 42271, z = 25849, bearing = 70, w = 25, d = 25, h = 20, fc = 3, style = "glass", fascia = Color3.fromRGB(22, 30, 42), text = Color3.fromRGB(245, 245, 245), cars = { "Traffic_E_byt_seal", "Traffic_E_toyoka_belta" }, src = "chery_union_1.jpg Aug 2025" },
	{ id = "cds", name = "CDS EV SHOWROOM", x = 24020, z = 25781, bearing = 250, w = 24, d = 26, h = 26, fc = 10, style = "glass", fascia = Color3.fromRGB(40, 55, 85), text = Color3.fromRGB(245, 245, 245), cars = { "Traffic_E_byt_seal", "Traffic_E_byt_seal" }, src = "cds_maxus_1.jpg Jan 2023 (no sign photographed)" },
	{ id = "innogen", name = "INNOGEN", x = 38068, z = 26328, bearing = 170, w = 33, d = 30, h = 30, fc = 10, style = "glass", fascia = Color3.fromRGB(52, 54, 58), text = Color3.fromRGB(250, 250, 250), service = true, cars = { "Traffic_A_suzaki_swift", "Traffic_E_byt_seal" }, src = "innogen_wuling_1.jpg Aug 2024" },
	{ id = "s1717", name = "1717 CAR SALES CENTRE", x = 47345, z = 26148, bearing = 314, w = 25, d = 30, h = 24, fc = 12, style = "glass", fascia = Color3.fromRGB(215, 30, 45), text = Color3.fromRGB(255, 255, 255), cars = { "Traffic_E_toyoka_crown", "Traffic_F_toyoka_lc200", "Traffic_B_toyoka_alfard" }, src = "s1717_1.jpg Aug 2021" },
}

local SOLID = { CanCollide = true, CanQuery = true, CanTouch = false, CastShadow = true }

local function pathOf(inst: Instance): string
	local t = {}
	local x: Instance? = inst
	while x and x ~= game do
		table.insert(t, 1, x.Name)
		x = x.Parent
	end
	return table.concat(t, ".")
end

function M.undo(ids: { string }?): string
	local lm = workspace.Yangon1to1.Landmarks
	local root = lm:FindFirstChild("Dealers")
	local store = ServerStorage:FindFirstChild("Dealers_old")
	local n = 0
	for _, p in PLACES do
		if not ids or table.find(ids, p.id) then
			local m = root and root:FindFirstChild(p.id)
			if m then
				m:Destroy()
			end
			local sub = store and store:FindFirstChild(p.id)
			if sub then
				for _, d in sub:GetChildren() do
					local path = d:GetAttribute("OrigParent")
					if typeof(path) == "string" then
						local cur: Instance = game
						local ok = true
						for _, seg in string.split(path, ".") do
							local nxt = cur:FindFirstChild(seg)
							if not nxt then
								ok = false
								break
							end
							cur = nxt
						end
						if ok then
							d.Parent = cur
							n += 1
						end
					end
				end
				sub:Destroy()
			end
			local ko = ReplicatedStorage:FindFirstChild("YgnKit") and ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
			local b = ko and ko:FindFirstChild("dealer_" .. p.id)
			if b then
				b:Destroy()
			end
		end
	end
	return n .. " shells back"
end

function M.build(ids: { string }?): string
	M.undo(ids)
	local L = require(ServerStorage.ClaudeTools.LandmarkLook:Clone()) :: any
	local Y = workspace.Yangon1to1
	local root = Y.Landmarks:FindFirstChild("Dealers")
	if not root then
		root = Instance.new("Model")
		root.Name = "Dealers"
		root:SetAttribute("Source", "tools/yangon/Dealers.luau")
		root.Parent = Y.Landmarks
	end
	local store = ServerStorage:FindFirstChild("Dealers_old") or Instance.new("Folder")
	store.Name = "Dealers_old"
	store.Parent = ServerStorage

	local rf = {}
	for _, c in Y.Roads:GetChildren() do
		if c.Name == "Collide" or string.sub(c.Name, 1, 10) == "CollideFix" then
			table.insert(rf, c)
		end
	end
	local roadRp = RaycastParams.new()
	roadRp.FilterType = Enum.RaycastFilterType.Include
	roadRp.FilterDescendantsInstances = rf
	local function onRoad(x: number, z: number): boolean
		local r = workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -500, 0), roadRp)
		return r ~= nil and r.Instance:GetAttribute("RoadBox") == "R"
	end

	local notes = {}
	for _, P in PLACES do
		if P.skip and not (ids and table.find(ids, P.id)) then
			table.insert(notes, P.id .. ": skipped (" .. P.skip .. ")")
		elseif not ids or table.find(ids, P.id) then
			local m = Instance.new("Model")
			m.Name = P.id
			m:SetAttribute("Name", P.name)
			m:SetAttribute("Photo", P.src)
			local b = math.rad(P.bearing)
			local f = Vector3.new(math.sin(b), 0, -math.cos(b)) -- front (toward the road)
			local r = Vector3.new(-f.Z, 0, f.X) -- right along the front as seen from the road... (left of f)
			local W, Dp, FC = P.w * 3, P.d * 3, P.fc * 3
			local c = Vector3.new(P.x, 0, P.z)
			-- fit: the map's roads are drawn wider than the real streets (shallow blocks), so the footprint is moved back
			-- and sideways, then shrunk in steps, until neither it nor its forecourt stands on a carriageway box
			local function overlap(cc: Vector3, w: number, d: number, fc: number): number
				local n = 0
				for i = -3, 3 do
					for _, t in { -d / 2, -d / 4, 0, d / 4, d / 2, d / 2 + fc * 0.5, d / 2 + fc } do
						local p = cc + r * (i / 6 * w) + f * t
						if onRoad(p.X, p.Z) then
							n += 1
						end
					end
				end
				return n
			end
			local best: { any }? = nil
			local back, lat, scale = 0, 0, 1
			for _, k in { 1, 0.85, 0.7, 0.55 } do
				local w, d, fc = W * k, Dp * k, math.max(6, FC * k)
				for bk = 0, 60, 3 do
					for _, lt in { 0, -6, 6, -12, 12, -18, 18, -24, 24 } do
						local cc = c - f * bk + r * lt
						local n = overlap(cc, w, d, fc)
						if not best or n < best[1] then
							best = { n, cc, w, d, fc, bk, lt, k }
						end
						if n == 0 then
							break
						end
					end
					if best and best[1] == 0 then
						break
					end
				end
				if best and best[1] == 0 then
					break
				end
			end
			local fit = best :: { any }
			c, W, Dp, FC, back, lat, scale = fit[2], fit[3], fit[4], fit[5], fit[6], fit[7], fit[8]
			local lanePts = fit[1]
			-- ground: under the building itself (shells and landmarks ignored); the road in front only when it is
			-- within 4 studs of that (a flyover deck in front must not lift the building)
			local ignore = { Y.Buildings, Y.Landmarks }
			local g1 = L.groundY(c.X + f.X * (Dp / 2 + FC + 4), c.Z + f.Z * (Dp / 2 + FC + 4), 300, ignore)
			local g2 = L.groundY(c.X, c.Z, 300, ignore)
			if not g1 and not g2 then
				-- no ground at all: the built map does not reach this spot yet
				m:Destroy()
				table.insert(notes, P.id .. ": skipped (no ground here: outside the built map)")
				continue
			end
			local G = g2 or g1 or 50
			if g1 and g2 and math.abs(g1 - g2) < 4 then
				G = g1
			end
			-- the lot's own terrain must not show through the floor or the forecourt: sit on the highest terrain
			-- under them (a small kerb step to the road is fine)
			local trp = RaycastParams.new()
			trp.FilterType = Enum.RaycastFilterType.Include
			trp.FilterDescendantsInstances = { workspace.Terrain }
			for i = -2, 2 do
				for _, t in { -Dp / 2, 0, Dp / 2, Dp / 2 + FC * 0.5, Dp / 2 + FC - 1 } do
					local p = c + r * (i / 4 * W * 0.95) + f * t
					local tr = workspace:Raycast(Vector3.new(p.X, G + 30, p.Z), Vector3.new(0, -40, 0), trp)
					if tr and tr.Position.Y > G and tr.Position.Y < G + 6 then
						G = tr.Position.Y
					end
				end
			end
			-- the map's shells on the footprint go to storage; the client kit is kept out
			local sub = store:FindFirstChild(P.id) or Instance.new("Folder")
			sub.Name = P.id
			sub.Parent = store
			local cf0 = CFrame.lookAt(c + Vector3.new(0, G, 0), c + Vector3.new(0, G, 0) + f)
			local size = Vector3.new(W + 8, 200, Dp + FC * 2 + 8)
			local moved = 0
			for _, d in Y.Buildings.Shell:GetDescendants() do
				if d:IsA("BasePart") then
					local lp = cf0:PointToObjectSpace(d.Position)
					if math.abs(lp.X) < size.X / 2 and math.abs(lp.Z) < size.Z / 2 then
						d:SetAttribute("OrigParent", pathOf(d.Parent :: Instance))
						d.Parent = sub
						moved += 1
					end
				end
			end
			local ko = ReplicatedStorage:FindFirstChild("YgnKit") and ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
			if ko then
				local kb = Instance.new("Part")
				kb.Name = "dealer_" .. P.id
				kb.Anchored, kb.CanCollide, kb.CanQuery, kb.CanTouch = true, false, false, false
				kb.Transparency = 1
				kb.Size = Vector3.new(size.X, 400, size.Z)
				kb.CFrame = cf0 + Vector3.new(0, 200, 0)
				kb.Parent = ko
			end
			-- local frame: x along the front (right as seen FROM the road is -x), z toward the back (+z = away from road)
			local base = CFrame.lookAt(c + Vector3.new(0, G, 0), c + Vector3.new(0, G, 0) + f) -- looks at the road: local -z = road side, Front faces = road
			local function at(x: number, y: number, z: number): CFrame
				return base * CFrame.new(x, y, z)
			end
			local function bx(nm: string, x: number, y: number, z: number, sx: number, sy: number, sz: number, col: Color3, mat: Enum.Material?, props: any?): BasePart
				return L.part(m, nm, Vector3.new(sx, sy, sz), at(x, y, z), col, mat, props or L.deco())
			end
			local H = P.h
			local front = -Dp / 2 -- z of the front wall (the road side)
			-- floor slab, forecourt
			bx("Floor", 0, -1.5, 0, W, 5, Dp, Color3.fromRGB(226, 226, 222), Enum.Material.SmoothPlastic, SOLID)
			bx("Forecourt", 0, -1.8, front - FC / 2, W, 4.4, FC, Color3.fromRGB(150, 150, 146), Enum.Material.Concrete, L.deco({ CanCollide = true, CanQuery = true }))
			-- side and back walls: silver panels (tile), solid
			local sideCol = if P.dark then Color3.fromRGB(30, 30, 32) else Color3.fromRGB(206, 208, 210)
			for _, sx in { -W / 2, W / 2 } do
				local w = bx("Side", sx, H / 2, 0, 1.2, H, Dp, sideCol, Enum.Material.SmoothPlastic, SOLID)
				if not P.dark then
					L.tex(w, TEX.panel, 30, 26, { Enum.NormalId.Left, Enum.NormalId.Right }, nil, false)
				end
			end
			local backW = bx("Back", 0, H / 2, Dp / 2, W, H, 1.2, sideCol, Enum.Material.SmoothPlastic, SOLID)
			if not P.dark then
				L.tex(backW, TEX.panel, 30, 26, { Enum.NormalId.Front, Enum.NormalId.Back }, nil, false)
			end
			bx("Roof", 0, H + 0.5, 0, W + 1, 1, Dp + 1, P.roof or Color3.fromRGB(150, 154, 158), Enum.Material.Metal, SOLID)
			local fasciaH = if P.style == "shed" then 6.5 elseif P.style == "workshop" then 6 else math.max(7, H * 0.32)
			local fascia = bx("Fascia", 0, H - fasciaH / 2, front - 0.8, W + 1.4, fasciaH, 1.4, P.fascia, Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
			-- the name on the fascia (plain text), a smaller second line where the real sign has one
			local signH = fasciaH * (if P.sub then 0.6 else 0.72)
			local sp = L.part(m, "Sign", Vector3.new(W * 0.86, signH, 0.2), fascia.CFrame * CFrame.new(0, if P.sub then fasciaH * 0.14 else 0, -0.8), P.fascia, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
			L.text(sp, Enum.NormalId.Front, P.name, P.text, math.min(24, 96 / signH), Enum.Font.GothamBlack, 0.2)
			if P.sub then
				local s2 = L.part(m, "SubSign", Vector3.new(W * 0.7, fasciaH * 0.24, 0.2), fascia.CFrame * CFrame.new(0, -fasciaH * 0.32, -0.8), P.fascia, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
				L.text(s2, Enum.NormalId.Front, P.sub, P.text, 24, Enum.Font.GothamBold, 0.2)
			end
			if P.band then
				bx("Band", 0, H - fasciaH - 0.7, front - 0.9, W + 1.4, 1.4, 1.2, P.band, Enum.Material.SmoothPlastic)
			end
			if P.logo then
				local lg = L.part(m, "Logo", Vector3.new(fasciaH * 1.8, fasciaH * 0.8, 0.3), fascia.CFrame * CFrame.new(-(W / 2 - fasciaH * 1.1), 0, -0.9), P.logo[2], Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
				L.text(lg, Enum.NormalId.Front, P.logo[1], P.logo[2], math.min(24, 96 / (fasciaH * 0.8)), Enum.Font.GothamBlack, 0.2)
			end
			if P.redStrip then
				local st = bx("RedStrip", W / 2 - 1, H / 2, front - 1, 1, H, 1, Color3.fromRGB(220, 30, 30), Enum.Material.SmoothPlastic)
				CollectionService:AddTag(st, "LampGlow")
			end
			-- the front below the fascia
			local openH = H - fasciaH - (if P.band then 1.4 else 0)
			if P.style == "glass" or P.style == "tower" then
				if P.style == "tower" then
					-- glass storeys right up to the fascia: the glass tile with a white band per floor
					local gw = bx("GlassFront", 0, openH / 2 + 0.5, front - 0.2, W, openH, 0.6, if P.dark then Color3.fromRGB(26, 30, 34) else Color3.fromRGB(70, 110, 126), Enum.Material.Glass, L.deco({ Transparency = 0.15, CanCollide = true, CanQuery = true }))
					L.tex(gw, TEX.tband, 30, openH / (P.floors or 3) * 2, { Enum.NormalId.Front }, if P.dark then Color3.fromRGB(70, 74, 80) else nil, true)
				else
					bx("GlassFront", 0, openH / 2 + 0.5, front - 0.2, W, openH, 0.4, Color3.fromRGB(80, 104, 112), Enum.Material.Glass, L.deco({ Transparency = 0.35, CanCollide = true, CanQuery = true }))
				end
				local bays = P.bays or math.max(3, math.floor(W / 16))
				for k = 0, bays do
					local x = -W / 2 + W * k / bays
					bx("Column", x, openH / 2 + 0.5, front - 0.6, 1.4, openH, 1.4, P.fascia, Enum.Material.SmoothPlastic, SOLID)
				end
				if P.canopy then
					bx("Canopy", 0, openH + 0.3, front - 6, W, 0.8, 12, Color3.fromRGB(248, 248, 246), Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
					for _, x in { -W / 2 + 3, -W / 6, W / 6, W / 2 - 3 } do
						L.cyl(m, "CanopyColumn", (at(x, 0, front - 11)).Position.X, (at(x, 0, front - 11)).Position.Z, G, G + openH, 1.2, Color3.fromRGB(246, 246, 244), Enum.Material.SmoothPlastic, SOLID)
					end
				end
				if P.banner then
					local bn = bx("Banner", -W / 4, openH * 0.35, front - 0.7, W * 0.4, openH * 0.22, 0.2, P.banner[2], Enum.Material.SmoothPlastic)
					L.text(bn, Enum.NormalId.Front, P.banner[1], Color3.new(1, 1, 1), math.min(24, 96 / (openH * 0.22)), Enum.Font.GothamBlack, 0.3)
				end
				-- cars on show inside, lit
				local cars = P.cars or {}
				for k = 1, math.min(2, #cars) do
					L.car(m, cars[k], (at(-W / 4 + (k - 1) * W / 2, 1, front + Dp * 0.3)).Position, P.bearing + 90)
				end
				local lamp = bx("ShowLight", 0, openH - 1, 0, 2, 0.4, 2, Color3.fromRGB(255, 250, 240), Enum.Material.SmoothPlastic)
				L.lamp(lamp, 40, 0.6, Color3.fromRGB(255, 244, 226))
				CollectionService:AddTag(lamp, "LampGlow")
			elseif P.style == "shed" then
				-- open front: steel posts, a dark underside, cars parked nose-out inside
				for k = 0, 4 do
					local x = -W / 2 + W * k / 4
					bx("Post", x, openH / 2 + 0.5, front + 0.5, 1, openH, 1, Color3.fromRGB(200, 202, 204), Enum.Material.Metal, SOLID)
				end
				bx("Underside", 0, openH + 0.2, 0, W - 1, 0.4, Dp - 1, Color3.fromRGB(46, 48, 52), Enum.Material.Metal)
				local cars = P.cars or {}
				for k, nm in cars do
					local x = -W / 2 + W * (k - 0.5) / #cars
					L.car(m, nm, (at(x, 1, front + 14)).Position, P.bearing + 180)
				end
				if P.net then
					bx("ShadeNet", 0, H - 1, front - FC / 2 - 6, W, 0.2, FC + 12, Color3.fromRGB(40, 110, 60), Enum.Material.Fabric, L.deco({ Transparency = 0.25 }))
				end
			else -- workshop: roll-up bays, one open with a car on a lift
				local bays = math.max(2, math.floor(W / 20))
				for k = 1, bays do
					local x = -W / 2 + W * (k - 0.5) / bays
					local bw = W / bays - 3
					if k == 1 then
						bx("OpenBay", x, openH / 2 + 0.5, front + 0.6, bw, openH, 0.2, Color3.fromRGB(28, 28, 30), Enum.Material.SmoothPlastic)
						bx("LiftPost", x - bw / 2 + 1.5, 6, front + 10, 0.8, 11, 0.8, Color3.fromRGB(200, 40, 40), Enum.Material.Metal)
						bx("LiftPost", x + bw / 2 - 1.5, 6, front + 10, 0.8, 11, 0.8, Color3.fromRGB(200, 40, 40), Enum.Material.Metal)
					else
						local door = bx("RollDoor", x, openH / 2 + 0.5, front - 0.1, bw, openH, 0.4, Color3.fromRGB(176, 180, 184), Enum.Material.DiamondPlate, SOLID)
						door:SetAttribute("Bay", k)
					end
					if k < bays then
						bx("Pier", x + W / bays / 2, openH / 2 + 0.5, front - 0.3, 3, openH, 1.2, P.fascia, Enum.Material.SmoothPlastic, SOLID)
					end
				end
			end
			-- forecourt cars, flags, pylon, hut, booth, trees
			local fcars = P.cars or {}
			if P.style ~= "shed" then
				for k = 3, #fcars do
					local x = -W / 2 + W * (k - 2.5) / math.max(1, #fcars - 2)
					local p = at(x, 0.4, front - FC * 0.55).Position
					if not onRoad(p.X, p.Z) then
						L.car(m, fcars[k], p, P.bearing + 180)
					end
				end
			end
			for k = 1, P.flags or 0 do
				local p = at(-W / 2 + W * (k - 0.5) / P.flags, 0, front - FC + 3).Position
				if not onRoad(p.X, p.Z) then
					L.cyl(m, "FlagPole", p.X, p.Z, G, G + 16, 0.25, Color3.fromRGB(220, 220, 222), Enum.Material.Metal)
					L.part(m, "Flag", Vector3.new(0.15, 8, 2.6), CFrame.new(p.X, G + 11, p.Z) * CFrame.new(0, 0, 1.4), P.flagCol or Color3.new(1, 1, 1), Enum.Material.Fabric, L.deco())
				end
			end
			if P.pylon then
				local p = at(W / 2 + 4, 0, front - FC + 4).Position
				if onRoad(p.X, p.Z) then
					p = at(W / 2 - 3, 0, front - 2).Position
				end
				local py = L.part(m, "Pylon", Vector3.new(5, 26, 2), CFrame.lookAt(Vector3.new(p.X, G + 13, p.Z), Vector3.new(p.X + f.X, G + 13, p.Z + f.Z)), P.pylon[2], Enum.Material.SmoothPlastic, SOLID)
				local pl = L.part(m, "PylonSign", Vector3.new(4.4, 20, 0.2), py.CFrame * CFrame.new(0, 1, -1.1), P.pylon[2], Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
				local g = Instance.new("SurfaceGui")
				g.Face = Enum.NormalId.Front
				g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				g.PixelsPerStud = 10
				g.LightInfluence = 0.2
				g.MaxDistance = 800
				g.Parent = pl
				local t = Instance.new("TextLabel")
				t.Size = UDim2.fromScale(1, 1)
				t.BackgroundTransparency = 1
				t.TextColor3 = P.pylon[3]
				t.Font = Enum.Font.GothamBlack
				t.TextScaled = true
				t.TextWrapped = true
				t.Text = string.gsub(P.pylon[1], " ", "\n")
				t.Parent = g
			end
			if P.hut then
				local p = at(-W / 2 - 5, 0, front - 4)
				L.part(m, "GuardHut", Vector3.new(6, 8, 6), p * CFrame.new(0, 4, 0), Color3.fromRGB(240, 240, 238), Enum.Material.SmoothPlastic, SOLID)
				L.part(m, "HutRoof", Vector3.new(7, 0.6, 7), p * CFrame.new(0, 8.3, 0), Color3.fromRGB(150, 150, 152), Enum.Material.Metal, L.deco())
			end
			if P.booth then
				local p = at(-W / 2 + 4, 0, front - 2)
				L.part(m, "Booth", Vector3.new(6, 7, 6), p * CFrame.new(0, 3.5, 0), Color3.fromRGB(236, 236, 234), Enum.Material.SmoothPlastic, SOLID)
				L.pyramid(m, "BoothRoof", p.Position.X, G + 7, p.Position.Z, P.bearing, 7.4, 7.4, 2.4, P.booth, Enum.Material.Metal)
			end
			if P.lawn then
				bx("Lawn", 0, 0.35, front - FC * 0.6, W * 0.8, 0.5, FC * 0.5, Color3.fromRGB(80, 130, 60), Enum.Material.Grass)
			end
			if P.trees then
				local kit = ServerStorage:FindFirstChild("GreenEdgeKit")
				for _, x in { -W / 2 - 6, W / 2 + 6 } do
					local p = at(x, 0, front + 2).Position
					if not onRoad(p.X, p.Z) then
						L.green(m, kit, "BANKTREE", Vector3.new(p.X, G, p.Z), x * 7, 0.9)
					end
				end
			end
			if P.service then
				-- the service shed behind (lower, grey metal), a "Service" sign over its door
				local sh = bx("ServiceShed", 0, (H * 0.75) / 2, Dp / 2 + 24, W * 0.8, H * 0.75, 46, Color3.fromRGB(176, 180, 184), Enum.Material.Metal, SOLID)
				sh:SetAttribute("Note", "service")
				local ss = bx("ServiceSign", W / 2 - 6, 9, front - 2, 10, 2.6, 0.3, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
				bx("ServicePost", W / 2 - 6, 3.9, front - 1.8, 0.4, 7.6, 0.4, Color3.fromRGB(200, 200, 202), Enum.Material.Metal)
				L.text(ss, Enum.NormalId.Front, "Service", Color3.fromRGB(30, 30, 34), 24, Enum.Font.GothamBold, 0.2)
			end
			m.Parent = root
			m:SetAttribute("Fit", string.format("back %d, side %d, scale %.2f, lane points left %d", back, lat, scale, lanePts))
			table.insert(notes, string.format("%s: back %d side %d scale %.2f lanes %d, ground %.1f, %d shells stored", P.id, back, lat, scale, lanePts, G, moved))
			task.wait()
		end
	end
	return string.format("Dealers built: %d parts\n%s", L.count(), table.concat(notes, "\n"))
end

return M
