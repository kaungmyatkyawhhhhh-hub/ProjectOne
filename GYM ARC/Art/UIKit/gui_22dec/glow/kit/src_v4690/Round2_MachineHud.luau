-- MachineHud: the look of the HUD while on a machine (owner's final kit "BLACK + GOLD", mockup gym_arc_ui_final/02_lifting;
-- owner's mobile fixes, 14 Oct). MachineClient owns all the logic; this only builds the widgets (mockup px inside a
-- Kit.Root) and returns them. Nothing sits in the middle of the screen:
--   right:         the WEIGHT CARD a bit above the middle of the screen (owner, 14 Oct: centre at 40% of the height,
--                  16 px from the right safe edge): the machine name + its muscle group in a red tag, - / "45 LB" / + (both
--                  steps always there, greyed when they can't go further), then "Tier 1 / 12" on the left and the BEST
--                  WEIGHT button on the right on one line (a real gold button with an up-arrow icon; "AT BEST" with a check,
--                  flat and dark, when you're on it). When the weight needs a higher level, that requirement gets its own
--                  line and the Tier / BEST WEIGHT line moves under it. AUTO TRAIN under the card (only while Auto Lift is on
--                  sale). The card, PUMP and REP never overlap (10 px apart): on short screens the card shrinks to 0.9 and,
--                  only if it still doesn't fit, moves up just enough.
--   right, bottom: the red REP CTA ("REP x9", 150x46) with the PUMP panel right above it (same width; full = it glows and
--                  says "TAP TO PUMP!", a tap or Space starts PUMPED x2 and the bar drains with the seconds left).
--                  ONE fixed spot (owner, 14 Oct: it must never move during play): on touch screens directly above
--                  Roblox's jump button (12 px gap, right edges lined up), worked out once from TouchGui's JumpButton
--                  (its size and place are there even while Roblox hides it on a seat) and again only when the screen
--                  size changes; on a PC / console the bottom right corner.
--                  Phone or PC (owner, 15 Oct: a phone with no jump button got the PC layout): MachineHud.LayoutMode() =
--                  "phone" when the screen's short side is under PhoneShortSide points (whatever the input), else from
--                  UserInputService.PreferredInput (Touch = phone) or, without it, TouchEnabled and not KeyboardEnabled.
--                  Re-checked live (PreferredInput / LastInputType changes). A phone without a visible jump button uses a
--                  fixed bottom-right spot (TouchLift) instead of the PC corner. The F9 console says which layout and why.
--   left, bottom:  a quiet "x STOP" button (on touch screens above the thumbstick)
--   bottom center: the slim STAMINA bar (Shared/UI/HudBottom)
--   top center:    NEW PERSONAL RECORD! (gold) + "315 LB Bench Press"
-- (No floating text while lifting: coach lines aren't shown; first-time tips go to the top band, Notify.Hint.)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Theme = require(script.Parent.Parent.Theme)
local Kit = require(script.Parent.Parent.Kit)
local Pieces = require(script.Parent.Parent.Pieces)
local Layout = require(script.Parent.Parent.Layout) -- (12 Nov: size reactions write in the one per-frame layout step)
local UIConfig = require(script.Parent.Parent.Parent:WaitForChild("Config"):WaitForChild("UI"))

local New, Colors = Theme.New, Theme.Colors

local MachineHud = {}

MachineHud.Compact = true -- (23 Nov) see fitNow: no EXP numbers line / Tier line unless they're needed
MachineHud.PanelSize = Vector2.new(184, 106) -- the weight card: ONE fixed size (5 Dec card rework, owner: "keeps moving and changing in sizes")
MachineHud.RecordRoom = 36 -- (5 Dec) the RECORD LIFT button's height above the card (MaxOutClient; slot attribute "RecordRoom" = on)
MachineHud.MinPanelScale = 0.9 -- (12 Nov) the card is never drawn smaller than this (its 12 px lines stay ~11 px)
MachineHud.PanelCenterY = 0.40 -- the card's centre, as a share of the screen height (owner, 14 Oct)
MachineHud.PanelRight = 16     -- px from the right safe edge
MachineHud.BadgeRoom = 20     -- (9 Dec, MOCK C) the PUMP badge's line right above REP
MachineHud.Gap = 8             -- between the card, AUTO TRAIN, PUMP and REP (owner, 23 Oct: one ~8 px gap)
MachineHud.StackCorner = 12    -- (owner, 23 Oct) the four in the stack share one corner radius
MachineHud.AutoHeight = 37     -- AUTO TRAIN's height on screen
MachineHud.AutoHeightPhone = 44 -- (18 Dec, owner: "screen is so packed" pass) phone tap targets >= 44 px after the HUD scale
MachineHud.BoostHeight = 34 -- (9 Dec) the lift boost slab above PUMP
MachineHud.StopWidth = 84 -- (10 Dec) the phone STOP at the right end of AUTO TRAIN's row
MachineHud.AutoHeightLocked = 40 -- (7 Dec, payer-conversion) the locked AUTO REP pass button: what it does + its price
MachineHud.NeedsLine = 16
MachineHud.PanelTop = 52 -- (set from Kit.UnderTopbar: just under Roblox's top bar)
MachineHud.Edge = 12
MachineHud.PhoneLiftCardSize = Vector2.new(236, 82)
MachineHud.LiftCardSize = Vector2.new(250, 87)
MachineHud.ReadoutH = 34 -- (10 Dec) "0 Reps" over "85 LB"; (18 Dec, owner: "screen is so packed") one line: "0 Reps  85 LB"
MachineHud.HiddenOffset = UDim2.fromOffset(0, 260) -- the bottom widgets wait below the screen edge
MachineHud.PanelHidden = UDim2.fromOffset(-260, 0)  -- the weight card waits past the right edge
MachineHud.RepSize = Vector2.new(150, 46)
MachineHud.PumpSize = Vector2.new(150, 40)
MachineHud.Corner = 12   -- gap to the screen edges (PC)
MachineHud.TouchLift = 150 -- touch screen before Roblox has made its jump button / thumbstick: this far up from the bottom
MachineHud.TouchRepBottom = 24 -- (5 Dec) REP's bottom on a touch screen before the jump button is known (it is hidden on machines)
MachineHud.TouchGap = 12   -- REP above the jump button, STOP above the thumbstick
MachineHud.BarHeight = 46
MachineHud.PhoneShortSide = 500 -- points: a screen whose short side is under this is always the phone layout
MachineHud.PlateWidth = 6

local function frame(props, children)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	return New("Frame", props, children)
end

-- a quiet square step button with a line icon (- / +)
local function stepButton(name, icon, props)
	props.Name = name
	props.Size = UDim2.fromOffset(34, 34)
	local button = Theme.Button("Quiet", props, {})
	Pieces.Icon(icon, Colors.Text, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.44), Size = UDim2.fromOffset(26, 26), Parent = button }) -- (3 Dec, owner: "- and + ... almost invisible": 16 -> 26)
		:SetAttribute("KeepColor", true)
	return button
end

-- "phone" or "pc", and why (the rule above)
-- (Studio-only test switches on Workspace: TestPhoneSize (Vector2) = that screen size; TestInput = "Touch",
-- "TouchKeyboard" or "KeyboardAndMouse" = that input; TestNoJump = true acts as if Roblox's jump button were hidden)
local IS_STUDIO = game:GetService("RunService"):IsStudio()
local function testSwitch(name)
	return if IS_STUDIO then workspace:GetAttribute(name) else nil
end

function MachineHud.LayoutMode(): (string, string)
	local camera = workspace.CurrentCamera
	local viewport = if camera then require(script.Parent.Parent.Layout).Screen() else Vector2.new(1280, 720)
	local testSize = testSwitch("TestPhoneSize")
	if typeof(testSize) == "Vector2" then viewport = testSize end
	local short = math.min(viewport.X, viewport.Y)
	if short > 1 and short < MachineHud.PhoneShortSide then
		return "phone", string.format("small screen (%dx%d)", viewport.X, viewport.Y)
	end
	local testInput = testSwitch("TestInput")
	if testInput == "Touch" then return "phone", "PreferredInput = Touch (test)" end
	if testInput == "TouchKeyboard" then return "pc", "PreferredInput = KeyboardAndMouse, touch + keyboard (test)" end
	if testInput == "KeyboardAndMouse" then return "pc", "PreferredInput = KeyboardAndMouse (test)" end
	local ok, preferred = pcall(function() return (UserInputService :: any).PreferredInput end)
	if ok and typeof(preferred) == "EnumItem" then
		if preferred.Name == "Touch" then return "phone", "PreferredInput = Touch" end
		return "pc", "PreferredInput = " .. preferred.Name
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then return "phone", "touch, no keyboard" end
	return "pc", if UserInputService.TouchEnabled then "touch + keyboard" else "no touch"
end

-- Roblox's touch controls (nil on a PC / console): the jump button and the thumbstick's resting place. Their size and
-- place are read even while Roblox hides them (on a seat), so the answer never changes during play.
local function touchControls(playerGui)
	if testSwitch("TestNoJump") == true then return nil, nil end
	local touchGui = playerGui:FindFirstChild("TouchGui")
	local controls = touchGui and touchGui:FindFirstChild("TouchControlFrame")
	if not controls then return nil, nil end
	local jump = controls:FindFirstChild("JumpButton")
	local stick = nil
	for _, name in ipairs({ "ThumbstickStart", "ThumbstickFrame" }) do
		local found = controls:FindFirstChild(name, true)
		if found and found:IsA("GuiObject") and found.AbsoluteSize.X > 0 then
			stick = found
			break
		end
	end
	return (jump and jump:IsA("GuiObject") and jump.AbsoluteSize.X > 0) and jump or nil, stick
end

function MachineHud.Build()
	local hud = {}
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = Theme.ScreenGui({ Name = "MachineHud", Enabled = false, DisplayOrder = 5, Parent = playerGui })
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	hud.gui = gui
	local root = Kit.Root(gui)
	hud.root = root

	-- the bottom widgets slide up when you get on (MachineClient tweens `stack`)
	local stack = frame({ Name = "Group", Size = UDim2.fromScale(1, 1), Position = MachineHud.HiddenOffset, Parent = root })
	hud.stack = stack

	------------------------------------------------------------ the weight card (right, top)
	local size = MachineHud.PanelSize
	local edge = MachineHud.Edge
	local panelSlot = frame({ Name = "PanelSlot", Size = UDim2.fromScale(1, 1), Position = MachineHud.PanelHidden, Parent = root })
	hud.panelSlot = panelSlot
	-- (owner, 23 Oct) the card is drawn at PanelSize and scaled to REP's width (placePanel), its top-right corner on the
	-- stack's right edge, so the card, AUTO TRAIN, PUMP and REP are one width with the same edges
	local panel = Theme.Panel({ Name = "Panel", Piece = "hud_box", Clickable = true, -- (taps on it don't lift)
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -MachineHud.PanelRight, 0, 60), Size = UDim2.fromOffset(size.X, size.Y),
		Parent = panelSlot })
	local panelScale = New("UIScale", { Name = "Fit", Parent = panel })
	hud.panel = panel
	-- the machine name and its muscle group (a red tag)
	hud.titleLabel = Kit.Text({ Name = "MachineName", Text = "", Font = "Title", TextSize = 14, Upper = true, Position = UDim2.fromOffset(10, 6),
		Size = UDim2.new(1, -80, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = panel })
	hud.groupTag = Kit.Tag("Chest", Colors.Red, { Name = "Group", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.fromOffset(0, 17),
		Parent = panel })
	-- (9 Dec, MOCK C, owner: "we should remove some too") no muscle tag on the card while lifting: the machine's name says it
	hud.groupTag.Visible = false
	hud.groupTag:GetPropertyChangedSignal("Visible"):Connect(function() if hud.groupTag.Visible then hud.groupTag.Visible = false end end)
	-- (5 Dec founder 30-min run: "OVERHEAD PRE" was cut by the SHOULDERS tag) the name ends where the tag starts and its
	-- size steps down (14 -> 9) until it fits on one line
	do
		local TextService = game:GetService("TextService")
		local label = hud.titleLabel
		local busy = false
		local function fitTitle()
			if busy then return end
			busy = true
			task.defer(function()
				-- on-screen room from the name's left edge to the tag's left edge, back in the panel's own units
				local k = panel.AbsoluteSize.X / math.max(panel.Size.X.Offset, 1)
				if k > 0 then
					local room = math.max((hud.groupTag.AbsolutePosition.X - label.AbsolutePosition.X) / k - 8, 40)
					label.Size = UDim2.new(0, room, 0, 20)
					local size = 14
					local params = Instance.new("GetTextBoundsParams")
					params.Text, params.Font, params.Width = label.Text, label.FontFace, 10000
					while size > 9 do
						params.Size = size
						local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
						if not ok or bounds.X <= room then break end
						size -= 1
					end
					label.TextSize = size
				end
				busy = false
			end)
		end
		label:GetPropertyChangedSignal("Text"):Connect(fitTitle)
		hud.groupTag:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitTitle)
		hud.groupTag:GetPropertyChangedSignal("AbsolutePosition"):Connect(fitTitle)
		panelScale:GetPropertyChangedSignal("Scale"):Connect(fitTitle)
		fitTitle()
	end
	-- - / the weight / +
	hud.minusButton = stepButton("Minus", "minus", { Position = UDim2.fromOffset(10, 28), Parent = panel })
	hud.plusButton = stepButton("Plus", "plus", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 28), Parent = panel })
	local weightRow = frame({ Name = "WeightRow", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 27), Size = UDim2.fromOffset(0, 36),
		AutomaticSize = Enum.AutomaticSize.X, Parent = panel }, {
		Theme.List(Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom),
	})
	hud.weightNumber = Kit.Text({ Name = "Weight", LayoutOrder = 1, Text = "0", Font = "Number", TextSize = 32,
		Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, Parent = weightRow })
	hud.weightUnit = Kit.Text({ Name = "Unit", LayoutOrder = 2, Text = "LB", Font = "Number", TextSize = 12, TextColor3 = Colors.Muted,
		Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Parent = weightRow })
	-- line 1: "Tier 1 / 12" left, BEST WEIGHT right; while a requirement shows it takes line 1 (full width) and BEST
	-- WEIGHT drops to line 2
	-- the bottom line: "Tier 1 / 12" left and BEST WEIGHT right, both centred on the same line (rowY = the line's centre)
	local rowY = 75
	local needsY = 64
	hud.tierTag = frame({ Name = "Tier", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(10, rowY), Size = UDim2.new(1, -112, 0, 16), Parent = panel })
	Kit.Text({ Name = "Text", Text = "", Font = "Body", TextSize = 12, TextColor3 = Colors.Muted, Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = hud.tierTag })
	hud.needsLabel = Kit.Text({ Name = "Needs", Text = "", Font = "Body", TextSize = 12, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(10, needsY), Size = UDim2.new(1, -20, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = false, Parent = panel })
	-- BEST WEIGHT (the heaviest weight the level allows): a real gold button (no ring: not the screen's main CTA) with an
	-- up-arrow icon. `hud.maxButton` is its tap area, 44 px tall (bigger than the 26 px button inside it), a sibling of +
	-- (MachineClient finds it as "Max"); the gold button itself doesn't take input, so every tap lands on the tap area.
	hud.maxButton = New("TextButton", { Name = "Max", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0, rowY), Size = UDim2.fromOffset(104, 44), Parent = panel })
	hud.maxVisual = Kit.Button("Green", "Load best", { Name = "Visual", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Parent = hud.maxButton }, { width = 100, height = 26, textSize = 11, icon = "arrow-big-up", iconColor = Colors.Ink })
	hud.maxVisual.Interactable = false
	-- (5 Dec card rework) a slimmer LOAD BEST on the card's last row (under the goal bar), the tap area stays 104 x 30
	hud.maxVisual.Size = UDim2.fromOffset(100, 20)
	hud.maxButton.Size = UDim2.fromOffset(104, 30)
	Theme.BindPress(hud.maxButton)
	-- AT BEST: flat and dark, muted text, a check; it can't be pressed
	function hud.setAtBest(atBest: boolean)
		local icon = hud.maxVisual:FindFirstChild("Icon")
		Kit.SetButton(hud.maxVisual, atBest and "Disabled" or "Green", atBest and "At best" or "Load best")
		if icon then
			icon.Image = UIConfig.Icons[atBest and "check" or "arrow-big-up"]
			icon.ImageColor3 = atBest and Colors.Faint or Colors.Ink
		end
		hud.maxButton:SetAttribute("AtBest", atBest) -- (MachineClient ignores the tap; it still takes it, so it never lifts)
	end
	------------------------------------------------------------ (4 Nov, owner: "SHOW THE NEXT WEIGHT")
	-- At your best weight: "NEXT: 1525 LB", a thin gold bar (the main muscle's EXP now / needed) and the EXP line
	-- "Mid Chest 1.42B / 1.51B EXP" (or, gold and tappable, "Needs RUBY PLATES · Plate Forge"). AT BEST is gone (the
	-- NEXT line says it). The tier line ("GOLD PLATES 3/13") shrinks to fit, never cut off, with the PLATE LADDER beside
	-- it: 6 plates in the tier colours (owned = lit, the tier you're on = outlined, not owned = a dim silhouette); a tap
	-- opens the Plate Forge. + gets a small lock while the next weight is locked, and glows when a heavier one unlocks.
	hud.nextLabel = Kit.Text({ Name = "Next", Text = "", Font = "Title", TextSize = 12, TextColor3 = Colors.Gold, Position = UDim2.fromOffset(10, 64),
		Size = UDim2.new(1, -20, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, Visible = false, Parent = panel })
	hud.nextLabel.TextScaled = true
	New("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 9, Parent = hud.nextLabel })
	local nextBar, setNextBar = Kit.Bar(Colors.Gold, { Name = "NextBar", Position = UDim2.fromOffset(10, 80), Size = UDim2.new(1, -20, 0, 5), Visible = false, Parent = panel })
	hud.nextBar, hud.setNextBar = nextBar, setNextBar
	-- (a long line wraps onto 2 lines, same size, never shrunk or cut: the card grows by a line)
	hud.expLabel = Kit.Text({ Name = "ExpLine", Text = "", Font = "Body", TextSize = 12, TextColor3 = Colors.Muted, Position = UDim2.fromOffset(10, 88),
		Size = UDim2.new(1, -20, 0, 28), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
		Visible = false, Parent = panel })
	hud.needsLabel.AnchorPoint = Vector2.new(0, 0)
	hud.needsLabel.TextTruncate = Enum.TextTruncate.None
	hud.needsLabel.TextWrapped = true
	hud.needsLabel.TextYAlignment = Enum.TextYAlignment.Top
	hud.needsLabel.Size = UDim2.new(1, -20, 0, 28)
	local function lines(label: TextLabel): number
		return if label.Text ~= "" and label.TextBounds.Y > label.TextSize * 1.5 then 2 else 1
	end
	-- (the EXP line's tap area: only while it says "Needs ... PLATES")
	hud.forgeTap = New("TextButton", { Name = "ForgeTap", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Visible = false,
		Position = UDim2.fromOffset(4, 84), Size = UDim2.new(1, -8, 0, 22), ZIndex = 4, Parent = panel })
	-- (the tier line wraps onto a 2nd line when it doesn't fit beside the ladder: never shrunk to unreadable, never "...")
	local tierText = hud.tierTag:FindFirstChild("Text") :: TextLabel
	-- (5 Dec card rework) the zone word ("GOOD WEIGHT" / "HEAVY"): one line in a fixed box, it shrinks to fit (PlateRack's
	-- TextSize writes are ignored under TextScaled)
	tierText.TextTruncate = Enum.TextTruncate.AtEnd
	tierText.TextWrapped = false
	tierText.TextScaled = true
	New("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 9, Parent = tierText })
	-- (the old "GOOD WEIGHT · MAX 45": "MAX 45" read like MAX OUT and like the weight; the card's goal line says what's next)
	tierText:GetPropertyChangedSignal("Text"):Connect(function()
		local short = string.gsub(tierText.Text, "%s*·%s*MAX%s+[%d,%.]+.*$", "")
		if short ~= tierText.Text then tierText.Text = short end
	end)
	-- the PLATE LADDER: 6 small plates, Bronze -> Diamond
	local ladderW = 6 * 9 + 5 * 2
	hud.ladder = New("TextButton", { Name = "PlateLadder", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0, rowY), Size = UDim2.fromOffset(ladderW, 16), Visible = false, ZIndex = 3, Parent = panel }, {
		Theme.List(Enum.FillDirection.Horizontal, 2, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
	})
	hud.ladderDots = {}
	for i = 1, 6 do
		local dot = New("Frame", { Name = "Plate" .. i, LayoutOrder = i, Size = UDim2.fromOffset(9, 9), BackgroundColor3 = Colors.Muted, BorderSizePixel = 0,
			ZIndex = 3, Parent = hud.ladder }, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", { Name = "Ring", Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		-- (the hub: a plate, not a dot)
		New("Frame", { Name = "Hub", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(3, 3),
			BackgroundColor3 = Color3.fromRGB(22, 22, 25), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 4, Parent = dot }, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		hud.ladderDots[i] = dot
	end
	-- colors: { [1..6] = Color3 }, owned = tiers owned, current = the tier of the weight shown (0 = standard)
	function hud.setLadder(show: boolean, colors, owned: number, current: number)
		show = false -- (5 Dec card rework: the 6-plate tier ladder is the old system; the goal line says what plates you need)
		-- (23 Nov, owner: too much UI) a row of 6 empty plates means nothing to a new player: not in the tutorial
		if show and MachineHud.Compact and (owned or 0) == 0 then
			local ok, UIBus = pcall(require, script.Parent.Parent.UIBus)
			if ok and (UIBus.InTutorial() or (UIBus.InTutorialChapter and UIBus.InTutorialChapter())) then show = false end
		end
		hud.ladder.Visible = show
		if not show then return end
		for i, dot in ipairs(hud.ladderDots) do
			local lit = i <= owned
			dot.BackgroundColor3 = if lit then colors[i] else Color3.fromRGB(70, 72, 80)
			dot.BackgroundTransparency = if lit then 0 else 0.45
			local ring = dot:FindFirstChild("Ring") :: UIStroke
			ring.Transparency = if i == current then 0 else 1
			ring.Color = if lit then Color3.new(1, 1, 1) else colors[i]
			dot.Size = if i == current then UDim2.fromOffset(10, 10) else UDim2.fromOffset(9, 9)
		end
	end
	-- the small lock badge on +'s corner (the next weight is locked): a dark round chip with a thin outline and a lock
	hud.plusLock = New("Frame", { Name = "Lock", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(15, 15),
		BackgroundColor3 = Color3.fromRGB(17, 17, 19), ZIndex = 6, Visible = false, Parent = hud.plusButton }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = Colors.Outline, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	Pieces.Icon("lock", Colors.Text, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(9, 9), ZIndex = 7, Parent = hud.plusLock }):SetAttribute("KeepColor", true)
	-- + glows and pulses a few seconds (a heavier weight just unlocked)
	local plusToken = 0
	function hud.pulsePlus(seconds: number)
		plusToken += 1
		local token = plusToken
		local reduced = MachineHud.LayoutMode() == "phone" or (Theme.ReducedMotion and Theme.ReducedMotion())
		-- (5 Dec) machines with plates have no +: PLATES glows instead
		local target = if hud.plusButton.Visible or not hud.rackOpen then hud.plusButton else hud.rackOpen
		local pop = Theme.ButtonScale(target).pulse
		task.spawn(function()
			local t0 = os.clock()
			while token == plusToken and os.clock() - t0 < seconds do
				local wave = 0.5 + 0.5 * math.sin((os.clock() - t0) * 7)
				Theme.SetGlow(target, Colors.Gold, 0.15 + 0.5 * wave, 10)
				if not reduced then pop.Value = 1 + 0.08 * wave end
				task.wait()
			end
			if token == plusToken then
				Theme.SetGlow(target, nil, nil, 10)
				pop.Value = 1
			end
		end)
	end
	function hud.stopPlus()
		plusToken += 1
		for _, b in ipairs({ hud.plusButton, hud.rackOpen }) do
			if b then
				Theme.SetGlow(b, nil, nil, 10)
				Theme.ButtonScale(b).pulse.Value = 1
			end
		end
	end

	------------------------------------------------------------ (4 Dec, owner) THE ZONE + the PLATES button
	-- No new row (a phone's card has no room): the tier line says the zone, "GOOD WEIGHT · MAX 627 LB" in green / orange /
	-- red (hud.zoneLabel = the tier line's words), and PLATES (the kit's quiet button) takes the plate ladder's place on its
	-- right: it opens the plate rack (Shared/UI/PlateRack: plate cards with - count +, the forged tiers, LOAD BEST, CLEAR)
	-- beside REP / PUMP, which folds back when you lift.
	hud.rackRow = frame({ Name = "PlateRackRow", Visible = false, Parent = panel }) -- (kept for old callers: never shown)
	-- (a square icon button, like - / +: the tier line keeps its room for the zone on one line)
	-- (22 Dec, GUI redo round 2) the whole weight plate bottom-right ("315 LB | CHANGE", hud.readout below) is this one button
	hud.rackOpen = New("TextButton", { Name = "PlatesOpen", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
		Visible = false, ZIndex = 5, Size = UDim2.fromOffset(200, 50), Parent = stack })
	hud.rackLabel = Kit.Title({ Name = "Text", Text = "Change", TextSize = 16, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -13, 0.5, -1), Size = UDim2.fromOffset(84, 24), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, Parent = hud.rackOpen })
	hud.rackLabel:SetAttribute("KeepColor", true)
	require(script.Parent.Parent.GlowHud).Word(hud.rackLabel, 17)
	require(script.Parent.Parent.GlowHud).Plate(New("Frame", { Name = "Ember", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 98, 1, -12), ZIndex = 5, Parent = hud.rackOpen }), true, "ember")
	Theme.BindPress(hud.rackOpen)
	hud.zoneLabel = tierText
	-- the card's rows, top down from under the weight: [needs] [NEXT + bar + EXP line] [tier + ladder] [BEST WEIGHT]
	-- (BEST WEIGHT shares the tier line when there's no ladder, as before)
	local mode = { needs = false, next = false, best = true, ladder = false }
	-- (10 Nov: a busy guard + one deferred refit stopped fitNeeds re-running itself, but the TextBounds event still
	-- re-entered. 12 Nov, the root fix: the TextBounds / Visible listeners only mark the card dirty; fitNow measures and
	-- writes in the one per-frame layout step (Layout.lua), and only values that really changed are written.)
	-- (5 Dec card rework, owner: "the plate menu keeps moving and changing in sizes ... how is a kid gonna understand")
	-- FIVE FIXED ROWS, the card never changes size: [name + group] [- / 45 LB / + or PLATES] [the goal: "Train CHEST to
	-- lift 65 LB"] [its bar] [the zone word left, LOAD BEST right (only when you're off your best)]. Text shrinks inside
	-- its box; a row with nothing to say stays empty. The old needs line, EXP line and plate ladder are never shown.
	local GOAL_Y, BAR_Y, ZONE_Y = 63, 81, 96
	local function fitNow()
		Layout.Set(hud.needsLabel, "Visible", false)
		Layout.Set(hud.expLabel, "Visible", false)
		Layout.Set(hud.nextLabel, "Visible", false) -- (9 Dec, MOCK C: the multiplier line has this row)
		Layout.Set(hud.nextLabel, "Position", UDim2.fromOffset(10, GOAL_Y))
		Layout.Set(hud.nextLabel, "Size", UDim2.new(1, -20, 0, 16))
		Layout.Set(hud.nextBar, "Visible", false)
		Layout.Set(hud.nextBar, "Position", UDim2.fromOffset(10, BAR_Y))
		Layout.Set(hud.forgeTap, "Position", UDim2.fromOffset(4, GOAL_Y - 4))
		Layout.Set(hud.forgeTap, "Size", UDim2.new(1, -8, 0, 30))
		Layout.Set(hud.forgeTap, "Visible", false)
		-- (owner, 6 Dec phone screenshot: "these look messy on phone") on a phone the card is ~65% size, so the last row
		-- holds ONE thing: a full-width LOAD BEST while a heavier weight is ready, else the zone word on the whole line
		-- (it was "GOOD..." squeezed beside a tiny LOAD BEST). PC keeps both side by side.
		local phone = MachineHud.LayoutMode() == "phone"
		local solo = phone and mode.best
		Layout.Set(hud.tierTag, "Visible", not solo)
		Layout.Set(hud.tierTag, "Position", UDim2.fromOffset(10, ZONE_Y))
		Layout.Set(hud.tierTag, "Size", if mode.best then UDim2.new(1, -124, 0, 14) else UDim2.new(1, -20, 0, 16))
		-- (solo: the tap area spans the card from 6 px in on each side; the button sits between the bar and the card's edge)
		Layout.Set(hud.maxButton, "Position", UDim2.new(1, -6, 0, ZONE_Y))
		Layout.Set(hud.maxButton, "Size", if solo then UDim2.fromOffset(size.X - 12, 30) else UDim2.fromOffset(104, 30))
		Layout.Set(hud.maxVisual, "Size", if solo then UDim2.fromOffset(size.X - 20, 18) else UDim2.fromOffset(100, 20))
		local maxText = hud.maxVisual:FindFirstChild("Label")
		if maxText then Layout.Set(maxText, "TextSize", if solo then 16 else 13) end
		Layout.Set(hud.maxButton, "Visible", false) -- (10 Dec: LOAD BEST is in the plate list; it reads this attribute)
		if hud.maxButton:GetAttribute("Want") ~= mode.best then hud.maxButton:SetAttribute("Want", mode.best) end
		Layout.Set(panel, "Size", UDim2.fromOffset(size.X, size.Y))
	end
	local function fitNeeds() Layout.Dirty(fitNow) end
	hud.needsLabel:GetPropertyChangedSignal("Visible"):Connect(fitNeeds)
	hud.rackOpen:GetPropertyChangedSignal("Visible"):Connect(fitNeeds)
	-- MachineClient: which rows show
	function hud.setRows(showNext: boolean, showBest: boolean)
		mode.next, mode.best = showNext, showBest
		fitNeeds()
	end
	hud.forgeTap:GetAttributeChangedSignal("On"):Connect(fitNeeds)
	hud.expLabel:GetPropertyChangedSignal("TextBounds"):Connect(fitNeeds)
	hud.needsLabel:GetPropertyChangedSignal("TextBounds"):Connect(fitNeeds)
	tierText:GetPropertyChangedSignal("TextBounds"):Connect(fitNeeds)
	hud.ladder:GetPropertyChangedSignal("Visible"):Connect(fitNeeds)
	hud.refit = fitNeeds
	-- UNLOCK (weights are free now: never shown, kept for MachineClient)
	local unlock = Theme.Button("Gold", { Name = "Unlock", Size = UDim2.fromOffset(150, 26), Visible = false, Parent = panel }, {})
	hud.unlockButton = unlock
	hud.unlockText = Kit.Text({ Name = "Label", Text = "Unlock", Font = "Title", TextSize = 14, Size = UDim2.fromScale(1, 1), Parent = unlock })
	hud.unlockIcon = Kit.Coin(15, { Visible = false, Parent = unlock })
	hud.costLabel = Kit.Text({ Name = "Cost", Text = "", Font = "Number", TextSize = 14, Visible = false, Parent = unlock })
	-- AUTO TRAIN under the card (only while Auto Lift is on sale)
	-- (sizes in the card's own px: placePanel sets its gap and height so that, scaled with the card, they're Gap and
	-- AutoHeight on screen)
	hud.autoButton, hud.autoLabel = require(script.Parent.Parent.GlowHud).Auto(panel)
	local passIcon = Pieces.Icon("robux", Color3.new(1, 1, 1), { Name = "PassIcon", AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, -1), Size = UDim2.fromOffset(15, 15), Visible = false, Parent = hud.autoButton })
	passIcon:SetAttribute("KeepColor", true)
	function hud.autoHeight(): number
		if MachineHud.LayoutMode() == "phone" then return MachineHud.AutoHeightPhone end
		return if hud.autoButton:GetAttribute("Dressed") then MachineHud.AutoHeightLocked else MachineHud.AutoHeight
	end
	-- (owner, 26 Oct: "the auto train text is not centered") the words centred on the whole button (the icon and the words
	-- were centred as one group, so the words sat right of centre); the icon on its own at the left
	do
		local button = hud.autoButton
		local list = button:FindFirstChildOfClass("UIListLayout")
		if list then list:Destroy() end
		local face = 1 - Theme.LipHeight
		hud.autoLabel.AutomaticSize = Enum.AutomaticSize.None
		hud.autoLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		hud.autoLabel.Position = UDim2.fromScale(0.5, 0.5)
		hud.autoLabel.Size = UDim2.new(1, -60, face, 0)
		hud.autoLabel.TextXAlignment = Enum.TextXAlignment.Center
		local icon = button:FindFirstChild("Icon")
		if icon then
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 10, 0.5, 0)
		end
	end

	-- (kept for MachineClient, not shown: the muscle split is on the machine's sign, the barbell drawing and the stamina
	-- segments are gone, stamina is the bar at the bottom)
	local hidden = frame({ Name = "Hidden", Visible = false, Parent = root })
	hud.musclesLabel = Kit.Text({ Name = "Muscles", Text = "", Font = "Body", Parent = hidden })
	hud.noteLabel = Kit.Text({ Name = "CoachNote", Text = "", Font = "Body", Parent = hidden })
	hud.staminaPct = Kit.Text({ Name = "Pct", Text = "", Font = "Number", Parent = hidden })
	hud.pumpHint = Kit.Text({ Name = "PumpHint", Text = "", Font = "Body", Parent = hidden })
	hud.flashSlot = frame({ Name = "FlashSlot", Size = UDim2.fromOffset(300, 24), Parent = hidden })
	hud.barbell = frame({ Name = "Barbell", Size = UDim2.fromOffset(220, MachineHud.BarHeight), Parent = hidden })
	hud.barPlates = {}
	hud.segmentBacks, hud.segments = {}, {}

	------------------------------------------------------------ REP (bottom right), the PUMP panel above it, STOP (bottom left)
	local corner = MachineHud.Corner
	local rep = Theme.Button("Red", { Name = "Rep", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -corner, 1, -corner),
		Size = UDim2.fromOffset(MachineHud.RepSize.X, MachineHud.RepSize.Y), Parent = stack }, {})
	local repRow = frame({ Name = "Content", Size = UDim2.new(1, 0, 1 - Theme.LipHeight, 0), Parent = rep }, {
		Theme.List(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
	})
	-- (owner, 26 Oct: "make the REP button use the premium font") the premium buttons' heavy italic (PremiumKit)
	Kit.Text({ Name = "Label", LayoutOrder = 1, Text = "REP", Font = "Title", KeepItalic = true, TextSize = 30, Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = repRow })
	hud.repsLabel = Kit.Text({ Name = "Count", LayoutOrder = 2, Text = "x0", Font = "Title", KeepItalic = true, TextSize = 18, Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X, Parent = repRow })
	hud.repsScale = New("UIScale", { Parent = hud.repsLabel })
	hud.repButton = rep
	-- (10 Dec, owner: no REP button) a tap anywhere is a rep (MachineClient); REP stays as an unseen anchor for placing
	rep.Visible = false
	rep:GetPropertyChangedSignal("Visible"):Connect(function() if rep.Visible then rep.Visible = false end end)
	-- (10 Dec, owner: "do like power lifters"; PL's "0 Reps / 420KG") reps and the weight leave the card: plain big white
	-- text bottom-right, under the plate list; TOO HEAVY = a small red word beside the LB only when it's true
	do
		local bold = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
		local readout = frame({ Name = "LiftReadout", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -corner, 1, -corner),
			Size = UDim2.fromOffset(300, 126), Parent = stack })
		-- (22 Dec) a soft dark shade behind the big count (white words on a bright floor), and the plate the weight sits on
		New("ImageLabel", { Name = "Shade", BackgroundTransparency = 1, Image = UIConfig.SoftGlow, ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.3,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 50, 0, 44), Size = UDim2.fromOffset(300, 170), ZIndex = 0, Parent = readout })
		local plate = frame({ Name = "WeightPlate", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(200, 50), Parent = readout })
		require(script.Parent.Parent.GlowHud).Plate(plate, true, nil, require(script.Parent.Parent.Glow).Ember)
		New("Frame", { Name = "Divider", BorderSizePixel = 0, BackgroundTransparency = 1, BackgroundColor3 = Color3.fromHex("#59616A"), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -108, 0.5, 0), Size = UDim2.new(0, 1, 1, -22), ZIndex = 3, Parent = plate })
		local function line(name, y)
			return New("TextLabel", { Name = name, BackgroundTransparency = 1, FontFace = bold, TextSize = 27, TextColor3 = Color3.fromHex("#F4EFE5"), RichText = true,
				TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0, y + 16), Size = UDim2.new(1, 0, 0, 32), Parent = readout },
				{ New("UIStroke", { Color = Color3.fromHex("#141414"), Thickness = 1.6, Transparency = 0.05 }) })
		end
		local repsLine, lbLine = line("Reps", 0), line("Weight", 0)
		-- (18 Dec) one line: the weight at the right edge, the reps just left of it, quieter
		lbLine.Name, lbLine.Parent, lbLine.ZIndex = "Weight", plate, 3
		lbLine.FontFace, lbLine.TextColor3 = require(script.Parent.Parent.Glow).Black, Color3.new(1, 1, 1)
		lbLine:SetAttribute("KeepFont", true)
		lbLine:FindFirstChildOfClass("UIStroke").Enabled = false
		lbLine.AnchorPoint, lbLine.Position = Vector2.new(0, 0.5), UDim2.new(0, 16, 0.5, 0)
		lbLine.Size, lbLine.AutomaticSize = UDim2.fromOffset(0, 32), Enum.AutomaticSize.X
		repsLine.AnchorPoint, repsLine.Size, repsLine.TextSize, repsLine.ZIndex = Vector2.new(1, 0.5), UDim2.fromOffset(300, 74), 28, 3
		repsLine.TextYAlignment = Enum.TextYAlignment.Bottom
		repsLine:FindFirstChildOfClass("UIStroke").Thickness = 2.4
		local function again() if hud.placeReadout then Layout.Dirty(hud.placeReadout) end end
		lbLine:GetPropertyChangedSignal("AbsoluteSize"):Connect(again)
		hud.rackOpen:GetPropertyChangedSignal("Visible"):Connect(again)
		-- the coins this rep paid: a short "+12" over the word REPS (MachineHud's card loop below calls it)
		local cash = New("Frame", { Name = "Cash", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(110, 24), Visible = false, ZIndex = 4, Parent = readout }, {
			New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
		})
		local cashText = New("TextLabel", { Name = "Text", LayoutOrder = 1, BackgroundTransparency = 1, FontFace = require(script.Parent.Parent.Glow).Black, TextSize = 30, TextColor3 = Color3.fromHex("#FFC23D"), Text = "",
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), ZIndex = 4, Parent = cash }, { New("UIStroke", { Color = Color3.fromHex("#141414"), Thickness = 1.8 }) })
		cashText:SetAttribute("KeepColor", true)
		local cashCoin = New("ImageLabel", { Name = "Coin", LayoutOrder = 2, BackgroundTransparency = 1, Image = (UIConfig.IconArt and UIConfig.IconArt.coin) or "", ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(20, 20), ZIndex = 4, Parent = cash })
		local cashToken = 0
		function hud.cashPop(amount: number)
			cashToken += 1
			local token = cashToken
			local small = MachineHud.LayoutMode() == "phone"
			local y = if small then 48 + 128 else 50 + 150
			cashCoin.Visible = false
			cashText.Text, cashText.TextTransparency, cashCoin.ImageTransparency = "+$" .. Kit.Format(amount), 0, 0
			cashText:FindFirstChildOfClass("UIStroke").Transparency = 0
			cash.Position, cash.Visible = UDim2.new(1, -4, 1, -y), true
			if not (Theme.ReducedMotion and Theme.ReducedMotion()) then
				cash.Position = UDim2.new(1, -4, 1, -(y - 8))
				Theme.Tween(cash, { Position = UDim2.new(1, -4, 1, -y) }, 0.18)
			end
			task.delay(0.9, function()
				if token ~= cashToken then return end
				Theme.Tween(cashText, { TextTransparency = 1 }, 0.25)
				Theme.Tween(cashText:FindFirstChildOfClass("UIStroke"), { Transparency = 1 }, 0.25)
				Theme.Tween(cashCoin, { ImageTransparency = 1 }, 0.25)
				task.delay(0.26, function() if token == cashToken then cash.Visible = false end end)
			end)
		end
		repsLine:SetAttribute("KeepColor", true)
		lbLine:SetAttribute("KeepColor", true)
		-- (10 Dec, owner: "yes yes i want these") each new rep pops "N Reps": 1 -> 1.15 -> 1 in ~0.12 s around its right edge
		-- (anchor 1, 0.5: no shift); a new rep restarts the pop from where it is, so fast taps never stack or drift
		local repsPop = New("UIScale", { Name = "RepPop", Parent = repsLine })
		local popTween = nil
		local lastReps = nil
		local function popReps()
			if MachineHud.LayoutMode() == "phone" or (Theme.ReducedMotion and Theme.ReducedMotion()) then return end
			if popTween then popTween:Cancel() end
			local TS = game:GetService("TweenService")
			popTween = TS:Create(repsPop, TweenInfo.new(0.04, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.15 })
			local up = popTween
			up.Completed:Connect(function(state)
				if state ~= Enum.PlaybackState.Completed or popTween ~= up then return end
				popTween = TS:Create(repsPop, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 })
				popTween:Play()
			end)
			up:Play()
		end
		-- the LB line: its count-up, TOO HEAVY (red) or, for 2 s after a personal record, NEW PR (gold); one word at a time
		local lbState = { num = Instance.new("NumberValue"), value = nil, final = "", heavy = false, prUntil = 0, counting = false, tween = nil }
		function lbState.render()
			local shown = if lbState.counting then Kit.Format(math.floor(lbState.num.Value + 0.5)) else lbState.final
			local word = ""
			if os.clock() < lbState.prUntil then
				word = '<font size="15" color="#FFC23D">New PR </font>'
			elseif lbState.heavy then
				word = '<font size="14" color="#FF5A4A">Too heavy </font>'
			end
			lbLine.Text = word .. shown .. " " .. string.lower(hud.weightUnit.Text)
		end
		lbState.num.Changed:Connect(function() if lbState.counting then lbState.render() end end)
		pcall(function()
			require(script.Parent.Parent.UIBus).PersonalRecord.Event:Connect(function()
				lbState.prUntil = os.clock() + 2
				lbState.render()
				task.delay(2.05, lbState.render)
			end)
		end)
		local glowReps = require(script.Parent.Parent.GlowHud).Reps(repsLine)
		local function sync()
			local n = tonumber((string.gsub(hud.repsLabel.Text, "%D", ""))) or 0
			glowReps(n)
			if lastReps and n > lastReps then popReps() end
			lastReps = n
			local heavy = hud.zoneLabel and hud.zoneLabel:GetAttribute("TooHeavy") == true
			lbState.heavy = heavy
			-- (10 Dec, founder-approved PL details) adding plates counts the LB up (~0.25 s); Reduced Motion: straight there
			local target = tonumber((string.gsub(hud.weightNumber.Text, "[^%d%.]", "")))
			lbState.final = hud.weightNumber.Text
			if target and lbState.value and target > lbState.value and not (Theme.ReducedMotion and Theme.ReducedMotion()) then
				if lbState.tween then lbState.tween:Cancel() end
				lbState.num.Value = lbState.value
				lbState.counting = true
				lbState.tween = game:GetService("TweenService"):Create(lbState.num, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = target })
				local tw = lbState.tween
				tw.Completed:Connect(function() if lbState.tween == tw then lbState.counting = false lbState.render() end end)
				tw:Play()
			else
				if lbState.tween then lbState.tween:Cancel() lbState.tween = nil end
				lbState.counting = false
			end
			lbState.value = target
			lbState.render()
		end
		hud.repsLabel:GetPropertyChangedSignal("Text"):Connect(sync)
		hud.weightNumber:GetPropertyChangedSignal("Text"):Connect(sync)
		hud.weightUnit:GetPropertyChangedSignal("Text"):Connect(sync)
		task.defer(function()
			if hud.zoneLabel then
				hud.zoneLabel:GetAttributeChangedSignal("TooHeavy"):Connect(sync)
			end
			sync()
		end)
		hud.readout = readout
	end
	-- (9 Dec, STEP 1 "Numbers", MASTER: "each Growth Spurt / plate tier / aura shows its multiplier") what multiplies your reps
	-- right now, in plain outlined text left of REP ("GROWTH x4.3 · GYM x2.5 · ALTER x1.3"); MachineClient fills it and
	-- bounces it when a part grows. Not a pill: the kit's outlined text only.
	hud.multLine = Kit.Text({ Name = "Multipliers", Text = "", Font = "Number", TextSize = 14, RichText = true, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -(corner + MachineHud.RepSize.X + 12), 1, -(corner + 6)), Size = UDim2.fromOffset(320, 18),
		TextXAlignment = Enum.TextXAlignment.Right, Parent = stack })
	hud.multScale = New("UIScale", { Parent = hud.multLine })

	-- the PUMP panel: a gold flame, PUMP, the % on the right, a metallic gold bar (the whole panel is the button)
	local pump = Theme.Panel({ Name = "Pump", Piece = "hud_box", Clickable = true, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -corner, 1, -(corner + MachineHud.RepSize.Y + MachineHud.Gap)), Size = UDim2.fromOffset(MachineHud.PumpSize.X, MachineHud.PumpSize.Y), Parent = stack })
	Pieces.Icon("flame", Colors.Gold, { Name = "Flame", Position = UDim2.fromOffset(10, 5), Size = UDim2.fromOffset(14, 14), Parent = pump }):SetAttribute("KeepColor", true)
	hud.pumpLabel = Kit.Text({ Name = "Label", Text = "PUMP", Font = "Title", TextSize = 12, Position = UDim2.fromOffset(28, 3), Size = UDim2.new(1, -78, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = pump })
	Kit.Fit(hud.pumpLabel, 12, 8) -- (live playtest, 2 Nov: "TAP TO PUMP!" was cut to "TAP TO...": it shrinks to fit now)
	local pumpPct = Kit.Text({ Name = "Pct", Text = "0%", Font = "Number", TextSize = 12, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 3), Size = UDim2.fromOffset(46, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = pump })
	local _, setPumpBar = Kit.Bar(Colors.Gold, { Name = "Bar", Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 9), Parent = pump })
	local pumpScale = New("UIScale", { Parent = pump })
	hud.pumpButton = pump
	-- (9 Dec, MOCK C, founder: "PUMPED card -> a small badge on the REP button, the timer bar thin on the button") the
	-- PUMP panel is off; a full bar makes REP glow and a REP tap pumps (MachineClient); the badge says it in plain outlined
	-- text right above REP, and a thin gold bar along REP's bottom shows the meter / the PUMPED seconds
	pump.Visible = false
	pump:GetPropertyChangedSignal("Visible"):Connect(function() if pump.Visible then pump.Visible = false end end)
	local pumpBadge = frame({ Name = "PumpBadge", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -6, 0, -3), Size = UDim2.new(1, 12, 0, 18),
		Visible = false, ZIndex = rep.ZIndex + 6, Parent = rep })
	Pieces.Icon("flame", Colors.Gold, { Name = "Flame", Position = UDim2.fromOffset(0, 1), Size = UDim2.fromOffset(15, 15), ZIndex = rep.ZIndex + 7, Parent = pumpBadge })
		:SetAttribute("KeepColor", true)
	local badgeText = Kit.Text({ Name = "Text", Text = "", Font = "Title", TextSize = 13, TextColor3 = Colors.Gold, Position = UDim2.fromOffset(19, 0),
		Size = UDim2.new(1, -19, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = rep.ZIndex + 7, Parent = pumpBadge })
	badgeText:SetAttribute("KeepColor", true)
	local repBar, setRepBar = Kit.Bar(Colors.Gold, { Name = "PumpBar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.new(1, -14, 0, 8), ZIndex = rep.ZIndex + 6, Parent = rep })
	hud.pumpBadge, hud.pumpBadgeText, hud.repPumpBar, hud.setRepPumpBar = pumpBadge, badgeText, repBar, setRepBar
	-- (9 Dec, payer-conversion; owner via founder: "cheap boost on the lift panel") 2X EXP 15 MIN on the kit's gold buy slab,
	-- right above PUMP (same width). MachineClient decides when it shows (never in the tutorial or a new player's first
	-- 3 min) and keeps its text: the price, or the time left while the boost runs.
	local boostSlab, setBoostText = Kit.Slab("Gold", { Name = "LiftBoost", AnchorPoint = Vector2.new(1, 1), Visible = false,
		Position = UDim2.new(1, -corner, 1, -(corner + MachineHud.RepSize.Y + MachineHud.Gap + MachineHud.PumpSize.Y + MachineHud.Gap)),
		Size = UDim2.fromOffset(MachineHud.PumpSize.X, MachineHud.BoostHeight), Parent = stack }, { text = "2X EXP 15 MIN", robux = 15 })
	hud.boostButton, hud.setBoostText = boostSlab, setBoostText
	-- (9 Dec, MOCK C, founder: "AUTO REP + 2X EXP offers hidden while seated")
	boostSlab.Visible = false
	boostSlab:GetPropertyChangedSignal("Visible"):Connect(function() if boostSlab.Visible then boostSlab.Visible = false end end)
	do
		local auto = hud.autoButton
		local function offerOff()
			-- (10 Dec, owner: "the auto train disappeared. i think the auto train should be on top of stamina") the 9 Dec
			-- MOCK C rule hid the locked AUTO REP offer while seated, so a player without the pass had no AUTO button at all:
			-- it shows again, above the stamina card
		end
		auto:GetPropertyChangedSignal("Visible"):Connect(offerOff)
		auto:GetAttributeChangedSignal("Dressed"):Connect(offerOff)
	end

	-- (6 Dec, owner: "the button feel so ugly and the X icon too") STOP = the game's red close button with the drawn x glyph
	-- (10 Dec, owner: "only pressing space or jump will make the player exit ... mobile players ... need a stop button")
	-- Touch devices get STOP because the Roblox jump button is hidden during training.
	-- (22 Dec, GUI redo round 2) STOP on every device, top-right, on the HUD's own plate (nothing else is up there while lifting)
	hud.exitButton = New("TextButton", { Name = "Exit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -corner, 0, 12), Size = if require(script.Parent.Parent.Glow).Screen().phone then UDim2.fromOffset(96, 44) else UDim2.fromOffset(94, 40), ZIndex = 5, Parent = stack })
	require(script.Parent.Parent.GlowHud).Plate(hud.exitButton, true, "red")
	require(script.Parent.Parent.GlowHud).Word(Kit.Title({ Name = "Text", Text = "Stop", TextSize = 21, Size = UDim2.new(1, 0, 0, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, -1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, Parent = hud.exitButton }), 19)
	Theme.BindPress(hud.exitButton)
	local function stopWanted(): boolean return true end
	hud.exitButton.Visible = stopWanted()
	hud.exitButton:GetPropertyChangedSignal("Visible"):Connect(function()
		local want = stopWanted()
		if hud.exitButton.Visible ~= want then hud.exitButton.Visible = want end
	end)
	-- (prompt 16) dumbbells only: EXERCISE reopens the exercise picker (right above STOP: beside it is the shake button)
	hud.changeButton = Kit.Button("Quiet", "Exercise", { Name = "ChangeExercise", AnchorPoint = Vector2.new(0, 1), Visible = false,
		Position = UDim2.new(0, corner, 1, -(corner + 48)), Parent = stack }, { width = 124, height = 40, textSize = 15, icon = "dumbbell" })

	------------------------------------------------------------ NEW PERSONAL RECORD! (top center)
	local banner = frame({ Name = "PersonalRecord", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 44), Size = UDim2.new(0.84, 0, 0, 62),
		BackgroundColor3 = Color3.fromHex("#1C1F22"), BackgroundTransparency = 0.06,
		Visible = false, ZIndex = 5, Parent = root })
	New("UISizeConstraint", { MaxSize = Vector2.new(392, 62), Parent = banner })
	New("UICorner", { CornerRadius = UDim.new(0, 10), Parent = banner })
	New("UIStroke", { Color = Colors.Gold, Transparency = 0.48, Thickness = 1, Parent = banner })
	hud.prTitle = Kit.Text({ Name = "Title", Text = "NEW PERSONAL RECORD!", Font = "Title", TextSize = 21, TextColor3 = Colors.Gold,
		Position = UDim2.fromOffset(0, 7), Size = UDim2.new(1, 0, 0, 24), ZIndex = 6, Parent = banner })
	hud.prInfo = Kit.Text({ Name = "Info", Text = "", Font = "Number", TextSize = 13, TextColor3 = Color3.fromHex("#F4EFE5"), Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 16), ZIndex = 6, Parent = banner })
	hud.prBanner = banner

	-- the record banner starts just under Roblox's top bar
	local placePanel -- (below)
	-- (12 Nov) from the top bar inset + the screen only (root sits straight in its ScreenGui, so Kit.UnderTopbar reads the
	-- insets, nothing measured). It never reacts to the panel's own SizeChanged any more (that re-entered ~850x a day):
	-- the panel's size is picked up by placePanel in the per-frame step below.
	local function placeUnderTopbar()
		local top = Kit.UnderTopbar(root)
		MachineHud.PanelTop = top
		Layout.Set(banner, "Position", UDim2.new(0.5, 0, 0, top))
		if placePanel then placePanel() end
	end
	Kit.OnTopbar(placeUnderTopbar)
	Layout.OnViewport(placeUnderTopbar)
	hud.autoButton:GetPropertyChangedSignal("Visible"):Connect(function() Layout.Dirty(placeUnderTopbar) end)
	gui:GetPropertyChangedSignal("Enabled"):Connect(function() Layout.Dirty(placeUnderTopbar) end)

	-- REP / PUMP directly above Roblox's jump button and STOP above the thumbstick on touch screens; the corners on a PC.
	-- Worked out once and kept (owner, 14 Oct: REP never moves while playing); only a new screen size works it out again.
	local placed = nil -- { repRight, repBottom, stopBottom, final } in mockup px (final: measured from the real controls)
	local function measure()
		local s = Kit.Scale()
		local rootTop, rootH = root.AbsolutePosition.Y, root.AbsoluteSize.Y
		local rootRight = root.AbsolutePosition.X + root.AbsoluteSize.X
		if rootH < 1 then return nil end
		local jump, stick = touchControls(playerGui)
		-- (right after spawning Roblox hasn't placed its controls yet: only a jump button / thumbstick in the lower half of
		-- the screen counts, so a half-made layout is never kept)
		local half = rootTop + rootH / 2
		if jump and jump.AbsolutePosition.Y < half then jump = nil end
		if stick and stick.AbsolutePosition.Y < half then stick = nil end
		local mode = MachineHud.LayoutMode()
		local touch = mode == "phone"
		if not touch then jump, stick = nil, nil end -- (a PC layout never follows touch controls)
		-- (final on a phone once the real controls were read; with none shown, the fixed spot is kept and looked at again
		-- each second in case they appear)
		-- (9 Dec, founder v3: "nothing touches a screen edge (>= 16 px)") the edge gap is at least 16 screen px
		local edge = math.max(corner, 16 / math.max(s, 0.01))
		local result = { repRight = edge, repBottom = edge, stopBottom = edge, edge = edge, mode = mode, final = not touch or (jump ~= nil and stick ~= nil) }
		if jump then
			result.repRight = math.max(edge, (rootRight - (jump.AbsolutePosition.X + jump.AbsoluteSize.X)) / s)
			-- (5 Dec, owner: "things are taking up the middle of the screen") the jump button is hidden on machines
			-- (JumpButtonClient), so REP takes its spot (bottoms lined up) instead of sitting above it: the weight card,
			-- AUTO REP and MAX OUT then fit in the right-hand column above REP / PUMP, never beside them in the middle
			-- (10 Dec, owner: jump leaves the machine, so the jump button shows again) REP sits just above it
			result.repBottom = math.max(edge, (rootTop + rootH - jump.AbsolutePosition.Y) / s + MachineHud.TouchGap)
		elseif touch then
			result.repBottom = math.max(edge, MachineHud.TouchRepBottom)
		end
		if stick then
			result.stopBottom = (rootTop + rootH - stick.AbsolutePosition.Y) / s + MachineHud.TouchGap
		elseif touch then
			result.stopBottom = MachineHud.TouchLift
		end
		return result
	end
	-- (owner, 23 Oct: one even stack) The weight card, AUTO TRAIN, PUMP and REP are REP's width, with the same right and
	-- left edges and Gap between each, built up from REP: the card is scaled to REP's width (its - / + at the two ends,
	-- the weight in the middle, as drawn), its outline and corners kept as thick and round as PUMP's. Only when the stack
	-- wouldn't fit under the top bar does the card shrink further (owner, 15 Oct: nothing cut off), its right edge kept.
	local lookScale = nil
	local function keepLook(scale: number)
		if lookScale == scale then return end
		lookScale = scale
		local radius = MachineHud.StackCorner
		local corner = panel:FindFirstChildOfClass("UICorner")
		if corner then corner.CornerRadius = UDim.new(0, radius / scale) end
		local border = panel:FindFirstChild("Border")
		if border and border:IsA("UIStroke") then border.Thickness = 2 / scale end
		local depth = panel:FindFirstChild("Depth")
		local goldLine = depth and depth:FindFirstChild("GoldLine")
		if goldLine then
			goldLine.Stroke.Thickness = 1.5 / scale
			goldLine.Corner.CornerRadius = UDim.new(0, (radius - 3) / scale)
		end
		local hex = depth and depth:FindFirstChild("Hex")
		if hex then hex.Corner.CornerRadius = UDim.new(0, (radius - 1) / scale) end
		local auto = hud.autoButton
		local autoCorner = auto:FindFirstChildOfClass("UICorner")
		if autoCorner then autoCorner.CornerRadius = UDim.new(0, radius / scale) end
		auto.Size = UDim2.fromOffset(size.X, hud.autoHeight() / scale)
		local autoFit = auto:FindFirstChild("AutoFit") or New("UIScale", { Name = "AutoFit", Parent = auto })
		autoFit.Scale = scale
	end
	function placePanel()
		local s = Kit.Scale()
		local rootH = root.AbsoluteSize.Y / math.max(s, 0.01)
		if rootH < 1 then return end
		local right = placed and placed.repRight or corner
		local repBottom = placed and placed.repBottom or corner
		local gap = MachineHud.Gap
		-- (9 Dec, MOCK C, owner chose it) ONE right column, REP at the bottom: on PC card > stamina > the plate list >
		-- REP; on a phone card > stamina > REP (the plate list stands just inside it, PlateRack). PUMP is a badge on REP.
		local HudBottom = require(script.Parent.Parent.HudBottom)
		local phone = MachineHud.LayoutMode() == "phone"
		local listH = if phone then 0 else (hud.columnListH or 0)
		local stamTop = rootH - (repBottom + MachineHud.RepSize.Y + MachineHud.BadgeRoom + (if listH > 0 then listH + gap else 0) + HudBottom.BarSize.Y)
		local pumpTop = stamTop -- (the card sits Gap above it, as it sat above PUMP)
		local autoRoom = 0 -- (9 Dec, founder v3: AUTO REP and the 2X EXP slab sit bottom-left, not in the stack)
		-- (5 Dec card rework) RECORD LIFT always sits right above the card: its room is part of the stack, so the card
		-- never has to dodge it (the button used to jump beside the card on short screens)
		local recordRoom = if panelSlot:GetAttribute("RecordRoom") == true then MachineHud.RecordRoom + gap else 0
		local topLimit = MachineHud.PanelTop
		-- (and under the right drawer's "<" tab: it never moves up / down, only sideways)
		local rightColumn = playerGui:FindFirstChild("RightColumn")
		local drawer = rightColumn and rightColumn.Enabled and rightColumn:FindFirstChild("Root") and rightColumn.Root:FindFirstChild("Drawer")
		local drawerTab = drawer and drawer:FindFirstChild("Tab")
		if drawerTab and drawerTab:IsA("GuiObject") and drawerTab.Visible and drawerTab.AbsoluteSize.Y > 0 then
			topLimit = math.max(topLimit, (drawerTab.AbsolutePosition.Y + drawerTab.AbsoluteSize.Y - root.AbsolutePosition.Y) / math.max(s, 0.01) + 4)
		end
		local tiles = playerGui:FindFirstChild("TopTiles")
		local row = tiles and tiles.Enabled and tiles:FindFirstChild("Row")
		if row and row:IsA("GuiObject") and row.Visible and row.AbsoluteSize.Y > 0 then
			topLimit = math.max(topLimit, (row.AbsolutePosition.Y + row.AbsoluteSize.Y - root.AbsolutePosition.Y) / math.max(s, 0.01) + 4)
		end
		local scale = MachineHud.RepSize.X / size.X
		local top = pumpTop - gap - autoRoom - panel.Size.Y.Offset * scale
		local panelRight = right
		if top - recordRoom < topLimit then
			local room = pumpTop - gap - autoRoom - topLimit - recordRoom
			scale = room / math.max(panel.Size.Y.Offset, 1)
			top = pumpTop - gap - autoRoom - panel.Size.Y.Offset * scale
			-- (12 Nov critic review: the card's lines were ~6 px on a phone) never under MinPanelScale: on a short screen
			-- the card goes BESIDE the REP / PUMP column instead (its bottom on REP's bottom), at a readable size
			if scale < MachineHud.MinPanelScale then
				scale = MachineHud.MinPanelScale
				panelRight = right + MachineHud.RepSize.X + gap
				-- (6 Dec, owner phone screenshot: AUTO REP cut off at the bottom) the card + its AUTO button end on REP's bottom
				top = math.max(rootH - repBottom - autoRoom - panel.Size.Y.Offset * scale, topLimit + recordRoom)
			end
		end
		-- (10 Dec, owner: "like Power Lifters' stamina / cash box") the weight card + the stamina bar sit BOTTOM-LEFT,
		-- stacked (card on top), under the side buttons (or just right of them when the column is too long), never in
		-- the middle over the lifter; the offers (AUTO REP, 2X EXP) and the BOOSTS row stay under them
		do
			local edgeL = placed and placed.edge or corner
			local sA = math.max(s, 0.01)
			local under = edgeL -- (the screen's bottom edge gap, not REP's: REP sits higher on a phone)
			local boosts = Players.LocalPlayer:GetAttribute("BoostRowHeight")
			local boostsGui = playerGui:FindFirstChild("ActiveBoosts")
			if type(boosts) == "number" and boosts > 0 and boostsGui and boostsGui.Enabled then under = math.max(under, boosts + 10) end
			if hud.boostButton and hud.boostButton.Visible then under += MachineHud.BoostHeight + gap end
			-- (10 Dec, owner: "autotrain should be on top of the stamina frame") AUTO TRAIN sits above the card now, not under it
			scale = math.max(MachineHud.RepSize.X / size.X, MachineHud.MinPanelScale)
			local cardH = panel.Size.Y.Offset * scale
			local stackTop = rootH - (under + HudBottom.BarSize.Y + gap + cardH)
			local menuBottom, menuRight = 0, 0
			local mainHud = playerGui:FindFirstChild("MainHud")
			local sideGui = mainHud and mainHud.Enabled and mainHud:FindFirstChild("MenuBar", true)
			if sideGui and sideGui:IsA("GuiObject") and sideGui.Visible then
				for _, b in ipairs(sideGui:GetDescendants()) do
					if b:IsA("GuiButton") and b.Visible and b.AbsoluteSize.X > 20 and b.AbsolutePosition.X < root.AbsolutePosition.X + root.AbsoluteSize.X * 0.3 then
						local vis = true
						local p = b.Parent
						while p and p ~= sideGui do if p:IsA("GuiObject") and not p.Visible then vis = false break end p = p.Parent end
						if vis then
							menuBottom = math.max(menuBottom, (b.AbsolutePosition.Y + b.AbsoluteSize.Y - root.AbsolutePosition.Y) / sA)
							menuRight = math.max(menuRight, (b.AbsolutePosition.X + b.AbsoluteSize.X - root.AbsolutePosition.X) / sA)
						end
					end
				end
			end
			local left = edgeL
			if false and menuBottom > 0 and stackTop < menuBottom + gap then -- (10 Dec: the column makes room above the card instead)
				left = menuRight + gap -- (a long column: the box stands beside it)
			end
			hud.cardLeft, hud.cardUnder = left, under
			if hud.liftCard then
				hud.liftCardSize = if phone then MachineHud.PhoneLiftCardSize else MachineHud.LiftCardSize
				Layout.Set(hud.liftCard, "Size", UDim2.fromOffset(hud.liftCardSize.X, hud.liftCardSize.Y))
				if hud.layoutLiftCard then hud.layoutLiftCard(phone) end
				Layout.Set(hud.liftCard, "Position", UDim2.new(0, edgeL, 1, -under))
				local okS, SideMenuM = pcall(require, script.Parent.Parent.SideMenu)
				if okS and SideMenuM.SetReserve then SideMenuM.SetReserve(under + hud.liftCardSize.Y + 30 + (if hud.autoButton.Visible then hud.autoHeight() + gap else 0)) end -- (card + the PUMP line + 8 px)
			end
			panel.AnchorPoint = Vector2.new(0, 0)
			top = stackTop
			panelRight = nil
			Layout.Set(panelScale, "Scale", scale)
			keepLook(scale)
			Layout.Set(panel, "Position", UDim2.new(0, left, 0, top))
			panel.Interactable = not phone
		end
		-- (9 Dec, owner: "we should put stop button at left side"; founder v3 from the gym games study) STOP top-left under
		-- the top bar, far from REP (EXERCISE under it); the offers bottom-left (Silver's Gym's AUTO WEIGHT spot): the 2X EXP
		-- slab on REP's bottom line, AUTO REP above it. Only while seated (the whole HUD is), so never on a thumbstick.
		local edge = placed and placed.edge or corner
		local stopTop = MachineHud.PanelTop + 8
		hud.changeButton.AnchorPoint = Vector2.new(0, 0)
		Layout.Set(hud.changeButton, "Position", UDim2.new(0, edge, 0, stopTop))
		-- (9 Dec, STEP 1) the multiplier line under STOP / EXERCISE (EXERCISE's slot always kept, so the two never meet):
		-- the bottom row is full (plate strip, REP, PUMP), the top-left column is free
		-- (9 Dec, MOCK C: "GROWTH x4.3 · BOOST x1.2" floated over the world) one short line in the card, under the
		-- REPS · LB readout (the goal line's row)
		if hud.multLine then
			if hud.multLine.Parent ~= panel then
				hud.multLine.Parent = panel
				hud.multLine.TextScaled = true
				New("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 9, Parent = hud.multLine })
			end
			hud.multLine.AnchorPoint = Vector2.new(0.5, 0)
			hud.multLine.TextXAlignment = Enum.TextXAlignment.Center
			Layout.Set(hud.multLine, "Position", UDim2.new(0.5, 0, 0, GOAL_Y))
			Layout.Set(hud.multLine, "Size", UDim2.new(1, -20, 0, 16))
		end
		-- the stamina bar in the column, right under the card (HudBottom.Dock: screen px)
		local sAbs = math.max(s, 0.01)
		do
			local w = size.X * panelScale.Scale
			HudBottom.Dock(root.AbsolutePosition.X + ((hud.cardLeft or edge) + w) * sAbs,
				root.AbsolutePosition.Y + (rootH - (hud.cardUnder or repBottom)) * sAbs, w * sAbs)
		end
		local bottom = repBottom
		if hud.boostButton then
			hud.boostButton.AnchorPoint = Vector2.new(0, 1)
			Layout.Set(hud.boostButton, "Position", UDim2.new(0, edge, 1, -bottom))
			if hud.boostButton.Visible then bottom += MachineHud.BoostHeight + gap end
		end
		local auto = hud.autoButton
		local holder = hud.repButton.Parent
		if auto.Parent ~= holder then auto.Parent = holder end
		-- (centre-anchored, so its own UIScale can't shift it: the drawn box's left = edge, bottom = bottom)
		local w, h = size.X * scale, hud.autoHeight()
		auto.AnchorPoint = Vector2.new(0.5, 0.5)
		local stop = hud.exitButton
		if stop.Parent ~= holder then stop.Parent = holder end
		-- (10 px under the top of the screen, whatever inset this screen keeps)
		Layout.Set(stop, "Position", UDim2.new(1, -edge, 0, math.floor((10 - game:GetService("GuiService"):GetGuiInset().Y - root.AbsolutePosition.Y) / math.max(s, 0.01))))
		if hud.liftCard and hud.cardUnder then
			-- (10 Dec, owner) right ABOVE the stamina card, the card's width (the machine rework adds a phone STOP to its right)
			local cardSize = hud.liftCardSize or MachineHud.LiftCardSize
			local rowW = cardSize.X
			local cw = math.min(rowW, 160)
			local label = hud.autoLabel
			local premium = false
			Layout.Set(label, "Size", UDim2.new(1, if premium then -25 elseif phone then -12 else -60, 1 - Theme.LipHeight, 0))
			Layout.Set(label, "Position", UDim2.new(0.5, if premium then 8 else 0, 0.5, 0))
			local icon = auto:FindFirstChild("Icon")
			if icon then Layout.Set(icon, "Visible", not phone and auto:GetAttribute("Dressed") ~= true) end
			local badge = auto:FindFirstChild("PassIcon")
			if badge then Layout.Set(badge, "Visible", premium) end
			local rowGap = if phone then 5 else gap
			local k = if phone then 1 else cw / math.max(size.X, 1)
			local fit = auto:FindFirstChild("AutoFit")
			if fit then
				local was = fit.Scale
				fit.Scale = k
				local autoCorner = auto:FindFirstChildOfClass("UICorner")
				if autoCorner and was > 0.01 then autoCorner.CornerRadius = UDim.new(0, autoCorner.CornerRadius.Offset * was / k) end
			end
			local autoW = if phone then 104 else 110
			if fit then fit.Scale = 1 end
			auto.Size = UDim2.fromOffset(autoW, h)
			cw = autoW
			Layout.Set(auto, "Position", UDim2.new(0, (hud.cardLeft or edge) + cw / 2, 1, -(hud.cardUnder + cardSize.Y + rowGap + h / 2)))
		else
			Layout.Set(auto, "Position", UDim2.new(0, edge + w / 2, 1, -(bottom + h / 2)))
		end
	end
	-- (owner, 23 Oct) STOP (and EXERCISE above it) stack fully above the bottom-left boost row with a 10 px gap
	-- (ActiveBoostsClient's "BoostRowHeight": 0 = no boosts running)
	local function stopBottom(): number
		local boosts = Players.LocalPlayer:GetAttribute("BoostRowHeight")
		local reserve = if type(boosts) == "number" and boosts > 0 then boosts + 10 else 0
		return math.max(placed.stopBottom, reserve)
	end
	-- (22 Dec, GUI redo round 2) bottom-right: the rep count is the biggest thing on the screen, over one plate with the weight
	-- and CHANGE. With the plate list open both stand left of it (a phone hides the count then: the middle stays free).
	function hud.placeReadout()
		if not placed or not hud.readout then return end
		local inset = hud.plateReadoutInset
		local small = (MachineHud.LayoutMode()) == "phone"
		local right = placed.edge + (inset or 0)
		local plateH = if small then 48 else 50
		local readout = hud.readout
		Layout.Set(readout, "Position", UDim2.new(1, -right, 1, -placed.edge))
		local plate = readout:FindFirstChild("WeightPlate")
		local weightLine, reps = plate and plate:FindFirstChild("Weight"), readout:FindFirstChild("Reps")
		if not plate or not weightLine or not reps then return end
		local k = math.max(readout.AbsoluteSize.Y / math.max(readout.Size.Y.Offset, 1), 0.01)
		local change = hud.rackOpen.Visible
		local plateW = math.max(110, math.ceil(16 + weightLine.AbsoluteSize.X / k + (if change then 14 + 108 else 16)))
		Layout.Set(plate, "Size", UDim2.fromOffset(plateW, plateH))
		Layout.Set(plate:FindFirstChild("Divider"), "Visible", change)
		Layout.Set(hud.rackOpen, "Position", UDim2.new(1, -right, 1, -placed.edge))
		Layout.Set(hud.rackOpen, "Size", UDim2.fromOffset(plateW, plateH))
		Layout.Set(reps, "Position", UDim2.new(1, -4, 1, -(plateH + (if small then 40 else 34))))
		local count = not (inset and small)
		Layout.Set(reps, "Visible", count)
		Layout.Set(readout:FindFirstChild("Shade"), "Visible", count)
	end
	local function apply()
		if not placed then return end
		Layout.Set(rep, "Position", UDim2.new(1, -placed.repRight, 1, -placed.repBottom))
		hud.placeReadout()
		local repCorner = rep:FindFirstChildOfClass("UICorner")
		if repCorner then Layout.Set(repCorner, "CornerRadius", UDim.new(0, MachineHud.StackCorner)) end
		Layout.Set(pump, "Position", UDim2.new(1, -placed.repRight, 1, -(placed.repBottom + MachineHud.RepSize.Y + MachineHud.Gap)))
		placePanel() -- (STOP, EXERCISE, AUTO REP and the 2X EXP slab are placed there: they follow the top bar)
	end
	-- the first measurement from the real controls (on a PC: the corners) is kept for good
	local lastLogged = nil
	local function placeForInput()
		if placed and placed.final and placed.mode == MachineHud.LayoutMode() then
			apply()
			return
		end
		local result = measure()
		if result then
			placed = result
			apply()
			-- the F9 console line (once per change), so testers can say which layout they got
			local mode, reason = MachineHud.LayoutMode()
			local line = mode .. ", reason = " .. reason .. (if mode == "phone" and not (placed.final) then " (no jump button: fixed spot)" else "")
			if line ~= lastLogged then
				lastLogged = line
				print("[GYM ARC] HUD layout = " .. line)
			end
		end
	end
	hud.placeForInput = placeForInput
	Players.LocalPlayer:GetAttributeChangedSignal("BoostRowHeight"):Connect(function() if placed then apply() end end)
	-- (owner, 23 Oct) while the controls show, the card checks its spot every frame (AUTO TRAIN, the needs line and the
	-- controls settle a moment after you sit down; unchanged values cost nothing)
	game:GetService("RunService").Heartbeat:Connect(function()
		if gui.Enabled then placePanel() end
	end)
	local function screenChanged()
		placed = nil -- (a new screen size: work it out again)
		Layout.Dirty(placeForInput)
	end
	-- (12 Nov: the one global, debounced screen-size listener)
	Layout.OnViewport(screenChanged)
	Kit.OnScale(screenChanged)
	-- the input changed (a phone player plugs in a keyboard or a controller, or back): lay out again when the mode changes
	local function inputChanged()
		if placed and placed.mode ~= MachineHud.LayoutMode() then screenChanged() end
	end
	pcall(function() UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(inputChanged) end)
	UserInputService.LastInputTypeChanged:Connect(inputChanged)
	if IS_STUDIO then
		for _, name in ipairs({ "TestInput", "TestNoJump", "TestPhoneSize" }) do
			workspace:GetAttributeChangedSignal(name):Connect(function()
				placed = nil
				screenChanged()
			end)
		end
	end
	task.spawn(function() -- (until Roblox has made its touch controls; checks once a second, never while a spot is final)
		while true do
			if not (placed and placed.final) then placeForInput() end
			task.wait(1)
		end
	end)

	------------------------------------------------------------ helpers
	function hud.drawBarbell(_plates) end -- (no barbell drawing in this style)

	-- AUTO: hidden (Auto Lift isn't for sale), locked (quiet AUTO TRAIN with a lock: opens the shop), off (quiet AUTO
	-- TRAIN), on (gold AUTO ON)
	-- (7 Dec, payer-conversion; owner: the locked AUTO REP button "doesnt look tempting to be purchased": a plain blue bar,
	-- a small padlock, the name) AUTO REP is our best-selling pass and this button is where a kid feels "my thumb is tired".
	-- The locked button now SHOWS the pass working: a gold repeat loop turning slowly by itself (that is what AUTO REP does)
	-- with the lock on its corner, the name over one line of what it does ("Reps for you, hands-free"), and the real Robux
	-- price on the kit's green price tag (green = buy, as on the Store cards). A soft shine crosses it every 5 s (no flashing,
	-- off with reduced motion). Kid-safe: the real price, no "sale", no timer. Tap = the same AUTO REP card as before.
	local dressSpin, dressShine, dressPrice = nil, nil, nil
	local function dressLocked(button: GuiObject, on: boolean)
		on = on and MachineHud.LayoutMode() ~= "phone"
		local dress = button:FindFirstChild("LockedDress")
		local label, icon = button:FindFirstChild("Label"), button:FindFirstChild("Icon")
		if label then label.Visible = not on end
		if icon then icon.Visible = not on end
		if (button:GetAttribute("Dressed") == true) ~= on then
			button:SetAttribute("Dressed", on)
			lookScale = nil -- (keepLook sizes the button again: it is taller while dressed)
		end
		if not on then
			if dress then dress.Visible = false end
			return
		end
		if not dress then
			local z = button.ZIndex + 2
			-- (the button's UIPadding is 12 px each side: the dress spans the whole face)
			dress = New("Frame", { Name = "LockedDress", BackgroundTransparency = 1, Position = UDim2.fromOffset(-12, 0), Size = UDim2.new(1, 24, 1, 0), ZIndex = z, Parent = button })
			dress:SetAttribute("Glass", false)
			local clip = New("Frame", { Name = "Clip", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), ZIndex = z, Parent = dress },
				{ New("UICorner", { CornerRadius = UDim.new(0, MachineHud.StackCorner) }) })
			dressShine = New("Frame", { Name = "Shine", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(-0.3, 0.5), Size = UDim2.new(0.12, 0, 2.4, 0), Rotation = 20, ZIndex = z, Parent = clip }, {
				New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 1) }) }),
			})
			dressShine:SetAttribute("Glass", false)
			dressSpin = New("ImageLabel", { Name = "Spin", BackgroundTransparency = 1, Image = UIConfig.Icons["repeat"] or "", ImageColor3 = Color3.fromHex("#FFD24A"),
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.13, 0, 0.5, 0), Size = UDim2.fromScale(0.62, 0.62), SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ScaleType = Enum.ScaleType.Fit, ZIndex = z + 1, Parent = dress })
			dressSpin:SetAttribute("KeepColor", true)
			local lock = New("ImageLabel", { Name = "Lock", BackgroundTransparency = 1, Image = (UIConfig.Glyphs and UIConfig.Glyphs.lock) or UIConfig.Icons["lock"] or "",
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.19, 0, 0.78, 0), Size = UDim2.fromScale(0.34, 0.34), SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ScaleType = Enum.ScaleType.Fit, ZIndex = z + 2, Parent = dress })
			lock:SetAttribute("KeepColor", true)
			local title = Kit.Text({ Name = "Title", Text = "AUTO REP", Font = "Title", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0.26, 0, 0.06, 0), Size = UDim2.new(0.47, 0, 0.52, 0), ZIndex = z + 1, Parent = dress })
			Kit.Fit(title, 15, 10)
			local sub = Kit.Text({ Name = "Sub", Text = "Reps for you, hands-free", Font = "Strong", TextSize = 11, TextColor3 = Color3.fromHex("#D6E4FF"),
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0.26, 0, 0.56, 0), Size = UDim2.new(0.47, 0, 0.36, 0), ZIndex = z + 1, Parent = dress })
			sub:SetAttribute("AllowSmall", true)
			sub:SetAttribute("KeepColor", true)
			Kit.Fit(sub, 11, 8)
			-- the price: the Store's green price tag (lighter band on top, dark green edge, gloss)
			local tag = New("Frame", { Name = "PriceTag", BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.97, 0, 0.5, 0),
				Size = UDim2.new(0.25, 0, 0.62, 0), ZIndex = z + 1, Parent = dress }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#6CF04A"), Color3.fromHex("#0C8E28")) }),
				New("UIStroke", { Color = Color3.fromHex("#063A12"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
				New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 2), HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			tag:SetAttribute("Glass", false)
			pcall(function() Theme.Overlay(tag, "gloss", New("Folder", { Name = "Depth", Parent = tag }), 1) end)
			local robux = Pieces.Icon("robux", Color3.new(1, 1, 1), { Name = "Robux", LayoutOrder = 1, Size = UDim2.fromScale(0.62, 0.62), SizeConstraint = Enum.SizeConstraint.RelativeYY, ZIndex = z + 2, Parent = tag })
			robux:SetAttribute("KeepColor", true)
			dressPrice = Kit.Text({ Name = "Price", LayoutOrder = 2, Text = "", Font = "Number", TextSize = 14, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
				ZIndex = z + 2, Parent = tag })
			task.spawn(function()
				local t0, lastShine = os.clock(), -3
				local calm = Theme.ReducedMotion and Theme.ReducedMotion() or false
				while dress.Parent do
					game:GetService("RunService").RenderStepped:Wait()
					if dress.Visible and button.Visible and not calm then
						local t = os.clock() - t0
						dressSpin.Rotation = -(t * 90) % 360 -- (one slow turn every 4 s: it works by itself)
						if t - lastShine > 5 then
							lastShine = t
							dressShine.Position = UDim2.fromScale(-0.3, 0.5)
							Theme.Tween(dressShine, { Position = UDim2.fromScale(1.3, 0.5) }, 0.8)
						end
					end
				end
			end)
		end
		dress.Visible = true
		-- the real price (Roblox's live price when the Store has read it)
		local okM, Mon = pcall(require, script.Parent.Parent.Parent.Config.Monetization)
		local okP, ShopPrices = pcall(require, script.Parent.Parent.Parent.ShopPrices)
		local pass = okM and Mon.PassByKey and Mon.PassByKey.AutoLift
		local price = pass and ((okP and ShopPrices.Get(pass)) or pass.price)
		if dressPrice then dressPrice.Text = if price then Kit.Format(price) else "" end
	end
	function hud.setAuto(mode: string)
		local button = hud.autoButton
		local locked = mode == "off" or mode == "locked"
		button.Visible = locked or mode == "on" or mode == "owned"
		button:SetAttribute("LockedPass", locked)
		dressLocked(button, false)
		if not button.Visible then return end
		local icon = button:FindFirstChild("Icon")
		if mode == "on" then
			Kit.SetButton(button, "Gold", "Auto on")
			if icon then icon.Image = UIConfig.Icons["repeat"] icon.ImageColor3 = Color3.new(1, 1, 1) icon.Size = UDim2.fromOffset(18, 18) end
		elseif mode == "owned" then
			Kit.SetButton(button, "Quiet", "Auto train")
			if icon then icon.Image = UIConfig.Icons["repeat"] icon.ImageColor3 = Color3.new(1, 1, 1) icon.Size = UDim2.fromOffset(18, 18) end
		else
			-- (10 Nov playtest: non-owners read "AUTO TRAIN" as a free feature, then the store sold AUTO REP next to it =
			-- "scam". Non-owners now see what it is: the AUTO REP pass, with the lock.)
			-- (6 Dec, owner: AUTO REP (PASS) with a thin padlock = ugly) the name only + our drawn lock glyph (Config/UI.Glyphs)
			Kit.SetButton(button, if MachineHud.LayoutMode() == "phone" then "Flat" else "Quiet", "Auto Rep")
			if icon then
				icon.Image = (UIConfig.Glyphs and UIConfig.Glyphs.lock) or UIConfig.Icons["lock"]
				icon.ImageColor3 = Color3.fromHex("#FFD24A")
				icon.Size = UDim2.fromOffset(24, 24)
			end
		end
	end

	function hud.setAuto(mode: string) -- (look E: glass, one word)
		local button = hud.autoButton
		local locked = mode == "off" or mode == "locked"
		button.Visible = locked or mode == "on" or mode == "owned"
		button:SetAttribute("LockedPass", locked)
		button:SetAttribute("GlowWord", if mode == "on" then "Auto on" else "Auto")
	end

	-- PUMP: the gold bar follows the meter with the % on the right; full = the panel glows and pulses "TAP TO PUMP!"; while
	-- PUMPED it drains with the seconds left ("PUMPED x2", "6s") and glows.
	function hud.setPump(fill01: number, pumped: boolean, left: number?, now: number)
		local amount = math.clamp(fill01, 0, 1)
		setPumpBar(amount)
		local wave = 0.5 + 0.5 * math.sin(now * 7)
		if pumped then
			hud.pumpLabel.Text = "MAX PUMP!" -- (15 Dec, Silver's core: x1.5 while you keep repping)
			pumpPct.Text = math.ceil(left or 0) .. "s"
			Theme.SetGlow(pump, Colors.Gold, 0.2 + 0.35 * wave, 12)
			pumpScale.Scale = 1
		elseif amount >= 0.999 then
			hud.pumpLabel.Text = "TAP TO PUMP!"
			pumpPct.Text = "100%"
			Theme.SetGlow(pump, Colors.Gold, 0.15 + 0.5 * wave, 12)
			pumpScale.Scale = 1 + 0.03 * wave
		else
			hud.pumpLabel.Text = "PUMP"
			pumpPct.Text = math.floor(amount * 100 + 0.5) .. "%"
			Theme.SetGlow(pump, nil, nil, 12)
			pumpScale.Scale = 1
		end
	end

	-- (9 Dec, MOCK C) the PUMP badge + thin bar on REP follow the same meter
	-- (10 Dec, no REP button) they sit right above the bottom-left box now, and the box glows when the bar is full
	hud.pumpBadge.Parent = panel
	hud.pumpBadge.AnchorPoint = Vector2.new(0, 1)
	hud.pumpBadge.Position = UDim2.new(0, 6, 0, -12)
	hud.pumpBadge.Size = UDim2.new(1, -12, 0, 20)
	hud.repPumpBar.Parent = panel
	hud.repPumpBar.AnchorPoint = Vector2.new(0.5, 1)
	hud.repPumpBar.Position = UDim2.new(0.5, 0, 0, -4)
	hud.repPumpBar.Size = UDim2.new(1, -12, 0, 6)
	-- (10 Dec, owner: "do like power lifters bottom left card") ONE dark rounded box bottom-left, under the side buttons:
	-- a small "Stamina" caption, a thick rounded cyan bar (lightning left, "108 / 108" inside), then the coins (coin, the
	-- amount big in gold, a small green + that opens the Shop's Coins tab). No machine name, no BOOST line, no LOAD BEST
	-- (it is in the plate list). The old weight card and the stamina panel step aside while seated.
	do
		local LC = MachineHud.LiftCardSize
		local bold = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		local heavy = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
		local ink = Color3.fromHex("#1C1F22")
		local card = New("TextButton", { Name = "LiftCard", Text = "", AutoButtonColor = false, BackgroundColor3 = ink, BackgroundTransparency = 0.06, BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, edge, 1, -edge), Size = UDim2.fromOffset(LC.X, LC.Y), Parent = panelSlot }, {
		})
		require(script.Parent.Parent.GlowHud).Plate(card, true, nil, require(script.Parent.Parent.Glow).Colors.Legs) -- (22 Dec, GUI redo: the HUD's plate, STAMINA over PUMP)
		hud.liftCard = card
		local function txt(props, stroke)
			local l = New("TextLabel", props, { New("UIStroke", { Color = ink, Thickness = stroke or 1.4, Transparency = 0.05 }) })
			l.BackgroundTransparency = 1
			l:SetAttribute("KeepColor", true)
			return l
		end
		local caption = txt({ Name = "Caption", FontFace = heavy, Text = "STAMINA", TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(40, 8),
			Size = UDim2.new(1, -150, 0, 24), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3, Parent = card }, 1.2)
		Kit.Fit(caption, 18, 11)
		card.Activated:Connect(function()
			local player = Players.LocalPlayer
			if player:GetAttribute("StaminaRecovering") == true or player:GetAttribute("StaminaRefilling") == true then
				require(script.Parent.Parent.UIBus).StaminaOptions:Fire()
			end
		end)
		local track = New("Frame", { Name = "Bar", BackgroundColor3 = Color3.fromHex("#233437"), BorderSizePixel = 0, Position = UDim2.fromOffset(8, 21),
			Size = UDim2.new(1, -16, 0, 32), ZIndex = 2, Parent = card }, {
			New("UICorner", { CornerRadius = UDim.new(0, 3) }),
			New("UIStroke", { Color = Color3.fromHex("#090B0D"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		track.BackgroundColor3 = Color3.fromHex("#0F1215")
		local CYAN = Color3.fromHex("#4C9BF0") -- (22 Dec: stamina is blue, the Growth Spurt teal)
		local LOWRED = Color3.fromHex("#E8463C")
		local FX = { color = CYAN, low = false, last = nil, shaking = false }
		function FX.shake()
			if FX.shaking or (Theme.ReducedMotion and Theme.ReducedMotion()) then return end
			FX.shaking = true
			local base = card.Position
			task.spawn(function()
				for _, dx in ipairs({ 3, -3, 2, -2, 1, 0 }) do
					card.Position = base + UDim2.fromOffset(dx, 0)
					task.wait(0.033)
				end
				card.Position = base
				FX.shaking = false
			end)
		end
		local fill = New("Frame", { Name = "Fill", BackgroundColor3 = CYAN, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = track }, {
			New("UICorner", { CornerRadius = UDim.new(0, 3) }),
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.42, Color3.fromHex("#EEEEEE")),
				ColorSequenceKeypoint.new(0.46, Color3.fromHex("#C4C4C4")), ColorSequenceKeypoint.new(1, Color3.fromHex("#A8A8A8")) }) }),
		})
		-- (10 Dec, founder-approved PL details) a soft top shine on the fill: the kit's gloss overlay, nothing drawn
		local icons3D = UIConfig.Icon3D or {}
		New("ImageLabel", { Name = "Bolt", BackgroundTransparency = 1, Image = icons3D.zap or "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(13, 9),
			Size = UDim2.fromOffset(22, 22), ZIndex = 5, Parent = card })
		local barText = txt({ Name = "Value", FontFace = heavy, Text = "", RichText = true, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -13, 0, 8), Size = UDim2.fromOffset(120, 24), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5, Parent = card }, 1.4)
		New("ImageLabel", { Name = "Flame", BackgroundTransparency = 1, Image = icons3D.flame or "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(13, 64),
			Size = UDim2.fromOffset(22, 22), ZIndex = 5, Parent = card })
		local pumpWord = txt({ Name = "PumpWord", FontFace = heavy, Text = "PUMP", TextSize = 16, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(40, 63),
			Size = UDim2.fromOffset(54, 24), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = card }, 1.2)
		local pumpPct = txt({ Name = "PumpPct", FontFace = heavy, Text = "", TextSize = 16, TextColor3 = Color3.fromHex("#FFCA42"), AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -13, 0, 63), Size = UDim2.fromOffset(90, 24), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5, Parent = card }, 1.2)
		hud.pumpWord, hud.pumpPct = pumpWord, pumpPct
		New("ImageLabel", { Name = "Coin", BackgroundTransparency = 1, Image = (UIConfig.IconArt and UIConfig.IconArt.coin) or "", Position = UDim2.fromOffset(10, 62),
			Size = UDim2.fromOffset(30, 30), ScaleType = Enum.ScaleType.Fit, ZIndex = 3, Parent = card })
		local coinText = txt({ Name = "Coins", FontFace = heavy, Text = "0", TextSize = 25, TextColor3 = Color3.fromHex("#FFCA42"), TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(46, 63), Size = UDim2.new(1, -96, 0, 27), TextScaled = true, ZIndex = 3, Parent = card }, 1.6)
		local plus = New("TextButton", { Name = "AddCoins", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromHex("#2ECC55"), BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -9, 0, 62), Size = UDim2.fromOffset(32, 32), ZIndex = 3, Parent = card }, {
			New("UICorner", { CornerRadius = UDim.new(0, 7) }),
			New("UIStroke", { Color = Color3.fromHex("#14702C"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.84, 0.84, 0.84)) }),
		})
		txt({ Name = "Plus", FontFace = heavy, Text = "+", TextSize = 26, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, -1),
			ZIndex = 4, Parent = plus }, 1.4)
		do
			local pop = New("UIScale", { Parent = plus })
			plus.MouseButton1Down:Connect(function() pop.Scale = 0.9 end)
			plus.MouseButton1Up:Connect(function() Theme.Tween(pop, { Scale = 1 }, 0.12) end)
			plus.MouseLeave:Connect(function() pop.Scale = 1 end)
			plus.Activated:Connect(function() require(script.Parent.Parent.UIBus).OpenShop:Fire("Coins") end)
		end
		task.spawn(function()
			local ClientData = require(script.Parent.Parent.Parent.ClientData)
			local player = Players.LocalPlayer
			while true do
				task.wait(0.15)
				if card.Visible and card.AbsoluteSize.X > 0 then
					local data = ClientData.Get()
					if data then
						local max = player:GetAttribute("MaxStamina")
						if type(max) ~= "number" or max <= 0 then max = 100 end
						local now = math.clamp(data.stamina or 0, 0, max)
						local untilT = player:GetAttribute("EndlessStaminaUntil")
						local endless = type(untilT) == "number" and untilT > workspace:GetServerTimeNow()
						fill.Size = UDim2.fromScale(math.max(now / max, 0.001), 1)
						fill.Visible = now > 0.5
						-- (10 Dec, owner) under 25% the fill turns red and pulses gently (~1 Hz); above it, cyan again. Empty = one
						-- short shake of the card (±3 px, 0.2 s). Reduced Motion: the colour only.
						local ratio = now / max
						local low = not endless and (ratio < 0.25 or player:GetAttribute("StaminaRecovering") == true)
						local want = if endless then Colors.Gold elseif low then LOWRED else CYAN
						if want ~= FX.color then
							FX.color = want
							Theme.Tween(fill, { BackgroundColor3 = want }, 0.25)
						end
						FX.low = low
						-- (running out: the server refuses the rep under its cost and starts recovering, so the bar may stop just
						-- above 0: the shake comes on that moment, or on a real 0)
						local rec = player:GetAttribute("StaminaRecovering") == true
						if (FX.last and FX.last > 0.5 and now <= 0.5) or (FX.rec == false and rec) then FX.shake() end
						FX.last, FX.rec = now, rec
						local refilling = rec or player:GetAttribute("StaminaRefilling") == true
						caption.Text = if refilling and not endless then "RECOVERING..." else "STAMINA"
						barText.Text = if endless then "\u{221E}" else (math.floor(now + 0.5) .. '<font size="14" color="#B9BFC7"> / ' .. math.floor(max + 0.5) .. "</font>")
						local c = math.floor((data.coins or 0) + 0.5)
						if c == FX.coins then
							-- (no change: a count-up in progress keeps going)
						elseif FX.coins == nil or c < FX.coins or (Theme.ReducedMotion and Theme.ReducedMotion()) then
							if FX.coinTween then FX.coinTween:Cancel() FX.coinTween = nil end
							coinText.Text = Kit.Format(c)
						elseif c ~= FX.coinTo then
							-- (10 Dec, founder-approved PL details) a rise counts up over ~0.3 s with the kit's quiet tick
							FX.coinTo = c
							FX.coinNum = FX.coinNum or Instance.new("NumberValue")
							if not FX.coinHooked then
								FX.coinHooked = true
								FX.coinNum.Changed:Connect(function(v) coinText.Text = Kit.Format(math.floor(v + 0.5)) end)
							end
							if FX.coinTween then FX.coinTween:Cancel() end
							FX.coinNum.Value = FX.coins
							FX.coinTween = game:GetService("TweenService"):Create(FX.coinNum, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = c })
							FX.coinTween:Play()
							pcall(function() require(script.Parent.Parent.Parent.Audio).PlayUI("TabTick", { volume = 0.35 }) end)
						end
						if FX.coins and c > FX.coins and hud.cashPop then hud.cashPop(c - FX.coins) end -- (22 Dec: what this rep paid)
						FX.coins = c
					end
				end
			end
		end)
		game:GetService("RunService").Heartbeat:Connect(function()
			local fillNow = card:FindFirstChild("Fill", true)
			if not fillNow then return end
			if FX.low and card.Visible and not (Theme.ReducedMotion and Theme.ReducedMotion()) then
				fillNow.BackgroundTransparency = 0.32 * (0.5 - 0.5 * math.cos(os.clock() * 2 * math.pi))
			elseif fillNow.BackgroundTransparency ~= 0 then
				fillNow.BackgroundTransparency = 0
			end
		end)
		hud.pumpBadge.Visible = false -- (22 Dec: the card's own PUMP row says it)
		hud.repPumpBar.Parent = card
		local caption = card:FindFirstChild("Caption")
		local coin = card:FindFirstChild("Coin")
		coin.Visible = false
		coinText.Visible = false
		plus.Visible = false
		-- STAMINA: the bolt, the word, "82 / 108", a wide blue bar; under it PUMP: the flame, a gold bar, the %
		function hud.layoutLiftCard(phone: boolean)
			Layout.Set(track, "Position", UDim2.fromOffset(13, if phone then 35 else 36))
			Layout.Set(track, "Size", UDim2.new(1, -26, 0, if phone then 18 else 20))
			local rowY = if phone then 60 else 64
			Layout.Set(card:FindFirstChild("Flame"), "Position", UDim2.fromOffset(13, rowY + 1))
			Layout.Set(pumpWord, "Position", UDim2.fromOffset(40, rowY))
			Layout.Set(pumpPct, "Position", UDim2.new(1, -13, 0, rowY))
			local w = (hud.liftCardSize or MachineHud.LiftCardSize).X
			local left, room = 98, w - 98 - 64
			Layout.Set(hud.repPumpBar, "AnchorPoint", Vector2.new(0.5, 1))
			Layout.Set(hud.repPumpBar, "Position", UDim2.fromOffset(left + room / 2, rowY + 19))
			Layout.Set(hud.repPumpBar, "Size", UDim2.fromOffset(room, 14))
		end
		require(script.Parent.Parent.GlowHud).LiftCard(card, hud)
		panel.Visible = false
		panel:GetPropertyChangedSignal("Visible"):Connect(function() if panel.Visible then panel.Visible = false end end)
	end
	do
		local basePump = hud.setPump
		function hud.setPump(fill01: number, pumped: boolean, left: number?, now: number)
			basePump(fill01, pumped, left, now)
			local amount = math.clamp(fill01, 0, 1)
			hud.setRepPumpBar(amount)
			local wave = if MachineHud.LayoutMode() == "phone" then 0 else 0.5 + 0.5 * math.sin(now * 7)
			local call = pumped or amount >= 0.999
			hud.repPumpBar.Visible = not call
			hud.pumpWord.Size = UDim2.fromOffset(if call then 170 else 54, 24)
			hud.pumpWord.TextColor3 = if call then Color3.fromHex("#FFCA42") else Color3.new(1, 1, 1)
			if pumped then
				hud.pumpWord.Text = "MAX PUMP!"
				hud.pumpPct.Text = tostring(require(script.Parent.Parent.Parent.Config.Gains).Pump.Multiplier) .. "x GAINS"
			elseif call then
				hud.pumpWord.Text = require(script.Parent.Parent.ActiveRep).TapWord() .. " TO PUMP!"
				hud.pumpPct.Text = ""
			else
				hud.pumpWord.Text = "PUMP"
				hud.pumpPct.Text = if amount > 0.001 then math.floor(amount * 100 + 0.5) .. "%" else ""
			end
			if call then
				Theme.SetGlow(hud.liftCard, Colors.Gold, 0.2 + 0.35 * wave, 12)
			elseif hud.pumpGlow then
				Theme.SetGlow(hud.liftCard, nil, nil, 12)
			end
			hud.pumpGlow = call
		end
	end

	-- every tap: REP pops a little (the pulse part of its one UIScale, Theme.ButtonScale)
	function hud.tapPop()
		local pop = Theme.ButtonScale(rep).pulse
		pop.Value = 1.06
		Theme.Tween(pop, { Value = 1 }, 0.14)
	end

	-- the weight card slides in from the right (the bottom widgets come up with `stack`)
	function hud.show(on: boolean)
		if on then
			placeForInput()
			placePanel()
		end
		Players.LocalPlayer:SetAttribute("LiftHud", if on then true else nil) -- (22 Dec: the top bar and the boosts step aside: TopBar, ActiveBoostsClient)
		if not on then require(script.Parent.Parent.HudBottom).Dock(nil) end
		pcall(function() require(script.Parent.Parent.HudBottom).SetBarHidden(on) end) -- (10 Dec: the PL card shows stamina while seated)
		if not on then pcall(function() require(script.Parent.Parent.SideMenu).SetReserve(0) end) end
		Theme.Tween(panelSlot, { Position = on and UDim2.new() or MachineHud.PanelHidden })
	end


	-- (9 Dec, owner on v3491: "no reps counter"; STEP 1 "On-machine HUD", Power Lifters' "0 Reps / 20KG") ONE readout in
	-- the weight card: "12 REPS · 565 LB" on the weight's line. The set's count moves here from the REP button (one number on
	-- screen, never twice): MachineClient still writes hud.repsLabel ("x12"); this mirrors it and REP just says REP / CRITICAL.
	do
		local row = hud.weightNumber.Parent
		local repsNum = Kit.Text({ Name = "Reps", LayoutOrder = -3, Text = "0", Font = "Number", TextSize = 32,
			Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, Parent = row })
		Kit.Text({ Name = "RepsWord", LayoutOrder = -2, Text = "REPS", Font = "Number", TextSize = 12, TextColor3 = Colors.Muted,
			Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Parent = row })
		Kit.Text({ Name = "Dot", LayoutOrder = -1, Text = "·", Font = "Number", TextSize = 26, TextColor3 = Colors.Muted,
			Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, Parent = row })
		local repsPop = New("UIScale", { Name = "Pop", Parent = repsNum })
		hud.repsLabel.Visible = false
		local function syncReps()
			local n = tonumber((string.gsub(hud.repsLabel.Text, "%D", ""))) or 0
			local was = repsNum.Text
			repsNum.Text = tostring(n)
			if n > 0 and was ~= repsNum.Text then
				repsPop.Scale = 1.18
				Theme.Tween(repsPop, { Scale = 1 }, 0.18)
			end
		end
		hud.repsLabel:GetPropertyChangedSignal("Text"):Connect(syncReps)
		syncReps()
		local fit = New("UIScale", { Name = "FitLine", Parent = row })
		local fitting = false
		local function fitRow()
			if fitting then return end
			fitting = true
			task.defer(function()
				local k = panel.AbsoluteSize.X / math.max(panel.Size.X.Offset, 1)
				if k > 0 and row.AbsoluteSize.X > 0 then
					local natural = row.AbsoluteSize.X / k / math.max(fit.Scale, 0.01)
					local room = panel.Size.X.Offset - 20 - (if hud.minusButton.Visible or hud.plusButton.Visible then 64 else 0)
					local want = math.clamp(room / math.max(natural, 1), 0.55, 1)
					if math.abs(want - fit.Scale) > 0.01 then fit.Scale = want end
				end
				fitting = false
			end)
		end
		for _, t in ipairs(row:GetChildren()) do
			if t:IsA("TextLabel") then t:GetPropertyChangedSignal("Text"):Connect(fitRow) end
		end
		hud.minusButton:GetPropertyChangedSignal("Visible"):Connect(fitRow)
		hud.plusButton:GetPropertyChangedSignal("Visible"):Connect(fitRow)
		panelScale:GetPropertyChangedSignal("Scale"):Connect(fitRow)
		fitRow()
	end
	return hud
end

return MachineHud
