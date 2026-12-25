-- Last check: is somebody between the camera and the lifter, and are the hands on the bar? Reads only, changes nothing.
-- Run in the Client while on a machine, during a rep, with the normal game camera (never a camera set by a tool).
-- Prints 3 seconds of measuring: per NPC near the view, how much of him is drawn and whether he covers the player.
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local player, camera = Players.LocalPlayer, workspace.CurrentCamera
local body = player.Character
local root = body and body:FindFirstChild("HumanoidRootPart")
local out = { ("on machine %s | camera %s | NpcClearView %s | inset %s"):format(tostring(player:GetAttribute("OnMachine")),
	camera.CameraType.Name, tostring(game.ReplicatedStorage:GetAttribute("NpcClearView")), tostring(game:GetService("GuiService"):GetGuiInset())) }
if not root then return "no body" end

-- everybody with a Humanoid who isn't a player, wherever he is in the tree (a trainer may live outside the NPC folder)
local others = {}
for _, h in workspace:GetDescendants() do
	if h:IsA("Humanoid") and h.Parent and not Players:GetPlayerFromCharacter(h.Parent) then
		local r = h.Parent:FindFirstChild("HumanoidRootPart")
		if r and (r.Position - root.Position).Magnitude < 25 then table.insert(others, h.Parent) end
	end
end
-- the player's points that must stay visible
local points = {}
for _, n in { "Head", "UpperTorso", "LeftUpperArm", "RightUpperArm", "LeftHand", "RightHand" } do
	local p = body:FindFirstChild(n)
	if p then points[n] = p end
end
local seen, frames = {}, 0
local t0 = os.clock()
while os.clock() - t0 < 3 do
	RunService.RenderStepped:Wait()
	frames += 1
	local eye = camera.CFrame.Position
	for _, npc in others do
		local s = seen[npc] or { cover = {}, least = 1, frames = 0 }
		seen[npc] = s
		local gone, covers = 1, false
		for _, part in npc:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 0.95 then
				-- how much is drawn on this screen: LocalTransparencyModifier is what the fade uses
				local drawn = 1 - (1 - part.Transparency) * (1 - part.LocalTransparencyModifier)
				gone = math.min(gone, drawn)
				if drawn < 0.6 then
					for n, p in points do
						-- the line from the eye to the point, in the part's own box (raycasts miss parts with CanQuery off)
						local a, b = part.CFrame:PointToObjectSpace(eye), part.CFrame:PointToObjectSpace(p.Position)
						local lo, hi, half = 0, 0.97, part.Size / 2
						for _, k in { "X", "Y", "Z" } do
							local d = b[k] - a[k]
							if math.abs(d) < 1e-6 then
								if math.abs(a[k]) > half[k] then lo = 2 end
							else
								local u, v = (-half[k] - a[k]) / d, (half[k] - a[k]) / d
								lo, hi = math.max(lo, math.min(u, v)), math.min(hi, math.max(u, v))
							end
						end
						if lo <= hi then s.cover[n] = (s.cover[n] or 0) + 1 covers = true end
					end
				end
			end
		end
		s.least = math.min(s.least, gone)
		if covers then s.frames += 1 end
	end
end
for npc, s in seen do
	local r = npc:FindFirstChild("HumanoidRootPart")
	local list = {}
	for n in s.cover do table.insert(list, n) end
	table.sort(list)
	table.insert(out, ("%s %s | covers the player %d of %d frames (%s) | most drawn %.0f%% | %.1f studs away"):format(
		if s.frames > 0 then "FAIL" else "ok  ", npc:GetFullName(), s.frames, frames, table.concat(list, ", "), (1 - s.least) * 100,
		r and (r.Position - root.Position).Magnitude or -1))
end
return table.concat(out, "\n")
