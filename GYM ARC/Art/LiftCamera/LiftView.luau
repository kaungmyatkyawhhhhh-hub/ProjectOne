-- LiftView (23 Dec 2026): where the camera stands when you get on a machine. ReplicatedStorage.Shared.LiftView
-- Why: the bench view looked up from the feet end with the hips in the middle of the screen. Rule for every lift: the camera
-- never starts at the feet end of a lying body or right behind a bent-over one, never low, and the hips stay out of the
-- middle third of the screen (lying lifts). It turns ONCE as you get on; after that the camera is the player's own (owner,
-- 10 Dec: no camera system). Standing lifts are left alone unless the camera is right behind you.
-- Off switch: ReplicatedStorage attribute LiftView = false (MachineClient then uses its old bench view).
local LiftView = {}

-- az: degrees from the feet direction (180 = head end), up: degrees above the body, zoom: studs at a 5'0" body,
-- shift: the look point moves this far toward the head (scan_bench.py, scan_machines.py)
local SIDE = { az = 90, up = 30, zoom = 6, shift = 1.7 }
local TIP = { az = 90, up = 30, zoom = 6, shift = 2.6 } -- (the look point starts further back on these two)
LiftView.Lying = {
	BenchPress = { az = 170, up = 72, zoom = 7, shift = 0 },
	InclinePress = { az = 170, up = 74, zoom = 6.5, shift = 1.4 }, -- (onboarding, 23 Dec: from the side a rack post hid the face; scan_incline.py)
	LegPress = { az = 90, up = 20, zoom = 6, shift = 1 },
	Crunch = { az = 150, up = 50, zoom = 6, shift = 0.9 }, -- (Studio: the side view was half empty)
	HipThrust = SIDE, PushUp = TIP,
	LegCurl = { az = 90, up = 30, zoom = 5.2, shift = 0.9 }, -- (nearer: the weight stack stands just past the head)
	PlanchePushUp = { az = 90, up = 30, zoom = 6, shift = 3.6 }, -- (the animation moves the body forward over the hands)
}
-- placed upright, tipped forward by the animation: the head points where the root looks
local TIPPED = { PushUp = true, PlanchePushUp = true }
LiftView.Bent = { Squat = true, HackSquat = true, TruckPull = true, Deadlift = true, BarbellRow = true, SledPush = true, AtlasStone = true, TireFlip = true, KegToss = true,
	DB_Row = true, DB_GobletSquat = true, DB_Lunge = true, DB_RearDeltFly = true }
LiftView.MIN_ANGLE = 75 -- degrees the camera keeps from the feet end / from straight behind
LiftView.MIN_UP = 10

local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function unit(v) return if v.Magnitude > 1e-3 then v.Unit else Vector3.new(0, 0, 1) end

-- the direction no camera may stand in: the feet end (lying) or straight behind (bent over); nil = a lift we leave alone
function LiftView.BadSide(rootCF, pose)
	if TIPPED[pose] then return unit(flat(-rootCF.LookVector)) end
	if LiftView.Lying[pose] then return unit(flat(-rootCF.UpVector)) end
	if LiftView.Bent[pose] then return unit(flat(-rootCF.LookVector)) end
	return nil
end

-- the point Roblox's camera turns round: 1.5 up the root, more for a taller root part
function LiftView.Focus(rootCF, rootHeight, offset)
	return rootCF:PointToWorldSpace(Vector3.new(0, 1.5 + (rootHeight - 2) / 2, 0) + (offset or Vector3.zero))
end

