-- Store real-render photo rig, v7 (8 Dec 2026, founder: "every Store picture is a REAL in-game render of what you get").
-- Based on AuraPortraits/aura_icon_rig_v6.lua (same capture method: black / white backdrop -> matte in compose_v7.py),
-- plus: a real game pose (PoseData + PoseApply + BodyShape.SolveJoints), any SkinStages skin, a warm key light upper-left,
-- a rim on the far side (cool, or the aura colour), and fixed framings so every card in a tab matches.
-- Run on the CLIENT in Play through execute_luau (paste the whole file), then:
--   R.shot{ skin = "Alter_Pumped", pose = "FrontDoubleBiceps", aura = "Inferno", frame = "bust", rim = Color3 }   -> "aura live on black"
--   R.body(white) / R.plate(white) / R.charms(white)                                                               -> mattes
-- and a 1354x801 screen_capture after each. Files: raw7/<name>_b.jpg, <name>_w.jpg (body), plate_b/w.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local R = _G.StoreRender7 or {}
_G.StoreRender7 = R
local Shared = RS.Shared
local Theme = require(Shared.UI.Theme)
Theme.ReducedMotion = function() return false end
require(Shared.VFX.AuraPrestige)
local AuraVFX = require(Shared.VFX.AuraVFX)
local A = require(Shared.Config.Auras)
local PoseData = require(RS.PoseData)
local PoseApply = require(Shared.PoseApply)
local BodyShape = require(Shared.BodyShape)
pcall(function() AuraVFX.Images(false) end)

-- UI + post effects + fog off, every frame
local L = game.Lighting
local atm = L:FindFirstChildOfClass("Atmosphere")
if atm then atm.Parent = nil; R.atm = atm end
L.FogEnd = 1e6
if R.hideConn then R.hideConn:Disconnect() end
R.hideConn = RunService.RenderStepped:Connect(function()
	for _, g in ipairs(lp.PlayerGui:GetChildren()) do if g:IsA("LayerCollector") and g.Enabled then g.Enabled = false end end
	for _, e in ipairs(L:GetChildren()) do if e:IsA("PostEffect") then e.Enabled = false end end
	for _, e in ipairs(workspace.CurrentCamera:GetChildren()) do if e:IsA("PostEffect") then e.Enabled = false end end
end)
pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)

-- the subject: a clone of my character, hair only, anchored, high in the sky (no world behind it)
if R.m then R.m:Destroy() end
local ch = lp.Character
ch.Archivable = true
local m = ch:Clone()
for _, d in ipairs(m:GetDescendants()) do
	if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
		or d:IsA("Highlight") or d:IsA("Light") or d:IsA("Animator") then d:Destroy() end
end
for _, a in ipairs(m:GetChildren()) do if a:IsA("Accessory") and a.AccessoryType ~= Enum.AccessoryType.Hair then a:Destroy() end end
-- (tested 8 Dec) worn gear (North Star gauntlets etc.) lives in a "Cosmetics" folder, not in Accessories
if m:FindFirstChild("Cosmetics") then m.Cosmetics:Destroy() end
m:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
local head = m:FindFirstChild("Head")
if head and not head:FindFirstChildOfClass("Decal") then
	local f = Instance.new("Decal"); f.Name = "face"; f.Face = Enum.NormalId.Front; f.Texture = "rbxasset://textures/face.png"; f.Parent = head
end
m.Name = "StoreSubject7"
m.Parent = workspace
m:PivotTo(CFrame.new(0, 3000, 0) * CFrame.Angles(0, math.rad(180), 0))
R.m = m
R.pivot = m:GetPivot()
pcall(BodyShape.EnsureJoints, m)

