--[[ GunReal28 (28 Dec 2026): the six real-looking guns (imports/sync/guns28/<gun>.glb, asset ids below) into ServerStorage.GunKit, in place
	of the plain ones of GunKitPlace / LadderPlace. Edit, in your Studio turn: _G.run("GunReal28") ; _G.run("GunReal28", "undo").
	Everything is made first, then changed: an error leaves GunKit as it was. The old kit waits in ServerStorage.OldGunKit28 (delete before a save).
	A moving piece hangs on a Weld "Slide" under the Handle; Attachment Pivot stands in the gun's own directions (muzzle -Z, up +Y).
	Attributes for client/ToolFx: On = "shot" or "load", Back (studs along +Z), Down (studs), Turn (degrees about X), Secs, Wait. ]]
local MODE = ...
local SS = game:GetService("ServerStorage")
local v = Vector3.new
local kit = SS:FindFirstChild("GunKit")
if MODE == "undo" then
	local old = SS:FindFirstChild("OldGunKit28")
	assert(old, "no OldGunKit28")
	kit:Destroy()
	old.Name = "GunKit"
	return "the old guns are back"
end
assert(not game:GetService("RunService"):IsRunning(), "run it in Edit")
assert(kit, "no ServerStorage.GunKit")
-- mid = the piece's middle from where the hand holds it (points.json): turn and place of the import are found from them
local GUNS = {
	{ tool = "kite", asset = 78321937238535, body = "Kite", mid = v(-0.003, 0.0785, -0.6692), lift = 0, flash = 1,
		points = { Muzzle = v(0, 0.56, -1.642), OffHand = v(0, -0.06, -0.14), Shell = v(0.12, 0.61, -0.67) },
		parts = {
			KiteSlide = { mid = v(0.0015, 0.5695, -0.729), pivot = v(0, 0.56, -0.6), On = "shot", Back = 0.27, Secs = 0.1 },
			KiteTrigger = { mid = v(0, 0.24, -0.5967), pivot = v(0, 0.342, -0.575), On = "shot", Turn = 14, Secs = 0.16 },
			KiteHammer = { mid = v(0, 0.465, 0.2027), pivot = v(0, 0.33, 0.145), On = "shot", Turn = 52, Secs = 0.12 },
			KiteMag = { mid = v(0, -0.1712, 0.047), pivot = v(0, -0.1712, 0.047), On = "load", Down = 0.9 },
		} },
	{ tool = "StunGun", asset = 104673349454599, body = "StunGun", mid = v(0, 0.16, -0.438), lift = 0,
		points = { Muzzle = v(0, 0.56, -1.173), OffHand = v(0, 0.2, -0.2), ContactTop = v(0, 0.653, -1.167), ContactLow = v(0, 0.467, -1.167) },
		parts = {
			StunCell = { mid = v(0, 0.56, -0.405), pivot = v(0, 0.56, -0.4), glow = Color3.fromRGB(190, 235, 255) },
			StunDoorTop = { mid = v(0, 0.6395, -1.13), pivot = v(0, 0.715, -1.126), On = "shot", Turn = 115, Secs = 0.7 },
			StunDoorLow = { mid = v(0, 0.4805, -1.13), pivot = v(0, 0.405, -1.126), On = "shot", Turn = -115, Secs = 0.7 },
			StunTrigger = { mid = v(0, 0.259, -0.4754), pivot = v(0, 0.36, -0.47), On = "shot", Turn = 12, Secs = 0.2 },
		} },
	{ tool = "Handcuffs", asset = 111502966086108, body = "Handcuffs", mid = v(0, -0.2383, -0.9228), lift = 0,
		points = { Muzzle = v(0, -0.4338, -1.5392), OffHand = v(0, -0.5564, -1.1397) },
		parts = { CuffJaw = { mid = v(0, -0.1499, -1.5713), pivot = v(0, -0.3317, -1.8268), ShutDeg = 34 } } },
	{ tool = "Shotgun", asset = 137340116719814, body = "Shotgun", mid = v(-0.059, 0.229, -0.425), lift = 0, flash = 1.5,
		points = { Muzzle = v(0, 0.653, -1.967), OffHand = v(0, 0.32, -1.353), Shell = v(0.107, 0.627, -0.573) },
		parts = {
			ShotgunPump = { mid = v(0, 0.453, -1.203), pivot = v(0, 0.407, -1.353), On = "shot", Back = 0.22, Secs = 0.28, Wait = 0.35 },
			ShotgunBolt = { mid = v(0.068, 0.633, -0.58), pivot = v(0.067, 0.633, -0.58), On = "shot", Back = 0.22, Secs = 0.28, Wait = 0.35 },
			ShotgunTrigger = { mid = v(0, 0.261, -0.268), pivot = v(0, 0.36, -0.267), On = "shot", Turn = 14, Secs = 0.2 },
		} },
	{ tool = "Smg", asset = 108550115379007, body = "Smg", mid = v(-0.007, 0.283, -0.249), lift = 0, flash = 0.9,
		points = { Muzzle = v(0, 0.573, -1.54), OffHand = v(0, 0.2, -0.72), Shell = v(0.1, 0.633, -0.7) },
		parts = {
			SmgBolt = { mid = v(0.021, 0.73, -0.753), pivot = v(0, 0.633, -0.76), On = "shot", Back = 0.133, Secs = 0.07 },
			SmgMag = { mid = v(0, 0.047, -0.749), pivot = v(0, 0.333, -0.72), On = "load", Down = 0.9 },
			SmgTrigger = { mid = v(0, 0.287, -0.335), pivot = v(0, 0.393, -0.333), On = "shot", Turn = 14, Secs = 0.09 },
		} },
	{ tool = "Rifle", asset = 109849359032500, body = "Rifle", mid = v(0.005, 0.274, -0.626), lift = 0, flash = 1.25,
		points = { Muzzle = v(0, 0.587, -2.527), OffHand = v(0, 0.36, -1.547), Shell = v(0.093, 0.707, -0.627) },
		parts = {
			RifleBolt = { mid = v(0.12, 0.709, -0.66), pivot = v(0.12, 0.663, -0.647), On = "shot", Back = 0.227, Secs = 0.1 },
			RifleMag = { mid = v(0, -0.087, -0.896), pivot = v(0, 0.333, -0.88), On = "load", Down = 0.9, Turn = 25 },
			RifleTrigger = { mid = v(0, 0.281, -0.335), pivot = v(0, 0.373, -0.333), On = "shot", Turn = 14, Secs = 0.16 },
		} },
}
local late = {} -- (fidelity sticks only once the part is in the place)
local out = {}
local kiteHandle = kit.kite.Handle
local kiteFlash, kiteMuzzle = kiteHandle.Flash, kiteHandle.Muzzle
local flashTurn = (kiteHandle.CFrame * kiteMuzzle.CFrame):ToObjectSpace(kiteFlash.CFrame).Rotation

