-- Phone-budget check for the North Star dragon (founder 8 Dec: "frame time with 6 dragons on screen").
-- Run in Play, CLIENT datamodel, through MCP execute_luau (after pressing the menu's PLAY). It runs in the plugin's own
-- Lua context, so it requires its OWN copy of DragonAura (never call Init here: that starts a second sweep).
-- 1) baseline: frame dt for 8 s with no test rigs
-- 2) 6 rigs: the local player + 5 still dummies (clones of your character, scripts stripped) at 8 / 14 / 22 / 35 / 50
--    studs, so all three tiers run (near 30 Hz with detail, far FAR_HZ, plus your own full rate)
-- 3) report avg / p95 frame ms for both, and DragonAura.StepMs (CPU of the whole dragon step for these 6 rigs).
-- Phone estimate: ~4x the Studio PC CPU number (low-end phones vs this PC); budget = 1.5 ms of a 16.7 ms frame.
local RS = game:GetService("RunService")
local plr = game.Players.LocalPlayer
local ch = plr.Character
local hrp = ch.HumanoidRootPart
local DA = require(game.ReplicatedStorage.Shared.VFX.DragonAura)

local function sample(sec)
	local t = {}
	local conn = RS.RenderStepped:Connect(function(dt) table.insert(t, dt * 1000) end)
	task.wait(sec)
	conn:Disconnect()
	table.sort(t)
	local sum = 0
	for _, v in t do sum += v end
	return sum / math.max(#t, 1), t[math.max(1, math.floor(#t * 0.95))] or 0, #t
end

local a0, p0 = sample(8)
ch.Archivable = true
local folder = Instance.new("Folder")
folder.Name = "BenchDummies"
folder.Parent = workspace
local dummies = {}
for i, dist in { 8, 14, 22, 35, 50 } do
	local d = ch:Clone()
	for _, s in d:GetDescendants() do
		if s:IsA("LuaSourceContainer") then s:Destroy() end
	end
	d.Name = "BenchDummy" .. i
	local ang = i * 1.2
	d:PivotTo(hrp.CFrame * CFrame.new(math.cos(ang) * dist, 0, math.sin(ang) * dist))
	d.HumanoidRootPart.Anchored = true
	d.Parent = folder
	table.insert(dummies, d)
	DA.Attach(d, false)
end
DA.Attach(ch, true) -- a 6th rig in this context = the local one (the game's own copy also runs: that is the real 7th)
task.wait(1)
DA.StepMs = 0
local a1, p1, n1 = sample(10)
local stepMs = DA.StepMs
for _, d in dummies do DA.Detach(d) end
DA.Detach(ch)
folder:Destroy()
return string.format(
	"baseline frame %.2f ms avg / %.2f p95 | 6 test rigs: %.2f avg / %.2f p95 (%d frames) | DragonAura step CPU %.3f ms (6 rigs) -> phone est %.2f ms (budget 1.5)",
	a0, p0, a1, p1, n1, stepMs, stepMs * 4)
