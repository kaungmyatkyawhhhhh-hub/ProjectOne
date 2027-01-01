--[[
	PoseData (1 Jan 2027, owner: "almost everything needs animation"): the key poses of what a body does, as numbers. client/Poses
	draws them, server/Doing and server/Work tell the other players, build/swarm35/anim draws them on the PC.

	A key: t = seconds. Body (studs are for a 5-stud avatar, every other size is scaled): drop = how far the hips go down, fwd / side = how
	far they shift, hip / waist = bent forward there (degrees), yaw = chest turned to the left, roll = leaning to the left, head = looking
	down, LF / RF = a foot put forward. R / L = where a hand goes: { right, up, back, space }, Rw / Lw = how much the arm leaves the walk.
	Spaces: nil = from the middle of the body; "floor" = up is counted from the ground; "aim" = from the thing he touches.
	What a key does not say is 0; a hand without a place stays at the last one. way = "in" (speeds up: a strike) or "out" (slows down).
	contact = when the hand is there. still = it stops as soon as he walks. loop = { from, to }: again and again until it is let go.
]]

local D = {}

D.Near, D.NearLow = 120, 60 -- studs from the camera: bodies further away don't pose (weak phone: the second)
D.Most, D.MostLow = 12, 5 -- bodies that pose at the same time

