-- 14. Small phone faults from onboarding's v4793 check. Run in Edit, once, on v4799 or later. All or nothing. No uploads. Old look and new.
--   a) "1 Rep515 LB", "0 RepsNEW PR": the gap was measured in screen pixels and placed in scaled units, so a wide weight ate it.
--   b) HOME's words were 5 to 7 px tall on a phone: there the camera comes closer, the words are bigger and there are fewer of them.
--   c) the new lifting screen (switched off): a plate half out of the row no longer shows half a word.
--   e) the new lifting screen on a phone with a notch: nothing cut off; + off LIFT!, the shout off Stop, the weight stays under a record banner.
--   d) the new lifting screen: while you pick, the view tips down until head and chest stand above the shelf; the BLIZZARD chip sits lower under the weight.
--   f) phone: the orange "you can afford" bar steps aside while the GYM BUDDY card is up.
local C = game.StarterPlayer.StarterPlayerScripts
local PATCH = {
	{ game.ReplicatedStorage.Shared.UI.MachineHud, {
		{ "local weightW = if weightLine and weightLine:IsA(\"TextLabel\") then weightLine.TextBounds.X else 0\n",
			"-- (24 Dec) TextBounds is in screen pixels, the offset below in the HUD's own units: without this a wide weight touched the reps\n\t\t\tlocal k = math.max(hud.readout.AbsoluteSize.X / 240, 0.01)\n\t\t\tlocal weightW = if weightLine and weightLine:IsA(\"TextLabel\") then math.ceil(weightLine.TextBounds.X / k) else 0\n" },
	} },
	{ game.ReplicatedStorage.Shared.UI.LiftSoul, {
		{ "local function buildFaces(parent, H: number)\n",
			"local function buildFaces(parent, H: number, up: number)\n" },
		{ "\t\tlocal b = New(\"TextButton\", { Name = \"Hard\" .. def.id, Text = \"\", AutoButtonColor = false, AnchorPoint = MID, Position = O(def.x, H - def.up), Size = O(120, 116) }, parent)\n",
			"\t\tlocal b = New(\"TextButton\", { Name = \"Hard\" .. def.id, Text = \"\", AutoButtonColor = false, AnchorPoint = MID, Position = O(def.x, H - def.up + (if def.up > 300 then up else 0)), Size = O(120, 116) }, parent)\n" },
		{ "local function buildShelf(parent, W: number, H: number)\n\tlocal shelf = New(\"Frame\", { Name = \"Shelf\", AnchorPoint = V(0.5, 0), Position = O(W / 2, H - 184), Size = O(640, 184) }, parent)\n\tlocal board = New(\"Frame\", { Name = \"Board\", Position = O(4, 140), Size = O(632, 30) }, shelf)\n",
			"local function buildShelf(parent, x: number, w: number, H: number)\n\tlocal shelf = New(\"Frame\", { Name = \"Shelf\", AnchorPoint = V(0.5, 0), Position = O(x, H - 184), Size = O(w, 184) }, parent)\n\tlocal board = New(\"Frame\", { Name = \"Board\", Position = O(4, 140), Size = O(w - 8, 30) }, shelf)\n" },
		{ "\tlocal scroll = New(\"ScrollingFrame\", { Name = \"Plates\", Position = O(6, 0), Size = O(628, 184), ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, ScrollBarImageTransparency = 1, CanvasSize = O(0, 0),\n",
			"\tlocal scroll = New(\"ScrollingFrame\", { Name = \"Plates\", Position = O(6, 0), Size = O(w - 12, 184), ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, ScrollBarImageTransparency = 1, CanvasSize = O(0, 0),\n" },
		{ "\treturn { frame = shelf, scroll = scroll, key = \"\", cards = {} :: { [string]: any } }\n",
			"\treturn { frame = shelf, scroll = scroll, wide = w - 12, key = \"\", cards = {} :: { [string]: any } }\n" },
		{ "\t\tshelf.scroll.CanvasPosition = V(math.clamp(lastOwned + 130 - 628, 0, math.max(0, x - 628)), 0)\n",
			"\t\tshelf.scroll.CanvasPosition = V(math.clamp(lastOwned + 130 - shelf.wide, 0, math.max(0, x - shelf.wide)), 0)\n" },
		{ "\tlocal counts = S.counts()\n",
			"\tlocal counts = S.counts()\n\tlocal from = shelf.scroll.AbsolutePosition.X\n\tlocal to = from + shelf.scroll.AbsoluteSize.X\n" },
		{ "\t\tlocal n = counts[id] or 0\n",
			"\t\tlocal n = counts[id] or 0\n\t\t-- (a plate half out of the row keeps its picture, not half a word: \"140K EXP  25\")\n\t\tlocal middle, half = card.button.AbsolutePosition.X + card.button.AbsoluteSize.X / 2, card.word.TextBounds.X / 2\n\t\tcard.word.Visible = middle - half >= from and middle + half <= to\n" },
		{ "---------------------------------------------------------------- the whole screen\n",
			"---------------------------------------------------------------- the whole screen\n-- how far the notch side(s) and the home bar reach in, in the pictures' px: my layer (the whole display) against MachineHud's (the safe area)\nfunction LiftSoul.SafeSides(all, safe, scale: number): (number, number, number)\n\tlocal a, b = all.AbsolutePosition, safe.AbsolutePosition\n\tlocal far, near = a + all.AbsoluteSize, b + safe.AbsoluteSize\n\treturn math.max(0, b.X - a.X) / scale, math.max(0, far.X - near.X) / scale, math.max(0, far.Y - near.Y) / scale\nend\n-- the free room along the bottom, between you (left) and LIFT! (right): the middle and the width of a piece that wants `wide`\nfunction LiftSoul.Room(W: number, L: number, R: number, wide: number): (number, number)\n\tlocal from, to = L + 262, W - R - 286\n\tlocal w = math.min(wide, to - from)\n\treturn math.max(from + w / 2, math.min(W / 2, to - w / 2)), w\nend\n-- where the big weight number ends, in screen px (the BLIZZARD chip stays under it)\nfunction LiftSoul.WeightEnd(): number?\n\treturn if LiftSoul.On() and ui and ui.root.Visible then gui.AbsolutePosition.Y + 84 * ui.k else nil\nend\n" },
		{ "\tlocal W, H = screen.size.X / k, screen.size.Y / k\n",
			"\t-- (the home bar: the bottom row comes up, all but the last 14 px of its reach)\n\tlocal up = math.max(0, screen.bottom / k - 14)\n\tlocal W, H = screen.size.X / k, screen.size.Y / k - up\n" },
		{ "\tui = { root = root, W = W, H = H }\n",
			"\tui = { root = root, W = W, H = H, R = R, k = k * screen.scale }\n" },
		{ "\tui.faces = buildFaces(ui.hard, H)\n\tui.shelf = buildShelf(ui.pick, W, H)\n",
			"\tui.faces = buildFaces(ui.hard, H, up)\n\tlocal shelfX, shelfW = LiftSoul.Room(W, L, R, 640)\n\tui.shelf = buildShelf(ui.pick, shelfX, shelfW, H)\n" },
		{ "\tui.steps = New(\"Frame\", { Name = \"Steps\", AnchorPoint = V(0.5, 1), Position = O(W / 2, H - 14), Size = O(560, 130) }, ui.pick)\n",
			"\tui.steps = New(\"Frame\", { Name = \"Steps\", AnchorPoint = V(0.5, 1), Position = O((LiftSoul.Room(W, L, R, 560)), H - 14), Size = O(560, 130) }, ui.pick)\n" },
		{ "\tlocal beat = New(\"Frame\", { Name = \"Beat\", AnchorPoint = V(0.5, 1), Position = O(W / 2, H - 8), Size = O(560, 130) }, ui.go)\n",
			"\tlocal beatX, beatW = LiftSoul.Room(W, L + 40, R, 560) -- (you are drawn bigger while you lift)\n\tlocal beat = New(\"Frame\", { Name = \"Beat\", AnchorPoint = V(0.5, 1), Position = O(beatX, H - 8), Size = O(560, 130) }, ui.go)\n\tNew(\"UIScale\", { Scale = beatW / 560 }, beat)\n" },
		{ "\tl.Position = if picking then O(ui.W / 2 + 270, 80) else O(ui.W / 2 + 390, 142)\n",
			"\t-- (under Stop, off the notch: \"NEW BEST\" ran under Stop)\n\tl.Position = O(math.min(ui.W / 2 + 390, ui.W - ui.R - 205), if picking then 150 else 142)\n" },
		{ "\tlocal key = table.concat({ math.floor(screen.size.X), math.floor(screen.size.Y), math.floor(screen.scale * 1000), math.floor(screen.left) }, \",\")\n",
			"\tscreen.left, screen.right, screen.bottom = LiftSoul.SafeSides(gui, hud.gui, screen.scale)\n\tlocal key = table.concat({ math.floor(screen.size.X), math.floor(screen.size.Y), math.floor(screen.scale * 1000), math.floor(screen.left), math.floor(screen.right), math.floor(screen.bottom) }, \",\")\n" },
		{ "\tui.top.Visible = not (banner and banner.Visible) and not (picking and not plates) and not player.PlayerGui:FindFirstChild(\"HeavyLift\")\n",
			"\tlocal covered = banner and banner.Visible and banner.AbsolutePosition.Y < gui.AbsolutePosition.Y + 104 * ui.k -- (on a phone it hangs lower: both show)\n\tui.top.Visible = not covered and not (picking and not plates) and not player.PlayerGui:FindFirstChild(\"HeavyLift\")\n" },
		{ "-- MachineHud.Build calls this last, before anyone keeps one of its functions\n",
			"-- MachineHud.Build calls this last, before anyone keeps one of its functions\n-- (24 Dec, coordinator: \"the shelf covers the lifter while picking\") while the picker is open the view tips down until the head\n-- and chest stand above the shelf; LIFT! eases it back. Put on after the camera scripts and taken off before them (as\n-- LiftFramingClient does), so Roblox's camera, LiftView and the zoom never see it. The aim is measured, so a clear view stays put.\nlocal AIM_MAX = math.rad(15)\nlocal AIM_WAIT = 1 -- seconds after you get on: LiftView's start view lands first (it waits up to 0.8 s for the body)\nlocal aim, satAt, aimed, plain = 0, 0, nil :: CFrame?, nil :: CFrame?\n-- how far to tip down (radians): points = world positions to keep above `limit` (0 = top of the view, 1 = bottom)\nfunction LiftSoul.Tip(cf: CFrame, tanV: number, points: { Vector3 }, limit: number): number\n\tlocal want, floor = 0, math.atan((2 * limit - 1) * tanV)\n\tfor _, point in ipairs(points) do\n\t\tlocal p = cf:PointToObjectSpace(point)\n\t\tif p.Z < -0.5 then want = math.max(want, math.atan(p.Y / p.Z) - floor) end\n\tend\n\treturn math.min(want, AIM_MAX)\nend\nlocal function aimOff()\n\tlocal camera = workspace.CurrentCamera\n\tif aimed and plain and camera and (camera.CFrame.Position - aimed.Position).Magnitude < 1e-3 and camera.CFrame.LookVector:Dot(aimed.LookVector) > 0.999999 then\n\t\tcamera.CFrame = plain\n\tend\n\taimed, plain = nil, nil\nend\n-- LiftView reads and turns the camera as you get on and off, at any moment between two frames: it always gets the real view\nlocal function guardStartView(view)\n\tfor _, name in ipairs({ \"Enter\", \"Leave\" }) do\n\t\tlocal real = view[name]\n\t\tview[name] = function(...)\n\t\t\taimOff()\n\t\t\taim = 0\n\t\t\treturn real(...)\n\t\tend\n\tend\nend\nlocal function aimOn(dt: number)\n\tlocal camera, character = workspace.CurrentCamera, player.Character\n\tif not camera or camera.CameraType ~= Enum.CameraType.Custom then aim = 0 return end\n\tlocal cf, want = camera.CFrame, 0\n\tif ui and character and os.clock() - satAt > AIM_WAIT and ui.root.Visible and ui.pick.Visible then\n\t\tlocal plates = ui.shelf.frame.Visible\n\t\tlocal item = if plates then ui.shelf.scroll else ui.steps\n\t\tlocal top = item.AbsolutePosition.Y + item.AbsoluteSize.Y * (if plates then 0.2 else 0) + game:GetService(\"GuiService\"):GetGuiInset().Y\n\t\tlocal points = {}\n\t\tfor _, name in ipairs({ \"Head\", \"UpperTorso\" }) do\n\t\t\tlocal part = character:FindFirstChild(name)\n\t\t\tif part and part:IsA(\"BasePart\") then table.insert(points, part.Position - Vector3.yAxis * part.Size.Y / 2) end -- (its lower edge: all of the chest)\n\t\tend\n\t\twant = LiftSoul.Tip(cf, math.tan(math.rad(camera.FieldOfView) / 2), points, math.clamp(top / math.max(camera.ViewportSize.Y, 1) - 0.03, 0.3, 1))\n\tend\n\taim += (want - aim) * math.min(1, 7 * dt)\n\tif aim < 0.002 then if want == 0 then aim = 0 end return end\n\tlocal look = cf.LookVector\n\tlocal flat = look * Vector3.new(1, 0, 1)\n\tif flat.Magnitude < 1e-3 then return end -- (straight down: nothing below it to look at)\n\tlocal pitch = math.max(math.atan2(look.Y, flat.Magnitude) - aim, -math.rad(86))\n\tplain = cf\n\taimed = CFrame.lookAt(cf.Position, cf.Position + flat.Unit * math.cos(pitch) + Vector3.yAxis * math.sin(pitch))\n\tcamera.CFrame = aimed\nend\n\n" },
		{ "\tgui = New(\"ScreenGui\", { Name = \"LiftSoul\", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 6, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild(\"PlayerGui\"))\n",
			"\tgui = New(\"ScreenGui\", { Name = \"LiftSoul\", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 6, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild(\"PlayerGui\"))\n\t-- (24 Dec, onboarding: \"on a phone with a notch its bottom and right are cut off\") IgnoreGuiInset alone means DeviceSafeInsets: a\n\t-- smaller layer that starts beside the notch and cuts. This one covers the whole display; safeSides() keeps things off the notch\n\tgui.ScreenInsets, gui.ClipToDeviceSafeArea = Enum.ScreenInsets.None, false\n" },
		{ "\t\tshown = on\n",
			"\t\tshown, satAt = on, os.clock()\n" },
		{ "\tRunService.RenderStepped:Connect(beat)\n",
			"\tRunService.RenderStepped:Connect(beat)\n\tguardStartView(require(Shared.LiftView))\n\tRunService:BindToRenderStep(\"LiftSoulAimOff\", Enum.RenderPriority.Camera.Value - 3, aimOff)\n\tRunService:BindToRenderStep(\"LiftSoulAim\", Enum.RenderPriority.Camera.Value + 3, aimOn)\n" },
	} },
	{ C.BlizzardClient, {
		{ "Kit.OnTopbar(function() chip.Position = UDim2.new(0.5, 0, 0, 10 + Kit.TopReservePx()) end)",
			"local chipShift = 0\n-- (24 Dec) while you lift on the new lifting screen (LiftSoul) the chip leaves air under the big weight number\nlocal function chipTop(): number\n\tlocal low = player:GetAttribute(\"LiftHud\") == true and require(ReplicatedStorage.Shared.UI.LiftSoul).WeightEnd()\n\tlocal k = math.max(chip.AbsoluteSize.Y / math.max(chip.Size.Y.Offset * chipScale.Scale, 1), 0.1)\n\treturn math.max(10 + Kit.TopReservePx(), if low then math.ceil((low + 6 - gui.AbsolutePosition.Y) / k) else 0)\nend\nlocal function placeChip() chip.Position = UDim2.new(0.5, chipShift, 0, chipTop()) end\nplayer:GetAttributeChangedSignal(\"LiftHud\"):Connect(function() task.delay(0.3, placeChip) end)\nKit.OnTopbar(placeChip)" },
		{ "\tchip.Position = UDim2.new(0.5, math.floor(shift), 0, 10 + Kit.TopReservePx())\n",
			"\tchipShift = math.floor(shift)\n\tplaceChip()\n" },
		{ "Kit.OnTopbar(function() mini.Position = UDim2.new(0.5, 0, 0, 10 + Kit.TopReservePx()) end)",
			"local function placeMini() mini.Position = UDim2.new(0.5, 0, 0, chipTop()) end\nplayer:GetAttributeChangedSignal(\"LiftHud\"):Connect(function() task.delay(0.3, placeMini) end)\nKit.OnTopbar(placeMini)" },
	} },
	{ C.PumpShopClient, {
		{ "\t\t\taffordButton.Visible = not (UIBus.TopBusy() or player",
			"\t\t\t-- (24 Dec: on a phone the GYM BUDDY card lay on it) it steps aside for that card too\n\t\t\tlocal buddy = Kit.TopLaneGuis.GymBuddyOffer and player.PlayerGui:FindFirstChild(\"GymBuddyOffer\")\n\t\t\taffordButton.Visible = not (UIBus.TopBusy() or (buddy and buddy.Enabled) or player" },
	} },
	{ C.HomeClient, {
		{ "local pill = TopBar.AddPill(", "local phone = false -- (24 Dec) set each time HOME opens: bigger and fewer words on a phone\nlocal pill = TopBar.AddPill(" },
		{ "\t\tLoadline.Text({ Name = \"Text\", Text = o.text, Position", "\t\tLoadline.Text({ Name = \"Text\", Text = o.text, Visible = not phone, Position" },
		{ "{ kind = \"primary\", width = 132, height = 42, textSize = 18 })", "{ kind = \"primary\", width = 132, height = 42, textSize = if phone then 24 else 18 })" },
		{ "\t\tnextText.Text = \"Next rank: \" .. nextRank.name .. \" at \" .. LiftRanks.Commas(nextRank.total) .. \" LB\"\n",
			"\t\tnextText.Text = if phone then nextRank.name .. \": \" .. LiftRanks.Commas(nextRank.total) .. \" LB\" else \"Next rank: \" .. nextRank.name .. \" at \" .. LiftRanks.Commas(nextRank.total) .. \" LB\"\n" },
		{ "\nlocal function refreshText()\n", [[

-- (24 Dec, first-ten-minutes check: "HOME's small words are very hard to read") a phone's own sizes; a PC gets its old ones back
local usual = {}
local function fitWords()
	phone = require(Shared.UI.MachineHud).LayoutMode() == "phone"
	local function set(obj, props)
		if not obj then return end
		usual[obj] = usual[obj] or {}
		for key, v in pairs(props) do
			if usual[obj][key] == nil then usual[obj][key] = (obj :: any)[key] end
			(obj :: any)[key] = if phone then v else usual[obj][key]
		end
	end
	local at, px = UDim2.fromOffset, UDim2.new
	set(rankText, { TextSize = 26 })
	set(rankArt, { Size = at(176, 176) })
	set(careerLines.Spurt, { Visible = false }) -- (the SPURT tile says it)
	set(careerLines.Height, { TextSize = 26, Position = at(44, 94), Size = at(320, 30) })
	set(careerLines.Total, { TextSize = 26, Position = at(44, 124), Size = at(320, 30) })
	set(nextText, { TextSize = 23, Position = at(44, 156), Size = at(330, 28) })
	set(liftButton:FindFirstChild("Label"), { TextSize = 24 })
	set(statsLink:FindFirstChild("Label"), { TextSize = 21 })
	for _, value in ipairs({ lvlValue, coinValue }) do
		set(value.Parent:FindFirstChild("Label"), { TextSize = 20, Position = at(10, 2), Size = px(1, -20, 0, 21) })
		set(value, { TextSize = 26, Position = at(10, 23), Size = px(1, -20, 0, 28) })
	end
	set(updates:FindFirstChild("Version"), { Visible = false })
	for i = 1, 3 do
		local well = updates:FindFirstChild("Note" .. i)
		if well then
			set(well, { Visible = i < 3, Position = at(16, 54 + (i - 1) * 68), Size = px(1, -32, 0, 62) })
			set(well:FindFirstChild("Tag"), { TextSize = 21 })
			set(well:FindFirstChild("Line"), { TextSize = 25, TextWrapped = true, Position = at(92, 0), Size = px(1, -100, 1, 0) })
		end
	end
	set(codes:FindFirstChild("Line1"), { TextSize = 25, Text = "Like the game for codes", Position = at(20, 52), Size = px(1, -32, 0, 32) })
	set(codes:FindFirstChild("Line2"), { TextSize = 25, Text = "Join group: free Coach Lou", Position = at(20, 86), Size = px(1, -32, 0, 32) })
	set(codesButton:FindFirstChild("Label"), { TextSize = 24 })
end

local function refreshText()
]] },
		{ "\tUIBus.PanelOpened(\"Home\")\n", "\tUIBus.PanelOpened(\"Home\")\n\tfitWords()\n" },
		{ "\t\t\t\tlocal la = base + r * s * (boardW * 0.36) + up * (0.7 * k)\n", "\t\t\t\tlocal la = base + r * s * (boardW * (if phone then 0.45 else 0.36)) + up * ((if phone then 0.4 else 0.7) * k)\n" },
		{ "\tlocal fov = 50\n", "\tlocal fov = if phone then 36 else 50\n" },
	} },
}
assert(game.PlaceId == 80031260599632, "wrong place")
local out = {}
for _, item in ipairs(PATCH) do
	local s, src = item[1], item[1].Source
	for n, pair in ipairs(item[2]) do
		local a, b = src:find(pair[1], 1, true)
		assert(a and not src:find(pair[1], b + 1, true), "nothing was changed: " .. s:GetFullName() .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1)
	end
	assert(loadstring(src))
	table.insert(out, { s, src })
end
if DRY then return "fits, compiles: " .. #out .. " scripts" end
for _, item in ipairs(out) do item[1].Source = item[2] end
return #out .. " scripts"
