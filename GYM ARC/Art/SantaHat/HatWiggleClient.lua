-- HatWiggleClient (6 Dec 2026, owner: "the part where it droops down can move like when u walk it also wiggles and when u jump
-- it wiggles too"). Every hat Handle tagged "WiggleHat" (the Santa hat, ReplicatedStorage.XmasItems.SantaHat) is ONE skinned
-- mesh with the bone chain Root > Bend > Tip > Pom (Art/SantaHat/build_santahat_smooth.py). Each frame the droop is a damped
-- pendulum pushed by the hat's own acceleration: torque = -(arm x accel) (walk steps, turns, jumps, landings), plus a small
-- walk sway. Client only (Bone.Transform is local), hats within 60 studs only; far hats rest straight.
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local TAG = "WiggleHat"
local GAIN = 0.0042      -- rad per (stud * stud/s^2): how far the tip lags an acceleration
local STIFF, DAMP = 95, 6.5  -- spring: ~1.5 wiggles a second, settles in about a second
local MAXA = 0.6         -- most the droop may swing (rad)
local MAXACC = 450       -- ignore teleports / respawns
local WEIGHT = { Bend = 0.3, Tip = 0.5, Pom = 0.3 } -- each child adds to its parent's turn

local state = {} -- [handle] = { bones, pos, vel, w, wv }

local function bonesOf(handle: BasePart)
	local root = handle:FindFirstChild("Root")
	local bend = root and root:FindFirstChild("Bend")
	local tip = bend and bend:FindFirstChild("Tip")
	local pom = tip and tip:FindFirstChild("Pom")
	if not (bend and tip and pom) then return nil end
	return { Bend = bend, Tip = tip, Pom = pom }
end
local function rest(s)
	for name in WEIGHT do s.bones[name].Transform = CFrame.identity end
	s.w, s.wv = Vector3.zero, Vector3.zero
end

CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(handle) state[handle] = nil end)

RunService.RenderStepped:Connect(function(dt)
	dt = math.clamp(dt, 1 / 240, 1 / 20)
	local cam = workspace.CurrentCamera
	local eye = if cam then cam.CFrame.Position else Vector3.zero
	local now = os.clock()
	for _, handle in CollectionService:GetTagged(TAG) do
		if not handle:IsA("BasePart") or not handle:IsDescendantOf(workspace) then continue end
		local s = state[handle]
		if not s then
			local bones = bonesOf(handle)
			if not bones then continue end
			s = { bones = bones, pos = handle.Position, vel = Vector3.zero, w = Vector3.zero, wv = Vector3.zero }
			state[handle] = s
		end
		local pos = handle.Position
		if (pos - eye).Magnitude > 60 then
			if s.w ~= Vector3.zero then rest(s) end
			s.pos, s.vel = pos, Vector3.zero
			continue
		end
		local vel = (pos - s.pos) / dt
		local acc = (vel - s.vel) / dt
		s.pos, s.vel = pos, vel
		if acc.Magnitude > MAXACC then acc = Vector3.zero end -- a teleport, not a step
		-- the droop's arm (bend -> pom) and the lag torque
		local arm = s.bones.Pom.WorldPosition - s.bones.Bend.WorldPosition
		local target = -arm:Cross(acc) * GAIN
		-- walking: a small up-down sway in step with the feet
		local flat = Vector3.new(vel.X, 0, vel.Z).Magnitude
		if flat > 2 then
			local side = arm:Cross(Vector3.yAxis)
			if side.Magnitude > 1e-3 then target += side.Unit * math.sin(now * 10) * math.min(flat / 16, 1) * 0.14 end
		end
		if target.Magnitude > MAXA then target = target.Unit * MAXA end
		-- damped spring toward the target (it overshoots a little: the wiggle)
		s.wv += ((target - s.w) * STIFF - s.wv * DAMP) * dt
		s.w += s.wv * dt
		if s.w.Magnitude > MAXA then s.w = s.w.Unit * MAXA end
		local angle = s.w.Magnitude
		for name, weight in WEIGHT do
			local bone = s.bones[name]
			if angle < 1e-4 then
				bone.Transform = CFrame.identity
			else
				-- the turn axis in the bone's own frame (its frame without this frame's turn)
				local frame = bone.WorldCFrame * bone.Transform:Inverse()
				bone.Transform = CFrame.fromAxisAngle(frame:VectorToObjectSpace(s.w / angle), angle * weight)
			end
		end
	end
end)
