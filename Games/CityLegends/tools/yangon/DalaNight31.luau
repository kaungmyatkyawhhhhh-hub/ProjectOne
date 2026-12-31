--[[ DalaNight31 (Studio, Edit; 31 Dec 2026). Owner: "dala bridge is suppose to be bright at night like go study first".
	From the owner's own night drive and five videos: towers and all cables fully lit in warm white, a small bright lamp at the foot of every cable,
	five lamps under each tower's cross beam, a lit window at the top, cold white lamps, a pale bright road between bright walls.
	RUN DalaFloor31 FIRST: until the deck boxes stand under Roads, LampPools finds no road here and no lamp lights the deck.
	N = loadstring(this text)()
	N.check()	reads only
	N.go(k)	k = strength of towers, cables and walls, 1 if left out. Too strong in Studio: N.go(0.7). May run again and again
	N.undo()	everything as it was
	No new picture, no new mesh. 16 small parts, 2 real lights (LowKeep), 80 tiny far-off glows. Look at it with the game's own night (DayCycle), not with ClockTime alone ]]
local N = {}
local CS = game:GetService("CollectionService")
local rgb = Color3.fromRGB
local HALO = "rbxassetid://83825952241880"
local FLOOD = "rbxassetid://77226542054854"
-- WorldFx shows 0.7 x glow at night. Before: tower 0.4, inside 0.45, legs 0.35, cables 0.3, sockets 0.25, walls and girder nothing
local SETS = {
	{ "^pylon_up$", 2.0, rgb(252, 238, 226) }, { "^pylon_in$", 2.4, rgb(255, 226, 234) }, { "^pylon_low$", 1.6, rgb(255, 236, 216) },
	{ "^fan_", 1.8, rgb(246, 243, 244) }, { "^socket$", 1.25, rgb(255, 238, 214) },
	{ "^M_half$", 0.12, rgb(228, 236, 255) }, { "^B_", 0.12, rgb(228, 236, 255) }, { "^G_half$", 0.15, rgb(228, 236, 255) },
}
local TOWERS = { { 31401.617, 46179.051 }, { 31128.607, 47261.142 } }
local BASE, DIR = 149.875, Vector3.new(-0.244633, 0, 0.969616)
local function bridge() return workspace.Yangon1to1.Landmarks:FindFirstChild("DalaBridge29") end
local function setFor(name) for _, s in SETS do if string.match(name, s[1]) then return s end end return nil end
local function skin(p) return p:FindFirstChildOfClass("SurfaceAppearance") end
function N.check()
	local b = bridge()
	if not b then return "no DalaBridge29" end
	local n, lamps, foot = 0, 0, 0
	for _, p in b:GetDescendants() do
		if p:IsA("MeshPart") then
			if setFor(p.Name) and skin(p) then n += 1 end
			if p.Name == "lamphead" then lamps += 1 elseif p.Name == "footlight" then foot += 1 end
		end
	end
	local floor = workspace.Yangon1to1.Roads.Collide:FindFirstChild("CollideFix_Dala29")
	return string.format("%d surfaces to light (192 expected), %d lamps (162), %d cable lamps (80), in now: %s; DalaFloor31: %s", n, lamps, foot, b:FindFirstChild("Night31") and "yes" or "no", floor and "yes" or "NO, run it first")
end
local function small(name, size, cf, color, parent)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.CFrame, p.Color, p.Material = name, true, size, cf, rgb(206, 202, 192), Enum.Material.SmoothPlastic
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p:SetAttribute("NightColor", color)
	p.Parent = parent
	CS:AddTag(p, "LampGlow")
	return p
end
function N.go(k)
	k = k or 1
	local b = bridge()
	if not b then return "nothing changed: DalaBridge29 is not in" end
	if b:FindFirstChild("Night31") then N.undo() end
	local lit, lamps, foot = 0, 0, 0
	for _, p in b:GetDescendants() do
		if not p:IsA("MeshPart") then continue end
		local s, a = setFor(p.Name), skin(p)
		if s and a then
			p:SetAttribute("Glow31", p:GetAttribute("Glow") or 0)
			p:SetAttribute("Tint31", a.EmissiveTint)
			if not p:GetAttribute("Glow") then a.EmissiveMaskContent = Content.fromUri(FLOOD) end
			a.EmissiveTint = s[3]
			p:SetAttribute("Glow", s[2] * k)
			CS:AddTag(p, "FacadeNight")
			lit += 1
		elseif p.Name == "lamphead" then
			local at, g = p:FindFirstChild("LampLight"), p:FindFirstChild("LampHalo")
			local l = at and at:FindFirstChildWhichIsA("Light")
			-- a point near and far, the size of the game's other street lamps; the real light twice as strong
			if l then l.Brightness = 2.4 end
			if g then g.Size, g.Brightness = UDim2.new(3.6, 9, 3.6, 9), 2 end
			lamps += 1
		elseif p.Name == "footlight" then
			p:SetAttribute("NightColor", rgb(255, 232, 200))
			local g = Instance.new("BillboardGui")
			g.Name, g.Size, g.LightInfluence, g.Brightness, g.MaxDistance, g.Enabled = "Foot31", UDim2.new(1.1, 4, 1.1, 4), 0, 1.6, 420, false
			local i = Instance.new("ImageLabel")
			i.BackgroundTransparency, i.Size, i.Image, i.ImageColor3, i.Parent = 1, UDim2.fromScale(1, 1), HALO, rgb(255, 226, 190), g
			g.Adornee, g.Parent = p, p
			CS:AddTag(g, "LampHalo")
			foot += 1
		end
	end
	local f = Instance.new("Model")
	f.Name, f.ModelStreamingMode = "Night31", Enum.ModelStreamingMode.Persistent
	f.Parent = b
	for _, t in TOWERS do
		local c = CFrame.lookAt(Vector3.new(t[1], BASE, t[2]), Vector3.new(t[1], BASE, t[2]) + DIR)
		for _, way in { -1, 1 } do
			-- the open window at the top, between the two shafts
			small("TopWindow", Vector3.new(0.12, 11, 8), c * CFrame.new(way * 4.05, 237.5, 0), rgb(255, 238, 214), f)
		end
		for _, x in { -24, -12, 0, 12, 24 } do small("BeamLamp", Vector3.new(2.2, 0.3, 2.2), c * CFrame.new(x, -22.3, 0), rgb(255, 236, 208), f) end
		-- one real light a tower: a brighter pool on both legs where the car drives through, on cheap phones too
		local holder = small("BeamLamp", Vector3.new(2.2, 0.3, 2.2), c * CFrame.new(0, 108.9, 0), rgb(255, 236, 208), f)
		local l = Instance.new("PointLight")
		l.Color, l.Brightness, l.Range, l.Shadows, l.Enabled = rgb(255, 234, 210), 2, 60, false, false
		-- (80 down: at the height of the legs beside the road)
		local at = Instance.new("Attachment")
		at.Position, at.Parent = Vector3.new(0, -80, 0), holder
		l.Parent = at
		CS:AddTag(l, "LODLight") CS:AddTag(l, "DayOff") CS:AddTag(l, "LowKeep")
	end
	return string.format("OK %d surfaces, %d lamps, %d cable lamps, %d new parts, strength %.2f. %s", lit, lamps, foot, #f:GetChildren(), k, N.check())
end
function N.undo()
	local b = bridge()
	if not b then return "no DalaBridge29" end
	local n = 0
	for _, p in b:GetDescendants() do
		if not p:IsA("MeshPart") then continue end
		local was, a = p:GetAttribute("Glow31"), skin(p)
		if was and a then
			a.EmissiveTint, a.EmissiveStrength = p:GetAttribute("Tint31") or Color3.new(1, 1, 1), 0
			if was == 0 then
				a.EmissiveMaskContent = Content.none
				CS:RemoveTag(p, "FacadeNight")
				p:SetAttribute("Glow", nil)
			else
				p:SetAttribute("Glow", was)
			end
			p:SetAttribute("Glow31", nil)
			p:SetAttribute("Tint31", nil)
			n += 1
		elseif p.Name == "lamphead" then
			local at, g = p:FindFirstChild("LampLight"), p:FindFirstChild("LampHalo")
			local l = at and at:FindFirstChildWhichIsA("Light")
			if l then l.Brightness = 1.1 end
			if g then g.Size, g.Brightness = UDim2.fromScale(7, 7), 1.4 end
		elseif p.Name == "footlight" then
			p:SetAttribute("NightColor", nil)
			local g = p:FindFirstChild("Foot31")
			if g then g:Destroy() end
		end
	end
	local f = b:FindFirstChild("Night31")
	if f then f:Destroy() end
	return n .. " surfaces back"
end
return N
