-- 10. Onboarding's list of 23 Dec (v4754). Run in Edit, once, after 7, 8 and 9 (any order works). All or nothing.
-- Both looks: the boss's table prompt after Growth Spurt 1, HOME without the left buttons, "Open MORE" for a tile inside More, Dex waits
-- while More is open and stays off the trainer card, his boss lines beside TAP!, the win card after a waiting trainer card, Christmas and Pass.
-- New look: My Body on a phone, %, the Store's small cards, More on a phone.
local UI = game.ReplicatedStorage.Shared.UI
local C = game.StarterPlayer.StarterPlayerScripts
local HOME = {
	{ "local hiddenAll = false\n", "local hiddenAll = false\nlocal homeUp = false -- (23 Dec) HOME is open: its board stands where these buttons are\n" },
	{ "return hiddenAll or (includeTraining", "return hiddenAll or homeUp or (includeTraining" },
	{ "function SideMenu.SetHidden(on)\n", "-- (what SetHidden was last given, HOME not counted: for a screen that saves it and puts it back)\nfunction SideMenu.AllHidden(): boolean return hiddenAll == true end\n\nfunction SideMenu.SetHome(on: boolean)\n\tensure()\n\thomeUp = on\n\tlayout()\nend\n\nfunction SideMenu.SetHidden(on)\n" },
}
local OLD_HOME = table.clone(HOME)
table.insert(OLD_HOME, { "function SideMenu.IsHidden(", "function SideMenu.DrawerUp(): boolean return drawer ~= nil and drawer.Visible end\n\nfunction SideMenu.IsHidden(" })
local GLOW_MENU = table.clone(HOME)
for _, pair in {
	{ "local drawerCols = SideMenu.DrawerColumns\n", "local drawerCols = if compact then 4 else SideMenu.DrawerColumns -- (23 Dec: on a phone two columns made Invite, Roll ready and Free coins tiny)\n" },
	{ [[
			Layout.Set(f.frame, "Size", UDim2.fromOffset(gridW, f.height))
			bodyH += f.height
]], [[
			local rowH = if compact then math.max(f.height, 52) else f.height
			Layout.Set(f.frame, "Size", UDim2.fromOffset(gridW, rowH))
			local words, icon = f.frame:FindFirstChild("Label"), f.frame:FindFirstChild("Icon")
			if words and words:IsA("TextLabel") then
				f.textSize = f.textSize or words.TextSize
				Layout.Set(words, "TextSize", if compact then 22 else f.textSize)
				Layout.Set(words, "Size", UDim2.new(0, 0, 0, if compact then 40 else 28))
			end
			if icon and icon:IsA("GuiObject") then
				f.iconSize = f.iconSize or icon.Size
				Layout.Set(icon, "Size", if compact then UDim2.fromOffset(24, 24) else f.iconSize)
			end
			bodyH += rowH
]] },
} do table.insert(GLOW_MENU, pair) end
local BOOSTS = { { "not UIBus.MenuOpen and player:GetAttribute(\"WindowOpen\") ~= true", "not UIBus.MenuOpen and not UIBus.CoverOpen(playerGui) and player:GetAttribute(\"WindowOpen\") ~= true" } }
local CHRISTMAS = {
	-- a phone: the window shrank to the room's height and used under half the width; it is wider there now (every page fills its width)
	{ "\t\tplayer:SetAttribute(\"XmasFit\", fitScale.Scale)\n", "\t\tplayer:SetAttribute(\"XmasFit\", fitScale.Scale)\n\t\tlocal screenW = if root.Size.X.Scale == 0 then root.Size.X.Offset else require(ReplicatedStorage.Shared.UI.Layout).Screen().X / s\n\t\tlocal wide = if fitScale.Scale < 0.95 then math.clamp(math.floor(screenW * 0.72 / (Kit.PanelScale * fitScale.Scale)), W, 900) else W\n\t\tpanel.Size = UDim2.new(wide / W, 0, 1, 0)\n" },
	{ "if pnl then pnl.Size = UDim2.new(1, 14, 0, math.ceil(38 * s + 12)) end", "if pnl then pnl.Size, pnl.Visible = UDim2.new(1, 14, 0, math.ceil(38 * s + 12)), n > 0 end -- (23 Dec: no packs = no empty blue box)" },
	{ "Size = UDim2.new(1, -262, 0, 24), TextXAlignment = Enum.TextXAlignment.Left, TextScaled = true, TextWrapped = false, Parent = calendarPage })\nfooter.TextWrapped = false",
		"Size = UDim2.new(1, -262, 0, 42), TextXAlignment = Enum.TextXAlignment.Left, TextScaled = true, TextWrapped = true, Parent = calendarPage })\nfooter.TextWrapped = true -- (23 Dec: two lines, it ran under INVITE)" },
}
local EDITS = {
	[C.StoryClient] = {
		{ [[
					local bp = hrp and hrp:FindFirstChild("BossPrompt")
					if bp then
]], [[
					local bp = hrp and hrp:FindFirstChild("BossPrompt")
					-- (23 Dec: the prompt at his TABLE is another one; it kept "Locked" because only the roaming body's was updated here)
					local atTable = mine[bully.id] and mine[bully.id].prompt
					if bp or atTable then
]] },
		{ "if bp.ActionText ~= act0 then bp.ActionText = act0 end\n", "if bp and bp.ActionText ~= act0 then bp.ActionText = act0 end\n\t\t\t\t\t\tlocal actT = if Story.NeedMet(d, bully) then \"Arm Wrestle\" elseif ok0 then \"Locked · \" .. (if total0 < need0 then require(Shared.Config.LiftRanks).Commas(need0 - total0) .. \" lb to go\" else \"Growth Spurt \" .. tostring(bully.need.spurts or 0)) else act0\n\t\t\t\t\t\tif atTable and atTable.Parent and atTable.ActionText ~= actT then atTable.ActionText = actT end\n" },
		-- the table asks the match's own rule only: a boss you beat before can still refuse you (then no "Arm Wrestle" on his table)
		{ "\t\t\t\tlocal e = mine[bully.id]\n\t\t\t\tif e and e.prompt and e.prompt.Parent and e.prompt.ActionText ~= action then e.prompt.ActionText = action end\n", "" },
		{ "\tcapPanel.Position = UDim2.new(0.5, 0, 0, if bandBottom > 0 then bandBottom + 6 else Notify.Top)\n",
			"\tcapPanel.AnchorPoint, capText.Size = Vector2.new(0.5, 0), UDim2.fromOffset(330, 0)\n\tcapPanel.Position = UDim2.new(0.5, 0, 0, if bandBottom > 0 then bandBottom + 6 else Notify.Top)\n" },
		{ "if bottom > 0 then capPanel.Position = UDim2.new(0.5, 0, 0, (bottom - capRoot.AbsolutePosition.Y) / k + 8) end\n", [[
if bottom > 0 then capPanel.Position = UDim2.new(0.5, 0, 0, (bottom - capRoot.AbsolutePosition.Y) / k + 8) end
		-- (23 Dec) on a phone there is no room between the bar and TAP!: his line goes to the bottom left, beside the button
		local tap = match:FindFirstChild("Tap", true)
		if tap and tap:IsA("GuiObject") and capRoot.AbsoluteSize.Y / k < 450 then
			local room = (tap.AbsolutePosition.X - capRoot.AbsolutePosition.X) / k - 12 - 12 - 28 -- (28: the panel's own edge)
			capText.Size = UDim2.fromOffset(math.clamp(room, 180, 330), 0)
			capPanel.AnchorPoint, capPanel.Position = Vector2.new(0, 1), UDim2.new(0, 12, 1, -10)
		end
]] },
		{ "\tlocal coins = tonumber(info.coins) or 0\n\tlocal reward = if coins > 0 then", [[
	-- (23 Dec: the win card opened on top of a trainer card that waited for a tap) that one first, at most 20 s
	do
		local roll, untilT = playerGui:FindFirstChild("TrainerRoll"), os.clock() + 20
		while roll and roll:IsA("ScreenGui") and roll.Enabled and os.clock() < untilT do task.wait(0.2) end
	end
	local coins = tonumber(info.coins) or 0
	local reward = if coins > 0 then]] },
	},
	[C.HomeClient] = {
		-- a narrow window, or a camera held close by a wall: the view opens up until the whole board is in it
		{ "\tlocal target = CFrame.lookAt(camPos, lookAt)\n", [[
	local target = CFrame.lookAt(camPos, lookAt)
	local fov = 50
	for _, x in ipairs({ -0.5, 0.5 }) do
		local p = target:PointToObjectSpace(board.CFrame * Vector3.new(boardW * x, 0, 0))
		if p.Z < -0.5 then
			local tan = math.abs(p.X) / -p.Z / (camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1))
			fov = math.clamp(math.deg(2 * math.atan(tan * 1.04)), fov, 72)
		end
	end
]] },
		{ "\t\tcamera.FieldOfView = 50\n", "\t\tcamera.FieldOfView = fov\n" },
		-- (closed within half a second, that move went on and left the wrong view angle)
		{ "\t\tLoadline.Tween(camera, 0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, { CFrame = target, FieldOfView = 50 })", "\t\tsaved.move = Loadline.Tween(camera, 0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, { CFrame = target, FieldOfView = fov })" },
		{ "\tif saved then camera.FieldOfView = saved.fov saved = nil end\n", "\tif saved then\n\t\tif saved.move then saved.move:Cancel() end\n\t\tcamera.FieldOfView = saved.fov\n\t\tsaved = nil\n\tend\n" },
		{ "\tisOpen = true\n\tpill:SetActive(true)\n", "\tisOpen = true\n\trequire(game.ReplicatedStorage.Shared.UI.SideMenu).SetHome(true)\n\tpill:SetActive(true)\n" },
		{ "\tpill:SetActive(false)\n\tUIBus.MenuPanelVisible:Fire(false)\n", "\tpill:SetActive(false)\n\trequire(game.ReplicatedStorage.Shared.UI.SideMenu).SetHome(false)\n\tUIBus.MenuPanelVisible:Fire(false)\n" },
	},
	-- (a roll that comes up over HOME must not save "hidden" and leave the buttons away for good)
	[C.TrainerClient] = { { "\tmenuWasHidden = SideMenu.IsHidden()\n", "\tmenuWasHidden = SideMenu.AllHidden()\n" } },
	-- a window that may grow (maxHeight) measured itself while its screen was still off: Roblox then says 800x600, so on a phone it
	-- hung off the bottom (Arm Wrestling, Inventory). It asks the real screen.
	[UI.Kit] = {
		{ "\t\tlocal screenH = if root.AbsoluteSize.Y > 0 then root.AbsoluteSize.Y / s else Kit.Base.Y\n\t\tlocal room = (screenH - Kit.UnderTopbar(root) - 24) / Kit.PanelScale\n", [[
		local size = root.Size.Y
		local screenH = if size.Scale == 0 then size.Offset else Layout.Screen().Y / s
		local room = (screenH - Kit.UnderTopbar(root) - 24) / Kit.PanelScale
]] },
	},
	-- HOME: the boost pills and the NEXT CHALLENGE card stay away while it (or another full screen) is open
	[C.ActiveBoostsClient] = BOOSTS,
	[C.ActiveBoostsClient.Round2] = BOOSTS,
	[C.NextChallengeClient] = {
		{ "\tif not fromMenu and (player:GetAttribute(\"WindowOpen\") == true", "\tif UIBus.CoverOpen(playerGui) then return end\n\tif not fromMenu and (player:GetAttribute(\"WindowOpen\") == true" },
		{ "\ttask.delay(SHOW, hide)\n", "\ttask.spawn(function()\n\t\tlocal untilT = os.clock() + SHOW\n\t\twhile showing and os.clock() < untilT and not UIBus.CoverOpen(playerGui) do task.wait(0.1) end\n\t\tif UIBus.CoverOpen(playerGui) then gui.Enabled = false end -- (at once: it lay on HOME's tabs)\n\t\thide()\n\tend)\n" },
	},
	[UI.SideMenu] = OLD_HOME,
	[UI.SideMenu.Round2] = GLOW_MENU,
	[C.ChapterTipsClient] = {
		{ 'text = "New item! Tap ITEMS to see it."', 'text = "New item! Tap ITEMS to see it.", inside = "New item! Open MORE, then tap ITEMS."' },
		{ "\t\tSpotlight.Point(button, tip.word)\n", "\t\tSpotlight.Point(button, if button.Name == \"Menu\" then \"Open More\" else tip.word) -- (23 Dec: the arrow stood at More and said ITEMS)\n" },
		{ [[
			if tip.tile == "Genetics" then
				local tile = SideMenu.VisibleButton("Genetics")
				local target = tile or SideMenu.Button("Genetics")
				if target and target ~= button then
					button = target
					Spotlight.Point(button, if tile then "Tap Genetics" else "Open More")
				end
			end
]], [[
			local tile = SideMenu.VisibleButton(tip.tile)
			local target = tile or SideMenu.Button(tip.tile)
			if target and target ~= button then
				button = target
				Spotlight.Point(button, if not tile then "Open More" elseif tip.tile == "Genetics" then "Tap Genetics" else tip.word)
			end
]] },
		{ "Notify.Hint(TIPS[id].text, ", [[
local tipButton = TIPS[id].inside and SideMenu.Button(TIPS[id].tile)
				Notify.Hint(if tipButton and tipButton.Name == "Menu" then TIPS[id].inside else TIPS[id].text, ]] },
	},
	[C.GuideClient] = {
		-- (his box and Skip lay on More's tiles; patch 4 changed the end of this line, so only its start is matched)
		{ "\t\t\tlocal hide = onMachine or", "\t\t\tlocal hide = SideMenu.DrawerUp() or onMachine or" },
		-- (the arrow comes back after More or a window, once Dex has said his line)
		{ "\t\t\tif hide then pointAt(nil) end\n", "\t\t\tif hide then pointAt(nil) elseif running.pointing and Spotlight.Pointed() == nil then pointAt(tileButton(running.guide.tile)) end\n" },
		{ "\t\tif not onScreen(button) then finish(\"done\") return end\n\t\tpointAt(button)\n", "\t\tif not onScreen(button) then finish(\"done\") return end\n\t\trun.pointing = true\n\t\tpointAt(button)\n" },
		{ "\tif UIBus.MenuOpen or UIBus.GeneticsUp or onMachine then return false end\n", "\tif UIBus.MenuOpen or UIBus.GeneticsUp or onMachine or SideMenu.DrawerUp() then return false end\n" },
		{ "player.CharacterAdded:Connect(function() startedAt = os.clock() end)", [[
player.CharacterAdded:Connect(function() startedAt = os.clock() end)
-- (at once when More opens, not a second later)
SideMenu.Changed:Connect(function()
	if running and gui.Enabled and SideMenu.DrawerUp() then
		gui.Enabled = false
		skip.SetShown(false)
		pointAt(nil)
	end
end)]] },
	},
	[C.TourClient] = {
		{ "\tlocal rects = {}\n\tfor _, other in ipairs(run.screen:GetDescendants()) do\n", [[
	-- (23 Dec: his box lay on the trainer's picture and perks) a step can name an empty part of its window: the box sits in that
	-- part's bottom right corner, a little smaller if it has to be
	local over = run.spec and run.spec.over and find(run.screen, run.spec.over)
	if over and shown(over) then
		local x0, _, x1, y1 = rect(over, 0)
		local left = run.spec.side == "left" -- (EQUIP's arrow comes in from the right)
		if dialog.SetFit then dialog.SetFit(math.clamp((x1 - x0 - 84) / boxW, 0.72, 1)) end
		local fit = if dialog.Fit then dialog.Fit() else 1
		local spot = UDim2.new(0, if left then x0 + boxW * fit / 2 + 4 else x1 - boxW * fit / 2 - 4, 0, y1 - 4)
		if dialog.frame.Position ~= spot then dialog.frame.Position = spot end
		return
	end
	local rects = {}
	for _, other in ipairs(run.screen:GetDescendants()) do
]] },
	},
	[game.ReplicatedStorage.Shared.Config.Guides] = {
		{ '{ target = "Root.Group.Panel.Body.Trainers.Grid.Tile1", line', '{ target = "Root.Group.Panel.Body.Trainers.Grid.Tile1", over = "Root.Group.Panel.Body.Trainers.Grid", line' },
		{ '{ target = "Root.Group.Panel.Body.Trainers.Detail.Equip", word', '{ target = "Root.Group.Panel.Body.Trainers.Detail.Equip", over = "Root.Group.Panel.Body.Trainers.Grid", side = "left", word' },
	},
	[UI.GlowBody] = {
		{ "bar.card.number.Text = tostring(math.floor(v * 100 + 1e-4))", 'bar.card.number.Text = math.floor(v * 100 + 1e-4) .. "%"' },
		-- phone: your height under the title (it lay on your hair); the cards end above the green button
		{ 'new.height = Glow.Text(stage, "", 19, 0, 0, 90,', 'new.height = Glow.Text(stage, "", 16, 0, 0, 90,' },
		{ "local size = if ph then 26 else 34\n", "local size = if ph then 21 else 34\n" },
		{ "titleX, if ph then 13 else math.clamp", "titleX, if ph then 6 else math.clamp" },
		{ "UDim2.fromOffset(titleX + 128, 19)", "UDim2.fromOffset(titleX, 31)" },
		{ "if ph then 236 else 302, if ph then 98 else 166", "if ph then 236 else 302, if ph then 87 else 166" },
		{ "(if ph then 64 + i % 3 * 106 else", "(if ph then 59 + i % 3 * 90 else" },
		{ "local box = Vector2.new(pw, if ph then 70 else 130)", "local box = Vector2.new(pw, if ph then 62 else 130)" },
		{ 'number = Glow.Text(card, "0", 31, 12, 23, 90,', 'number = Glow.Text(card, "0", 31, 12, 20, 90,' }, -- (off the "Train next" tag)
		{ "Position = UDim2.fromOffset(12, 60), Size = UDim2.fromOffset(88, 18)", "Position = UDim2.fromOffset(12, 54), Size = UDim2.fromOffset(88, 16)" },
		{ 'Glow.Text(tag, "Train next", 12.5, 4, 1, 80,', 'Glow.Text(tag, "Train next", 11.5, 4, 0, 80,' },
	},
	[UI.GlowStore] = {
		{ "\t\t\tbox = math.min(92, h - 62)\n\t\t\tpx, py = w - 10 - box / 2, 5 + box / 2\n", "\t\t\t-- (23 Dec: the perk words were 7 px high) the name over the whole card, the words beside a smaller picture\n\t\t\tbox = 62\n\t\t\tpx, py = w - 8 - box / 2, h - 57 - box / 2\n" },
		{ "\t\t\tlocal top = if tag then 33 else 14\n\t\t\tGlow.Text(b, name, 17, pad, top, w - 116, { Name = \"Name\" })\n\t\t\tGlow.Text(b, line, 12.5, pad, top + 23, w - 120, { Name = \"Line\", TextColor3 = WARM, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(w - 120, 34) })\n",
			"\t\t\tlocal top = if tag then 31 else 8\n\t\t\tlocal lineW = w - pad - box - 16\n\t\t\tGlow.Text(b, name, 16, pad, top, if tag then lineW else w - 2 * pad, { Name = \"Name\" })\n\t\t\tGlow.Text(b, line, 13, pad, top + 21, lineW, { Name = \"Line\", TextColor3 = WARM, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(lineW, h - 56 - top - 21) })\n" },
	},
	[C.AdventClient] = CHRISTMAS,
	[C.AdventClient.Round2] = CHRISTMAS,
	[C.XmasPassClient] = {
		{ "\tlocal fitScale = New(\"UIScale\", { Name = \"PhoneFit\", Parent = panel })\n", "\tpanel.AnchorPoint, panel.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5) -- (23 Dec: it shrank towards its left corner)\n\tlocal fitScale = New(\"UIScale\", { Name = \"PhoneFit\", Parent = panel })\n" },
		{ "premWord:SetAttribute(\"KeepColor\", true)\n", "premWord:SetAttribute(\"KeepColor\", true)\npremWord.TextWrapped = false\npremWord.TextSize = 11 -- (23 Dec: \"PREMIU / M\")\npremWord:SetAttribute(\"AllowSmall\", true)\n" },
	},
}
local todo, out, problems = {}, {}, {}
for s, list in pairs(EDITS) do
	local src = s.Source
	for n, pair in ipairs(list) do
		local a, b = src:find(pair[1], 1, true)
		if not a or src:find(pair[1], b + 1, true) then table.insert(problems, s:GetFullName() .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		else src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then -- (StoryClient sits at Luau's 200-local limit: loadstring may refuse even the untouched script)
		if loadstring(s.Source) then table.insert(problems, s:GetFullName() .. " does not compile: " .. tostring(err))
		else table.insert(out, "NOTE refused with and without the patch: " .. s.Name) end
	end
	table.insert(todo, { s, src })
end
assert(#problems == 0, "nothing was changed:\n" .. table.concat(problems, "\n"))
for _, t in ipairs(todo) do t[1].Source = t[2] table.insert(out, t[1]:GetFullName()) end
return table.concat(out, "\n")
