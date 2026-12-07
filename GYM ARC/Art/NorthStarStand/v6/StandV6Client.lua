-- StandV6Client (StarterPlayerScripts, 7 Dec 2026, worker north-star): the North Star stand v6, client only.
-- Owner: "all of them should float the same not like individually and also slower pace like a chill pace",
-- "our one look old-roblox style and not modern" (Gym League: one neon colour on dark glass, soft wispy VFX).
-- Runtime animation of meshes placed in Edit (workspace.Gym.NorthStarStandV6, vault GYM ARC/Art/NorthStarStand/v6):
--   * ONE shared bob clock for every Float piece (boards, stats, header, shards): period 4.6 s, 0.3 studs, sine.
--     FaceCam pieces also turn to the camera by YAW only (smoothed, never tilting).
--   * Spin pieces (the two swirl portals) turn slowly on their facing axis; their particle discs + arm-tip trails ride along.
--   * Wispy lightning = Beams (bolt texture) from a swirl to the deck now and then (never with Reduced Motion).
--   * LOD: past 60 studs the swirl meshes, trails and emitters switch off (the stand stays); past 120 nothing runs.
--   * The BUY prompt = the Store's buy (PlayerAction LimitedBuy); the header shows the LIVE stock + the REAL end time.
--   * The shown body (YouMannequin from AuraStandClient, or the Mannequin) does a double-biceps flex every ~5 s with the
--     North Star lift kit (LiftFX.Preview quiet). Joints are AnimationConstraint on the avatar copy (Motor6D on R6 rigs).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- (founder: no "Infinite yield" warnings) wait with timeouts and exit quietly if the stand isn't in this place / stream
local gym = workspace:WaitForChild("Gym", 30)
local stand = gym and gym:WaitForChild("NorthStarStand", 30)
local V6 = gym and gym:WaitForChild("NorthStarStandV6", 30)
if not (stand and V6) then return end
local KEY = V6:GetAttribute("LimitedKey") or "NorthStar"
local NEAR, FAR = 60, 120
local BOB_PERIOD, BOB_AMP = 4.6, 0.3

local THEME, Limiteds = nil, nil
pcall(function() THEME = require(ReplicatedStorage.Shared.UI.Theme) end)
pcall(function() Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds) end)
local function calm(): boolean
	if not THEME or not THEME.ReducedMotion then return false end
	local ok, v = pcall(THEME.ReducedMotion)
	return ok and v == true
end

-- movers: every Float / Spin model, its Edit-time pivot as the base
local movers = {}
for _, m in ipairs(V6:GetDescendants()) do
	if m:IsA("Model") and (m:GetAttribute("Float") or m:GetAttribute("Spin")) then
		local lv = m:GetPivot().LookVector
		table.insert(movers, { m = m, base = m:GetPivot(), yaw = math.atan2(-lv.X, -lv.Z), baseYaw = math.atan2(-lv.X, -lv.Z) })
	end
end
-- LOD set: swirl meshes, trails, emitters, beams
local lodParts, lodFx = {}, {}
for _, d in ipairs(V6:GetDescendants()) do
	if d:IsA("BasePart") and d:GetAttribute("Lod") then table.insert(lodParts, { p = d, t = d.Transparency }) end
	if d:IsA("ParticleEmitter") or d:IsA("Trail") then table.insert(lodFx, d) end
end
local near = true
local function setNear(on: boolean)
	if on == near then return end
	near = on
	for _, e in ipairs(lodParts) do e.p.Transparency = if on then e.t else 1 end
	for _, f in ipairs(lodFx) do f.Enabled = on end
end

