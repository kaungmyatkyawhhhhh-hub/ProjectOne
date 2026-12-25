-- OwnBodyCameraClient (25 Dec 2026): your own body never pushes the camera in while you are on a machine.
-- Why: on the Pull-Up Bar the body rises to the point the camera turns round. From about size 13 the chest covers that
-- point, Roblox's camera takes it for a wall, moves inside the body and stays there (its "was I behind this last frame"
-- rule). Its rays skip parts that don't collide, so your own chest, hips and head don't collide while you sit still on a
-- machine: only on your screen, back the moment you get off. The camera itself is not touched.
-- Off switch: ReplicatedStorage attribute OwnBodyClear = false.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local NAMES = { "UpperTorso", "LowerTorso", "Head" }
local off = {} -- [part] = true: collided before I turned it off

local function putBack()
	for part in pairs(off) do
		if part.Parent then part.CanCollide = true end
	end
	table.clear(off)
end

-- every frame just before the camera moves: the Humanoid may turn the parts on again by itself
RunService:BindToRenderStep("OwnBodyCamera", Enum.RenderPriority.Camera.Value - 1, function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	-- (only while the machine holds you: a body that can fall keeps its collisions)
	local on = player:GetAttribute("OnMachine") == true and ReplicatedStorage:GetAttribute("OwnBodyClear") ~= false
		and root ~= nil and root.Anchored
	if not on then
		if next(off) then putBack() end
		return
	end
	for _, name in ipairs(NAMES) do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") and part.CanCollide then
			off[part] = true
			part.CanCollide = false
		end
	end
end)
