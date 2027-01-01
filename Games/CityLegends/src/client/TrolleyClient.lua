--[[
	TrolleyClient (1 Jan 2027): "The last shutter" on this player's screen, the CB Bank in The Central (rules: shared/TrolleyData;
	server/Trolley decides what is taken, who came through and who is shut in; the look: client/TrolleyRoom). Here: when a shutter
	comes down, the sounds, the words, and the one button: LET GO of the trolley (phone: on the right; PC: X). Everything else is
	the stick he walks with. The run is read from a workspace attribute, so a friend who comes later sees the same round.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Money = require(Shared:WaitForChild("Money"))
local D = require(Shared:WaitForChild("TrolleyData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))
local Room = require(script.Parent:WaitForChild("TrolleyRoom"))

local TrolleyClient = {}

local player = Players.LocalPlayer
local RED, GREEN, AMBER = Color3.fromRGB(255, 62, 50), Color3.fromRGB(110, 255, 150), Color3.fromRGB(255, 178, 60)
local FAR = 240 -- studs: further away the room isn't drawn
local touch = UI.isTouch
local g: any = nil
local had: { [number]: boolean } = {} -- his blocks of this run
local hadSeed = ""
local hud: any = nil -- title, blocks on the trolley, LET GO: also outside, as long as he pushes it
local roll: Sound? = nil
local jumpOff = false
local call: RemoteEvent

local function say(words: string, color: Color3?, stay: number?)
	local t = hud.title
	if hud.words ~= words or t.Text == "" then -- (never compare t.Text itself: it gets translated)
		hud.words, t.Text = words, words
		Pack.hop(t)
	end
	t.TextColor3 = color or Pack.WHITE
	hud.quiet = os.clock() + (stay or 2.5)
end

local function letGo()
	if player:GetAttribute("Push") then
		call:FireServer()
	end
end

local function build()
	local box = Pack.scaled({ Name = "TrolleyTitle", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.23), Size = UDim2.fromOffset(if touch then 460 else 1000, if touch then 34 else 60), ZIndex = 3, Visible = false, Parent = UI.screen() })
	local title = Pack.text("", if touch then 21 else 40, if touch then 4 else 7, { Name = "Title", ZIndex = 20, Parent = box })
	local small = Pack.scaled({ Name = "TrolleyBlocks", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.23), Size = UDim2.fromOffset(300, if touch then 24 else 40), ZIndex = 3, Visible = false, Parent = UI.screen() })
	local count = Pack.text("", if touch then 17 else 30, if touch then 3 else 5, { Name = "Count", ZIndex = 20, TextColor3 = Config.Theme.Money, Parent = small })
	TopRow.add("Title", box, title)
	TopRow.add("Blocks", small)
	local w, h = if touch then 116 else 190, if touch then 44 else 58
	local holder = Pack.scaled({ Name = "TrolleyLetGo", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, if touch then -176 else -40), Size = UDim2.fromOffset(w, h), ZIndex = 3, Visible = false, Parent = UI.screen() })
	local b = Pack.button("red", if touch then "LET GO" else "X  LET GO", if touch then 17 else 26, { Name = "LetGo", Size = UDim2.fromScale(1, 1), Parent = holder })
	b.Activated:Connect(letGo)
	hud = { box = box, title = title, small = small, count = count, holder = holder, quiet = 0, shake = 0 }
end

local function loopAt(key: string, parent: Instance): Sound
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Looped, s.Volume = key, Config.Sounds[key], true, 0
	s.RollOffMaxDistance = 200
	s.Parent = parent
	s:Play()
	return s
end

local function stop()
	if g then
		Room.stop()
		g.bell:Destroy()
		g = nil
	end
end

