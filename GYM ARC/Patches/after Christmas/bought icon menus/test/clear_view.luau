-- CLEAR VIEW check (25 Dec, onboarding on v4896). Run in a Play (Client): TestExisting, TestSkipMenu, TestQuiet, TestSpurts 7, no window open. Must FAIL on v4896.
-- 1. Body and Poses beside machines: nothing between the camera and you, and everything back after closing. 2. A short screen: boosts never lower than 2/3 of it.
local player, camera = game.Players.LocalPlayer, workspace.CurrentCamera
local Shared = game.ReplicatedStorage.Shared
local ClearShot = require(Shared.UI.ClearShot)
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local function open(name) workspace:SetAttribute("TestOpenWindow", name) task.wait(if name == "" then 0.9 else 1.6) end
open("")
-- everything near you that is drawn, and every sign (the machine signs change by themselves: MachineSigns do not count)
local function drawn()
	local t, me = {}, player.Character:GetPivot().Position
	for _, d in workspace:GetDescendants() do
		if d:IsDescendantOf(workspace.MachineSigns) or d:IsDescendantOf(player.Character) then continue end
		if d:IsA("BasePart") and (d.Position - me).Magnitude < 22 and d.Transparency < 0.9 and d.LocalTransparencyModifier < 0.9 then t[d] = true
		elseif d:IsA("LayerCollector") and d.Enabled and (d.MaxDistance == 0 or d.MaxDistance >= 1) then t[d] = true end
	end
	return t
end
local home = player.Character:GetPivot()
-- (the tall ones: Ned's cable tower at the end of the tutorial is one of them)
local spots = {}
for _, m in game:GetService("CollectionService"):GetTagged("Machine") do
	if m:IsDescendantOf(workspace.ProGym) and (m.Name == "CableWoodchop" or m.Name == "LateralRaise") and #spots < 8 then
		for _, side in { 1, -1 } do table.insert(spots, { m = m, side = side, turn = if #spots % 4 < 2 then 0 else 180 }) end
	end
end
for _, spot in spots do
	local m, root = spot.m, player.Character.HumanoidRootPart
	local box, size = m:GetBoundingBox()
	local dir = (if size.X < size.Z then Vector3.xAxis else Vector3.zAxis) * spot.side
	local at = box.Position + dir * (math.min(size.X, size.Z) / 2 + 1.5)
	at = Vector3.new(at.X, home.Position.Y, at.Z)
	player.Character:PivotTo(CFrame.lookAt(at, at - dir) * CFrame.Angles(0, math.rad(spot.turn), 0))
	task.wait(0.8)
	local before = drawn()
	for _, name in { "MusclesScreen", "Emotes" } do
		open(name)
		local tall = player.Character:GetExtentsSize()
		local _, hits = ClearShot.Score(ClearShot.Around(player.Character, root.Position, 30), { eye = camera.CFrame.Position, points = ClearShot.Body(root.Position, tall, camera.CFrame.RightVector) })
		local n, first = 0, ""
		for part in hits do n += 1 first = part:GetFullName() end
		local see = camera:WorldToViewportPoint(root.Position)
		local far = (camera.CFrame.Position - root.Position).Magnitude
		local look = root.CFrame.LookVector:Dot((camera.CFrame.Position - root.Position).Unit)
		local panel, right, left = player.PlayerGui[name]:FindFirstChild("Panel", true), -1, 1e9 -- (arms and legs stay left of the window)
		for _, part in player.Character:GetChildren() do
			if part:IsA("BasePart") and part ~= root then local x = camera:WorldToScreenPoint(part.Position).X left, right = math.min(left, x), math.max(right, x) end
		end
		local edge = if name == "MusclesScreen" then panel.AbsolutePosition.X else 1e9
		say(n == 0 and see.Z > 0 and camera.CameraType == Enum.CameraType.Scriptable and far > tall.Y * 0.7 and look > 0.6 and left > 0 and right + 10 < edge,
			m.Name .. ", " .. name .. ": " .. n .. " parts in front, camera " .. math.floor(far * 10) / 10 .. ", you from " .. left // 1 .. " to " .. right // 1 .. ", window at " .. edge // 1 .. " " .. first)
		open("")
		task.wait(0.8)
		local now, gone, which = drawn(), 0, ""
		for d in before do if d.Parent and not now[d] then gone += 1 which = d:GetFullName() end end
		say(camera.CameraType == Enum.CameraType.Custom and gone == 0 and player:GetAttribute("ClearShotOn") == nil, "   closed: camera " .. camera.CameraType.Name .. ", not back " .. gone .. " " .. which)
	end
end
player.Character:PivotTo(home)
-- somebody steps in front after opening: never drawn (no flicker), and whole again after closing
local ned = workspace.NPCs.NoodleNed
local was = ned:GetPivot()
for _, name in { "MusclesScreen", "Emotes" } do
	open(name)
	ned:PivotTo(CFrame.new(player.Character.HumanoidRootPart.Position:Lerp(camera.CFrame.Position, 0.5) * Vector3.new(1, 0, 1) + Vector3.new(0, was.Y, 0)))
	task.wait(0.4)
	local frames = 0
	for _ = 1, 90 do task.wait() if ned.Head.LocalTransparencyModifier < 0.99 then frames += 1 end end
	open("") ned:PivotTo(was) task.wait(1)
	say(frames == 0 and ned.Head.LocalTransparencyModifier < 0.05 and ned:GetAttribute("OutOfView") == nil, "Ned in front, " .. name .. ": drawn in " .. frames .. " of 90 frames")
end
-- the boosts on a short screen: press ">" for real until the Workout card shows, then run this part again
local screen, boosts = require(Shared.UI.Layout).Screen(), player.PlayerGui.ActiveBoosts
if screen.Y < 460 then
	local low, n = 0, 0
	for _, b in boosts:GetDescendants() do if b.Name == "Badge" and boosts.Enabled and b.Parent.Visible then n += 1 low = math.max(low, b.AbsolutePosition.Y + b.AbsoluteSize.Y - boosts.Root.AbsolutePosition.Y) end end
	say(low <= boosts.Root.AbsoluteSize.Y * 0.7, "boosts: " .. n .. " shown, lowest at " .. math.floor(low / boosts.Root.AbsoluteSize.Y * 100) .. "% of the screen")
end
return (if bad == 0 then "ALL PASS\n" else bad .. " FAIL\n") .. table.concat(out, "\n")
