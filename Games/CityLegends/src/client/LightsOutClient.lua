--[[
	LightsOutClient (31 Dec 2026): Lights Out on this player's screen (rules: shared/LightsOutData; server/LightsOut decides what is
	taken, who is caught and who gets out; the look: client/LightsOutRoom). Here: when the lights change, the sounds, the words.
	No buttons of its own: the stick and jump he walks with. The run is read from workspace attributes, so somebody who comes in
	later sees the same room. The camera stays his.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Money = require(Shared:WaitForChild("Money"))
local D = require(Shared:WaitForChild("LightsOutData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))
local Room = require(script.Parent:WaitForChild("LightsOutRoom"))

local LightsOutClient = {}

local player = Players.LocalPlayer
local RED, GREEN, AMBER = Color3.fromRGB(255, 62, 50), Color3.fromRGB(110, 255, 150), Color3.fromRGB(255, 178, 60)
local FAR = 260 -- studs: further away the room isn't drawn
local g: any = nil

local function say(words: string, color: Color3?, stay: number?)
	if not g then
		return
	end
	if g.title.Text ~= words then
		g.title.Text = words
		Pack.hop(g.title)
	end
	g.title.TextColor3 = color or Pack.WHITE
	g.quiet = os.clock() + (stay or 2.5)
end

-- a loop at a place in the bank
local function loop(key: string, x: number, z: number, speed: number?): Sound
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Looped, s.Volume, s.PlaybackSpeed = key, Config.Sounds[key], true, 0, speed or 1
	s.RollOffMaxDistance = 220
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = true, false, false, false, 1, Vector3.one * 0.1
	p.Position = D.world(g.origin, g.look, x, 6, z)
	p.Parent = g.sounds
	s.Parent = p
	s:Play()
	return s
end

local function stop()
	if not g then
		return
	end
	local me = g
	g = nil
	Room.stop()
	me.sounds:Destroy()
	me.gui:Destroy()
	workspace.CurrentCamera.FieldOfView = 70
end

local function begin(run: string)
	stop()
	local seed, t0 = string.match(run, "^(%d+),([%d.]+)$")
	local origin, look = workspace:GetAttribute("LightsOutAt"), workspace:GetAttribute("LightsOutLook")
	if not seed or not origin or not look then
		return
	end
	local touch = UI.isTouch
	local gui = Pack.scaled({ Name = "LightsOut", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.25), Size = UDim2.fromOffset(if touch then 460 else 1000, if touch then 34 else 60), ZIndex = 3, Parent = UI.screen() })
	local title = Pack.text("", if touch then 21 else 40, if touch then 4 else 7, { Name = "Title", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = gui })
	TopRow.add("Title", gui, title)
	local sounds = Instance.new("Folder")
	sounds.Name = "LightsOutSounds"
	sounds.Parent = workspace.CurrentCamera
	g = { run = run, plan = D.plan(tonumber(seed) :: number), t0 = tonumber(t0), origin = origin, look = look, gui = gui, title = title, sounds = sounds, state = "", quiet = 0, count = 0, shake = 0, gap = D.Door, tick = 0 }
	Room.start(g.plan, origin, look)
	g.engine = loop("BlackoutEngine", 20, 48)
	g.hum = loop("BlackoutHum", 0, 0)
	Audio.play("BlackoutSwitch", 1)
end

-- the moment the power changes
local function change(state: string, before: string)
	if state == "dark" then
		Audio.play("PowerDown", 0.8)
		if before == "" then
			say("LIGHTS OUT! TAKE THE MONEY", Pack.WHITE, 3)
		elseif before == "cough" then
			say("IT DIED AGAIN! KEEP GOING", GREEN, 2)
		else
			say("DARK: RUN", GREEN, 1.5)
		end
	elseif state == "cough" then
		Audio.play("BlackoutCough", 1)
		say("THE GENERATOR! GET CLEAR", AMBER, D.Cough)
	else
		Audio.play("PowerUp", 0.8)
		say("LIGHT: JUMP THE BEAMS, AVOID THE CAMERAS", RED, 2)
	end
end

local function clocks(t: number)
	-- the second lock: it ticks faster and faster
	local key: number?, ends: number? = nil, nil
	local a = workspace:GetAttribute("LightsOutKey")
	if a then
		local k, e = string.match(a, "^(%d),([%d.]+)$")
		key, ends = tonumber(k), tonumber(e)
	end
	local vault = workspace:GetAttribute("LightsOutVault")
	Room.locks(key, vault ~= nil)
	if key ~= g.key then
		if key then
			Audio.play("BlackoutKey", 1)
			local bolts = workspace:GetAttribute("LightsOutBolts")
			if bolts and g.key then
				Audio.play("RobBolt", 0.8)
			end
			say(if bolts == 1 then "ONE BOLT IS OUT: BACK TO THE OTHER LOCK" elseif bolts == 2 then "TWO ARE OUT: ONCE MORE" else "NOW THE OTHER LOCK, FAST", AMBER, D.KeyTime)
		elseif not vault then
			Audio.play("RobSlip", 0.9)
			say("TOO SLOW: BOTH LOCKS AGAIN", RED, 2)
		end
		g.key = key
	end
	if ends then
		local left = ends - workspace:GetServerTimeNow()
		if os.clock() > g.tick then
			g.tick = os.clock() + math.clamp(left / D.KeyTime, 0.15, 1) * 0.7
			Audio.play("RobTick", 0.7, 1.5 - 0.5 * left / D.KeyTime)
		end
	end
	if vault and not g.vault then
		g.vault = vault
		Audio.play("RobBolt", 1)
		if vault - g.t0 > t + 0.3 then
			say("THE VAULT DOOR NEEDS POWER: TAKE THE REST", GREEN, 3)
		end
	end
	if g.vault and not g.swung and t + g.t0 >= g.vault then
		g.swung = true
		Audio.play("BlackoutVault", 1)
		say("THE VAULT OPENS", GREEN, 2.5)
	end
end

local function frame(dt: number)
	local run = workspace:GetAttribute("LightsOut")
	local cam = workspace.CurrentCamera
	local origin = workspace:GetAttribute("LightsOutAt")
	local close = run and origin and (cam.CFrame.Position - origin).Magnitude < FAR
	if not close then
		stop()
		return
	elseif not g or g.run ~= run then
		begin(run)
		if not g then
			return
		end
	end
	local t = workspace:GetServerTimeNow() - g.t0
	local state, since, left = D.power(g.plan, t)
	local inside = player:GetAttribute("InBlackout") == true
	g.gui.Visible = inside
	if state ~= g.state then
		change(state, g.state)
		g.state = state
	end
	-- the generator turns over: the lamps try, too
	local soft = state == "cough" and (since * 5) % 1 < 0.35
	Room.power(if state == "light" then 1 elseif soft and not GuiService.ReducedMotionEnabled then 0.35 else 0)
	Room.eyes(inside, dt)
	Room.movers(t, state == "light", state == "cough")
	Room.lift(state == "light")
	local gap = D.gap(g.plan, t, workspace:GetAttribute("LightsOutLit") or 0)
	Room.grille(gap)
	if math.floor(gap / D.Door * 4) < math.floor(g.gap / D.Door * 4) then
		Audio.play("BlackoutGrille", 0.8)
	end
	if gap < D.Gap and g.gap >= D.Gap and inside then
		say("THE DOOR IS SHUT: TAKE THE LIFT, IN THE LIGHT", AMBER, 4)
	end
	g.gap = gap
	g.engine.Volume = if state == "light" then 0.35 else 0
	g.hum.Volume = if state == "light" then 0.25 else 0
	clocks(t)
	-- the last light stays: a clock until the bank is shut
	if inside and t > g.plan.back and os.clock() > g.quiet then
		say(string.format("OUT! %d", math.ceil(left)), RED, 0.2)
	elseif os.clock() > g.quiet and g.title.Text ~= "" then
		g.title.Text = ""
	end
	local character = player.Character
	Room.step(character and character:FindFirstChild("HumanoidRootPart") :: BasePart?)
	if g.shake > 0 and not GuiService.ReducedMotionEnabled then
		g.shake = math.max(0, g.shake - dt * 2.5)
		cam.CFrame *= CFrame.new(math.noise(os.clock() * 19, 1) * g.shake, math.noise(os.clock() * 17, 5) * g.shake, 0)
	end
end

local function told(m: any)
	if m.kind == "full" then
		Audio.play("RobFull", 0.7)
		UI.toast("Your bag is full: get to the drop-off", Config.Theme.Money)
		return
	end
	if m.kind == "out" then
		Audio.play("RobAway", 1)
		UI.toast("Out with the bag: bring it to the drop-off", Config.Theme.Money)
		return
	elseif m.kind == "lost" then
		Audio.play("RobCaught", 1)
		UI.toast("The bag stayed in the bank", RED)
		return
	end
	if not g then
		return
	end
	if m.kind == "took" then
		g.count += 1
		local character = player.Character
		if m.tray then
			Room.took(m.tray, character and character:FindFirstChild("HumanoidRootPart") :: BasePart?)
			Audio.play("RobNote", 0.9, 1 + 0.04 * math.min(g.count, 10))
		else
			-- four handfuls, each one higher
			Audio.play("RobCash", 0.9, 0.9 + 0.12 * m.n)
		end
		UI.popup("+" .. Money.cash(m.amount), 0, Config.Theme.Money)
		if m.full then
			Audio.play("RobFull", 1)
			say("BAG FULL: GET OUT", GREEN, 3)
		end
	elseif m.kind == "caught" then
		g.shake = 1
		Audio.play("RobSeen", 1)
		say(if m.why == "beam" then "A BEAM! MONEY LOST" else "A CAMERA! MONEY LOST", RED, 2)
	end
end

function LightsOutClient.init()
	if Config.activeMap() ~= "Yangon" or not Config.Robberies.LightsOut then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local push = remotes:WaitForChild("LightsOutPush") :: RemoteEvent
	push.OnClientEvent:Connect(told)
	RunService:BindToRenderStep("LightsOut", Enum.RenderPriority.Camera.Value + 6, frame)
end

return LightsOutClient
