--[[
	Doing (server, 1 Jan 2027): tells the other players what somebody's hands do, so that they see it too (client/Poses; his own game
	knows it already and doesn't wait). Player attribute Doing = "press|x|y|z|n" (a prompt), "work|..." (a prompt he holds), "getin|..."
	(into his car), "" = he let go. Nothing comes from the player: Roblox tells the server about every prompt. Costs nothing between.
]]

local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local PoseData = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PoseData"))

local Doing = {}
local last: { [Player]: { at: number, n: number, holds: boolean } } = {}

local function stateOf(player: Player)
	local s = last[player]
	if not s then
		s = { at = -1, n = 0, holds = false }
		last[player] = s
	end
	return s
end

function Doing.set(player: Player, what: string, place: Vector3)
	local s = stateOf(player)
	if os.clock() - s.at < 0.2 and what == "press" then
		return -- (five a second are enough to look at)
	end
	s.at, s.n = os.clock(), (s.n + 1) % 100
	player:SetAttribute("Doing", string.format("%s|%.1f|%.1f|%.1f|%d", what, place.X, place.Y, place.Z, s.n))
end

local function prompt(player: Player, what: string, p: ProximityPrompt)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local place = if root then PoseData.place(p, root.Position + Vector3.new(0, 0.3, 0)) else nil
	if place then
		Doing.set(player, what, place)
	end
end

function Doing.init()
	ProximityPromptService.PromptButtonHoldBegan:Connect(function(p, player)
		stateOf(player).holds = true
		prompt(player, "work", p)
	end)
	ProximityPromptService.PromptButtonHoldEnded:Connect(function(_, player)
		stateOf(player).holds = false
		player:SetAttribute("Doing", "")
	end)
	ProximityPromptService.PromptTriggered:Connect(function(p, player)
		if not stateOf(player).holds then
			prompt(player, "press", p)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		last[player] = nil
	end)
end

return Doing
