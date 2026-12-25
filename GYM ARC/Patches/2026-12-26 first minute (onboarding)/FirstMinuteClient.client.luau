-- THE FIRST MINUTE, CLIENT (onboarding, 26 Dec; offline). LocalScript, goes to StarterPlayerScripts.FirstMinuteClient.
-- Shows what the server's FirstStep says, with lifting's FirstLift / FirstRace, menus' First, auras' FirstMinuteFX.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
if player:GetAttribute("FirstMinute") ~= true then player:GetAttributeChangedSignal("FirstMinute"):Wait() end -- (all others: nothing is loaded)
local Shared = ReplicatedStorage:WaitForChild("Shared")
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("FirstMinute")
local First = require(Shared.UI.IconMenus.First)
local FirstLift = require(Shared.FirstLift)
local FirstRace = require(Shared.FirstRace)
local FX = require(Shared.VFX.FirstMinuteFX)
local GrowthFX = require(Shared.VFX.GrowthFX)
local ClientData = require(Shared.ClientData)
local Bars = require(Shared.Config.Bars)
local Config = require(Shared.Config.FirstMinute)
local Machines = require(Shared.Config.Machines)
local UIBus = require(Shared.UI.UIBus)

local win = nil -- what money's server says at the win in the race: { coins = really paid, total }. Nil when Ned was beaten with F: the old card shows then
local turn = 0 -- goes up with every step: a scene that is still waiting sees that it is over
local function step(): string? return player:GetAttribute("FirstStep") end
local function say(event: string, id: string?) remote:FireServer(event, id) end
local function pause(on: boolean) player:SetAttribute("FirstMinutePause", if on then true else nil) end
local function onMachine(): boolean return player:GetAttribute("OnMachine") == true end
local function reps(): number return tonumber(player:GetAttribute("FirstReps")) or 0 end
local function myBench(): Model?
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:GetAttribute("UserId") == player.UserId and m:GetAttribute("MachineId") == "FlatBench" then return m end
	end
	return nil
end
local function canLift(): boolean -- (on a treadmill the big LIFT would do nothing)
	if not onMachine() then return false end
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:GetAttribute("UserId") == player.UserId then
			local def = Machines.ById[m:GetAttribute("MachineId")]
			return def ~= nil and def.trains ~= "Stamina"
		end
	end
	return false
end
-- the server counts a rep when it begins; its scene waits until the bar is really up
local function landed()
	if not onMachine() then return end
	local up, t0 = false, os.clock()
	local link = FirstLift.Landed.Event:Connect(function() up = true end)
	while not up and os.clock() - t0 < 0.8 do task.wait() end
	link:Disconnect()
end
local function sleep(seconds: number, mine: number): boolean task.wait(seconds) return turn == mine end

-- Ned beside his bench: points at you and laughs. A copy only you see (the race makes its own afterwards)
local function nedLaughs(bench: Model, mine: number)
	local npcs = workspace:FindFirstChild("NPCs")
	local real = npcs and npcs:FindFirstChild("NoodleNed")
	local at, character = FirstRace.Bench(bench), player.Character
	local head = character and character:FindFirstChild("Head")
	if not (real and at and head) then return end
	local was = real.Archivable
	real.Archivable = true
	local ned = real:Clone()
	real.Archivable = was
	local root, hip = ned:FindFirstChild("HumanoidRootPart"), ned:FindFirstChildOfClass("Humanoid")
	if not (root and hip) then ned:Destroy() return end
	for _, x in ipairs(ned:GetDescendants()) do
		if x:IsA("ProximityPrompt") or x:IsA("BaseScript") or x:IsA("BillboardGui") then x:Destroy()
		elseif x:IsA("BasePart") then x.Anchored, x.CanCollide = false, false end
	end
	root.Anchored = true
	local exit = (at:GetPivot() * CFrame.new(require(Shared.Config.Poses).BenchPress.exit)).Position + Vector3.new(0, hip.HipHeight + root.Size.Y / 2, 0)
	ned:PivotTo(CFrame.lookAt(exit, Vector3.new(head.Position.X, exit.Y, head.Position.Z)))
	ned.Name, ned.Parent = "FirstMinuteNedLaughs", workspace
	local t0 = os.clock()
	local function turnJoint(part: string, joint: string, cf: CFrame)
		local p = ned:FindFirstChild(part)
		local j = p and p:FindFirstChild(joint)
		if j then j.Transform = cf end
	end
	local link = RunService.Stepped:Connect(function()
		local t = os.clock() - t0
		local up, shake = math.min(t / 0.25, 1), math.sin(t * 22)
		turnJoint("RightUpperArm", "RightShoulder", CFrame.Angles(math.rad(90 * up), 0, 0)) -- the arm points straight at you
		turnJoint("LeftUpperArm", "LeftShoulder", CFrame.Angles(math.rad(35 * up), 0, math.rad(-25 * up))) -- a hand at his belly
		turnJoint("UpperTorso", "Waist", CFrame.Angles(math.rad(-6 + 4 * shake), 0, 0))
		turnJoint("Head", "Neck", CFrame.Angles(math.rad(8 + 5 * shake), 0, 0))
	end)
	task.wait(0.3)
	FirstLift.Say("Laugh")
	local ends = os.clock() + 1.9
	while turn == mine and os.clock() < ends do task.wait() end
	link:Disconnect()
	ned:Destroy()
end