local function begin(run: string, seed: string)
	stop()
	if hadSeed ~= seed then
		hadSeed, had = seed, {}
	end
	local plan = D.plan(tonumber(seed) :: number)
	local bell = Instance.new("Part")
	bell.Name, bell.Anchored, bell.CanCollide, bell.CanQuery, bell.CanTouch, bell.Transparency, bell.Size = "TrolleyBell", true, false, false, false, 1, Vector3.one * 0.1
	bell.Position = D.Pos + Vector3.new(0, 9, 0)
	bell.Parent = workspace.CurrentCamera
	g = { run = run, seed = seed, plan = plan, bell = bell, ring = loopAt("TrolleyAlarm", bell) }
	Room.start(plan, had)
end

local function out(): string
	return if g.plan.dir == 1 then "OUT BY THE GOODS DOOR" else "OUT BY THE FRONT DOOR"
end

-- the wheels: louder and lower with every block; the jump key does nothing behind a trolley
local function wheels(dt: number)
	local push = player:GetAttribute("Push")
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if (push ~= nil) ~= jumpOff then
		jumpOff = push ~= nil
		if hum then
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, not jumpOff)
		end
	end
	if not push or not root then
		if roll then
			roll:Destroy()
			roll = nil
		end
		return
	end
	local s = roll
	if not s or s.Parent ~= root then
		if s then
			s:Destroy()
		end
		s = loopAt("TrolleyRoll", root)
		roll = s
	end
	local v = root.AssemblyLinearVelocity
	local fast = math.clamp(Vector3.new(v.X, 0, v.Z).Magnitude / 20, 0, 1)
	local wheel = s :: Sound
	wheel.Volume += (fast * 0.8 - wheel.Volume) * math.min(1, dt * 10)
	wheel.PlaybackSpeed = 0.75 + 0.35 * push * (0.6 + 0.4 * fast)
end

local function frame(dt: number)
	local push = player:GetAttribute("Push") ~= nil
	local run = workspace:GetAttribute("Trolley")
	local cam = workspace.CurrentCamera
	wheels(dt)
	local inside = player:GetAttribute("InTrolley") == true
	hud.box.Visible = (inside or push) and hud.title.Text ~= ""
	hud.small.Visible = push
	hud.holder.Visible = push and not UI.isGarageOpen()
	if push then
		hud.count.Text = (string.gsub((player:GetAttribute("Blocks") :: string?) or "", "/", " / "))
	end
	if not run or (cam.CFrame.Position - D.Pos).Magnitude > FAR then
		stop()
		if os.clock() > hud.quiet then
			hud.title.Text = ""
		end
		return
	end
	local seed, start, alarm = string.match(run, "^(%d+),([%d.]+),([%d.]+)$")
	if not seed then
		return
	elseif not g or g.seed ~= seed then
		begin(run, seed)
	end
	local at = tonumber(alarm) :: number
	local t = if at > 0 then workspace:GetServerTimeNow() - at else nil
	if t and not g.loud then
		g.loud = true
		if inside then
			Audio.play("RobSeen", 0.9)
			say("ALARM! " .. out(), RED, 4)
		end
	end
	local line = Room.eyes(workspace:GetServerTimeNow() - (tonumber(start) :: number), os.clock() < (hud.calm or 0))
	if inside and line and line == D.section((D.own(cam.Focus.Position))) then
		Audio.play("TrolleyLine", 0.5)
	end
	g.ring.Volume = if t then (if inside then 0.3 else 0.45) else 0
	for _, n in Room.shutters(t, push) do
		if n[2] == "starts" then
			Audio.play("TrolleyFalls", 0.9)
			if inside and n[1] == D.ahead(g.plan, D.section((D.own(cam.Focus.Position)))) then
				say("THIS SHUTTER! THROUGH, NOW", AMBER, D.Fall)
			end
		else
			Audio.play("TrolleyShut", 1)
			hud.shake = if inside then 0.6 else 0
		end
	end
	if inside then
		if Room.pose(dt, push) then
			Audio.play("TrolleySlide", 1)
		end
		-- the last one: a clock until it is down
		local left = if t then g.plan.close - t else math.huge
		if os.clock() > hud.quiet then
			if left < D.Gap + D.Last + D.Fall then
				say(string.format("LAST SHUTTER %d", math.max(0, math.ceil(left))), RED, 0.2)
			else
				hud.title.Text = ""
			end
		end
	end
	if hud.shake > 0 and not GuiService.ReducedMotionEnabled then
		hud.shake = math.max(0, hud.shake - dt * 2.5)
		cam.CFrame *= CFrame.new(math.noise(os.clock() * 19, 1) * hud.shake, math.noise(os.clock() * 17, 5) * hud.shake, 0)
	end