-- bolts: Beams already placed (Edit) with Enabled = false; flash one now and then
local bolts = {}
for _, b in ipairs(V6:GetDescendants()) do if b:IsA("Beam") and b:GetAttribute("Bolt") then table.insert(bolts, b) end end
local function flashBolt()
	if #bolts == 0 or calm() or not near then return end
	local b = bolts[math.random(1, #bolts)]
	b.CurveSize0 = (math.random() - 0.5) * 3
	b.CurveSize1 = (math.random() - 0.5) * 3
	b.TextureSpeed = math.random() * 4 - 2
	b.Enabled = true
	task.delay(0.12, function() b.Enabled = false end)
	task.delay(0.2, function() if near then b.Enabled = true end end)
	task.delay(0.34, function() b.Enabled = false end)
end

-- header: live stock + real end time
local header = V6:FindFirstChild("HeaderGui", true)
local buyPad = V6:FindFirstChild("BuyPad")
local prompt = buyPad and buyPad:FindFirstChildWhichIsA("ProximityPrompt", true)
local buyGui = buyPad and buyPad:FindFirstChild("BuyGui", true)
local function endsText(): string
	local item = Limiteds and Limiteds.ByKey and Limiteds.ByKey[KEY]
	local t = item and item.endsAt
	if not t then return "" end
	local left = math.max(0, math.floor(t - workspace:GetServerTimeNow()))
	local d, h, m = left // 86400, (left % 86400) // 3600, (left % 3600) // 60
	if left <= 0 then return "ENDED" end
	if d > 0 then return string.format("ENDS IN %dd %dh", d, h) end
	if h > 0 then return string.format("ENDS IN %dh %dm", h, m) end
	return string.format("ENDS IN %dm", math.max(m, 1))
end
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
	local ends = header and header:FindFirstChild("Ends", true)
	if ends then ends.Text = if on then endsText() else "" end
	if prompt then prompt.Enabled = on end
	if buyGui then
		local big = buyGui:FindFirstChild("Big", true)
		if big then big.Text = if on then (big:GetAttribute("OnText") or "BUY 799") elseif state == "ended" then "ENDED" else "SOLD OUT" end
	end
	local glow = buyPad and buyPad:FindFirstChild("BuyNeon", true)
	if glow then glow.Color = if on then Color3.fromHex("#2BFF6A") else Color3.fromHex("#8A8F99") end
end
paint()
for _, s in ipairs({ "_State", "_Left", "_Stock" }) do
	ReplicatedStorage:GetAttributeChangedSignal("Limited_" .. KEY .. s):Connect(paint)
end
task.spawn(function() while true do task.wait(30) paint() end end) -- countdown minutes
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
if prompt then
	prompt.Triggered:Connect(function()
		if ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_State") ~= "on" or not Remotes then return end
		-- (8 Dec, store-design) the LIMITED window (buy, gift, stats, live preview) when it exists; raw LimitedBuy otherwise
		local pa = Remotes:FindFirstChild("PlayerAction")
		if pa then pa:FireServer("ShopEvent", { event = "StandPrompt" }) end
		local ui = ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("UI")
		local mod = ui and ui:FindFirstChild("LimitedShop")
		if mod then
			local ok, LS = pcall(require, mod)
			if ok and LS and LS.Open and LS.Open(KEY) then return end
		end
		if pa then pa:FireServer("LimitedBuy", KEY) end
	end)
end

-- lift: double-biceps flex + the North Star lift kit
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
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Anchored, p.CanCollide, p.Massless = false, false, true end
	end
	local hum = b:FindFirstChildOfClass("Humanoid")
	local an = hum and hum:FindFirstChildOfClass("Animator")
	if an then an:Destroy() end
	for _, m in ipairs(b:GetDescendants()) do
		if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
			if m:IsA("AnimationConstraint") then m.IsKinematic = true end -- rigid: no sag once the limbs are unanchored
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
local SH_R, SH_L = CFrame.Angles(0, 0, math.rad(50)), CFrame.Angles(0, 0, math.rad(-50))
local function pose(j, k: number, shake: number)
	if not (j and j.rs and j.ls) then return end
	local wob = CFrame.Angles(0, 0, math.rad(math.sin(os.clock() * 30) * 1.5 * shake))
	if j.r15 then
		j.rs.Transform = CFrame.new():Lerp(SH_R, k) * wob
		j.ls.Transform = CFrame.new():Lerp(SH_L, k) * wob
		if j.re then j.re.Transform = CFrame.Angles(0, 0, math.rad(95) * k) end
		if j.le then j.le.Transform = CFrame.Angles(0, 0, math.rad(-95) * k) end
	else
		j.rs.Transform = CFrame.Angles(0, 0, math.rad(150) * k) * wob
		j.ls.Transform = CFrame.Angles(0, 0, math.rad(-150) * k) * wob
	end
end
local function envelope(t: number): (number, number)
	if t < 0.5 then local u = t / 0.5 return 1 - (1 - u) ^ 3, 0 end
	if t < 2.0 then return 1, math.clamp((t - 0.5) / 0.6, 0, 1) end
	if t < 2.7 then local u = (t - 2.0) / 0.7 return 1 - u * u * (3 - 2 * u), 0 end
	return 0, 0
end
local liftT, nextLift = -1, os.clock() + 2

local clock, nextBolt = 0, os.clock() + 3
RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local eye = cam.CFrame.Position
	local dist = (stand:GetPivot().Position - eye).Magnitude
	if dist > FAR then setNear(false) return end
	setNear(dist <= NEAR)
	local slow = calm()
	local k = if slow then 0.5 else 1
	clock += dt * k
	local bob = math.sin(clock * 2 * math.pi / BOB_PERIOD) * BOB_AMP -- ONE shared phase for every Float piece
	for _, mv in ipairs(movers) do
		local m, base = mv.m, mv.base
		if m:GetAttribute("Float") then
			local pos = base.Position + Vector3.new(0, bob, 0)
			if m:GetAttribute("FaceCam") then
				local d = Vector3.new(eye.X - pos.X, 0, eye.Z - pos.Z)
				if d.Magnitude > 0.5 then
					local want = math.atan2(-d.X, -d.Z)
					local diff = (want - mv.yaw + math.pi) % (2 * math.pi) - math.pi
					mv.yaw += diff * math.min(1, dt * 3)
				end
				m:PivotTo(CFrame.new(pos) * CFrame.Angles(0, mv.yaw, 0))
			elseif m:GetAttribute("Turn") then -- shards: slow turn about up
				m:PivotTo(CFrame.new(pos) * CFrame.Angles(0, clock * 0.35, 0) * base.Rotation)
			else
				m:PivotTo(base + Vector3.new(0, bob, 0))
			end
		elseif m:GetAttribute("Spin") and near then
			m:PivotTo(base * CFrame.Angles(0, 0, clock * m:GetAttribute("Spin")))
		end
	end
	local now = os.clock()
	if now >= nextBolt then
		nextBolt = now + 2.8 + math.random() * 3.5
		flashBolt()
	end
	if now >= nextLift then
		nextLift = now + (if slow then 7 else 5)
		local b = body()
		if b and b.Parent then
			liftT = 0
			if LiftFX and LiftFX.Preview and not slow and near then pcall(LiftFX.Preview, b, "NorthStar", true) end
		end
	end
	if liftT >= 0 then
		local b = body()
		local j = b and jointsOf(b)
		liftT += dt * k
		local kk, shake = envelope(liftT)
		pose(j, kk, if slow then 0 else shake)
		if liftT > 2.8 then liftT = -1 pose(j, 0, 0) end
	end
end)
