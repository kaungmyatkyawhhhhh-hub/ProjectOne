--[[
	SedonaClient (30 Dec 2026): the Sedona Drop on this player's screen (rules: shared/SedonaData.lua; server/SedonaDrop.lua
	decides what is taken, who is seen and what it costs). Here: the body on the rope, the camera behind it, the rooms that go
	on and off, the things that glitter, the light that comes down after the alarm, the sounds.
	Controls are the ones he walks with: stick or WASD = along the wall, up, down; jump = kick off the wall. No new buttons.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local D = require(Shared:WaitForChild("SedonaData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))

local SedonaClient = {}

local player = Players.LocalPlayer
local touch = UI.isTouch
local new = Pack.new
local AMBER, RED, WARM = Color3.fromRGB(255, 178, 60), Color3.fromRGB(255, 62, 50), Color3.fromRGB(255, 214, 150)
local BIND = "SedonaDrop"
local ROOM = "rbxassetid://80324544112694" -- the lit rooms of the hotel's own wall: 2 across, 4 down
local ROOM_PX = Vector2.new(512, 256) -- one of them
local CLIMB = { [Enum.HumanoidRigType.R15] = "rbxassetid://507765644", [Enum.HumanoidRigType.R6] = "rbxassetid://180436334" } -- (Roblox's own)

local RAY = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.58), NumberSequenceKeypoint.new(0.5, 0.84), NumberSequenceKeypoint.new(1, 1) })

local g: any = nil

local function now(): number
	return workspace:GetServerTimeNow()
end

local function q(pc: number, ph: number): number
	return if touch then ph else pc
end

local function say(words: string, color: Color3?, stay: number?)
	local t = g.title
	if t.Text ~= words then
		t.Text = words
		Pack.hop(t)
	end
	t.TextColor3 = color or Pack.WHITE
	t.Visible = words ~= ""
	g.quiet = os.clock() + (stay or 3)
end

---------------------------------------------------------------------
-- the rooms
---------------------------------------------------------------------
-- the frame of a place on the wall: looks away from the hotel
local function facing(u: number, y: number, d: number): CFrame
	local p = D.at(u, y, d)
	return CFrame.lookAt(p, p + D.Out)
end

local function window(i: number): any
	local r = g.rooms[i]
	if r then
		return r
	end
	local bay, row = i % D.Bays, math.floor(i / D.Bays)
	local w, h = D.Bay - D.Pier, D.Floor - D.Sill
	local y = D.Base + row * D.Floor + D.Sill + h / 2
	local pane = new("Part", { Name = "Room", Size = Vector3.new(w, h, 0.05), CFrame = facing((bay + 0.5) * D.Bay, y, -0.45), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Parent = g.things })
	local gui = new("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 24, LightInfluence = 0, Brightness = 1.6, Enabled = false, MaxDistance = 400, Parent = pane })
	local k = (i * 7) % 8
	new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = ROOM, ImageColor3 = Color3.fromRGB(255, 236, 205), ImageRectSize = ROOM_PX, ImageRectOffset = Vector2.new(k % 2 * ROOM_PX.X, math.floor(k / 2) * ROOM_PX.Y), Parent = gui })
	-- the light that falls out of it, two soft sheets (over and under the window): as far as it reaches, he can be seen
	local rays = {}
	for _, up in { 1, -1 } do
		local turn = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, -1), Vector3.xAxis)
		local a = new("Attachment", { CFrame = turn + Vector3.new(0, up * h / 2, 0), Parent = pane })
		local b = new("Attachment", { CFrame = turn + Vector3.new(0, up * h * 0.62, -D.See - 2), Parent = pane })
		table.insert(rays, new("Beam", { Attachment0 = a, Attachment1 = b, Width0 = w, Width1 = w * 1.15, Segments = 1, FaceCamera = false, LightEmission = 0.6, LightInfluence = 0, Brightness = 1.2, Color = ColorSequence.new(WARM), Transparency = RAY, Enabled = false, Parent = pane }))
	end
	r = { gui = gui, rays = rays, on = false, state = "dark", y = y, u = (bay + 0.5) * D.Bay }
	g.rooms[i] = r
	return r
end