end

local function door()
	task.spawn(UI.fade, true, 0.01)
	task.delay(0.15, UI.fade, false, 0.35)
end

local function told(m: any)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if m.kind == "in" or m.kind == "cop" then
		door()
		Audio.play(if m.line == 5 then "TrolleyGoods" else "TrolleyFront", 1)
		if m.kind == "in" then
			say(if m.line == 5 then "QUIET: KEEP OFF EVERYTHING RED" else "LOAD THE TROLLEY: WALK PAST THE MONEY", GREEN, 4)
		end
	elseif m.kind == "took" then
		had[m.i] = true
		Room.took(m.i, root)
		Audio.play("TrolleyTake", 1, 1.1 - 0.02 * m.n) -- (heavier and heavier)
		if m.red then
			Audio.play("TrolleyRed", 1)
			say("THE RED CASE!", RED, 1.5)
		end
		UI.popup("+" .. Money.cash(m.amount), 0, Config.Theme.Money)
		if m.full then
			Audio.play("RobFull", 1)
			say("TROLLEY FULL: GET OUT", GREEN, 3)
		end
	elseif m.kind == "seen" then
		hud.calm = os.clock() + D.Calm
		hud.shake = 0.5
		Audio.play("TrolleySeen", 1)
		if m.lost > 0 then
			Audio.play("TrolleyDrop", 0.9)
			say("SEEN! MONEY FELL OFF", RED, 1.6)
			UI.popup("-" .. Money.cash(m.lost), 0, Config.Theme.Danger)
		end
	elseif m.kind == "slipped" then
		Audio.play("TrolleyGhost", 0.9)
		say("NOBODY SAW YOU: QUICK, TO YOUR CAR", GREEN, 5)
	elseif m.kind == "police" then
		Audio.play("TrolleyPolice", 1)
		say("POLICE INSIDE: RUN", RED, 4)
	elseif m.kind == "out" then
		door()
		Audio.play("RobAway", 1)
		if m.bag > 0 then
			say("PUSH IT TO YOUR CAR", GREEN, 6)
		end
	elseif m.kind == "car" then
		Audio.play("TrolleyCar", 1)
		UI.toast("Loaded: bring it to the drop-off", Config.Theme.Money)
	elseif m.kind == "left" then
		Audio.play("TrolleyLeft", 1)
		say("HANDS FREE: RUN", AMBER, 2.5)
	elseif m.kind == "stuck" then
		Audio.play("TrolleyStuck", 1)
		say("THE TROLLEY IS STUCK UNDER THE SHUTTER", AMBER, 2.5)
	elseif m.kind == "lost" then
		door()
		Audio.play("RobCaught", 1)
		UI.toast("Shut in: the money stayed in the bank", RED)
	elseif m.kind == "full" then
		Audio.play("RobFull", 0.7)
		UI.toast("Your bag is full: get to the drop-off", Config.Theme.Money)
	end
end

function TrolleyClient.init()
	if Config.activeMap() ~= "Yangon" or not Config.Robberies.Trolley then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local push = remotes:WaitForChild("TrolleyPush", 30) -- (not there: the room is missing in this place, server/Trolley says so)
	local back = remotes:WaitForChild("TrolleyCall", 30)
	if not push or not back then
		return
	end
	call = back :: RemoteEvent
	build()
	local event = push :: RemoteEvent
	event.OnClientEvent:Connect(told)
	UserInputService.InputBegan:Connect(function(input, busy)
		if not busy and input.KeyCode == Enum.KeyCode.X then
			letGo()
		end
	end)
	RunService:BindToRenderStep("Trolley", Enum.RenderPriority.Camera.Value + 6, frame)
end

return TrolleyClient
