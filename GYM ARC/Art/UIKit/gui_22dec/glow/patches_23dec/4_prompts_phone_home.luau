-- Run in Edit, after patch 3. Onboarding's v4742 faults that players also meet with the new look off.
-- Compiles everything before writing; changes nothing if one edit doesn't fit (another session may have changed the script).
-- 1 Machine keys and boss prompts keep working while Coach Dex's box is up. On phones his box is slim, between the left buttons and the
--   right card, and SKIP stands clear of the card's title.
-- 2 GO TRAIN steps aside for a machine's key; the key stays above the item bar.
-- 3 Phone, on a machine: the old top-right row hides, the growth card stays away; on PC it no longer comes back on every rep.
-- 4 Stats: the Core line ends on the stomach.
-- 5 HOME and Genetics look for a clear view first (rays can't do it: 7 of 10 visible parts have CanQuery off) and hide what still stands in it.
local P = game.StarterPlayer.StarterPlayerScripts
local UI = game.ReplicatedStorage.Shared.UI

local CLEAR_SHOT = [==[
-- ClearShot (23 Dec): finds a camera view of your body with nothing in the way (HOME board, Genetics).
-- Measured on the parts' own boxes, not with rays: most visible parts of the gym have CanQuery off, so a ray goes straight through a rack.
--   ClearShot.Around(character, center, radius) -> entries        the visible parts near you (one scan, when the screen opens)
--   ClearShot.Body(center, size, right) -> points                 what must be seen of the body
--   ClearShot.Score(entries, shot, limit?) -> number, hits        shot = { eye, points = { { pos, weight } }, lines = { { a, b, weight } } }
--   ClearShot.Pick(entries, shots) -> shot, hits, score           the first clean one, else the least blocked
--   ClearShot.Hide(character, hits, center, radius) -> restore, left   what still blocks (whole person / machine) and the floating signs go invisible here
--                                                                only; left = the hits too big to hide (walls)
--   ClearShot.Front(entries, left, target, eye) -> number         0..1: how far from target to eye before the first of those
local CollectionService = game:GetService("CollectionService")
local ClearShot = {}
ClearShot.MaxHide = 40 -- studs: a bigger loose part is never hidden, nor a slab over 8 studs both ways (a wall, a floor)
ClearShot.Budget = 0.1 -- s: a search never takes longer than this

-- the person or machine a part belongs to, if any
local function wholeOf(part: BasePart): Instance?
	local whole, up = nil, part.Parent
	while up and up ~= workspace do
		if up:IsA("Model") and (up:FindFirstChildOfClass("Humanoid") or CollectionService:HasTag(up, "Machine") or CollectionService:HasTag(up, "ArmWrestleTable")) then whole = up end
		up = up.Parent
	end
	return whole
end

-- a wall, a floor, a ceiling: never hidden, so a good view has none in it. Only a thick block you stand inside (the big
-- Christmas tree) may go. Anything in a folder named Walls counts, however narrow its panels
local function isWall(part: BasePart, center: Vector3?): boolean
	local x, y, z = part.Size.X, part.Size.Y, part.Size.Z
	local most, least = math.max(x, y, z), math.min(x, y, z)
	if wholeOf(part) then return false end
	if most > ClearShot.MaxHide then return true end
	if x + y + z - most - least > 8 then
		if least < 4 or not center then return true end
		local p = part.CFrame:Inverse() * center
		return not (math.abs(p.X) < x / 2 and math.abs(p.Y) < y / 2 and math.abs(p.Z) < z / 2)
	end
	local up = part.Parent
	while up and up ~= workspace do
		if up.Name == "Walls" or up.Name == "ExteriorWalls" then return true end
		up = up.Parent
	end
	return false
end

function ClearShot.Around(character: Instance, center: Vector3, radius: number)
	local list = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and not d:IsA("Terrain") and d.Transparency < 0.9 and d.LocalTransparencyModifier < 0.9 then
			local half = d.Size * 0.5
			local r = half.Magnitude
			if (d.Position - center).Magnitude - r < radius and not d:IsDescendantOf(character) then
				table.insert(list, { part = d, pos = d.Position, r = r, half = half, inv = d.CFrame:Inverse(), wall = isWall(d, center) })
			end
		end
	end
	return list
end

function ClearShot.Body(center: Vector3, size: Vector3, right: Vector3)
	local y, x = Vector3.new(0, size.Y, 0), right * size.X
	return { { center + y * 0.4, 4 }, { center + y * 0.18, 4 }, { center - y * 0.05, 3 }, { center - y * 0.3, 1 },
		{ center + y * 0.2 + x * 0.35, 2 }, { center + y * 0.2 - x * 0.35, 2 } }
end

-- where a -> b first enters the part's box (0..1), or nil
local function crosses(e, a: Vector3, b: Vector3): number?
	local ab = b - a
	local t = math.clamp((e.pos - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	if (a + ab * t - e.pos).Magnitude > e.r then return nil end
	local p, d = e.inv * a, e.inv:VectorToWorldSpace(ab)
	local t0, t1 = 0, 1
	for _, axis in ipairs({ "X", "Y", "Z" }) do
		local pa, da, h = p[axis], d[axis], e.half[axis]
		if math.abs(da) < 1e-6 then
			if math.abs(pa) > h then return nil end
		else
			local n, f = (-h - pa) / da, (h - pa) / da
			if n > f then n, f = f, n end
			t0, t1 = math.max(t0, n), math.min(t1, f)
			if t0 > t1 then return nil end
		end
	end
	return t0
end

function ClearShot.Score(entries, shot, limit: number?)
	local score, hits = 0, {}
	local function test(a, b, weight)
		local blocked = false
		for _, e in ipairs(entries) do
			if crosses(e, a, b) then blocked = true hits[e.part] = true end
		end
		if blocked then score += weight end
		return limit == nil or score < limit
	end
	for _, p in ipairs(shot.points) do
		if not test(shot.eye, p[1], p[2]) then return score, hits end
	end
	for _, l in ipairs(shot.lines or {}) do
		if not test(l[1], l[2], l[3]) then return score, hits end
	end
	return score, hits
end

function ClearShot.Pick(entries, shots)
	-- walls first, for every view (there are few): time never runs out on those
	local walls, open, least = {}, {}, math.huge
	for _, e in ipairs(entries) do if e.wall then table.insert(walls, e) end end
	for _, shot in ipairs(shots) do
		local score = ClearShot.Score(walls, shot, least + 1) -- (a view worse than the best stops early)
		if score < least then open, least = {}, score end
		if score == least then table.insert(open, shot) end
	end
	local best, bestHits, bestScore = open[1], nil, math.huge
	local started = os.clock()
	for _, shot in ipairs(open) do
		local score, hits = ClearShot.Score(entries, shot, bestScore)
		if score < bestScore then best, bestHits, bestScore = shot, hits, score end
		if bestScore <= least or os.clock() - started > ClearShot.Budget then break end
	end
	return best, bestHits or {}, bestScore
end

function ClearShot.Front(entries, left, target: Vector3, eye: Vector3): number
	local at = 1
	for _, e in ipairs(entries) do
		local t = left[e.part] and crosses(e, target, eye)
		if t and t > 0 then at = math.min(at, t) end -- (0 = the target is inside that box: it can't be seen past)
	end
	return at
end

function ClearShot.Hide(character: Instance, hits, center: Vector3, radius: number)
	local undo, done, left = {}, {}, {}
	local me = game:GetService("Players").LocalPlayer
	-- set a value, and later give it back only if nobody else changed it meanwhile
	local function lend(o, prop: string, value)
		local was = o[prop]
		o[prop] = value
		value = o[prop]
		table.insert(undo, function() if o.Parent and o[prop] == value then o[prop] = was end end)
	end
	local function hide(o)
		if done[o] then return end
		done[o] = true
		if (o:IsA("BasePart") or o:IsA("Decal")) and o.LocalTransparencyModifier < 0.9 then lend(o, "LocalTransparencyModifier", 1) end
	end
	for part in pairs(hits) do
		local whole = wholeOf(part)
		if whole then
			hide(whole)
			for _, d in ipairs(whole:GetDescendants()) do hide(d) end
		elseif not isWall(part, center) then
			hide(part)
			for _, d in ipairs(part:GetChildren()) do hide(d) end
		else
			left[part] = true
		end
	end
	-- signs don't fade with their part: a floating one near you, or any on something hidden, gets a tiny MaxDistance
	for _, place in ipairs({ workspace, me and me:FindFirstChild("PlayerGui") }) do
		for _, d in ipairs(place:GetDescendants()) do
			local floating = d:IsA("BillboardGui")
			if (floating or d:IsA("SurfaceGui")) and d.Enabled then
				local at = d.Adornee or d.Parent
				if at and not at:IsDescendantOf(character) and at ~= character then
					local pos = (at:IsA("BasePart") and at.Position) or (at:IsA("Attachment") and at.WorldPosition) or (at:IsA("Model") and at:GetPivot().Position)
					if (done[at] or (floating and pos and (pos - center).Magnitude < radius)) and (d.MaxDistance == 0 or d.MaxDistance >= 1) then lend(d, "MaxDistance", 0.01) end
				end
			end
		end
	end
	if me then me:SetAttribute("ClearShotOn", true) end -- (the check in Play reads it)
	return function()
		for _, fn in ipairs(undo) do fn() end
		table.clear(undo)
		if me then me:SetAttribute("ClearShotOn", nil) end
	end, left
end

return ClearShot
]==]

-- GO TRAIN, the same lines in the old and the new script
local GO_TRAIN = { { [[
		stayButton.Position = UDim2.new(trainButton.Position.X.Scale, 128, trainButton.Position.Y.Scale, trainButton.Position.Y.Offset)
	end
]], [[
		stayButton.Position = UDim2.new(trainButton.Position.X.Scale, 128, trainButton.Position.Y.Scale, trainButton.Position.Y.Offset)
		-- (23 Dec, phone at an arm table: GO TRAIN, the WRESTLE key and the shake in one pile) a machine's key where this button
		-- stands is the thing to tap: the button waits
		local key = playerGui:FindFirstChild("MachineKey")
		key = key and key:FindFirstChild("Holder")
		if key and key.Visible then
			local a, as, b, bs = key.AbsolutePosition, key.AbsoluteSize, trainButton.AbsolutePosition, trainButton.AbsoluteSize
			if a.X < b.X + bs.X and b.X < a.X + as.X and a.Y - 8 < b.Y + bs.Y and b.Y - 8 < a.Y + as.Y then
				trainButton.Visible, stayButton.Visible = false, false
			end
		end
	end
]] } }

-- the growth card on a machine, the same lines in the old and the new script
local COLUMN = {
	{ "\t\tif lifting and not wasLifting then peekUntil = os.clock() + 3 end\n", [[
		if lifting and not wasLifting then peekUntil = os.clock() + 3 end
		-- (23 Dec, phone: the card lay on the lifter's hips and arm) no peeks there at all
		if lifting and peekUntil > 0 and require(game:GetService("ReplicatedStorage").Shared.UI.MachineHud).LayoutMode() == "phone" then peekUntil = 0 end
]] },
	{ [[
				seen[d] = true
				d:GetPropertyChangedSignal("Text"):Connect(function()
					local t = d.Text
]], [[
				seen[d] = true
				local words = string.gsub(d.Text, "%d", "")
				d:GetPropertyChangedSignal("Text"):Connect(function()
					local t = d.Text
					-- (23 Dec) "4 REPS: QUEST DONE" -> "3 REPS: ..." is a number ticking, not new words: the card came back every rep
					local now = string.gsub(t, "%d", "")
					if now == words then return end
					words = now
]] },
}

local EDITS = {
	[UI.UIBus] = {
		{ "function UIBus.MomentOn(): boolean\n", "-- (23 Dec) dexIsFine = true: Coach Dex's own box doesn't count (machine keys and boss prompts keep working under it)\nfunction UIBus.MomentOn(dexIsFine: boolean?): boolean\n" },
		{ "\tif tourBox and tourRoot.Visible and tourBox.Visible then return true end\n", "\tif not dexIsFine and tourBox and tourRoot.Visible and tourBox.Visible then return true end\n" },
		{ "\tif guideBox and guideRoot.Visible and guideBox:IsA(\"GuiObject\") and guideBox.Visible then return true end\n",
			"\tif not dexIsFine and guideBox and guideRoot.Visible and guideBox:IsA(\"GuiObject\") and guideBox.Visible then return true end\n" },
		{ "\tif coralBox and coralBox:IsA(\"GuiObject\") and coralBox.Visible then return true end\n",
			"\tif not dexIsFine and coralBox and coralBox:IsA(\"GuiObject\") and coralBox.Visible then return true end\n" },
	},
	[P.MachineKeyClient] = {
		{ "\tif not UIBus.InTutorial() and UIBus.MomentOn() then return true end\n",
			"\tif not UIBus.InTutorial() and UIBus.MomentOn(true) then return true end -- (23 Dec: Dex's box no longer takes the key away)\n" },
		{ "\ty = math.clamp(y, view.Y * 0.18 + holder.AbsoluteSize.Y * 0.3, view.Y * 0.8)\n", [[
	y = math.clamp(y, view.Y * 0.18 + holder.AbsoluteSize.Y * 0.3, view.Y * 0.8)
	-- (23 Dec, phone at an arm table: the key and its word lay on the shake) above the item bar
	local items = playerGui:FindFirstChild("Hotbar")
	local slots = items and items.Enabled and items:FindFirstChild("Slots", true)
	if slots and slots.AbsoluteSize.X > 0 and math.abs(x + gui.AbsolutePosition.X - slots.AbsolutePosition.X - slots.AbsoluteSize.X / 2) < slots.AbsoluteSize.X / 2 + 60 then
		local below = keyButton.Size.Y.Offset + 32 - holder.Size.Y.Offset * holder.AnchorPoint.Y -- (the key and its word under the point)
		y = math.min(y, slots.AbsolutePosition.Y - gui.AbsolutePosition.Y - 6 - below)
	end
	-- and never under Coach Dex's box: a tap there would be his
	for _, name in ipairs({ "Guide", "Tour", "CoralTrainers" }) do
		local screen = playerGui:FindFirstChild(name)
		local talk = screen and screen.Enabled and screen:FindFirstChild("Root")
		local box = talk and talk.Visible and talk:FindFirstChild("CoachDialog")
		if box and box.Visible then
			local p, s = box.AbsolutePosition - gui.AbsolutePosition, box.AbsoluteSize
			local up = holder.Size.Y.Offset * holder.AnchorPoint.Y
			if math.abs(x - p.X - s.X / 2) < s.X / 2 + 40 and y - up < p.Y + s.Y + 6 and p.Y < view.Y * 0.4 then y = p.Y + s.Y + 6 + up end
		end
	end
]] },
	},
	[P.StoryClient] = {
		{ "\t\tif inMatch or inShot or dying[bully.id] or UIBus.MomentOn() then return end\n", "\t\tif inMatch or inShot or dying[bully.id] or UIBus.MomentOn(true) then return end\n" },
		{ "\t\t\t\t\t\tif inMatch or inShot or dying[id] or UIBus.MomentOn() then return end\n", "\t\t\t\t\t\tif inMatch or inShot or dying[id] or UIBus.MomentOn(true) then return end\n" },
		{ "not inMatch and not inShot and not dying[id] and not UIBus.MomentOn()\n", "not inMatch and not inShot and not dying[id] and not UIBus.MomentOn(true)\n" },
	},
	[P.GuideClient] = {
		{ "\t\t\tlocal hide = onMachine or player:GetAttribute(\"WindowOpen\") == true\n",
			"\t\t\tlocal hide = onMachine or player:GetAttribute(\"WindowOpen\") == true or UIBus.CoverOpen(playerGui) -- (23 Dec: prompts work under his box, so an arm wrestle can start: it waits)\n" },
		{ "\t\t\tlocal cx = math.max(math.min(rootW / 2, rightLimit - half), half + 8)\n", [[
			local cx = math.max(math.min(rootW / 2, rightLimit - half), half + 8)
			-- (23 Dec, phone: his box lay on SHOP, ITEMS and your head) a slim box between the left buttons and the right card
			if require(Shared.UI.MachineHud).LayoutMode() == "phone" then
				local menu = playerGui:FindFirstChild("MainHud")
				menu = menu and menu.Enabled and menu:FindFirstChild("MenuBar", true)
				local leftLimit = 12
				if menu and menu.Visible then leftLimit = (menu.AbsolutePosition.X + menu.AbsoluteSize.X - root.AbsolutePosition.X) / k + 10 end
				local w = math.floor(math.clamp(rightLimit - leftLimit, 240, 380))
				dialog.SetCompact(w)
				height = dialog.Height()
				cx = math.max(math.min(rootW / 2, rightLimit - w / 2), leftLimit + w / 2)
			else
				dialog.SetCompact(nil)
				height = dialog.Height()
			end
]] },
	},
	[UI.CoachDialog] = {
		-- the slim layout: one row for the name, the reward and "Tap to continue", the words under it
		{ "local function wordsHeight(label: TextLabel, text: string): number\n", "local function wordsHeight(label: TextLabel, text: string, room: number): number\n" },
		{ "label.FontFace, TEXT_SIZE, CoachDialog.Width - TEXT_LEFT - PAD - 8\n", "label.FontFace, TEXT_SIZE, room - 8\n" },
		{ "\tKit.Text({ Name = \"Name\", Text = Quests.CoachName,", "\tlocal nameLabel = Kit.Text({ Name = \"Name\", Text = Quests.CoachName," },
		{ [[
	local function fit(words: string)
		local h = wordsHeight(text, words) + math.ceil(extraLines * TEXT_SIZE * LINE_HEIGHT)
]], [[
	local compact: number? = nil -- (23 Dec) the slim box's width (phones, GuideClient), nil = the usual box
	local function fit(words: string)
		if compact then
			local h = wordsHeight(text, words, compact - 56 - 10) + math.ceil(extraLines * TEXT_SIZE * LINE_HEIGHT)
			text.Size = UDim2.new(1, -56 - 10, 0, h)
			dialog.Size = UDim2.fromOffset(compact, math.max(6 + NAME_ROW + h + 8, 56) + CoachDialog.Lip)
			return
		end
		local h = wordsHeight(text, words, CoachDialog.Width - TEXT_LEFT - PAD) + math.ceil(extraLines * TEXT_SIZE * LINE_HEIGHT)
]] },
		{ "\t-- the typewriter: 40 letters a second,", [[
	local function layFoot() -- (slim: on the name's row, left of the reward)
		foot.Visible = compact == nil or compact >= 350
		foot.AnchorPoint = Vector2.new(1, if compact then 0 else 1)
		foot.Position = if compact then UDim2.new(1, -14 - (if pill.Visible then 68 else 0), 0, 11) else UDim2.new(1, -PAD - 16, 1, -10)
	end
	function api.SetCompact(width: number?)
		if compact == width then return end
		compact = width
		local slim = width ~= nil
		local at, side = if slim then 8 else PAD, if slim then 40 else PORTRAIT
		for _, o in ipairs({ portrait, face:FindFirstChild("Photo") }) do
			o.Position, o.Size = UDim2.fromOffset(at, at), UDim2.fromOffset(side, side)
		end
		local left = if slim then 56 else TEXT_LEFT
		pill.Position = UDim2.new(1, if slim then -8 else -PAD, 0, if slim then 6 else PAD)
		nameLabel.Position = UDim2.fromOffset(left, if slim then 6 else PAD)
		text.Position = UDim2.fromOffset(left, if slim then 6 + NAME_ROW else PAD + NAME_ROW + 4)
		layFoot()
		if pages and index >= 1 and index <= #pages then fit(pages[index]) end
	end

	-- the typewriter: 40 letters a second,]] },
		{ "\t\tarrow.Visible = done\n\t\tfoot.TextTransparency", "\t\tarrow.Visible = done and compact == nil\n\t\tfoot.TextTransparency" },
		{ "\t\tfoot.Text = footText or string.format(\"Tap to continue (%d/%d)\", index, #pages)\n", [[
		foot.Text = footText or string.format("Tap to continue (%d/%d)", index, #pages)
		layFoot()
		if compact then foot.Text = footText or (if #pages > 1 then string.format("Tap (%d/%d)", index, #pages) else "Tap to continue") end
]] },
	},
	[UI.SkipPill] = {
		{ "\t\t\t\tlocal want = UDim2.new(1, -SkipPill.Right, 0, y)\n", [[
				local want = UDim2.new(1, -SkipPill.Right, 0, y)
				-- (23 Dec: SKIP sat on "GROWTH SPURT") the guide's SKIP: under Dex's box (its left end on a phone, clear of your head),
				-- else left of the card's real edge
				if name == "GuideSkip" then
					local g = pg and pg:FindFirstChild("Guide")
					local r = g and g.Enabled and g:FindFirstChild("Root")
					local d = r and r:FindFirstChild("CoachDialog")
					local edge = root.AbsolutePosition.X + root.AbsoluteSize.X - SkipPill.Right * k
					local rc = pg and pg:FindFirstChild("RightColumn")
					local drawer = rc and rc.Enabled and rc:FindFirstChild("Drawer", true)
					for _, o in ipairs(if drawer then drawer:GetDescendants() else {}) do
						if o:IsA("GuiObject") and o.AbsoluteSize.X > 20 and o.AbsolutePosition.Y < root.AbsolutePosition.Y + (y + SkipPill.Height) * k then
							local up, on = o, true
							while up and up ~= rc do
								if up:IsA("GuiObject") and not up.Visible then on = false break end
								up = up.Parent
							end
							if on then edge = math.min(edge, o.AbsolutePosition.X - 12) end
						end
					end
					y = Kit.UnderTopbar(root)
					if d and d.Visible and r.Visible then
						local under = (d.AbsolutePosition.Y + d.AbsoluteSize.Y - root.AbsolutePosition.Y) / k + 4
						if require(script.Parent.MachineHud).LayoutMode() == "phone" then
							y, edge = under, d.AbsolutePosition.X + SkipPill.Width * k
						elseif edge - SkipPill.Width * k < d.AbsolutePosition.X + d.AbsoluteSize.X + 4 and edge > d.AbsolutePosition.X then
							y = under -- (no room beside his box)
						end
					end
					want = UDim2.fromOffset((edge - root.AbsolutePosition.X) / k, y)
				end
]] },
	},
	[P.ProgressClient] = GO_TRAIN,
	[P.ProgressClient.Round2] = GO_TRAIN,
	[UI.RightColumn] = COLUMN,
	[UI.RightColumn.Round2] = COLUMN,
	[UI.TopBar] = {
		{ "\tif tileGui then tileGui.Enabled = on end\n", [[
	-- (23 Dec, phone on a machine: this row dropped to a second line over the lifter) it steps aside until you get off
	local me = game:GetService("Players").LocalPlayer
	local lift = me:GetAttribute("OnMachine") == true and require(script.Parent.MachineHud).LayoutMode() == "phone"
	if tileGui then tileGui.Enabled = on and not lift end
	if lift and me:GetAttribute("TopTilesExtraHeight") ~= nil then me:SetAttribute("TopTilesExtraHeight", nil) end
]] },
	},
	[UI.GlowWalk] = {
		-- (a sign ClearShot has put away for HOME is not this one's to save: its reach would stay 0.01)
		{ [[if g.MaxDistance ~= HIDDEN and not g:GetAttribute("EdgeMax") then]], [[if g.MaxDistance ~= HIDDEN and (g.MaxDistance == 0 or g.MaxDistance > 0.1) and not g:GetAttribute("EdgeMax") then]] },
	},
	[P.StatsLabelsClient] = {
		{ [[
		if not waist then return nil end
		local s = surfaceSize(character, waist)
		return waist.CFrame * Vector3.new(0, if r6 then -s.Y * 0.28 else 0, -0.5 * s.Z), waist.CFrame:VectorToWorldSpace(Vector3.new(0, 0, -1))
]], [[
		-- (23 Dec) the stomach, just under the chest: both old points lay on the shorts
		local belly = torso or waist
		if not belly then return nil end
		local s = surfaceSize(character, belly)
		return belly.CFrame * Vector3.new(0, s.Y * (if r6 then 0.02 else -0.25), -0.5 * s.Z), belly.CFrame:VectorToWorldSpace(Vector3.new(0, 0, -1))
]] },
	},
	[P.HomeClient] = {
		{ "\tcharacter:SetAttribute(\"Pose\", \"FrontDoubleBiceps\")\n", [[
	character:SetAttribute("Pose", "FrontDoubleBiceps")
	-- (23 Dec) the pose turns you to where the camera was, not to where it goes: back to the view HOME chose, one frame later
	task.delay(0, function() if isOpen and rootPart.Parent then rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + forward) end end)
]] },
		{ "\tif board then board:Destroy() board = nil end\n", "\tif unhide then unhide() unhide = nil end\n\tif board then board:Destroy() board = nil end\n" },
		{ "local board, fillPart = nil, nil\n", "local board, fillPart = nil, nil\nlocal unhide = nil -- (23 Dec) brings back what stood in the view\n" },
		{ [[
	local dist = math.max(5 * k, rayClear(lookAt, camDir * 13.5 * k, ignore) - 0.8)
	local camPos = lookAt + camDir * dist + up * (0.6 * k)
]], [[
	local camPos = lookAt + camDir * 13.5 * k + up * (0.6 * k)
	-- (23 Dec: it opened inside racks and pillars) try this view, then you turned on the spot, the board on the other side or the
	-- camera closer, until nothing stands between the camera, you and the board
	local ClearShot = require(Shared.UI.ClearShot)
	local around = ClearShot.Around(character, base, 16 * k)
	local shots = {}
	for _, far in ipairs({ 13.5, 11 }) do
		for _, yaw in ipairs({ 0, 45, -45, 90, -90, 135, -135, 180 }) do
			for _, s in ipairs({ side, -side }) do
				local f = CFrame.fromAxisAngle(up, math.rad(yaw)) * forward
				local r = -f:Cross(up).Unit
				local bp = base + r * s * (boardW * 0.5 + 1.4 * k) + f * (0.6 * k) + up * (0.9 * k)
				local la = base + r * s * (boardW * 0.36) + up * (0.7 * k)
				local eye = la + (f + r * s * 0.12).Unit * far * k + up * (0.6 * k)
				local cf = CFrame.lookAt(bp, Vector3.new(eye.X, bp.Y, eye.Z)) * CFrame.Angles(0, math.rad(-14 * s), 0)
				local shot = { eye = eye, points = ClearShot.Body(base, size, r), lines = {}, yaw = yaw, side = s, forward = f, right = r, boardPos = bp, lookAt = la }
				for _, h in ipairs({ -0.4, 0, 0.4 }) do
					table.insert(shot.lines, { cf * Vector3.new(-boardW / 2, boardH * h, 0), cf * Vector3.new(boardW / 2, boardH * h, 0), 1 })
					for _, w in ipairs({ -0.45, 0, 0.45 }) do table.insert(shot.points, { cf * Vector3.new(boardW * w, boardH * h, 0), 1 }) end
				end
				table.insert(shots, shot)
			end
		end
	end
	local shot, hits = ClearShot.Pick(around, shots)
	side, forward, camRight, boardPos, lookAt, camPos = shot.side, shot.forward, shot.right, shot.boardPos, shot.lookAt, shot.eye
	if shot.yaw ~= 0 then rootPart.CFrame = CFrame.lookAt(base, base + forward) end
	local walls
	unhide, walls = ClearShot.Hide(character, hits, base, 16 * k)
	-- (a wall is never hidden: the camera stays on your side of it)
	local reach = (camPos - lookAt).Magnitude
	camPos = lookAt + (camPos - lookAt).Unit * math.max(2, math.min(reach, ClearShot.Front(around, walls, lookAt, camPos) * reach - 0.8))
]] },
	},
	[P.GeneticsClient] = {
		{ "\tcam = { type = camera.CameraType, fov = camera.FieldOfView }\n\tcamera.CameraType = Enum.CameraType.Scriptable\n", [[
	-- (23 Dec: you stood behind a board and a man) the first view of you with nothing in it: another angle, closer, or you turned on the spot
	local ClearShot = require(Shared.UI.ClearShot)
	local target = rootPart.Position + Vector3.new(0, size.Y * 0.08, 0)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local seated = player:GetAttribute("OnMachine") == true or (humanoid ~= nil and humanoid.SeatPart ~= nil)
	local shots = {}
	for _, turn in ipairs(if seated then { 0 } else { 0, 60, -60, 120, -120, 180 }) do
		local f = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(turn)) * facing
		for _, near in ipairs({ 1, 0.75 }) do
			for _, yaw in ipairs({ 35, -35, 0 }) do
				local d = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(yaw)) * f
				table.insert(shots, { eye = target + d * distance * near + Vector3.new(0, size.Y * 0.05, 0), points = ClearShot.Body(rootPart.Position, size, d:Cross(Vector3.yAxis).Unit),
					dir = d, distance = distance * near, turn = turn, forward = f })
			end
		end
	end
	local around = ClearShot.Around(character, target, distance + 2)
	local shot, hits = ClearShot.Pick(around, shots)
	dir, distance = shot.dir, shot.distance
	if shot.turn ~= 0 then rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + shot.forward) end
	local unhide, walls = ClearShot.Hide(character, hits, target, distance + 20)
	local reach = (shot.eye - target).Magnitude
	distance = math.max(size.Y * 0.5, math.min(distance, ClearShot.Front(around, walls, target, shot.eye) * reach - 0.6))
	local skip = { character }
	for part in pairs(hits) do if not walls[part] then table.insert(skip, part) end end
	params.FilterDescendantsInstances = skip
	cam = { type = camera.CameraType, fov = camera.FieldOfView, unhide = unhide }
	camera.CameraType = Enum.CameraType.Scriptable
]] },
		{ "\tif cam.conn then cam.conn:Disconnect() end\n", "\tif cam.conn then cam.conn:Disconnect() end\n\tif cam.unhide then cam.unhide() end\n" },
	},
}

assert(not UI:FindFirstChild("ClearShot"), "patch 4 is already in: nothing was changed")
assert(loadstring(CLEAR_SHOT), "ClearShot does not compile")
local todo, out, problems = {}, {}, {}
for s, list in pairs(EDITS) do
	local src = s.Source
	for n, pair in ipairs(list) do
		local a, b = src:find(pair[1], 1, true)
		if not a or src:find(pair[1], b + 1, true) then
			table.insert(problems, s:GetFullName() .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		else
			src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1)
		end
	end
	local ok, err = loadstring(src)
	if not ok then
		-- (StoryClient sits at Luau's limit of 200 locals: loadstring may refuse even the untouched script. These edits add no local there)
		if loadstring(s.Source) then table.insert(problems, s:GetFullName() .. " does not compile: " .. tostring(err))
		else table.insert(out, "NOTE loadstring refuses " .. s:GetFullName() .. " with and without the patch: watch the console in Play") end
	end
	table.insert(todo, { s, src })
end
assert(#problems == 0, "nothing was changed:\n" .. table.concat(problems, "\n"))
local m = Instance.new("ModuleScript")
m.Name, m.Source = "ClearShot", CLEAR_SHOT
m.Parent = UI
for _, t in ipairs(todo) do t[1].Source = t[2] table.insert(out, t[1]:GetFullName()) end
return table.concat(out, "\n")