local function light(i: number, on: boolean, soft: boolean?)
	local r = window(i)
	if r.on ~= on or r.soft ~= soft then
		r.on, r.soft = on, soft
		r.gui.Enabled = on
		for _, ray in r.rays do
			ray.Enabled = on and not soft
		end
	end
end

local function rooms()
	local t = now() - g.t0
	local awake = if g.alarm then D.awake(now() - g.alarm) else nil
	for i = 0, D.Bays * D.Rows - 1 do
		if awake then
			local up = D.Base + (math.floor(i / D.Bays) + 0.5) * D.Floor > awake
			if up then
				light(i, true)
			elseif not D.Always[i] then
				light(i, false)
			end
		else
			local state, since = D.room(g.plan, i, t)
			if D.Always[i] then
				if not g.rooms[i] then
					light(i, true)
				end
			elseif state == "dark" then
				if g.rooms[i] then
					light(i, false)
				end
			else
				-- the lamp: two short flickers, then it stays
				local on = state == "lit" or since % 0.36 < 0.13
				light(i, on, state ~= "lit")
			end
			local r = g.rooms[i]
			if r and r.state ~= state then
				r.state = state
				-- (only the ones near him: he hears what matters to him)
				if state == "warn" and math.abs(r.u - g.u) < D.Bay * 1.2 and math.abs(r.y - g.y) < D.Floor * 1.2 then
					Audio.play("SedonaSwitch", 0.8)
				end
			end
		end
	end
end