-- skin: a SkinStages SurfaceAppearance on every body part but the head (tone = the Pumped peach unless given)
function R.skin(name, tone)
	local SKIN = RS.SkinStages:FindFirstChild(name)
	if not SKIN then return "no skin " .. tostring(name) end
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("MeshPart") and p.Name ~= "Head" and (p:FindFirstChildOfClass("SurfaceAppearance") or p.Parent == m) then
			local old = p:FindFirstChildOfClass("SurfaceAppearance")
			if old then old:Destroy() end
			local s = SKIN:Clone(); s.Color = tone or Color3.fromRGB(226, 160, 116); s.Parent = p
			p.Color = Color3.new(1, 1, 1)
		end
	end
	R.skinName = name
	return "skin " .. name
end
-- pose: a PoseData entry, placed on the anchored rig
function R.pose(name)
	PoseApply.Clear(m)
	if name and PoseData[name] then PoseApply.Apply(m, PoseData[name], 1) end
	pcall(BodyShape.SolveJoints, m)
	R.poseName = name
	return "pose " .. tostring(name)
end

local cf = m:GetBoundingBox()
local c = cf.Position
R.centre = c

-- backdrop: black / white (LightInfluence 0) behind the subject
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

-- lights (camera looks down -Z, so screen-left = -X): warm key upper-left, soft fill right, rim behind on the far side
for _, p in ipairs(R.lights or {}) do p:Destroy() end
R.lights = {}
local function spot(at, range, angle, bright, col)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.Transparency = 1; p.Size = Vector3.one
	p.CFrame = CFrame.lookAt(at, c + Vector3.new(0, 1, 0)); p.Parent = workspace
	local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Front; l.Range = range; l.Angle = angle; l.Brightness = bright; l.Color = col; l.Parent = p
	table.insert(R.lights, p)
	return l
end
R.key = spot(c + Vector3.new(-7, 7, 9), 32, 55, 3.2, Color3.fromRGB(255, 226, 190))
R.fill = spot(c + Vector3.new(7, 2, 10), 30, 60, 0.9, Color3.fromRGB(200, 215, 255))
R.rimA = spot(c + Vector3.new(4.5, 4, -4), 16, 80, 9, Color3.fromRGB(150, 200, 255))
R.rimB = spot(c + Vector3.new(-4.5, 2.5, -4), 14, 80, 4, Color3.fromRGB(150, 200, 255))
function R.rim(col)
	R.rimA.Color = col; R.rimB.Color = col
end

-- camera: FOV 30; "bust" = waist up (aura / skin / pass cards), "full" = head to feet
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 30
R.frame = "bust"
-- (tested 8 Dec) "bust" = the heroic 3/4: 28 degrees to the side, camera at chest height looking a little up; it reads far
-- more premium than straight-on (see Screenshots/2026-12-09 store real renders/rig_test_*.jpg). "front" = straight on.
local function aim()
	if R.frame == "full34" then
		-- (9 Dec, slot 15) 3/4 head-to-feet with room for the aura swirls and the ground ring
		local eye = c + CFrame.Angles(0, math.rad(-28), 0):VectorToWorldSpace(Vector3.new(0, 1.2, R.fullDist or 24))
		cam.CFrame = CFrame.lookAt(eye, c + Vector3.new(0, R.fullLookY or -0.4, 0))
	elseif R.frame == "full" then
		cam.CFrame = CFrame.lookAt(c + Vector3.new(0, 0.6, 19), c + Vector3.new(0, 0.2, 0))
	elseif R.frame == "front" then
		cam.CFrame = CFrame.lookAt(c + Vector3.new(0, 2.0, 15), c + Vector3.new(0, 1.5, 0))
	else
		local eye = c + CFrame.Angles(0, math.rad(-28), 0):VectorToWorldSpace(Vector3.new(0, 0.2, 14))
		cam.CFrame = CFrame.lookAt(eye, c + Vector3.new(0, 1.9, 0))
	end
