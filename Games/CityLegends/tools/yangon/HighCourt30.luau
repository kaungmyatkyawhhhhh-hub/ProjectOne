--!nonstrict
--[[ HighCourt30 (Edit; 31 Dec 2026). Puts the new High Court (tools/yangon/city/highcourt30.py) in as Landmarks.HighCourt30
	and moves the old model to ServerStorage.HighCourtOld30 (nothing is deleted).
	W = loadstring(text)()  W.go(newModelId, ids)      back: W.undo()
	ids = the uploaded pictures of build/famous30/highcourt/tex: { brick = 1, brick_n = 2, brick_r = 3, cream = 4, ... }.
	go() changes nothing while one picture or one mesh is missing. ]]
local CS, IS, SS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage")
local V, C = Vector3.new, Color3.fromRGB
local M = {}
-- the middle and the size of every mesh (build/famous30/highcourt/place.json)
local NEW = {
	BRK = { 36682.893, 65.500, 45565.409, 337.975, 104.600, 268.753 },
	CRMA = { 36682.893, 80.700, 45534.301, 340.358, 135.000, 208.734 },
	CRMB = { 36682.893, 73.200, 45601.632, 340.358, 120.000, 198.505 },
	LIT = { 36671.579, 68.300, 45565.109, 309.187, 96.200, 257.115 },
	ORN = { 36682.842, 66.850, 45565.409, 337.969, 104.300, 269.992 },
	ROF = { 36687.193, 79.550, 45565.457, 282.226, 22.300, 265.942 },
	WIN = { 36671.666, 68.300, 45565.409, 309.236, 96.200, 268.447 },
}
local MAP = { -- colour, bumps, shine, light
	BRK = { "brick", "brick_n", "brick_r" }, CRM = { "cream", "cream_n" }, ORN = { "orn", "orn_n" }, ROF = { "roof", "roof_n" },
	WIN = { "win", false, "win_r" }, LIT = { "lit", false, false, "litE" },
}
local NOSHADOW = { WIN = true, LIT = true, ORN = true }
-- what stops a car or a player: x, y, z, size x, y, z (all turned TURN degrees). The arches of both porches stay open
local TURN = -2.2167
local BOX = {
	{ 36685.70, 42.70, 45468.03, 264.00, 55.00, 63.00 },
	{ 36678.10, 42.70, 45664.38, 264.00, 55.00, 60.00 },
	{ 36575.95, 42.70, 45562.86, 52.00, 55.00, 135.00 },
	{ 36786.80, 42.70, 45571.02, 54.00, 55.00, 135.00 },
	{ 36544.85, 44.70, 45552.14, 11.00, 59.00, 44.00 },
	{ 36527.86, 85.70, 45551.49, 23.00, 105.00, 24.00 },
	{ 36819.85, 45.70, 45570.30, 12.00, 61.00, 41.40 },
	{ 36838.34, 36.70, 45571.01, 25.00, 7.00, 41.40 },
	{ 36527.06, 36.70, 45551.46, 24.60, 7.00, 42.00 },
	{ 36850.75, 24.20, 45555.48, 1.80, 18.00, 9.40 },
	{ 36849.51, 24.20, 45587.46, 1.80, 18.00, 9.40 },
	{ 36850.36, 24.20, 45565.47, 1.80, 18.00, 2.20 },
	{ 36849.89, 24.20, 45577.46, 1.80, 18.00, 2.20 },
	{ 36829.11, 24.20, 45550.84, 5.00, 18.00, 1.80 },
	{ 36827.58, 24.20, 45590.41, 5.00, 18.00, 1.80 },
	{ 36848.39, 24.20, 45551.59, 3.20, 18.00, 1.80 },
	{ 36846.86, 24.20, 45591.16, 3.20, 18.00, 1.80 },
	{ 36516.36, 24.20, 45533.23, 1.80, 18.00, 6.60 },
	{ 36515.95, 24.20, 45543.62, 1.80, 18.00, 4.60 },
	{ 36515.39, 24.20, 45558.21, 1.80, 18.00, 4.60 },
	{ 36514.99, 24.20, 45568.60, 1.80, 18.00, 6.60 },
	{ 36521.34, 24.20, 45531.02, 8.00, 18.00, 1.80 },
	{ 36536.13, 24.20, 45531.59, 8.00, 18.00, 1.80 },
	{ 36519.79, 24.20, 45571.19, 8.00, 18.00, 1.80 },
	{ 36534.58, 24.20, 45571.76, 8.00, 18.00, 1.80 },
}
-- the dim floodlight on the tower (a guess, no night photo exists): where it stands, where it looks
local FLOOD = {
	{ 36510.5, 38.4, 45522.8, 36524.4, 90.2, 45549.4 },
	{ 36508.3, 38.4, 45578.8, 36524.3, 90.2, 45553.4 },
}