-- views to try, best first: { eye, focus, offset (CameraOffset, root space), zoom }
function LiftView.Views(rootCF, rootHeight, pose, scale, camDir)
	local bad, spec, list = LiftView.BadSide(rootCF, pose), LiftView.Lying[pose], {}
	if not (bad and spec) then return list end
	local offset = if TIPPED[pose] then Vector3.new(0, 0, -spec.shift * scale) else Vector3.new(0, spec.shift * scale, 0)
	local focus = LiftView.Focus(rootCF, rootHeight, offset)
	local zoom, up = spec.zoom * (1 + (scale - 1) * 0.8), math.rad(spec.up)
	local right = CFrame.Angles(0, math.pi / 2, 0):VectorToWorldSpace(bad)
	local side = if flat(camDir):Dot(right) >= 0 then 1 else -1 -- the side you already look from first
	-- (at the bench a wider turn goes round a wall; from the side the other machines get a step toward the head)
	for _, turn in ipairs(if spec.az > 120 then { 0, -10, 10 } else { 0, 5, 10 }) do
		for _, s in ipairs({ side, -side }) do
			local a = math.rad(math.min(spec.az + turn, 180)) * s
			local dir = CFrame.Angles(0, a, 0):VectorToWorldSpace(bad) * math.cos(up) + Vector3.new(0, math.sin(up), 0)
			table.insert(list, { eye = focus + dir * zoom, focus = focus, offset = offset, zoom = zoom })
		end
	end
	return list
end

