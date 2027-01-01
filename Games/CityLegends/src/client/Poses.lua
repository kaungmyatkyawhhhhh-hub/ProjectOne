--[[
	Poses (client, 1 Jan 2027, owner: "almost everything needs animation"): what a body does with its hands, drawn on top of the walk.
	The numbers: shared/PoseData. No animation files: key poses, and the arms and legs are bent so that the hand is really on the thing
	and the feet stay on the ground (R15 of any size; R6: straight arms and legs).
	  Poses.play(who, name, at?)   one move (PoseData.Act); at = the thing in the world. A new one takes the old one's place
	  Poses.stop(who)              let go, softly          Poses.cut(who)   gone at once (a punch, a hit)
	  Poses.hold(who, name?, weld?) something in his hands (PoseData.Hold) until hold(who, nil); weld = what ties it to his chest
	  Poses.aim(who, at?)          where the hose points    Poses.tip(who)   the end of it, in the world
	It starts by itself: every prompt, the bag getting heavier (attribute Loot), the bank's trolley (Push), handcuffs (Cuffed), getting
	out of the own car; for other players also Doing and Holds (server/Doing, server/Work). The player is never held: walking ends it.
	Second set (1 Jan): flinch and stun by themselves from Punched and Stunned; Poses.sip(who) = what he holds goes to his mouth;
	  Poses.figure(model, up, own?) a body made on this machine: give the answer wherever a player goes (.speed = how fast it walks);
	  Poses.forget(figure) before it is destroyed; Poses.also[word] = fn(who, place) for a word of Doing that is no pose
	Nothing runs while nobody poses; who is off the screen or more than 120 studs away is not drawn, and with nobody left to draw no
	frame is used at all (looked at again five times a second). Tests and pictures: build/swarm35/anim, build/swarm35/anim2.
]]

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local D = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PoseData"))

local Poses = {}
Poses.low = false -- (a weak phone: only bodies close by)

local player = Players.LocalPlayer
local V3, CF, A, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local ZERO, BACK, FRONT = V3(0, 0, 0), V3(0, 0, 1), V3(0, 0, -1)
Poses.also = {} :: { [string]: (Player, Vector3) -> () }
Poses.endPunch = nil :: ((Model) -> ())? -- (client/Punch: a fist that is hit itself stops)
local LONG = { Shotgun = true, Smg = true, Rifle = true } -- (client/ToolFx has both arms then)

---------------------------------------------------------------------
-- the keys, made flat once: 1 drop 2 fwd 3 side 4 hip 5 waist 6 yaw 7 roll 8 head 9 LF 10 RF 11 Rw 12 Lw
---------------------------------------------------------------------
local NAMES = { "drop", "fwd", "side", "hip", "waist", "yaw", "roll", "head", "LF", "RF", "Rw", "Lw" }
type Key = { t: number, way: string?, n: { number }, R: any, L: any }
local flat: { [string]: { Key } } = {}
local function keysOf(name: string): { Key }
	local list = flat[name]
	if not list then
		list = {}
		local R, L = { 1, -1, 0 }, { -1, -1, 0 }
		for i, k in D.Act[name].keys do
			local n = {}
			for c, what in NAMES do
				n[c] = k[what] or 0
			end
			R, L = k.R or R, k.L or L
			list[i] = { t = k.t, way = k.way, n = n, R = R, L = L }
		end
		flat[name] = list
	end
	return list
end
local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

---------------------------------------------------------------------
-- a body: its joints and how long it is
---------------------------------------------------------------------
-- a joint's name, R15 or R6 -> what it is here
local JOINT = {
	Root = "root", RootJoint = "root", Waist = "waist", Neck = "neck",
	RightShoulder = "shR", RightElbow = "elR", RightWrist = "wrR", LeftShoulder = "shL", LeftElbow = "elL", LeftWrist = "wrL",
	RightHip = "hipR", RightKnee = "knR", RightAnkle = "anR", LeftHip = "hipL", LeftKnee = "knL", LeftAnkle = "anL",
	["Right Shoulder"] = "shR", ["Left Shoulder"] = "shL", ["Right Hip"] = "hipR", ["Left Hip"] = "hipL",
}
-- p0 = where it sits in the part above, turn = its own directions there, rest = the part below as it hangs without any pose
type Joint = { j: any, motor: boolean, p0: Vector3, turn: CFrame, back: CFrame, rest: CFrame, base: CFrame?, wrote: CFrame?, cur: CFrame }
type Limb = { u: Vector3, v: Vector3? }
type Move = { name: string, t: number, at: Vector3?, k: number, off: boolean, side: number, push: Vector3? }
type Held = { name: string, k: number, off: boolean, t: number, weld: any, mine: Instance?, aim: Vector3?, sip: number? }
type Body = { seen: boolean?, who: any, character: Model, root: BasePart, hum: any, j: { [string]: Joint }, r15: boolean, floor: number, size: number, limb: { [string]: Limb }, foot: { [string]: Vector3 }, move: Move?, held: Held?, old: Held?, tip: Vector3? }
local bodies: { [any]: Body } = {}
local figures: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- (bodies made here: a Player has no .hum, asking is an error)
local running: RBXScriptConnection? = nil

