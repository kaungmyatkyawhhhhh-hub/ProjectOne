-- StandV5Client (StarterPlayerScripts, 7 Dec 2026, worker north-star): stand v5 life, client only. Owner (Gym League set 2):
-- "those 3 things follow my camera (not up and down) only left and right ... float up and down ... glow like the frames"
-- + "u see those vfx, they look so great". Everything here is a runtime animation of meshes placed in Edit:
--   models with attribute FaceCam   turn to the camera by YAW only (smoothed, never tilting) and bob (BobAmp, BobPhase)
--   models with attribute Spin      spin around their own facing axis (rad/s)
--   models with attribute Bob       bob only (shards also turn slowly)
--   model  with attribute Pulse     the floor ring: slow glow pulse
--   V5.Bolts (template, hidden)     a light bolt drops to the base now and then (never with Reduced Motion)
--   V5.Sparks (template, hidden)    sparkles rise and fade around the mannequin
--   BuyPad ProximityPrompt "Buy"    = the Store's buy: PlayerAction LimitedBuy (the server reserves one, then prompts)
--   Header BillboardGui              live "left/stock" from LimitedService's ReplicatedStorage attributes (never fake)
--   the shown body (YouMannequin from AuraStandClient, or the Mannequin) curls every ~4 s with the North Star lift kit
-- Off past 120 studs. Reduced Motion: half speed, no bolts, no flashes. Vault: GYM ARC/Art/NorthStarStand/v5.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gym = workspace:WaitForChild("Gym")
local stand = gym:WaitForChild("NorthStarStand")
local V5 = gym:WaitForChild("NorthStarStandV5") -- (a sibling model: its BUY prompt must not be the stand's first prompt)
local KEY = V5:GetAttribute("LimitedKey") or "NorthStar"
local TPL = ReplicatedStorage:WaitForChild("GymAssets"):WaitForChild("StandV5FX")
local FAR = 120

local THEME = nil
pcall(function() THEME = require(ReplicatedStorage.Shared.UI.Theme) end)
local function calm(): boolean
	if not THEME or not THEME.ReducedMotion then return false end
	local ok, v = pcall(THEME.ReducedMotion)
	return ok and v == true
end

-- ===================================================================== movers (base pivots kept from Edit)
local movers = {}
for _, m in ipairs(V5:GetDescendants()) do
	if m:IsA("Model") and (m:GetAttribute("FaceCam") or m:GetAttribute("Spin") or m:GetAttribute("Bob") or m:GetAttribute("Pulse")) then
		local lv = m:GetPivot().LookVector
		table.insert(movers, { m = m, base = m:GetPivot(), yaw = math.atan2(-lv.X, -lv.Z), phase = m:GetAttribute("BobPhase") or math.random() * 6.28 })
	end
end
local pulseParts = {}
for _, mv in ipairs(movers) do
	if mv.m:GetAttribute("Pulse") then
		for _, p in ipairs(mv.m:GetDescendants()) do if p:IsA("BasePart") then table.insert(pulseParts, { p = p, t0 = p.Transparency }) end end
	end
end

-- ===================================================================== bolts + sparks (pools)
local fxFolder = Instance.new("Folder")
fxFolder.Name = "StandV5FX"
fxFolder.Parent = workspace
local boltT, sparkT = TPL:FindFirstChild("Bolt"), TPL:FindFirstChild("Spark")
local centre = V5:FindFirstChild("Centre") -- invisible part: the plinth top under the feet (sparks)
local boltBase = V5:FindFirstChild("BoltBase") -- invisible part: the dais top under the plinth (bolts)
local live = {}
local function spawnFx(template: Model, cf: CFrame, life: number, move)
	local c = template:Clone()
	for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Transparency = 1 end end
	c:PivotTo(cf)
	c.Parent = fxFolder
	table.insert(live, { c = c, t = 0, life = life, cf = cf, move = move,
		parts = (function() local t = {} for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then table.insert(t, p) end end return t end)() })
end
local function bolt()
	if not (boltT and boltBase) or calm() then return end
	local a = math.pi * (1.1 + math.random() * 0.8) -- (front half only: the back is the wall)
	local r = 3.4 + math.random() * 1.0
	local foot = boltBase.Position + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r * 0.7)
	local h = boltT:GetExtentsSize().Y
	local cf = CFrame.new(foot + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
	spawnFx(boltT, cf, 0.35, function(e, k)
		local a2 = if k < 0.12 then k / 0.12 elseif k < 0.3 then 1 elseif k < 0.42 then 0.2 elseif k < 0.55 then 1 else 1 - (k - 0.55) / 0.45
		for _, p in ipairs(e.parts) do p.Transparency = 1 - a2 * 0.95 end
		return e.cf
	end)
end
local function spark()
	if not (sparkT and centre) then return end
	local a = math.random() * math.pi * 2
	local r = 1.2 + math.random() * 2.6
	local p0 = centre.Position + Vector3.new(math.cos(a) * r, 0.5 + math.random() * 3, math.sin(a) * r)
	local rise = 2 + math.random() * 2
	local spin = (math.random() - 0.5) * 6
	local s0 = 0.5 + math.random() * 0.7
	spawnFx(sparkT, CFrame.new(p0), 1.6, function(e, k)
		local a2 = if k < 0.2 then k / 0.2 else 1 - (k - 0.2) / 0.8
		for _, p in ipairs(e.parts) do p.Transparency = 1 - a2 * 0.9 end
		local cam = workspace.CurrentCamera
		local pos = p0 + Vector3.new(0, rise * k, 0)
		local look = cam and Vector3.new(cam.CFrame.Position.X, pos.Y, cam.CFrame.Position.Z) or pos + Vector3.new(0, 0, -1)
		return CFrame.lookAt(pos, look) * CFrame.Angles(0, 0, spin * k)
	end)
	return s0
end

-- ===================================================================== BUY pad + header (live stock, never fake)
local Remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:FindFirstChild("Remotes", true)
local buyPad = V5:FindFirstChild("BuyPad")
local prompt = buyPad and buyPad:FindFirstChildWhichIsA("ProximityPrompt", true)
local buyGui = buyPad and buyPad:FindFirstChild("BuyGui", true)
local header = V5:FindFirstChild("HeaderGui", true)
local function paint()
	local state = ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_State")
	local left = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_Left"))
	local stock = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_Stock"))
	local on = state == "on"
	local count = header and header:FindFirstChild("Count", true)
	if count then
		count.Text = if on and left and stock then string.format("%d/%d", left, stock) elseif state == "soldout" then "SOLD OUT"
			elseif state == "ended" then "ENDED" else ""
	end
	if prompt then prompt.Enabled = on end
	local big = buyGui and buyGui:FindFirstChild("Big", true)
	if buyGui then
		for _, l in ipairs(buyGui:GetChildren()) do
			if l:IsA("TextLabel") then l.Text = if on then (big and big:GetAttribute("OnText") or "BUY 799") elseif state == "ended" then "ENDED" else "SOLD OUT" end
		end
	end
	local glow = buyPad and buyPad:FindFirstChild("BuyPad_BuyGlow", true)
	if glow then glow.Color = if on then Color3.fromHex("#39FF6A") else Color3.fromHex("#8A8F99") end
end
paint()
for _, s in ipairs({ "_State", "_Left", "_Stock" }) do
	ReplicatedStorage:GetAttributeChangedSignal("Limited_" .. KEY .. s):Connect(paint)
end
if prompt then
	prompt.Triggered:Connect(function()
		if ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_State") ~= "on" or not Remotes then return end
		local pa = Remotes:FindFirstChild("PlayerAction")
		if pa then
			pa:FireServer("ShopEvent", { event = "StandPrompt" })
			pa:FireServer("LimitedBuy", KEY)
		end
	end)
end

-- ===================================================================== lift loop (the shown body flexes with the North Star kit)
-- our lifts are procedural joint poses (LiftMotion / MachineClient), not animation ids: the stand does the same, a double-
-- biceps flex on the shoulder / elbow joints (Motor6D / AnimationConstraint .Transform), every ~4 s, while LiftFX plays the North Star kit (quiet).
local LiftFX = nil
pcall(function() LiftFX = require(ReplicatedStorage.Shared.VFX.LiftFX) end)
local rig, joints = nil, nil
local function body(): Model?
	return stand:FindFirstChild("YouMannequin") or stand:FindFirstChild("Mannequin")
end
local function jointsOf(b: Model)
	if rig == b and joints then return joints end
	rig, joints = b, {}
	for _, p in ipairs(b:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Anchored = false end -- (the root stays anchored; joints hold the rest)
	end
	local hum = b:FindFirstChildOfClass("Humanoid")
	local an = hum and hum:FindFirstChildOfClass("Animator")
	if an then an:Destroy() end -- (an Animator would reset Transform every frame)
	for _, m in ipairs(b:GetDescendants()) do
		if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
			local n = m.Name
			if n == "RightShoulder" or n == "Right Shoulder" then joints.rs = m
			elseif n == "LeftShoulder" or n == "Left Shoulder" then joints.ls = m
			elseif n == "RightElbow" then joints.re = m
			elseif n == "LeftElbow" then joints.le = m end
		end
	end
	joints.r15 = joints.re ~= nil
	return joints
end
local SH_R, SH_L = CFrame.Angles(0, 0, math.rad(50)), CFrame.Angles(0, 0, math.rad(-50)) -- arms out to the sides
local function pose(j, k: number, shake: number)
	if not (j and j.rs and j.ls) then return end
	local wob = CFrame.Angles(0, 0, math.rad(math.sin(os.clock() * 40) * 2 * shake))
	if j.r15 then
		j.rs.Transform = CFrame.new():Lerp(SH_R, k) * wob
		j.ls.Transform = CFrame.new():Lerp(SH_L, k) * wob
		local elR, elL = CFrame.Angles(0, 0, math.rad(95) * k), CFrame.Angles(0, 0, math.rad(-95) * k)
		if j.re then j.re.Transform = elR end
		if j.le then j.le.Transform = elL end
	else -- R6: no elbows; raise the arms up and in (a flex silhouette)
		j.rs.Transform = CFrame.Angles(0, 0, math.rad(150) * k) * wob
		j.ls.Transform = CFrame.Angles(0, 0, math.rad(-150) * k) * wob
	end
end
local liftT = -1 -- seconds into the current flex (-1 = resting)
local nextLift = os.clock() + 2
local function envelope(t: number): (number, number)
	if t < 0.35 then local u = t / 0.35 return 1 - (1 - u) ^ 3, 0 end
	if t < 1.75 then return 1, math.clamp((t - 0.35) / 0.6, 0, 1) end
	if t < 2.3 then local u = (t - 1.75) / 0.55 return 1 - u * u * (3 - 2 * u), 0 end
	return 0, 0
end

-- ===================================================================== frame loop
local tFx, nextBolt, nextSpark = 0, os.clock() + 3, 0
RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local eye = cam.CFrame.Position
	local near = (stand:GetPivot().Position - eye).Magnitude < FAR
	if not near then return end
	local slow = calm()
	local k = if slow then 0.5 else 1
	tFx += dt
	for _, mv in ipairs(movers) do
		local m, base = mv.m, mv.base
		local y = 0
		local amp = m:GetAttribute("BobAmp") or 0
		if amp > 0 then y = math.sin(tFx * (2 * math.pi / (m:GetAttribute("BobPeriod") or 3)) * k + mv.phase) * amp end
		local cf = base + Vector3.new(0, y, 0)
		if m:GetAttribute("FaceCam") then
			local d = Vector3.new(eye.X - base.X, 0, eye.Z - base.Z)
			if d.Magnitude > 0.5 then
				local want = math.atan2(-d.X, -d.Z) -- yaw so the board's front (-Z) points at the camera
				local diff = (want - mv.yaw + math.pi) % (2 * math.pi) - math.pi
				mv.yaw += diff * math.min(1, dt * 4)
			end
			cf = CFrame.new(cf.Position) * CFrame.Angles(0, mv.yaw, 0) -- (the install sets each pivot's LookVector = the board front)
		elseif m:GetAttribute("Spin") then
			cf = cf * CFrame.Angles(0, 0, tFx * m:GetAttribute("Spin") * k)
		elseif m:GetAttribute("Bob") then
			cf = cf * CFrame.Angles(0, tFx * 0.6 * k + mv.phase, 0)
		end
		m:PivotTo(cf)
	end
	if #pulseParts > 0 then
		local a = 0.5 + 0.5 * math.sin(tFx * 2 * k)
		for _, pp in ipairs(pulseParts) do pp.p.Transparency = math.clamp(pp.t0 + 0.35 * a, 0, 0.95) end
	end
	-- pools
	local now = os.clock()
	if now >= nextBolt then
		nextBolt = now + 2.5 + math.random() * 3
		bolt()
	end
	if now >= nextSpark then
		nextSpark = now + (if slow then 0.5 else 0.22)
		spark()
	end
	for i = #live, 1, -1 do
		local e = live[i]
		e.t += dt
		local kk = e.t / e.life
		if kk >= 1 then
			e.c:Destroy()
			table.remove(live, i)
		else
			local ok, cf = pcall(e.move, e, kk)
			if ok and cf then e.c:PivotTo(cf) end
		end
	end
	-- the lift
	if now >= nextLift then
		nextLift = now + (if slow then 6 else 4)
		local b = body()
		if b and b.Parent then
			liftT = 0
			if LiftFX and LiftFX.Preview and not slow then pcall(LiftFX.Preview, b, "NorthStar", true) end -- (quiet: no camera kick)
		end
	end
	if liftT >= 0 then
		local b = body()
		local j = b and jointsOf(b)
		liftT += dt * k
		local kk, shake = envelope(liftT)
		pose(j, kk, if slow then 0 else shake)
		if liftT > 2.4 then liftT = -1 pose(j, 0, 0) end
	end
end)
