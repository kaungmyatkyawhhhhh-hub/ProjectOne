-- Aura icon render rig, v6 (7 Dec 2026). Run on the CLIENT in Play through execute_luau, then R.go(id) / R.body(white)
-- / R.charms(white) / R.plate(white) and a 1354x801 screen_capture after each. Same camera, key + rim lights, skin and
-- backdrop as the v2916 portraits (_G.AuraRender, transcript 96a07cc2), so compose_v6.py can reuse compose.py's crops.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
local R = _G.AuraRender6 or {}
_G.AuraRender6 = R
local Shared = RS.Shared
local Theme = require(Shared.UI.Theme)
Theme.ReducedMotion = function() return false end -- (the test account has Reduced Motion on: ribbons / rates would be off)
require(Shared.VFX.AuraPrestige)
local AuraVFX = require(Shared.VFX.AuraVFX)
local A = require(Shared.Config.Auras)
pcall(function() AuraVFX.Images(false) end)

-- UI + post effects + fog off, every frame (a popup blur can switch on mid-render)
local L = game.Lighting
local atm = L:FindFirstChildOfClass("Atmosphere")
if atm then atm.Parent = nil; R.atm = atm end
L.FogEnd = 1e6
if R.hideConn then R.hideConn:Disconnect() end
R.hideConn = game:GetService("RunService").RenderStepped:Connect(function()
	for _, g in ipairs(lp.PlayerGui:GetChildren()) do if g:IsA("LayerCollector") and g.Enabled then g.Enabled = false end end
	for _, e in ipairs(L:GetChildren()) do if e:IsA("PostEffect") then e.Enabled = false end end
	for _, e in ipairs(workspace.CurrentCamera:GetChildren()) do if e:IsA("PostEffect") then e.Enabled = false end end
end)
pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)

-- the subject: a clone of my character, hair only, pumped skin (SkinStages.Alter_Pumped, tone 226,160,116), anchored
if R.m then R.m:Destroy() end
local ch = lp.Character
ch.Archivable = true
local m = ch:Clone()
for _, d in ipairs(m:GetDescendants()) do
	if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
		or d:IsA("Highlight") or d:IsA("Light") then d:Destroy() end
end
for _, a in ipairs(m:GetChildren()) do if a:IsA("Accessory") and a.AccessoryType ~= Enum.AccessoryType.Hair then a:Destroy() end end
m:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
local SKIN = RS:FindFirstChild("SkinStages") and RS.SkinStages:FindFirstChild("Alter_Pumped")
for _, d in ipairs(m:GetDescendants()) do
	if SKIN and d:IsA("SurfaceAppearance") and d.Parent.Name ~= "Head" then
		local p = d.Parent
		d:Destroy()
		local s = SKIN:Clone(); s.Color = Color3.fromRGB(226, 160, 116); s.Parent = p
		p.Color = Color3.new(1, 1, 1)
	end
	if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end
end
local head = m:FindFirstChild("Head")
if head and not head:FindFirstChildOfClass("Decal") then
	local f = Instance.new("Decal"); f.Name = "face"; f.Face = Enum.NormalId.Front; f.Texture = "rbxasset://textures/face.png"; f.Parent = head
end
m.Name = "AuraSubject6"
m.Parent = workspace
m:PivotTo(CFrame.new(0, 3000, 0) * CFrame.Angles(0, math.rad(180), 0))
R.m = m
R.pivot = m:GetPivot()
local cf = m:GetBoundingBox()
local c = cf.Position
R.centre = c

-- backdrop (SurfaceGui frame, LightInfluence 0) behind the subject from the camera
if R.bd then R.bd:Destroy() end
local bd = Instance.new("Part")
bd.Anchored = true; bd.CanCollide = false; bd.Size = Vector3.new(600, 600, 1); bd.CFrame = CFrame.new(c.X, c.Y, c.Z - 80)
bd.Material = Enum.Material.SmoothPlastic
bd.Parent = workspace
R.frames = {}
for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.LightInfluence = 0; sg.Brightness = 1; sg.CanvasSize = Vector2.new(100, 100); sg.Parent = bd
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BorderSizePixel = 0; fr.Parent = sg
	table.insert(R.frames, fr)
