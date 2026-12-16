-- TitleFly (16 Dec): the returning player's first-person walk-in (Config/TitleFly), driven by MenuClient.
--   TitleFly.Prepare()      streams the street, doors and hall in (call while loading; yields a few seconds)
--   TitleFly.Play(done)     the walk: eye-height path (Catmull-Rom through Keys, eased in / out over Seconds), a dip on
--                           every step (by distance walked, so it slows as you stop), sway and roll, the head glancing
--                           around (Glances); then done()
--   TitleFly.Hold()         standing still in the hall: a slow breath and a little look drift (until Stop)
--   TitleFly.Stop()         the camera is free again and hidden characters come back
-- Other characters near the runway are hidden on this screen while it runs (the NPC rivals stood in the shot); the
-- player's own character is MenuClient's to hide. Reduced Motion is MenuClient's call (it goes straight to Hold, still).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Cfg = require(script.Parent.Parent.Config.TitleFly)

local TitleFly = {}
local BIND = "TitleFlyCamera"
local token = 0
local hidden = nil
local hideConn = nil
local still = false
local player = Players.LocalPlayer

local function ease(t: number): number return 0.5 - 0.5 * math.cos(math.pi * math.clamp(t, 0, 1)) end
local function catmull(p0, p1, p2, p3, t)
	local t2, t3 = t * t, t * t * t
	return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end
local function along(index: number, u: number): Vector3
	local keys = Cfg.Keys
	local n = #keys
	local f = math.clamp(u, 0, 1) * (n - 1)
	local i = math.min(math.floor(f) + 1, n - 1)
	local p = function(k) return keys[math.clamp(k, 1, n)][index] end
	return catmull(p(i - 1), p(i), p(i + 1), p(i + 2), f - (i - 1))
end
-- the path's length (the steps: one dip per Stride studs walked)
local LENGTH = 0
do
	local last = along(1, 0)
	for k = 1, 100 do
		local p = along(1, k / 100)
		LENGTH += (p - last).Magnitude
		last = p
	end