-- the check: { ok, angle (from the bad side), up, x, y (hips on the screen, -1..1), why }
function LiftView.Judge(camCF, fov, aspect, rootCF, pose, hips)
	local bad = LiftView.BadSide(rootCF, pose)
	if not bad then return { ok = true, why = "left alone" } end
	local look = camCF.LookVector
	local angle = math.deg(math.acos(math.clamp(unit(flat(-look)):Dot(bad), -1, 1)))
	local up = math.deg(math.asin(math.clamp(-look.Y, -1, 1)))
	local p, t = camCF:PointToObjectSpace(hips), math.tan(math.rad(fov / 2))
	local depth = math.max(-p.Z, 0.05)
	local x, y = p.X / (depth * t * aspect), p.Y / (depth * t)
	local why = {}
	if angle < LiftView.MIN_ANGLE then table.insert(why, string.format("%d degrees from the %s", angle, if LiftView.Lying[pose] then "feet end" else "back")) end
	if up < LiftView.MIN_UP and LiftView.Lying[pose] then table.insert(why, "camera low") end
	if LiftView.Lying[pose] and math.abs(x) < 1 / 3 and math.abs(y) < 1 / 3 then table.insert(why, "hips in the middle third") end
	return { ok = #why == 0, angle = angle, up = up, x = x, y = y, why = table.concat(why, "; ") }
end

-- ---- in the game ----
-- StageBodyClient writes CameraOffset twice a second (the body's own aim): it adds the attribute SHIFT, so mine stays.
local SHIFT = "LiftViewShift"
local held = nil -- { humanoid, shift, zoom, was, up, wasUp }: what to put back on Leave
local token = 0

local function zoomNow(camera) return (camera.CFrame.Position - camera.Focus.Position).Magnitude end
local function tiltNow(camera) return math.asin(math.clamp(-camera.CFrame.LookVector.Y, -1, 1)) end -- (0 = level, pi/2 = straight down)
-- (the limits come from StarterPlayer, not from the player: HeightCameraClient may be holding them for a moment)
local function zoomTo(player, zoom)
	token += 1
	local mine, base = token, game:GetService("StarterPlayer")
	local low, high = base.CameraMinZoomDistance, base.CameraMaxZoomDistance
	zoom = math.clamp(zoom, low, high)
	player.CameraMinZoomDistance = low
	player.CameraMaxZoomDistance = zoom
	player.CameraMinZoomDistance = zoom
	task.delay(0.6, function()
		if token ~= mine then return end
		player.CameraMinZoomDistance = low
		player.CameraMaxZoomDistance = high
	end)
end

function LiftView.Leave()
	local h = held
	held = nil
	if not h then return end
	if h.humanoid.Parent and h.humanoid:GetAttribute(SHIFT) then
		h.humanoid:SetAttribute(SHIFT, nil)
		h.humanoid.CameraOffset -= h.shift
	end
	-- the tilt and the zoom from before, unless you changed them yourself on the machine (onboarding, 23 Dec: after the bench
	-- the camera kept looking straight down); the direction stays
	local camera = workspace.CurrentCamera
	if camera and camera.CameraType == Enum.CameraType.Custom and h.wasUp and math.abs(tiltNow(camera) - h.up) < math.rad(6) then
		local focus, back = camera.Focus.Position, camera.CFrame.Position - camera.Focus.Position
		camera.CFrame = CFrame.lookAt(focus + (unit(flat(back)) * math.cos(h.wasUp) + Vector3.yAxis * math.sin(h.wasUp)) * back.Magnitude, focus)
	end
	if camera and camera.CameraType == Enum.CameraType.Custom and math.abs(zoomNow(camera) - h.zoom) < 0.5 then
		zoomTo(game:GetService("Players").LocalPlayer, h.was)
	end
end

-- upright on a cable / stack machine: only when the machine's own tower stands between you and the camera (at least two of
-- head, chest and hips hidden), the smallest turn that shows you; same height and zoom (Cable Woodchop, 23 Dec)
local function clearTower(model, character, root, camera)
	local focus = camera.Focus.Position
	local toCam = camera.CFrame.Position - focus
	-- the tower's own panels as boxes (its meshes don't answer rays): thin, over 1 wide and over 3 tall
	local panels = {}
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency < 0.5 then
			local d = { part.Size.X, part.Size.Y, part.Size.Z }
			table.sort(d)
			if d[1] < 1 and d[2] > 1 and d[3] > 3 then table.insert(panels, part) end
		end
	end
	local function crosses(part, from, to, pad)
		local a, b, half = part.CFrame:PointToObjectSpace(from), part.CFrame:PointToObjectSpace(to), part.Size / 2 + Vector3.new(pad, pad, pad)
		local near, far = 0, 1
		for _, k in ipairs({ "X", "Y", "Z" }) do
			local step = b[k] - a[k]
			if math.abs(step) < 1e-6 then
				if math.abs(a[k]) > half[k] then return false end
			else
				local t0, t1 = (-half[k] - a[k]) / step, (half[k] - a[k]) / step
				near, far = math.max(near, math.min(t0, t1)), math.min(far, math.max(t0, t1))
			end
		end
		return near < far
	end
	local walls = RaycastParams.new()
	walls.FilterType = Enum.RaycastFilterType.Exclude
	walls.FilterDescendantsInstances = { character, model }
	local function hidden(eye, pad) -- (pad: room for the posts beside the panels and your own width)
		local n = 0
		for _, y in ipairs({ 1.6, 0.4, -0.9 }) do
			local at = root.CFrame:PointToWorldSpace(Vector3.new(0, y, 0))
			for _, part in ipairs(panels) do
				if crosses(part, eye, at, pad) then n += 1 break end
			end
		end
		return n
	end
	if hidden(camera.CFrame.Position, 0) < 2 then return end
	-- (toward your front first)
	local first = if CFrame.Angles(0, math.rad(30), 0):VectorToWorldSpace(toCam):Dot(root.CFrame.LookVector) >= toCam:Dot(root.CFrame.LookVector) then 1 else -1
	for turn = 30, 180, 30 do
		for _, s in ipairs({ first, -first }) do
			local dir = CFrame.Angles(0, math.rad(turn) * s, 0):VectorToWorldSpace(toCam)
			local behind = unit(flat(dir)):Dot(unit(flat(-root.CFrame.LookVector))) > math.cos(math.rad(45)) -- (not from right behind you)
			if not behind and hidden(focus + dir, 1) == 0 and not workspace:Raycast(focus, dir, walls) then
				camera.CFrame = CFrame.lookAt(focus + dir, focus)
				return
			end
		end
	end
end