end
R.aim = function() aim() end
aim()
-- (tested 8 Dec) the game's camera script takes the camera back every frame: pin ours after it
pcall(function() RunService:UnbindFromRenderStep("StoreCam7") end)
RunService:BindToRenderStep("StoreCam7", Enum.RenderPriority.Last.Value + 5, function()
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 30
	aim()
end)
-- (tested 8 Dec) the Christmas blizzard (Camera.BlizzardSnow) is switched back on by its script: hold it off every frame.
-- Never blanket-disable workspace emitters: the aura's own particles live in workspace.AuraLocal.
if R.snowConn then R.snowConn:Disconnect() end
R.snowConn = RunService.RenderStepped:Connect(function()
	local s = cam:FindFirstChild("BlizzardSnow")
	if s then for _, e in ipairs(s:GetDescendants()) do if e:IsA("ParticleEmitter") and e.Enabled then e.Enabled = false; e:Clear() end end end
end)

local function clearAura()
	if R.h then pcall(function() R.h:Destroy() end); R.h = nil end
	if R.stillConn then R.stillConn:Disconnect(); R.stillConn = nil end
end
R.clearAura = clearAura

-- one shot: skin + pose + (aura) + framing, backdrop black. Returns after a ~2 s warm-up when an aura is on.
function R.shot(o)
	R.frame = o.frame or "bust"
	aim()
	clearAura()
	m:PivotTo(R.pivot)
	R.skin(o.skin or "Alter_Pumped", o.tone)
	R.pose(o.pose)
	R.bg(false)
	local a = o.aura and A.ById[o.aura]
	R.rim(o.rim or (a and a.colors and a.colors[1]) or Color3.fromRGB(150, 200, 255))
	if a then
		R.h = AuraVFX.Build(m, A.LookOf(a), {})
		if not R.h then return "aura build failed " .. o.aura end
		R.h:SetPower(1)
		local h = R.h
		-- (9 Dec, slot 15) photo-only boost: more and brighter particles so the aura reads on a card (never saved)
		if o.boost and o.boost > 1 then
			task.wait(0.1)
			local roots = { m, workspace:FindFirstChild("AuraLocal") }
			for _, root in ipairs(roots) do
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("ParticleEmitter") and not (d.Parent and d.Parent.Name == "AuraCore") then
						d.Rate = d.Rate * o.boost
						d.LightEmission = math.max(d.LightEmission, 0.8)
						d.Brightness = (d.Brightness or 1) * (1 + (o.boost - 1) * 0.5)
					elseif d:IsA("Beam") or d:IsA("Trail") then
						d.LightEmission = math.max(d.LightEmission, 0.8)
						pcall(function() d.Brightness = d.Brightness * (1 + (o.boost - 1) * 0.5) end)
					end
				end
			end
		end
		R.stillConn = RunService.Heartbeat:Connect(function() if h then h._still = true end end)
		task.wait(2.2)
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("ParticleEmitter") and d.Parent and d.Parent.Name == "AuraCore" then d.Enabled = false; d:Clear() end
		end
	end
	return string.format("shot skin=%s pose=%s aura=%s frame=%s", tostring(R.skinName), tostring(R.poseName), tostring(o.aura), R.frame)
end
-- the same subject with NO aura on black / white -> the body matte (call after R.shot with the same skin/pose/frame)
function R.body(white)
	aim(); clearAura(); m:PivotTo(R.pivot); R.bg(white); return "body " .. tostring(white)
end
-- charm auras: particles + trails off, charms frozen -> the charm matte (after R.shot)
function R.charms(white)
	aim()
	if R.h and R.h._box then
		for _, d in ipairs(R.h._box:GetDescendants()) do
			if d:IsA("ParticleEmitter") then d.Enabled = false; d:Clear()
			elseif d:IsA("Trail") then d.Enabled = false; d:Clear()
			elseif d:IsA("Light") then d.Enabled = false end
		end
	end
	R.bg(white)
	return "charms " .. tostring(white)
end
-- empty backdrop (subject out of view) -> the plate
function R.plate(white)
	aim(); clearAura(); m:PivotTo(R.pivot + Vector3.new(0, 500, 0)); R.bg(white); return "plate " .. tostring(white)
