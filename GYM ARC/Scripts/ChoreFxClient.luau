-- ChoreFxClient (15 Dec 2026, money v2): the "done" moment of a gym chore. The bend-down while holding is server-side
-- (ChoreService sets the character's Pose = "ChoreBend", PoseController blends it on every client). Here: when YOUR
-- clean pays (PlayerEvent "Reracked" with pos), a pop at the spot: a quick ring + sparkle burst and a +coins float,
-- and a pop sound. No UI windows, nothing stacks (RetentionClient's passive note is the only text).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local Audio = require(ReplicatedStorage.Shared.Audio)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local GOLD = Color3.fromRGB(255, 214, 92)
local KIND_COLOR = { Trash = Color3.fromRGB(235, 235, 235), Puddle = Color3.fromRGB(150, 205, 235), Plate = GOLD }

local function pop(pos: Vector3, kind: string?, coins: number?)
	local color = KIND_COLOR[kind or ""] or GOLD
	local anchor = Instance.new("Part")
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = CFrame.new(pos + Vector3.new(0, 0.3, 0))
	anchor.Parent = Workspace
	-- sparkle burst
	local att = Instance.new("Attachment")
	att.Parent = anchor
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(color, GOLD)
	sparks.LightEmission = 0.8
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	sparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	sparks.Lifetime = NumberRange.new(0.35, 0.6)
	sparks.Speed = NumberRange.new(7, 12)
	sparks.SpreadAngle = Vector2.new(70, 70)
	sparks.Acceleration = Vector3.new(0, -18, 0)
	sparks.Rate = 0
	sparks.Parent = att
	sparks:Emit(14)
	-- flat ring on the floor that grows and fades
	local ring = Instance.new("Part")
	ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch = true, false, false, false
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.25
	ring.Size = Vector3.new(0.05, 0.6, 0.6)
	ring.CFrame = CFrame.new(pos + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = Workspace
	TweenService:Create(ring, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.05, 4, 4), Transparency = 1 }):Play()
	-- +coins float
	if coins then
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(160, 40)
		bb.StudsOffset = Vector3.new(0, 1.2, 0)
		bb.AlwaysOnTop = true
		bb.Parent = anchor
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = GOLD
		label.TextStrokeTransparency = 0.4
		label.Text = "+" .. tostring(coins)
		label.Parent = bb
		TweenService:Create(bb, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = Vector3.new(0, 3, 0) }):Play()
		TweenService:Create(label, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end
	pcall(Audio.PlayAt, "GeneticsPop", pos)
	Debris:AddItem(anchor, 1)
	Debris:AddItem(ring, 0.5)
end

Remotes:WaitForChild("PlayerEvent").OnClientEvent:Connect(function(kind, info)
	if kind == "Reracked" and type(info) == "table" and typeof(info.pos) == "Vector3" then
		pop(info.pos, info.kind, tonumber(info.coins))
	end
end)