---------------------------------------------------------------------
-- the things
---------------------------------------------------------------------
local function things()
	local kit = ReplicatedStorage:FindFirstChild("HandKit")
	local gem = kit and kit:FindFirstChild("Gem")
	for i, thing in g.plan.things do
		local k = if thing.star then 1.5 else 0.85
		local p: BasePart
		if gem then
			p = gem:Clone()
			p.Size *= k
		else
			p = Instance.new("Part")
			p.Size = Vector3.one * k
		end
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.CFrame = facing(thing.u, thing.y - 1.2, 1)
		local color = if thing.star then Color3.fromRGB(255, 196, 80) else Color3.fromRGB(120, 226, 255)
		p.Color = color
		local bill = new("BillboardGui", { Name = "Glint", Size = UDim2.fromScale(k * 5, k * 5), LightInfluence = 0, Brightness = 1.4, MaxDistance = 260, Parent = p })
		local glint = new("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.one / 2, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Image = Pack.IDS.soft, ImageColor3 = color, ImageTransparency = 0.3, Parent = bill })
		p.Parent = g.things
		g.gems[i] = { p = p, glint = glint, home = p.CFrame, at = i * 0.7, bill = bill, star = if thing.star then thing else nil }
	end
end

local function took(m: any)
	local gem = g.gems[m.i]
	if not gem or gem.gone then
		return
	end
	gem.gone = os.clock()
	g.count += 1
	-- one after the other climbs, like the notes at the ATM
	Audio.play(if g.plan.things[m.i].star then "SedonaStar" else "SedonaTake", 0.9, 1 + 0.05 * math.min(g.count, 8))
	UI.popup("+" .. UI.formatCash(m.amount), 0, Config.Theme.Money)
	if m.full then
		say("BAG FULL", AMBER, 2)
	end
end

---------------------------------------------------------------------
-- the body and the camera
---------------------------------------------------------------------
local function kick()
	if not g or g.over or now() < g.t0 or g.kick or os.clock() < g.nextKick then
		return
	end
	local side = 0
	if math.abs(g.input.X) > 0.2 then
		side = math.sign(g.input.X)
	end
	g.kick = { t = 0, side = side }
	g.track:Stop(0.1)
	Audio.play("SedonaKick", 0.7)
end

local function body(dt: number)
	local root, hum = g.root, g.hum
	local t = now() - g.t0
	-- the walk stick, as the wall sees it: right and up
	local move = hum.MoveDirection
	local right, up = move:Dot(D.Along), move:Dot(-D.Out)
	g.input = Vector2.new(right, up)
	local d = D.Near
	local speed = 0
	if t < 0 then
		-- the winch: slow, fast, slow
		local k = math.clamp(1 + t / D.Winch, 0, 1)
		local e = k * k * (3 - 2 * k)
		g.u = D.Foot + (D.Length / 2 - D.Foot) * math.max(0, k - 0.55) / 0.45
		g.y = D.Ground + D.Stand + (D.Top - D.Ground - D.Stand) * e
		d = D.Near + 2.2 * math.sin(k * math.pi)
		speed = 1.5
	else
		local vx, vy = right * D.Side, if up > 0 then up * D.Up else up * D.Down
		if g.alarm and now() - g.alarm > D.Most then
			vy = -D.Down
		end
		if g.kick then
			local kk = g.kick
			kk.t += dt
			local x = kk.t / D.KickTime
			d = D.Near + D.KickOut * math.sin(math.min(x, 1) * math.pi)
			vx = kk.side * D.KickSide
			vy = vy * 0.5 - D.KickDown
			if x >= 1 then
				g.kick = nil
				g.nextKick = os.clock() + D.KickGap
				g.track:Play(0.1)
				g.bump = 1
				Audio.play("SedonaLand", 0.7)
			end
		end
		g.vx += (vx - g.vx) * math.min(1, dt * 12)
		g.vy += (vy - g.vy) * math.min(1, dt * 12)
		g.u = math.clamp(g.u + g.vx * dt, 2, D.Length - 2)
		g.y = math.min(D.Top, g.y + g.vy * dt)
		-- low down in the middle stands the roof of the walk to the door: the rope slides him round it
		local way = D.Way.Wide * math.clamp((D.Way.High - g.y) / (D.Way.High - D.Way.Low), 0, 1)
		local off = g.u - D.Way.At
		if math.abs(off) < way then
			g.u = D.Way.At + (if off < 0 then -way else way)
		end
		speed = (math.abs(g.vx) + math.abs(g.vy)) / 9
		local low = D.Ground + D.Stand
		if g.y <= low then
			g.y = low
			-- (the server says when it is over; until then he stands at the wall)
		end
	end
	g.d = d
	g.track:AdjustSpeed(if speed < 0.15 then 0 else math.clamp(speed, 0.5, 2.2))
	-- his face to the wall, a little into the swing
	local p = D.at(g.u, g.y, d)
	local lean = math.clamp(g.vx / 60, -0.4, 0.4)
	root.CFrame = CFrame.lookAt(p, p - D.Out) * CFrame.Angles(if g.kick then 0.25 else 0, 0, -lean)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	-- the rope runs over the wall: louder the faster
	if g.slide then
		g.slide.Volume = math.clamp(speed * 0.16, 0, 0.35)
	end
end

local function camera(dt: number)
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Custom then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	-- low down closer: the entrance roof and the trees stand further out
	local low = math.clamp((g.y - D.Ground - 4) / 26, 0, 1)
	local far = 15 + 14 * low
	local up = now() < g.t0
	local eye = D.at(g.u + (if up then -9 else 0), g.y + (if up then -3 else 6 * low + 2), D.Near + far + (g.d - D.Near) * 0.35)
	local look = D.at(g.u, g.y + (if up then 5 else -5 * low), 0)
	local want = CFrame.lookAt(eye, look)
	g.cam = if g.cam then g.cam:Lerp(want, 1 - math.exp(-dt * 7)) else want
	g.bump = math.max(0, g.bump - dt * 5)
	g.shake = math.max(0, g.shake - dt * 1.6)
	local s = if GuiService.ReducedMotionEnabled then 0 else g.shake * 0.5 + g.bump * 0.18
	cam.CFrame = g.cam * CFrame.new((math.noise(os.clock() * 19, 1) * s), math.noise(os.clock() * 17, 5) * s, 0)
	cam.FieldOfView = 70 + (if g.kick then 5 * math.sin(math.clamp(g.kick.t / D.KickTime, 0, 1) * math.pi) else 0)
end

local function screen(dt: number)
	local t = now() - g.t0
	if g.flare > 0 then
		g.flare = math.max(0, g.flare - dt * 2.2)
	end
	g.red.BackgroundTransparency = 1 - 0.4 * g.flare
	if g.alarm then
		g.clock.Visible = false
	else
		local left = math.clamp(math.ceil(D.Quiet - math.max(t, 0)), 0, D.Quiet)
		g.clock.Text = string.format("%d:%02d", left // 60, left % 60)
		g.clock.TextColor3 = if left <= 10 then Pack.RED else Pack.WHITE
		if left <= 10 and left ~= g.last and t > 0 then
			g.last = left
			Audio.play("tick", 0.4, 1.6)
		end
		-- in the light: the picture says so before it is too late
		local i = if t > 0 and g.d < D.See then D.before(g.u, g.y) else nil
		local state = if i then D.room(g.plan, i, t) else "dark"
		if state == "lit" then
			g.flare = math.max(g.flare, 0.6)
			g.flareColor = RED
		elseif state == "warn" and g.title.Text == "" then
			say("A LIGHT IS COMING ON: MOVE", AMBER, 0.8)
		end
	end
	g.red.BackgroundColor3 = g.flareColor
	if os.clock() > g.quiet and g.title.Text ~= "" then
		say("")
	end
	for _, gem in g.gems do
		if gem.gone then
			-- into the bag on his back
			local k = (os.clock() - gem.gone) / 0.3
			if k >= 1 then
				if gem.p.Parent then
					gem.p:Destroy()
				end
			else
				gem.p.CFrame = gem.home:Lerp(g.root.CFrame, k * k)
				gem.glint.ImageTransparency = 0.45 + 0.5 * k
			end
		else
			local x = os.clock() * 1.3 + gem.at
			gem.p.CFrame = gem.home * CFrame.Angles(0, x, 0)
			gem.glint.ImageTransparency = 0.32 + 0.2 * math.sin(x * 3)
			if gem.star then
				-- hanging in front of it: it grows and rings higher until it is his
				local near = t > 0 and g.d < D.See and math.abs(gem.star.u - g.u) < D.Reach + 1 and math.abs(gem.star.y - g.y) < D.Reach + 1
				g.hold = if near then math.min(D.StarHold, g.hold + dt) else 0
				local k = g.hold / D.StarHold
				gem.bill.Size = UDim2.fromScale(7.5 * (1 + 0.9 * k), 7.5 * (1 + 0.9 * k))
				if near and math.floor(k * 4) ~= g.rung then
					g.rung = math.floor(k * 4)
					Audio.play("SedonaTake", 0.5, 0.8 + 0.12 * g.rung)
				end
				if near and g.title.Text == "" then
					say("STAY HERE TO TAKE IT: THE ALARM GOES", AMBER, 0.6)
				end
			end
		end
	end
end

local function finish()
	local me = g
	if not me then
		return
	end
	g = nil
	RunService:UnbindFromRenderStep(BIND)
	for _, c in me.conns do
		c:Disconnect()
	end
	me.track:Stop(0.15)
	me.track:Destroy()
	if me.slide then
		me.slide:Destroy()
	end
	if me.bell then
		-- (a little longer than he is on the rope, then further away)
		game:GetService("TweenService"):Create(me.bell, TweenInfo.new(6), { Volume = 0 }):Play()
		game:GetService("Debris"):AddItem(me.bell, 6.5)
	end
	me.things:Destroy()
	me.gui:Destroy()
	if me.hum.Parent and me.hum.Health > 0 then
		me.hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		me.hum.AutoRotate = true
	end
	RobCards.hands = false
	ProximityPromptService.Enabled = true
	local cam = workspace.CurrentCamera
	cam.FieldOfView = 70
	if cam.CameraType == Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Custom
	end
	UI.showHud(true)
	if me.pills then
		me.pills.Visible = true
	end
end

local function begin(m: any)
	finish()
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not hum or not root then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "SedonaDrop"
	folder.Parent = workspace.CurrentCamera
	local gui = new("Frame", { Name = "SedonaDrop", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = -5, Parent = UI.screen() })
	local red = new("Frame", { BackgroundColor3 = RED, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(-200, -200), Size = UDim2.new(1, 400, 1, 400), ZIndex = -6, Parent = gui })
	local head = Pack.scaled({ Name = "Head", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.03), Size = UDim2.fromOffset(q(1000, 460), q(132, 70)), ZIndex = 3, Parent = gui })
	TopRow.add("Clock", head)
	local clock = Pack.text("", q(56, 28), q(7, 4), { Name = "Clock", Size = UDim2.fromScale(1, 0.45), ZIndex = 20, Parent = head })
	local title = Pack.text("", q(44, 21), q(7, 4), { Name = "Title", Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromScale(1, 0.45), ZIndex = 20, Parent = head })
	local anim = Instance.new("Animation")
	anim.AnimationId = CLIMB[hum.RigType]
	local animator = hum:FindFirstChildOfClass("Animator") or hum
	for _, t in (animator :: any):GetPlayingAnimationTracks() do
		t:Stop(0.1)
	end
	local track = (animator :: any):LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = true
	g = {
		plan = D.plan(m.seed), t0 = m.t0, root = root, hum = hum, track = track, things = folder, gui = gui, red = red, clock = clock, title = title,
		rooms = {}, gems = {}, conns = {}, count = 0, u = D.Foot, y = D.Ground + D.Stand, d = D.Near, vx = 0, vy = 0, input = Vector2.zero,
		nextKick = 0, hold = 0, rung = 0, quiet = 0, flare = 0, flareColor = RED, shake = 0, bump = 0, bell = nil,
	}
	RobCards.hands = true
	ProximityPromptService.Enabled = false
	UI.showHud(false)
	local pills: any = player.PlayerGui:FindFirstChild("Pills", true)
	if pills and pills.Visible then
		g.pills = pills
		pills.Visible = false
	end
	hum.AutoRotate = false
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	track:Play(0.1)
	things()
	Audio.play("SedonaClip", 0.9)
	g.slide = new("Sound", { Name = "Slide", SoundId = Config.Sounds.SedonaRope, Looped = true, Volume = 0, Parent = root })
	g.slide:Play()
	local winch = new("Sound", { Name = "Winch", SoundId = Config.Sounds.SedonaWinch, PlaybackSpeed = 0.8, Looped = true, Volume = 0.45, Parent = root })
	winch:Play()
	say(if touch then "STICK = MOVE · JUMP = KICK OFF" else "WASD = MOVE · SPACE = KICK OFF", Pack.WHITE, D.Winch - 1)
	task.delay(math.max(0, m.t0 - now()), function()
		winch:Destroy()
		if g and g.root == root and not g.over then
			Audio.play("SedonaClip", 0.7)
			say("TAKE WHAT GLITTERS, STAY OUT OF THE LIGHT", Pack.WHITE, 4)
		end
	end)
	table.insert(g.conns, UserInputService.JumpRequest:Connect(kick))
	table.insert(g.conns, RunService.PreSimulation:Connect(function(dt)
		if g and g.root.Parent then
			body(dt)
		end
	end))
	RunService:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 5, function(dt)
		if not g or not g.root.Parent then
			finish()
			return
		end
		camera(dt)
		rooms()
		screen(dt)
	end)
