--!nonstrict
--[[ CityHall30 (Edit; 31 Dec 2026). Puts the new Yangon City Hall (tools/yangon/city/cityhall30.py) in as Landmarks.CityHall30
	and moves the old one to ServerStorage.CityHallOld30 (nothing is deleted).
	W = loadstring(text)()  W.go(newModelId)      back: W.undo()
	First upload the pictures of build/famous30/cityhall/tex and fill in PIC: go() stops while one is still 0. ]]
local CS, IS, SS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage")
local V, C = Vector3.new, Color3.fromRGB
local M = {}
local PIC = { -- the model: 132407241510553
	plaster = 106055584341526, plasterN = 121837270087939, plasterR = 134458342894359, orn = 139718010576333, ornN = 132625277922815, pan = 108504401664374, panN = 121184575793400, crest = 108623925211462, crestN = 94146583292727, roof = 110619004781359, roofN = 103983410950882, scale = 95514591030967, scaleN = 77687129546271, win = 76047407176586, winR = 81259859222699, lit = 100291094557940, litE = 138314659439518, rail = 130928201614949,
}
-- the middle and the size of every mesh (build/famous30/cityhall/place.json)
local NEW = {
	BRZ = { 36306.012, 48.587, 45047.494, 54.198, 16.290, 20.605 }, CRS = { 36290.878, 88.060, 44915.229, 369.040, 97.680, 282.914 },
	CRSE = { 36295.030, 88.060, 44917.218, 360.736, 97.680, 280.721 }, LIT = { 36294.166, 46.300, 44908.882, 357.325, 56.400, 259.949 },
	LTH = { 36306.372, 51.650, 45028.404, 45.581, 24.700, 1.318 }, ORN = { 36290.929, 65.925, 44915.881, 368.939, 106.850, 284.217 },
	PAN = { 36290.237, 56.300, 44907.533, 367.486, 49.600, 260.701 }, RLG = { 36290.242, 49.100, 44922.357, 359.773, 2.600, 201.314 },
	ROF = { 36290.989, 85.400, 44910.710, 354.458, 12.600, 253.857 }, WAL = { 36290.727, 65.393, 44916.138, 369.342, 105.785, 284.732 },
	WIN = { 36290.237, 73.534, 44908.552, 364.982, 110.868, 260.407 },
}
local MAP = { -- colour, bumps, shine, light
	WAL = { "plaster", "plasterN", "plasterR" }, ORN = { "orn", "ornN" }, PAN = { "pan", "panN" }, CRS = { "crest", "crestN" }, CRSE = { "crest", "crestN" },
	ROF = { "roof", "roofN" }, BRZ = { "scale", "scaleN" }, WIN = { "win", false, "winR" }, LIT = { "lit", false, false, "litE" }, LTH = { "lit", false, false, "litE" },
	RLG = { "rail" },
}
local NOSHADOW = { WIN = true, LIT = true, LTH = true, RLG = true, PAN = true }
-- what stops a car: x, y, z, size x, y, z, turn in degrees
local BOX = {
	{ 36280.62, 22.50, 45054.17, 4.40, 20.00, 3.80, -1.66 }, { 36296.21, 22.50, 45054.62, 4.40, 20.00, 3.80, -1.66 },
	{ 36315.00, 22.50, 45055.16, 4.40, 20.00, 3.80, -1.66 }, { 36330.60, 22.50, 45055.62, 4.40, 20.00, 3.80, -1.66 },
	{ 36305.83, 37.00, 45047.30, 54.40, 9.00, 19.00, -1.66 }, { 36306.37, 53.50, 45028.30, 60.00, 82.00, 19.00, -1.66 },
	{ 36307.31, 53.50, 44995.82, 99.00, 82.00, 60.00, -1.66 }, { 36137.34, 46.50, 44871.35, 55.00, 68.00, 187.00, -1.66 },
	{ 36293.30, 46.50, 44805.83, 253.00, 68.00, 47.00, -1.66 }, { 36444.28, 46.50, 44895.23, 54.00, 68.00, 217.00, -1.66 },
	{ 36210.71, 46.50, 44989.52, 94.50, 68.00, 55.00, -1.66 }, { 36402.63, 46.50, 44995.07, 91.50, 68.00, 55.00, -1.66 },
	{ 36144.39, 46.50, 44977.36, 69.43, 68.00, 26.00, -43.15 }, { 36453.23, 46.50, 45009.15, 27.93, 68.00, 14.00, 44.07 },
}
local OLD = { GRL = true, GR2 = true, GLW = true, GLD = true, STN = true, STK = true, SLB = true, NIT = true, WAL = true, ROW = true, WTR = true, TRM = true }

local function url(k) return "rbxassetid://" .. string.format("%d", PIC[k]) end

-- into ServerStorage, with a note of where it stood
local function away(d, store)
	local f = Instance.new("Folder")
	f.Name = d.Name
	local was = Instance.new("ObjectValue")
	was.Name, was.Value, was.Parent = "Was", d.Parent, f
	f.Parent = store
	d.Parent = f
