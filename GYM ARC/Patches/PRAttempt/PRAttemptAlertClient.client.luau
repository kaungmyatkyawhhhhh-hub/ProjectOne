-- PRAttemptAlertClient (10 Dec 2026, batch 3 #7): "Name is attempting 875 LB!" for people near a PR ATTEMPT
-- (Shared.UI.PRAttempt; the server sets the lifter's "PRAttempt" attribute = "875 LB|time", plate tier 4+ only).
-- Owner rule (10 Dec: no overstimulation): small and rare: a normal queued toast (Notify waits for moments and the top
-- banner), only within 40 studs, at most one every 5 min for the viewer, never in the tutorial or the first 3 min.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Notify = require(Shared.UI:WaitForChild("Notify"))
local UIBus = require(Shared.UI:WaitForChild("UIBus"))
local Theme = require(Shared.UI:WaitForChild("Theme"))

local player = Players.LocalPlayer
local RANGE, GAP, SESSION_START = 40, 300, 180
local lastShown = -math.huge

local function root(p: Player): BasePart?
	local c = p.Character
	return c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function watch(other: Player)
	if other == player then return end
	other:GetAttributeChangedSignal("PRAttempt"):Connect(function()
		local value = other:GetAttribute("PRAttempt")
		if type(value) ~= "string" then return end
		local weight = string.split(value, "|")[1]
		if weight == "" or os.clock() - lastShown < GAP or time() < SESSION_START then return end
		if (UIBus.TutorialRunning and UIBus.TutorialRunning()) or (UIBus.InTutorial and UIBus.InTutorial()) then return end
		local a, b = root(player), root(other)
		if not a or not b or (a.Position - b.Position).Magnitude > RANGE then return end
		lastShown = os.clock()
		Notify.Toast(other.DisplayName .. " is attempting " .. weight .. "!", nil, "dumbbell", Theme.Colors.Gold, "prattempt")
	end)
end

for _, other in ipairs(Players:GetPlayers()) do watch(other) end
Players.PlayerAdded:Connect(watch)
