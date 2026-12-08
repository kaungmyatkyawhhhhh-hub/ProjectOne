-- SkinBooth v2 (7 Dec 2026, skin-textures): Studio Play CLIENT only, for screenshots. Clones the local character
-- (dressed by MuscleRig) once per entry in LOOKS on a plain floor high above the map (y 900), puts that skin on the
-- clone (torso pieces "_T", tint = Alters.Tint), hides the GUI and pins the camera (RenderStep "SkinBoothCam").
-- LOOKS entry: "<SkinId>" (Stage1..5 or an alter / variant id) or "<SkinId>@<SkinStages template>" (e.g. a Preview_
-- SurfaceAppearance made in Edit: runtime map changes in a Play client fail with "Failed to upload TexturePack").
-- VIEW: "row" (all, full body, 3/4 front) or "legs" (owner's close-up angle, low and near).
local LOOKS = {"FrostTitan","FrostTitan@Preview_FTSmooth","FrostTitan@Preview_FTRich"}
local VIEW = "row"
repeat task.wait(0.5) until game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Head")
task.wait(6)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Alters = require(RS.Shared.Config.Alters)
local stages = RS:WaitForChild("SkinStages")
local char = Players.LocalPlayer.Character
local old = workspace:FindFirstChild("SkinBooth")
if old then old:Destroy() end
local booth = Instance.new("Folder"); booth.Name = "SkinBooth"; booth.Parent = workspace
local BASE = CFrame.new(0, 900, 0)
local floor = Instance.new("Part"); floor.Anchored = true; floor.Size = Vector3.new(90, 1, 40)
floor.CFrame = BASE * CFrame.new(0, -0.5, 0); floor.Color = Color3.fromRGB(46, 46, 52); floor.Material = Enum.Material.SmoothPlastic
floor.Parent = booth
local back = floor:Clone(); back.Size = Vector3.new(90, 30, 1); back.CFrame = BASE * CFrame.new(0, 15, -10); back.Color = Color3.fromRGB(70, 74, 84); back.Parent = booth
local skin = (char:FindFirstChild("Head") :: BasePart).Color
char.Archivable = true
local function isTorso(n) return string.find(n, "Torso", 1, true) or string.find(n, "Waist", 1, true) end
local spacing = 7.5
local n = #LOOKS
local missing = {}
for i, entry in ipairs(LOOKS) do
	local key, tmpl = string.match(entry, "^([^@]+)@?(.*)$")
	local c = char:Clone()
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") or d:IsA("BillboardGui") then d:Destroy() end
	end
	local hum = c:FindFirstChildOfClass("Humanoid"); if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
	c:PivotTo(BASE * CFrame.new((i - (n + 1) / 2) * spacing, 10, 0) * CFrame.Angles(0, math.pi, 0))
	local isStage = string.sub(key, 1, 5) == "Stage"
	local stageName = if tmpl ~= "" then tmpl elseif isStage then key else "Alter_" .. key
	local aid = if isStage then nil else key
	local tint = if aid then Alters.Tint(aid, skin) else skin
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("SurfaceAppearance") and d.Name == "SkinStage" then
			local part = d.Parent
			local name = stageName
			if isTorso(part.Name) and stages:FindFirstChild(stageName .. "_T") then name = stageName .. "_T" end
			local t = stages:FindFirstChild(name)
			if t then
				local sa = t:Clone(); sa.Name = "SkinStage"; pcall(function() sa.Color = tint end); sa.Parent = part; d:Destroy()
			else missing[name] = true end
		end
	end
	local plain = if aid then Alters.PlainSkin(aid, skin) else skin
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("BasePart") and not d:FindFirstChild("SkinStage") and d.Color == skin then d.Color = plain end
	end
	c.Name = "Booth_" .. i
	c.Parent = booth
end
local cf, size = booth.Booth_1:GetBoundingBox()
local drop = (cf.Position.Y - size.Y / 2) - BASE.Position.Y
for _, m in ipairs(booth:GetChildren()) do if m:IsA("Model") then m:PivotTo(m:GetPivot() - Vector3.new(0, drop, 0)) end end
local h = size.Y
_G.__boothHidden = _G.__boothHidden or {}
for _, g in ipairs(Players.LocalPlayer.PlayerGui:GetChildren()) do
	if g:IsA("ScreenGui") and g.Enabled then g.Enabled = false; table.insert(_G.__boothHidden, g) end
end
local camCF, fov
if VIEW == "legs" then
	local target = BASE.Position + Vector3.new(0, h * 0.25, 0)
	fov = 38; camCF = CFrame.lookAt(target + Vector3.new(n * 1.2, h * 0.1, math.max(n * spacing * 0.75, 7)), target)
else
	local dist = math.max(n * spacing * 0.95, h * 2.2)
	local target = BASE.Position + Vector3.new(0, h * 0.5, 0)
	fov = 34; camCF = CFrame.lookAt(target + Vector3.new(dist * 0.18, h * 0.15, dist), target)
end
pcall(function() RunService:UnbindFromRenderStep("SkinBoothCam") end)
RunService:BindToRenderStep("SkinBoothCam", Enum.RenderPriority.Last.Value + 10, function()
	local cam = workspace.CurrentCamera; cam.CameraType = Enum.CameraType.Scriptable; cam.FieldOfView = fov; cam.CFrame = camCF
end)
local Q=game:GetService("RunService").Heartbeat:Connect(function()
 for _,p in ipairs(workspace.CurrentCamera:GetDescendants()) do if p:IsA("ParticleEmitter") then p.Enabled=false end end
 for _,g in ipairs(Players.LocalPlayer.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") then g.Enabled=false end end end)
for _,p in ipairs(workspace:GetDescendants()) do if p:IsA("ParticleEmitter") and not p:IsDescendantOf(booth) and p.Name~="" and (p.Parent and p.Parent:IsA("BasePart")) and p.Parent.Size.Magnitude>200 then p.Enabled=false end end
local miss = {} for k in pairs(missing) do table.insert(miss, k) end
return ("booth %d, h=%.1f, missing: %s"):format(n, h, table.concat(miss, ","))
