--[[ GymArcDoctorWalk (GYM ARC, 23 Dec 2026, gui-modern). Client add-on of GymArcDoctor: the walking screen an 8 year old sees.
  ONEGOAL   at most one thing in the world points at a goal: a marker, a boss marker, a boss glow, a light on a machine
  LABELS    no two floating labels on top of each other (words only, seen from your camera, not through walls)
  NPCROOM   no NPC within 8 studs of you or your camera (run right after PLAY, before you walk)
  In Play, from the Client: return require(game.ReplicatedStorage.Tools.GymArcDoctorWalk).Run({ seconds = 4, room = true }) ]]
local Players = game:GetService("Players")
local D = {}
local POINTERS = { GoToMark = true, StoryMarker = true, NextBossGlow = true, GoalLight = true }

local function guiShown(o: Instance): boolean
	local p: Instance? = o
	while p and not p:IsA("LayerCollector") do
		if p:IsA("GuiObject") and not p.Visible then return false end
		p = p.Parent
	end
	return true
end
-- the box round a floating label's words on the screen (px), or nil when you can't see it
function D.Rect(gui: any)
	if not gui.Enabled then return nil end
	local camera = workspace.CurrentCamera
	local at = gui.Adornee or gui.Parent
	if gui:IsA("SurfaceGui") then
		if not at or not at:IsA("BasePart") then return nil end
		local p, on = camera:WorldToViewportPoint(at.Position)
		if not on or p.Z <= 0 then return nil end
		local r = math.max(at.Size.X, at.Size.Y) * 0.35 * camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView) / 2))
		return { x0 = p.X - r, y0 = p.Y - r, x1 = p.X + r, y1 = p.Y + r, words = "machine sign", far = p.Z }
	end
	local pos = if not at then nil elseif at:IsA("Attachment") then at.WorldPosition elseif at:IsA("BasePart") then at.Position elseif at:IsA("Model") then at:GetPivot().Position else nil
	if not pos then return nil end
	local size = if at:IsA("BasePart") then at.Size elseif at:IsA("Model") then at:GetExtentsSize() else Vector3.zero
	local w = pos + gui.StudsOffsetWorldSpace + camera.CFrame:VectorToWorldSpace(gui.StudsOffset + gui.ExtentsOffset * size / 2) + gui.ExtentsOffsetWorldSpace * size / 2
	local p, on = camera:WorldToViewportPoint(w)
	local far = (w - camera.CFrame.Position).Magnitude
	if not on or p.Z <= 0 or (gui.MaxDistance > 0 and far > gui.MaxDistance) then return nil end
	if not gui.AlwaysOnTop then
		local rp = RaycastParams.new()
		rp.FilterDescendantsInstances = { Players.LocalPlayer.Character :: any, at:FindFirstAncestorOfClass("Model") :: any }
		local hit = workspace:Raycast(camera.CFrame.Position, (w - camera.CFrame.Position) * 0.96, rp)
		if hit and hit.Instance.Transparency < 0.5 then return nil end
	end
	local x0, y0, x1, y1, words = math.huge, math.huge, -math.huge, -math.huge, ""
	for _, l in ipairs(gui:GetDescendants()) do
		if l:IsA("TextLabel") or l:IsA("TextButton") then
			if l.Text ~= "" and l.TextTransparency < 0.9 and l.TextBounds.X > 0 and guiShown(l) then
				local a, s, b = l.AbsolutePosition, l.AbsoluteSize, l.TextBounds
				local x = if l.TextXAlignment == Enum.TextXAlignment.Left then a.X elseif l.TextXAlignment == Enum.TextXAlignment.Right then a.X + s.X - b.X else a.X + (s.X - b.X) / 2
				local y = if l.TextYAlignment == Enum.TextYAlignment.Top then a.Y elseif l.TextYAlignment == Enum.TextYAlignment.Bottom then a.Y + s.Y - b.Y else a.Y + (s.Y - b.Y) / 2
				x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x + b.X), math.max(y1, y + b.Y)
				if #words < 40 then words ..= " " .. (string.gsub(l.Text, "<.->", "")) end
			end
		end
	end
	if x1 <= x0 then return nil end
	local box = gui.AbsoluteSize
	local ox, oy = p.X - box.X * gui.SizeOffset.X - box.X / 2, p.Y - box.Y / 2
	return { x0 = ox + x0, y0 = oy + y0, x1 = ox + x1, y1 = oy + y1, words = gui.Name .. ":" .. words, far = far }
end
function D.Labels()
	local list, hits = {}, {}
	for _, home in ipairs({ workspace, Players.LocalPlayer.PlayerGui }) do
		for _, g in ipairs(home:GetDescendants()) do
			if g:IsA("BillboardGui") or g.Name == "MachineSignInside" then local r = D.Rect(g) if r then table.insert(list, r) end end
		end
	end
	for i = 1, #list do for j = i + 1, #list do
		local a, b = list[i], list[j]
		local x, y = math.min(a.x1, b.x1) - math.max(a.x0, b.x0), math.min(a.y1, b.y1) - math.max(a.y0, b.y0)
		if x > 3 and y > 3 then table.insert(hits, a.words .. "  ON  " .. b.words .. string.format(" (%d x %d px)", x, y)) end
	end end
	return hits, #list
end
function D.Pointers()
	local found = {}
	for _, home in ipairs({ workspace, Players.LocalPlayer.PlayerGui }) do
		for _, g in ipairs(home:GetDescendants()) do
			if POINTERS[g.Name] and (g.Name == "GoalLight" or g:IsA("LayerCollector") or g:IsA("Highlight")) then
				if g.Name == "GoalLight" or (g :: any).Enabled then table.insert(found, g.Name) end
			end
		end
	end
	return found
end
function D.Room()
	local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local eye, close = workspace.CurrentCamera.CFrame.Position, {}
	for _, m in ipairs(workspace.NPCs:GetChildren()) do
		if m:IsA("Model") then
			local p = m:GetPivot().Position
			local a = if root then ((p - root.Position) * Vector3.new(1, 0, 1)).Magnitude else 99
			local b = ((p - eye) * Vector3.new(1, 0, 1)).Magnitude
			if math.min(a, b) < 8 then table.insert(close, string.format("%s %.1f from you, %.1f from the camera", m.Name, a, b)) end
		end
	end
	return close
end
function D.Run(o)
	o = o or {}
	local out, pointers, labels, seen = {}, {}, {}, 0
	for _ = 1, (o.seconds or 4) * 4 do
		local p = D.Pointers() if #p > #pointers then pointers = p end
		local h, n = D.Labels() if #h > #labels then labels = h end
		seen = math.max(seen, n)
		task.wait(0.25)
	end
	table.insert(out, (if #pointers <= 1 then "PASS" else "FAIL") .. "  ONEGOAL  " .. #pointers .. " pointer(s): " .. table.concat(pointers, " | "))
	table.insert(out, (if #labels == 0 then "PASS" else "FAIL") .. "  LABELS   " .. #labels .. " overlap(s), " .. seen .. " labels in view")
	for i = 1, math.min(#labels, 8) do table.insert(out, "      " .. labels[i]) end
	if o.room then local c = D.Room() table.insert(out, (if #c == 0 then "PASS" else "FAIL") .. "  NPCROOM  " .. table.concat(c, " | ")) end
	return table.concat(out, "\n")
end
return D
