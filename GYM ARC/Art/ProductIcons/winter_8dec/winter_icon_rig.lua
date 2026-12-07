-- Winter Shop item icon rig (8 Dec 2026, worker winter-icons). Built on Art/AuraPortraits/aura_icon_rig_v6.lua.
-- Run on the CLIENT in Play through execute_luau. Then for each item: W.dress(id); W.bg(false) -> capture; W.bg(true) -> capture;
-- W.plate(false)/W.plate(true) once. compose.py makes the matte from the black/white pair and builds the 512 icon.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local W = _G.WinterRender or {}
_G.WinterRender = W

-- UI + post effects + fog off, every frame
local L = game.Lighting
local atm = L:FindFirstChildOfClass("Atmosphere")
if atm then atm.Parent = nil; W.atm = atm end
L.FogEnd = 1e6
if W.hideConn then W.hideConn:Disconnect() end
W.hideConn = RunService.RenderStepped:Connect(function()
	for _, g in ipairs(lp.PlayerGui:GetChildren()) do if g:IsA("LayerCollector") and g.Enabled then g.Enabled = false end end
	for _, e in ipairs(L:GetChildren()) do if e:IsA("PostEffect") then e.Enabled = false end end
	for _, e in ipairs(workspace.CurrentCamera:GetChildren()) do if e:IsA("PostEffect") then e.Enabled = false end end
end)
pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)

local ITEMS = {
	SantaHat = { kind = "hat", rim = Color3.fromHex("#E8343C") },
	Gingerbread = { kind = "skin", skin = "Alter_Gingerbread", rim = Color3.fromHex("#E0A060") },
	FrostTitan = { kind = "skin", skin = "Alter_FrostTitan", rim = Color3.fromHex("#7FD4FF") },
	FrostScarf = { kind = "hat", rim = Color3.fromHex("#9FE3FF") },
	BlizzardCrown = { kind = "hat", rim = Color3.fromHex("#7FD4FF") },
}
W.ITEMS = ITEMS

local function skinOn(m, name, tint)
	local S = RS.SkinStages
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "Head" then
			local old = p:FindFirstChildOfClass("SurfaceAppearance")
			if old then
				local torso = string.find(p.Name, "Torso", 1, true) or string.find(p.Name, "Waist", 1, true)
				local t = (torso and S:FindFirstChild(name .. "_T")) or S:FindFirstChild(name)
				if t then
					old:Destroy()
					local s = t:Clone(); s.Color = tint; s.Parent = p
					p.Color = Color3.new(1, 1, 1)
				end
			end
		end
	end
end

-- a fresh clone of my character per item: hair only, pumped skin, anchored root, the rest posed by Motor6D C0
local function build(id)
	if W.m then W.m:Destroy() end
	local ch = lp.Character
	ch.Archivable = true
	local m = ch:Clone()
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
			or d:IsA("Highlight") or d:IsA("Light") or d:IsA("Animator") then d:Destroy() end
	end
	for _, a in ipairs(m:GetChildren()) do if a:IsA("Accessory") and a.AccessoryType ~= Enum.AccessoryType.Hair then a:Destroy() end end
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local it = ITEMS[id]
	if it and it.kind == "skin" then
		skinOn(m, it.skin, Color3.new(1, 1, 1))
	else
		skinOn(m, "Alter_Pumped", Color3.fromRGB(226, 160, 116))
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.CanCollide = false; d.Anchored = (d.Name == "HumanoidRootPart") end
	end
	local head = m:FindFirstChild("Head")
	if head and not head:FindFirstChildOfClass("Decal") then
		local f = Instance.new("Decal"); f.Name = "face"; f.Face = Enum.NormalId.Front; f.Texture = "rbxasset://textures/face.png"; f.Parent = head
	end
	if it and it.kind == "hat" then
		local acc = RS.XmasItems[id]:Clone()
		if acc:IsA("Accessory") then
			-- hats that hide hair (santa hat, crown) still keep the hair: it reads as OUR avatar
			hum:AddAccessory(acc)
		end
	end
	m.Name = "WinterSubject"
	m.Parent = workspace
	m:PivotTo(CFrame.new(0, 3000, 0) * CFrame.Angles(0, math.rad(180 + 18), 0))
	W.m = m
	return m
