--[[ The three car park ramps of Myanmar Plaza (28 Dec 2026). Studio, Edit. Owner: "i cant go up the slope, my car wheels just keep slipping",
"the underground parking slopes". The ramp you see is smooth, its hidden solid part was a staircase (steps of up to 1.95 studs): a car hit
every step. Now slabs from the middle of one step to the middle of the next, the old steps are not solid any more.
	<this text>()          builds; returns what it did
	<this text>("undo")    slabs out, steps solid again ]]
local what = ...
local MC = workspace.Yangon1to1.Landmarks.MyanmarCentre
local RAMPS = { -- (build/city_1to1/ramp_mouths.json: top of the ramp, the way down, length)
	{ "in", 34625.9, 27605.3, 0.990, 0.138, 43.3 },
	{ "out", 34630.8, 27567.3, 0.993, 0.120, 38.2 },
	{ "melia", 34689.4, 27671.2, 0.959, 0.284, 52.8 },
}
local old = MC:FindFirstChild("RampSlopes28")
if old then
	old:Destroy()
end
local steps = {}
for _, q in MC.Collide:GetChildren() do
	if q:IsA("BasePart") and (q.CanCollide or q:GetAttribute("RampStep28")) then
		for i, r in RAMPS do
			local dx, dz = q.Position.X - r[2], q.Position.Z - r[3]
			local a, b = dx * r[4] + dz * r[5], -dx * r[5] + dz * r[4]
			local long = math.max(q.Size.X, q.Size.Z)
			if a > 0 and a < r[6] and math.abs(b) < 0.5 and math.abs(q.Size.Y - 2.36) < 0.1 and long > 19 and long < 22 then
				steps[i] = steps[i] or {}
				table.insert(steps[i], { a = a, top = q.Position.Y + q.Size.Y / 2, part = q, w = long })
			end
		end
	end
end
if what == "undo" then
	for _, l in steps do
		for _, s in l do
			s.part.CanCollide = true
			s.part:SetAttribute("RampStep28", nil)
		end
	end
	return "undone"
end
local f = Instance.new("Folder")
f.Name = "RampSlopes28"
local out = {}
for i, l in steps do
	local r = RAMPS[i]
	table.sort(l, function(x, y)
		return x.a < y.a
	end)
	local down = Vector3.new(r[4], 0, r[5]).Unit
	local top = Vector3.new(r[2], 0, r[3])
	local first, last = l[1], l[#l]
	local pts = { { first.a - 2.15, first.top } }
	for _, s in l do
		table.insert(pts, { s.a, s.top })
	end
	table.insert(pts, { last.a + 2.15, last.top })
	local steep = 0
	for k = 1, #pts - 1 do
		local p, q = top + down * pts[k][1] + Vector3.yAxis * pts[k][2], top + down * pts[k + 1][1] + Vector3.yAxis * pts[k + 1][2]
		local d = q - p
		steep = math.max(steep, -d.Y / Vector3.new(d.X, 0, d.Z).Magnitude)
		local b = Instance.new("Part")
		b.Name, b.Anchored, b.CanTouch, b.CastShadow, b.Transparency = "RampSlope", true, false, false, 1
		b.Material = Enum.Material.Concrete
		b.Size = Vector3.new(first.w, 1.5, d.Magnitude + 0.3)
		local cf = CFrame.lookAt((p + q) / 2, q)
		b.CFrame = cf * CFrame.new(0, -0.75, 0)
		b.Parent = f
	end
	for _, s in l do
		s.part.CanCollide = false
		s.part:SetAttribute("RampStep28", true)
	end
	table.insert(out, string.format("%s: %d steps -> slope, steepest %d%%", r[1], #l, steep * 100))
end
f.Parent = MC
return table.concat(out, "; ")
