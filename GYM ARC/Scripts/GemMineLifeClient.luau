--!nonstrict
-- GemMineLifeClient (30 Nov 2026; StarterPlayerScripts). Owner: "this part of the gem mine feels plain and boring".
-- The Gem Mine room's life on this screen, and only while you stand in the mine (GemMineGym.Zone): nothing runs outside it.
--   * the four mine carts roll round the rail loop (welded by the builder, so one CFrame a cart); they wait for you
--     when you stand close, so a cart never drives through a player
--   * (owner, 30 Nov: "not cozy or chill") the crystal lights and the geode breathe 12% in a wave that runs down the room
--     every 2.4 s (energy, never a strobe; off with Reduced Motion). The white lanterns and key lights hold steady
--   * the sound bed: a quiet cave tone, the geode's hum, the pool's trickle, the forge fire, the cart wheels (3D loops
--     that sit in GemMineGym.RoomDress.Sounds / the carts), plus a water drop every few seconds and a far pickaxe now and then
-- Everything it drives is placed by ServerStorage._Builders.GemRoomDress (vault GYM ARC/Scripts/GemRoomDress.luau).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local CART_SPEED = 4.5   -- studs a second
local WAIT_DIST = 7      -- a cart this close to you stops
-- the rail loop's centre line (x, z), measured from the rails
local LOOP = { { 126.75, 114.5 }, { 179.25, 114.5 }, { 184, 119.3 }, { 184, 140.3 }, { 179.25, 145 }, { 126.75, 145 }, { 122, 140.3 }, { 122, 119.3 } }
local segs, LEN = {}, 0
for i, a in LOOP do
	local b = LOOP[i % #LOOP + 1]
	local A, B = Vector3.new(a[1], 0, a[2]), Vector3.new(b[1], 0, b[2])
	table.insert(segs, { a = A, b = B, s0 = LEN, len = (B - A).Magnitude })
	LEN += (B - A).Magnitude
end
local function at(s: number): Vector3
	s %= LEN
	for _, g in segs do
		if s <= g.s0 + g.len then return g.a:Lerp(g.b, (s - g.s0) / g.len) end
	end
	return segs[1].a
end

local function gymNow(): Instance?
	local town = Workspace:FindFirstChild("Town")
	return town and town:FindFirstChild("GemMineGym")
end
local function inside(gym: Instance): boolean
	local zone = gym:FindFirstChild("Zone")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (zone and zone:IsA("BasePart") and root) then return false end
	local p = zone.CFrame:PointToObjectSpace(root.Position)
	return math.abs(p.X) <= zone.Size.X / 2 and math.abs(p.Y) <= zone.Size.Y / 2 and math.abs(p.Z) <= zone.Size.Z / 2
end

local conn: RBXScriptConnection? = nil
local loops: { Sound } = {}
local function fade(sound: Sound, to: number)
	TweenService:Create(sound, TweenInfo.new(1.5), { Volume = to }):Play()
end

local function start(gym: Instance)
	local dress = gym:FindFirstChild("RoomDress")
	if not dress then return end
	loops = {}
	local shots = { Drip = {}, Clink = {} }
	local carts, cartSounds, pulses = {}, {}, {}
	local seen = {}
	-- (the room streams in piece by piece: the far end can arrive seconds after you walk in, so this runs again every 3 s)
	local function collect()
		for _, d in dress:GetDescendants() do
			if seen[d] then continue end
			if d:IsA("Sound") then
				seen[d] = true
				if d.Looped then
					table.insert(loops, d) d.Volume = 0 d:Play() fade(d, d:GetAttribute("Vol") or 0.2)
				elseif shots[d:GetAttribute("Kind")] then
					table.insert(shots[d:GetAttribute("Kind")], d)
				end
			elseif d:IsA("PointLight") and d:GetAttribute("Pulse") and d:GetAttribute("Base") then
				seen[d] = true
				table.insert(pulses, d)
			end
		end
		local old = gym:FindFirstChild("CrystalsInside")
		for _, d in (if old then old:GetDescendants() else {}) do
			if not seen[d] and d:IsA("PointLight") and d:GetAttribute("Pulse") and d:GetAttribute("Base") then seen[d] = true table.insert(pulses, d) end
		end
		local track = gym:FindFirstChild("Track")
		for _, c in (if track then track:GetChildren() else {}) do
			if not seen[c] and c:IsA("Model") and c:GetAttribute("LoopS") and c.PrimaryPart then
				seen[c] = true
				table.insert(carts, { root = c.PrimaryPart, s = c:GetAttribute("LoopS"), off = c:GetAttribute("LoopOff"), y = c:GetAttribute("LoopY") })
				local snd = c.PrimaryPart:FindFirstChild("Wheels")
				if snd and snd:IsA("Sound") then
					table.insert(loops, snd) table.insert(cartSounds, snd)
					snd.Volume = 0 snd:Play() fade(snd, snd:GetAttribute("Vol") or 0.2)
				end
			end
		end
	end
	collect()

	local travelled, speed, t = 0, 1, 0
	local nextDrip, nextClink, nextScan = 2, 9, 3
	local rng = Random.new()
	local calm = game:GetService("GuiService").ReducedMotionEnabled
	conn = RunService.Heartbeat:Connect(function(dt)
		t += dt
		if t > nextScan then nextScan = t + 3 collect() end
		-- carts: all wait while you are close to one
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local near = false
		for _, c in carts do
			if root and c.root.Parent and (root.Position - c.root.Position).Magnitude < WAIT_DIST then near = true end
		end
		speed += ((if near then 0 else 1) - speed) * math.min(1, dt * 3)
		travelled += CART_SPEED * speed * dt
		for _, c in carts do
			if c.root.Parent then
				-- the cart sits between two points a wheelbase apart, so it turns through the corners
				local a, b = at(c.s + travelled - 1.3), at(c.s + travelled + 1.3)
				local p = Vector3.new((a.X + b.X) / 2, c.y, (a.Z + b.Z) / 2)
				c.root.CFrame = CFrame.lookAt(p, p + (b - a)) * c.off
			end
		end
		for _, s in cartSounds do s.PlaybackSpeed = 0.6 + 0.4 * speed end
		-- lights
		if not calm then
			for _, l in pulses do l.Brightness = l:GetAttribute("Base") * (1 + 0.12 * math.sin(2 * math.pi * (t / 2.4 - l:GetAttribute("Pulse")))) end
		end
		-- one-shots
		if t > nextDrip and #shots.Drip > 0 then
			nextDrip = t + rng:NextNumber(3, 8)
			local s = shots.Drip[rng:NextInteger(1, #shots.Drip)]
			s.PlaybackSpeed = rng:NextNumber(0.92, 1.08) s:Play()
		end
		if t > nextClink and #shots.Clink > 0 then
			nextClink = t + rng:NextNumber(14, 30)
			local s = shots.Clink[rng:NextInteger(1, #shots.Clink)]
			s.PlaybackSpeed = rng:NextNumber(0.94, 1.06) s:Play()
		end
	end)
end

local function stop()
	if conn then conn:Disconnect() conn = nil end
	for _, s in loops do
		if s.Parent then
			fade(s, 0)
			task.delay(1.6, function() if not conn and s.Parent then s:Stop() end end)
		end
	end
	loops = {}
end

while true do
	local gym = gymNow()
	local isIn = gym ~= nil and inside(gym)
	if isIn and not conn then
		local ok, err = pcall(start, gym)
		if not ok then warn("[GemMineLifeClient]", err) end
	elseif not isIn and conn then
		stop()
	end
	task.wait(0.5)
end