end

-- the pose: a double-biceps flex (both upper arms out and up, forearms up), head a little up, slight lean
local POSE = {
	RightShoulder = CFrame.Angles(0, 0, math.rad(80)),
	LeftShoulder = CFrame.Angles(0, 0, math.rad(-80)),
	RightElbow = CFrame.Angles(math.rad(115), 0, 0),
	LeftElbow = CFrame.Angles(math.rad(115), 0, 0),
	Neck = CFrame.Angles(math.rad(8), 0, 0),
	Waist = CFrame.Angles(math.rad(-4), 0, 0),
}
W.POSE = POSE
function W.pose(scale)
	scale = scale or 1
	for _, j in ipairs(W.m:GetDescendants()) do
		if j:IsA("Motor6D") then
			if not j:GetAttribute("C0Base") then j:SetAttribute("C0Base", j.C0) end
			local base = j:GetAttribute("C0Base")
			local r = POSE[j.Name]
			if r then
				local rx, ry, rz = r:ToEulerAnglesXYZ()
				j.C0 = base * CFrame.Angles(rx * scale, ry * scale, rz * scale)
			else
				j.C0 = base
			end
		end
	end
end

-- backdrop (SurfaceGui frame, LightInfluence 0) behind the subject
local function backdrop(c)
	if W.bd then W.bd:Destroy() end
	local bd = Instance.new("Part")
	bd.Anchored = true; bd.CanCollide = false; bd.Size = Vector3.new(600, 600, 1); bd.CFrame = CFrame.new(c.X, c.Y, c.Z - 80)
	bd.Material = Enum.Material.SmoothPlastic
	bd.Parent = workspace
	W.frames = {}
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.LightInfluence = 0; sg.Brightness = 1; sg.CanvasSize = Vector2.new(100, 100); sg.Parent = bd
		local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BorderSizePixel = 0; fr.Parent = sg
		table.insert(W.frames, fr)
	end
	W.bd = bd
end
function W.bg(white)
	local col = if white then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
	for _, f in ipairs(W.frames) do f.BackgroundColor3 = col end
	W.bd.Color = col
	return "bg " .. tostring(white)
end

local function lights(c, rim)
	for _, p in ipairs(W.lights or {}) do p:Destroy() end
	W.lights = {}
	local fill = Instance.new("PointLight"); fill.Range = 20; fill.Brightness = 1.2; fill.Parent = W.m:FindFirstChild("UpperTorso")
	local function spot(at, range, angle, bright, col)
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.Transparency = 1; p.Size = Vector3.one
		p.CFrame = CFrame.lookAt(at, c + Vector3.new(0, 1, 0)); p.Parent = workspace
		local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Front; l.Range = range; l.Angle = angle; l.Brightness = bright
		l.Color = col or Color3.new(1, 1, 1); l.Parent = p
		table.insert(W.lights, p)
	end
	spot(c + Vector3.new(4, 5, 10), 30, 60, 3)
	for _, x in ipairs({ -3.2, 3.2 }) do spot(c + Vector3.new(x, 2.5, -3), 14, 80, 10, rim) end
end

function W.aim()
	local c = W.c
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 30
	-- a little low and to the side: the lifter looks big
	cam.CFrame = CFrame.lookAt(c + Vector3.new(-2.2, 0.6, 15), c + Vector3.new(0, 1.6, 0))
end

function W.dress(id)
	local it = ITEMS[id]
	if not it then return "no item " .. id end
	local m = build(id)
	W.pose(1)
	task.wait(0.3)
	local cf = m:GetBoundingBox()
	W.c = cf.Position
	backdrop(W.c)
	lights(W.c, it.rim)
	W.bg(false)
	W.aim()
	task.wait(1.5) -- textures in
	return id .. " dressed centre=" .. tostring(W.c)
end

function W.plate(white)
	W.m:PivotTo(W.m:GetPivot() + Vector3.new(0, 500, 0))
	task.wait(0.2)
	W.bg(white)
	return "plate " .. tostring(white)
end

return "winter rig ready"
