-- GYM ARC: ProGym <-> Winter Yard glass wall (19 Dec 2026, map-restyle session)
-- Owner: "there is no wall here when i start playtest".
-- Cause: ProGym.Shell.BackWall (69.5x18 charcoal brick, x 44.5..114, z -89.5) and BackWallUpper carry
-- the XmasHide attribute. While the event is on, AdventService (Start, "the back wall opens into the
-- Winter Training Yard") moves XmasHide parts to ServerStorage. The Christmas window walls that were
-- meant to stand there instead (Xmas.Windows.ProWinWallA/B) were archived on 14 Dec, so in Play
-- nothing stood between the pilasters, only the invisible boundary 8.5 studs further out.
-- Fix: a real wall in the gym's own window style (BackHall.Windows: SmoothPlastic glass d6ecff
-- T0.9, GA_PaintedSteel #242429 frames) with brick piers on the outside pilaster lines.
-- Run in Edit. Re-running replaces the model. Undo: destroy workspace.ProGym.YardGlassWall19Dec
-- and put BackWall back from GYM ARC/Backups/2026-12-17/GYMARC_17Dec_before_cleanup.rbxl.

local Z = -89.5          -- wall line (old BackWall centre)
local X0, X1 = 44.5, 114 -- from BackHall.EastWallN to ProGym.ShellEast.BackWall
local T = 0.9            -- wall thickness (old BackWall)
local SILL_TOP = 1.6     -- low brick sill
local HEAD_BOT = 14.0    -- brick head band from here to 18
local TOP = 18.0
local TRANSOM_Y = 11.0
local PIERS = { { 44.5, 46.0 }, { 56.0, 58.0 }, { 78.0, 80.0 }, { 100.0, 102.0 }, { 112.5, 114.0 } }

local BRICK = { Material = Enum.Material.Brick, Variant = "GA_CharcoalBrick", Color = Color3.fromHex("4a4744") }
local STEEL = { Material = Enum.Material.Metal, Variant = "GA_PaintedSteel", Color = Color3.fromHex("242429") }

local parent = workspace.ProGym
local old = parent:FindFirstChild("YardGlassWall19Dec")
if old then old:Destroy() end
local model = Instance.new("Model")
model.Name = "YardGlassWall19Dec"
model:SetAttribute("Why", "Owner 19 Dec: no wall between the gym and the Winter Yard. Replaces ProGym.Shell.BackWall.")

local n = 0
local function part(name, kit, x0, x1, y0, y1, depth, props)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size = Vector3.new(x1 - x0, y1 - y0, depth)
	p.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, Z)
	if kit then
		p.Material = kit.Material
		p.MaterialVariant = kit.Variant
		p.Color = kit.Color
	end
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = model
	n += 1
	return p
end

-- brick: sill, head band, piers
part("Sill", BRICK, X0, X1, 0, SILL_TOP, T)
part("Head", BRICK, X0, X1, HEAD_BOT, TOP, T)
for i, pr in ipairs(PIERS) do part("Pier" .. i, BRICK, pr[1], pr[2], SILL_TOP, HEAD_BOT, T) end

-- each bay: glass, steel frame (sill board, head board, jambs), mullions ~5 studs, a transom
for i = 1, #PIERS - 1 do
	local a, b = PIERS[i][2], PIERS[i + 1][1]
	local w = b - a
	part("Glass", nil, a, b, SILL_TOP, HEAD_BOT, 0.2, {
		Material = Enum.Material.SmoothPlastic, Color = Color3.fromHex("d6ecff"),
		Transparency = 0.9, CastShadow = false, CanCollide = true,
	})
	part("SillBoard", STEEL, a, b, SILL_TOP - 0.15, SILL_TOP + 0.15, 1.1)
	part("HeadBoard", STEEL, a, b, HEAD_BOT - 0.15, HEAD_BOT + 0.15, 1.1)
	part("Jamb", STEEL, a, a + 0.3, SILL_TOP, HEAD_BOT, 1.1)
	part("Jamb", STEEL, b - 0.3, b, SILL_TOP, HEAD_BOT, 1.1)
	part("Transom", STEEL, a, b, TRANSOM_Y - 0.1, TRANSOM_Y + 0.1, 1.1)
	local panes = math.max(1, math.round(w / 5))
	for k = 1, panes - 1 do
		local x = a + w * k / panes
		part("Mullion", STEEL, x - 0.1, x + 0.1, SILL_TOP, HEAD_BOT, 1.1)
	end
end

model.Parent = parent
model.WorldPivot = CFrame.new((X0 + X1) / 2, 0, Z)

-- the old solid lower wall is replaced for good (it is in the 17 Dec backup .rbxl). AdventService moves every part with
-- the XmasHide attribute to ServerStorage while the event is on; the new model has no XmasHide, so it always stands.
local shell = workspace.ProGym.Shell
local removed = false
local bw = shell:FindFirstChild("BackWall") or game.ServerStorage:FindFirstChild("BackWall")
if bw and bw:IsA("BasePart") and math.abs(bw.Position.Z - Z) < 0.1 and math.abs(bw.Size.X - 69.5) < 0.1 then
	bw:Destroy()
	removed = true
end
-- the band above (y 17.7..28.3) stays all year: drop its XmasHide (old value kept for undo)
local up = shell:FindFirstChild("BackWallUpper")
if up and up:GetAttribute("XmasHide") then
	up:SetAttribute("OldXmasHide19Dec", true)
	up:SetAttribute("XmasHide", nil)
end
return string.format("YardGlassWall19Dec: %d parts; old BackWall removed: %s; BackWallUpper XmasHide off: %s", n, tostring(removed), tostring(up and up:GetAttribute("XmasHide") == nil))
