-- NKWorld (LocalScript): everything 3D the player sees and hears. Protocol: ROAM.md, then CONTRACT.md.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local NK = ReplicatedStorage:WaitForChild("NK")
local State = NK:WaitForChild("State")
local Bus = NK:WaitForChild("Bus") :: BindableEvent
local Config = require(NK:WaitForChild("Config"))

local Sounds = require(script:WaitForChild("Sounds"))
local Effects = require(script:WaitForChild("Effects"))
local Cameras = require(script:WaitForChild("Cameras"))
local Fade = require(script:WaitForChild("Fade"))
local Enemies = require(script:WaitForChild("Enemies"))
local Hunters = require(script:WaitForChild("Hunters"))
local Stage = require(script:WaitForChild("Stage"))

local folder = Instance.new("Folder")
folder.Name = "NKWorldLocal"
folder.Parent = workspace

local slowScale, slowLeft = 1, 0
local ctx: any = {
	folder = folder, State = State, HunterFolder = State:WaitForChild("Hunters"),
	P = {}, C = {}, -- this frame's part moves, sent with one BulkMoveTo
	t = 100, frame = 0, run = 0, reduced = GuiService.ReducedMotionEnabled,
	cam = CFrame.new(Config.Spawn + Vector3.new(0, 20, 0)), wide = 1.5, -- the picture: camera and how wide it sees
	focus = Config.Spawn, -- where the local player stands
	people = {}, -- { id, root } of every character
}
function ctx.slow(scale: number, seconds: number)
	slowScale, slowLeft = scale, seconds
end
function ctx.dawn()
	Stage.dawn()
end
function ctx.arrive()
	Stage.arrive()
end
function ctx.map(): Instance?
	return workspace:FindFirstChild("Map")
end
function ctx.tell(what: string, a: any, b: any)
	Bus:Fire(what, a, b)
end
-- distance to a place, or nil when it is outside the picture (pad = its size)
function ctx.see(pos: Vector3, pad: number): number?
	local to = pos - ctx.cam.Position
	local far = to.Magnitude
	local ahead = to:Dot(ctx.cam.LookVector)
	if far > pad and (ahead < -pad or math.sqrt(math.max(0, far * far - ahead * ahead)) > math.max(ahead, 0) * ctx.wide + pad) then
		return nil
	end
	return far
end
-- something here hides the player: next to the camera, or on the line from the camera to the player
function ctx.blocks(pos: Vector3, wide: number?): boolean
	local from = ctx.cam.Position
	local to, line = pos - from, ctx.focus - from
	local long = line.Magnitude
	if to.Magnitude < 13 then
		return true
	elseif long < 1 then
		return false
	end
	local along = to:Dot(line / long)
	return along > 0 and along < long - 5 and (to - line / long * along).Magnitude < (wide or 4)
end
-- softer with distance, silent beyond range
function ctx.sound(name: string, pos: Vector3, range: number, speed: number?)
	local far = (pos - ctx.focus).Magnitude
	if far < range then
		Sounds.play(name, speed, 1 - 0.8 * far / range)
	end
end
GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
	ctx.reduced = GuiService.ReducedMotionEnabled
end)

Sounds.start()
Cameras.start(ctx)
Fade.start(ctx)
Effects.start(ctx)
Enemies.start(ctx)
Hunters.start(ctx)
Stage.start(ctx)

local handlers: { [string]: (any) -> () } = {
	die = function(e)
		Enemies.die(e.id, tonumber(e.coins) or 0)
	end,
	leak = function(e)
		Enemies.leak(e.id, tonumber(e.n) or 1)
	end,
	place = function(e)
		Hunters.event("place", e.id, e.by)
	end,
	upgrade = function(e)
		Hunters.event("upgrade", e.id, e.by)
	end,
	sell = function(e)
		Hunters.event("sell", e.id, e.by)
	end,
	flare = function(e)
		Stage.flare(e.by)
	end,
	sneak = function(e)
		if e.on == true and type(e.id) == "number" then
			Enemies.sneak(e.id, e.n)
		end
	end,
	boo = function(e)
		Stage.boo(e.n, e.id, tonumber(e.coins) or 0)
	end,
	tree = function(e)
		Stage.tree(e.n)
	end,
	unhide = function()
		Sounds.play("unhide")
	end,
	wave = function(e)
		if not Stage.wave(e.n) then
			Sounds.play("wave")
		end
	end,
	deny = function()
		Sounds.play("deny")
	end,
}

