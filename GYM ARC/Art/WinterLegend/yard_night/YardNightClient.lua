-- YardNightClient (9 Dec, founder: "the Winter Yard at night reads very dark on screen"): inside the Winter Yard at night
-- your screen gets a soft lift (its own ColorCorrection "YardNight", faded in by DayNight.NightAmount), so the path, the
-- gift lift and the players read on a phone while the sky stays night. Day: nothing. With it (same day, Edit): the yard's
-- 6 lamps 0.8/14 -> 1.6/24, a warm NightFill PointLight in LiftRig.SignBoard, 19 StringGlow PointLights on the fence's
-- neon bulbs (every 4th section). They are Starter Gym lights, so GymLightsClient culls them away from the gym.
-- The yard box: attributes YardBoxCFrame / YardBoxSize on Gym.StarterGym.Xmas.Yard (measured once in Edit; no parts moved).
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DayNight = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("DayNight"))

-- full-night values (scaled by NightAmount 0..1 and how far inside the yard you are)
local LOOK = { Brightness = 0.07, Contrast = 0.06, Saturation = 0.08, Tint = Color3.fromHex("#F4F1FF") }
local EDGE = 12 -- studs: fades in over the last 12 studs walking in

local grade = Instance.new("ColorCorrectionEffect")
grade.Name = "YardNight"
grade.Enabled = false
grade.Parent = Lighting

local yard = nil
local function findYard()
	local gym = Workspace:FindFirstChild("Gym")
	local starter = gym and gym:FindFirstChild("StarterGym")
	local xmas = starter and starter:FindFirstChild("Xmas")
	return xmas and xmas:FindFirstChild("Yard")
end

-- 0 outside, 1 deeper than EDGE inside the box
local function inside(point: Vector3): number
	if not yard or not yard.Parent then yard = findYard() end
	local cf, size = yard and yard:GetAttribute("YardBoxCFrame"), yard and yard:GetAttribute("YardBoxSize")
	if typeof(cf) ~= "CFrame" or typeof(size) ~= "Vector3" then return 0 end
	local p = cf:PointToObjectSpace(point)
	local h = size / 2
	local depth = math.min(h.X - math.abs(p.X), h.Z - math.abs(p.Z))
	if depth <= 0 or math.abs(p.Y) > h.Y then return 0 end
	return math.clamp(depth / EDGE, 0, 1)
end

local shown = -1
while true do
	task.wait(0.25)
	local ok, err = pcall(function()
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local camera = Workspace.CurrentCamera
		local point = if root then root.Position elseif camera then camera.CFrame.Position else nil
		local k = 0
		if point then k = inside(point) * DayNight.NightAmount(Lighting.ClockTime) end
		k = math.floor(k * 50 + 0.5) / 50
		if k == shown then return end
		shown = k
		grade.Enabled = k > 0
		grade.Brightness = LOOK.Brightness * k
		grade.Contrast = LOOK.Contrast * k
		grade.Saturation = LOOK.Saturation * k
		grade.TintColor = Color3.new(1, 1, 1):Lerp(LOOK.Tint, k)
	end)
	if not ok then warn("[YardNightClient] " .. tostring(err)) end
end
