--[[ Places29 (Studio, Edit; 30 Dec 2026): ground under the redrawn roundabouts. Never run in real Studio yet: try one place first.
	G = loadstring(this text)()    P = loadstring(text of build/roads29/upload/<batch>_places.luau)()
	G.cut(P, 3)     roundabout 3: ground higher than the drawn road or pavement goes, up to 8 studs above it. Without a number: all of them.
	                A copy of the ground from before waits in ServerStorage.Ground29_<nr>
	G.undo(3)       the old ground back.   G.done(3)  the copy goes, BEFORE saving
	P.places[i].plants = { x, y, z, kind, yaw }: hedge (every 3 studs, one row), shrub, tree, tree_big, palm, statue. y is the drawn grass. ]]
local G = {}
local SS, T = game:GetService("ServerStorage"), workspace.Terrain
local UP = 8

function G.cut(P, nr)
	local o = {}
	for _, p in P.places do
		if (nr and p.nr ~= nr) or SS:FindFirstChild("Ground29_" .. p.nr) then continue end
		local a, b = Vector3.one * 1e6, Vector3.one * -1e6
		for _, c in p.cut do
			local h = c[3] / 2
			a, b = a:Min(Vector3.new(c[1] - h, c[4] - 8, c[2] - h)), b:Max(Vector3.new(c[1] + h, c[4] + UP + 8, c[2] + h))
		end
		local lo = Vector3int16.new(a.X // 4, a.Y // 4, a.Z // 4)
		local hi = Vector3int16.new(b.X // 4 + 1, b.Y // 4 + 1, b.Z // 4 + 1)
		local copy = T:CopyRegion(Region3int16.new(lo, hi))
		copy.Name = "Ground29_" .. p.nr
		copy:SetAttribute("Corner", Vector3.new(lo.X, lo.Y, lo.Z))
		copy.Parent = SS
		for i, c in p.cut do
			T:FillBlock(CFrame.new(c[1], c[4] + UP / 2, c[2]), Vector3.new(c[3], UP, c[3]), Enum.Material.Air)
			if i % 200 == 0 then task.wait() end
		end
		table.insert(o, p.nr .. ": " .. #p.cut .. " squares")
	end
	return #o > 0 and "ground cut at " .. table.concat(o, ", ") or "nothing done (already cut, or no such number)"
end

function G.undo(nr)
	local copy = SS:FindFirstChild("Ground29_" .. nr)
	if not copy then return "no copy of " .. nr end
	local c = copy:GetAttribute("Corner")
	T:PasteRegion(copy, Vector3int16.new(c.X, c.Y, c.Z), true)
	copy:Destroy()
	return nr .. ": old ground back"
end

function G.done(nr)
	local copy = SS:FindFirstChild("Ground29_" .. nr)
	if copy then copy:Destroy() end
	return nr .. (copy and ": copy gone" or ": no copy")
end
return G
