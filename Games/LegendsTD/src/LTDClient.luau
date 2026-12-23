--!strict
-- LTDClient: starts the match picture and the buttons, and plays what the server announces.
local LTD = game:GetService("ReplicatedStorage"):WaitForChild("LTD")
local StarterGui, Run = game:GetService("StarterGui"), game:GetService("RunService")
local Cfg = require(LTD:WaitForChild("Config")) :: any
local State = LTD:WaitForChild("State")
Cfg.use(State:GetAttribute("Legend") or "Silbon", State:GetAttribute("Hard") == true, State:GetAttribute("Map"), State:GetAttribute("Endless") == true) -- before the others read it
local Boss, World, Hud, Art = require(LTD:WaitForChild("BossScene")) :: any, require(LTD:WaitForChild("World")) :: any, require(LTD:WaitForChild("Hud")) :: any, require(LTD:WaitForChild("Art")) :: any
local Music, Home = require(LTD:WaitForChild("Music")) :: any, require(LTD:WaitForChild("Home")) :: any
local Act, Fx, Snap = LTD:WaitForChild("Act") :: RemoteEvent, LTD:WaitForChild("Fx") :: RemoteEvent, LTD:WaitForChild("Snap") :: UnreliableRemoteEvent
local rgb = Color3.fromRGB
for _, c in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health } do
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, c, false)
end
local function entrance()
	Boss.play(function()
		Act:FireServer("Skip")
	end)
end
local Reveal, Weather = require(LTD:WaitForChild("Reveal")) :: any, require(LTD:WaitForChild("Weather")) :: any
local on = {} :: any
local told = false
function on.travel(e)
	Hud.travel(e.map)
end
function on.stay()
	Hud.stay()
	Hud.toast("The trip did not work. Try again!", rgb(255, 120, 110), 3)
end
function on.wave(e)
	Hud.banner(`WAVE {e.n}`, rgb(255, 238, 206))
	Art.sound("wave", 0.35, 1.1225) -- G to A: the key of the music
end
function on.omen(e)
	Music.duck(2.5)
	if Cfg.Whistle then
		Hud.whistleSound()
	else
		for i = 0, 3 do
			task.delay(i * 0.5, Art.sound, "stomp", 0.25 + 0.12 * i, 0.85)
		end
	end
	Hud.toast(Cfg.OmenWaves[e.n], rgb(214, 180, 255), 4)
end
function on.clear(e)
	if e.n < #Cfg.Waves then -- the last one belongs to the boss
		Art.sound("clear", 0.4, 1.1225)
		Hud.toast(`Wave clear! +{Cfg.WaveBonus} coins`, rgb(150, 245, 160))
	end
end
function on.bought(e)
	Hud.bought(e)
end
function on.again()
	World.look(false)
	Hud.banner("SECOND CHANCE!", rgb(255, 214, 90))
	if Cfg.Endless then
		Hud.toast("This run does not count for the best list.", rgb(206, 212, 236), 3.5)
	end
	Art.sound("clear", 0.5)
end
function on.leak()
	Art.sound("leak", 0.5)
	Hud.hurt()
end
function on.boss(e)
	told = false
	if e.again then -- Endless: you know his entrance
		Hud.banner(`{Cfg.Title} IS BACK!`, rgb(255, 120, 110))
		if Cfg.Whistle then
			Hud.whistleSound()
		else
			Art.sound("stomp", 0.6, 0.85)
		end
		return
	end
	task.spawn(entrance)
end
function on.whistle()
	Music.duck(2)
	Hud.whistleSound()
	Weather.gust()
	World.whistle()
	Hud.toast("His whistle stops your units!", rgb(214, 180, 255))
end
function on.hop()
	World.hop()
	Weather.gust()
	if not told then
		told = true
		Hud.toast("The hut can jump! Put units further down the road.", rgb(170, 220, 255), 3.5)
	end
end
function on.hat(e)
	World.hat(e.id)
	if not told then -- after that the sign over it says enough
		told = true
		Hud.toast(Cfg.Throw.Say, rgb(255, 214, 90), 3)
	end
end
function on.unhat(e)
	World.unhat(e.id)
end
function on.bow()
	Hud.toast(Cfg.Bow.Say, rgb(150, 245, 160), 3)
	Art.sound("prize", 0.35, 0.9)
