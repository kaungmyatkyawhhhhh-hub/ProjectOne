-- HotelSpots (1 Jan 2027): reads only. Run in Edit, with the hotels' streets loaded: are the porches, doors and parking bays of the valet
-- job (shared/WorkData.valet) free, and how high is the ground? Every bay should say "free"; a hotel needs at least two.
-- Also the cafe's places inside The Central (after CentralInside34). A bad one: change its numbers in WorkData (cafe: tools/jobs/make_spots.py).
local D = (function() -- (fresh copies: Edit keeps the old ones)
	local f = Instance.new("Folder")
	for _, c in game:GetService("ReplicatedStorage").Shared:GetChildren() do
		if c:IsA("ModuleScript") and (c.Name:find("^Work") or c.Name:find("^Trolley")) then c:Clone().Parent = f end
	end
	f.Parent = game:GetService("ReplicatedStorage")
	local d = require(f.WorkData)
	f:Destroy()
	return d
end)()
local V, out = Vector3.new, {}
local function see(name, pos, yaw, size)
	local hit = workspace:Raycast(pos + V(0, 7, 0), V(0, -16, 0))
	local y = if hit then hit.Position.Y else pos.Y
	local way = V(math.cos(math.rad(yaw)), 0, math.sin(math.rad(yaw)))
	local at, names = V(pos.X, y, pos.Z), {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.lookAt(at, at + way) * CFrame.new(0, 0.5 + size.Y / 2 + 1, 0), size) do
		if p.CanCollide then
			table.insert(names, p.Name)
		end
	end
	table.insert(out, ("%-18s ground %.2f (list %.2f, %s)  %s"):format(name, y, pos.Y, if hit then hit.Instance.Name else "NO GROUND", if #names == 0 then "free" else "BLOCKED " .. table.concat(names, ", ")))
end
for _, h in D.valet.Hotels do
	local l = h.porch.LookVector
	see(h.id .. " porch", h.porch.Position, math.deg(math.atan2(l.Z, l.X)), V(6.4, 3.6, 15))
	see(h.id .. " guest", h.guest, 0, V(1.8, 4, 1.8))
	see(h.id .. " door", h.door, 0, V(4, 4, 4))
	for i, b in h.bays do
		see(h.id .. " bay " .. i, b[1], b[2], V(6.4, 3.6, 15))
	end
end
local C = D.cafe
for name, p in { work = C.Work, guest = C.Guest, door = C.Door, gate = C.Gate, ice = C.Ice } do
	see("cafe " .. name, p, 0, V(1.8, 4, 1.8))
end
return table.concat(out, "\n")