end
local function glance(t: number): (number, number)
	local g = Cfg.Glances
	for k = 1, #g - 1 do
		local a, b = g[k], g[k + 1]
		if t <= b[1] then
			local s = ease((t - a[1]) / math.max(b[1] - a[1], 1e-3))
			return a[2] + (b[2] - a[2]) * s, a[3] + (b[3] - a[3]) * s
		end
	end
	local last = g[#g]
	return last[2], last[3]
end

local function hideOthers()
	if hidden then return end
	hidden = {}
	local a, b = Cfg.Keys[1][1], Cfg.Keys[#Cfg.Keys][2]
	local mid = Vector3.new((a.X + b.X) / 2, 0, (a.Z + b.Z) / 2)
	for _, h in ipairs(Workspace:GetDescendants()) do
		if h:IsA("Humanoid") and h.Parent and h.Parent:IsA("Model") and h.Parent ~= player.Character then
			local ok, pivot = pcall(function() return h.Parent:GetPivot().Position end)
			if ok and (Vector3.new(pivot.X, 0, pivot.Z) - mid).Magnitude < Cfg.HideNear then
				for _, d in ipairs(h.Parent:GetDescendants()) do
					if d:IsA("BasePart") or d:IsA("Decal") then table.insert(hidden, { part = d, was = (d :: any).LocalTransparencyModifier })
					elseif d:IsA("BillboardGui") and d.Enabled then d.Enabled = false table.insert(hidden, { tag = d }) end -- (their name tags)
				end
			end
		end
	end
	for _, path in ipairs(Cfg.HidePaths or {}) do
		local node: Instance? = Workspace
		for name in string.gmatch(path, "[^%.]+") do node = node and node:FindFirstChild(name) end
		if node then
			for _, d in ipairs(node:GetDescendants()) do
				if d:IsA("BasePart") or d:IsA("Decal") then table.insert(hidden, { part = d, was = (d :: any).LocalTransparencyModifier })
				elseif (d:IsA("SurfaceGui") or d:IsA("BillboardGui")) and d.Enabled then d.Enabled = false table.insert(hidden, { tag = d }) end
			end
		end
	end
	-- (NPC scripts put their own fade back every frame: held hidden each frame, like GrowthFX's ghosts)
	hideConn = RunService.RenderStepped:Connect(function()
		for _, g in ipairs(hidden) do if g.part and g.part.Parent then (g.part :: any).LocalTransparencyModifier = 1 end end
	end)
end
local function showOthers()
	if hideConn then hideConn:Disconnect() hideConn = nil end
	if hidden then
		for _, g in ipairs(hidden) do
			if g.tag then if g.tag.Parent then g.tag.Enabled = true end
			elseif g.part.Parent then (g.part :: any).LocalTransparencyModifier = g.was end
		end
		hidden = nil
	end
end

function TitleFly.Prepare()
	for _, at in ipairs(Cfg.StreamAt) do
		pcall(function() player:RequestStreamAroundAsync(at, 2) end)
	end
end

local function run(seconds: number, pose: (number, number) -> CFrame, done: (() -> ())?)
	token += 1
	local my = token
	local camera = Workspace.CurrentCamera
	pcall(function() RunService:UnbindFromRenderStep(BIND) end)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = pose(0, 0)
	local t0 = os.clock()
	RunService:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 1, function()
		if my ~= token then return end
		local elapsed = os.clock() - t0
		local t = elapsed / seconds
		camera.CFrame = pose(math.min(t, 1), elapsed)
		camera.Focus = CFrame.new(Cfg.Keys[#Cfg.Keys][1])
		if t >= 1 and done then
			local d = done
			done = nil
			task.defer(d)
		end
	end)
end

-- the head's own motion on top of where it walks / looks
local function headPose(eye: Vector3, target: Vector3, yaw: number, pitch: number, bobY: number, side: number, roll: number, nod: number): CFrame
	local base = CFrame.lookAt(eye, target)
	return (base + base.RightVector * side + Vector3.new(0, bobY, 0))
		* CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch + nod), 0, math.rad(roll))
end

function TitleFly.Play(done: (() -> ())?)
	hideOthers()
	local s = Cfg.Step
	run(Cfg.Seconds, function(t)
		local u = ease(t)
		local walked = u * LENGTH
		local phase = walked / s.Stride * math.pi -- one dip per step: |sin| goes 0 -> 1 -> 0 each step
		local step = math.abs(math.sin(phase))
		-- (the walk fades in over the first stud and a half and out as you stop: no bob while standing)
		local moving = math.clamp(walked / 1.5, 0, 1) * math.clamp((LENGTH - walked) / 1.5, 0, 1)
		local bobY = -(1 - step) * s.Dip * moving -- the foot lands: the head dips, then rises over the stride
		local side = math.sin(phase) * s.Sway * moving -- left step, right step
		local roll = math.sin(phase) * s.Roll * moving
		local nod = -(1 - step) * s.Pitch * moving
		local yaw, pitch = glance(t)
		return headPose(along(1, u), along(2, u), yaw, pitch, bobY, side, roll, nod)
	end, done)
end

-- standing in the hall; still = true (Reduced Motion): no breathing, no drift
function TitleFly.Hold(isStill: boolean?)
	hideOthers()
	still = isStill == true
	local h = Cfg.Hold
	local eye, target = Cfg.Keys[#Cfg.Keys][1], Cfg.Keys[#Cfg.Keys][2]
	local yaw0, pitch0 = glance(1)
	run(h.Seconds, function(_, elapsed)
		if still then return headPose(eye, target, yaw0, pitch0, 0, 0, 0, 0) end
		local breathe = math.sin(elapsed * 2 * math.pi / 4.2) * h.Breathe
		local yaw = yaw0 + math.sin(elapsed * 2 * math.pi / 11) * h.Drift
		local pitch = pitch0 + math.sin(elapsed * 2 * math.pi / 7.5) * h.Drift * 0.35
		return headPose(eye, target, yaw, pitch, breathe, 0, 0, 0)
	end, nil)
end

function TitleFly.Stop()
	token += 1
	pcall(function() RunService:UnbindFromRenderStep(BIND) end)
	showOthers()
end

-- (for checks) the camera at time t of the walk, no camera needed
function TitleFly.PoseAt(t: number): CFrame
	local s = Cfg.Step
	local u = ease(t)
	local walked = u * LENGTH
	local phase = walked / s.Stride * math.pi
	local step = math.abs(math.sin(phase))
	local moving = math.clamp(walked / 1.5, 0, 1) * math.clamp((LENGTH - walked) / 1.5, 0, 1)
	local yaw, pitch = glance(t)
	return headPose(along(1, u), along(2, u), yaw, pitch, -(1 - step) * s.Dip * moving, math.sin(phase) * s.Sway * moving,
		math.sin(phase) * s.Roll * moving, -(1 - step) * s.Pitch * moving)
end

return TitleFly
