--!strict
-- (15 Dec, head look) players turn their head toward where they look: the local player follows the camera's look
-- direction; up to 70 deg to the side and 35 deg up/down, never backwards (a target behind relaxes to straight ahead),
-- split over Neck (most) and Waist (a little). Off during lifts (OnMachine) and poses (character "Pose").
-- Applied on Motor6D.Transform after the Animator (PreSimulation), so it rides on top of every animation and never
-- touches C0 (StageBodyClient owns C0 for the body stages). Our angles go to the server at most 10 times a second
-- (ReplicatedStorage.HeadLook), others' angles come back and are eased in.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local remote = ReplicatedStorage:WaitForChild("HeadLook") :: RemoteEvent
local me = Players.LocalPlayer

local MAX_YAW = math.rad(70)
local MAX_PITCH = math.rad(35)
local BEHIND = math.rad(110) -- past this the target counts as behind: look ahead again
local SEND_EVERY = 0.1
local NEAR = 110
local NECK_YAW, WAIST_YAW = 0.65, 0.35
local NECK_PITCH, WAIST_PITCH = 0.8, 0.2

type Look = { yaw: number, pitch: number, goalYaw: number, goalPitch: number }
local looks: { [Player]: Look } = {}

local function lookOf(p: Player): Look
	local l = looks[p]
	if not l then
		l = { yaw = 0, pitch = 0, goalYaw = 0, goalPitch = 0 }
		looks[p] = l
	end
	return l
end

local function busy(p: Player, char: Model): boolean
	return p:GetAttribute("OnMachine") == true or char:GetAttribute("Pose") ~= nil
		or p:GetAttribute("Skating") == true or char:GetAttribute("ArmWrestleSide") ~= nil
end

-- the local player's goal from the camera
local function myGoal(char: Model): (number, number)
	local torso = char:FindFirstChild("UpperTorso") :: BasePart?
	local cam = Workspace.CurrentCamera
	if not torso or not cam or busy(me, char) then return 0, 0 end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then return 0, 0 end
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local base = if root then root.CFrame else torso.CFrame
	local dir = base:VectorToObjectSpace(cam.CFrame.LookVector)
	local yaw = math.atan2(-dir.X, -dir.Z)
	if math.abs(yaw) > BEHIND then return 0, 0 end
	local pitch = math.asin(math.clamp(dir.Y, -1, 1))
	return math.clamp(yaw, -MAX_YAW, MAX_YAW), math.clamp(pitch, -MAX_PITCH, MAX_PITCH)
end

remote.OnClientEvent:Connect(function(p: Player, yaw: number, pitch: number)
	if p == me or typeof(yaw) ~= "number" or typeof(pitch) ~= "number" then return end
	local l = lookOf(p)
	l.goalYaw = math.clamp(yaw, -MAX_YAW, MAX_YAW)
	l.goalPitch = math.clamp(pitch, -MAX_PITCH, MAX_PITCH)
end)
Players.PlayerRemoving:Connect(function(p) looks[p] = nil end)

local lastSent, sentYaw, sentPitch = 0, 0, 0
RunService.PreSimulation:Connect(function(dt)
	local cam = Workspace.CurrentCamera
	local eye = if cam then cam.CFrame.Position else Vector3.zero
	local k = 1 - math.exp(-dt * 8)
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		if not char then continue end
		local torso = char:FindFirstChild("UpperTorso") :: BasePart?
		local head = char:FindFirstChild("Head")
		local neck = head and head:FindFirstChild("Neck") :: Motor6D?
		local waist = torso and torso:FindFirstChild("Waist") :: Motor6D?
		if not torso or not neck then continue end
		if p ~= me and (torso.Position - eye).Magnitude > NEAR then continue end
		local l = lookOf(p)
		if p == me then
			l.goalYaw, l.goalPitch = myGoal(char)
		elseif busy(p, char) then
			l.goalYaw, l.goalPitch = 0, 0
		end
		l.yaw += (l.goalYaw - l.yaw) * k
		l.pitch += (l.goalPitch - l.pitch) * k
		if math.abs(l.yaw) < 1e-3 and math.abs(l.pitch) < 1e-3 then continue end
		neck.Transform = neck.Transform * CFrame.Angles(l.pitch * NECK_PITCH, l.yaw * NECK_YAW, 0)
		if waist then waist.Transform = waist.Transform * CFrame.Angles(l.pitch * WAIST_PITCH, l.yaw * WAIST_YAW, 0) end
	end
	-- send ours at most 10 Hz, only when it moved more than ~2 deg
	local mine = looks[me]
	local now = os.clock()
	if mine and now - lastSent >= SEND_EVERY then
		if math.abs(mine.goalYaw - sentYaw) > 0.035 or math.abs(mine.goalPitch - sentPitch) > 0.035 then
			lastSent, sentYaw, sentPitch = now, mine.goalYaw, mine.goalPitch
			remote:FireServer(math.floor(sentYaw * 100 + 0.5) / 100, math.floor(sentPitch * 100 + 0.5) / 100)
		end
	end
end)
