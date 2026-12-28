--!nocheck
-- film_client.luau: the film player of the 30 s trailer. Made by make_trailer.py, change film_client.src.luau, trailer.json or film.json.
-- Client of a Studio test Play, on foot, pasted into execute_luau AFTER stage_server.luau. The steps: README.md beside it.
--   _G.FILM.still(n, t)   freezes shot n at second t of the video and answers when it can be photographed
--   _G.FILM.shot(n, wait) plays one shot (black, then `wait` seconds later the first frame, black after the last)
--   _G.FILM.all(wait)     1 to 14 on one clock. Where the place or the hour changes the clock stands still behind black
--   _G.FILM.stop()        everything back as it was      _G.FILM.done()  the same, and the stage cars go too
--   _G.FILM.log()         what it said since the last call       _G.FILM.speed = 0.25  slow filming
local DATA = --[[DATA]] {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
assert(RunService:IsStudio() and RunService:IsClient(), "film_client: only in a test Play in Studio, on the client")
if _G.FILM then
	pcall(_G.FILM.stop)
end

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui", 10)
local rad, clamp, abs = math.rad, math.clamp, math.abs
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local UP = Vector3.yAxis
local AWAY = CF(34700, 20000, 27000) -- where a thing waits that is not in the shot
local G = 28 -- studs / s2 (the game's own, ConfigFeel)

---------------------------------------------------------------------
-- words, and looking for things without ever hanging
---------------------------------------------------------------------
-- friend, police: the UserId of somebody who said yes to being filmed (0: the second player of the test, or a plain figure)
local FILM = { speed = 1, friend = 0, police = 0 }
local lines, told = {}, {}
local function say(text, once)
	if once and told[text] then
		return
	end
	told[text] = true
	table.insert(lines, text)
	print("[FILM] " .. text)
end
function FILM.log()
	local all = table.concat(lines, "\n")
	table.clear(lines)
	return all
end
local function find(parent, name, wait)
	local o = parent and parent:WaitForChild(name, wait or 5)
	if not o then
		say(name .. " is not in " .. (if parent then parent.Name else "nothing") .. ": left out", true)
	end
	return o
end
local function try(what, f, ...)
	local ok, a = pcall(f, ...)
	if ok then
		return a
	end
	say(what .. " failed: " .. tostring(a), true)
	return nil
end
local modules = {}
-- a module of the game. The command line gets its own copy: nothing here changes the running game's own state
local function module(name)
	if modules[name] == nil then
		local client = find(player:FindFirstChild("PlayerScripts"), "Client")
		local m = client and find(client, name, 3)
		modules[name] = m and try("loading " .. name, require, m) or false
	end
	return modules[name] or nil
end

---------------------------------------------------------------------
-- lines through keys
---------------------------------------------------------------------
local function smooth(k)
	k = clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
-- a curve through the points P at the times T (Catmull-Rom: the speed never jumps), straight on outside.
-- never back = for distances: it never goes backwards and stands still where they do
local function curve(T, P, neverBack)
	local n = #T
	if n == 1 then
		return function()
			return P[1]
		end
	end
	local D, M = {}, {}
	for i = 1, n - 1 do
		D[i] = (P[i + 1] - P[i]) / (T[i + 1] - T[i])
	end
	for i = 2, n - 1 do
		local a, b = T[i] - T[i - 1], T[i + 1] - T[i]
		if not neverBack then
			M[i] = (D[i - 1] * b + D[i] * a) / (a + b)
		elseif D[i - 1] * D[i] > 0 then
			M[i] = 3 * (a + b) / ((2 * b + a) / D[i - 1] + (b + 2 * a) / D[i])
		else
			M[i] = 0
		end
	end
	M[1], M[n] = D[1], D[n - 1]
	if n > 2 then
		local a, b = T[2] - T[1], T[3] - T[2]
		M[1] = D[1] + (D[1] - D[2]) * (a / (a + b))
		a, b = T[n] - T[n - 1], T[n - 1] - T[n - 2]
		M[n] = D[n - 1] + (D[n - 1] - D[n - 2]) * (a / (a + b))
		if neverBack then
			M[1], M[n] = clamp(M[1], 0, 3 * D[1]), clamp(M[n], 0, 3 * D[n - 1])
		end
	end
	return function(t)
		if t <= T[1] then
			return P[1] + M[1] * (t - T[1])
		elseif t >= T[n] then
			return P[n] + M[n] * (t - T[n])
		end
		local i = 1
		while T[i + 1] < t do
			i += 1
		end
		local h = T[i + 1] - T[i]
		local u = (t - T[i]) / h
		local u2, u3 = u * u, u * u * u
		return P[i] * (2 * u3 - 3 * u2 + 1) + M[i] * ((u3 - 2 * u2 + u) * h) + P[i + 1] * (3 * u2 - 2 * u3) + M[i + 1] * ((u3 - u2) * h)
	end
end
-- { { t, value, ... }, ... } at t: column `c`, `soft` = eased between the keys
local function at(keys, t, soft, c)
	c = c or 2
	if t <= keys[1][1] then
		return keys[1][c]
	end
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		if t < b[1] then
			local k = (t - a[1]) / (b[1] - a[1])
			return a[c] + (b[c] - a[c]) * (if soft then smooth(k) else k)
		end
	end
	return keys[#keys][c]
end

-- a way along the ground: at(s) = the place after s studs, run(t) = how far it is at t
local function wayOf(keys, stop)
	local T, P, U, n = {}, {}, { 0 }, #keys
	for i, k in keys do
		T[i], P[i] = k[1], V3(k[2], k[3], k[4])
		if i > 1 then
			U[i] = U[i - 1] + math.max((P[i] - P[i - 1]).Magnitude, 0.001)
		end
	end
	if U[n] < 0.5 then
		return { long = 0, at = function()
			return P[1]
		end, run = function()
			return 0
		end }
	end
	local shape = curve(U, P)
	local S, W, K = { 0 }, { 0 }, { 0 } -- the length along the curve, the place on it, the length at each key
	for i = 1, n - 1 do
		for j = 1, 12 do
			local w = U[i] + (U[i + 1] - U[i]) * j / 12
			table.insert(S, S[#S] + (shape(w) - shape(W[#W])).Magnitude)
			table.insert(W, w)
		end
		K[i + 1] = S[#S]
	end
	if stop then
		T[n] = stop
	end
	local run, long = curve(T, K, true), S[#S]
	local first, last = (shape(0.05) - P[1]).Unit, (P[n] - shape(U[n] - 0.05)).Unit
	return {
		long = long,
		run = function(t)
			return if stop and t > stop then long else run(t)
		end,
		at = function(s)
			if s <= 0 then
				return P[1] + first * s
			elseif s >= long then
				return P[n] + last * (s - long)
			end
			local lo, hi = 1, #S
			while hi - lo > 1 do
				local mid = (lo + hi) // 2
				if S[mid] <= s then
					lo = mid
				else
					hi = mid
				end
			end
			return shape(W[lo] + (W[hi] - W[lo]) * (s - S[lo]) / (S[hi] - S[lo]))
		end,
	}
end

---------------------------------------------------------------------
-- a car on its way: where it stands, how fast, how it leans
---------------------------------------------------------------------
local HALF = 4.3 -- half a wheelbase: the car points from its rear axle to its front axle
local function groundOf(c, t, plain)
	local w = c.way
	local s = w.run(t)
	local here = w.at(s)
	local f
	if w.long == 0 then
		f = V3(c.face[1], 0, c.face[2]).Unit
	else
		local half = c.half or HALF
		f = (w.at(s + half) - w.at(s - half)).Unit
		if c.side then -- a change of lanes, beside the line
			local ahead = half / math.max((w.run(t + 0.05) - w.run(t - 0.05)) / 0.1, 8)
			local right = f:Cross(UP).Unit
			here += right * at(c.side, t, true)
			f = (f * 2 * half + right * (at(c.side, t + ahead, true) - at(c.side, t - ahead, true))).Unit
		end
	end
	if c.drift and not plain then
		f = CFrame.fromAxisAngle(UP, rad(at(c.drift, t, true))) * f
	end
	return CFrame.lookAt(here, here + f)
end
-- speed, acceleration, turning (+ = to the left, radians a second)
local function motionOf(c, t)
	if c.way.long == 0 then
		return 0, 0, 0
	end
	local e, run = 0.1, c.way.run
	local v = (run(t + e) - run(t - e)) / (2 * e)
	local a = (run(t + 2 * e) - 2 * run(t) + run(t - 2 * e)) / (4 * e * e)
	local f1, f2 = groundOf(c, t + e, true).LookVector, groundOf(c, t - e, true).LookVector
	return v, a, math.atan2(f2:Cross(f1).Y, f2:Dot(f1)) / (2 * e)
end
-- where the car's middle is, with the body leaning out of the bend, diving and squatting
local function bodyOf(c, t, height)
	local v, a, turn = motionOf(c, t)
	local ground = groundOf(c, t)
	local roll, pitch = clamp(-v * turn / G * 1.4, -2.6, 2.6), clamp(a / G * 1.2, -1.5, 1.5)
	return ground * ANG(rad(pitch), 0, rad(roll)) * CF(0, height / 2, 0), v, a, turn, ground
end

---------------------------------------------------------------------
-- the camera
---------------------------------------------------------------------
local function cameraOf(shot, t, hero)
	t = clamp(t, shot.from, shot.to)
	local long, u = shot.to - shot.from, nil
	if shot.sine then
		t = shot.from + long * (0.5 - 0.5 * math.cos(math.pi * (t - shot.from) / long))
	end
	local pos, look, fov, up = nil, nil, 60, UP
	if shot.rig and shot.rig.look then -- fixed to the car's outside: where it is and what it looks at, both in the car's own studs
		u = (t - shot.from) / long
		local function mid(k)
			local a, b = k[1], k[2]
			return hero.cf * V3(a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u, a[4] + (b[4] - a[4]) * u)
		end
		pos, look, up = mid(shot.rig.eye), mid(shot.rig.look), hero.cf.UpVector
		fov = shot.rig.fov[1][2] + (shot.rig.fov[2][2] - shot.rig.fov[1][2]) * u
	elseif shot.rig then -- inside the car: beside the driver's eyes, towards the other seat, at the steering wheel
		u = 0.5 - 0.5 * math.cos(math.pi * (t - shot.from) / long)
		local a, b = shot.rig.eye[1], shot.rig.eye[2]
		local eye = hero.model:GetAttribute("Eye") or V3(-1.3, 1, 0)
		local mount = hero.model:GetAttribute("SteerMount") or CF(eye + V3(0, -0.8, -1.8))
		local side = if eye.X < 0 then 1 else -1
		pos = hero.cf * (eye + V3((a[2] + (b[2] - a[2]) * u) * side, a[3] + (b[3] - a[3]) * u, a[4] + (b[4] - a[4]) * u))
		look, up = hero.cf * mount.Position, hero.cf.UpVector
		fov = shot.rig.fov[1][2] + (shot.rig.fov[2][2] - shot.rig.fov[1][2]) * u
	else
		pos, look, fov = shot.camPos(t), shot.camLook(t), at(shot.cam, t, false, 8)
	end
	if shot.shake then -- (so small that you feel it and don't see it)
		local k = shot.shake
		pos += V3(math.noise(t * 7, 1.3) * k, math.noise(t * 9, 4.7) * k, math.noise(t * 7, 8.1) * k)
	end
	return CFrame.lookAt(pos, look, up) * ANG(0, 0, rad(if shot.roll then at(shot.roll, t, true) else 0)), fov, look
end

---------------------------------------------------------------------
-- acting: poses in degrees (trailer.json, animation_format) -> the 15 joints
---------------------------------------------------------------------
local JOINTS = { -- in this order: a joint after the one it hangs on
	"Root", "Waist", "Neck", "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist",
	"LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle",
}
for _, a in DATA.anims do
	for _, k in a.keys or {} do
		for ch, rest in DATA.rest do
			if k[ch] == nil then
				k[ch] = rest
			end
		end
	end
end
local function poseOf(a, t)
	local P, keys, i = {}, a.keys, 1
	while i < #keys - 1 and keys[i + 1].t < t do
		i += 1
	end
	local k = clamp((t - keys[i].t) / (keys[i + 1].t - keys[i].t), 0, 1)
	k = 0.5 - 0.5 * math.cos(math.pi * k)
	for ch in DATA.rest do
		P[ch] = keys[i][ch] + (keys[i + 1][ch] - keys[i][ch]) * k
	end
	return P
end
local function A(x, y, z)
	return ANG(rad(x), rad(y), rad(z))
end
-- the same names and signs as client/Cortion
local function jointsOf(P)
	return {
		Root = CF(P.bx, 0, P.bz) * A(P.pelPitch, P.pelYaw, P.pelRoll),
		Waist = A(P.chPitch, P.chYaw, P.chRoll),
		Neck = A(P.nkPitch, P.nkYaw, P.nkRoll),
		LeftHip = A(P.hipL, 0, -P.abL),
		RightHip = A(P.hipR, 0, P.abR),
		LeftKnee = A(-P.kneeL, 0, 0),
		RightKnee = A(-P.kneeR, 0, 0),
		LeftAnkle = A(P.ankleL, 0, 0),
		RightAnkle = A(P.ankleR, 0, 0),
		LeftShoulder = A(P.shL, P.shYawL, -P.sabL),
		RightShoulder = A(P.shR, P.shYawR, P.sabR),
		LeftElbow = A(P.elL, 0, 0),
		RightElbow = A(P.elR, 0, 0),
		LeftWrist = A(P.wrL, 0, 0),
		RightWrist = A(P.wrR, 0, 0),
	}
end
-- where every piece of the figure is, seen from its root
local function piecesOf(p, X)
	local out = { HumanoidRootPart = CFrame.identity }
	for _, j in JOINTS do
		local m = p.m[j]
		out[m.Part1.Name] = out[m.Part0.Name] * m.C0 * X[j] * m.C1:Inverse()
	end
	return out
end
local function lowest(p, pieces)
	local low = math.huge
	for _, name in { "LeftFoot", "RightFoot" } do
		local cf, h = pieces[name], p.parts[name].Size / 2
		for _, x in { -h.X, h.X } do
			for _, z in { -h.Z, h.Z } do
				low = math.min(low, (cf * V3(x, -h.Y, z)).Y)
			end
		end
	end
	return low
end
-- the hips come down until the lower foot stands on the ground (never through it). fly = he is in the air: at least this high;
-- sit = the head comes to this height over the ground
local function posed(p, P)
	local X = jointsOf(P)
	local all = piecesOf(p, X)
	local up = math.max(-p.stand - lowest(p, all) + math.max(P.by, 0), P.fly or -9)
	if P.sit then
		up += (P.sit - p.stand - all.Head.Y - up) * P.sitK
	end
	X.Root = CF(0, up, 0) * X.Root
	return X
end

-- the run fitted to this figure and this way: four steps are always the whole way and the foot on the ground does not slide.
-- The keys are: a foot leaves the ground (odd), the other one lands (even), left first
local function toeOf(o, P, side)
	local half = o.parts[side .. "Foot"].Size / 2
	return (piecesOf(o, jointsOf(P))[side .. "Foot"] * V3(0, -half.Y, -half.Z)).Z
end
local function gaitOf(o, long, name)
	local a = DATA.anims[name]
	local keys, g = a.keys, { T = {}, line = {}, per = a.length / long, long = a.length, keys = a.keys }
	local half = keys[4].t - keys[2].t
	-- a foot stays down as long as the ground needs to pass under its swing
	local stay = clamp((toeOf(o, keys[3], "Left") - toeOf(o, keys[2], "Left")) * g.per, 0.05, half * 0.6)
	for i = 1, #keys + 1 do
		g.T[i] = keys[2].t + half * (i // 2 - 1) + (if i % 2 == 1 then stay else 0)
	end
	for ch in DATA.rest do
		local v = {}
		for i = 1, #keys + 1 do
			v[i] = (keys[i] or keys[2])[ch]
		end
		g.line[ch] = curve(g.T, v)
	end
	g.land, g.off = -o.stand - lowest(o, piecesOf(o, jointsOf(keys[2]))), -o.stand - lowest(o, piecesOf(o, jointsOf(keys[3])))
	return g
end
local function runPose(o, g, t)
	local P, T, i = {}, g.T, 1
	for ch in DATA.rest do
		P[ch] = g.line[ch](t)
	end
	P.by = 0
	while i < #T - 1 and T[i + 1] <= t do
		i += 1
	end
	if i % 2 == 0 then -- a foot is down: its hip turns so that the toes stay on their spot
		local side = if i % 4 == 2 then "Left" else "Right"
		local hip = "hip" .. string.sub(side, 1, 1)
		local want = toeOf(o, g.keys[i], side) + (t - T[i]) / g.per
		for _ = 1, 3 do
			local z = toeOf(o, P, side)
			P[hip] += 1
			P[hip] += (want - z) / (toeOf(o, P, side) - z) - 1
		end
	else
		local u = (t - T[i]) / (T[i + 1] - T[i])
		P.fly = g.off + (g.land - g.off) * u + 0.3 * u * (1 - u)
	end
	return P
end
-- the run to the car and the jump into the seat
local function getaway(p, o, t, car)
	local way, slide = p.way, DATA.anims.slide_into_seat
	local eye = car.model:GetAttribute("Eye") or V3(-1.3, 1, 0)
	if not o.gait then
		o.gait, o.slide = gaitOf(o, way.long, "run_bag_look_back"), {}
		local T, last = { slide.length }, { [2] = eye.X, [3] = -1.1, [4] = eye.Z - 0.5, [5] = 0 }
		for c = 2, 5 do
			local v = {}
			for i, k in slide.root do
				T[i], v[i] = k[1], k[c]
			end
			T[#slide.root + 1], v[#slide.root + 1] = slide.length, last[c]
			o.slide[c] = curve(T, v)
		end
	end
	local begins = p.path[#p.path][1]
	local s = clamp(way.run(t), 0, way.long)
	local P = runPose(o, o.gait, o.gait.long * s / way.long)
	local from = way.at(s)
	local f = way.at(s + 1) - way.at(s - 1)
	local heading = CFrame.lookAt(from, from + V3(f.X, 0, f.Z))
	if t <= begins then
		return heading, P
	end
	local u = math.min(t - begins, slide.length)
	local Q, k = poseOf(slide, u), smooth(u / 0.16)
	for ch, v in Q do
		P[ch] += (v - P[ch]) * k
	end
	P.by = 0
	P.fly = (P.fly or 0) * (1 - k) + o.slide[3](u) * k
	P.sit, P.sitK = eye.Y + car.h / 2, smooth((u - 0.4) / 0.28)
	local want = groundOf(p.car, t) * CF(o.slide[2](u), 0, o.slide[4](u)) * ANG(0, rad(o.slide[5](u)), 0)
	return heading.Rotation:Lerp(want.Rotation, smooth(u / 0.2)) + want.Position, P
end

-- he waits behind his door (the pose p.wait), then runs his way (p.run)
local function breakout(p, o, t)
	local way = p.way
	o.out = o.out or gaitOf(o, way.long, p.run)
	local s = clamp(way.run(t), 0, way.long)
	local P, Q = runPose(o, o.out, o.out.long * s / way.long), poseOf(DATA.anims[p.wait], t - p.at)
	Q.ankleL, Q.ankleR = Q.kneeL - Q.hipL - Q.pelPitch, Q.kneeR - Q.hipR - Q.pelPitch -- (standing: the soles flat on the ground)
	local k = smooth((t - p.path[1][1]) / 0.2)
	for ch, v in Q do
		P[ch] = v + (P[ch] - v) * k
	end
	P.fly = P.fly and P.fly * k
	local from, f = way.at(s), way.at(s + 1) - way.at(s - 1)
	local door = CFrame.lookAt(Vector3.zero, V3(p.face[1], 0, p.face[2])) -- (until he runs he faces his door)
	return door:Lerp(CFrame.lookAt(Vector3.zero, V3(f.X, 0, f.Z)), k) + from, P
end

---------------------------------------------------------------------
-- what is borrowed and given back
---------------------------------------------------------------------
local undo = {}
local function later(f)
	table.insert(undo, f)
end
local function put(o, key, value)
	local was = o[key]
	later(function()
		o[key] = was
	end)
	o[key] = value
end
local function attr(o, key, value)
	if o:GetAttribute(key) ~= value then
		o:SetAttribute(key, value)
	end
end
local function putAttr(o, key, value)
	local was = o:GetAttribute(key)
	later(function()
		o:SetAttribute(key, was)
	end)
	o:SetAttribute(key, value)
end
local veiled = {} -- what a hidden car had: its shadow and its plate's words stayed in the picture (28 Dec)
local function veil(model, much)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = much
			if much == 1 and d.CastShadow then
				veiled[d], d.CastShadow = true, false
			elseif much == 0 and veiled[d] then
				veiled[d], d.CastShadow = nil, true
			end
		elseif d:IsA("Decal") then
			d.LocalTransparencyModifier = much
		elseif d:IsA("LayerCollector") or d:IsA("Light") or d:IsA("Beam") then
			if much == 1 and d.Enabled then
				veiled[d], d.Enabled = true, false
			elseif much == 0 and veiled[d] then
				veiled[d], d.Enabled = nil, true
			end
		end
	end
end
-- the lamps' light lies 0.16 over the road: a camera beside a tyre sees it in front of the tyre's foot. There it lies lower
local lowered = {}
local function lowLight(by)
	local pools = workspace:FindFirstChild("LampPools")
	for _, b in if pools then pools:GetDescendants() else {} do
		if b:IsA("Beam") then
			for _, a in { b.Attachment0, b.Attachment1 } do
				local was = lowered[a]
				if by and (not was or (a.WorldPosition - was).Magnitude > 0.001) then
					a.WorldPosition -= V3(0, by, 0)
					lowered[a] = a.WorldPosition
				elseif not by and was then
					if (a.WorldPosition - was).Magnitude < 0.001 then
						a.WorldPosition += V3(0, 0.11, 0)
					end
					lowered[a] = nil
				end
			end
		end
	end
end

local shots = {}
for _, s in DATA.shots do
	shots[s.n] = s
	if s.cam then
		local T, P, L = {}, {}, {}
		for i, k in s.cam do
			T[i], P[i], L[i] = k[1], V3(k[2], k[3], k[4]), V3(k[5], k[6], k[7])
		end
		s.camPos, s.camLook = curve(T, P), curve(T, L)
	end
	for _, list in { s.cars, s.props, s.people } do
		for _, c in list do
			c.way = wayOf(c.path, c.stop)
		end
	end
end

local S = { mode = "off", shot = nil, t = 0, cam = CFrame.identity, fov = 60, look = Vector3.zero, dt = 0 } -- off, load, play, still
local cars, props, people = {}, {}, {} -- made once, by name
local stage, black, cover, logo, quiet = nil, nil, nil, nil, nil
local camera = workspace.CurrentCamera

---------------------------------------------------------------------
-- the HUD, names, prompts, chat: away
---------------------------------------------------------------------
local OURS = { FilmBlack = true, FilmQuiet = true, FilmCrate = true, CrateLight = true }
local function hideWords()
	local was = {}
	local function off(g)
		if (g:IsA("ScreenGui") or g:IsA("BillboardGui")) and not OURS[g.Name] and was[g] == nil then
			was[g] = g.Enabled
			g.Enabled = false
		end
	end
	for _, g in gui:GetDescendants() do
		off(g)
	end
	local conns = { gui.ChildAdded:Connect(off) }
	-- signs that float in the world: only those with words (the lamps' glare is a billboard too)
	local function sign(g)
		if g:IsA("BillboardGui") and g:FindFirstChildWhichIsA("TextLabel", true) then
			off(g)
		end
	end
	for _, d in workspace:GetDescendants() do
		if d.ClassName == "BillboardGui" then
			sign(d)
		end
	end
	table.insert(conns, workspace.DescendantAdded:Connect(function(d)
		if d.ClassName == "BillboardGui" then
			task.defer(sign, d)
		end
	end))
	later(function()
		for _, c in conns do
			c:Disconnect()
		end
		for g, on in was do
			g.Enabled = on
		end
	end)
	S.off = function() -- (the game may switch one on in the middle of a shot)
		for g in was do
			if g.Enabled then
				g.Enabled = false
			end
		end
	end
	for _, name in { "PlayerList", "Health", "Backpack", "Chat", "EmotesMenu", "Captures" } do
		local ok, kind = pcall(function()
			return Enum.CoreGuiType[name]
		end)
		if ok and kind then
			local on = try("asking for " .. name, StarterGui.GetCoreGuiEnabled, StarterGui, kind)
			later(function()
				StarterGui:SetCoreGuiEnabled(kind, on ~= false)
			end)
			try("hiding " .. name, StarterGui.SetCoreGuiEnabled, StarterGui, kind, false)
		end
	end
	local okTop, top = pcall(StarterGui.GetCore, StarterGui, "TopbarEnabled")
	pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", false)
	later(function()
		StarterGui:SetCore("TopbarEnabled", not okTop or top ~= false)
	end)
	for _, name in { "BubbleChatConfiguration", "ChatWindowConfiguration", "ChatInputBarConfiguration" } do
		local c = TextChatService:FindFirstChildOfClass(name)
		if c then
			try("hiding " .. name, put, c, "Enabled", false)
		end
	end
	put(ProximityPromptService, "Enabled", false)
	put(UserInputService, "MouseIconEnabled", false)
	for _, pl in Players:GetPlayers() do
		local hum = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			put(hum, "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None)
		end
	end
end

-- the player's own figure stands still, unseen, where it was
local function hideSelf()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	put(root, "Anchored", true)
	local was = {}
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			was[d] = d.LocalTransparencyModifier
		end
	end
	S.self = function()
		for d in was do
			d.LocalTransparencyModifier = 1
		end
	end
	later(function()
		for d, v in was do
			d.LocalTransparencyModifier = v
		end
	end)
	return true
end

---------------------------------------------------------------------
-- the cast
---------------------------------------------------------------------
local function lookOf(who)
	local id = if who == "player" then player.UserId else FILM[who] or 0
	local other = nil
	for _, pl in Players:GetPlayers() do
		if pl ~= player then
			other = pl
		end
	end
	if id == 0 and other then
		id = other.UserId
	end
	local someone = if who == "player" then player else other
	local hum = someone and someone.UserId == id and someone.Character and someone.Character:FindFirstChildOfClass("Humanoid")
	local desc = hum and try("the look of " .. who, hum.GetAppliedDescription, hum)
	if not desc and id > 0 then
		desc = try("the look of " .. who, Players.GetHumanoidDescriptionFromUserId, Players, id)
	end
	if desc then
		return desc, false
	end
	say(who .. ": a plain figure (set _G.FILM." .. who .. " = a UserId, or test with two players)", true)
	local d = Instance.new("HumanoidDescription")
	local skin, shirt, legs = Color3.fromRGB(214, 160, 120), Color3.fromRGB(56, 108, 176), Color3.fromRGB(42, 46, 58)
	d.HeadColor, d.LeftArmColor, d.RightArmColor = skin, skin, skin
	d.TorsoColor, d.LeftLegColor, d.RightLegColor = shirt, legs, legs
	d.Shirt, d.Pants = 398633584, 398633812 -- (Roblox's own free clothes: denim jacket, black jeans)
	return d, true
end

-- an R15 figure of our own: no script, no physics, only the joints' Transform
local function newPerson(who)
	local desc, plain = lookOf(who)
	local rig = try("the figure " .. who, Players.CreateHumanoidModelFromDescription, Players, desc, Enum.HumanoidRigType.R15)
	if not rig then
		return nil
	end
	rig.Name = "Film_" .. who
	local p = { rig = rig, root = rig:FindFirstChild("HumanoidRootPart"), m = {}, parts = {}, size = 1 }
	for _, d in rig:GetDescendants() do
		if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
			-- (new avatars: swapped for the classic joint, as server/Cortion does)
			local m = Instance.new("Motor6D")
			m.Name = d.Name
			m.Part0, m.Part1 = d.Attachment0.Parent, d.Attachment1.Parent
			m.C0, m.C1 = d.Attachment0.CFrame, d.Attachment1.CFrame
			m.Parent = d.Parent
			d:Destroy()
		elseif d:IsA("LuaSourceContainer") or d:IsA("Animator") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, true
			p.parts[d.Name] = d
		end
	end
	for _, j in JOINTS do
		local m = rig:FindFirstChild(j, true)
		if not (m and m:IsA("Motor6D") and m.Part0 and m.Part1) then
			say(who .. ": the joint " .. j .. " is missing, no figure", true)
			rig:Destroy()
			return nil
		end
		p.m[j] = m
	end
	local hum = rig:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.EvaluateStateMachine = false
	end
	local rest = {}
	for ch, v in DATA.rest do
		rest[ch] = v
	end
	p.stand = -lowest(p, piecesOf(p, jointsOf(rest)))
	if plain then
		local hair = ReplicatedStorage:FindFirstChild("PedKit")
		hair = hair and hair:FindFirstChild("Hair")
		hair = hair and hair:FindFirstChildWhichIsA("BasePart")
		if hair then
			hair = hair:Clone()
			hair.Anchored, hair.CanCollide, hair.Color = false, false, Color3.fromRGB(28, 22, 20)
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = p.parts.Head, hair, hair:GetAttribute("Off") or CF(0, 0.5, 0)
			w.Parent, hair.Parent = hair, rig
		end
	end
	p.root.Anchored = true
	p.root.CFrame = AWAY
	rig.Parent = stage
	return p
end
local function giveBag(p)
	local kit = ReplicatedStorage:FindFirstChild("GunKitClient")
	local bag = kit and kit:FindFirstChild("Bag")
	if not bag then
		say("GunKitClient.Bag is not there: he runs without the bag", true)
		return
	end
	bag = bag:Clone()
	bag.Size *= 1.35 / math.max(bag.Size.Y, 0.1)
	bag.Anchored, bag.CanCollide, bag.CanQuery, bag.CanTouch, bag.Massless = false, false, false, false, true
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = p.parts.RightHand, bag
	w.Parent, bag.Parent = bag, p.rig
	p.bag, p.bagWeld = bag, w
	p.bagTurn = if bag.Size.X > bag.Size.Z then math.pi / 2 else 0 -- (its long side the way he runs)
end

local function newDriver(who, car)
	local DB = module("DriverBody")
	if not DB then
		say("DriverBody is not in this version: nobody sits in the cars", true)
		return nil
	end
	local rig = nil
	if who == "player" then
		rig = try("the driver", DB.rig, player.UserId)
	else
		rig = try("the driver", Players.CreateHumanoidModelFromDescription, Players, (lookOf(who)), Enum.HumanoidRigType.R6)
	end
	local body = rig and try("seating the driver", DB.seat, rig, car.model)
	if not body then
		return nil
	end
	local arms = {}
	for side, name in { L = "Left Arm", R = "Right Arm" } do
		local a = rig:FindFirstChild(name)
		if a and car.model:GetAttribute("Grip" .. side) then
			table.insert(body.parts, a)
			table.insert(body.offs, CFrame.identity)
			table.insert(body.cfs, CFrame.identity)
			arms[side] = { part = a, i = #body.parts }
		end
	end
	rig.Parent = stage
	return { DB = DB, body = body, arms = arms }
end
-- the arms, straight from the shoulder to the hand on the wheel (as DriverBody's own pose)
local function putDriver(d, car, turn, hidden)
	local mount = car.model:GetAttribute("SteerMount")
	if mount then
		local wheel = mount * ANG(0, 0, turn)
		for side, a in d.arms do
			local from = if side == "L" then d.body.shoulderL else d.body.shoulderR
			local hand = (wheel * CF(car.model:GetAttribute("Grip" .. side))).Position
			local tip = hand + (hand - from).Unit * 0.2
			local long = (tip - from).Magnitude
			if abs(a.part.Size.Y - long) > 0.03 then
				a.part.Size = V3(0.44, long, 0.44)
			end
			d.body.offs[a.i] = CFrame.lookAt((from + tip) / 2, tip) * ANG(math.pi / 2, 0, 0)
		end
	end
	d.DB.place(d.body, car.cf, hidden)
end

local function newCar(who)
	local model = find(find(workspace, "PlayerCars"), "Film_" .. who, 12)
	if not model then
		say("no " .. who .. ": run stage_server.luau on the server first", true)
		return nil
	end
	local stop = os.clock() + 25
	while not model:GetAttribute("Skinned") and os.clock() < stop do
		task.wait(0.1)
	end
	if not model:GetAttribute("Skinned") then
		say(who .. ": the game did not put its body on in 25 s", true)
	end
	local root = model.PrimaryPart or find(model, "Chassis")
	if not root then
		return nil
	end
	root.Anchored, root.CanCollide = true, false
	local c = { model = model, root = root, h = model:GetAttribute("Height") or 4, cf = AWAY, doors = {}, wheel = {} }
	for _, side in { "L", "R" } do
		c.doors[side] = root:FindFirstChild("SkinDoor" .. side)
	end
	for _, d in model:GetDescendants() do -- its steering wheel stands still in other people's cars: we turn it
		local w = d:GetAttribute("SteerOffset") and d:FindFirstChildOfClass("Weld")
		if w then
			table.insert(c.wheel, { w = w, off = d:GetAttribute("SteerOffset") })
		end
	end
	return c
end
local function newProp(p)
	local TB = module("TrafficBodies")
	local model = TB and try(p.who, TB.buildNamed, p.who, Random.new(7))
	if not model or not model.PrimaryPart then
		say(p.who .. " is not among the traffic models: left out", true)
		return nil
	end
	local o = { model = model, root = model.PrimaryPart, h = model:GetAttribute("Height") or 5, r = model:GetAttribute("WheelR") or 1.1, wheels = {} }
	o.root.Anchored = true
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") and d.Name == "BodyTilt" then
			o.tilt = d
		elseif d:IsA("Motor6D") then
			table.insert(o.wheels, d)
		elseif d:IsA("BasePart") then
			d.CanCollide = false
			if p.white and d:GetAttribute("TrafficPaint") then
				d.Color = Color3.fromRGB(242, 242, 238)
			end
		end
	end
	o.root.CFrame = AWAY
	model.Parent = stage
	return o
end
---------------------------------------------------------------------
-- the prison (shots 3 and 12): copies of a cell door, the cable's handle and a search lamp that go by the film's clock. The
-- game's own go by the server's: they are unseen while ours are in the picture
---------------------------------------------------------------------
local jail, held = nil, {}
local function hold(o, key, value)
	local h = held[o]
	if not h or o[key] ~= value then -- (the game may write it again: the last thing it wanted is given back)
		h = { key = key, was = o[key] }
		held[o] = h
		o[key] = value
	end
end
local function letGo()
	for o, h in held do
		o[h.key] = h.was
	end
	table.clear(held)
end
local function kitPiece(kit, name)
	local from = find(kit, name)
	if not from then
		return nil
	end
	local c = from:Clone()
	c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CFrame = true, false, false, false, AWAY
	c.Parent = stage
	return { part = c, off = from:GetAttribute("Off") or CFrame.identity }
end
local function jailCast()
	if jail ~= nil then
		return
	end
	local kit, data = ReplicatedStorage:FindFirstChild("PrisonKit"), ReplicatedStorage:FindFirstChild("Shared")
	data = kit and data and data:FindFirstChild("PrisonData")
	local JD = data and try("loading PrisonData", require, data)
	if not JD then
		jail = false
		say("the big prison is not in this version: shots 3 and 12 have no door, no cable, no search lamp", true)
		return
	end
	jail = { JD = JD, F = JD.Frame, game = {}, door = kitPiece(kit, "CellDoor"), handle = kitPiece(kit, "CableHandle"), head = kitPiece(kit, "LampHead"), glass = kitPiece(kit, "LampGlass") }
end
local function hang(piece, where) -- (where: in the prison's own plan)
	if piece then
		piece.part.CFrame = jail.F * where * piece.off
	end
end
local function jailAway()
	letGo()
	if jail then
		for _, name in { "door", "handle", "head", "glass" } do
			if jail[name] then
				jail[name].part.CFrame = AWAY
			end
		end
		if jail.ray then
			jail.disc.CFrame, jail.ray.Enabled = AWAY, false
		end
		jail.rig, jail.game = nil, {}
	end
end
-- the pieces of the game's own rig (client/JailClient: only there near the prison) that ours stand in for; its lamp's circle
-- and beam are copied
local function jailRig(shot)
	local rig, p = workspace:FindFirstChild("JailRig"), shot.prison
	if rig == jail.rig then
		return
	end
	jail.rig, jail.game = rig, {}
	local count = {}
	local function off(o, key, value)
		table.insert(jail.game, { o, key, value })
	end
	for _, o in rig and rig:GetChildren() or {} do
		local name = o.Name
		count[name] = (count[name] or 0) + 1
		local lamp = p.lamp and count[name] == p.lamp.i
		if name == "CableHandle" and p.cable or lamp and (name == "LampHead" or name == "LampGlass") then
			off(o, "LocalTransparencyModifier", 1)
		elseif name == "CellDoor" and p.door and (jail.F:PointToObjectSpace(o.Position) - jail.JD.Cells[p.door.cell].door).Magnitude < 7 then
			off(o, "LocalTransparencyModifier", 1)
		elseif name == "LampCircle" and lamp then
			if not jail.disc then
				jail.disc = o:Clone()
				jail.disc.Parent = stage
			end
			for _, d in o:GetDescendants() do
				if d:IsA("Light") or d:IsA("SurfaceGui") then
					off(d, "Enabled", false)
				end
			end
		end
	end
	local base = p.lamp and rig and rig:FindFirstChild("Base")
	local head = base and jail.JD.Lamps[p.lamp.i].Head
	for _, b in base and base:GetChildren() or {} do
		if b:IsA("Beam") and b.Attachment0 and (b.Attachment0.Position - head).Magnitude < 0.5 then
			off(b, "Enabled", false)
			if not jail.ray and jail.disc then
				local own = kitPiece(rig, "Base")
				own.part:ClearAllChildren()
				own.part.CFrame = jail.F
				local top, foot = Instance.new("Attachment"), Instance.new("Attachment")
				top.CFrame, top.Parent, foot.Parent = CF(head), own.part, own.part
				jail.foot, jail.ray = foot, b:Clone()
				jail.ray.Attachment0, jail.ray.Attachment1 = top, foot
				jail.ray.Parent = own.part
			end
		end
	end
	if rig and p.lamp and not jail.ray then
		say("shot " .. shot.n .. ": the search lamp's beam was not found in JailRig", true)
	end
end
local function drawJail(shot, t)
	local p = shot.prison
	if not p or not jail then
		return
	end
	local JD = jail.JD
	jailRig(shot)
	for _, g in jail.game do
		hold(g[1], g[2], g[3])
	end
	if p.door then
		hang(jail.door, CF(JD.Cells[p.door.cell].door + JD.DoorWay * (JD.DoorSlide * at(p.door.keys, t))))
	end
	if p.lamp then
		local L = JD.Lamps[p.lamp.i]
		local spot = L.at(p.lamp.from + t - shot.from) + V3(0, L.floor, 0)
		local head = CFrame.lookAt(L.Head, spot)
		hang(jail.head, head)
		hang(jail.glass, head)
		if jail.ray then
			jail.disc.CFrame, jail.foot.CFrame, jail.ray.Enabled = jail.F * CF(spot + V3(0, 0.13, 0)), CF(spot + V3(0, 0.3, 0)), true
			for _, d in jail.disc:GetDescendants() do
				if d:IsA("Light") or d:IsA("SurfaceGui") then
					d.Enabled = true
				end
			end
		end
	end
end
-- what of the prison is not there yet: its rooms hang in the scene only near the camera and come back piece by piece, its
-- lamps go on a few at a time (client/WorldFx), its moving pieces are built near it (client/JailClient)
local function jailMissing(shot)
	local p = shot.prison
	if not p or not jail then
		return nil
	end
	local map = workspace:FindFirstChild("Yangon") or workspace:FindFirstChild("Yangon1to1")
	local home = map and map:FindFirstChild(jail.JD.Model)
	for _, name in p.rooms do
		local room = home and home:FindFirstChild(name)
		if not room or #room:GetChildren() < (room:GetAttribute("Pieces") or 1) then
			return "the prison's " .. name
		end
		for _, d in p.lights and room:GetDescendants() or {} do
			if d:IsA("Light") and not d.Enabled then
				return "the light of " .. d.Parent.Name
			end
		end
	end
	return if workspace:FindFirstChild("JailRig") then nil else "the prison's gates and lamps (JailRig)"
end
-- the ride on the cable: the handle where the game has it s seconds after he took it (PrisonData.cableAt), the pose of
-- client/PrisonBits, both hands on its bar
local BAR, WALL = V3(0, -2.6, 0), -429 -- (the bar under the cable; over the wall he pulls his legs up)
local function ride(p, o, t)
	local JD, F, s = jail.JD, jail.F, t - p.start
	local h, C = JD.cableAt(s), JD.Cable
	local along = (C.To - C.From).Unit
	local grip = CFrame.lookAt(h, h + along)
	hang(jail.handle, grip)
	local tuck, P = smooth(1 - abs(h.X - WALL) / 13), {}
	for ch, v in DATA.rest do
		P[ch] = v
	end
	local hip = 14 + math.sin(s * 5) * 5 + 76 * tuck
	P.shL, P.shR, P.sabL, P.sabR, P.elL, P.elR = 172, 172, -16, -16, 0, 0
	P.hipL, P.hipR, P.kneeL, P.kneeR = hip, hip, 18 + 82 * tuck, 18 + 82 * tuck
	P.nkPitch = -14 -- (he looks where he goes)
	local X = jointsOf(P)
	local all = piecesOf(o, X)
	-- he hangs behind his hands while it gets faster, in front of them while it slows down
	local lean = clamp((JD.cableAt(s + 0.1) - h * 2 + JD.cableAt(s - 0.1)):Dot(along) * 40, -16, 16)
	local turn = (F * CFrame.lookAt(h, h + V3(along.X, 0, along.Z)) * ANG(-rad(lean), 0, 0)).Rotation
	o.root.CFrame = turn + (F * (grip * BAR) - turn * ((all.LeftHand.Position + all.RightHand.Position) / 2))
	return X
end

-- everything a shot needs, made once
local function cast(shot)
	if shot.prison then
		jailCast()
	end
	for _, c in shot.cars do
		if cars[c.who] == nil then
			cars[c.who] = newCar(c.who) or false
		end
		local car = cars[c.who]
		if car and c.driver and car.driver == nil then
			car.driver = newDriver(if c.who == "hero" then "player" elseif c.who == "taxi" then "friend" else "police", car) or false
		end
	end
	for _, p in shot.props do
		if props[p.who] == nil then
			props[p.who] = newProp(p) or false
		end
	end
	for _, p in shot.people do
		if people[p.who] == nil then
			people[p.who] = newPerson(p.who) or false
		end
		if people[p.who] and p.bag and not people[p.who].bag then
			giveBag(people[p.who])
		end
	end
end

---------------------------------------------------------------------
-- putting everything where it is at t
---------------------------------------------------------------------
local function drawCar(c, t, moving)
	local car = cars[c.who]
	if not car then
		return
	end
	local cf, v, a, turn = bodyOf(c, t, car.h)
	car.cf = cf
	car.root.CFrame = cf
	car.root.AssemblyLinearVelocity = cf.LookVector * (if moving then v * (if S.mode == "play" then FILM.speed else 1) else 0) -- (the game turns the wheels by it)
	local m = car.model
	local steer = 0
	if c.steer then
		local keys = DATA.anims[c.steer].steer
		steer = at(keys, t - S.shot.from, true)
	else
		steer = -8.6 * turn / math.max(v, 8) * (1 + v / 90) / rad(28)
		if c.drift then
			steer += at(c.drift, t, true) / 28 * 1.3 -- (against the slide)
		end
	end
	steer = clamp(steer, -1, 1)
	attr(m, "Steer", math.round(steer * 100) / 100)
	attr(m, "Lights", c.beam == "low" or c.beam == "high")
	attr(m, "Beam", c.beam or "off")
	attr(m, "Brake", a < -10 or (c.stop ~= nil and v < 1))
	attr(m, "Siren", c.siren == true)
	attr(m, "Smoke", if c.smoke and moving and at(c.smoke, t) > 0.05 then 1 else 0)
	attr(m, "EngOn", c.eng ~= nil and t >= (c.off or 0))
	if c.eng then
		local gear = c.eng[1][4]
		for _, k in c.eng do
			gear = if t >= k[1] then k[4] else gear
		end
		attr(m, "EngRpm", math.round(at(c.eng, t, false, 2) * 50) / 50)
		attr(m, "EngThr", math.round(at(c.eng, t, false, 3) * 10) / 10)
		attr(m, "EngGear", gear)
	end
	local rot = -steer * 0.9
	for _, w in car.wheel do
		w.w.C0 = m:GetAttribute("SteerMount") * ANG(0, 0, rot) * w.off
	end
	if car.driver then
		local d = c.driver
		putDriver(car.driver, car, rot, not (d == true or (d and t >= d[1] and t < d[2])))
	end
end
-- the doors go by the film's clock too (after CarDoors, which gives them their sound)
local function drawDoors(c, t)
	local car = cars[c.who]
	if not car then
		return
	end
	for side, motor in car.doors do
		local keys = c.doors and c.doors[side]
		local k, want = 0, 0
		for i, key in keys or {} do
			want = key[2]
			if i == 1 then
				k = want
			elseif t >= key[1] then
				k = clamp(k + (if want > k then 1 else -1) * (t - key[1]) / 0.7, 0, 1)
			else
				want = keys[i - 1][2]
				break
			end
		end
		attr(car.model, "DoorOpen" .. side, want == 1)
		motor.Transform = ANG(rad((motor:GetAttribute("Open") or 70) * smooth(k)), 0, 0)
	end
end
local function drawProp(p, t)
	local o = props[p.who]
	if not o then
		return
	end
	p.half = o.model:GetAttribute("Length") and o.model:GetAttribute("Length") * 0.3 or HALF
	local _, a, turn = motionOf(p, t)
	local v = (p.way.run(t + 0.05) - p.way.run(t - 0.05)) / 0.1
	o.root.CFrame = groundOf(p, t) * CF(0, o.h / 2, 0)
	if o.tilt then
		o.tilt.Transform = ANG(clamp(a / G * 0.03, -0.03, 0.03), 0, clamp(-v * turn / G * 0.03, -0.04, 0.04))
	end
	for _, w in o.wheels do
		w.Transform = ANG(-p.way.run(t) / o.r, 0, 0)
	end
end
-- (joints move with the physics step after a frame: people are posed for the frame that comes next)
local function drawPerson(p, t)
	local o = people[p.who]
	if not o then
		return
	end
	if p.act == "cable" then
		if not jail then
			o.root.CFrame = AWAY
			return
		end
		local X = ride(p, o, t)
		for j, m in o.m do
			m.Transform = X[j]
		end
		return
	end
	local ground, P
	if p.act == "breakout" then
		ground, P = breakout(p, o, t)
	elseif p.act == "getaway" then
		if t >= p.swap then
			o.root.CFrame = AWAY
			return
		end
		if not cars.hero then
			return
		end
		p.car = S.shot.cars[1]
		ground, P = getaway(p, o, t, cars.hero)
	else
		local here = p.way.at(0)
		ground, P = CFrame.lookAt(here, here + V3(p.face[1], 0, p.face[2])), poseOf(DATA.anims[p.act], t - p.at)
		P.ankleL, P.ankleR = P.kneeL - P.hipL - P.pelPitch, P.kneeR - P.hipR - P.pelPitch -- (standing: the soles flat on the ground)
	end
	local size = 1 - 0.2 * (P.sitK or 0) -- (the seated driver of the game is an avatar at 0.8, a full one does not fit in)
	if abs(o.size - size) > 0.001 then
		o.size = size
		o.rig:ScaleTo(size)
	end
	local X = posed(o, P)
	o.root.CFrame = ground * CF(0, o.stand, 0)
	for j, m in o.m do
		m.Transform = X[j]
	end
	if o.bag then
		o.bag.Transparency = if p.act == "getaway" then 0 else 1
		-- it hangs straight down from the hand and swings a little with the steps
		local hand = o.root.CFrame * piecesOf(o, X).RightHand
		local f = ground.LookVector
		local top = hand * V3(0, -0.15, 0)
		local want = CFrame.lookAt(top, top + f) * ANG(rad(P.shR - 14) * 0.4, o.bagTurn, 0) * CF(0, -o.bag.Size.Y / 2, 0)
		o.bagWeld.C0 = hand:Inverse() * want
	end
end

---------------------------------------------------------------------
-- shot 4: the game's own crate scene, on its own clock
---------------------------------------------------------------------
local crate = nil
local LIGHT = { "Brightness", "Ambient", "OutdoorAmbient", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation" }
local AIR = { "Density", "Haze", "Glare" }
local function crateStop()
	if crate then
		local c = crate
		crate = nil
		try("closing the crate", c.win.close)
	end
end
local function crateStart(shot)
	crateStop()
	local K, Open = module("MarketKit"), module("CrateOpening")
	if not K or not Open then
		return false
	end
	if K.calm() then
		say("shot 4: low-end mode or Reduced Motion is on, then the scene has no doors", true)
	end
	try("loading the container", Open.preload)
	local win = try("the crate's window", K.window, { name = "FilmCrate", title = "", accent = "orange", icon = "crate", foot = {} })
	if not win then
		return false
	end
	crate = { win = win }
	try("the crate", Open.play, win, shot.crate, { { id = shot.car, r = shot.rarity, new = true, back = 0, waits = false } }, function()
		if crate and abs(S.t - shot.reveal) > 0.05 then
			say(string.format("shot 4: the flash came at %.2f, not %.2f (the car was still loading): play it once more", S.t, shot.reveal))
		end
	end, function() end)
	return true
end
-- every frame, after the scene drew itself. Its clock starts when its black goes
local function crateTick(shot, dt)
	local c = crate
	if not c or c.froze then
		return
	end
	local layer, light = c.win.gui:FindFirstChild("Opening"), gui:FindFirstChild("CrateLight")
	local page = layer and layer:FindFirstChild("Page")
	if page then
		page.Visible = false -- the words and the buttons
	end
	for _, o in c.win.gui:GetDescendants() do
		if o.Name == "Backdrop" and o:IsA("GuiObject") then
			o.Visible = false
		end
	end
	local foot, dark = light and light:FindFirstChild("Foot"), light and light:FindFirstChild("Cover")
	if foot then
		foot.Visible = false
	end
	if not c.t and dark and not dark.Visible then
		c.t = 0
	end
	if c.t then
		c.t += math.min(dt, 0.1)
		S.t = shot.start + c.t
	end
	S.cam, S.fov, S.look = camera.CFrame, camera.FieldOfView, camera.CFrame.Position + camera.CFrame.LookVector * 10
end
local function crateFreeze()
	local c = crate
	if c then
		pcall(RunService.UnbindFromRenderStep, RunService, "CrateOpening")
		c.froze, c.light, c.air = true, {}, {}
		for _, k in LIGHT do
			c.light[k] = Lighting[k]
		end
		c.sky = Lighting:FindFirstChildOfClass("Atmosphere")
		for _, k in c.sky and AIR or {} do
			c.air[k] = c.sky[k]
		end
	end
end

---------------------------------------------------------------------
-- shot 6: the game's own hand game at the ATM, played by the film
---------------------------------------------------------------------
local hand = nil
local function handStop()
	if hand then
		hand = nil
		try("closing the hand game", module("HandGames").stop)
		ProximityPromptService.Enabled = false
	end
end
local function handStart(shot)
	handStop()
	local kit = ReplicatedStorage:FindFirstChild("HandKit")
	local HG = kit and module("HandGames")
	local UI = HG and module("UI")
	local atm = find(workspace:FindFirstChild("StreetAtms", true), shot.atm)
	local box = atm and find(atm, "Box")
	if not UI or not box then
		say("shot 6: the 3D hand game is not in this version: the spare camera films the ATM without hands", true)
		return
	end
	UI.screen = function() -- (this copy of the game's UI has no screen of its own; its words stay unseen)
		return quiet
	end
	-- the notes: three that he catches on the beat, and others that fly past. x and y in shares of the field, as HandData
	local notes, take = {}, {}
	local function note(t, vx, vy, red)
		table.insert(notes, { t = t, vx = vx, vy = vy, life = 3, red = red })
	end
	for i, t in shot.catch do
		local when = t - shot.from + shot.lead
		note(when - 0.42, (if i % 2 == 0 then -1 else 1) * 0.2, 1.2)
		take[i] = { i = #notes, t = when }
		note(when - 0.2, (if i % 2 == 0 then 1 else -1) * 0.14, 1.12)
		note(when + 0.02, (if i % 2 == 0 then -1 else 1) * 0.27, 1.28, i == 2 or nil)
	end
	-- (its left side is the ATM's own: the way it looks)
	HG.start({ kind = "lock", what = "atm", game = "catch", n = 1, k = 1, p = { notes = notes, ends = 99 }, t0 = workspace:GetServerTimeNow(), at = box.Position, part = box, dir = atm:GetPivot().LookVector }, {
		InvokeServer = function()
			return nil
		end,
	})
	local g = HG.open()
	if not g then
		say("shot 6: the hand game did not open: the spare camera films", true)
		return
	end
	hand = { HG = HG, g = g, take = take }
end
local function handTick(shot)
	if not hand then
		return false
	end
	local g = hand.HG.open()
	if g ~= hand.g then
		say("shot 6: the hand game closed itself", true)
		hand = nil
		return false
	end
	local t = S.t - shot.from + shot.lead
	g.t0 = workspace:GetServerTimeNow() - t
	for _, c in hand.take do
		if not c.done and t >= c.t and (g.game.notes or {})[c.i] then -- (a jump to a late moment: the note is not there yet)
			c.done = true
			try("catching a note", g.game.take, g, c.i)
		end
	end
	S.cam, S.fov, S.look = camera.CFrame, camera.FieldOfView, camera.CFrame.Position + camera.CFrame.LookVector * 5
	return true
end

---------------------------------------------------------------------
-- the city round the shot: traffic, parked cars, people in the way
---------------------------------------------------------------------
local city = { hid = {}, seen = {} }
local function near(points, p)
	local best = math.huge
	for _, q in points do
		best = math.min(best, (q - p).Magnitude)
	end
	return best
end
local function hideCity(m)
	if not city.hid[m] then
		city.hid[m] = true
		veil(m, 1)
	end
end
local function cityBack()
	for m in city.hid do
		if m.Parent then
			veil(m, 0)
		end
	end
	city = { hid = {}, seen = {}, next = 0 }
end
local function cityEnter(shot)
	cityBack()
	player:SetAttribute("TrafficOff", if shot.traffic == "off" or shot.kind then true else nil)
	local way, still, close = {}, {}, {}
	for i = 0, 8 do
		local t = shot.from + (shot.to - shot.from) * i / 8
		if shot.cam then
			table.insert(way, shot.camPos(t))
			table.insert(close, shot.camPos(t))
		end
		for _, c in shot.cars do
			table.insert(way, c.way.at(c.way.run(t)))
		end
		for _, p in shot.people do
			table.insert(close, p.way.at(p.way.run(t)))
		end
	end
	for _, c in shot.cars do -- (where one of ours stands or stops)
		if c.way.long == 0 or c.stop then
			table.insert(still, c.way.at(c.way.long))
		end
	end
	city.way = if shot.traffic == "far" then way else nil
	local life = workspace:FindFirstChild("YangonStreetLife")
	for name, r in { ParkedCars = 0, People = 6 } do
		local list = life and life:FindFirstChild(name)
		for _, m in if list then list:GetChildren() else {} do
			local at0 = m:IsA("Model") and m:GetPivot().Position
			if at0 and ((r > 0 and near(close, at0) < r) or near(still, at0) < 15) then
				hideCity(m)
			end
		end
	end
end
-- "far": no car of the game within 300 studs of the way when the shot begins, and none that drives into the picture later
local function cityTick()
	if not city.way or os.clock() < (city.next or 0) then
		return
	end
	city.next = os.clock() + 0.1
	local folder = workspace:FindFirstChild("Traffic")
	for _, m in if folder then folder:GetChildren() else {} do
		if m:IsA("Model") and not city.hid[m] then
			local d = near(city.way, m:GetPivot().Position)
			if d < (if city.seen[m] and S.mode == "play" then 45 else 300) then
				hideCity(m)
			end
			city.seen[m] = true
		end
	end
end

---------------------------------------------------------------------
-- one frame
---------------------------------------------------------------------
local function enter(shot)
	S.shot = shot
	local on = {}
	for _, list in { shot.cars, shot.props, shot.people } do
		for _, c in list do
			on[c.who] = true
		end
	end
	for who, c in cars do
		if c and not on[who] then
			c.cf = AWAY
			c.root.CFrame, c.root.AssemblyLinearVelocity = AWAY, Vector3.zero
			attr(c.model, "EngOn", false)
			attr(c.model, "Siren", false)
			attr(c.model, "Beam", "off")
			if c.driver then
				c.driver.DB.place(c.driver.body, AWAY, true)
			end
		end
	end
	for who, o in props do
		if o and not on[who] then
			o.root.CFrame = AWAY
		end
	end
	for who, o in people do
		if o and not on[who] then
			o.root.CFrame = AWAY
		end
	end
	jailAway()
	if shot.kind ~= "crate" then
		crateStop()
	elseif S.expoOurs then
		Lighting.ExposureCompensation, S.expoOurs = S.expo, nil
	end
	if shot.kind ~= "atm" then
		handStop()
	end
	if shot.kind ~= "logo" then
		cityEnter(shot)
	end
	logo.Visible = shot.kind == "logo"
end
local function draw(moving)
	local shot, t = S.shot, S.t
	for _, c in shot.cars do
		drawCar(c, t, moving)
	end
	for _, p in shot.props do
		drawProp(p, t)
	end
	drawJail(shot, t)
	if shot.kind == "logo" then
		local k = shot.scale
		local u = clamp((t - k[1][1]) / (k[2][1] - k[1][1]), 0, 1)
		logo.Scale.Scale = if u < 1 then k[1][2] + (k[2][2] - k[1][2]) * (1 - (1 - u) * (1 - u)) else at(k, t)
	elseif shot.kind ~= "crate" and not (shot.kind == "atm" and handTick(shot)) then
		S.cam, S.fov, S.look = cameraOf(shot, t, cars.hero or { model = workspace, cf = AWAY })
	end
end
local function aim()
	if S.shot.kind ~= "logo" then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = S.fov
		camera.CFrame = S.cam
		camera.Focus = CF(S.look)
	end
end
-- the film's own light: a lamp beside the lens (a face by night is black without one), the picture's brightness, the
-- headlights' glare. The game goes on setting its own values: what we did not write is the game's
local lamp, glared = nil, {}
local function lightUp(shot)
	lowLight(shot.low and 0.11 or nil)
	if not lamp then
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency, p.Anchored = "FilmLamp", V3(0.2, 0.2, 0.2), 1, true
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		lamp = Instance.new("SpotLight")
		lamp.Face, lamp.Shadows, lamp.Enabled = Enum.NormalId.Front, false, false
		lamp.Parent, p.Parent = p, stage
	end
	local l = shot.lamp
	lamp.Enabled = l ~= nil
	if l then
		lamp.Brightness, lamp.Range, lamp.Angle, lamp.Color = l.bright, l.range, l.angle, Color3.fromRGB(table.unpack(l.color))
		lamp.Parent.CFrame = CFrame.lookAt((S.cam * CF(l.at[1], l.at[2], l.at[3])).Position, S.look)
	end
	if shot.kind ~= "crate" then
		if not S.expoOurs or abs(Lighting.ExposureCompensation - S.expoOurs) > 0.001 then
			S.expo = Lighting.ExposureCompensation
		end
		S.expoOurs = S.expo + (shot.expo or 0)
		Lighting.ExposureCompensation = S.expoOurs
	end
	if cars.hero and (shot.glare or next(glared)) then
		for _, d in cars.hero.model:GetDescendants() do
			if d:IsA("Light") then
				local g = glared[d]
				if not g or abs(d.Brightness - g.ours) > 0.001 then
					g = { base = d.Brightness }
					glared[d] = g
				end
				g.ours = g.base * (shot.glare or 1)
				d.Brightness = g.ours
			end
		end
	end
end
local function dark(on)
	cover.Visible = on or (S.shot ~= nil and S.shot.kind == "logo")
end
-- can the next shot follow in the same frame?
local function direct(a, b)
	return b.kind == "logo" or (b.kind == nil and a.kind ~= "crate" and a.place == b.place and a.hour == b.hour)
end
local function step(dt)
	if S.mode == "off" or not S.shot then
		return
	end
	S.dt = dt
	S.self()
	S.off()
	if S.mode == "play" and not crate then
		S.t += dt * FILM.speed
	end
	if crate and S.shot.kind == "crate" then
		crateTick(S.shot, dt)
		if crate.froze then
			for k, v in crate.light do
				Lighting[k] = v
			end
			for k, v in crate.air do
				crate.sky[k] = v
			end
		end
	end
	if S.mode == "play" and S.until_ and S.t >= S.until_ then -- (a still of a scene that has to be played up to it)
		S.t, S.mode = S.until_, "still"
		crateFreeze()
	elseif S.mode == "play" and S.t >= S.shot.to then
		local nextOne = S.list and S.list[S.i + 1]
		if nextOne and direct(S.shot, nextOne) then
			S.i += 1
			enter(nextOne)
			dark(false)
		else
			S.t, S.mode = S.shot.to, "end"
			dark(true)
		end
	end
	cityTick()
	draw(S.mode ~= "load")
	aim()
	lightUp(S.shot)
end
local function guard(f)
	return function(...)
		local ok, err = pcall(f, ...)
		if not ok then
			say("a frame failed: " .. tostring(err), true)
		end
	end
end

---------------------------------------------------------------------
-- waiting until the place is there
---------------------------------------------------------------------
-- calls the stage on the server and waits at most `most` seconds for it
local function server(what, list, most)
	local remote = ReplicatedStorage:FindFirstChild("FilmStage")
	if not remote then
		say("no FilmStage on the server: the city may be missing where the player is not", true)
		return
	end
	local back = false
	task.spawn(function()
		try("the server's '" .. what .. "'", remote.InvokeServer, remote, what, list)
		back = true
	end)
	local stop = os.clock() + most
	while not back and os.clock() < stop do
		task.wait(0.05)
	end
	if not back then
		say("the server did not answer '" .. what .. "' in " .. most .. " s, going on", true)
	end
end
local function interest(shot, t)
	local c = shot.cars[1]
	return if c then c.way.at(c.way.run(t)) else (if shot.cam then shot.camLook(t) else shot.place and V3(table.unpack(DATA.places[shot.place])) or AWAY.Position)
end
-- what the camera follows
local function subject(shot, t)
	local p = shot.prison and shot.people[1]
	if not p then
		return interest(shot, t)
	elseif p.act == "cable" then
		return if jail then jail.F * (jail.JD.cableAt(t - p.start) - V3(0, 6, 0)) else p.way.at(0)
	end
	return p.way.at(clamp(p.way.run(t), 0, p.way.long))
end
-- the parts round what is filmed and the building kit's tiles: the same number four times in a row
local function settle(shot, t, most, least)
	S.t = t
	local began, same, last, parts, tiles, open, gone = os.clock(), 0, -1, 0, 0, 0, nil
	repeat
		task.wait(0.2)
		parts, tiles, open = #workspace:GetPartBoundsInRadius(interest(shot, t), 250), 0, 0
		local kit = workspace:FindFirstChild("YgnKitNear")
		for _, f in if kit then kit:GetChildren() else {} do
			tiles += 1
			open += if f:GetAttribute("Built") then 0 else 1
		end
		gone = jailMissing(shot)
		same = if parts + tiles * 1e5 == last and open == 0 and not gone then same + 1 else 0
		last = parts + tiles * 1e5
	until (same >= 4 and os.clock() - began >= least) or os.clock() - began > most
	say(string.format("shot %d at %.2f: %d parts within 250 studs, %d of %d kit tiles built, %.1f s%s", shot.n, t, parts, tiles - open, tiles, os.clock() - began, if same < 4 then " (STILL LOADING" .. (if gone then ", NOT THERE: " .. gone else "") .. ")" elseif parts < 20 then " (EMPTY? look before you film)" else ""))
end
-- the heights in the storyboard were measured in the road data: here every way comes down on the road that is really there
local function snap(shot)
	if shot.snapped or shot.kind then
		return
	end
	shot.snapped = true
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local skip = { stage, player.Character }
	for _, name in { "PlayerCars", "Traffic", "YangonStreetLife", "Pedestrians" } do
		local o = workspace:FindFirstChild(name)
		if o then
			table.insert(skip, o)
		end
	end
	rp.FilterDescendantsInstances = skip
	local worst, none = 0, 0
	for _, list in { shot.cars, shot.props, shot.people } do
		for _, c in list do
			if c.act == "cable" then
				continue -- (he hangs in the air)
			end
			local off, sorted = {}, {}
			for i, k in c.path do
				local hit = workspace:Raycast(V3(k[2], k[3] + 4, k[4]), V3(0, -9, 0), rp)
				if hit then
					off[i] = hit.Position.Y - k[3]
					table.insert(sorted, off[i])
				else
					none += 1
				end
			end
			if #sorted > 0 then
				table.sort(sorted)
				local mid = sorted[(#sorted + 1) // 2]
				for i, k in c.path do
					local d = off[i] or mid
					d = if abs(d - mid) > 0.6 then mid else d -- (a kerb, a drain: not the road)
					worst = if abs(d) > abs(worst) then d else worst
					k[3] += d
				end
				c.way = wayOf(c.path, c.stop)
			end
		end
	end
	if worst ~= 0 or none > 0 then
		say(string.format("shot %d: moved to the real road, at most %.2f studs%s", shot.n, worst, if none > 0 then ", NO GROUND under " .. none .. " points" else ""))
	end
	-- what stands between the camera and the car or the man (only what rays can see; look for wires yourself)
	local seen = {}
	for i = 0, 8 do
		local t = shot.from + (shot.to - shot.from) * i / 8
		if shot.cam and (shot.cars[1] or shot.prison) and shot.n ~= 9 then
			local from, to = shot.camPos(t), subject(shot, t) + V3(0, 2, 0)
			local hit = workspace:Raycast(from, (to - from) * 0.9, rp)
			if hit and not seen[hit.Instance] then
				seen[hit.Instance] = true
				say(string.format("shot %d at %.2f: %s stands between the camera and what it films", shot.n, t, hit.Instance.Name))
			end
		end
	end
end

---------------------------------------------------------------------
-- begin, prepare, stop
---------------------------------------------------------------------
local job = 0 -- (a newer order ends an older one)
local function new(class, props0)
	local o = Instance.new(class)
	for k, v in props0 do
		if k ~= "Parent" then
			o[k] = v
		end
	end
	o.Parent = props0.Parent
	return o
end
local function begin()
	if S.mode ~= "off" then
		return true
	end
	if not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
		say("get out of the car (or press DRIVE and get out) first: the film needs you on foot")
		return false
	end
	camera = workspace.CurrentCamera
	for _, k in { "CameraType", "CFrame", "Focus", "FieldOfView", "CameraSubject" } do
		local was = camera[k]
		later(function()
			camera[k] = was
		end)
	end
	stage = new("Folder", { Name = "FilmStage", Parent = workspace })
	black = new("ScreenGui", { Name = "FilmBlack", DisplayOrder = 1000, IgnoreGuiInset = true, ResetOnSpawn = false, Parent = gui })
	cover = new("Frame", { Name = "Black", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = black })
	for _, s in DATA.shots do
		if s.kind == "logo" then
			logo = new("ImageLabel", { Name = "Logo", BackgroundTransparency = 1, Image = s.image, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(s.wide, s.wide), Visible = false, Parent = cover })
			new("UIScale", { Name = "Scale", Parent = logo })
		end
	end
	quiet = new("ScreenGui", { Name = "FilmQuiet", Enabled = false, ResetOnSpawn = false, Parent = gui })
	for _, name in { "PreviewHour", "PreviewRain" } do
		putAttr(workspace, name, workspace:GetAttribute(name))
	end
	putAttr(player, "TrafficOff", player:GetAttribute("TrafficOff"))
	hideWords()
	hideSelf()
	S.mode = "load"
	RunService:BindToRenderStep("Film", Enum.RenderPriority.Last.Value + 10, guard(step))
	local conns = {
		RunService.PreRender:Connect(guard(function()
			if S.shot and S.mode ~= "off" then
				aim() -- (once more: whatever else wrote the camera in this frame)
				for _, c in S.shot.cars do
					drawDoors(c, S.t)
				end
			end
		end)),
		RunService.PreSimulation:Connect(guard(function()
			if S.shot and S.mode ~= "off" then
				for _, p in S.shot.people do
					drawPerson(p, S.t + (if S.mode == "play" then S.dt * FILM.speed else 0))
				end
			end
		end)),
	}
	later(function()
		RunService:UnbindFromRenderStep("Film")
		for _, c in conns do
			c:Disconnect()
		end
	end)
	return true
end

-- behind black: hour, traffic, place, cast. Then the first frame stands
local function prepare(shot, t, after)
	S.mode = "load"
	S.until_ = nil
	dark(true)
	if shot.kind == "logo" then
		enter(shot)
		S.t = t
		return
	end
	-- (the shots that follow without a break must be ready now too)
	local chain = { shot }
	while S.list and S.list[S.i + #chain] and direct(chain[#chain], S.list[S.i + #chain]) do
		table.insert(chain, S.list[S.i + #chain])
	end
	for _, s in chain do
		cast(s)
	end
	S.t = t
	enter(shot)
	dark(true)
	local changed = false
	if shot.hour then
		changed = workspace:GetAttribute("PreviewHour") ~= shot.hour
		workspace:SetAttribute("PreviewHour", shot.hour)
	end
	workspace:SetAttribute("PreviewRain", false)
	if shot.kind == "crate" then
		if not crateStart(shot) then
			return
		end
		local stop = os.clock() + 20
		while (not crate or not crate.t or crate.t < t - shot.start) and os.clock() < stop do
			RunService.Heartbeat:Wait()
			if crate and crate.t and crate.t >= shot.from - shot.start then
				break
			end
		end
		return
	end
	local list = { V3(table.unpack(DATA.places[shot.place])) }
	for _, s in after or {} do
		local p = s.place and V3(table.unpack(DATA.places[s.place]))
		if p and not table.find(list, p) then
			table.insert(list, p)
		end
	end
	server("go", list, 15)
	for i = #chain, 1, -1 do
		local s = chain[i]
		if s.kind ~= "logo" then
			enter(s)
			settle(s, s.to, 15, 0.8)
			snap(s)
		end
	end
	settle(shot, t, 15, if shot.traffic == "on" then 8 elseif changed then 2 else 0.8)
	if shot.kind == "atm" then
		handStart(shot)
		task.wait(0.6) -- (its camera flies there)
	end
end
local function order()
	job += 1
	return job
end
local function check(n)
	local shot = shots[n]
	assert(shot, "there are shots 1 to " .. #shots)
	return shot
end

function FILM.still(n, t)
	local shot = check(n)
	local mine = order()
	if not begin() then
		return "not on foot"
	end
	S.list = nil
	t = clamp(t or shot.from, shot.from, shot.to - 0.001)
	prepare(shot, if shot.kind then shot.from else t)
	if mine ~= job then
		return "another order came"
	end
	if shot.kind == "crate" or shot.kind == "atm" then
		S.until_, S.mode = t, "play"
		local stop = os.clock() + 15
		while S.mode == "play" and os.clock() < stop do
			RunService.Heartbeat:Wait()
		end
	else
		S.t, S.mode = t, "still"
	end
	dark(false)
	task.wait(0.3)
	say(string.format("still %d at %.3f is ready", n, S.t))
	return FILM.log()
end
function FILM.shot(n, wait)
	local shot = check(n)
	local mine = order()
	task.spawn(function()
		if not begin() then
			return
		end
		S.list = nil
		prepare(shot, shot.from)
		if mine ~= job then
			return
		end
		if not crate then
			task.wait(wait or 1)
		end
		dark(false)
		S.mode = "play"
		say(string.format("shot %d plays", n))
		while mine == job and S.mode == "play" do
			RunService.Heartbeat:Wait()
		end
		if mine == job then
			say(string.format("shot %d is over (black)", n))
		end
	end)
	return "shot " .. n .. " gets ready, _G.FILM.log() tells when"
end
function FILM.all(wait)
	local mine = order()
	task.spawn(function()
		if not begin() then
			return
		end
		S.list, S.i = shots, 1
		local first = true
		while mine == job and S.i <= #shots do
			local shot, began = shots[S.i], os.clock()
			prepare(shot, shot.from, shots)
			if mine ~= job then
				return
			end
			if first then
				task.wait(wait or 1)
				first = false
			else
				say(string.format("black for %.1f s before shot %d (cut it out)", os.clock() - began, shot.n))
			end
			dark(false)
			S.mode = "play"
			while mine == job and S.mode == "play" do
				RunService.Heartbeat:Wait()
			end
			S.i += 1
		end
		if mine == job then
			say("the film is over (black). _G.FILM.stop() gives everything back")
		end
	end)
	return "the film gets ready, _G.FILM.log() tells how far it is"
end

function FILM.stop()
	order()
	if S.mode == "off" then
		return "nothing to give back"
	end
	S.mode = "off"
	try("the crate", crateStop)
	try("the hand game", handStop)
	try("the traffic", cityBack)
	try("the prison", jailAway)
	for _, c in cars do
		if c then
			c.root.CFrame, c.root.AssemblyLinearVelocity = AWAY, Vector3.zero
			for _, k in { "EngOn", "Siren", "Lights" } do
				attr(c.model, k, false)
			end
			attr(c.model, "Beam", "off")
			attr(c.model, "Smoke", 0)
			c.driver = nil
		end
	end
	if S.expoOurs then
		Lighting.ExposureCompensation, S.expoOurs = S.expo, nil
	end
	lamp = nil
	table.clear(glared)
	while #undo > 0 do -- the last thing first
		try("giving back", table.remove(undo))
	end
	for _, o in { stage, black, quiet } do
		o:Destroy()
	end
	table.clear(cars)
	table.clear(props)
	table.clear(people)
	jail = nil
	S.shot, S.list, S.until_ = nil, nil, nil
	task.spawn(server, "back", nil, 5)
	return "everything is back"
end
function FILM.done()
	FILM.stop()
	server("clean", nil, 5)
	_G.FILM = nil
	return "everything is back and the stage is gone"
end
-- for the test without Studio (test_trailer.py)
FILM.inside = { S = S, cameraOf = cameraOf, bodyOf = bodyOf, shots = shots, cars = cars, props = props, people = people, groundOf = groundOf, piecesOf = piecesOf, posed = posed, poseOf = poseOf, getaway = getaway, subject = subject, anims = DATA.anims }
_G.FILM = FILM
return "film player ready: " .. #shots .. " shots. First _G.FILM.still(5, 10.5)"