-- the pieces of one import, standing where the hand is 0,0,0 and the muzzle looks along -Z
local function pieces(g)
	local hold = game:GetService("InsertService"):LoadAsset(g.asset)
	local got = {}
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") then
			got[d.Name:match("^(.-)_Node") or d.Name:match("([^%.]+)$")] = d
		end
	end
	assert(got[g.body], g.tool .. ": no " .. g.body)
	local best, off = nil, math.huge
	for turn = 0, 3 do
		local r = CFrame.Angles(0, turn * math.pi / 2, 0)
		local origin = CFrame.new(got[g.body].Position) * r * CFrame.new(-g.mid)
		local worst = 0
		for name, m in g.parts do
			assert(got[name], g.tool .. ": no " .. name)
			worst = math.max(worst, (origin:PointToObjectSpace(got[name].Position) - m.mid).Magnitude)
		end
		if worst < off then
			best, off = origin, worst
		end
	end
	assert(off < 0.03, g.tool .. ": pieces are " .. off .. " off their place")
	for name, p in got do
		local at = best:ToObjectSpace(p.CFrame)
		local skin = p:FindFirstChildOfClass("SurfaceAppearance")
		assert(skin and skin.ColorMap ~= "", g.tool .. ": " .. name .. " wears no picture")
		p.Parent = nil
		p.Name = name
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, false, true
		p.DoubleSided = false
		p.CFrame = at
		table.insert(late, p)
	end
	hold:Destroy()
	table.insert(out, string.format("%s off %.4f", g.tool, off))
	return got
