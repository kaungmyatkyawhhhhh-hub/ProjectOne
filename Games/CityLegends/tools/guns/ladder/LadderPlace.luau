--[[ LadderPlace (27 Dec 2026): tools/guns/ladder/LadderKit.glb -> five Tools in ServerStorage.GunKit (StunGun, Handcuffs, Shotgun, Smg,
	Rifle), built like Kite and Monsoon in ../kit/GunKitPlace.luau. Edit, in your Studio turn. First insert_asset 140737366083620, parentPath
	ServerStorage, name PrisonLadderHold; then run this. Again: insert again, run again (without the insert it changes nothing).
	Only these five are replaced. GunKitPlace.luau makes the whole folder new: after it, run this too.
	Tool > Handle (the body) > Attachments Muzzle, OffHand, Shell, ContactTop, ContactLow; Flash (three guns); the moving parts.
	A moving part hangs on a WeldConstraint (never a Weld: ToolFx.slide sets the part's CFrame, and a Weld would pull the player along).
	Its Attachment Pivot stands in the tool's own directions (muzzle -Z, up +Y); the numbers are its attributes Travel and ShutDeg:
	  slide:  part.CFrame *= P * CFrame.new(0, 0, Travel) * P:Inverse()              (P = part.Pivot.CFrame)
	  cuffs:  part.CFrame *= P * CFrame.Angles(math.rad(ShutDeg), 0, 0) * P:Inverse()
	Numbers: LadderPoints.luau (written by run.py), studs from where the hand holds the tool. ]]
local SS = game:GetService("ServerStorage")
local HOLD = "PrisonLadderHold"
local v = Vector3.new
-- lift = studs the tool sits higher in the fist than Kite does. In Roblox's own tool hold (R15, arm straight ahead, 1 stud thick) the
-- three stocks were 0.40, 0.29 and 0.38 deep in the forearm; now they pass 0.02 over it and the grip is still in the hand
-- flash = its size, Kite's = 1. mid = the middle of the part: a wrong or old import stops the script
local TOOLS = {
	{ name = "StunGun", mid = v(0, 0.243, -0.443), lift = 0,
		points = { Muzzle = v(0, 0.56, -1.173), OffHand = v(0, 0.2, -0.2), ContactTop = v(0, 0.653, -1.167), ContactLow = v(0, 0.467, -1.167) },
		parts = { StunCell = { mid = v(0, 0.56, -0.4), pivot = v(0, 0.56, -0.4), glow = Color3.fromRGB(190, 235, 255) } } },
	{ name = "Handcuffs", mid = v(0, -0.183, -0.928), lift = 0,
		points = { Muzzle = v(0, -0.434, -1.539), OffHand = v(0, -0.556, -1.14) },
		parts = { CuffJaw = { mid = v(0, -0.725, -1.405), pivot = v(0, -0.328, -1.214), ShutDeg = 30 } } },
	{ name = "Shotgun", mid = v(0, 0.27, -0.433), lift = 0.45, flash = 1.5,
		points = { Muzzle = v(0, 0.653, -1.967), OffHand = v(0, 0.32, -1.353), Shell = v(0.18, 0.613, -0.573) },
		parts = { ShotgunPump = { mid = v(0, 0.407, -1.353), pivot = v(0, 0.407, -1.353), Travel = 0.22 } } },
	{ name = "Smg", mid = v(0, 0.29, -0.213), lift = 0.31, flash = 0.9,
		points = { Muzzle = v(0, 0.573, -1.54), OffHand = v(0, 0.2, -0.72), Shell = v(0.173, 0.633, -0.7) },
		parts = {
			SmgMag = { mid = v(0, -0.023, -0.761), pivot = v(0, 0.333, -0.72) },
			SmgBolt = { mid = v(0.07, 0.773, -0.76), pivot = v(0, 0.633, -0.76), Travel = 0.133 },
		} },
	{ name = "Rifle", mid = v(0, 0.3, -0.623), lift = 0.54, flash = 1.25,
		points = { Muzzle = v(0, 0.587, -2.527), OffHand = v(0, 0.36, -1.547), Shell = v(0.16, 0.663, -0.54) },
		parts = {
			RifleMag = { mid = v(0, -0.074, -0.896), pivot = v(0, 0.333, -0.88) },
			RifleBolt = { mid = v(0.203, 0.663, -0.647), pivot = v(0.12, 0.663, -0.647), Travel = 0.227 },
		} },
}

assert(not game:GetService("RunService"):IsRunning(), "LadderPlace: run it in Edit")
local kit = SS:FindFirstChild("GunKit")
assert(kit, "LadderPlace: no ServerStorage.GunKit, run tools/guns/kit/GunKitPlace.luau first")
local hold = SS:FindFirstChild(HOLD)
if not hold then
	local there = 0
	for _, t in TOOLS do
		there += if kit:FindFirstChild(t.name) then 1 else 0
	end
	assert(there == #TOOLS, "LadderPlace: insert asset 140737366083620 as ServerStorage." .. HOLD .. " first (" .. there .. " of 5 tools are there)")
	return "LadderPlace: nothing to do, all 5 tools are in GunKit (to make them anew insert the asset as " .. HOLD .. " again)"
end

local function find(name)
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == name or d.Name:match("^(.-)_Node") == name or d.Name:match("([^%.]+)$") == name) then
			return d
		end
	end
	error("LadderPlace: no part " .. name .. " in " .. HOLD)
end
-- the import's turn and place, as in GunKitPlace
local a, b = find("KitRef"), find("KitRefX")
local d = b.Position - a.Position
assert(math.abs(d.Magnitude - 100) < 0.05, "LadderPlace: the scale is off: " .. d.Magnitude)
local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
local kite = kit:FindFirstChild("kite")
local kiteHandle = kite and kite:FindFirstChild("Handle")
local kiteFlash = kiteHandle and kiteHandle:FindFirstChild("Flash")
local kiteMuzzle = kiteHandle and kiteHandle:FindFirstChild("Muzzle")
assert(kiteFlash and kiteMuzzle, "LadderPlace: no kite.Handle.Flash and Muzzle in GunKit to copy, run GunKitPlace.luau first")

local late = {} -- fidelity sticks only once the part is in the place
local count = { parts = 0, flashes = 0, points = 0 }
-- a copy, standing as in the kit (its own origin = where the hand holds it)
local function part(name, mid, reflect)
	local p = find(name):Clone()
	p:ClearAllChildren()
	p.Name, p.TextureID = name, ""
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, false, true
	p.Material, p.Color, p.Reflectance, p.Transparency = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1), reflect, 0
	p.CFrame = origin:ToObjectSpace(p.CFrame)
	local off = (p.Position - mid).Magnitude
	assert(off < 0.02, "LadderPlace: " .. name .. " is " .. off .. " studs off its place, is this the right LadderKit.glb?")
	table.insert(late, p)
	count.parts += 1
	return p