end

local function alarm(m: any)
	g.alarm = m.at
	g.shake, g.flare, g.flareColor = 1, 1, RED
	Audio.play("SedonaAlarm", 1)
	g.bell = new("Sound", { Name = "HotelBell", SoundId = Config.Sounds.Alarm, Looped = true, Volume = 0.45, Parent = game:GetService("SoundService") })
	g.bell:Play()
	say(if m.why == "seen" then "SEEN! DOWN, FAST" elseif m.why == "time" then "THE HOTEL WAKES UP! DOWN" else "ALARM! OUTRUN THE LIGHT", RED, 4)
end

function SedonaClient.isUp(): boolean
	return g ~= nil
end

function SedonaClient.init()
	if Config.activeMap() ~= "Yangon" or not Config.Robberies.Sedona then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local push = remotes:WaitForChild("SedonaPush", 30) :: RemoteEvent
	if not push then
		return
	end
	push.OnClientEvent:Connect(function(m: any)
		if type(m) ~= "table" then
			return
		elseif m.kind == "start" then
			begin(m)
		elseif not g then
			return
		elseif m.kind == "took" then
			took(m)
		elseif m.kind == "alarm" then
			alarm(m)
		elseif m.kind == "over" then
			local got = m.got
			finish()
			Audio.play("SedonaLand", 0.8) -- both feet on the ground, bag or no bag
			if m.why == "down" and got > 0 then
				Audio.play("RobAway", 0.8)
				UI.toast("Out with the bag: bring it to the drop-off", Config.Theme.Money)
			end
		end
	end)
end

-- (for tests: tools/robbery/sedona_play.luau)
SedonaClient._g = function()
	return g
end

return SedonaClient