end
R.bd = bd
function R.bg(white)
	local col = if white then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
	for _, f in ipairs(R.frames) do f.BackgroundColor3 = col end
	R.bd.Color = col
end

-- lights: the torso fill, one key SpotLight, two rim SpotLights in the aura colour (Brightness 10)
for _, p in ipairs(R.lights or {}) do p:Destroy() end
R.lights, R.rims = {}, {}
local fill = Instance.new("PointLight"); fill.Range = 20; fill.Brightness = 1.2; fill.Parent = m:FindFirstChild("UpperTorso")
local function spot(at, range, angle, bright)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.Transparency = 1; p.Size = Vector3.one
	p.CFrame = CFrame.lookAt(at, c + Vector3.new(0, 1, 0)); p.Parent = workspace
	local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Front; l.Range = range; l.Angle = angle; l.Brightness = bright; l.Parent = p
	table.insert(R.lights, p)
	return p
end
spot(c + Vector3.new(4, 5, 10), 30, 60, 3)
for _, x in ipairs({ -3.2, 3.2 }) do table.insert(R.rims, spot(c + Vector3.new(x, 2.5, -3), 14, 80, 10)) end

-- camera: FOV 30, 15 studs in front
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 30
local function aim() cam.CFrame = CFrame.lookAt(c + Vector3.new(0, 1.6, 15), c + Vector3.new(0, 1.3, 0)) end
aim()
R.aim = aim

local function clearAura()
	if R.h then pcall(function() R.h:Destroy() end); R.h = nil end
end
-- the aura live, ~2 s warm-up so the ribbons have drawn a full turn; particles keep running (one frame is captured)
function R.go(id)
	aim()
	clearAura()
	local a = A.ById[id]
	for _, p in ipairs(R.rims) do p.SpotLight.Color = a.colors and a.colors[1] or Color3.new(1, 1, 1) end
	m:PivotTo(R.pivot)
	R.bg(false)
	R.h = AuraVFX.Build(m, A.LookOf(a), {})
	if not R.h then return "build failed " .. id end
	R.h:SetPower(1)
	-- charms stand still at their spots (so the later charm matte lines up with this frame); _apply resets _still, so every frame
	if R.stillConn then R.stillConn:Disconnect() end
	local h = R.h
	R.stillConn = game:GetService("RunService").Heartbeat:Connect(function() if h then h._still = true end end)
	task.wait(2.2)
	-- no flare burst in the picture
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("ParticleEmitter") and d.Parent and d.Parent.Name == "AuraCore" then d.Enabled = false; d:Clear() end
	end
	return id .. " look=" .. tostring(A.LookOf(a))
end
-- the bare body (no aura) on black / white -> the body matte
function R.body(white)
	aim(); clearAura(); m:PivotTo(R.pivot); R.bg(white); return "body " .. tostring(white)
end
-- charm auras: particles + ribbons off, charms frozen -> the charm matte (call after R.go(id), then R.charms(true))
function R.charms(white)
	aim()
	if R.h then
		local box = R.h._box
		if box then
			for _, d in ipairs(box:GetDescendants()) do
				if d:IsA("ParticleEmitter") then d.Enabled = false; d:Clear()
				elseif d:IsA("Trail") then d.Enabled = false; d:Clear()
				elseif d:IsA("Light") then d.Enabled = false end
			end
		end
	end
	R.bg(white)
	return "charms " .. tostring(white)
end
-- empty plates (subject out of view)
function R.plate(white)
	aim(); clearAura(); m:PivotTo(R.pivot + Vector3.new(0, 500, 0)); R.bg(white); return "plate " .. tostring(white)
end
local ids = {}
for _, a in ipairs(A.List or {}) do table.insert(ids, a.id) end
return "ready centre=" .. tostring(c) .. " auras=" .. table.concat(ids, ",")
