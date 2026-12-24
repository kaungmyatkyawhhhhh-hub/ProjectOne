-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- (25 Dec, onboarding's last check) the boost row never lies over the slots, TRAIN or jump; Body and Poses see you beside a machine (Poses' half is in modules/IconMenus/Poses)
local PATCH = {
	{ C.ActiveBoostsClient, { { "	if layout == lastLayout then return end\n", [[
	-- (25 Dec) a short screen with a tall card: no room under it before the slots, TRAIN and jump, so the row waits
	if short and top + BADGE_H > maxBottom then
		badgeHolder.Visible = false
		return
	end
	if layout == lastLayout then return end
]] } } },
	{ S.UI.ClearShot, {
		{ "--   ClearShot.Front(entries, left", "--   ClearShot.Follow(character, shots, reach) -> follow          all of it for a window that stays open while you can still walk (Body, Poses)\n--   ClearShot.Front(entries, left" },
		{ "\nreturn ClearShot\n", [[

-- the best of the shots, with what still blocks it hidden here only. follow.shot = that shot; follow.free(from, to) = how many studs of that line have no wall;
-- follow.step(eye) = look again (call it a few times a second); follow.restore() = everything back (it also runs by itself when you die or leave)
function ClearShot.Follow(character: Model, shots, reach: number)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart
	local size = character:GetExtentsSize()
	local follow = { shot = shots[1] }
	local entries, scanned = {}, nil
	local seen, walls, undo, ties = {}, {}, {}, {}
	local over = false
	-- somebody who walks in between (Coach Dex, a trainer, a friend) goes too; set again every time, as their own scripts draw them again
	local people: { [Instance]: { any } } = {}
	local marked: { [Instance]: boolean } = {}
	local function clear(eye: Vector3)
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character }
		local from, met = root.Position + (eye - root.Position).Unit * 1.5, {}
		for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.lookAt((from + eye) / 2, eye), Vector3.new(size.X * 2.4, 9, (eye - from).Magnitude + 2), params)) do
			local whole = wholeOf(part)
			if whole and not met[whole] and whole:FindFirstChildOfClass("Humanoid") then
				met[whole] = true
				if not marked[whole] then marked[whole] = true whole:SetAttribute("OutOfView", true) end -- (NpcLookClient fades people near the camera: it keeps this one hidden)
				for _, d in ipairs(whole:GetDescendants()) do
					local prop, value = nil, 1
					if d:IsA("BasePart") or d:IsA("Decal") then prop = "LocalTransparencyModifier" elseif d:IsA("BillboardGui") then prop, value = "MaxDistance", 0.01 end
					if prop and (people[d] or (d :: any)[prop] ~= value) then -- (hidden by its own script: not ours to give back)
						people[d] = people[d] or { prop, (d :: any)[prop] };
						(d :: any)[prop] = value
					end
				end
			end
		end
	end
	local function points(eye: Vector3)
		local flat = (eye - root.Position) * Vector3.new(1, 0, 1)
		local right = if flat.Magnitude > 0.1 then flat.Unit:Cross(Vector3.yAxis) else Vector3.xAxis
		local list = ClearShot.Body(root.Position, size, right)
		for _, x in ipairs({ 0.3, -0.3 }) do
			for _, y in ipairs({ -0.15, -0.42 }) do table.insert(list, { root.Position + Vector3.new(0, size.Y * y, 0) + right * size.X * x, 1 }) end
		end
		return list
	end
	local function hide(hits)
		local new = {}
		for part in pairs(hits) do if not seen[part] then seen[part], new[part] = true, true end end
		if not next(new) then return end
		local back, left = ClearShot.Hide(character, new, root.Position, reach + 8)
		table.insert(undo, back)
		for part in pairs(left) do walls[part] = true end
	end
	local function scan() entries, scanned = ClearShot.Around(character, root.Position, reach + 6), root.Position end
	function follow.free(from: Vector3, to: Vector3): number
		local long = (to - from).Magnitude
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local skip: { Instance } = { character }
		for _ = 1, 16 do
			params.FilterDescendantsInstances = skip
			local hit = workspace:Raycast(from, to - from, params)
			if not hit then break end
			local whole = wholeOf(hit.Instance)
			if whole or hit.Instance.Transparency > 0.9 or hit.Instance.LocalTransparencyModifier > 0.9 then table.insert(skip, whole or hit.Instance)
			else long = hit.Distance break end
		end
		return math.min(long, ClearShot.Front(entries, walls, from, to) * (to - from).Magnitude)
	end
	function follow.step(eye: Vector3)
		if over or not root.Parent then return end
		if (root.Position - scanned).Magnitude > 5 then scan() end
		local _, hits = ClearShot.Score(entries, { eye = eye, points = points(eye) })
		hide(hits)
		clear(eye)
	end
	function follow.restore()
		if over then return end
		over = true
		for _, tie in ipairs(ties) do tie:Disconnect() end
		for d, was in pairs(people) do (d :: any)[was[1]] = was[2] end
		for whole in pairs(marked) do whole:SetAttribute("OutOfView", nil) end
		for i = #undo, 1, -1 do undo[i]() end
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then table.insert(ties, humanoid.Died:Connect(follow.restore)) end
	table.insert(ties, character.AncestryChanged:Connect(function() if not character:IsDescendantOf(workspace) then follow.restore() end end))
	scan()
	for _, shot in ipairs(shots) do shot.points = points(shot.eye) end
	local shot, hits = ClearShot.Pick(entries, shots)
	follow.shot = shot
	hide(hits)
	return follow
end

return ClearShot
]] } } },
	{ C.StatsClient, {
		{ [[
	-- front 3/4: 35 degrees off straight-on, toward the body's right side
	local dir = (CFrame.fromAxisAngle(Vector3.yAxis, math.rad(35)) * facing)
	local distance = math.max(size.Y, size.X) * 1.05 + 4
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local function clear(from: Vector3, to: Vector3): Vector3
		local hit = workspace:Raycast(from, to - from, params)
		return if hit then hit.Position + (from - to).Unit * 0.6 else to
	end
]], [[
	-- front 3/4: 35 degrees off straight-on, toward the body's right side
	-- (25 Dec: beside Ned's machine you saw only its weights) the first view with no wall; a machine or person still in the way is not drawn while the window is open
	local distance = math.max(size.Y, size.X) * 1.05 + 4
	local shots = {}
	for _, turn in ipairs({ 35, -35, 0, 90, -90, 145, -145, 180 }) do
		local d = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(turn)) * facing
		table.insert(shots, { eye = root.Position + d * distance + Vector3.new(0, size.Y * 0.13, 0), dir = d, turn = turn })
	end
	local follow = require(Shared.UI.ClearShot).Follow(character, shots, distance)
	local dir = follow.shot.dir
	if math.abs(follow.shot.turn) > 35 and not root.Anchored then -- (you turn to face the camera)
		root.CFrame = CFrame.lookAt(root.Position, root.Position + CFrame.fromAxisAngle(Vector3.yAxis, math.rad(-35)) * dir)
	end
	local function clear(from: Vector3, to: Vector3): Vector3
		return from + (to - from).Unit * math.max(math.min((to - from).Magnitude, follow.free(from, to) - 0.6), 2)
	end
]] },
		{ "		anchor = modal.group.AnchorPoint, position = modal.group.Position }\n", "		anchor = modal.group.AnchorPoint, position = modal.group.Position, follow = follow }\n" },
		{ [[
		-- aimed a little to the right of you, so you stand in the left part of the screen, clear of the window
		local aim = target + look.RightVector * (eye - target).Magnitude * 0.42
]], [[
		-- aimed to the right of you, so you stand in the middle of the room left of the window, on any screen
		local screen, left = modal.gui.AbsoluteSize, modal.panel.AbsolutePosition.X - modal.gui.AbsolutePosition.X
		local wide = math.tan(math.rad(camera.FieldOfView / 2)) * screen.X / math.max(screen.Y, 1)
		local aim = target + look.RightVector * (eye - target).Magnitude * wide * (1 - math.clamp(left / math.max(screen.X, 1), 0.25, 0.8))
]] },
		{ "	local started = os.clock()\n	showcase.conn = RunService", "	local started, looked = os.clock(), os.clock()\n	showcase.conn = RunService" },
		{ "			if cf then camera.CFrame = cf end\n", "			if cf then camera.CFrame = cf end\n			if cf and os.clock() - looked > 0.2 then looked = os.clock() follow.step(cf.Position) end\n" },
		{ "	if s.conn then s.conn:Disconnect() end\n	local camera", "	if s.conn then s.conn:Disconnect() end\n	s.follow.restore()\n	local camera" },
		{ "\nlocal function closeMuscles()\n", "player.CharacterRemoving:Connect(stopShowcase)\n\nlocal function closeMuscles()\n" },
	} },
	{ C.NpcLookClient, { { "			setFade(npc, math.floor(amount * 10 + 0.5) / 10)", "			if npc:GetAttribute(\"OutOfView\") then amount = 1 end -- (25 Dec: in front of you while Body or Poses is open, ClearShot.Follow)\n			setFade(npc, math.floor(amount * 10 + 0.5) / 10)" } } },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
