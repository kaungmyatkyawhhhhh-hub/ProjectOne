-- ceiling_panels.luau (9 Dec 2026, clean-vibey): flat glowing ceiling light panels in the Starter Gym hall, like Winter
-- Arc's (big soft cream rectangles on a dark ceiling, in a grid). Run in Edit. Builds
-- Workspace.Gym.StarterGym.CleanVibey.CeilingPanels (re-run = rebuilt; MODE "REMOVE" takes them away).
-- Each panel hangs 0.05 under the ceiling it finds by a ray straight up (no shared face: no flicker). A spot is skipped if
-- anything else (pipes, spots, pendants, string lights) is inside the panel's box or within 0.6 studs under it.
-- Light: every second panel has one SurfaceLight facing down (no shadows), so the floor gets soft pools at a small cost.
local MODE = "BUILD"
local AREA = { x0 = -42, x1 = 41, z0 = -86, z1 = 10 } -- the Starter Gym main hall (not the back hall: owner layout)
local STEP_X, STEP_Z = 15, 13
-- (owner 9 Dec: not a copy) long slim LED slots in rows along the machine aisles (a real strength-gym ceiling), not their
-- wide rectangles
local SIZE = Vector3.new(14, 0.2, 1.1)
local COLOR = Color3.fromRGB(196, 186, 160) -- Neon: reads as soft cream, not a white blob (owner 8 Dec neon lesson)
local LIGHT = { color = Color3.fromRGB(255, 236, 204), brightness = 0.7, range = 18, angle = 110 }

local gym = workspace.Gym.StarterGym
local root = gym:FindFirstChild("CleanVibey") or Instance.new("Folder")
root.Name = "CleanVibey"
root.Parent = gym
local old = root:FindFirstChild("CeilingPanels")
if old then old:Destroy() end
if MODE == "REMOVE" then return "removed" end
local folder = Instance.new("Folder")
folder.Name = "CeilingPanels"

local ignore = { folder }
for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do if pl.Character then table.insert(ignore, pl.Character) end end
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.FilterDescendantsInstances = ignore
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.FilterDescendantsInstances = ignore

local made, lit, log = 0, 0, {}
local i = 0
for x = AREA.x0 + STEP_X / 2, AREA.x1, STEP_X do
	for z = AREA.z0 + STEP_Z / 2, AREA.z1, STEP_Z do
		i += 1
		local hit = workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, 30, 0), ray)
		if not hit then table.insert(log, ("%d,%d: no ceiling"):format(x, z)) continue end
		local part = hit.Instance
		-- a real ceiling: broad, flat, high enough
		if hit.Position.Y < 12 or (part:IsA("BasePart") and part.Size.X * part.Size.Z < 120) then
			table.insert(log, ("%d,%d: hit %s at y %.1f (not the ceiling)"):format(x, z, part:GetFullName(), hit.Position.Y))
			continue
		end
		local y = hit.Position.Y - 0.05 - SIZE.Y / 2
		local cf = CFrame.new(x, y, z)
		local probe = workspace:GetPartBoundsInBox(cf - Vector3.new(0, 0.35, 0), SIZE + Vector3.new(0.4, 0.6, 0.4), overlap)
		local clash
		for _, p in ipairs(probe) do if p ~= part then clash = p break end end
		if clash then table.insert(log, ("%d,%d: skipped, %s in the way"):format(x, z, clash:GetFullName())) continue end
		local panel = Instance.new("Part")
		panel.Name = "Panel_" .. i
		panel.Anchored, panel.CanCollide, panel.CanQuery, panel.CanTouch, panel.CastShadow = true, false, false, false, false
		panel.Material = Enum.Material.Neon
		panel.Color = COLOR
		panel.Size = SIZE
		panel.CFrame = cf
		panel:SetAttribute("Floating", "ceiling light panel (hangs under the ceiling)")
		if made % 2 == 0 then
			local light = Instance.new("SurfaceLight")
			light.Face = Enum.NormalId.Bottom
			light.Color, light.Brightness, light.Range, light.Angle, light.Shadows = LIGHT.color, LIGHT.brightness, LIGHT.range, LIGHT.angle, false
			light.Parent = panel
			lit += 1
		end
		panel.Parent = folder
		made += 1
	end
end
folder.Parent = root
return string.format("panels %d, lit %d\n%s", made, lit, table.concat(log, "\n"))