end

-- first all five, then the change: an error on the way leaves GunKit as it was
local made = {}
for _, t in TOOLS do
	local h = part(t.name, t.mid, 0.04)
	local at = h.CFrame
	h.Name, h.CastShadow = "Handle", true
	for name, pos in t.points do
		local point = Instance.new("Attachment")
		point.Name = name
		point.CFrame = at:Inverse() * CFrame.new(pos)
		point.Parent = h
		count.points += 1
	end
	if t.flash then
		local light = kiteMuzzle:FindFirstChildOfClass("PointLight"):Clone()
		light.Enabled = false
		light.Parent = h:FindFirstChild("Muzzle")
		local f = kiteFlash:Clone()
		f:ClearAllChildren()
		f.Size = kiteFlash.Size * t.flash
		local turn = (kiteHandle.CFrame * kiteMuzzle.CFrame):ToObjectSpace(kiteFlash.CFrame).Rotation
		f.CFrame = CFrame.new(t.points.Muzzle) * CFrame.new(0, 0, -f.Size.Z * 0.42) * turn
		f.Transparency = 1
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = h, f, f
		f.Parent = h
		table.insert(late, f)
		count.flashes += 1
	end
	for name, m in t.parts do
		local p = part(name, m.mid, if m.glow then 0 else 0.04)
		if m.glow then
			p.Material, p.Color = Enum.Material.Neon, m.glow
		end
		local pivot = Instance.new("Attachment")
		pivot.Name = "Pivot"
		pivot.CFrame = p.CFrame:Inverse() * CFrame.new(m.pivot)
		pivot.Parent = p
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = h, p, p
		p:SetAttribute("Travel", m.Travel)
		p:SetAttribute("ShutDeg", m.ShutDeg)
		p.Parent = h -- (under the Handle, as Flash: ToolFx copies the Handle for the cuffs on the wrists)
	end
	local tool = Instance.new("Tool")
	tool.Name, tool.RequiresHandle, tool.CanBeDropped, tool.ManualActivationOnly = t.name, true, false, true
	tool.Grip = (CFrame.new(0, t.lift, 0) * at):Inverse()
	h.Parent = tool
	table.insert(made, tool)
end

local before, replaced = #kit:GetChildren(), 0
for _, tool in made do
	for _, old in kit:GetChildren() do
		if old.Name == tool.Name then
			old:Destroy()
			replaced += 1
		end
	end
	tool.Parent = kit
end
local good = 0
for _, p in late do
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
	good += if p.CollisionFidelity == Enum.CollisionFidelity.Box and p.RenderFidelity == Enum.RenderFidelity.Precise then 1 else 0
end
hold:Destroy()
return string.format("LadderPlace: %d tools (%d replaced), %d parts, %d flashes, %d points, Precise and Box on %d of %d; GunKit had %d children, now %d", #made, replaced, count.parts, count.flashes, count.points, good, #late, before, #kit:GetChildren())
