-- FirstRace (ReplicatedStorage.Shared.FirstRace), 26 Dec 2026, lifting: Noodle Ned lifts on the bench beside a new player and
-- loses. Only this player sees him there (a local copy), so ten new players can race at once and no bench is really taken.
--   FirstRace.Start(yourBench) -> true when he is on a bench (false: you aren't on yours, or none free near you)
--   FirstRace.Stop(): away, no winner. He also goes by himself: you get off or die before you won, the switch goes off, or 12 s
--   after you won (until then he stands there for the coins, also when you got up)
--   FirstRace.Finished fires when you win.
--   FirstRace.Watch(First.Race): all the fight bar needs. fn(yours, his, goal) now and after every rep, fn(nil) = no race, hide it
-- The server gives the prize: it counts the same Goal reps itself, never this event.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local FirstLift = require(Shared:WaitForChild("FirstLift"))

local FirstRace = {}
FirstRace.Goal = 8
FirstRace.Reach = 30 -- studs to his bench
FirstRace.NedAt = { 0.4, 1.8, 3.4, 5.4, 8, 11 } -- seconds of his reps: quick at first, then he dies
FirstRace.Finished = Instance.new("BindableEvent")
local changed = Instance.new("BindableEvent")

-- his reps: at most one ahead of you, and never the last two, so whoever keeps lifting wins, however slowly
function FirstRace.NedReps(t: number, yours: number): number
	local reps = 0
	for _, at in ipairs(FirstRace.NedAt) do if t >= at then reps += 1 end end
	return math.min(reps, yours + 1, FirstRace.Goal - 2)
end

local race = nil
function FirstRace.Watch(fn): RBXScriptConnection
	local function tell()
		if race then fn(race.yours, race.his, FirstRace.Goal) else fn(nil) end
	end
	tell()
	return changed.Event:Connect(tell)
end
local function free(model): boolean return model:GetAttribute("UserId") == nil and model:FindFirstChild("Occupant") == nil end
function FirstRace.Bench(mine: Model): Model?
	local best, near = nil, FirstRace.Reach
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do
		if model ~= mine and model:IsDescendantOf(workspace) and model:GetAttribute("MachineId") == "FlatBench" and free(model) then
			local d = (model:GetPivot().Position - mine:GetPivot().Position).Magnitude
			if d < near then best, near = model, d end
		end
	end
	return best
end
local function realNed(): Model?
	local npcs = workspace:FindFirstChild("NPCs")
	return npcs and npcs:FindFirstChild("NoodleNed")
end
local hidden = {} -- [his name tag / F prompt] = was it on
local function hideReal(on: boolean)
	local ned = realNed()
	for _, d in ipairs(ned and ned:GetDescendants() or {}) do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = if on then 1 else 0
		elseif d:IsA("BillboardGui") or d:IsA("ProximityPrompt") then
			if on then
				hidden[d] = d.Enabled
				d.Enabled = false
			elseif hidden[d] ~= nil and not d.Enabled then -- (the game switched it on meanwhile: stays on)
				d.Enabled = hidden[d]
			end
		end
	end
	if not on then table.clear(hidden) end
end
local function sit(ned: Model, bench: Model)
	local def = require(Shared.Config.Machines).ById.FlatBench
	ned:PivotTo(bench:GetPivot() * require(Shared.Config.Poses)[def.pose].body)
	local marker = Instance.new("ObjectValue")
	marker.Name, marker.Value, marker.Parent = "Occupant", ned, bench -- (MachineClient poses whoever this names)
	return marker
end
local function stand(ned: Model, bench: Model)
	local hip, root = ned:FindFirstChildOfClass("Humanoid"), ned:FindFirstChild("HumanoidRootPart")
	local at = bench:GetPivot()
	local exit = at * CFrame.new(require(Shared.Config.Poses).BenchPress.exit)
	ned:PivotTo(CFrame.new(exit.Position + Vector3.new(0, hip.HipHeight + root.Size.Y / 2, 0)) * at.Rotation)
end
local function rep(bench: Model) bench:SetAttribute("Reps", (bench:GetAttribute("Reps") or 0) + 1) end
-- a player or one of the gym's own people got on his bench
local function taken(r): boolean
	if not r.bench.Parent or r.bench:GetAttribute("UserId") ~= nil then return true end
	for _, c in ipairs(r.bench:GetChildren()) do if c.Name == "Occupant" and c ~= r.marker then return true end end
	return false
end
local function onRep()
	local r = race
	if not r or r.over then return end
	r.yours += 1
	r.over = r.yours >= FirstRace.Goal
	changed:Fire()
	if not r.over then return end
	require(Shared.Audio).Play2D("RivalWin")
	-- his last rep fails, then he stands beside the bench, head down
	if r.marker and not taken(r) then
		r.bench:SetAttribute("RepFailed", true)
		rep(r.bench)
	end
	FirstRace.Finished:Fire()
	task.delay(12, function() if race == r then FirstRace.Stop() end end)
	task.delay(0.8, function() -- (26 Dec, was 1.6: the card came before you saw him lose)
		if race ~= r then return end
		if r.marker then
			r.bench:SetAttribute("RepFailed", nil)
			r.marker:Destroy()
			r.marker = nil
			stand(r.ned, r.bench)
		end
		r.slump = os.clock()
	end)
end
local SLUMP = { { "UpperTorso", "Waist", -28 }, { "Head", "Neck", -32 }, { "RightUpperArm", "RightShoulder", 24 }, { "LeftUpperArm", "LeftShoulder", 24 } }
function FirstRace.Start(mine: Model): boolean
	FirstRace.Stop()
	if not FirstLift.On() or mine:GetAttribute("UserId") ~= Players.LocalPlayer.UserId then return false end
	local bench, source = FirstRace.Bench(mine), realNed()
	if not bench or not source or not source:FindFirstChild("HumanoidRootPart") then return false end
	local was = source.Archivable
	source.Archivable = true
	local ned = source:Clone()
	source.Archivable = was
	for _, d in ipairs(ned:GetDescendants()) do
		if d:IsA("ProximityPrompt") or d:IsA("BaseScript") or d:IsA("BillboardGui") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored, d.CanCollide = false, false end -- (only the root holds him, the joints pose the rest)
	end
	ned.HumanoidRootPart.Anchored = true
	ned.Name = "FirstRaceNed"
	ned.Parent = workspace
	hideReal(true)
	local r = { mine = mine, ned = ned, bench = bench, marker = sit(ned, bench), start = os.clock(), yours = 0, his = 0 }
	race = r
	r.conns = {
		FirstLift.Landed.Event:Connect(onRep),
		RunService.Stepped:Connect(function()
			local now = os.clock()
			-- (once you have won he stays for the coins, also when you get up)
			local off = not mine.Parent or mine:GetAttribute("UserId") ~= Players.LocalPlayer.UserId
			if not FirstLift.On() or (off and not r.over) then FirstRace.Stop() return end
			-- his bench got taken: he takes the next one, the score stays; none free = he stands beside it and waits for one
			if r.marker and taken(r) then
				if r.over then r.bench:SetAttribute("RepFailed", nil) end
				r.marker:Destroy()
				r.marker = nil
				if r.bench.Parent then stand(ned, r.bench) end
			end
			if r.slump then
				local k = math.min((now - r.slump) / 0.5, 1)
				for _, j in ipairs(SLUMP) do
					local part = ned:FindFirstChild(j[1])
					local joint = part and part:FindFirstChild(j[2])
					if joint then joint.Transform = CFrame.Angles(math.rad(j[3] * k), 0, 0) end
				end
				return
			end
			if r.over then return end
			if not r.marker then
				if now < (r.look or 0) then return end
				r.look = now + 0.5
				local other = FirstRace.Bench(mine)
				if not other then return end
				r.bench, r.marker = other, sit(ned, other)
			end
			local his = FirstRace.NedReps(now - r.start, r.yours)
			if his > r.his then
				r.his = his
				rep(r.bench)
				changed:Fire()
			end
		end),
	}
	changed:Fire()
	return true
end
function FirstRace.Stop()
	local r = race
	if not r then return end
	race = nil
	for _, c in ipairs(r.conns) do c:Disconnect() end
	if r.marker then
		r.bench:SetAttribute("RepFailed", nil)
		r.marker:Destroy()
	end
	r.ned:Destroy()
	hideReal(false)
	changed:Fire()
end
return FirstRace