D.Act = {
	-- a button, a door, a lift, a counter: every prompt with one tap
	press = { time = 0.42, contact = 0.13, still = true, face = true, keys = {
		{ t = 0, R = { 0.1, -0.3, 0.9, "aim" } },
		{ t = 0.06, yaw = -9, R = { 0.1, -0.25, 0.75, "aim" }, Rw = 0.8 },
		{ t = 0.13, way = "in", yaw = 8, waist = 5, RF = 0.12, head = 4, R = { 0, 0, 0.04, "aim" }, Rw = 1 },
		{ t = 0.2, yaw = 7, waist = 4, RF = 0.12, head = 4, R = { 0, 0, 0.06, "aim" }, Rw = 1 },
		{ t = 0.42, R = { 0.2, -0.7, 0.8, "aim" } },
	} },
	-- a held prompt: both hands on it, one after the other, until it is done
	work = { time = 2, contact = 0.16, still = true, face = true, loop = { 0.2, 0.92 }, keys = {
		{ t = 0, R = { 0.25, -0.2, 0.6, "aim" }, L = { -0.25, -0.2, 0.6, "aim" } },
		{ t = 0.2, way = "out", waist = 9, head = 8, R = { 0.28, 0.1, 0.1, "aim" }, Rw = 1, L = { -0.28, -0.12, 0.1, "aim" }, Lw = 1, RF = 0.15 },
		{ t = 0.38, waist = 11, yaw = 5, roll = -2, head = 10, R = { 0.2, 0.14, 0.02, "aim" }, Rw = 1, L = { -0.3, -0.16, 0.22, "aim" }, Lw = 1, RF = 0.15 },
		{ t = 0.56, waist = 9, head = 8, R = { 0.3, -0.06, 0.16, "aim" }, Rw = 1, L = { -0.24, 0, 0.08, "aim" }, Lw = 1, RF = 0.15 },
		{ t = 0.74, waist = 11, yaw = -5, roll = 2, head = 10, R = { 0.3, -0.16, 0.22, "aim" }, Rw = 1, L = { -0.2, 0.14, 0.02, "aim" }, Lw = 1, RF = 0.15 },
		{ t = 0.92, way = "out", waist = 9, head = 8, R = { 0.28, 0.1, 0.1, "aim" }, Rw = 1, L = { -0.28, -0.12, 0.1, "aim" }, Lw = 1, RF = 0.15 },
		{ t = 2, R = { 0.25, -0.2, 0.6, "aim" }, L = { -0.25, -0.2, 0.6, "aim" } },
	} },
	-- into the car: hand on the handle, a pull, head down and in (the server takes the body away at about 0.5 s). Drawn for the
	-- car at his right hand; the other side is the mirror
	getin = { time = 0.95, contact = 0.13, still = false, mirror = true, keys = {
		{ t = 0, R = { 0.1, 0, 0.5, "aim" } },
		{ t = 0.13, way = "out", waist = 6, head = 6, R = { 0, 0, 0.05, "aim" }, Rw = 1, RF = 0.15 },
		{ t = 0.26, side = -0.18, waist = 2, roll = 5, R = { -0.45, 0.05, 0.4, "aim" }, Rw = 1, LF = -0.15 },
		{ t = 0.5, way = "in", side = 0.55, drop = 0.55, hip = 20, waist = 22, roll = -14, head = 16, R = { 0.75, 0.9, -0.95 }, Rw = 1, L = { -0.5, -0.1, -1.1 }, Lw = 0.8, RF = 0.35 },
		{ t = 0.75, side = 0.6, drop = 0.6, hip = 22, waist = 24, roll = -15, head = 16, R = { 0.75, 0.9, -0.95 }, Rw = 1, L = { -0.5, -0.1, -1.1 }, Lw = 0.8, RF = 0.35 },
		{ t = 0.95 },
	} },
	-- out of it: he comes up beside the door, one hand still on the frame (the car at his right, as above)
	getout = { time = 0.62, contact = 0, still = true, mirror = true, ready = true, keys = {
		{ t = 0, side = 0.5, drop = 0.6, hip = 22, waist = 20, roll = -12, head = 6, R = { 1.25, 0.55, -0.7 }, Rw = 1, L = { -0.55, -0.45, -0.9 }, Lw = 0.9, RF = 0.3 },
		{ t = 0.3, way = "out", side = 0.12, drop = 0.14, hip = 6, waist = 7, roll = -4, R = { 1.45, 0.5, -0.5 }, Rw = 1, L = { -0.9, -0.7, -0.5 }, Lw = 0.5, RF = 0.2 },
		{ t = 0.44, waist = -4, head = -3, R = { 1.5, 0, -0.6 }, Rw = 0.5, L = { -1.1, -0.9, -0.2 }, Lw = 0.2 },
		{ t = 0.62, R = { 1.5, -0.8, 0 } },
	} },
	-- a bag, a note, a pack of cash: down to it, closed hand, to the bag at his hip. aim = where it lay, when that is known
	grab = { time = 0.5, contact = 0.15, still = false, keys = {
		{ t = 0, R = { 1.1, 2.4, -0.6, "floor" } },
		{ t = 0.05, yaw = -7, waist = -3, R = { 1.2, 2.7, -0.4, "floor" }, Rw = 0.6 },
		{ t = 0.15, way = "in", drop = 0.5, hip = 30, waist = 26, yaw = 16, head = 12, fwd = -0.3, LF = 0.45, RF = -0.35, R = { 0.55, 1.05, -1.5, "thing" }, Rw = 1, L = { -1.3, 2.3, 0.3, "floor" }, Lw = 0.5 },
		{ t = 0.21, drop = 0.5, hip = 30, waist = 27, yaw = 15, head = 12, fwd = -0.3, LF = 0.45, RF = -0.35, R = { 0.5, 1.1, -1.4, "thing" }, Rw = 1, L = { -1.3, 2.3, 0.3, "floor" }, Lw = 0.5 },
		{ t = 0.36, way = "out", drop = 0.06, hip = 4, waist = 5, yaw = -6, R = { 0.95, -0.75, -0.45 }, Rw = 1, L = { -1.2, -0.9, 0 }, Lw = 0.2 },
		{ t = 0.5, R = { 1.3, -0.9, -0.2 } },
	} },
	-- the handcuffs: one wrist, the other wrist, a tug to see that they hold (server/Guns: 0.9 s)
	cuff = { time = 0.95, contact = 0.16, still = false, face = true, keys = {
		{ t = 0, R = { 0.3, -0.1, 0.7, "aim" }, L = { -0.3, -0.1, 0.7, "aim" } },
		{ t = 0.16, way = "in", waist = 8, head = 8, R = { 0.24, 0.08, 0.05, "aim" }, Rw = 1, L = { -0.42, -0.1, 0.12, "aim" }, Lw = 1, LF = 0.35, RF = -0.2, drop = 0.07 },
		{ t = 0.34, waist = 7, yaw = -6, head = 8, R = { 0.34, 0.1, 0.25, "aim" }, Rw = 1, L = { -0.36, -0.06, 0.1, "aim" }, Lw = 1, LF = 0.35, RF = -0.2, drop = 0.07 },
		{ t = 0.5, way = "in", waist = 10, yaw = 9, head = 9, R = { -0.1, 0.06, 0.04, "aim" }, Rw = 1, L = { -0.44, -0.06, 0.1, "aim" }, Lw = 1, LF = 0.35, RF = -0.2, drop = 0.09 },
		{ t = 0.68, way = "out", waist = 2, head = 4, R = { 0.18, -0.05, 0.42, "aim" }, Rw = 1, L = { -0.3, -0.05, 0.42, "aim" }, Lw = 1, LF = 0.3, RF = -0.2, drop = 0.05 },
		{ t = 0.95, R = { 0.4, -0.5, 0.8, "aim" }, L = { -0.4, -0.5, 0.8, "aim" } },
	} },
}

