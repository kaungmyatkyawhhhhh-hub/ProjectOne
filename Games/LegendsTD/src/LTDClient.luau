--!strict
-- LTDClient: starts the match picture and the buttons, and plays what the server announces.
local LTD = game:GetService("ReplicatedStorage"):WaitForChild("LTD")
local StarterGui, Run = game:GetService("StarterGui"), game:GetService("RunService")
local Cfg = require(LTD:WaitForChild("Config")) :: any
local State = LTD:WaitForChild("State")
Cfg.use(State:GetAttribute("Legend") or "Silbon") -- before the others read it
local Boss, World, Hud, Art = require(LTD:WaitForChild("BossScene")) :: any, require(LTD:WaitForChild("World")) :: any, require(LTD:WaitForChild("Hud")) :: any, require(LTD:WaitForChild("Art")) :: any
local Music = require(LTD:WaitForChild("Music")) :: any
local Act, Fx, Snap = LTD:WaitForChild("Act") :: RemoteEvent, LTD:WaitForChild("Fx") :: RemoteEvent, LTD:WaitForChild("Snap") :: UnreliableRemoteEvent
local rgb = Color3.fromRGB
State:GetAttributeChangedSignal("Legend"):Connect(function()
	Cfg.use(State:GetAttribute("Legend"))
	Hud.curtain()
	World.legend()
	Hud.legend()
end)
for _, c in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health } do
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, c, false)
end
local function entrance()
	Boss.play(function()
		Act:FireServer("Skip")
	end)
end
local on = {} :: any
local told = false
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
function on.leak()
	Art.sound("leak", 0.5)
	Hud.hurt()
end
function on.boss()
	told = false
	task.spawn(entrance)
end
function on.whistle()
	Music.duck(2)
	Hud.whistleSound()
	World.whistle()
	Hud.toast("His whistle stops your units!", rgb(214, 180, 255))
end
function on.hop()
	World.hop()
	if not told then
		told = true
		Hud.toast("The hut can jump! Put units further down the road.", rgb(170, 220, 255), 3.5)
	end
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
	Hud.step(dt)
	Music.step(dt)
end)
-- a wide first look at the map
local me = game:GetService("Players").LocalPlayer
me.CameraMaxZoomDistance = 60
task.spawn(function()
	local body = me.Character or me.CharacterAdded:Wait()
	local head = body:WaitForChild("Head", 10) :: BasePart?
	if not head then
		return
	end
	task.wait(0.3)
	local cam = workspace.CurrentCamera
	me.CameraMinZoomDistance = 27
	task.wait(0.1)
	cam.CFrame = CFrame.lookAt(head.Position + Vector3.new(0, 16, 20), head.Position)
	task.wait(0.4)
	me.CameraMinZoomDistance = 0.5
end)