end
-- put everything back (call before stopping Play is not needed, but keeps a long session clean)
function R.done()
	clearAura()
	if R.hideConn then R.hideConn:Disconnect() end
	if R.snowConn then R.snowConn:Disconnect() end
	pcall(function() RunService:UnbindFromRenderStep("StoreCam7") end)
	for _, p in ipairs(R.lights or {}) do p:Destroy() end
	if R.bd then R.bd:Destroy() end
	if R.m then R.m:Destroy() end
	if R.atm then R.atm.Parent = L end
	cam.CameraType = Enum.CameraType.Custom
	return "done"
end


-- (9 Dec, round 3) PROPS: the game's own models (copied into ReplicatedStorage._StoreProps by the server in Play:
-- HeldItems shakes/tubs, the Coach Dex dumbbell, the Santa hat, the aura-charm candy cane) placed on the rig.
--   R.prop(name, at, cf, scale)  at = a body part name ("RightHand", "LeftHand", "Head") or nil (= the rig's feet);
--                                cf = offset CFrame from that part; scale = Model:ScaleTo factor. Returns the clone.
--   R.coins(n, at)               a pile of n real-looking gold coins (cylinders, the game's coin gold) at the feet
--   R.clearProps()
R.props = R.props or {}
function R.clearProps()
	for _, p in ipairs(R.props) do pcall(function() p:Destroy() end) end
	R.props = {}
end
function R.prop(name, at, cf, scale)
	local src = RS:FindFirstChild("_StoreProps") and RS._StoreProps:FindFirstChild(name)
	if not src then return nil end
	local c = src:Clone()
	if c:IsA("Accessory") then
		local h = c:FindFirstChild("Handle")
		local mdl = Instance.new("Model"); mdl.Name = name
		for _, d in ipairs(c:GetChildren()) do d.Parent = mdl end
		c:Destroy(); c = mdl
		if h then c.PrimaryPart = h end
	end
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false
		elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Attachment") and false then d:Destroy() end
	end
	if c:IsA("Model") and scale and scale ~= 1 then pcall(function() c:ScaleTo(scale) end) end
	local base = if at and m:FindFirstChild(at) then m[at].CFrame else (R.pivot * CFrame.new(0, -m:GetExtentsSize().Y / 2, 0))
	c.Parent = m
	c:PivotTo(base * (cf or CFrame.new()))
	table.insert(R.props, c)
	return c
end
function R.coins(n, at, spread, size)
	local base = (at or (R.pivot * CFrame.new(0, -m:GetExtentsSize().Y / 2, 0)))
	local mdl = Instance.new("Model"); mdl.Name = "CoinPile"; mdl.Parent = m
	local rnd = Random.new(7)
	size = size or 1.1
	spread = spread or 2.2
	for i = 1, n do
		local r = spread * math.sqrt(rnd:NextNumber())
		local a = rnd:NextNumber() * math.pi * 2
		local h = (1 - r / spread) * spread * 0.55 + rnd:NextNumber() * 0.15
		local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Size = Vector3.new(size * 0.14, size, size)
		p.Material = Enum.Material.Metal; p.Color = Color3.fromRGB(255, 196, 46); p.Reflectance = 0.15
		p.Anchored = true; p.CanCollide = false
		p.CFrame = base * CFrame.new(math.cos(a) * r, h, math.sin(a) * r) * CFrame.Angles(rnd:NextNumber() * 0.9 - 0.45, rnd:NextNumber() * 6.28, math.rad(90) + rnd:NextNumber() * 0.9 - 0.45)
		p.Parent = mdl
		local rim = Instance.new("Part"); rim.Shape = Enum.PartType.Cylinder; rim.Size = Vector3.new(size * 0.15, size * 0.72, size * 0.72)
		rim.Material = Enum.Material.Metal; rim.Color = Color3.fromRGB(230, 160, 20); rim.Anchored = true; rim.CanCollide = false
		rim.CFrame = p.CFrame; rim.Parent = mdl
	end
	table.insert(R.props, mdl)
	return mdl
end

local poses = {}
for k in pairs(PoseData) do table.insert(poses, k) end
return "ready centre=" .. tostring(c) .. " poses=" .. table.concat(poses, ",")