-- what he carries, in Roblox's own middle of the mesh (ReplicatedStorage.WorkKit). on = "chest" (moves with it) or "ground" (stands on
-- the floor before him); at = its place there (ground: up is the middle over the floor), turn = degrees; R / L = where the hands hold it
D.Hold = {
	Glass = { on = "chest", at = { 0.62, -0.05, -1.3 }, R = { 0.06, -0.1, 0.3 } },
	KeyTag = { on = "chest", at = { 0.72, -0.05, -1.5 }, turn = { 12, 0, 0 }, R = { 0, 0, 0.3 } },
	Meter = { on = "chest", at = { 0, -0.1, -1.3 }, turn = { -28, 180, 0 }, R = { -0.36, -0.1, 0 }, L = { 0.36, -0.1, 0 }, head = 14 },
	Litter1 = { on = "chest", at = { 0.8, -0.5, -1.35 }, R = { 0, 0.2, 0.2 } },
	Litter2 = { on = "chest", at = { 0.8, -0.5, -1.35 }, R = { 0, 0.2, 0.15 } },
	Litter3 = { on = "chest", at = { 0.8, -0.55, -1.35 }, R = { 0, 0.2, 0.1 } },
	IceBag = { on = "chest", at = { 0, -0.35, -1.12 }, R = { 0.56, -0.25, -0.05 }, L = { -0.56, -0.25, -0.05 }, waist = -6 },
	Nozzle = { on = "chest", at = { 0.3, -0.35, -1.02 }, aims = true, R = { 0, 0.05, 0.25 }, L = { -0.05, 0.02, -0.38 }, tip = { 0, 0.345, -1.11 }, yaw = -22, waist = 7, drop = 0.1, LF = 0.45, RF = -0.4, shake = 0.02 },
	Powder = { on = "chest", at = { 0.3, -0.35, -1.15 }, aims = true, R = { -0.08, 0.6, 0.05 }, L = { -0.4, -0.05, 0.05 }, tip = { -0.08, 0.6, -0.5 }, yaw = -14, waist = 5, drop = 0.06, LF = 0.35, RF = -0.3, shake = 0.01 },
	-- (it goes from side to side: one stroke = 0.55 s, as its sound in client/WorkWorld)
	Mop = { on = "ground", at = { 0, 1.98, -1.55 }, turn = { 17, 0, 0 }, R = { 0, 1.4, 0.05 }, L = { 0, 0.5, 0.05 }, waist = 14, drop = 0.1, LF = 0.3, RF = -0.25, head = 10, sweep = { 0.55, 12, 1.1 } },
	Trolley = { on = "ground", at = { 0, 2.43, -2.85 }, R = { 0.9, 0.45, 1.2 }, L = { -0.9, 0.45, 1.2 }, waist = 9, LF = 0.3, RF = -0.3 },
	-- the bank's trolley stands on the server already (server/Trolley): only the hands, on its red bar
	Cart = { on = "body", R = { 0.8, 0.95, -1.4 }, L = { -0.8, 0.95, -1.4 }, waist = 8, LF = 0.3, RF = -0.35 },
}

-- what somebody at work has in his hands (server/Work's view of his task); the same as client/WorkWorld shows himself
function D.holds(job: string, v: any): string?
	local p = v.phase
	if job == "janitor" and p == "clean" then
		return if (v.holding or 0) > 0 then "Litter" .. (v.holding % 3 + 1) else "Mop"
	elseif job == "fire" and p == "fight" and v.tool then
		return if v.tool == "water" then "Nozzle" else "Powder"
	elseif job == "cafe" then
		return if p == "carry" then "Glass" elseif p ~= "pour" and v.sack then "IceBag" else nil
	elseif job == "epc" and p == "fix" then
		return "Meter"
	elseif job == "valet" then
		return if p == "push" then "Trolley" elseif p == "key" then "KeyTag" else nil
	end
	return nil
end

-- where a hand goes on the thing a prompt hangs on: the place nearest to his chest
function D.place(prompt: Instance, chest: Vector3): Vector3?
	local at: any = prompt.Parent
	if not at then
		return nil
	elseif at:IsA("Attachment") then
		return at.WorldPosition
	elseif at:IsA("Model") then
		at = at.PrimaryPart or at:FindFirstChildWhichIsA("BasePart", true)
	end
	if not at or not at:IsA("BasePart") then
		return nil
	end
	local p, h = at.CFrame:PointToObjectSpace(chest), at.Size / 2
	return at.CFrame:PointToWorldSpace(Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z)))
end

-- the handle of the driver's door (eye = the car's attribute Eye, from its root)
function D.handle(root: BasePart, eye: any): Vector3
	local e = if typeof(eye) == "Vector3" then eye else Vector3.new(-1, 1.4, 0)
	return root.CFrame:PointToWorldSpace(Vector3.new(if e.X > 0 then 2.7 else -2.7, e.Y - 1.1, e.Z + 1))
end

return D