local function liftButton() -- LIFT is there while a child can lift
	local s = step()
	if (s == "Bench" or s == "Race" or (s == "Ned" and not myBench())) and canLift() then First.Lift() elseif s ~= "Ready" then First.LiftAway() end
end

local play = {}
function play.Bench()
	pause(false)
	First.Fill(math.min(reps() / Config.Reps, 1))
	liftButton()
end
function play.Ready(mine)
	pause(true)
	landed()
	if turn ~= mine then return end
	First.Fill(1)
	First.Grow(function() say("grow") end)
end
function play.Grow(mine)
	pause(true)
	First.LiftAway()
	First.Count(nil)
	First.Fill(nil)
	local t0 = os.clock()
	while onMachine() and os.clock() - t0 < 2 do task.wait() end
	if not sleep(0.25, mine) then return end
	GrowthFX.Play({ first = true, onGrow = function() ReplicatedStorage.Remotes.PlayerAction:FireServer("GrowthSpurt") end })
	GrowthFX.WaitDone()
	if turn == mine then say("grown") end
end
function play.Ned(mine)
	pause(true)
	First.LiftAway()
	First.Fill(nil)
	First.Count(nil)
	local bench = myBench()
	while turn == mine and not (bench and onMachine()) do -- walked off: the tutorial's arrow leads to the real Ned, or they lie down again
		pause(false) -- (free meanwhile: other machines work, and the old arrow only shows without the pause)
		liftButton()
		task.wait(0.2)
		bench = myBench()
	end
	pause(true)
	First.LiftAway()
	if turn ~= mine or not sleep(0.4, mine) then return end
	nedLaughs(bench :: Model, mine)
	if turn == mine then say("shown") end
end
function play.Race()
	local bench = myBench()
	if not bench or not FirstRace.Start(bench) then
		pause(false)
		if bench then say("noBench") end -- (not on a bench: the server sees that by itself)
		return
	end
	First.Hold(0.4)
	pause(false)
	liftButton()
end
function play.Walk()
	pause(false)
	First.LiftAway()
	First.Count(nil)
end
function play.Coins(mine)
	pause(true)
	First.LiftAway()
	landed()
	if turn ~= mine then return end
	if player:GetAttribute("OnMachine") == true then First.Shout("YOU WIN!", 1.8) end -- (with F the old win card says it)
	local npcs = workspace:FindFirstChild("NPCs")
	local ned = workspace:FindFirstChild("FirstRaceNed") or (npcs and npcs:FindFirstChild("NoodleNed"))
	task.wait(0.2) -- (the counter comes up at 0 first; the win's message is here by now too)
	if turn ~= mine then return end
	local shown = win ~= nil and FX.NedLoses(player.Character, ned, { coins = win.coins, counter = UIBus.CoinPill, onCoin = UIBus.CoinCount, done = function() if turn == mine then say("counted") end end })
	if not shown and sleep(1.8, mine) then say("counted") end
end
function play.Shop(mine)
	local bar = Bars.List[1]
	pause(onMachine()) -- still tapping from the race: for a moment a tap beside the card is no rep. After it, two reps close the card
	First.Card({ name = "Power Bar", art = "barbell", price = bar.price, buy = function(): boolean
		say("buy")
		local t0 = os.clock()
		while os.clock() - t0 < 4 do
			if Bars.Owned(ClientData.Get()) >= 1 then return true end
			task.wait(0.1)
		end
		return false
	end })
	if sleep(3, mine) then pause(false) end
end
function play.Done()
	pause(false)
	FirstRace.Stop()
	First.Card(nil)
	First.Clear()
	FX.Clear()
end

-- one broken scene must never hold the child: the taps come back, the server's limits go on, and GROW (no limit) is tried again
local show
function show()
	turn += 1
	local mine, name = turn, step() or "Done"
	if name ~= "Shop" then First.Card(nil) end
	task.spawn(function()
		local ok, err = pcall(play[name] or play.Done, mine)
		if not ok then
			warn("[FirstMinuteClient] " .. name .. ": " .. tostring(err))
			if turn == mine then pause(false) end
			if name == "Ready" and sleep(1, mine) then show() end
		end
	end)
end

FirstRace.Watch(First.Race)
ReplicatedStorage.Remotes:WaitForChild("BossBanner").OnClientEvent:Connect(function(kind, info) if kind == "NedRace" then win = info end end)
First.Met.Event:Connect(function(id) say("met", id) end)
player:GetAttributeChangedSignal("FirstMinuteGlow"):Connect(function() First.Good(player:GetAttribute("FirstMinuteGlow") == true) end)
player:GetAttributeChangedSignal("OnMachine"):Connect(liftButton)
player:GetAttributeChangedSignal("FirstReps"):Connect(function()
	if step() == "Bench" then First.Fill(math.min(reps() / Config.Reps, 1)) end
end)
FirstLift.Landed.Event:Connect(function(n, big)
	FX.Rep(player.Character, { n = n, good = big == true })
	if step() == "Bench" or (step() == "Ready" and n <= Config.Reps) then First.Count(n, big == true or n == 1) end
end)
player:GetAttributeChangedSignal("FirstStep"):Connect(show)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() if player:GetAttribute("FirstMinute") ~= true then show() end end)
task.spawn(FX.Warm)
UIBus.WaitForMenu()
task.wait(0.6) -- (the old tutorial's TutorialStart goes first: it moves a new player to the start spot, then comes the bench)
show()
say("ready")
