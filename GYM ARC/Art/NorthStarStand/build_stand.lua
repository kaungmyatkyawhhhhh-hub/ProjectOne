-- North Star world stand (7 Dec 2026, store-design; founder: "build the North Star world stand yourself, map rules").
-- Layout table: GYM ARC/Art/NorthStarStand/README.md. Placed by code (PivotTo + lookAt); the sign only via BoardPlacer.
-- Run in Edit. Re-running replaces the old stand.
local CS = game:GetService("CollectionService")
local SPAWN = Vector3.new(6, 0, -26)        -- the SpawnLocation (players face -Z from it)
local PLINTH = Vector3.new(5, 0, -53)      -- the stand: right of the spawn sight line, clear of the Legend visit spot (-8,-44), 15 studs from LegPress
local BOARD_AT = Vector3.new(10, 0, -59)   -- the sign, behind-right of the plinth (BoardPlacer angle about -50)
local FLOOR = 0.15                          -- the gym floor's top (raycast)
local FRAME = "rbxassetid://131851838875047"
local GOLD = Color3.fromHex("#FFCA42")

local old = workspace.Gym:FindFirstChild("NorthStarStand")
if old then old:Destroy() end
local stand = Instance.new("Model")
stand.Name = "NorthStarStand"
stand:SetAttribute("EquippedAura", "north_star")  -- (north-star worker: the AuraVFX preset; AuraStandClient builds it)
stand:SetAttribute("AuraId", "NorthStar")
stand:SetAttribute("LimitedKey", "NorthStar")
stand:SetAttribute("Placeable", true)
stand.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

local function part(props)
	local p = Instance.new("Part")
	p.Anchored, p.TopSurface, p.BottomSurface = true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in pairs(props) do p[k] = v end
	return p
end

-- the plinth (stacked, no overlaps): slate base, gold band, light top
local plinth = Instance.new("Model")
plinth.Name = "Plinth"
plinth.Parent = stand
local base = part({ Name = "Base", Size = Vector3.new(5, 0.9, 5), Material = Enum.Material.Slate, Color = Color3.fromHex("#2B2D33"), CFrame = CFrame.new(0, 0.45, 0), Parent = plinth })
part({ Name = "Band", Size = Vector3.new(5.2, 0.15, 5.2), Material = Enum.Material.Metal, Color = Color3.fromHex("#D99A24"), CFrame = CFrame.new(0, 0.975, 0), Parent = plinth })
local top = part({ Name = "Top", Size = Vector3.new(4.6, 0.15, 4.6), Material = Enum.Material.Marble, Color = Color3.fromHex("#E8E4DA"), CFrame = CFrame.new(0, 1.125, 0), Parent = plinth })
local light = Instance.new("PointLight")
light.Color, light.Brightness, light.Range, light.Shadows = Color3.fromHex("#FFE2A0"), 1.2, 12, false
light.Parent = top
-- the plinth's front plate words (no extra part: a SurfaceGui on the base's front)
local plate = Instance.new("SurfaceGui")
plate.Name = "PlateGui"
plate.Face = Enum.NormalId.Front
plate.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
plate.PixelsPerStud = 60
plate.LightInfluence = 0.3
plate.Parent = base
local pt = Instance.new("TextLabel")
pt.BackgroundTransparency, pt.Size = 1, UDim2.fromScale(1, 1)
pt.Text, pt.TextColor3, pt.Font, pt.TextScaled = "NORTH STAR  ·  LIMITED", GOLD, Enum.Font.GothamBlack, true
pt.Parent = plate
local ptc = Instance.new("UITextSizeConstraint") ptc.MaxTextSize = 30 ptc.Parent = pt
local prompt = Instance.new("ProximityPrompt")
prompt.Name = "SeePrompt"
prompt.ActionText, prompt.ObjectText = "See it", "North Star"
prompt.MaxActivationDistance, prompt.HoldDuration, prompt.RequiresLineOfSight = 9, 0, false
prompt.Parent = base

-- the mannequin: a normal Roblox avatar (ServerStorage.BaconHair), anchored, no name tag
local body = game.ServerStorage.BaconHair:Clone()
body.Name = "Mannequin"
for _, d in ipairs(body:GetDescendants()) do
	if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false d.CanQuery = false end
end
local hum = body:FindFirstChildOfClass("Humanoid")
hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
body.Parent = stand

-- place: plinth + mannequin face the spawn (Y only); pivots at the bottom centre
plinth.WorldPivot = CFrame.new()
local face = CFrame.lookAt(PLINTH + Vector3.new(0, FLOOR, 0), Vector3.new(SPAWN.X, FLOOR, SPAWN.Z))
plinth:PivotTo(face)
local _, size = body:GetBoundingBox()
local feetToPivot = body:GetPivot().Position.Y - (body:GetBoundingBox().Position.Y - size.Y / 2)
body:PivotTo(face + Vector3.new(0, 1.2 + feetToPivot, 0))
stand.Parent = workspace.Gym
CS:AddTag(stand, "AuraStand")