end
-- whoever bowed really bends down, for everyone to see
local function bend(ch: Model?)
	local torso = ch and (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("HumanoidRootPart"))
	local joint: any = torso and (torso:FindFirstChild("Waist") or torso:FindFirstChild("RootJoint"))
	if not joint or joint:GetAttribute("Bends") then
		return
	end
	local what, key = joint, "C0"
	if joint:IsA("AnimationConstraint") then -- newer avatars hang together by attachments
		what, key = joint.Attachment0, "CFrame"
	end
	local rest = what[key]
	joint:SetAttribute("Bends", true)
	local go = game:GetService("TweenService"):Create(what, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { [key] = rest * CFrame.Angles(math.rad(if joint.Name == "Waist" then -62 else 40), 0, 0) })
	go.Completed:Connect(function()
		what[key] = rest
		joint:SetAttribute("Bends", nil)
	end)
	go:Play()
end
function on.spill(e)
	local p = game:GetService("Players"):GetPlayerByUserId(e.who)
	bend(p and p.Character)
	Hud.banner("HE BOWS BACK!", rgb(150, 235, 255))
	Hud.toast("His water runs out. Hit him now!", rgb(170, 230, 255), 3)
	Art.sound("clear", 0.5, 0.9)
end
function on.trick(e)
	Hud.toast(Cfg.Enemies[e.kind].Say, rgb(255, 214, 130), 3.2)
end
State:GetAttributeChangedSignal("Count"):Connect(function() -- 3, 2, 1 before the first wave
	local n = State:GetAttribute("Count") or 0
	if n > 0 then
		Hud.banner(tostring(n), rgb(255, 238, 206))
		Art.sound("click", 0.8, 1.5)
	end
end)
function on.bag()
	Hud.toast(Cfg.Bag.Say, rgb(255, 196, 120))
	Art.sound(if Cfg.Hop then "honk" else "creak", 0.6)
end
function on.bossdown()
	World.fall()
end
on["end"] = function(e)
	task.spawn(Hud.finish, e)
end
function on.goal(e)
	task.delay(1.3, function() -- after the words about the wave
		Hud.toast(`Goal done: {e.text}! Get your gold in GOALS.`, rgb(130, 245, 150), 3.5)
		Art.sound("prize", 0.4)
	end)
end
function on.gift(e)
	Hud.gave(e.gold)
end
function on.code(e)
	Hud.code(if e.gold then `It works: +{e.gold} gold!` else e.why, e.gold ~= nil)
	Art.sound(if e.gold then "prize" else "pop", 0.4)
end
function on.guest(e)
	task.delay(2, function()
		Hud.toast(if e.n == 0 then `You came with a friend's invite: +{e.gold} gold!` elseif e.n == 1 then `A friend you invited has played: +{e.gold} gold!` else `{e.n} friends you invited have played: +{e.gold} gold!`, rgb(255, 214, 90), 5)
		Art.sound("prize", 0.4)
	end)
end
function on.friend(e)
	Hud.toast(`{e.name} is here: 10% more gold together!`, rgb(130, 245, 150), 4)
	Art.sound("prize", 0.35)
end
function on.crate(e)
	task.spawn(Hud.crate, e)
end
function on.deny(e)
	Hud.toast(e.why, rgb(255, 120, 110))
	Art.sound("deny", 0.4)
end
Fx.OnClientEvent:Connect(function(list: { any })
	for _, e in list do
		if on[e.t] then
			on[e.t](e)
		end
	end
end)
Snap.OnClientEvent:Connect(World.snap)
Run.RenderStepped:Connect(function(dt: number)
	World.step(dt)
	Home.step(dt)
	Reveal.step(dt)
	Hud.step(dt)
	Music.step(dt)
	Weather.step(dt)
end)
-- THE CAMERA. Behind you in the lobby, high over the map in a match. You can always turn and zoom it yourself.
local Players = game:GetService("Players")
local me = Players.LocalPlayer
local Views = { home = { turn = CFrame.Angles(math.rad(-7), 0, 0), far = 15, low = 0 }, map = { turn = CFrame.Angles(math.rad(-38.7), 0, 0), far = 25.6, low = 0 } } :: any
local mine: any = nil -- how you had it in your last match
local function view(name: string, time: number)
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	local cam, to, t = workspace.CurrentCamera, Views[name], 0
	local turn, far, low = cam.CFrame.Rotation, (cam.CFrame.Position - cam.Focus.Position).Magnitude, hum.CameraOffset.Y
	if cam.CameraType ~= Enum.CameraType.Custom then -- it is still looking at the beaten boss: go on from where you were
		turn, far = (mine or Views.map).turn, (mine or Views.map).far
	end
	local goal = if name == "map" and mine then mine else to
	if game:GetService("GuiService").ReducedMotionEnabled then
		time = 0
	end
	Run:UnbindFromRenderStep("LTD_View")
	Run:BindToRenderStep("LTD_View", Enum.RenderPriority.Camera.Value - 1, function(dt: number)
		if cam.CameraType ~= Enum.CameraType.Custom then -- a scene has it
			return
		end
		t += math.min(dt, 0.05) -- a phone can need a third of a second for one frame while loading: never skip the move
		local x = if time > 0 then math.min(1, t / time) else 1
		x = x * x * (3 - 2 * x)
		cam.CFrame = turn:Lerp(goal.turn, x) + cam.CFrame.Position
		hum.CameraOffset = Vector3.new(0, low + (to.low - low) * x, 0)
		local d = far + (goal.far - far) * x
		me.CameraMaxZoomDistance = 200 -- min may never be above max
		me.CameraMinZoomDistance = d
		me.CameraMaxZoomDistance = d
		if t > time + 0.2 and (math.abs((cam.CFrame.Position - cam.Focus.Position).Magnitude - d) < 1 or t > time + 1) then
			me.CameraMaxZoomDistance = if name == "home" then 20 else 60 -- in the hall it stays under the roof
			me.CameraMinZoomDistance = 0.5
			Run:UnbindFromRenderStep("LTD_View")
		end
	end)
