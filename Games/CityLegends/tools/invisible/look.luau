--[[ The invisible tutorial test, part 2 (26 Dec 2026): where the pictures are taken, and the true answer. Reads the real car, the game's
	own camera and the first drive's road; moves nothing but the camera. Paste into execute_luau, datamodel Client, after hide.luau, with
	a NEW player's car standing at its start (nobody has pressed GAS). It returns the table and makes _G.LOOK:
	  _G.LOOK.go(1)       holds the camera at picture 1 and waits until it is loaded; then screen_capture (Client, WITHOUT a camera position:
	                      the game sets its camera every frame, and a far one shows coarse ground)
	  _G.LOOK.free()      the camera is the game's again (picture 5 is best taken like that: free, key V, picture, key V)
	  _G.LOOK.hour(21)    the clock for the pictures; hour() = the game's own again
	  _G.LOOK.street()    what really stands along the way: lamps, lights that are on, signs with words
	Pictures 1 to 5 = set A, 6 to 9 = set B. A judge gets B only after answering A: B gives the answer to A away. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Tags = game:GetService("CollectionService")
local me = Players.LocalPlayer
assert(me, "run this on the Client of a running Play")
if _G.LOOK then
	_G.LOOK.free()
	task.wait(0.3) -- (the game's camera is back)
end
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local FirstDrive = require(Shared:WaitForChild("FirstDrive")) :: any
local ActivityData = require(Shared:WaitForChild("ActivityData")) :: any
local Config = require(Shared:WaitForChild("Config")) :: any

local LOOK = {}
_G.LOOK = LOOK
local cam = workspace.CurrentCamera

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function f1(v: Vector3): string
	return string.format("[%.1f, %.1f, %.1f]", v.X, v.Y, v.Z)
end

-- the player's own car
local car: any = nil
for _, c in workspace:WaitForChild("PlayerCars"):GetChildren() do
	if c:IsA("Model") and c:GetAttribute("Owner") == me.UserId then
		car = c
	end
end
assert(car and car.PrimaryPart, "no car yet: language, first car, DRIVE")
local root: BasePart = car.PrimaryPart
local rootCF = root.CFrame
local startD, startLat = FirstDrive.project(rootCF.Position)
local ground, way = FirstDrive.at(startD)
local notes = {}
if math.abs(startLat) > 16 or startD > 200 or (me:GetAttribute("Guide") or 99) > 3 then
	table.insert(notes, "WARNING: this is not a new player at the start of the first drive (use a fresh save)")
end
if root.AssemblyLinearVelocity.Magnitude > 2 then
	table.insert(notes, "WARNING: the car is moving")
end

-- the goal
local _, goal = FirstDrive.drop(ActivityData.dropPoints)
assert(goal, "no drop point " .. FirstDrive.DROP)
local goalD, goalLat = FirstDrive.project(goal)

-- the eye: the game's own camera as it stands now, measured from the car (else the default camera's numbers)
local rel = rootCF:ToObjectSpace(cam.CFrame)
local fov = cam.FieldOfView
if rel.Position.Magnitude > 30 or rel.Position.Magnitude < 5 then
	local I = Config.Camera.Immersive
	rel = CFrame.lookAt(Vector3.new(0, I.Height, I.Distance), Vector3.new(0, I.LookHeight, -I.LookAhead))
	fov = I.Fov
	table.insert(notes, "the game's camera is not behind the car (menu open?): the default camera's numbers are used")
end

type View = { set: string, name: string, cf: CFrame, fov: number, wait: number }
local views: { View } = {}
local function add(set: string, name: string, cf: CFrame, seconds: number, zoom: number?)
	table.insert(views, { set = set, name = name, cf = cf, fov = zoom or fov, wait = seconds })
end
local eye = rootCF * rel
local function turned(deg: number): CFrame
	return CFrame.new(eye.Position) * CFrame.Angles(0, math.rad(deg), 0) * eye.Rotation
end
add("A", "start, ahead", eye, 3)
add("A", "start, turned left", turned(90), 5)
add("A", "start, turned right", turned(-90), 5)
add("A", "start, turned round", turned(180), 5)
local seat = car:GetAttribute("Eye")
if typeof(seat) ~= "Vector3" then
	seat = Vector3.new(-1.3, 1, 0)
	table.insert(notes, "the car has no Eye attribute: the driver's eye is the game's fallback")
end
add("A", "driver's seat", rootCF * CFrame.new(seat) * CFrame.Angles(math.rad(-4), 0, 0), 3, Config.Camera.InteriorFov)

-- further on, in the same lane, as if the car stood there
local up = rootCF.Position.Y - ground.Y
local function along(d: number): CFrame
	local p, dir = FirstDrive.at(d)
	local f = flat(dir).Unit
	local at = p + f:Cross(Vector3.yAxis) * startLat + Vector3.new(0, up, 0)
	return CFrame.lookAt(at, at + f) * rel
end
for _, far in { 100, 250, 450 } do
	add("B", far .. " studs on", along(startD + far), 12)
end
add("B", "150 studs before the goal", along(goalD - 150), 12)

-- how far to the right of a view the goal lies (left is minus), and what a ray to it meets
local mine = { car, cam }
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = mine
local function toGoal(cf: CFrame): (number, number, string)
	local to = flat(goal - cf.Position)
	local look = flat(cf.LookVector).Unit
	local deg = math.deg(math.atan2(to:Dot(look:Cross(Vector3.yAxis)), to:Dot(look)))
	local ray = (goal + Vector3.new(0, 6, 0)) - cf.Position
	local hit = workspace:Raycast(cf.Position, ray * 0.98, params)
	return deg, to.Magnitude, if hit then string.format("ray stops after %.0f at %s", hit.Distance, hit.Instance.Name) else "ray free"
end

local function table_(): string
	local out = {}
	for i, v in views do
		local deg, far, ray = toGoal(v.cf)
		local wide = math.deg(math.atan(math.tan(math.rad(v.fov) / 2) * cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)))
		table.insert(out, string.format("%s%d %s: camera_position %s look_at_position %s fov %.0f | goal %.0f studs, %.1f degrees %s, %s, %s", v.set, i, v.name, f1(v.cf.Position), f1(v.cf.Position + v.cf.LookVector * 40), v.fov, far, math.abs(deg), if deg >= 0 then "right" else "left", if math.abs(deg) < wide then "in the picture" else "outside", ray))
	end
	return table.concat(out, "\n")
end

local held = {}
function LOOK.free(): string
	for _, c in held do
		c:Disconnect()
	end
	table.clear(held)
	return "camera is the game's again"
end
function LOOK.go(i: number): string
	local v = views[i]
	assert(v, "pictures 1 to " .. #views)
	LOOK.free()
	local busy = false
	local function set()
		if busy then
			return
		end
		busy = true
		cam.CFrame, cam.FieldOfView, cam.Focus = v.cf, v.fov, v.cf * CFrame.new(0, 0, -30)
		busy = false
	end
	held = { RunService.RenderStepped:Connect(set), RunService.Heartbeat:Connect(set), cam:GetPropertyChangedSignal("CFrame"):Connect(set) }
	set()
	task.wait(v.wait)
	local under = workspace:Raycast(v.cf.Position, Vector3.new(0, -40, 0), params)
	local near, who = math.huge, ""
	for _, name in { "Traffic", "PlayerCars" } do
		local f = workspace:FindFirstChild(name)
		for _, m in if f then f:GetChildren() else {} do
			if m:IsA("Model") and m ~= car then
				local d = (m:GetPivot().Position - v.cf.Position).Magnitude
				if d < near then
					near, who = d, m.Name
				end
			end
		end
	end
	return string.format("picture %d (%s) held, clock %.1f, %s, nearest other car %.0f studs (%s)", i, v.name, game:GetService("Lighting").ClockTime, if under then string.format("%.1f studs over %s", v.cf.Position.Y - under.Position.Y, under.Instance.Name) else "NOTHING under the camera", near, who)
end
function LOOK.hour(h: number?): string
	workspace:SetAttribute("PreviewHour", h)
	task.wait(3)
	return string.format("clock %.1f", game:GetService("Lighting").ClockTime)
end
LOOK.table = table_

function LOOK.street(): string
	local rows: { { d: number, text: string } } = {}
	local function row(pos: Vector3, text: string)
		local d, lat = FirstDrive.project(pos)
		if math.abs(lat) < 95 and d > 1 and d < goalD + 150 then
			table.insert(rows, { d = d, text = string.format("%.0f/%.0f %s", d - startD, lat, text) })
		end
	end
	for _, g in Tags:GetTagged("LampHalo") do
		local h = g.Parent
		if g:IsA("BillboardGui") and h and h:IsA("BasePart") and h:IsDescendantOf(workspace) then
			row(h.Position, "lamp" .. (if h.Color.B < 0.6 then " yellow" else ""))
		end
	end
	local on = 0
	for i, o in workspace:GetDescendants() do
		if i % 20000 == 0 then
			task.wait()
		end
		if o:IsA("Light") and o.Enabled and o.Parent then
			local at = o.Parent
			local pos = if at:IsA("Attachment") then at.WorldPosition elseif at:IsA("BasePart") then at.Position else nil
			if pos and not at:FindFirstAncestor("PlayerCars") and not at:FindFirstAncestor("Traffic") and flat(pos - goal).Magnitude < 160 then
				on += 1
				row(pos, string.format("light near the goal: %s brightness %.1f range %.0f", o.ClassName, o.Brightness, (o :: any).Range))
			end
		elseif o:IsA("TextLabel") and o.Text ~= "" and o.Visible then
			local g = o:FindFirstAncestorWhichIsA("SurfaceGui")
			local at = g and (g.Adornee or g.Parent)
			if at and at:IsA("BasePart") and not at:FindFirstAncestor("PlayerCars") and not at:FindFirstAncestor("Traffic") then
				row(at.Position, "words \"" .. string.sub(o.Text, 1, 24) .. "\"")
			end
		end
	end
	table.sort(rows, function(a, b)
		return a.d < b.d
	end)
	local out = {}
	for i, r in rows do
		if i > 90 then
			table.insert(out, "... " .. #rows - 90 .. " more")
			break
		end
		table.insert(out, r.text)
	end
	return string.format("studs from the start / studs to the right (left is minus); %d lights on within 160 of the goal\n", on) .. table.concat(out, "; ")
end

local deg, far = toGoal(CFrame.lookAt(rootCF.Position, rootCF.Position + rootCF.LookVector))
return string.format(
	"TRUE ANSWER (never shown to a judge): %s at %s, %.0f studs, %.1f degrees %s of the car's nose = STRAIGHT ON down this road (%.0f studs along the lane, then at the kerb %.0f studs to the right of its middle). Car: %.0f studs along the first drive, lane %.1f, nose against the road %.1f degrees\n%s%s",
	FirstDrive.DROP, f1(goal), far, math.abs(deg), if deg >= 0 then "right" else "left", goalD - startD, goalLat, startD, startLat,
	math.deg(math.acos(math.clamp(flat(rootCF.LookVector).Unit:Dot(flat(way).Unit), -1, 1))),
	if #notes > 0 then table.concat(notes, "\n") .. "\n" else "", table_())
