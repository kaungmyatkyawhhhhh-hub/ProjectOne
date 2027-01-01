--!nocheck
--[[ JudgeFix34 (Edit; 1 Jan 2027): the cures of judge 5 that live in the place (build/swarm31/JUDGE_5.md).
	local M = loadstring(<this file>)()   M.go()   M.check() -> PASS / FAIL   M.undo()
	* Secretariat: a brick picture in the photo's colour (204,101,61 in the sun; ours was 164,70,47)
	* Novotel: the trunk lights are a wound string (900 points), not 90 loose dots; Melia: 3.5 times as many, yellower
	* Rider Auto, Sanchaung: the house next door had no wall on this side (the kit thought a house stood there)
	Rider's shorter steel beam is a new mesh in RiderMain31.MIX (model 78320228781823, before: 91075138539537). ]]
local V = Vector3.new
local LM = workspace.Yangon1to1.Landmarks
local id = function(n) return "rbxassetid://" .. n end
local M = {}
local BRICK, BRICK_OLD = id(131348917687110), id(133164805760355)
local LIGHTS = {
	{ "JudgeFix31_lights", "JF31_TWL", { id(87638413593588), id(99917952083103) }, { id(133191222623049), id(129010771387048) } },
	{ "PlazaMelia31", "JF31_STR", { id(73582813184263), id(76639699410962) }, { id(74189846763611), id(129010771387048) } },
}
local function skin(d, pics)
	for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	local s = Instance.new("SurfaceAppearance")
	s.ColorMap, s.EmissiveMaskContent, s.EmissiveStrength, s.AlphaMode = pics[1], Content.fromUri(pics[2]), 0, Enum.AlphaMode.Transparency
	s.Parent = d
end
local function sheet(l)
	for _, d in LM:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == l[2] or (l[2] == "JF31_STR" and d.Name == "STR" and d.Parent.Name == l[1])) then return d end
	end
	return nil
end
local function wall()
	local w = LM:FindFirstChild("RiderNeighbourWall34") or Instance.new("Part")
	w.Name, w.Anchored, w.CanCollide, w.CanTouch = "RiderNeighbourWall34", true, false, false
	w.Size, w.CFrame = V(36, 44.8, 0.8), CFrame.new(28417.9, 92.6, 33730.8) * CFrame.Angles(0, math.rad(92.8), 0)
	w.Material, w.MaterialVariant, w.Color, w.Parent = Enum.Material.Plaster, "YgnRenderWeatheredSide", Color3.fromRGB(196, 193, 186), LM
end
-- Optima's forecourt and sign by night: three soft lamps (off by day: tag DayOff; far away off: LODLight)
local LAMPS = {
	{ V(31634, 92, 31437), V(31656, 97, 31440), 2.2, 34, 100 },
	{ V(31634, 92, 31474), V(31656, 97, 31471), 2.2, 34, 100 },
	{ V(31643, 91, 31456), V(31640, 75, 31456), 1.8, 30, 130 },
}
local function lamps(on)
	local f = LM:FindFirstChild("OptimaLamps34")
	if f then f:Destroy() end
	if not on then return end
	f = Instance.new("Folder")
	f.Name, f.Parent = "OptimaLamps34", LM
	for _, l in LAMPS do
		local p, s = Instance.new("Part"), Instance.new("SpotLight")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = "Flood", true, false, false, false, false, 1
		p.Size, p.CFrame = V(1, 1, 1), CFrame.lookAt(l[1], l[2], math.abs(l[1].X - l[2].X) < 5 and V(0, 0, 1) or V(0, 1, 0))
		s.Face, s.Brightness, s.Range, s.Angle, s.Color, s.Shadows, s.Enabled = Enum.NormalId.Front, l[3], l[4], l[5], Color3.fromRGB(255, 244, 228), false, false
		s:AddTag("DayOff") s:AddTag("LODLight")
		s.Parent, p.Parent = p, f
	end
end
function M.go()
	for _, n in { "BRKA", "BRKB" } do LM.Secretariat30[n].TextureID = BRICK end
	local o = {}
	for _, l in LIGHTS do
		local d = sheet(l)
		if d then skin(d, l[3]) end
		table.insert(o, l[2] .. (d and " new lights" or " NOT FOUND"))
	end
	wall()
	lamps(true)
	return table.concat(o, "; ") .. "; " .. M.check()
end
function M.undo()
	for _, n in { "BRKA", "BRKB" } do LM.Secretariat30[n].TextureID = BRICK_OLD end
	for _, l in LIGHTS do local d = sheet(l) if d then skin(d, l[4]) end end
	local w = LM:FindFirstChild("RiderNeighbourWall34") if w then w:Destroy() end
	lamps(false)
	return "back"
end
function M.check()
	local bad = {}
	if LM.Secretariat30.BRKA.TextureID ~= BRICK or LM.Secretariat30.BRKB.TextureID ~= BRICK then table.insert(bad, "brick") end
	for _, l in LIGHTS do
		local d = sheet(l)
		local s = d and d:FindFirstChildOfClass("SurfaceAppearance")
		if not s or s.ColorMap ~= l[3][1] or not d:HasTag("FacadeNight") then table.insert(bad, l[2]) end
	end
	if not LM:FindFirstChild("RiderNeighbourWall34") then table.insert(bad, "Rider wall") end
	if not LM:FindFirstChild("OptimaLamps34") then table.insert(bad, "Optima lamps") end
	return #bad == 0 and "PASS" or "FAIL: " .. table.concat(bad, ", ")
end
return M