local function joints(character: Model): { [string]: Joint }
	local list: { [string]: Joint } = {}
	for _, d in character:GetDescendants() do
		local name = JOINT[d.Name]
		if name then
			local c0, c1 = nil :: CFrame?, nil :: CFrame?
			if d:IsA("Motor6D") then
				c0, c1 = d.C0, d.C1
			elseif d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
				c0, c1 = d.Attachment0.CFrame, d.Attachment1.CFrame
			end
			if c0 and c1 then
				local turn = c0.Rotation
				list[name] = { j = d, motor = d:IsA("Motor6D"), p0 = c0.Position, turn = turn, back = turn:Inverse(), rest = turn * c1:Inverse(), cur = CFrame.identity }
			end
		end
	end
	return list
end

local function bodyOf(who: any): Body?
	local character: Model? = who.Character
	local hum: any = figures[who] and who.hum or character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not character or not hum or not root then
		return nil
	end
	local b = bodies[who]
	if b and b.character == character then
		return b
	end
	local j = joints(character)
	if not (j.root and j.shR and j.shL and j.hipR and j.hipL) then
		return nil
	end
	local r15 = j.waist ~= nil and j.elR ~= nil and j.elL ~= nil and j.knR ~= nil and j.knL ~= nil and j.anR ~= nil and j.anL ~= nil
	if j.waist and not r15 then
		return nil -- (a body that isn't whole)
	end
	local limb: { [string]: Limb }, foot: { [string]: Vector3 } = {}, {}
	local low = if r15 then j.root.p0 + j.root.rest.Position else j.root.p0 -- the hips' part in the body's own space, standing
	for _, s in { "R", "L" } do
		local sh, hip = j["sh" .. s], j["hip" .. s]
		if r15 then
			local el, wr = j["el" .. s], j["wr" .. s]
			local hand = character:FindFirstChild(if s == "R" then "RightHand" else "LeftHand") :: BasePart?
			local grip = hand and hand:FindFirstChild(if s == "R" then "RightGripAttachment" else "LeftGripAttachment") :: Attachment?
			local palm = if grip then grip.CFrame.Position elseif hand then V3(0, -hand.Size.Y / 2, 0) else ZERO
			limb["arm" .. s] = { u = sh.rest * el.p0, v = if wr then el.rest * (wr.p0 + wr.rest * palm) else el.rest * V3(0, -0.8, 0) }
			limb["leg" .. s] = { u = hip.rest * j["kn" .. s].p0, v = j["kn" .. s].rest * j["an" .. s].p0 }
			foot[s] = low + hip.p0 + limb["leg" .. s].u + (limb["leg" .. s].v :: Vector3)
		else
			limb["arm" .. s] = { u = sh.rest * V3(0, -0.85, 0) }
			limb["leg" .. s] = { u = hip.rest * V3(0, -1, 0) }
			foot[s] = low + hip.p0 + limb["leg" .. s].u
		end
	end
	local arm = limb.armR
	local long = arm.u.Magnitude + (if arm.v then arm.v.Magnitude else 0)
	b = {
		who = who, character = character, root = root, hum = hum, j = j, r15 = r15, limb = limb, foot = foot,
		floor = if r15 then hum.HipHeight + root.Size.Y / 2 else 3 + hum.HipHeight,
		size = if r15 then long / 1.918 else 1, -- (1.918: the plain blocky avatar's arm)
	}
	return b
end

---------------------------------------------------------------------
-- bending an arm or a leg so that its end comes to d (seen from the shoulder or the hip)
---------------------------------------------------------------------
local function axes(x: Vector3, z: Vector3): CFrame
	local X = x.Unit
	local Z = z - X * X:Dot(z)
	Z = if Z.Magnitude > 0.001 then Z.Unit else X:Cross(Vector3.yAxis).Unit
	return CFrame.fromMatrix(ZERO, X, Z:Cross(X), Z)
end
-- bend: 1 = an elbow (the lower part comes forward), -1 = a knee. ref = the side of the limb that should look to `pole`
local function reach(limb: Limb, d: Vector3, bend: number, ref: Vector3, pole: Vector3): (CFrame, number)
	local u, v = limb.u, limb.v
	local p, angle = u, 0
	if v then
		-- |u + Rx(angle) v| = |d|
		local a, b = u.Y * v.Y + u.Z * v.Z, u.Z * v.Y - u.Y * v.Z
		local want = (d:Dot(d) - u:Dot(u) - v:Dot(v)) / 2 - u.X * v.X
		local open = math.acos(math.clamp(want / math.sqrt(a * a + b * b), -1, 1))
		angle = math.atan2(b, a) + bend * math.min(open, 2.5)
		p = u + A(angle, 0, 0) * v
	end
	return axes(d, pole) * axes(p, ref):Inverse(), angle
end

---------------------------------------------------------------------
-- reading and writing a joint (the walk writes it every frame, except for bodies far away: then our own last pose is still there and
-- must not be added to itself)
---------------------------------------------------------------------
local function read(b: Body)
	for _, q in b.j do
		local t = q.j.Transform
		if not q.base or t ~= q.wrote then
			q.base = t
		end
		q.cur = q.base :: CFrame
	end
	-- (the trolley's room leans him by this joint itself: client/TrolleyRoom)
	local r = b.j.root
	if r.motor then
		local c0 = r.j.C0
		r.p0, r.turn = c0.Position, c0.Rotation
		r.back = r.turn:Inverse()
		r.rest = r.turn * r.j.C1:Inverse()
	end
end
local function write(b: Body)
	for _, q in b.j do
		q.j.Transform = q.cur
		q.wrote = q.j.Transform
	end
end
local function add(q: Joint?, turn: CFrame)
	if q then
		q.cur = q.back * turn * q.turn * q.cur
	end
end
local function set(q: Joint?, turn: CFrame, k: number)
	if q and k > 0 then
		local to = q.back * turn * q.turn
		q.cur = if k >= 1 then to else q.cur:Lerp(to, k)
	end
end
-- the part below a joint, when the part above it is at `up`
local function below(up: CFrame, q: Joint): CFrame
	return up * CF(q.p0) * q.turn * q.cur * q.back * q.rest
end
local function rest(b: Body)
	for _, q in b.j do
		if q.base and q.j.Transform == q.wrote then
			q.j.Transform = q.base
		end
		q.base, q.wrote = nil, nil
	end
end

---------------------------------------------------------------------
-- drawing
---------------------------------------------------------------------
-- everything one frame wants of the body, both layers together
local sum = table.create(10, 0)
local function bodyPart(b: Body, k: number, n: { number }, mirror: number)
	sum[1] += n[1] * k
	sum[2] += n[2] * k
	sum[3] += n[3] * k * mirror
	sum[4] += n[4] * k
	sum[5] += n[5] * k
	sum[6] += n[6] * k * mirror
	sum[7] += n[7] * k * mirror
	sum[8] += n[8] * k
	sum[9] += (if mirror > 0 then n[9] else n[10]) * k
	sum[10] += (if mirror > 0 then n[10] else n[9]) * k
end

-- an arm to a place in the body's own space; chest = where the chest is now
local function arm(b: Body, s: string, chest: CFrame, at: Vector3, k: number)
	local sh, el = b.j["sh" .. s], b.j["el" .. s]
	if k <= 0.001 then
		return
	end
	local d = chest:PointToObjectSpace(at) - sh.p0
	if d.Magnitude < 0.05 then
		return
	end
	local out = if s == "R" then 1 else -1
	-- (the elbow points down, a little out and back)
	local turn, angle = reach(b.limb["arm" .. s], d, 1, BACK, V3(0.35 * out, -1, 0.5))
	set(sh, turn, k)
	set(el, A(angle, 0, 0), k)
	set(b.j["wr" .. s], CFrame.identity, k)
end

local function leg(b: Body, s: string, hips: CFrame, forward: number, k: number)
	local hip = b.j["hip" .. s]
	local goal = b.foot[s] + V3(0, 0, -forward)
	local d = hips:PointToObjectSpace(goal) - hip.p0
	local turn, angle = reach(b.limb["leg" .. s], d, -1, FRONT, hips:VectorToObjectSpace(FRONT))
	set(hip, turn, k)
	set(b.j["kn" .. s], A(angle, 0, 0), k)
	local an = b.j["an" .. s]
	if an then -- the sole stays flat
		set(an, (hips.Rotation * turn * A(angle, 0, 0)):Inverse(), k)
	end
end

local function number3(t: any, k: number): Vector3
	return V3(t[1] * k, t[2] * k, t[3] * k)
end

-- a hand's place in a key -> the body's own space
local function placeOf(b: Body, m: Move, h: any, aim: Vector3?): Vector3
	local x, y, z, space = h[1] * b.size * m.side, h[2] * b.size, h[3] * b.size, h[4]
	if space == "aim" and aim then
		return aim + V3(x, y, z)
	elseif space == "thing" and aim then
		return aim
	elseif space == "floor" or space == "thing" then
		return V3(x, h[2] * b.size - b.floor, z)
	end
	return V3(x, y, z)
end

-- how fast it goes over the ground (a figure is anchored: its maker says it)
local function velocity(b: Body): Vector3
	return if figures[b.who] then V3(0, 0, b.who.speed) else b.root.AssemblyLinearVelocity
end

local now = table.create(12, 0)
local SIP = 0.9 -- s: up in 0.3, there until 0.55, down
local BEND = { 1.05, 0.1, 0, 36, 32, 0, 0, 0, 0.35, -0.35 } -- down to something at his feet
local function draw(b: Body, dt: number)
	local v = velocity(b)
	local walks = math.clamp(math.sqrt(v.X * v.X + v.Z * v.Z) / 4, 0, 1) -- (then the legs are the walk's own)
	local m, h = b.move, b.held
	read(b)
	for i = 1, 10 do
		sum[i] = 0
	end
	local aim: Vector3? = nil
	local rAt, lAt, rk, lk = ZERO, ZERO, 0, 0
	local over = 0 -- how much the move covers what he holds
	if m then
		local act = D.Act[m.name]
		local keys = keysOf(m.name)
		local i = 1
		while i < #keys - 1 and m.t >= keys[i + 1].t do
			i += 1
		end
		local a, c = keys[i], keys[i + 1]
		local k = math.clamp((m.t - a.t) / (c.t - a.t), 0, 1)
		k = if c.way == "in" then k * k elseif c.way == "out" then 1 - (1 - k) * (1 - k) else k * k * (3 - 2 * k)
		for n = 1, 12 do
			now[n] = a.n[n] + (c.n[n] - a.n[n]) * k
		end
		if m.at then
			local p = b.root.CFrame:PointToObjectSpace(m.at)
			local far = math.sqrt(p.X * p.X + p.Z * p.Z)
			if m.name == "grab" and (p.Z > 0.3 * b.size or far > 3.5 * b.size) then
				p = V3(0.55 * b.size, 1.05 * b.size - b.floor, -1.5 * b.size) -- (not there: as if it lay before him)
			elseif p.Z > 0.3 * b.size or p.Magnitude > 14 then -- (behind him, or he is somewhere else by now: before his chest)
				p = V3(0.3 * b.size * m.side, 0.1, -1.7 * b.size)
			elseif far > 2.3 * b.size and m.name ~= "grab" then -- (too far for an arm: towards it)
				p = V3(p.X / far * 2.3 * b.size, math.clamp(p.Y, -1, 1.6) * b.size, p.Z / far * 2.3 * b.size)
			end
			aim = p
			local w = math.max(now[11], now[12]) * m.k
			if act.face or m.name == "getin" then
				local off = math.clamp(math.deg(math.atan2(-p.X, -p.Z)), -50, 50)
				sum[6] += off * 0.6 * w
			end
			if act.face then
				-- down to what is low (1.9 = as far as the hand comes without bending)
				local deep = math.clamp((1.9 * b.size - (p.Y + b.floor)) / (1.6 * b.size), 0, 1) * w
				if deep > 0 then
					bodyPart(b, deep, BEND, 1)
				end
				local short = math.clamp((math.sqrt(p.X * p.X + p.Z * p.Z) - 1.6 * b.size) / (0.7 * b.size), 0, 1) * w
				sum[4] += 7 * short
				sum[2] += 0.22 * short
				sum[9] += 0.25 * short
			end
		end
		rAt = placeOf(b, m, a.R, aim):Lerp(placeOf(b, m, c.R, aim), k)
		lAt = placeOf(b, m, a.L, aim):Lerp(placeOf(b, m, c.L, aim), k)
		rk, lk = now[11] * m.k, now[12] * m.k
		local push = m.push
		if push then -- (where the fist came from: back, forward, or over to the side)
			local z, x = push.Z, push.X
			now[4] *= z
			now[5] *= z
			now[8] *= if z < 0 then z * 0.6 else z
			now[7] = now[7] * m.side - 16 * x * now[11]
			now[6] *= 0.6 + 0.4 * math.abs(z)
			now[7] *= m.side -- (bodyPart turns it back)
		end
		if m.side < 0 then
			rAt, lAt, rk, lk = lAt, rAt, lk, rk
		end
		if act.light then -- (what he holds stays in his hands)
			if h then
				rk, lk = 0, 0
			end
		else
			over = m.k * smooth(math.min(m.t, act.time - m.t) / 0.1)
		end
		bodyPart(b, m.k, now, m.side)
	end
	local H = if h then D.Hold[h.name] else nil
	local hk = if h then smooth(h.k) * (1 - over) else 0
	local swing, sip = 0, 0
	if h and H then
		for c = 1, 10 do
			now[c] = H[NAMES[c]] or 0
		end
		if H.sweep then
			swing = math.sin(h.t / H.sweep[3] * math.pi * 2)
			now[6] -= H.sweep[2] * swing
			now[3] += 0.12 * swing
		end
		if H.mouth and h.sip then -- (the head goes back a little for the last of it)
			sip = smooth(math.min(h.sip / 0.3, (SIP - h.sip) / 0.35))
			now[8] -= 12 * sip
		end
		bodyPart(b, hk, now, 1)
		if H.on == "ground" and b.size > 1 then -- (the thing is no taller for a tall man: he bends)
			sum[5] += (b.size - 1) * 70 * hk
		end
	end

	-- the body: hips, chest, head. Somebody who walks keeps his hips and legs, and bends in the back instead
	local stand, size = 1 - walks, b.size
	local drop, hip = sum[1] * stand * size, sum[4] * stand
	local waist = A(0, rad(sum[6]), 0) * A(-rad(math.min(sum[5] + sum[4] * walks * 0.5, 62)), 0, 0) * A(0, 0, rad(sum[7]))
	local shift = CF(sum[3] * stand * size, -drop, -sum[2] * stand * size)
	local tilt = A(-rad(hip), 0, 0)
	local low: CFrame
	if b.r15 then
		add(b.j.root, shift * tilt)
		low = below(CFrame.identity, b.j.root)
		add(b.j.waist, waist)
	else -- (R6: one body that turns about its hips: straight legs can't bend)
		local all = tilt * waist
		add(b.j.root, CF(V3(0, -1, 0) - all * V3(0, -1, 0)) * all)
		low = below(CFrame.identity, b.j.root)
	end
	local chest = if b.r15 then below(low, b.j.waist) else low
	-- (the head keeps half of the bend and looks to where he works)
	local turned = tilt * waist
	add(b.j.neck, turned:Inverse():Lerp(CFrame.identity, 0.35) * A(-rad(sum[8]), 0, 0))

	if not b.r15 then -- (a straight leg put forward doesn't reach the ground)
		sum[9] *= 0.4
		sum[10] *= 0.4
	end
	local legs = math.clamp(sum[1] * 4 + math.abs(sum[2]) * 4 + math.abs(sum[3]) * 4 + sum[4] / 8 + math.abs(sum[9]) * 4 + math.abs(sum[10]) * 4 + (if b.r15 then 0 else math.abs(sum[5]) / 8 + math.abs(sum[6]) / 8), 0, 1) * stand
	if legs > 0 then
		leg(b, "R", low, sum[10] * size, legs)
		leg(b, "L", low, sum[9] * size, legs)
	end

	-- what he holds, and the hands on it
	if h and H then
		local thing: CFrame? = nil
		if H.at then
			local t = H.turn
			local turn = if t then A(rad(t[1]), rad(t[2]), rad(t[3])) else CFrame.identity
			if H.on == "chest" then
				local at = number3(H.at, size)
				if sip > 0 then
					at = at:Lerp(number3(H.mouth, size), sip)
					turn *= A(rad(H.tilt) * sip, 0, 0)
				end
				if H.shake and h.aim then
					at += V3(math.noise(h.t * 9, 1), math.noise(h.t * 9, 5), math.noise(h.t * 9, 9)) * H.shake * 2
				end
				thing = chest * CF(at) * turn
				if H.aims then -- (level, or to where the hose points; never further round than a body turns)
					local d = if h.aim then b.root.CFrame:VectorToObjectSpace(h.aim - b.root.Position).Unit else FRONT
					local yaw = math.clamp(math.atan2(-d.X, -d.Z), -0.7, 0.7)
					thing = CF((thing :: CFrame).Position) * A(0, yaw, 0) * A(math.clamp(math.asin(math.clamp(d.Y, -1, 1)), -0.6, 0.7), 0, 0)
				end
			else
				thing = CF(H.at[1] * size + (if H.sweep then H.sweep[1] * swing else 0), H.at[2] - b.floor, H.at[3] * math.clamp(size, 0.8, 1)) * A(0, 0, if H.sweep then -0.16 * swing else 0) * turn
			end
		end
		if thing and h.weld and h.weld.Parent then
			h.weld.C0 = chest:Inverse() * thing
		end
		b.tip = if thing and H.tip then b.root.CFrame * (thing * number3(H.tip, 1)) else nil
		for _, s in { "R", "L" } do
			if H[s] then
				local at = number3(H[s], 1)
				arm(b, s, chest, if thing then thing * at else at, hk)
			end
		end
	end
	if m then
		arm(b, "R", chest, rAt, rk)
		arm(b, "L", chest, lAt, lk)
	end
	write(b)
end

---------------------------------------------------------------------
-- every frame, after the animations and before the physics, only while somebody poses
---------------------------------------------------------------------
-- he turns to what he touches: only the own body, only while it stands, never with the camera locked to it
local function face(b: Body, at: Vector3, dt: number)
	if b.who ~= player or b.hum.MoveDirection.Magnitude > 0.1 or b.root.Anchored or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		return
	end
	local p = b.root.CFrame:PointToObjectSpace(at)
	local off = math.atan2(-p.X, -p.Z)
	if math.abs(off) > 0.15 and p.X * p.X + p.Z * p.Z > 0.5 and p.Magnitude < 60 then
		b.root.CFrame *= A(0, off * math.min(1, dt * 18), 0)
	end
end

local function dropThing(h: Held?)
	if h and h.mine then
		h.mine:Destroy()
		h.mine = nil
	end
end

-- near enough, and in front of the camera (a little more than the picture is wide)
function Poses.near(at: Vector3): boolean
	local cam = workspace.CurrentCamera
	return cam ~= nil and (cam.CFrame.Position - at).Magnitude <= (if Poses.low then D.NearLow else D.Near)
end
function Poses.seen(at: Vector3): boolean
	local cam = workspace.CurrentCamera
	if not cam or not Poses.near(at) then
		return false
	end
	local p = cam.CFrame:PointToObjectSpace(at)
	local ahead = -p.Z + 5
	return ahead > 0 and math.abs(p.X) < ahead * 1.9 + 5 and math.abs(p.Y) < ahead * 1.1 + 6
end

local wake: () -> ()
local seenAt = 0
local function frame(dt: number)
	local look, any = false, false
	seenAt -= dt
	if seenAt <= 0 then
		seenAt, look = 0.2, true
	end
	for who, b in bodies do
		local m, h = b.move, b.held
		if look or b.seen == nil then
			local seen = Poses.seen(b.root.Position)
			if b.seen and not seen then
				rest(b)
			end
			b.seen = seen
		end
		any = any or b.seen == true
		if who.Character ~= b.character or not b.character.Parent or b.hum.Health <= 0 or b.hum.SeatPart then
			if b.character.Parent then
				rest(b)
			end
			dropThing(h)
			bodies[who] = nil
			continue
		end
		if m then
			local act = D.Act[m.name]
			m.t += dt
			if act.loop and not m.off and m.t >= act.loop[2] then
				m.t -= act.loop[2] - act.loop[1]
			end
			if act.still and m.t > 0.05 and not m.off then
				local v = velocity(b)
				m.off = v.X * v.X + v.Z * v.Z > 12 or (who == player and b.hum.MoveDirection.Magnitude > 0.1)
			end
			if act.face and m.at and not m.off and m.t < 0.3 then
				face(b, m.at, dt)
			end
			m.k = math.clamp(m.k + (if m.off then -dt / 0.12 else dt / 0.05), 0, 1)
			if m.t >= act.time or (m.off and m.k <= 0) then
				b.move = nil
				if m.name ~= "stun" and who:GetAttribute("Stunned") then -- (hit meanwhile: he still sways)
					b.move = { name = "stun", t = 0.3, at = nil, k = 0.3, off = false, side = 1 }
				end
				m = b.move
			end
		end
		if h then
			h.t += dt
			h.k = math.clamp(h.k + (if h.off then -dt else dt) / 0.16, 0, 1)
			if h.sip then
				h.sip += dt
				if h.sip >= SIP then
					h.sip = nil
				end
			elseif h.mine and who ~= player and D.Hold[h.name].mouth and h.t % 1.8 < dt and h.t > 1 then
				h.sip = 0 -- (somebody else's: his own game beats the time, this one only has to look like it)
			end
			if h.aim then
				face(b, h.aim, dt * 0.4)
			end
			if h.off and h.k <= 0 then
				dropThing(h)
				b.held, h, b.tip = nil, nil, nil
			end
		end
		if m or h then
			if b.seen then
				draw(b, dt)
			end
		else
			rest(b)
			bodies[who] = nil
		end
	end
	if running and not any then
		running:Disconnect()
		running = nil
		if next(bodies) ~= nil then -- (somebody poses where nobody looks)
			task.delay(0.2, wake)
		end
	end
end
-- five times a second instead of every frame: the clocks go on, nothing is drawn, until somebody is seen
local asleep = false
function wake()
	asleep = false
	if running or next(bodies) == nil then
		return
	end
	for _, b in bodies do
		if Poses.seen(b.root.Position) then
			running = RunService.PreSimulation:Connect(frame)
			seenAt = 0
			return
		end
	end
	frame(0.2)
	if next(bodies) ~= nil and not running and not asleep then
		asleep = true
		task.delay(0.2, wake)
	end
end

local function start(b: Body)
	bodies[b.who] = b
	b.seen = Poses.seen(b.root.Position)
	if not b.seen then
		if not running and not asleep then
			asleep = true
			task.delay(0.2, wake)
		end
	elseif not running then
		running = RunService.PreSimulation:Connect(frame)
	end
end

---------------------------------------------------------------------
-- asking for it
---------------------------------------------------------------------
local function may(who: any): Body?
	local b = bodyOf(who)
	if not b or b.hum.Health <= 0 or b.hum.SeatPart or who:GetAttribute("Rope") or who:GetAttribute("PrisonRide") then
		return nil
	end
	local tool = b.character:FindFirstChildOfClass("Tool")
	if tool and LONG[tool.Name] then
		return nil
	end
	-- (never a whole crowd at once: others wait their turn)
	if who ~= player and not (figures[who] and who.own) and not bodies[who] then
		local n = 0
		for _ in bodies do
			n += 1
		end
		if n >= (if Poses.low then D.MostLow else D.Most) then
			return nil
		end
	end
	if who ~= player and not Poses.near(b.root.Position) then
		return nil
	end
	return b
end

function Poses.play(who: any, name: string, at: Vector3?, late: number?)
	local act = D.Act[name]
	local b = if act then may(who) else nil
	if not b or who:GetAttribute("Cuffed") or (who:GetAttribute("Stunned") and not act.free) then
		return
	end
	local side = 1
	if act.mirror and at then
		side = if b.root.CFrame:PointToObjectSpace(at).X >= 0 then 1 else -1
	end
	b.move = { name = name, t = late or 0, at = at, k = if act.ready then 0.5 else 1, off = false, side = side }
	start(b)
end

-- a figure of this machine: a model with the joints of an avatar, anchored, without a Humanoid (client/WorkPeople)
local NOBODY = V3(0, 0, 0)
function Poses.figure(model: Model, up: number, own: boolean?): any
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local who = {
		Character = model, own = own == true, speed = 0,
		hum = { Health = 100, HipHeight = up - root.Size.Y / 2, MoveDirection = NOBODY },
		GetAttribute = function()
			return nil
		end,
	}
	figures[who] = true
	return who
end
function Poses.forget(who: any)
	local b = who and bodies[who]
	if b then
		rest(b)
		bodies[who] = nil
	end
end

-- a sip or a bite: what he holds is at his mouth after 0.3 s
function Poses.sip(who: any)
	local b = bodies[who]
	if b and b.held and D.Hold[b.held.name].mouth then
		b.held.sip = 0
	end
end

-- push = the attribute Punched: the way the fist throws him
local flip = 1
local function flinch(who: Player, push: Vector3)
	local b = bodyOf(who)
	if not b or push.Magnitude < 0.1 then
		return
	end
	if Poses.endPunch then
		Poses.endPunch(b.character)
	end
	Poses.play(who, "flinch")
	local now_ = bodies[who]
	if now_ and now_.move and now_.move.name == "flinch" then
		flip = -flip -- (the other shoulder each time)
		now_.move.side, now_.move.push = flip, b.root.CFrame:VectorToObjectSpace(push.Unit)
	end
end

function Poses.stop(who: any)
	local b = bodies[who]
	if b and b.move then
		b.move.off = true
	end
end

function Poses.cut(who: any)
	local b = bodies[who]
	if b and b.move then
		b.move = nil
		rest(b)
	end
end

function Poses.hold(who: any, name: string?, weld: any?, mine: Instance?)
	local old = bodies[who]
	if not name or not D.Hold[name] then
		if old and old.held then
			old.held.off = true
			old.held.weld = nil
			dropThing(old.held)
		end
		return
	end
	local b = may(who)
	if not b then
		if mine then
			mine:Destroy()
		end
		return
	end
	local was = b.held
	dropThing(was)
	b.held = { name = name, k = if was then was.k else 0, off = false, t = if was and was.name == name then was.t else 0, weld = weld, mine = mine }
	start(b)
end

function Poses.aim(who: Player, at: Vector3?)
	local b = bodies[who]
	if b and b.held then
		b.held.aim = at
	end
end

function Poses.tip(who: Player): Vector3?
	local b = bodies[who]
	return if b and b.held and not b.held.off then b.tip else nil
end

-- the next stroke begins now (the sound of the mop)
function Poses.beat(who: Player)
	local b = bodies[who]
	local h = b and b.held
	local sweep = h and D.Hold[h.name].sweep
	if h and sweep then
		h.t = (math.floor(h.t / (sweep[3] / 2) + 0.5) + 0.5) * sweep[3] / 2 -- (from the turn on one side to the other)
	end
end

---------------------------------------------------------------------
-- what starts by itself
---------------------------------------------------------------------
-- somebody else's hands: the thing of the job in them, made here
local othersThing: (Player) -> ()
function othersThing(who: Player)
	local name = who:GetAttribute("Holds") :: any
	local kit = ReplicatedStorage:FindFirstChild("WorkKit")
	local src = if type(name) == "string" and kit then kit:FindFirstChild(name) else nil
	local b = if src then bodyOf(who) else nil
	local chest = b and (b.character:FindFirstChild("UpperTorso") or b.character:FindFirstChild("Torso"))
	if not src or not src:IsA("BasePart") or not b or not chest or not may(who) then
		Poses.hold(who, if who:GetAttribute("Push") then "Cart" else nil)
		if src and who.Parent then -- (he is far away or in his car now: looked at again, so long as he has it)
			task.delay(3, function()
				if who:GetAttribute("Holds") == name and not (bodies[who] and bodies[who].held) then
					othersThing(who)
				end
			end)
		end
		return
	end
	local p = src:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = chest :: BasePart, p, CF(0, -0.1, -1.55)
	w.Parent = p
	p.Parent = b.character
	Poses.hold(who, name :: any, w, p)
end

local function cuffs(who: Player)
	Poses.cut(who)
	local b = if who:GetAttribute("Cuffed") then bodyOf(who) else nil
	if not b then
		return
	end
	local best: Body?, bestD = nil, 10
	for _, p in Players:GetPlayers() do
		local o = if p ~= who and p:GetAttribute("Gun") == "cuffs" then bodyOf(p) else nil
		local d = if o then (o.root.Position - b.root.Position).Magnitude else math.huge
		if d < bestD then
			best, bestD = o, d
		end
	end
	if best then
		-- (his wrists come up before him: client/ToolFx)
		local to = best.root.Position - b.root.Position
		to = V3(to.X, 0, to.Z)
		Poses.play(best.who, "cuff", b.root.Position + (if to.Magnitude > 0.1 then to.Unit * math.min(1.5, to.Magnitude * 0.45) else ZERO) + V3(0, -0.1, 0))
	end
end

-- he stands beside his own car all at once: he has just got out of it
local function cameOut(who: Player, character: Model)
	for _ = 1, 20 do
		local b = bodyOf(who)
		local cars = workspace:FindFirstChild("PlayerCars")
		local car = cars and cars:FindFirstChild(who.Name)
		local body = car and car:IsA("Model") and car.PrimaryPart
		if b and body and b.character == character and (body.Position - b.root.Position).Magnitude < 10 then
			Poses.play(who, "getout", body.Position)
			return
		end
		task.wait(0.03)
		if who.Character ~= character then
			return
		end
	end
end

local function watch(who: Player)
	local loot = (who:GetAttribute("Loot") :: number?) or 0
	local grabbed = 0
	who:GetAttributeChangedSignal("Loot"):Connect(function()
		local n = (who:GetAttribute("Loot") :: number?) or 0
		local more = n > loot
		loot = n
		if more and os.clock() - grabbed > 0.3 and who.Character then
			grabbed = os.clock()
			local b = bodies[who]
			if not (b and b.move and b.move.name == "grab" and b.move.t < 0.3) then -- (Poses.play(.., "grab", at) came first: it knows where)
				Poses.play(who, "grab", nil, 0.07) -- (the sound is there already: the hand is there a moment later)
			end
		end
	end)
	who:GetAttributeChangedSignal("Punched"):Connect(function()
		local push = who:GetAttribute("Punched")
		if push then
			Poses.cut(who)
			if typeof(push) == "Vector3" then
				flinch(who, push)
			end
		end
	end)
	who:GetAttributeChangedSignal("Stunned"):Connect(function()
		if who:GetAttribute("Stunned") then
			Poses.cut(who)
			Poses.play(who, "stun")
		else
			local b = bodies[who]
			if b and b.move and b.move.name == "stun" then
				Poses.stop(who)
			end
		end
	end)
	who:GetAttributeChangedSignal("Cuffed"):Connect(function()
		cuffs(who)
	end)
	who:GetAttributeChangedSignal("Push"):Connect(function()
		local on = who:GetAttribute("Push") ~= nil
		local b = bodies[who]
		local has = b and b.held and not b.held.off and b.held.name == "Cart"
		if on ~= (has == true) then -- (it changes with every block he loads)
			Poses.hold(who, if on then "Cart" else nil)
		end
	end)
	local function stands(character: Model)
		task.spawn(cameOut, who, character)
		if who ~= player and who:GetAttribute("Holds") then
			task.delay(1, othersThing, who)
		end
	end
	who.CharacterAdded:Connect(stands)
	if who == player then
		return
	end
	-- (the own game knows these at once, the others hear them from the server)
	who:GetAttributeChangedSignal("Holds"):Connect(function()
		othersThing(who)
	end)
	who:GetAttributeChangedSignal("Doing"):Connect(function()
		local what, x, y, z = string.match((who:GetAttribute("Doing") :: string?) or "", "^(%a+)|([^|]+)|([^|]+)|([^|]+)")
		if what and Poses.also[what] then
			Poses.also[what](who, V3(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0))
		elseif what and D.Act[what] then
			Poses.play(who, what, V3(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0))
		else
			Poses.stop(who)
		end
	end)
	if who:GetAttribute("Holds") then
		othersThing(who)
	end
end

-- the own player's hand goes to the handle of this car (client/OnFoot)
function Poses.enter(car: any)
	local root = car.PrimaryPart
	if root then
		Poses.play(player, "getin", D.handle(root, car:GetAttribute("Eye")))
	end
end

function Poses.init()
	for _, p in Players:GetPlayers() do
		task.spawn(watch, p)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(who)
		dropThing(bodies[who] and bodies[who].held)
		bodies[who] = nil
	end)
	local function touches(name: string, prompt: ProximityPrompt)
		local b = bodyOf(player)
		if b then
			Poses.play(player, name, D.place(prompt, b.root.Position + V3(0, 0.3, 0)))
		end
	end
	-- a button goes in under the finger (small anchored plates only: a lift's call button), on this screen
	local pressed: { [BasePart]: boolean } = {}
	local function sink(prompt: ProximityPrompt)
		local p = prompt.Parent
		if not p or not p:IsA("BasePart") or not p.Anchored or pressed[p] or p.Transparency > 0.9 or math.max(p.Size.X, p.Size.Y, p.Size.Z) > 2 then
			return
		end
		local b = bodyOf(player)
		local s, home = p.Size, p.CFrame
		local axis = if s.X <= s.Y and s.X <= s.Z then home.RightVector elseif s.Z <= s.Y then home.LookVector else nil
		if not b or not axis then
			return
		end
		local way = if axis:Dot(b.root.Position - home.Position) > 0 then -axis else axis
		pressed[p] = true
		task.delay(D.Act.press.contact, function()
			local inn = home + way * math.min(0.07, math.min(s.X, s.Z) * 0.6)
			p.CFrame = inn
			task.delay(0.16, function()
				pressed[p] = nil
				if p.Parent and p.CFrame == inn then
					p.CFrame = home
				end
			end)
		end)
	end
	local holding = false
	ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
		holding = true
		touches("work", prompt)
	end)
	ProximityPromptService.PromptButtonHoldEnded:Connect(function()
		holding = false
		Poses.stop(player)
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		if not holding then
			touches("press", prompt)
			sink(prompt)
		end
	end)
end

return Poses