function M.go(newId, ids)
	local need = {}
	for _, t in pairs(MAP) do
		for i = 1, 4 do
			if t[i] and not (ids and tonumber(ids[t[i]]) and tonumber(ids[t[i]]) > 0) then table.insert(need, t[i]) end
		end
	end
	if #need > 0 then return "STOP, nothing changed: pictures without an id: " .. table.concat(need, ", ") end
	local function url(k) return "rbxassetid://" .. string.format("%d", ids[k]) end
	local L = workspace.Yangon1to1.Landmarks
	local a = IS:LoadAsset(newId)
	local got, missing = {}, {}
	for _, d in ipairs(a:GetDescendants()) do
		local k = d:IsA("MeshPart") and string.match(d.Name, "^HC30_(%u+)")
		if k and NEW[k] then got[k] = d end
	end
	for k in pairs(NEW) do if not got[k] then table.insert(missing, k) end end
	if #missing > 0 then
		a:Destroy()
		return "STOP, nothing changed: not in the model: " .. table.concat(missing, ", ")
	end
	local old = L:FindFirstChild("high_court")
	local m = Instance.new("Model")
	m.Name = "HighCourt30"
	for k, d in pairs(got) do
		local e, kind = NEW[k], string.sub(k, 1, 3)
		local t = MAP[kind]
		for _, x in ipairs(d:GetChildren()) do if x:IsA("SurfaceAppearance") then x:Destroy() end end
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		d.DoubleSided, d.TextureID, d.Transparency = false, "", 0
		d.Size, d.CFrame = V(e[4], e[5], e[6]), CFrame.new(e[1], e[2], e[3])
		d.Material, d.Color, d.CastShadow = Enum.Material.Plaster, C(255, 255, 255), not NOSHADOW[kind]
		local s = Instance.new("SurfaceAppearance")
		s.ColorMap = url(t[1])
		if t[2] then s.NormalMap = url(t[2]) end
		if t[3] then s.RoughnessMap = url(t[3]) end
		if t[4] then
			s.EmissiveMaskContent = Content.fromUri(url(t[4]))
			s.EmissiveStrength = 0
			d.Transparency = 1 -- clear by day; WorldFx shows and lights it at night (tag, no Glow attribute)
		end
		s.Parent = d
		d.Parent = m
		if t[4] then CS:AddTag(d, "FacadeNight") end
	end
	for _, b in ipairs(BOX) do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch = "Solid", true, 1, false, false
		p.Size, p.CFrame = V(b[4], b[5], b[6]), CFrame.new(b[1], b[2], b[3]) * CFrame.Angles(0, math.rad(TURN), 0)
		p.Parent = m
	end
	for _, f in ipairs(FLOOD) do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = "Flood", true, 1, false, false, false, false
		p.Size, p.CFrame = V(0.4, 0.4, 0.4), CFrame.lookAt(V(f[1], f[2], f[3]), V(f[4], f[5], f[6]))
		local l = Instance.new("SpotLight")
		l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows, l.Enabled = Enum.NormalId.Front, 75, 60, 2, C(255, 226, 178), false, false
		l:SetAttribute("From", 300)
		l.Parent = p
		CS:AddTag(l, "LODLight") -- these two tags switch it: near players only, off by day
		CS:AddTag(l, "DayOff")
		p.Parent = m
	end
	a:Destroy()
	local before = L:FindFirstChild("HighCourt30")
	if before then before:Destroy() end
	m.ModelStreamingMode = if old and old:IsA("Model") then old.ModelStreamingMode else Enum.ModelStreamingMode.Default
	m.Parent = L
	if SS:FindFirstChild("HighCourtOld30") then return "in; the old one was already away" end
	if not old then return "in; no Landmarks.high_court found, nothing moved away" end
	local store = Instance.new("Folder")
	store.Name = "HighCourtOld30"
	store.Parent = SS
	old.Parent = store
	return "in; old high_court moved to ServerStorage.HighCourtOld30"
end

function M.undo()
	local L, store = workspace.Yangon1to1.Landmarks, SS:FindFirstChild("HighCourtOld30")
	local old = store and store:FindFirstChild("high_court")
	if not old then return "nothing to undo" end
	old.Parent = L
	store:Destroy()
	local new = L:FindFirstChild("HighCourt30")
	if new then new:Destroy() end
	return "old high_court back, new one out"
end

return M