end

local made, show = {}, {}
for _, g in GUNS do
	local got = pieces(g)
	local h = got[g.body]
	local at = h.CFrame
	show[g.tool] = {}
	for _, p in got do
		table.insert(show[g.tool], p:Clone())
	end
	h.Name, h.CastShadow = "Handle", true
	for name, pos in g.points do
		local point = Instance.new("Attachment")
		point.Name = name
		point.CFrame = at:Inverse() * CFrame.new(pos)
		point.Parent = h
	end
	if g.flash then
		local light = kiteMuzzle:FindFirstChildOfClass("PointLight"):Clone()
		light.Enabled = false
		light.Parent = h.Muzzle
		local f = kiteFlash:Clone()
		f:ClearAllChildren()
		f.Size = kiteFlash.Size * g.flash
		f.CFrame = CFrame.new(g.points.Muzzle) * CFrame.new(0, 0, -f.Size.Z * 0.42) * flashTurn
		f.Transparency = 1
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = h, f, f
		f.Parent = h
		table.insert(late, f)
	end
	for name, m in g.parts do
		local p = got[name]
		if m.glow then
			p:FindFirstChildOfClass("SurfaceAppearance"):Destroy()
			p.Material, p.Color = Enum.Material.Neon, m.glow
		end
		local pivot = Instance.new("Attachment")
		pivot.Name = "Pivot"
		pivot.CFrame = p.CFrame:Inverse() * CFrame.new(m.pivot)
		pivot.Parent = p
		local w = Instance.new("Weld") -- (a WeldConstraint can't slide: moving its part moves the whole gun, seen in a Play)
		w.Name, w.Part0, w.Part1, w.C0 = "Slide", h, p, h.CFrame:ToObjectSpace(p.CFrame)
		w.Parent = p
		for _, k in { "On", "Back", "Down", "Turn", "Secs", "Wait", "ShutDeg" } do
			p:SetAttribute(k, m[k])
		end
		p.Parent = h
	end
	local tool = Instance.new("Tool")
	tool.Name, tool.RequiresHandle, tool.CanBeDropped, tool.ManualActivationOnly = g.tool, true, false, true
	tool.Grip = (CFrame.new(0, g.lift, 0) * at):Inverse()
	h.Parent = tool
	table.insert(made, tool)
end

-- the change
local old = SS:FindFirstChild("OldGunKit28")
if old then
	old:Destroy()
end
old = kit:Clone()
old.Name = "OldGunKit28"
old.Parent = SS
for _, tool in made do
	kit:FindFirstChild(tool.Name):Destroy()
	tool.Parent = kit
end
if kit:FindFirstChild("monsoon") then
	kit.monsoon:Destroy() -- (the first Monsoon: the pump gun took its place on 27 Dec)
end
-- one pistol and one pump gun lie in the crate
for name, l in { Kite = { "kite", CFrame.new(-1.45, 1.6, -0.35) * CFrame.Angles(0, math.rad(-76), 0) * CFrame.Angles(0, 0, math.rad(90)) }, Monsoon = { "Shotgun", CFrame.new(1.35, 1.62, 0.32) * CFrame.Angles(0, math.rad(82), 0) * CFrame.Angles(0, 0, math.rad(-90)) } } do
	kit.Crate:FindFirstChild(name):Destroy()
	for i, p in show[l[1]] do
		p.Name = if i == 1 then name else name .. i
		p.Anchored = true
		p.CFrame = l[2] * p.CFrame
		p.Parent = kit.Crate
		table.insert(late, p)
	end
end
for _, p in late do
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
end
return table.concat(out, " | ") .. " | " .. #late .. " parts"