end

local function hideOld(L)
	if SS:FindFirstChild("CityHallOld30") then return "old one was already away" end
	local hall, list = L:FindFirstChild("city_hall"), {}
	if hall then
		local vis, re = hall:FindFirstChild("Visual"), hall:FindFirstChild("Rebuild21Nov")
		for _, d in ipairs(vis and vis:GetChildren() or {}) do if d:IsA("MeshPart") and OLD[d.Name] then table.insert(list, d) end end
		if re then table.insert(list, re) end
		-- the old clear box over the whole plot stands up to 18 studs in front of the real wings: BOX does its work now
		for _, d in ipairs(hall:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency >= 1 and d.CanCollide and d.Size.X > 200 and d.Size.Z > 200
				and not (re and d:IsDescendantOf(re)) and not (vis and d.Parent == vis and OLD[d.Name]) then
				table.insert(list, d)
			end
		end
	end
	-- the light lines of 21 Nov hang at the old heights and round the old towers; the ground light ("Wash") stays
	local night = L:FindFirstChild("IrlNight21Nov")
	night = night and night:FindFirstChild("CityHall")
	if night then
		for _, d in ipairs(night:GetChildren()) do if d.Name == "Line" or d.Name == "Eave" then table.insert(list, d) end end
	end
	local store = Instance.new("Folder")
	store.Name = "CityHallOld30"
	store.Parent = SS
	for _, d in ipairs(list) do away(d, store) end
	return #list .. " old things moved away"
end

function M.go(newId)
	for k, id in pairs(PIC) do if id == 0 then return "STOP: picture " .. k .. " has no id yet" end end
	local L = workspace.Yangon1to1.Landmarks
	local a = IS:LoadAsset(newId)
	local got, missing = {}, {}
	for _, d in ipairs(a:GetDescendants()) do
		local k = d:IsA("MeshPart") and string.match(d.Name, "^CH30_(%u+)")
		if k and NEW[k] then got[k] = d end
	end
	for k in pairs(NEW) do if not got[k] then table.insert(missing, k) end end
	if #missing > 0 then
		a:Destroy()
		return "STOP, nothing changed: not in the model: " .. table.concat(missing, ", ")
	end
	local m = Instance.new("Model")
	m.Name = "CityHall30"
	for k, d in pairs(got) do
		local e, t = NEW[k], MAP[k]
		for _, x in ipairs(d:GetChildren()) do if x:IsA("SurfaceAppearance") then x:Destroy() end end
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		d.DoubleSided, d.TextureID, d.Transparency = k == "RLG", "", 0
		d.Size, d.CFrame = V(e[4], e[5], e[6]), CFrame.new(e[1], e[2], e[3])
		d.Material, d.Color, d.CastShadow = Enum.Material.Plaster, C(255, 255, 255), not NOSHADOW[k]
		local s = Instance.new("SurfaceAppearance")
		s.ColorMap = url(t[1])
		if t[2] then s.NormalMap = url(t[2]) end
		if t[3] then s.RoughnessMap = url(t[3]) end
		if k == "RLG" then s.AlphaMode = Enum.AlphaMode.Transparency end
		if t[4] then
			s.EmissiveMaskContent = Content.fromUri(url(t[4]))
			s.EmissiveStrength = 0
			if k == "LTH" then s.EmissiveTint = C(150, 118, 78) end -- (31 Dec: the three arches were flat yellow at night)
			d.Transparency = 1 -- clear by day; WorldFx shows and lights it at night (tag, no Glow attribute)
		end
		s.Parent = d
		d.Parent = m
		if t[4] then CS:AddTag(d, "FacadeNight") end
	end
	for _, b in ipairs(BOX) do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch = "Solid", true, 1, false, false
		p.Size, p.CFrame = V(b[4], b[5], b[6]), CFrame.new(b[1], b[2], b[3]) * CFrame.Angles(0, math.rad(b[7]), 0)
		p.Parent = m
	end
	a:Destroy()
	local before = L:FindFirstChild("CityHall30")
	if before then before:Destroy() end
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- seen over the park from far
	m.Parent = L
	return "in; " .. hideOld(L)
end

function M.undo()
	local new, store, n, lost = workspace.Yangon1to1.Landmarks:FindFirstChild("CityHall30"), SS:FindFirstChild("CityHallOld30"), 0, 0
	if not store then return "nothing to undo" end
	for _, f in ipairs(store:GetChildren()) do
		local was = f:FindFirstChild("Was")
		for _, d in ipairs(f:GetChildren()) do
			if d ~= was then
				if was and was.Value then d.Parent, n = was.Value, n + 1 else lost = lost + 1 end
			end
		end
	end
	if lost > 0 then return n .. " back, " .. lost .. " have no old place: still in CityHallOld30, new one kept" end
	store:Destroy()
	if new then new:Destroy() end
	return n .. " old things back, new one out"
end

return M