-- true = handled. `again` is called once a little later when the body isn't in its pose yet.
function LiftView.Enter(model, pose, character, again)
	local walkZoom, walkUp = held and held.was, held and held.wasUp -- (straight from one machine to the next: keep the zoom and tilt from before the first)
	LiftView.Leave()
	local player, camera = game:GetService("Players").LocalPlayer, workspace.CurrentCamera
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not (root and camera) or camera.CameraType ~= Enum.CameraType.Custom then return end
	local rootCF = root.CFrame
	local lying = LiftView.Lying[pose]
	-- not on the machine yet (the server's move comes a moment later): a lying body still stands, the others don't face out (+Z)
	local placed = if lying and not TIPPED[pose] then math.abs(rootCF.UpVector.Y) <= 0.9
		else rootCF.LookVector:Dot(-model:GetPivot().LookVector) > 0.9
	local tower = not lying and not LiftView.Bent[pose] and model:GetAttribute("Stack") == true
	if tower then placed = root.Anchored end
	if not placed and (lying or LiftView.Bent[pose] or tower) then
		if again then -- look every 0.05 s, so the turn comes the moment the body is placed (0.8 s at most)
			task.spawn(function()
				for _ = 1, 16 do
					task.wait(0.05)
					local at = root.CFrame
					if (if tower then root.Anchored elseif lying and not TIPPED[pose] then math.abs(at.UpVector.Y) <= 0.9 else at.LookVector:Dot(-model:GetPivot().LookVector) > 0.9) then break end
				end
				again()
			end)
		end
		return
	end
	if tower then clearTower(model, character, root, camera) return end
	local bad = LiftView.BadSide(rootCF, pose)
	if not bad then return end
	local toCam, tiltBefore = camera.CFrame.Position - camera.Focus.Position, tiltNow(camera)
	if not lying then -- bent over: only when the camera is behind you, the shortest turn to the side, same height and zoom
		local dir, zoom = unit(flat(toCam)), toCam.Magnitude
		if dir:Dot(bad) < math.cos(math.rad(LiftView.MIN_ANGLE)) then return end
		local right = CFrame.Angles(0, math.pi / 2, 0):VectorToWorldSpace(bad)
		local up = math.max(math.asin(math.clamp(toCam.Y / math.max(zoom, 0.1), -1, 1)), math.rad(LiftView.MIN_UP))
		local focus, first = camera.Focus.Position, if dir:Dot(right) >= 0 then 1 else -1
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, model }
		local eye
		for _, s in ipairs({ first, -first }) do -- the near side, unless a wall is there and the other side is open
			local side = CFrame.Angles(0, math.rad(100) * s, 0):VectorToWorldSpace(bad)
			local at = focus + (side * math.cos(up) + Vector3.yAxis * math.sin(up)) * zoom
			eye = eye or at
			if not workspace:Raycast(focus, at - focus, params) then eye = at break end
		end
		camera.CFrame = CFrame.lookAt(eye, focus)
		return
	end
	local scaleValue = humanoid:FindFirstChild("BodyHeightScale")
	local views = LiftView.Views(rootCF, root.Size.Y, pose, if scaleValue then scaleValue.Value else 1, toCam)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, model }
	local best, most = views[1], -1
	for _, view in ipairs(views) do
		local clear = 0 -- free line to the look point, the chest and both sides of the bar
		for _, at in ipairs({ view.focus, rootCF.Position, view.focus + rootCF.RightVector * 2.5, view.focus - rootCF.RightVector * 2.5 }) do
			if not workspace:Raycast(at, view.eye - at, params) then clear += 1 end
		end
		if clear > most then best, most = view, clear end
		if clear == 4 then break end
	end
	held = { humanoid = humanoid, shift = best.offset, zoom = best.zoom, was = walkZoom or toCam.Magnitude,
		up = math.asin(math.clamp((best.eye - best.focus).Unit.Y, -1, 1)), wasUp = walkUp or tiltBefore }
	humanoid:SetAttribute(SHIFT, best.offset)
	humanoid.CameraOffset += best.offset
	camera.CFrame = CFrame.lookAt(best.eye, best.focus)
	zoomTo(player, best.zoom)
end

return LiftView