NK:WaitForChild("Fx").OnClientEvent:Connect(function(events)
	if type(events) ~= "table" then
		return
	end
	-- shots first: a kill in the same batch must wait for its projectile
	local shots = {}
	for _, e in events do
		if type(e) == "table" and e.t == "shot" then
			table.insert(shots, e)
		end
	end
	if #shots > 0 then
		Hunters.shots(shots)
	end
	for _, e in events do
		local fn = type(e) == "table" and handlers[e.t]
		if fn then
			fn(e)
		end
	end
end)
NK:WaitForChild("Snap").OnClientEvent:Connect(Enemies.push)
Bus.Event:Connect(function(what, a, b)
	if what == "Select" then
		Hunters.select(a)
	elseif what == "Preview" then
		Hunters.preview(a, b)
	elseif what == "Tap" then
		Sounds.play("tap")
	elseif what == "Deny" then
		Sounds.play("deny")
	end
end)

local peeked, faced = false, false
local function newRun()
	ctx.run += 1
	Cameras.clear()
	Sounds.clear()
	Effects.clear()
	Enemies.clear()
	Hunters.clear()
	Stage.clear()
	slowScale, slowLeft, peeked, faced = 1, 0, false, false
end
State:GetAttributeChangedSignal("RunId"):Connect(newRun)

local function resultChanged()
	if State:GetAttribute("Phase") == "Result" and State:GetAttribute("Result") == "Win" then
		-- normally the boss's end starts the dawn; this covers joining late
		Effects.after(1.5, Stage.dawn)
	end
end
State:GetAttributeChangedSignal("Phase"):Connect(resultChanged)
State:GetAttributeChangedSignal("Result"):Connect(resultChanged)
resultChanged()

-- a soft light on the ground under your own feet
local spot = Instance.new("Part")
spot.Name, spot.Shape, spot.Size = "NKSpot", Enum.PartType.Cylinder, Vector3.new(0.1, 7, 7)
spot.Color, spot.Transparency, spot.Material = Color3.fromRGB(255, 250, 215), 0.84, Enum.Material.Neon
spot.Anchored, spot.CanCollide, spot.CanQuery, spot.CanTouch, spot.CastShadow = true, false, false, false, false
spot.Parent = folder

local function readPlayers()
	table.clear(ctx.people)
	local me = Players.LocalPlayer
	for _, plr in Players:GetPlayers() do
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root then
			table.insert(ctx.people, { id = plr.UserId, root = root })
			if plr == me then
				ctx.focus = root.Position
				-- a white line around you, also through bushes and signs
				if not root.Parent:FindFirstChild("NKLine") then
					local line = Instance.new("Highlight")
					line.Name, line.FillTransparency, line.OutlineTransparency = "NKLine", 1, 0
					line.OutlineColor, line.DepthMode, line.Parent = Color3.new(1, 1, 1), Enum.HighlightDepthMode.AlwaysOnTop, root.Parent
				end
			end
		end
	end
end

-- the picture goes off the camera before the controls and the camera script read it (see Cameras)
RunService:BindToRenderStep("NKWorldBefore", Enum.RenderPriority.First.Value, Cameras.before)
RunService:BindToRenderStep("NKWorld", Enum.RenderPriority.Camera.Value + 1, function(realDt)
	realDt = math.min(realDt, 0.1)
	if slowLeft > 0 then
		slowLeft -= realDt
	end
	local dt = realDt * (if slowLeft > 0 then slowScale else 1)
	ctx.t += dt
	ctx.frame += 1
	table.clear(ctx.P)
	table.clear(ctx.C)
	readPlayers()

	-- the camera first: everything below draws for this picture
	local phase = State:GetAttribute("Phase")
	if phase == "Peek" then
		if not peeked then
			peeked = true
			local ends = State:GetAttribute("PhaseEnds") or 0
			Stage.peekStart(if ends > 0 then ends - workspace:GetServerTimeNow() else math.huge)
		end
	else
		Cameras.stop("peek")
		local char = Players.LocalPlayer.Character
		if not faced and char and char:FindFirstChild("HumanoidRootPart") then
			faced = true
			Stage.faceGate()
		end
	end
	Cameras.step(realDt)
	local cam = workspace.CurrentCamera
	if cam then
		local size = cam.ViewportSize
		ctx.cam = cam.CFrame
		ctx.wide = math.tan(math.rad(cam.FieldOfView / 2)) * math.sqrt(1 + (size.X / math.max(size.Y, 1)) ^ 2)
	end

	Effects.step() -- before the monsters: a kill in here hides a model, so it must not be posed again this frame
	Enemies.step(dt, realDt)
	Hunters.step(dt)
	Fade.step(realDt)
	table.insert(ctx.P, spot)
	table.insert(ctx.C, CFrame.new(ctx.focus.X, 0.3, ctx.focus.Z) * CFrame.Angles(0, 0, math.pi / 2))
	Stage.step(dt)
	Sounds.step()
	if #ctx.P > 0 then
		workspace:BulkMoveTo(ctx.P, ctx.C, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