-- the sign: plain borderless board (the art has its own frame), two legs; placed ONLY with BoardPlacer
local board = Instance.new("Model")
board.Name = "NorthStarSign"
board:SetAttribute("Placeable", true)
local panel = part({ Name = "Panel", Size = Vector3.new(6, 3.6, 0.3), Material = Enum.Material.SmoothPlastic, Color = Color3.fromHex("#10131D"), CFrame = CFrame.new(0, 6.2, 0), Parent = board })
part({ Name = "LegL", Size = Vector3.new(0.35, 4.4, 0.35), Material = Enum.Material.Metal, Color = Color3.fromHex("#3A404C"), CFrame = CFrame.new(-2.3, 2.2, 0.35), Parent = board })
part({ Name = "LegR", Size = Vector3.new(0.35, 4.4, 0.35), Material = Enum.Material.Metal, Color = Color3.fromHex("#3A404C"), CFrame = CFrame.new(2.3, 2.2, 0.35), Parent = board })
board.PrimaryPart = nil
board.WorldPivot = CFrame.new(0, 0, 0) -- bottom-centre, front = -Z
local gui = Instance.new("SurfaceGui")
gui.Name = "SignGui"
gui.Face = Enum.NormalId.Front
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = 80
gui.LightInfluence = 0.2
gui.Parent = panel
local frame = Instance.new("ImageLabel")
frame.Name = "Frame"
frame.BackgroundTransparency, frame.Size = 1, UDim2.fromScale(1, 1)
frame.Image, frame.ScaleType, frame.SliceCenter, frame.SliceScale = FRAME, Enum.ScaleType.Slice, Rect.new(290, 215, 735, 345), 0.5
frame:SetAttribute("HasOwnFrame", true)
frame.Parent = gui
local function text(name, t, y, h, color, font)
	local l = Instance.new("TextLabel")
	l.Name, l.Text = name, t
	l.BackgroundTransparency = 1
	l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, y), UDim2.fromScale(0.84, h)
	l.Font, l.TextScaled, l.TextColor3 = font or Enum.Font.GothamBlack, true, color or Color3.new(1, 1, 1)
	local s = Instance.new("UIStroke") s.Thickness, s.Color = 3, Color3.fromHex("#0A0C12") s.Parent = l
	l.Parent = frame
	return l
end
-- (the title, perks and date come from Config at run time: AuraStandClient.paintSign)
text("Kicker", "LIMITED AURA", 0.1, 0.1, GOLD)
text("Title", "", 0.2, 0.2, Color3.fromHex("#FFF3C4"))
text("Perks", "", 0.42, 0.1, GOLD, Enum.Font.GothamBold)
-- the live stock bar (AuraStandClient fills it from LimitedService's attributes)
local track = Instance.new("Frame")
track.Name = "Track"
track.AnchorPoint, track.Position, track.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.56), UDim2.fromScale(0.74, 0.12)
track.BackgroundColor3 = Color3.fromHex("#24190B")
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
local ts = Instance.new("UIStroke") ts.Color, ts.Thickness = Color3.fromHex("#B68739"), 3 ts.Parent = track
track.Parent = frame
local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size, fill.BackgroundColor3, fill.Visible = UDim2.fromScale(1, 1), Color3.new(1, 1, 1), false
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
local g = Instance.new("UIGradient") g.Rotation = 90 g.Color = ColorSequence.new(Color3.fromHex("#FFE05C"), Color3.fromHex("#B87509")) g.Parent = fill
fill.Parent = track
local count = Instance.new("TextLabel")
count.Name, count.Text, count.BackgroundTransparency = "Count", "", 1
count.Size, count.Font, count.TextScaled, count.TextColor3, count.ZIndex = UDim2.fromScale(1, 0.8), Enum.Font.GothamBlack, true, Color3.new(1, 1, 1), 3
count.Position = UDim2.fromScale(0, 0.1)
local cs = Instance.new("UIStroke") cs.Thickness = 2.5 cs.Color = Color3.fromHex("#3A2500") cs.Parent = count
count.Parent = track
text("Date", "", 0.71, 0.08, Color3.fromHex("#FFE7A0"), Enum.Font.GothamBold)
text("Hint", "STORE  >  AURAS", 0.81, 0.07, Color3.fromHex("#A7B0C2"), Enum.Font.GothamBold)
board.Parent = stand

-- BoardPlacer (Roblox Playbook/Tools): the "island" = an invisible zone around the plinth; its IslandSpawn = the spawn,
-- so the sign's front faces the spawn
local zone = part({ Name = "StandZone", Size = Vector3.new(20, 0.2, 20), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false,
	CFrame = CFrame.new(PLINTH.X, FLOOR + 0.1, PLINTH.Z), Parent = stand })
zone:SetAttribute("Placeable", false)
part({ Name = "IslandSpawn", Size = Vector3.new(1, 1, 1), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CFrame = CFrame.new(SPAWN.X, FLOOR + 0.5, SPAWN.Z), Parent = zone }) -- (resting on the floor: MapAudit)
local BoardPlacer = require(game.ServerStorage.Tools.BoardPlacer)
local d = BOARD_AT - PLINTH
local angle = math.deg(math.atan2(d.Z, d.X))
BoardPlacer.place(board, zone, angle, { margin = 10 - d.Magnitude, tiltBack = 10, groundY = FLOOR })
return string.format("stand at %s, board at %s (angle %.1f)", tostring(plinth:GetPivot().Position), tostring(board:GetPivot().Position), angle)
