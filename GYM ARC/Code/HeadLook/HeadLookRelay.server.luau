--!strict
-- (15 Dec, head look) passes each player's head angles (yaw, pitch in radians) to everyone else; clamps and rate-limits
-- them (12 per second max) so a client cannot flood or twist heads backwards. Cosmetic only.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:FindFirstChild("HeadLook") :: RemoteEvent?
if not remote then
	local r = Instance.new("RemoteEvent")
	r.Name = "HeadLook"
	r.Parent = ReplicatedStorage
	remote = r
end
local MAX_YAW, MAX_PITCH = math.rad(70), math.rad(35)
local last: { [Player]: number } = {}

(remote :: RemoteEvent).OnServerEvent:Connect(function(player: Player, yaw: any, pitch: any)
	if typeof(yaw) ~= "number" or typeof(pitch) ~= "number" or yaw ~= yaw or pitch ~= pitch then return end
	local now = os.clock()
	if now - (last[player] or 0) < 1 / 12 then return end
	last[player] = now
	yaw = math.clamp(yaw, -MAX_YAW, MAX_YAW)
	pitch = math.clamp(pitch, -MAX_PITCH, MAX_PITCH)
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then (remote :: RemoteEvent):FireClient(other, player, yaw, pitch) end
	end
end)
Players.PlayerRemoving:Connect(function(p) last[p] = nil end)