end
local function atHome(): boolean
	return State:GetAttribute("Phase") == "Ready"
end
-- to the start of this place. Friends stand next to each other
local function stand()
	local all, n = Players:GetPlayers(), 1
	table.sort(all, function(a, b)
		return a.UserId < b.UserId
	end)
	n = table.find(all, me) or 1
	local spot
	for i = n, n + #all do -- your own place, or the next free one
		local side = if i % 2 == 0 then i / 2 else -(i - 1) / 2
		spot = Cfg.Spawn + Vector3.new(2.6 * side, 1, 1.4 * math.abs(side))
		local free = true
		for _, p in all do
			local at = p ~= me and p.Character and p.Character:GetPivot().Position
			free = free and not (at and ((at - spot) * Vector3.new(1, 0, 1)).Magnitude < 2)
		end
		if free then
			break
		end
	end
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		(me.Character :: Model):PivotTo(CFrame.new(spot) * CFrame.Angles(0, if Cfg.Map == "Lobby" then 0 else math.pi, 0))
	end
end
local was = State:GetAttribute("Phase")
State:GetAttributeChangedSignal("Phase"):Connect(function()
	local now, cam = State:GetAttribute("Phase"), workspace.CurrentCamera
	if now == "Result" and cam.CameraType == Enum.CameraType.Custom then
		mine = { turn = cam.CFrame.Rotation, far = math.clamp((cam.CFrame.Position - cam.Focus.Position).Magnitude, 8, 60) }
	elseif was == "Result" and now ~= "Ready" and cam.CameraType == Enum.CameraType.Custom then -- again on the same map
		view("map", 0.5)
	end
	was = now
end)
-- another legend, another map or both. Only a new map needs the curtain
local function change()
	local legend, hard, place, endless = State:GetAttribute("Legend"), State:GetAttribute("Hard") == true, State:GetAttribute("Map"), State:GetAttribute("Endless") == true
	local moved = place ~= Cfg.Map
	if not moved and legend == Cfg.Legend and hard == Cfg.Hard and endless == Cfg.Endless then
		return
	end
	Cfg.use(legend, hard, place, endless)
	Hud.legend()
	if not moved then
		return
	end
	World.legend()
	mine = nil
	task.wait(0.1) -- the server has moved everyone to the new place first
	stand()
	view(if Cfg.Map == "Lobby" then "home" else "map", 0)
	task.wait(0.5) -- its shadows are worked out behind the picture
	Hud.arrive()
end
State:GetAttributeChangedSignal("Legend"):Connect(change)
State:GetAttributeChangedSignal("Hard"):Connect(change)
State:GetAttributeChangedSignal("Endless"):Connect(change)
State:GetAttributeChangedSignal("Map"):Connect(change)
local function arrive(body: Model)
	if body:WaitForChild("Humanoid", 10) and body:WaitForChild("Head", 10) then
		task.wait(0.3)
		stand()
		view(if atHome() then "home" else "map", 0)
	end
end
me.CharacterAdded:Connect(arrive)
if me.Character then
	task.spawn(arrive, me.Character)
else -- a slow avatar: look at the hall from where you will stand, not at the inside of the roof
	local wait_
	wait_ = Run.RenderStepped:Connect(function()
		if me.Character then
			wait_:Disconnect()
			return
		end
		local v = if Cfg.Map == "Lobby" then Views.home else Views.map
		workspace.CurrentCamera.CFrame = v.turn + Cfg.Spawn + Vector3.new(0, 1.7, 0) + v.turn.LookVector * -v.far
	end)
end
