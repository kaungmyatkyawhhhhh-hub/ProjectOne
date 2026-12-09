-- GYM ARC, 9 Dec 2026: the LEGEND end-goal pedestal, a TEMPORARY MOCK for the owner to judge (founder: the Starter Gym is
-- the owner's hand layout; place it, take shots, REMOVE it, never save it in). Layout table: After-HoF note, "Next step".
-- Run in execute_luau (Edit). Remove with: workspace.TEMP_LegendGoalMock:Destroy()
-- One model, pivot = bottom-centre, placed by PivotTo + CFrame.lookAt toward the spawn, yaw snapped to 15°.
assert(not workspace:FindFirstChild("TEMP_LegendGoalMock"), "mock already there")
local GOLD, GOLD_DARK, BLACK = Color3.fromHex("#E3B341"), Color3.fromHex("#C9982E"), Color3.fromHex("#1E1F24")
local SPAWN = Vector3.new(6, 0, -26)
local AT = Vector3.new(-13, 0.15, -34)

local model = Instance.new("Model")
model.Name = "TEMP_LegendGoalMock"
local function part(name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored, p.CanCollide, p.CastShadow = true, name == "Base", true
	if shape then p.Shape = shape end
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material or Enum.Material.Metal
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end
-- built at the origin facing -Z (front = toward the spawn after placing); stacked, never inside each other
part("Base", Vector3.new(4, 1.05, 4), CFrame.new(0, 0.525, 0), BLACK)
part("Trim", Vector3.new(4.2, 0.15, 4.2), CFrame.new(0, 1.125, 0), GOLD)
local top = 1.2
for _, x in ipairs({ -1.6, 1.6 }) do part("Hook", Vector3.new(0.4, 2.2, 0.4), CFrame.new(x, top + 1.1, 0), GOLD_DARK) end
local barY = top + 2.2 + 0.17
part("Shaft", Vector3.new(4.2, 0.22, 0.22), CFrame.new(0, barY, 0), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
for _, side in ipairs({ 1, -1 }) do
	part("Collar", Vector3.new(0.12, 0.5, 0.5), CFrame.new(side * 2.16, barY, 0), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
	part("Sleeve", Vector3.new(1.2, 0.34, 0.34), CFrame.new(side * 2.82, barY, 0), BLACK, Enum.Material.Metal, Enum.PartType.Cylinder)
end
-- the board on a post at the back (board centre y 7, 6 x 3.4)
local boardBottom = 7 - 1.7
part("Post", Vector3.new(0.4, boardBottom - top, 0.4), CFrame.new(0, top + (boardBottom - top) / 2, 1.4), BLACK)
local board = part("Board", Vector3.new(6, 3.4, 0.3), CFrame.new(0, 7, 1.4), BLACK, Enum.Material.SmoothPlastic)
local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Front
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = 60
gui.LightInfluence = 0
gui.Parent = board
local function text(t, y, h, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size, l.Position = UDim2.new(0.92, 0, h, 0), UDim2.new(0.04, 0, y, 0)
	l.Text, l.TextScaled, l.RichText = t, true, true
	l.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	l.TextColor3 = color
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness = Color3.fromHex("#0F0F11"), 4
	s.Parent = l
	l.Parent = gui
end
text("REACH", 0.05, 0.16, Color3.fromHex("#E9E3E5"))
text('<font color="#8FE3FF">★20 IMMORTAL</font>', 0.21, 0.34, Color3.new(1, 1, 1))
text("YOU: ★3 → ★5 LEGEND  60%", 0.62, 0.2, GOLD)
text("Every plate and Alter 20 / 25 gives a star", 0.84, 0.12, Color3.fromHex("#B8B4BC"))

model.PrimaryPart = model.Base
model.WorldPivot = CFrame.new(0, 0, 0)
-- face the spawn, Y only, snapped to 15°
local look = CFrame.lookAt(AT, Vector3.new(SPAWN.X, AT.Y, SPAWN.Z))
local _, yaw = look:ToOrientation()
yaw = math.rad(math.floor(math.deg(yaw) / 15 + 0.5) * 15)
model:PivotTo(CFrame.new(AT) * CFrame.Angles(0, yaw, 0))
model.Parent = workspace
return string.format("mock placed at (%.1f, %.2f, %.1f), yaw %d", AT.X, AT.Y, AT.Z, math.deg(yaw))
