local function run()
-- ProgressClient: the Growth Spurt button in the right column (owner's final kit "BLACK + GOLD", mockup 01_hud) and the
-- short "you grew" moment when the body moves up a muscle tier (BodyService fires "Grew").
--  * The button (a card in the right column, one card at a time: RightColumn.Priority): when every group is at its goal,
--    the wide gold TAP TO GROW CTA ("GROWTH SPURT 2 READY" under it) with a glow that pulses, the first card to show; a
--    tap does the Growth Spurt (same action as the Physique screen's button). Before that it is a quiet dark card
--    "GROWTH SPURT 2" with how far you are ("62%"), shown only when no other card wants the spot; a tap opens Physique.
--    At 6'0" there is no card (owner, 14 Oct and again 15 Oct: the top bar's height reads "6'0" MAX", Stats has the greyed
--    "Max Growth Spurt reached" button).
--  * The next small goal (a new weight a few reps away, coins for the next weight, which group to train) is a hint in the
--    top band now and then (Notify.Hint), not text on the HUD.
--  * (prompt 20, 21 Oct) What the spurt still needs: "62% · Needs LEGS" on the card; a tap opens "Train next" (the
--    machines for those groups, GO = a glowing path there). On a machine a small card at the top left shows the same (the
--    right column folds there), and a hint says when the machine doesn't help ("Your legs are holding you back. Try the
--    Squat Rack."). When the spurt is ready a big READY TO GROW popup shows over everything, once.
--  * (prompt 21) At 6'0" the same card, strip, "Train next" window and popup are for the next Body Alter (Config.Alters):
--    "NEXT: VASCULAR · 62% · Needs LEGS", BODY ALTER READY with an ALTER button, then the transformation moment (camera
--    on you, a flash, the new skin, "ALTER 3: TANNED"). Past the last alter with textures: "MORE ALTERS SOON".
--    Body Alter transformations use Shared.VFX.AlterFX.
--    (Config.AlterThemes); nearby players see the flash ("AlterBurst").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Muscles = require(Config.Muscles)
local Machines = require(Config.Machines)
local Gains = require(Config.Gains)
local GrowthSpurts = require(Config.GrowthSpurts)
local Alters = require(Config.Alters)
local AlterThemes = require(Config.AlterThemes)
local Onboarding = require(Config.Onboarding)
local HallOfFame = require(Config.HallOfFame)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local RightColumn = require(Shared.UI.RightColumn)
local Notify = require(Shared.UI.Notify)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Audio = require(Shared.Audio)

local player = Players.LocalPlayer
local New, Colors = Theme.New, Theme.Colors

------------------------------------------------------------------------
-- The card
------------------------------------------------------------------------
local UIBus = require(Shared.UI.UIBus)
local AlterFX = require(Shared.VFX.AlterFX)
local GrowthFX = require(Shared.VFX.GrowthFX) -- (28 Oct) the Growth Spurt transformation: the body grows taller on screen
local ReadyGlow = require(Shared.UI.ReadyGlow)
local SmallWin = require(Shared.UI.SmallWin) -- (10 Dec, Batch 3 small win: the NEXT card's nearest-reward line)
local TILE_H = 48 -- (owner, 22 Oct: 10% taller)
-- (prompt 91, 1 Nov night) the NEXT YOU card sits right under this one, in the same holder (Shared/UI/FutureYou)
local FutureYou = require(Shared.UI.FutureYou)
local holder = New("Frame", { Name = "GrowthSpurt", Size = UDim2.fromOffset(RightColumn.Width, TILE_H + 6 + FutureYou.Height), BackgroundTransparency = 1, Visible = false })
local tile = Theme.Button("Gold", { Name = "Tile", Size = UDim2.new(1, 0, 0, TILE_H), Parent = holder }, {})
local future = FutureYou.Attach(holder, TILE_H + 6)
-- (3 Nov, GEM update prompt item 2c) Alter 15-19 after the update: the NEXT card stays the next alter's card and a slim
-- HALL OF FAME bar above it says the Hall of Fame is there too (tap = the ENTER NOW / KEEP GOING choice, HallChoiceClient).
-- (owner, 4 Nov RESTYLE: "ugly"; "must match the right-column cards (dark glass, thin coloured border), in gold") the kit's
-- own HUD card (Theme.Button "Quiet", like NEXT YOU) at half the NEXT card's height, its border gold (#FFC83A); the words
-- in the column's card-title font (Kit "Title" clean italic, no stroke, like TODAY'S QUEST / NEXT: ALTER): "HALL OF FAME"
-- white + "+1★" gold, the % in the alter card's number font in gold; the progress = a thin gold bar along the bottom edge
-- (no full fill). At 100%: "HALL OF FAME READY", the border glows and the bar pulses (the kit's ReadyGlow). Same tap.
local HALL_STRIP_H = math.floor(TILE_H / 2)
local HALL_GAP = 4
local HALL_GOLD = Color3.fromHex("#FFC83A")
local hallStripOn = false
local hallStrip = Theme.Button("Quiet", { Name = "HallStrip", Size = UDim2.new(1, 0, 0, HALL_STRIP_H), Position = UDim2.fromOffset(0, 0), Visible = false,
	Parent = holder }, {})
-- (6 Dec, owner: "the hall of fame ready button dont match at all with the other one in the bottom") the same dark Chrome
-- card as the NEXT card under it (styleTile "Quiet" + Chrome), not the blue Quiet plate
hallStrip:SetAttribute("Chrome", true)
Theme.SetButtonStyle(hallStrip, "Quiet")
-- (the NEXT card is the same blue Quiet plate underneath; it reads dark because its alter art + a black shade cover the
-- whole face, AlterArt below. The strip gets the same kind of cover: a dark graphite face clipped to the same corners,
-- under the button's own gloss, its words and bar on top)
New("CanvasGroup", { Name = "HallFace", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
	ZIndex = hallStrip.ZIndex, Parent = hallStrip }, {
	New("UICorner", { CornerRadius = UDim.new(0, 10) }),
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#2A2C33"), Color3.fromHex("#0F1014")) }),
	New("Frame", { Name = "Warm", BackgroundColor3 = Color3.fromHex("#FFC83A"), BackgroundTransparency = 0.9, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, {
		New("UIGradient", { Transparency = NumberSequence.new(1, 0) }),
	}),
})
local HALL_Z = hallStrip.ZIndex + 3
local hallStripText = Kit.Text({ Name = "Label", Text = "", Font = "Title", KeepItalic = true, Stroke = false, TextSize = 12, RichText = true,
	TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -62, 1, -3),
	ZIndex = HALL_Z, Parent = hallStrip })
hallStripText:SetAttribute("KeepColor", true)
Kit.Fit(hallStripText, 12, 9)
local hallStripPct = Kit.Text({ Name = "Percent", Text = "", Font = "Number", TextSize = 14, TextColor3 = Colors.Gold, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -9, 0, 0), Size = UDim2.new(0, 48, 1, -3), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = HALL_Z, Parent = hallStrip })
hallStripPct:SetAttribute("KeepColor", true)
-- the thin gold progress bar along the bottom edge (a dark track, the gold fill)
local hallTrack = New("Frame", { Name = "Track", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 9, 1, -3), Size = UDim2.new(1, -18, 0, 3), ZIndex = HALL_Z, Parent = hallStrip },
	{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
local hallFill = New("Frame", { Name = "Fill", BackgroundColor3 = HALL_GOLD, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), ZIndex = HALL_Z + 1,
	Parent = hallTrack }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
Kit.PaintFill(hallFill, HALL_GOLD) -- (7 Dec: the kit's bar fill)
local LiveEvents = require(Config.LiveEvents)
-- the choice is on: the GEM update is out and this save is at Alter 15 or past it
local function gemChoice(data): boolean
	local highest = type(data.alter) == "table" and tonumber(data.alter.highest) or 0
	return LiveEvents.Unlocked("GemAlters") and HallOfFame.IsOpen() and highest >= HallOfFame.RequiredAlter

end
UIBus.SpurtTile = tile -- (prompt 68: the tutorial's Goal step points at it)
local tileText = Kit.Text({ Name = "Grow", Text = "TAP TO GROW", Font = "Title", TextSize = 18, Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 22), Parent = tile })
Kit.Fit(tileText, 18, 11) -- ("MAX GROWTH SPURT" fits the card)
local tileLabel = Kit.Text({ Name = "Label", Text = "", Font = "Title", TextSize = 11, Upper = true, Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 13), Parent = tile })
tileLabel:SetAttribute("AllowSmall", true) -- (7 Dec, phone: the Hall of Fame line was cut off) shrinks to fit the card
Kit.Fit(tileLabel, 11, 9)
-- (prompt 45, mockup 05_hud_dark_chunky) ready: a taller card, TAP TO GROW big and chunky with the line under it
local READY_H = 68 -- (owner, 22 Oct: 10% taller)
local bigText = Kit.Text({ Name = "Big", Text = "TAP TO GROW", Font = "Chunky", TextSize = 28, Position = UDim2.fromOffset(6, 7), Size = UDim2.new(1, -12, 0, 32),
	Visible = false, Parent = tile })
Kit.Fit(bigText, 28, 16)
local growArt -- (below)
-- (26 Nov, pro UI study: one goal on screen) in alter mode this card already names the next goal, so the NEXT YOU card
-- under it (a second "next" card) hides; it stays for the height stops, where it shows the reason to grind
local futureOn = true
local function setReadyLook(on: boolean)
	bigText.Visible = on
	tileText.Visible = not on
	if growArt then growArt.Visible = on end
	tile.Size = UDim2.new(1, 0, 0, if on then READY_H else TILE_H)
	-- (3 Nov) the slim Hall of Fame bar ABOVE the card when it shows (the card moves down by the bar + the gap)
	local base = if on then READY_H else TILE_H
	local top = if hallStripOn then HALL_STRIP_H + HALL_GAP else 0
	hallStrip.Visible = hallStripOn
	hallStrip.Position = UDim2.fromOffset(0, 0)
	tile.Position = UDim2.fromOffset(0, top)
	holder.Size = UDim2.fromOffset(RightColumn.Width, top + base + (if futureOn then 6 + FutureYou.Height else 0))
	future.frame.Visible = futureOn
	future.frame.Position = UDim2.fromOffset(0, top + base + 6)
	bigText.Position = UDim2.fromOffset(6, if on then 12 else 7)
	bigText.Size = UDim2.new(1, -12, 0, if on then 26 else 32)
	tileLabel.Position = UDim2.fromOffset(0, if on then 40 else 26)
	tileLabel.TextSize = if on then 13 else 11
	tileLabel.Size = UDim2.new(1, 0, 0, if on then 15 else 13)
end
-- (prompt 31) "NEXT: TANNED" wears the next alter's theme (Config.AlterThemes, prompt 22): a dark base in its colour, its
-- accent edge, a thin strip of its background art along the bottom, the name in its title gradient; the progress "55%"
-- in white top-right and "TAP FOR WHAT TO TRAIN" small and gray. It changes by itself for each next alter.
-- (owner, 23 Oct) the art covers the WHOLE card behind everything (Crop, clipped to the rounded corners by a CanvasGroup),
-- under a dark gradient (55% black on the left behind the words, 25% on the right); it drifts slowly sideways (~20 s
-- loop; still with Reduced Motion on). (`alterStrip` is that whole-card layer; the name stays from the thin strip it was.)
local alterStrip = New("CanvasGroup", { Name = "AlterArt", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1), ZIndex = tile.ZIndex, Visible = false, Parent = tile }, { New("UICorner", { CornerRadius = UDim.new(0, 10) }) }) -- (4 Dec: one outline, see the strip)
local alterArt = New("ImageLabel", { Name = "Art", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.16, 1), Parent = alterStrip })
-- (prompt 57) a wash of the alter's colour over a dark art (AlterThemes pillWash; SHREDDED) and the shade's strength per alter
-- (pillShade), so every alter's art shows about as much as PUMPED's
local alterWash = New("Frame", { Name = "Wash", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
	ZIndex = 2, Parent = alterStrip })
local alterShade = New("UIGradient", { Transparency = NumberSequence.new(0.45, 0.75) })
New("Frame", { Name = "Shade", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = alterStrip }, { alterShade })
-- (owner, 23 Oct) READY: the same pill and the art drifts a bit faster (alterReadyColor set by setAlterLook; nil =
-- progressing). (prompt 57) The pill's outline is the HUD cards' own (chrome: 1.5 px, solid) tinted in the next alter's
-- colour, no gold; READY = that outline does the ready glow (Shared/UI/ReadyGlow: a soft glow breathing behind the pill
-- and a highlight travelling round the outline), still in the alter's colour. (prompt 58) The GROWTH SPURT card the same,
-- in GROW_ACCENT (the gold of the TAP TO GROW button).
local alterReadyColor: Color3? = nil
local GROW_ACCENT = Colors.Gold
-- a card's outline in `color` (nil = the plain chrome outline), glowing when ready; the glow is made on first use (the
-- outline is the card's own Border, from its style). (prompt 58: the machine strip uses it too)
local function outliner(target: GuiObject, pad: number)
	local glow = nil
	return function(color: Color3?, ready: boolean)
		local edge = target:FindFirstChild("Border")
		if not (edge and edge:IsA("UIStroke")) then return end
		if not glow then
			if not color then return end
			-- (the glow goes one layer under the card: at layer 1 they'd tie and the glow could cover the card)
			if target.ZIndex < 2 then target.ZIndex = 2 end
			glow = ReadyGlow.New(target, { stroke = edge, pad = pad, steady = true })
		end
		glow:Set(color ~= nil and ready, color or Colors.Outline)
	end
end
local cardOutline = outliner(tile, 16)
-- (4 Nov RESTYLE) the HALL OF FAME bar: its gold border (and at 100% the kit's ready glow), the words, the thin bar
local hallOutline = outliner(hallStrip, 10)
local hallReadyNow = false
local function setHallBar(starsText: string, share: number)
	share = math.clamp(share, 0, 1)
	local ready = share >= 1
	hallFill.Size = UDim2.fromScale(share, 1)
	hallStripText.Text = if ready then "HALL OF FAME READY" else "HALL OF FAME <font color=\"#FFC83A\">" .. starsText .. "</font>"
	hallStripText.Size = UDim2.new(1, if ready then -18 else -62, 1, -3)
	hallStripPct.Visible = not ready
	hallStripPct.Text = math.floor(share * 100) .. "%"
	hallReadyNow = ready
	hallOutline(HALL_GOLD, ready)
end
UIBus.SetHallBarForTest = if game:GetService("RunService"):IsStudio() then setHallBar else nil -- (Studio screenshots)
-- at 100% the bar pulses with the border's glow
task.spawn(function()
	local t = 0
	while hallStrip.Parent do
		t += 1 / 20
		if hallReadyNow and hallStrip.Visible and not Theme.ReducedMotion() then
			hallFill.BackgroundTransparency = 0.35 * (0.5 + 0.5 * math.sin(t * 4))
		elseif hallFill.BackgroundTransparency ~= 0 then
			hallFill.BackgroundTransparency = 0
		end
		task.wait(1 / 20)
	end
end)
task.spawn(function()
	local phase, last = 0, os.clock()
	while alterStrip.Parent do
		local now = os.clock()
		local dt = now - last
		last = now
		local still = Theme.ReducedMotion()
		phase += dt * 2 * math.pi / (if alterReadyColor then 9 else 20)
		if alterStrip.Visible and holder.Parent and not still then
			alterArt.Position = UDim2.fromScale(0.5 + 0.07 * math.sin(phase), 0.5)
		else
			alterArt.Position = UDim2.fromScale(0.5, 0.5)
		end
		task.wait(1 / 20)
	end
end)
-- the small gold "!" chip in the %'s place when ready
local readyChip = New("Frame", { Name = "ReadyChip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -9, 0, 6), Size = UDim2.fromOffset(18, 18),
	BackgroundColor3 = Colors.Gold, Visible = false, ZIndex = tile.ZIndex + 4, Parent = tile }, {
	New("UICorner", { CornerRadius = UDim.new(1, 0) }),
	New("UIStroke", { Color = Colors.Outline, Thickness = 1.5 }),
})
Kit.Text({ Name = "Bang", Text = "!", Font = "Chunky", TextSize = 13, TextColor3 = Colors.Ink, Stroke = false, Size = UDim2.fromScale(1, 1), ZIndex = tile.ZIndex + 5,
	Parent = readyChip }):SetAttribute("KeepColor", true)
local alterPct = Kit.Text({ Name = "Pct", Text = "", Font = "Number", TextSize = 15, TextColor3 = Colors.Text, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 4), Size = UDim2.fromOffset(46, 22), TextXAlignment = Enum.TextXAlignment.Right, Visible = false, Parent = tile })
alterPct:SetAttribute("KeepColor", true)
local titleGradient = New("UIGradient", { Name = "AlterTitle", Rotation = 90, Enabled = false, Parent = tileText })
-- (owner, 23 Oct: no bicep icon on this pill, only the alter's art and the words; the icons stay in the panels)
for _, words in ipairs({ tileText, tileLabel, bigText, alterPct }) do words.ZIndex = tile.ZIndex + 4 end
local function setAlterLook(theme, percent: number?, ready: boolean?)
	local on = theme ~= nil
	alterReadyColor = if on and ready then theme.accent else nil
	readyChip.Visible = on and ready == true
	titleGradient.Enabled = on and not ready
	alterStrip.Visible = on
	alterPct.Visible = on and not ready
	cardOutline(if on then theme.accent else nil, ready == true)
	tileText.Position = UDim2.fromOffset(8, 4)
	tileLabel.Position = UDim2.fromOffset(if on then 4 else 0, tileLabel.Position.Y.Offset)
	tileLabel.Size = UDim2.new(1, if on then -4 else 0, 0, tileLabel.Size.Y.Offset)
	tileText.Size = UDim2.new(1, if on then -60 else -16, 0, 22)
	tileText.TextXAlignment = if on then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
	if not on then return end
	-- (owner, 23 Oct, chrome reset) the card stays dark graphite (prompt 57: its chrome outline in the alter's colour,
	-- cardOutline above); the name keeps its alter gradient, the strip its art
	local shade = theme.pillShade or { 0.45, 0.75 }
	alterShade.Transparency = NumberSequence.new(shade[1], shade[2])
	alterWash.BackgroundColor3, alterWash.BackgroundTransparency = theme.accent, theme.pillWash or 1
	if theme.bg then
		alterArt.Image, alterArt.BackgroundTransparency = theme.bg, 1
	else
		alterArt.Image, alterArt.BackgroundTransparency, alterArt.BackgroundColor3 = "", 0, theme.accent:Lerp(theme.base, 0.4)
	end
	tileText.TextColor3 = if ready then theme.accent else Color3.new(1, 1, 1)
	local stroke = tileText:FindFirstChild("TextStroke")
	if stroke then stroke.Color, stroke.Transparency, stroke.Thickness = Colors.Outline, if ready then 0 else 0.5, if ready then 1.5 else 1 end
	titleGradient.Color = ColorSequence.new(theme.title[1], theme.title[2])
	alterPct.Text = (percent or 0) .. "%"
	alterPct.TextColor3 = Colors.Gold
	tileLabel.TextColor3 = if ready then Color3.new(1, 1, 1) else Color3.fromHex("#9A97A0")
end

-- (owner, 23 Oct, chrome reset) the card's look: chrome, dark graphite, clean italic words. (prompts 57 / 58) No gold
-- outline any more: the HUD cards' own outline tinted in the card's colour (cardOutline: the next alter's, or GROW_ACCENT
-- for a Growth Spurt), and READY = that outline glows (TAP TO GROW is the same card, taller, its words in GROW_ACCENT).
local function styleTile(style: string, chrome: boolean)
	tile:SetAttribute("Chrome", chrome or nil)
	Theme.SetButtonStyle(tile, style)
end
tileLabel.RichText = true
-- (owner, 4 Nov, phone screenshot: "76% · NEEDS BACK, SHOUL" ran past both edges of the card) the line stays inside the card
tileLabel.TextTruncate = Enum.TextTruncate.AtEnd
tileLabel.ClipsDescendants = true
local GOLD_HEX = "#" .. Colors.Gold:ToHex()

-- (owner, 15 Oct: always shown under the one priority card; it had vanished behind Today's Quest)
-- The compact growth strip below is the right-column growth card.
local started = false -- (shown after the data is in)

-- (prompt 57, owner 23 Oct) no "Finish faster: Shake Bundle >" upsell lines on the HUD any more (they were under this card
-- and the machine strip, prompt 12)

-- (prompt 57) READY: the same dark card, taller: "GROWTH SPURT 2" big white stroked, "TAP TO GROW" small in the growth colour
-- under it, both upright (not italic), fixed sizes that fit on a 667x375 phone; a faint upward arrow fills the right side
local UPRIGHT = require(game:GetService("ReplicatedStorage").Shared.UI.UIFonts).Number
growArt = New("ImageLabel", { Name = "GrowArt", BackgroundTransparency = 1, Image = require(Config.UI).Icons["arrow-big-up"] or "", ImageColor3 = Colors.Gold,
	ImageTransparency = 0.82, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(58, 58), Visible = false,
	ZIndex = tile.ZIndex + 1, Parent = tile })

------------------------------------------------------------------------
-- Progress + goals
------------------------------------------------------------------------
local currentMachine = nil -- the machine the player is on (MachineState)
local ready = false

local function spurtProgress(data)
	local trainable = Machines.TrainableMuscles(data.growthSpurts)
	local progress = GrowthSpurts.Progress(data, Muscles.Groups, trainable)
	if progress.maxed and Alters.Enabled ~= false then -- (14 Dec replan: alters off = GS25 is the top)
		-- (prompt 21) at 6'0": the next Body Alter (maxed = nothing to work toward: the next alter isn't out yet)
		progress = Alters.Progress(data, Muscles.Groups, trainable)
		progress.alter = true
		progress.maxed = progress.locked
	end
	local have, need = GrowthSpurts.Amounts(progress, Muscles.Groups)
	return progress, have, need
end

-- Reps of `machine` (at the tier the player lifts now) until its main muscle reaches `level`.
local function repsToLevel(data, machine, level)
	local main = data.muscles[machine.muscles[1].id]
	local need = -main.xp
	for l = main.level, level - 1 do need += Muscles.XpToNext(l) end
	local tierIndex = Machines.LiftTier(machine, data.machines[machine.id], main.level, require(Shared.Config.PlateTiers).Access(data))
	local perRep = Gains.PerRep(data, machine, tierIndex, player:GetAttribute("GainsBoost"), player:GetAttribute("GainsPass") or 1)[machine.muscles[1].id] or 1
	return math.max(1, math.ceil(need / math.max(perRep, 0.01)))
end

-- The next small goal for a machine: a heavier weight.
local function machineGoal(data, machine)
	local progress = data.machines[machine.id]
	local level = data.muscles[machine.muscles[1].id].level
	local owned = require(Shared.Config.PlateTiers).Owned(data)
	local usable = Machines.UsableTier(machine, progress, level, require(Shared.Config.PlateTiers).Access(data, owned))
	local nextTier = machine.tiers[usable + 1]
	if not nextTier then return nil end
	if nextTier.plateTier and nextTier.plateTier > owned then return nil end -- (7 Nov part 9: bought plates, not a training goal)
	local weight = Machines.WeightText(nextTier)
	if level < nextTier.unlockLevel then
		if machine.trains == "Stamina" then -- (running trains stamina: the faster speeds unlock with leg training)
			return "Train " .. Muscles.ById[machine.muscles[1].id].name .. " to unlock " .. weight
		end
		local reps = repsToLevel(data, machine, nextTier.unlockLevel)
		return reps .. (reps == 1 and " rep" or " reps") .. " to unlock " .. weight
	end
	return weight .. " is ready: press + on the panel" -- (weights are free, owner 14 Oct)
end

-- The open machines that train a group (their main muscle is in it), one per machine type; then up to 2 dumbbell
-- exercises (prompt 32: before Growth Spurt 2 the arms only have dumbbells).
local DUMBBELLS_SHOWN = 2
local function machinesFor(data, groupId)
	local list, dumbbells, seen = {}, {}, {}
	for _, machine in ipairs(Machines.List) do
		local open = data.growthSpurts >= Machines.OpenAt(machine) and machine.gym ~= "Seasonal"
		if open and machine.trains ~= "Stamina" and not seen[machine.id] and Muscles.ById[machine.muscles[1].id].group == groupId then
			seen[machine.id] = true
			table.insert(machine.dumbbell and dumbbells or list, machine)
		end
	end
	for i = 1, math.min(DUMBBELLS_SHOWN, #dumbbells) do table.insert(list, dumbbells[i]) end
	-- (owner, 1 Nov: "make it so that those things only show for the exercises for the gym u are in. and if ... core dont
	-- exist in the gym ur in, show core exercise from the previous best gym") only the gym you're standing in (Town.AreaOf;
	-- the Strongman Yard counts as the Powerlifting Gym, the starter dumbbells as the Starter Gym); a group that gym can't
	-- train: the best other gym you have open that can (the latest to open, Machines.GymUnlock). Outside: the best gym.
	local okTown, Town = pcall(require, Shared.Config.Town)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local area = if okTown and root then Town.AreaOf(root.Position) else "Town"
	if area == "Strongman" then area = "Powerlifting" end
	local function gymOf(machine)
		if machine.gym == "Dumbbell" then return "Starter" end
		return machine.gym
	end
	local here = {}
	for _, machine in ipairs(list) do if gymOf(machine) == area then table.insert(here, machine) end end
	if #here > 0 then return here end
	local bestGym, bestAt = nil, -1
	for _, machine in ipairs(list) do
		local at = Machines.GymUnlock[gymOf(machine)] or 0
		if at > bestAt then bestGym, bestAt = gymOf(machine), at end
	end
	local best = {}
	for _, machine in ipairs(list) do if gymOf(machine) == bestGym then table.insert(best, machine) end end
	return if #best > 0 then best else list
end

local function goalText(data, progress)
	if progress.maxed or progress.ready then return "" end
	if currentMachine then
		local goal = machineGoal(data, currentMachine)
		if goal then return goal end
	end
	-- the group furthest from the goal, and a machine that trains it
	local lowest, lowestLevel = nil, math.huge
	for _, group in ipairs(Muscles.Groups) do
		local level = progress.groups[group.id]
		if level < progress.required and level < lowestLevel then lowest, lowestLevel = group, level end
	end
	if not lowest then return "" end
	local machine = machinesFor(data, lowest.id)[1]
	if machine then
		return "Next: " .. lowest.name .. (machine.dumbbell and (" with the " .. machine.name .. " (dumbbells)") or (" on the " .. machine.name))
	end
	return "Next: train " .. lowest.name
end

------------------------------------------------------------------------
-- What the Growth Spurt still needs (prompt 20, 21 Oct: the bar got stuck at 78% / 96% and nothing said which muscles
-- were missing). The groups under the goal, furthest behind first; the card, the machine strip and the stamina bar's
-- "Recovering" line name the first two ("Needs LEGS, BACK"), and the Body Map colors them red.
------------------------------------------------------------------------
local NEEDS_SHOWN = 2
local function missingGroups(progress)
	local list = {}
	if progress.maxed or progress.ready then return list end
	for index, group in ipairs(Muscles.Groups) do
		local level = progress.groups[group.id] or 0
		if level < progress.required and (not progress.goalGroups or progress.goalGroups[group.id]) then table.insert(list, { group = group, share = level / math.max(progress.required, 1), index = index }) end
	end
	-- (10 Nov playtest: the window said "chest and arms are furthest behind" while the card said "NEEDS CORE, LEGS":
	-- equal shares sorted in a random order each call. Ties now keep the groups' own order, so both always agree.)
	table.sort(list, function(a, b)
		if not progress.goalGroups and math.abs(a.share - b.share) > 1e-6 then return a.share < b.share end
		return a.index < b.index
	end)
	return list
end

-- Only groups clearly behind the best one are named (at the start of a spurt every group is at 0%: nothing to single out).
local BEHIND = 0.15
local function needsText(missing, progress): string
	local best = 0
	for _, group in ipairs(Muscles.Groups) do best = math.max(best, math.min((progress.groups[group.id] or 0) / math.max(progress.required, 1), 1)) end
	local names = {}
	for _, item in ipairs(missing) do
		if #names < NEEDS_SHOWN and item.share <= best - BEHIND then table.insert(names, string.upper(item.group.name)) end
	end
	return table.concat(names, ", ")
end


-- does this machine train any of these groups (main or a real secondary muscle)?
local function helps(machine, missing): boolean
	for _, entry in ipairs(machine.muscles) do
		if (entry.share or 1) >= Machines.GoalShare then
			local group = Muscles.ById[entry.id].group
			for _, item in ipairs(missing) do
				if item.group.id == group then return true end
			end
		end
	end
	return false
end

------------------------------------------------------------------------
-- The "what to train" window: the missing groups, their machines, and a GO button each (a glowing path to the nearest
-- free one, Shared/UI/GuidePath; it goes away when you get on that machine; a dumbbell exercise leads to the nearest free
-- dumbbell Train spot).
------------------------------------------------------------------------
local GuidePath = require(Shared.UI.GuidePath)
local needsModal = Kit.Modal({ name = "SpurtNeeds", title = "Train next", width = 520, height = 262, displayOrder = 34, icon = "dumbbell", allowWhileTraining = true })
local needsIntro = Kit.Text({ Name = "Intro", Text = "", Font = "Strong", TextSize = 14, Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Left,
	Parent = needsModal.body })
-- (owner, 22 Oct) the rows scroll in a fixed-height list; SEE YOUR PHYSIQUE has its own strip under it (never over a row)
local STRIP_H = 44
local needsList = New("ScrollingFrame", { Name = "List", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 26),
	Size = UDim2.new(1, 0, 1, -(26 + STRIP_H + 10)), ClipsDescendants = true, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y, Parent = needsModal.body }, {
	Theme.List(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top),
})
local physiqueButton = Kit.Button("Quiet", "See your physique", { Name = "Physique", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1),
	Parent = needsModal.body }, { height = STRIP_H, textSize = 14 })
physiqueButton.Activated:Connect(function()
	needsModal.close()
	UIBus.OpenStats:Fire("Muscles")
end)

-- (22 Oct, owner: every GO TO button teleports) a short fade, the server puts you in front of the nearest free one (off
-- your machine first; GoToService), its gold outline for a few seconds. If the teleport can't happen: the glowing path.
local function goTo(machine)
	needsModal.close()
	Audio.PlayUI("Click")
	task.spawn(function()
		local moved = GuidePath.Teleport(machine.id)
		GuidePath.Show(machine.id, "Needs")
		local place = if machine.dumbbell then "dumbbells (" .. machine.name .. ")" else machine.name
		if not moved then Notify.Hint("Follow the glowing dots to the " .. place .. ".") end
		local shownAt = os.clock()
		local keep = if moved then 8 else 120
		task.delay(keep, function() -- (never left on forever)
			if os.clock() - shownAt >= keep - 1 then GuidePath.Hide("Needs") end
		end)
	end)
end

-- (22 Dec) Physique's TRAIN button: straight to the best machine for this group (the same trip as GO in "Train next")
function UIBus.GoTrain(group: string)
	local data = ClientData.Get()
	local machine = data and machinesFor(data, group)[1]
	if machine then goTo(machine) else UIBus.OpenStats:Fire("Muscles") end
end

local function openNeeds()
	local data = ClientData.Get()
	if not data or not data.muscles then return end
	local progress = spurtProgress(data)
	-- (2 Nov) after Alter 15: the HALL OF FAME GOAL's groups (it said "Nothing left to train")
	local hof = if progress.maxed and HallOfFame.Training(data) then HallOfFame.GoalProgress(data) else nil
	local missing = missingGroups(hof or progress)
	for _, child in ipairs(needsList:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	needsModal.setTitle(if hof then "Hall of Fame goal" elseif progress.alter then "Alter " .. progress.next .. ": " .. Alters.Get(progress.next).name else "Growth Spurt " .. (data.growthSpurts + 1))
	if #missing == 0 then
		needsIntro.Text = if progress.ready then (if progress.alter then "Every muscle group is ready. Tap ALTER!" else "Every muscle group is ready. Tap TAP TO GROW!")
			else "Nothing left to train for now."
	else
		local names = {}
		for i = 1, math.min(NEEDS_SHOWN, #missing) do table.insert(names, string.lower(missing[i].group.name)) end
		needsIntro.Text = "Your " .. table.concat(names, " and ") .. (#names == 1 and " is" or " are") .. " furthest behind. Train:"
	end
	local order = 0
	for i = 1, math.min(NEEDS_SHOWN, #missing) do
		local group = missing[i].group
		for _, machine in ipairs(machinesFor(data, group.id)) do
			order += 1
			local row = Theme.Panel({ Name = machine.id, LayoutOrder = order, Piece = "hud_box", Size = UDim2.new(1, -8, 0, 50), Parent = needsList })
			-- (10 Dec, MASTER step 2: "replace the plain red 'CORE' text tag") the group's name as plain outlined text in its own
			-- colour (Config/HudIcons.MuscleGroups), no plate
			local groupTint = Colors.Red
			pcall(function()
				local g = require(Shared.Config.HudIcons).MuscleGroups[group.id]
				if g and g.accent then groupTint = g.accent end
			end)
			Kit.Text({ Name = "Group", Text = string.upper(group.name), Font = "Title", TextSize = 14, TextColor3 = groupTint, AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(74, 18), TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
			Kit.Text({ Text = if machine.dumbbell then machine.name .. " (dumbbells)" else machine.name, Font = "Title", TextSize = 15, Position = UDim2.fromOffset(90, 0), Size = UDim2.new(1, -200, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
			-- (owner, 22 Oct) GO fits inside the row: 36 tall, centred, 12 px from the right
			local go = Kit.Button("Green", "Go", { Name = "Go", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Parent = row },
				{ height = 36, width = 80, textSize = 15 })
			go.Activated:Connect(function() goTo(machine) end)
		end
	end
	UIBus.PanelOpened("SpurtNeeds")
	needsModal.open()
end
UIBus.RegisterPanel("SpurtNeeds", function() needsModal.close() end)
UIBus.NeedsIsOpen = needsModal.isOpen -- (prompt 68: the tutorial's Goal step)

------------------------------------------------------------------------
-- On a machine (the right column folds away there): a small Growth Spurt card at the top left, under the top bar, with
-- the % and what it needs; when every group is ready it says TAP TO GROW (ALTER NOW). (prompt 58) Chrome like the right
-- column's card: its outline in the card's colour (GROW_ACCENT, or the next alter's), glowing when ready (no gold button).
------------------------------------------------------------------------
local strip = Theme.Button("Quiet", { Name = "Strip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
	Size = UDim2.fromOffset(RightColumn.Width, RightColumn.QuestCardHeight()), Visible = false }, {})
RightColumn.Add(strip, 1, nil, RightColumn.Priority.NextGoal + 1)
UIBus.SpurtStrip = strip
Theme.SetChrome(strip)
local stripOutline = outliner(strip, 14)
local stripTitle = Kit.Text({ Name = "Title", Text = "", Font = "Title", TextSize = 15, Position = UDim2.fromOffset(70, 7), Size = UDim2.new(1, -108, 0, 17),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = strip })
-- (owner, 6 Dec: "these are ugly", the strip's 6 px bar showed a 2 px sliver = an empty black bar) a real chunky bar: 13 px,
-- the kit's dark outline, and a started spurt always shows a stub of fill so it never reads as broken
local stripBarFrame, setStripBarRaw = Kit.Bar(Color3.fromHex("#4FE3C1"), { Name = "Bar", Position = UDim2.fromOffset(140, 34), Size = UDim2.new(1, -184, 0, 14), Parent = strip }, { outline = 2 })
-- (16 Dec GUI pass r4: both reviewers, "a reward icon at the end so progress reads at a glance") the next spurt's arrow at the bar's end
New("ImageLabel", { Name = "Reward", BackgroundTransparency = 1, Image = require(Shared.Config.UI).Icon3D["arrow-big-up"], ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0, 36), Size = UDim2.fromOffset(26, 26), ZIndex = 6, Visible = false, Parent = strip })
-- (16 Dec, GUI pass, ChatGPT HUD concept) a segmented gauge: 11 dark notches over the fill
for k = 1, 6 do
	New("Frame", { Name = "Notch", BorderSizePixel = 0, BackgroundColor3 = Color3.fromHex("#090B0D"), BackgroundTransparency = 0.1, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(k / 7, 0, 0, 2), Size = UDim2.new(0, 4, 1, -4), ZIndex = 20, Parent = stripBarFrame })
end
-- (17 Dec, GUI pass group 2, ChatGPT concept) the % is big and teal at the bar's left (it was in the title: "GROWTH SPURT 4 · 0%")
local stripPct = Kit.Text({ Name = "Pct", Text = "", Font = "Number", TextSize = 24, TextColor3 = Color3.fromHex("#4FE3C1"), Position = UDim2.fromOffset(70, 27),
	Size = UDim2.fromOffset(64, 28), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, Parent = strip })
stripPct.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
stripPct:SetAttribute("KeepColor", true)
stripPct:SetAttribute("KeepFont", true)
-- (18 Dec GUI pass group 2 r5, both reviewers: the empty track "barely registers against the dark card") this card's track is a
-- lighter steel inset so the segments read as a gauge even when empty, with a lighter rim; only this bar, not the kit's
do
	local shade = stripBarFrame:FindFirstChild("Shade")
	if shade then
		shade.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#14181D")),
			ColorSequenceKeypoint.new(0.45, Color3.fromHex("#20262E")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#343C47")),
		})
	end
	local border = stripBarFrame:FindFirstChild("Border")
	if border then border.Color = Color3.fromHex("#4A5260") end
	for _, notch in ipairs(stripBarFrame:GetChildren()) do
		if notch.Name == "Notch" then notch.BackgroundColor3 = Color3.fromHex("#0B0E12") end
	end
end
-- (17 Dec GUI pass group 2 r4, Replan for the owner's 6 Dec rule) at exactly 0% a clean empty outlined track; a stub only above 0.
-- The bar's end arrow is off (both reviewers: a generic upgrade icon), the % is 26 px and the bar runs to the card's edge.
local function setStripBar(f: number) setStripBarRaw(if f > 0 then math.max(f, 0.07) else 0) end
local stripNeeds = Kit.Text({ Name = "Needs", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Colors.Red, Position = UDim2.fromOffset(10, 52),
	Size = UDim2.new(1, -108, 0, 13), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = strip })
stripNeeds.Position = UDim2.fromOffset(70, 60)
SmallWin.Attach(stripNeeds)
-- (18 Dec, owner: "Growth card is bad"; ChatGPT paintover target, GYM ARC/Art/UIKit/gui_16dec/group2/growth_r6) the card gets the HUD's
-- picture like every other tile: the 3D flexed arm with the up arrow (grow), a divider, and the gauge is a BARBELL: painted
-- weight-plate caps (barbell_caps.png, 9-slice) on the bar's two ends, so it reads as a gym meter, not a phone battery
do
	local icons = require(Shared.Config.UI).Icon3D
	local z = strip.ZIndex + 8
	-- (22 Dec, GUI redo round 2) one big green arrow = grow; no arm, no divider
	New("ImageLabel", { Name = "GrowIcon", BackgroundTransparency = 1, Image = icons["arrow-big-up"], ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 30, 0, 31), Size = UDim2.fromOffset(42, 42), ZIndex = z, Parent = strip })
	-- (18 Dec, owner on a close-up: "the weights are facing wrong side ... positioned wrongly") caps v2 (barbell_caps_v2.png): from each
	-- end inward a sleeve stub, collar, small plate, BIG plate nearest the middle, inner collar; the right side an exact mirror.
	-- Each cap is 23 pt wide, so the fill bar starts 22 pt into the caps (just past the inner collar) and runs only between them.
	-- 9-slice drew only the top half of the caps at this small height (the plates looked cut off at the bar's middle), so each end
	-- is its own plain image cut from the same art (46x64 px per end = 23x30 pt).
	local caps = New("Frame", { Name = "BarbellCaps", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(128, 41),
		Size = UDim2.new(1, -160, 0, 30), ZIndex = strip.ZIndex + 40, Parent = strip })
	for i, side in { "Left", "Right" } do
		New("ImageLabel", { Name = side, BackgroundTransparency = 1, Image = "rbxassetid://139108129043134", ImageRectSize = Vector2.new(46, 64),
			ImageRectOffset = Vector2.new(if i == 1 then 0 else 210, 0), AnchorPoint = Vector2.new(i - 1, 0), Position = UDim2.fromScale(i - 1, 0),
			Size = UDim2.new(0, 23, 1, 0), ZIndex = caps.ZIndex, Parent = caps })
	end
	-- (22 Dec) "SPURT 11" left, "89%" right, the barbell gauge under both; the needs line only while lifting or when ready
	Kit.Fit(stripTitle, 19, 12)
	stripPct.AnchorPoint, stripPct.TextXAlignment, stripPct.TextSize = Vector2.new(1, 0), Enum.TextXAlignment.Right, 25
	local function layoutStrip()
		local pad = if strip:GetAttribute("Pager") == true then 34 else 12
		stripTitle.Position, stripTitle.Size = UDim2.fromOffset(58, 7), UDim2.new(1, -(58 + 70 + pad), 0, 26)
		stripPct.Position, stripPct.Size = UDim2.new(1, -pad, 0, 6), UDim2.fromOffset(70, 28)
		caps.Position, caps.Size = UDim2.fromOffset(54, 44), UDim2.new(1, -(54 + pad), 0, 26)
		stripBarFrame.Position, stripBarFrame.Size = UDim2.fromOffset(76, 37), UDim2.new(1, -(76 + pad + 22), 0, 14)
		stripNeeds.Position, stripNeeds.Size = UDim2.fromOffset(58, 59), UDim2.new(1, -(58 + pad), 0, 14)
	end
	strip:GetAttributeChangedSignal("Pager"):Connect(layoutStrip)
	layoutStrip()
end
-- (owner, 27 Oct: "while ur training, the NEXT: {alter}'s background dont have the texture like the one in without
-- training") the machine strip wears the next alter's art too, like the HUD card (setAlterLook): the art over the whole
-- strip (Crop, clipped to the rounded corners), the alter's wash and the dark shade, the words on top
local stripArtLayer = New("CanvasGroup", { Name = "AlterArt", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	-- (owner, 4 Dec: "the purple double outlines dont match and the thicknesses too": the art sat 1.5 px inside the outline, so a
	-- thin ring of the button face showed between them; now it fills right up to the one outline, same corner)
	Size = UDim2.fromScale(1, 1), ZIndex = strip.ZIndex, Visible = false, Parent = strip }, { New("UICorner", { CornerRadius = UDim.new(0, 10) }) })
local stripArt = New("ImageLabel", { Name = "Art", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.16, 1), Parent = stripArtLayer })
local stripWash = New("Frame", { Name = "Wash", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
	ZIndex = 2, Parent = stripArtLayer })
local stripShade = New("UIGradient", { Transparency = NumberSequence.new(0.45, 0.75) })
New("Frame", { Name = "Shade", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = stripArtLayer }, { stripShade })
-- (the words and the bar above the art)
for _, item in ipairs({ stripTitle, stripNeeds, strip:FindFirstChild("Bar") }) do
	if item then
		item.ZIndex = strip.ZIndex + 4
		for _, d in ipairs(item:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = strip.ZIndex + 4 + d.ZIndex end end
	end
end
local function setStripArt(theme)
	-- (6 Dec, owner: "this super bright frame look bad and hard to read") the strip is the kit's dark glass card: a deep
	-- navy face (no bright blue button face, no gold rim), the alter art only behind a strong shade
	stripArtLayer.Visible = true
	if not theme then
		-- (owner, 7 Dec: "why is that thing fully dark") the solid navy face + shade read as a black slab next to the glass plate
		-- panel and boost row; now the same see-through dark glass (the world shows through, the words stay readable)
		-- (Play-checked: the same dark glass as the NEXT GOAL card; the button face under it goes see-through too)
		strip.BackgroundTransparency = 0.45
		stripArt.Image, stripArt.BackgroundTransparency, stripArt.BackgroundColor3 = "", 0.35, Color3.fromRGB(16, 18, 24)
		stripWash.BackgroundTransparency = 1
		stripShade.Transparency = NumberSequence.new(1, 0.85)
		return
	end
	strip.BackgroundTransparency = 0
	local raw = theme.pillShade or { 0.45, 0.75 }
	local shade = { math.min(raw[1], 0.3), math.min(raw[2], 0.5) }
	stripShade.Transparency = NumberSequence.new(shade[1], shade[2])
	stripWash.BackgroundColor3, stripWash.BackgroundTransparency = theme.accent, theme.pillWash or 1
	if theme.bg then
		stripArt.Image, stripArt.BackgroundTransparency = theme.bg, 1
	else
		stripArt.Image, stripArt.BackgroundTransparency, stripArt.BackgroundColor3 = "", 0, theme.accent:Lerp(theme.base, 0.4)
	end
end

-- the Growth Spurt (or at 6'0" the Body Alter) from a machine: off the machine first (the body changes), then grow
local alterMode = false
local allAltersDone = false -- (28 Oct: every alter done, the pill asks for update alerts)
local hallReady, hallShown = false, false -- (prompt 66: Alter 15, the HALL OF FAME pill)
local alterController = nil -- (prompt 22) the transformation playing (its title card takes the "Altered" reward)
local lastLocalAlter = -math.huge
local function alterInfo(n: number, skipped: number?)
	local alter = Alters.Get(n)
	local tier = Alters.Tiers[Alters.TierOf(n)]
	local okMO, MaxOutCfg = pcall(require, Shared.Config.MaxOut)
	local maxOut = nil -- (10 Dec: RECORD LIFT removed, no "+% RECORD LIFT" on the alter card) -- (3 Dec: + MAX OUT power per alter)
	return { alter = n, name = alter and alter.name or "", bonus = Alters.Bonus(n), tier = Alters.TierOf(n), tierName = tier and tier.name, skipped = skipped or 0, maxOut = maxOut }
end
-- (prompt 22) the Body Alter: the themed transformation (AlterFX); the ALTER action goes to the server at its flash, so the
-- new skin appears under the white
local function startAlter()
	if AlterFX.Running() then return end
	local data = ClientData.Get()
	local progress = Alters.Progress(data, Muscles.Groups, Machines.TrainableMuscles(data.growthSpurts))
	if not progress.ready or progress.locked then return end
	local n = progress.skipTo or progress.next -- (1 Nov: ALTER SKIP, Alters.SkipAt)
	lastLocalAlter = os.clock()
	local function go()
		alterController = AlterFX.Transform(AlterThemes.Get(n), alterInfo(n), {
			onFlash = function() Remotes.PlayerAction:FireServer("Alter") end,
			skipped = (progress.skips or 0),
			onDone = function()
				alterController = nil
				-- (10 Dec, founder batch 3) the FLEX MOMENT after the alter (same gate; dropped if the screen stays busy)
				task.spawn(function()
					local okFlex, Flex = pcall(require, Shared.UI.FlexMoment)
					if okFlex then Flex.Play({ kind = "alter" }) end
				end)
			end,
		})
	end
	if currentMachine then
		Remotes.MachineAction:FireServer("Leave")
		task.delay(0.6, go)
	else
		go()
	end
end
local function growNow()
	needsModal.close()
	if alterMode then
		startAlter()
		return
	end
	if GrowthFX.Running() then return end
	local function go()
		GrowthFX.Play({ onGrow = function() Remotes.PlayerAction:FireServer("GrowthSpurt") end })
	end
	if currentMachine then
		Remotes.MachineAction:FireServer("Leave")
		task.delay(0.6, go)
	else
		go()
	end
end
local function firstGrowthAction(): boolean
	local data = ClientData.Get()
	if data.growthSpurts ~= 0 or not data.onboarding or data.onboarding.tutorialStep ~= Onboarding.FirstGrowthStep then return false end
	local missing = missingGroups(spurtProgress(data))
	if currentMachine and helps(currentMachine, missing) then return true end
	local first = missing[1]
	local target = first and Machines.ById[if first.group.id == "Chest" then "FlatBench" else "SquatRack"]
	if not target then return false end
	goTo(target)
	return true
end

require(game:GetService("ReplicatedStorage").Shared.UI.GlowHud).Strip(strip, stripTitle, stripPct, stripNeeds)
strip.Activated:Connect(function()
	Audio.PlayUI("Click")
	if hallReady then UIBus.OpenHallChoice:Fire() elseif ready then growNow() elseif currentMachine or not firstGrowthAction() then openNeeds() end
end)

------------------------------------------------------------------------
local lastGoal, lastGoalAt = "", 0
local hintedMachine = nil
local autoSpurtFor = nil -- (3 Nov) the Growth Spurt count an auto-claim was started for
local firstGrowQueued = nil -- (18 Nov) the Growth Spurt count a self-grow was queued for (0 = the first, 1 = the second)
local function autoSpurt(data): boolean
	local off = type(data.settings) == "table" and data.settings.autoSpurt == "Off" -- (Settings "Auto Growth Spurts")
	return not off and LiveEvents.Unlocked("StarTrack") and HallOfFame.StarsOf(data) >= (HallOfFame.AutoSpurtStars or math.huge) and not UIBus.InTutorial()
end -- the machine session the "holding you back" hint was shown for
local function refresh()
	local data = ClientData.Get()
	if not data or not data.muscles then return end
	local progress, have, need = spurtProgress(data)
	ready = progress.ready and not progress.maxed
	alterMode = progress.alter == true
	-- (3 Nov: an admin save at Alter 30 has no alter 31: no name, never an error)
	local nextAlter = if progress.alter then Alters.Get(progress.next) else nil
	local nextName = if nextAlter then nextAlter.name elseif progress.alter then "Max" else nil
	local missing = missingGroups(progress)
	local needs = needsText(missing, progress)
	-- (owner, 2 Nov: the machine strip was gone at Alter 15) after the last alter the HALL OF FAME GOAL takes the spurt's
	-- place: its groups behind (the card, the strip, the Body Map, the "holding you back" hint), then HALL OF FAME
	hallReady = HallOfFame.CanEnter(data) and alterMode and progress.maxed
	local hof = if alterMode and progress.maxed and not hallReady and HallOfFame.Training(data) then HallOfFame.GoalProgress(data) else nil
	if hof then
		missing = missingGroups(hof)
		needs = needsText(missing, hof)
	end
	player:SetAttribute("SpurtNeeds", if needs ~= "" then needs else nil)
	local percent = math.floor((need > 0 and have / need or 0) * 100)
	-- (prompt 58) the gym the next Growth Spurt opens ("Next: Powerlifting Gym"; not every spurt opens one)
	local nextGym = nil
	if not alterMode and not progress.maxed then
		local gym, gymName, at = Machines.NextGym(data.growthSpurts)
		if gym and at == data.growthSpurts + 1 and Machines.GymLevel(data) < at then nextGym = gymName end
		-- (live playtest, 2 Nov: "NEXT: PRO GYM" while the Beach Gym was still shut behind Benny) a gym your Growth Spurts
		-- already reached but whose bully still stands comes first: "Beat Benny"
		local okStory, Story = pcall(require, Config.Story)
		if okStory and Story.On() then
			local first, firstAt = nil, math.huge
			for g, needAt in pairs(Machines.GymUnlock) do
				if Machines.GymNames[g] and needAt > 0 and needAt <= data.growthSpurts and needAt < firstAt and not Story.GatePassed(data, g) then first, firstAt = g, needAt end
			end
			local bully = first and Story.ByGym[first]
			-- (12 Nov critic review: "NEXT: BEAT BENNY" on the card while its window listed chest machines) the card is about
			-- the SPURT: with a bully in the way it shows what to train ("Needs ..."); the NEXT GOAL chip points at the bully
			if bully then nextGym = nil end
		end
	end
	-- the machine strip (prompt 53: not while the tutorial runs, only the tutorial on screen)
	-- (29 Oct, playtest: the goal was invisible while lifting) the strip also shows in the tutorial's last step ("Every rep
	-- fills your GROWTH SPURT bar"), and the spurt-ready state mutes the other popups (Notify, MachineClient's PR banner)
	local tutStep = data.onboarding and data.onboarding.tutorialStep or Onboarding.Done
	local firstGoal = data.growthSpurts == 0 and tutStep == Onboarding.FirstGrowthStep
	-- (10 Dec, owner: "the top left growth spurt or alter thing that says like NEXT: IRON thing is not there") the strip
	-- shows seated AND walking; walking only while the right column isn't showing this same goal card (one goal on screen:
	-- the column shows one card at a time and Grow has the lowest priority, so walking it was nearly always outranked)
	strip.Visible = started and (not progress.maxed or hof ~= nil or hallReady)
		and (ready or not UIBus.InTutorial() or tutStep >= (Onboarding.StripFromStep or #Onboarding.Steps))
	stripNeeds.Visible = ready or hallReady or currentMachine ~= nil or not not UIBus.InTutorial() -- (22 Dec: walking, the card is title, % and gauge)
	strip.Size = require(game:GetService("ReplicatedStorage").Shared.UI.GlowHud).StripBox() -- (18 Dec rebuild) wider than the column: it extends left (RightColumn's card overhang) -- (16 Dec GUI pass: fits its words; the quest card height left an empty band)
	strip:SetAttribute("CardPriority", if ready or hallReady or firstGoal then RightColumn.Priority.GrowReady else RightColumn.Priority.GrowProgress)
	UIBus.SpurtReady = ready and not alterMode
	if hallReady then
		stripTitle.Text = "HALL OF FAME"
		stripPct.Text = "100%"
		stripPct.TextColor3 = Color3.fromHex("#4FE3C1")
		stripNeeds.Text = "Tap to become a legend"
		stripNeeds.TextColor3 = Colors.Text
		setStripBar(1)
	elseif hof then
		stripTitle.Text = "HALL OF FAME"
		stripPct.Text = math.floor(hof.share * 100) .. "%"
		stripPct.TextColor3 = Color3.fromHex("#4FE3C1")
		stripNeeds.Text = if needs ~= "" then "Needs " .. needs else "Tap for what to train"
		stripNeeds.TextColor3 = if needs ~= "" then Colors.Red else Colors.Text
		setStripBar(hof.share)
	elseif ready then
		stripTitle.Text = if alterMode then "ALTER NOW" else "TAP TO GROW"
		stripPct.Text = "100%"
		stripPct.TextColor3 = Color3.fromHex("#4FE3C1")
		stripNeeds.Text = if alterMode then "Alter " .. progress.next .. ": " .. nextName .. " ready" else "Growth Spurt " .. (data.growthSpurts + 1) .. " ready"
		stripNeeds.TextColor3 = Colors.Text
		setStripBar(1)
	else
		stripTitle.Text = (if alterMode then "NEXT: " .. string.upper(nextName) else "SPURT " .. (data.growthSpurts + 1))
		stripPct.Text = percent .. "%"
		stripPct.TextColor3 = Color3.fromHex("#4FE3C1")
		stripNeeds.Text = if needs ~= "" then "Needs " .. needs elseif nextGym then "Next: " .. nextGym else ""
		stripNeeds.TextColor3 = Colors.Red
		-- (5 Dec founder shift 4: legs filled up mid-set on the leg press and the bar sat still for 40 s of reps with only
		-- "Needs chest, shoulders" under it) on a machine whose muscles are already full for this spurt, the strip says so
		-- for as long as you stay: "LEGS FULL · TRAIN CHEST" (the one-time hint below fades after a few seconds)
		if currentMachine and #missing > 0 and not helps(currentMachine, missing) then
			local mainId = currentMachine.muscles[1] and currentMachine.muscles[1].id
			local groupId = mainId and Muscles.ById[mainId] and Muscles.ById[mainId].group
			local groupName = nil
			for _, group in ipairs(Muscles.Groups) do if group.id == groupId then groupName = group.name end end
			if groupName then
				stripNeeds.Text = string.upper(groupName) .. " FULL · TRAIN " .. string.upper(missing[1].group.name)
				stripNeeds.TextColor3 = Colors.Gold
			end
		end
		setStripBar(percent / 100)
	end
	-- (10 Dec, Batch 3 small win) the second line names the nearest reward (SmallWin: <= 3 min away at your pace) when
	-- it has nothing more useful to say: nothing needed, or you're already on a machine that trains what's needed. Walking,
	-- "Needs LEGS" wins (where to go); "LEGS FULL · TRAIN CHEST" always wins. Text only, kit gold, no new card.
	SmallWin.SetSpurt(have, need, not alterMode and not progress.maxed and not ready)
	SmallWin.Apply(data, not firstGoal and not ready and not hallReady and (needs == "" or (currentMachine ~= nil and #missing > 0 and helps(currentMachine, missing))), Colors.Gold)
	if firstGoal and not ready then
		local group = missing[1] and missing[1].group
		if currentMachine and helps(currentMachine, missing) then
			stripNeeds.Text = "Keep lifting"
		elseif group then
			stripNeeds.Text = "Tap to train " .. string.lower(group.name)
		end
		stripNeeds.TextColor3 = Colors.Text
	end
	local stripTheme = if hof or hallReady then AlterThemes.Get(HallOfFame.RequiredAlter) elseif alterMode then AlterThemes.Get(progress.next) else nil
	local stripColor = if stripTheme then stripTheme.accent else GROW_ACCENT
 -- (27 Oct: the alter's art, like the HUD card)
	do -- (6 Dec) a calm dark edge until it's ready (then the ready glow takes it)
		local edge = strip:FindFirstChild("Border")
		if edge and edge:IsA("UIStroke") and not (ready or hallReady) then edge.Color, edge.Transparency = Color3.fromRGB(6, 8, 14), 0 end
	end
	stripTitle.TextColor3 = if ready or hallReady then stripColor else Colors.Text
	-- READY TO GROW / BODY ALTER READY: once per spurt / alter
	-- (3 Nov, GEM update: a Star Track reward, HallOfFame.AutoSpurtStars) from star 2 a ready Growth Spurt claims itself: no
	-- READY TO GROW popup; it grows as soon as you're off a machine (growing changes the body, so never mid-set)
	if ready and not alterMode and started and autoSpurt(data) then
		if not currentMachine and autoSpurtFor ~= data.growthSpurts then
			autoSpurtFor = data.growthSpurts
			local at = data.growthSpurts
			task.delay(0.8, function()
				local now = ClientData.Get()
				if now and now.growthSpurts == at and not currentMachine and ready then growNow() end
			end)
		end
	end
	-- (18 Nov, funnel: the drop before the FIRST Growth Spurt; kids kept tapping REP or LATER under READY TO GROW) the
	-- first one grows by itself 5 s after it's ready if it wasn't tapped (off the machine first): the growth moment plays
	-- (23 Nov) the second one too, while the tutorial still runs (it ends at Growth Spurt 2)
	local spurtsNow = data.growthSpurts or 0
	local inTut = (data.onboarding and data.onboarding.tutorialStep or Onboarding.Done) < Onboarding.Done
	if ready and not alterMode and started and (spurtsNow == 1 and inTut) and firstGrowQueued ~= spurtsNow then
		firstGrowQueued = spurtsNow
		local at = spurtsNow
		-- (26 Nov, Phase 2d item 6: GROW is the player's tap; the pulsing button + TutorialTapsClient's hand) the self-grow
		-- is only a safety net now: 8 s with no tap (was 5 s)
		task.delay(if Onboarding.TutorialAutoReps == false then 8 else 5, function()
			local now = ClientData.Get()
			if not (now and (now.growthSpurts or 0) == at and ready) then return end
			if currentMachine then
				Remotes.MachineAction:FireServer("Leave")
				task.wait(0.8)
			end
			now = ClientData.Get()
			if now and (now.growthSpurts or 0) == at and ready then growNow() end
		end)
	end
	-- on a machine that doesn't help the groups that are behind: one hint per machine session
	-- (no hints while the tutorial runs: its own line is in the same band, and two different "next" steps confuse; prompt 20)
	local inTutorial = (data.onboarding and data.onboarding.tutorialStep or Onboarding.Done) < Onboarding.Done
	if not firstGoal and not inTutorial and currentMachine and not ready and #missing > 0 and hintedMachine ~= currentMachine and not helps(currentMachine, missing) then
		hintedMachine = currentMachine
		local first = missing[1].group
		local suggestion = machinesFor(data, first.id)[1]
		Notify.Hint("Your " .. string.lower(first.name) .. " " .. (string.sub(first.name, -1) == "s" and "are" or "is") .. " holding you back."
			.. (suggestion and (" Try the " .. suggestion.name .. ".") or ""))
		lastGoalAt = os.clock()
	end
	-- (5 Dec playtest: the 24 h launch countdown card (90) hid the Hall card of a player who could ENTER; ready to enter = as
	-- important as TAP TO GROW)
	local canEnterHall = false
	pcall(function() canEnterHall = HallOfFame.CanEnter(data) end)
	holder:SetAttribute("CardPriority", (ready or canEnterHall) and RightColumn.Priority.GrowReady or RightColumn.Priority.Grow)
	-- (3 Nov, GEM update) Alter 15-19: the gold HALL OF FAME strip under the next alter's card
	local choice = gemChoice(data)
	hallStripOn = choice and alterMode and not progress.maxed
	futureOn = not alterMode and not UIBus.InQuietStart()
	if hallStripOn then
		local starsNext = "+" .. HallOfFame.StarsForEntry(data) .. "★" -- (what entering gives, not the stars you have)
		setHallBar(starsNext, if HallOfFame.CanEnter(data) then 1 else HallOfFame.GoalProgress(data).share)
		-- (9 Dec, LEGEND) a legend's strip: their stars, tap = the Star Track (what gives the next star)
		local legendStars = HallOfFame.StarsOf(data)
		if HallOfFame.Legend and legendStars > 0 then
			setHallBar("", 0)
			hallStripText.Text = "★" .. legendStars .. " LEGEND <font color=\"#FFC83A\">· NEXT STAR</font>"
			hallStripText.Size = UDim2.new(1, -18, 1, -3)
			hallStripPct.Visible = false
		end
	end
	setReadyLook(ready and not alterMode) -- (an alter keeps the same pill when ready)
	-- (owner, 15 Oct, later: at the 6'0" cap NO card on the HUD; the top bar's "6'0" MAX" and the Stats panel's greyed
	-- button show it)
	holder.Visible = started and (alterMode or not progress.maxed)
	setAlterLook(nil)
	allAltersDone = alterMode and progress.maxed and not HallOfFame.Training(data) -- (1 Nov: while training for the Hall of Fame goal a tap shows what to train)
	if hallReady then
		-- (prompt 66, 28 Oct) Alter 15: the gold HALL OF FAME pill (the confirm screen, HallOfFameClient; its footer has the
		-- update alerts the pill asked for before)
		-- (3 Nov, GEM update) after the update this is the LAST alter's card (Alter 20): the max reward
		local gain = HallOfFame.StarsForEntry(data)
		tileText.Text = if choice then "HALL OF FAME · +" .. gain .. "★" else "HALL OF FAME"
		tileLabel.Text = if choice and gain > 1 then "Tap: become a LEGEND, +" .. gain .. "★" elseif choice then "Tap: become a LEGEND, nothing resets" --[[owner 5 Dec: kid-clear, what to do + what you get]] else "Tap to become a legend"
		-- (owner, 28 Oct: "hall of fame button ... needs to look tempting to click like background textures and vfx") the
		-- ready alter pill's look: the gold alter's art behind, its outline glowing and pulsing
		styleTile("Quiet", true)
		setAlterLook(AlterThemes.Get(HallOfFame.RequiredAlter), 100, true)
		if not hallShown then
			hallShown = true
			pcall(function() ReplicatedStorage.Remotes.HallOfFame:FireServer("ButtonShown") end)
		end
	elseif hof then
		-- (owner, 1 Nov) Alter 15 done, the HALL OF FAME GOAL not yet: its progress and what's behind, like an alter's card
		local hofPercent = math.floor(hof.share * 100)
		tileText.Text = "HALL OF FAME " .. (if choice then "+" .. HallOfFame.StarsForEntry(data) .. "★ " else "") .. "· " .. hofPercent .. "%"
		tileLabel.Text = if needs ~= "" then "Needs " .. needs else "Tap for what to train"
		styleTile("Quiet", true)
		setAlterLook(AlterThemes.Get(HallOfFame.RequiredAlter), hofPercent)
	elseif alterMode and progress.maxed then
		-- (the next alter has no textures yet) (owner, 28 Oct: "dont put ALTER 15 - GOLD and instead put like something that
		-- says notify for new updates and it will show a popup roblox notification that the player can agree to": a tap
		-- asks Roblox's own "turn on notifications?" prompt, notifyUpdates below)
		tileText.Text = "MORE ALTERS SOON"
		tileLabel.Text = "Tap to get update alerts"
		styleTile("Quiet", true)
	elseif alterMode and ready then
		-- (owner, 23 Oct) the same pill as while progressing: "PUMPED READY" in the alter's colour, "TAP TO ALTER", a gold
		-- "!" chip; the outline pulses in the alter's colour; a tap opens the BODY ALTER READY popup
		tileText.Text = string.upper(nextName) .. " READY"
		tileLabel.Text = "Tap to alter"
		styleTile("Quiet", true) -- (prompt 57: no gold outline; setAlterLook tints it in the alter's colour)
		setAlterLook(AlterThemes.Get(progress.next), percent, true)
	elseif alterMode then
		-- (3 Nov, GEM update) from Alter 15: "NEXT: ALTER 16 JADE"
		tileText.Text = if choice then "NEXT: ALTER " .. progress.next .. " " .. string.upper(nextName) else "NEXT: " .. string.upper(nextName)
		tileLabel.Text = if needs ~= "" then "Needs " .. needs else "Tap for what to train"
		styleTile("Quiet", true)
		setAlterLook(AlterThemes.Get(progress.next), percent)
	elseif progress.maxed then
		tileText.Text = "MAX GROWTH SPURT"
		tileLabel.Text = "Reached · " .. GrowthSpurts.FormatHeight(GrowthSpurts.GetHeight(data.growthSpurts), true)
		styleTile("Disabled", true)
	elseif ready then
		tileText.Text = "TAP TO GROW"
		-- (9 Dec, clean-vibey; founder OK on the HUD calm-down mock) dark graphite with the gold edge, not the loud blue
		-- ("Quiet" draws blue in the kit now; every dark style name maps to it, "Flat" is the kit's graphite)
		styleTile("Flat", true)
		cardOutline(GROW_ACCENT, true) -- (prompt 58: the outline glows; it was the loud gold button pulsing)
		-- (prompt 57) the spurt big and white, TAP TO GROW small in the growth colour (fonts set after the style: it resets them)
		bigText.Text = "GROWTH SPURT " .. (data.growthSpurts + 1)
		bigText.FontFace, bigText.TextColor3, bigText.TextSize = UPRIGHT, Color3.new(1, 1, 1), 22
		local bigStroke = bigText:FindFirstChild("TextStroke")
		if bigStroke then bigStroke.Color, bigStroke.Transparency, bigStroke.Thickness = Colors.Outline, 0, 2 end
		Kit.Fit(bigText, 22, 15)
		tileLabel.Text = "TAP TO GROW" .. (if nextGym then " · " .. string.upper(nextGym) else "")
		tileLabel.FontFace, tileLabel.TextColor3 = UPRIGHT, GROW_ACCENT
	else
		tileText.Text = "GROWTH SPURT " .. (data.growthSpurts + 1)
		tileLabel.Text = '<font color="' .. GOLD_HEX .. '">' .. percent .. "%</font>" .. (if nextGym then " · Next: " .. nextGym elseif needs ~= "" then " · Needs " .. needs else " · tap for your physique")
		styleTile("Flat", true) -- (9 Dec, clean-vibey: dark graphite + the gold edge, not the loud blue)
		cardOutline(GROW_ACCENT, false)
	end
	-- the next small goal: a hint now and then (never more than one a minute, and only a new one)
	local goal = goalText(data, progress)
	if not firstGoal and not inTutorial and goal ~= "" and goal ~= lastGoal and os.clock() - lastGoalAt > 60 then
		lastGoal, lastGoalAt = goal, os.clock()
		Notify.Hint(goal)
	end
end
UIBus.TutorialChanged.Event:Connect(function() refresh() end)
UIBus.OpenNeeds.Event:Connect(function() openNeeds() end) -- (prompt 54: Coach Dex's ALTERS tab, WHAT TO TRAIN)

-- (owner, 28 Oct) every alter done: Roblox's "turn on notifications?" prompt (the player can say yes or no). When Roblox
-- won't ask (already on, or turned off in Roblox's settings): a short note instead.
local function notifyUpdates()
	local service = game:GetService("ExperienceNotificationService")
	local ok, can = pcall(service.CanPromptOptInAsync, service)
	if ok and can then
		pcall(service.PromptOptIn, service)
	else
		Notify.Toast("Update alerts", "Already on? You can change them in Roblox's Settings > Notifications.", "bell", Colors.Gold, "notifyupdates")
	end
end

hallStrip.Activated:Connect(function()
	Audio.PlayUI("Click")
	UIBus.OpenHallChoice:Fire()
end)
tile.Activated:Connect(function()
	if hallReady then
		-- (3 Nov) after the GEM update: the ENTER NOW / KEEP GOING choice (HallChoiceClient opens the old screen before it)
		UIBus.OpenHallChoice:Fire()
		return
	end
	if allAltersDone then
		notifyUpdates()
		return
	end
	if alterMode and not ready and Alters.Progress(ClientData.Get(), Muscles.Groups, Machines.TrainableMuscles(ClientData.Get().growthSpurts)).locked then
		return
	end
	if ready then
		growNow()
	elseif not firstGrowthAction() then
		openNeeds() -- (prompt 20: what to train, with GO buttons; the window links to the physique)
	end
end)

Remotes.MachineState.OnClientEvent:Connect(function(state, model)
	if state == "Enter" and typeof(model) == "Instance" then
		currentMachine = Machines.ById[model:GetAttribute("MachineId")]
		-- arrived where a GO button led: the path is done
		local target = Machines.ById[GuidePath.Target() or ""]
		if currentMachine and (GuidePath.Target() == currentMachine.id or (target and target.dumbbell and model:GetAttribute("Dumbbell"))) then
			GuidePath.Hide("Needs")
		end
	elseif state == "Exit" then
		currentMachine = nil
		hintedMachine = nil
	end
	refresh()
end)

------------------------------------------------------------------------
-- "You grew": a quick pulse on the body, a sound and a small note
------------------------------------------------------------------------
local function grewMoment(tier)
	local character = player.Character
	if not character then return end
	Audio.Play2D("Grew")
	local glow = New("Highlight", {
		FillColor = Colors.Text,
		FillTransparency = 0.45,
		OutlineColor = Colors.Text,
		OutlineTransparency = 0.3,
		DepthMode = Enum.HighlightDepthMode.Occluded,
		Adornee = character,
		Parent = character,
	})
	Theme.Tween(glow, { FillTransparency = 1, OutlineTransparency = 1 }, 0.8)
	task.delay(0.85, function() glow:Destroy() end)
	-- (10 Dec, owner: "remove the camera tilt and camera machine system ... it just makes the game feel dizzy") no FOV punch unless ReplicatedStorage.LiftCamera
	if (game:GetService("ReplicatedStorage"):GetAttribute("LiftCamera") == true) then
		local camera = Workspace.CurrentCamera
		local fov = camera.FieldOfView
		camera.FieldOfView = fov + 3
		Theme.Tween(camera, { FieldOfView = fov }, 0.35)
	end
	Notify.Show("You grew! Muscle tier " .. tier)
end

Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, payload)
	if kind == "Grew" and type(payload) == "table" and type(payload.tier) == "number" then
		grewMoment(payload.tier)
	elseif kind == "Altered" and type(payload) == "table" and type(payload.alter) == "number" then
		if alterController then
			alterController.setReward(payload.reward)
		elseif os.clock() - lastLocalAlter > 8 then
			-- (an alter that didn't start here: the flash at once, the skin is already on)
			local info = alterInfo(payload.alter)
			info.instant = true
			AlterFX.Transform(AlterThemes.Get(payload.alter), info).setReward(payload.reward)
		end
	elseif kind == "SpurtBurst" and type(payload) == "table" and type(payload.userId) == "number" then
		-- (28 Oct) someone nearby had a Growth Spurt: the gold flash on them
		local other = Players:GetPlayerByUserId(payload.userId)
		if other and other ~= player and other.Character then GrowthFX.Burst(other.Character) end
	elseif kind == "AlterBurst" and type(payload) == "table" and type(payload.userId) == "number" and type(payload.alter) == "number" then
		-- (prompt 22) someone nearby altered: their flash, shockwave and particles (no camera move)
		local other = Players:GetPlayerByUserId(payload.userId)
		if other and other ~= player and other.Character then AlterFX.Burst(other.Character, AlterThemes.Get(payload.alter), false) end
	end
end)
UIBus.StartAlter.Event:Connect(function()
	startAlter()
end)

-- (prompt 11) the 25 / 50 / 75% rewards on the way to a Growth Spurt (SpurtMilestoneService): a popup with the coins and a
-- sound; at 75% "Almost there!"
task.spawn(function()
	local remote = Remotes:WaitForChild("SpurtMilestone", 30)
	if not remote then return end
	remote.OnClientEvent:Connect(function(info)
		if type(info) ~= "table" or type(info.percent) ~= "number" then return end
		local title = "GROWTH SPURT " .. tostring(info.spurt or "") .. ": " .. info.percent .. "%"
		local sub = "+" .. Kit.Format(tonumber(info.coins) or 0) .. " coins · " .. (if info.last then "Almost there!" else "You're growing. Keep going!")
		-- (4 Dec, early-game rework #11) the 50% free roll is named, and its toast is not one of the tutorial's dropped ones
		local rolls = tonumber(info.rolls) or 0
		if rolls > 0 then sub ..= " · +" .. rolls .. " FREE ROLL" .. (if rolls > 1 then "S" else "") end
		-- (9 Dec, cut list #2) only the free-roll milestone gets a toast; the coin-only 25% / 75% ones just pulse the body
		if rolls > 0 then Notify.Reward(title, sub, "arrow-big-up", Colors.Gold, if info.last then "LevelUp" else "QuestClaim", "spurtroll") end
		-- (26 Nov, Phase 2f item 1: a visible body STEP) a gold pulse up the body, a small FOV punch and the sting
		local character = player.Character
		if character then
			local glow = New("Highlight", { FillColor = Colors.Gold, FillTransparency = 0.35, OutlineColor = Colors.Gold, OutlineTransparency = 0.1,
				DepthMode = Enum.HighlightDepthMode.Occluded, Adornee = character, Parent = character })
			Theme.Tween(glow, { FillTransparency = 1, OutlineTransparency = 1 }, 0.7)
			task.delay(0.75, function() glow:Destroy() end)
			pcall(GrowthFX.Burst, character)
			local camera = Workspace.CurrentCamera
			if camera and not Theme.ReducedMotion() and (game:GetService("ReplicatedStorage"):GetAttribute("LiftCamera") == true) then -- (10 Dec, owner) no FOV punch unless ReplicatedStorage.LiftCamera
				local fov = camera.FieldOfView
				camera.FieldOfView = fov + 4
				Theme.Tween(camera, { FieldOfView = fov }, 0.4)
			end
		end
	end)
end)

------------------------------------------------------------------------
-- (26 Oct, funnel: 54% of new players left between the end of the tutorial and the first Growth Spurt goal, with nothing
-- on screen saying where to train) Until the first Growth Spurt, off a machine: a gold GO TRAIN button at the bottom
-- centre (the tutorial's GO TO spot) for the group furthest from the goal; it teleports you to a machine for it (goTo).
-- Hidden while a window or a Coach Dex dialog / GO TO button (tutorial, unlock guides) is up.
------------------------------------------------------------------------
local CoachDialog = require(Shared.UI.CoachDialog)
local playerGui = player:WaitForChild("PlayerGui")
local trainGui = Theme.ScreenGui({ Name = "GoTrain", DisplayOrder = 5, Parent = playerGui })
local trainRoot = Kit.Root(trainGui)
local trainButton = Kit.Button("Gold", "Go train", { Name = "GoTrain", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Visible = false,
	Parent = trainRoot }, { width = 240, height = 38, textSize = 15 })
Theme.SetChrome(trainButton)
local trainTarget = nil -- the machine the button leads to
local trainHiddenUntil = 0 -- (just teleported: the button steps aside so it's not over the machine's Occupy prompt)
trainButton.Activated:Connect(function()
	if not trainTarget then return end
	trainHiddenUntil = os.clock() + 12
	trainButton.Visible = false
	goTo(trainTarget)
end)

local function otherGuideUp(): boolean
	-- (6 Dec founder shift: after GROW to GS3 Dex's CREW arrow step (box already tapped away, arrow + SKIP still up) had
	-- GO BEAT CORAL and a toast beside it) a running guide or Dex line, not only its box, keeps the button away
	if UIBus.GuideRunning == true or UIBus.DexTalking == true then return true end
	-- (9 Dec) a small bottom card (ROLL NOW, an offer) sits where this button is: the button waits for it
	local okM, MiniOffer = pcall(require, game:GetService("ReplicatedStorage").Shared.UI.MiniOffer)
	if okM and MiniOffer.AnyShowing and MiniOffer.AnyShowing() then return true end
	for _, name in ipairs({ "Tutorial", "Guide" }) do
		local gui = playerGui:FindFirstChild(name)
		if gui and gui:IsA("LayerCollector") and gui.Enabled then
			for _, child in ipairs(gui:GetDescendants()) do
				if (child.Name == "CoachDialog" or child.Name == "GoTo") and child:IsA("GuiObject") and child.Visible then return true end
			end
		end
	end
	return false
end

-- (29 Oct, playtest of minutes 2-15: after Spurt 1 the bench again stopped helping and nothing said where to go) the GO
-- TRAIN button helps until this many Growth Spurts (the first ~15 minutes)
local GO_TRAIN_UNTIL = 3
local autoTrainFor = nil -- (18 Nov) the machine GO TRAIN last pressed itself for
-- (26 Nov, Phase 2e item 4) on a FULL muscle in the first session: "FULL! Next: CHEST", the move after
-- Onboarding.FirstSessionAutoNext s unless STAY is tapped (once per machine session)
local stayButton = Kit.Button("Quiet", "Stay", { Name = "Stay", AnchorPoint = Vector2.new(0, 1), Visible = false, Parent = trainRoot }, { width = 84, height = 38, textSize = 14 })
local autoNextFor = nil
local stayedFor = nil
stayButton.Activated:Connect(function()
	Audio.PlayUI("Click")
	stayedFor = currentMachine
	stayButton.Visible = false
end)
-- (26 Nov, Phase 2d item 11) each GO goes to a machine not used yet this session when there is one
local usedMachines = {}
Remotes.MachineState.OnClientEvent:Connect(function(state, model)
	if state == "Enter" and typeof(model) == "Instance" then usedMachines[model:GetAttribute("MachineId") or ""] = true end
end)
local function freshFirst(list)
	for _, m in ipairs(list) do
		local id = if type(m) == "table" then m.id else m
		if id and not usedMachines[id] then return m end
	end
	return list[1]
end
-- (5 Dec founder shift 6: a returning player at Benny's table saw only "GO TRAIN CHEST" while the chapter said "Beat
-- Benny"; on phones the NEXT GOAL chip sits in the folded right column) the boss whose gym your spurts already reached
local bullyTargets = {}
local function waitingBully(data)
	local okStory, Story = pcall(require, Config.Story)
	if not (okStory and Story.On()) then return nil end
	local first, firstAt = nil, math.huge
	for g, needAt in pairs(Machines.GymUnlock) do
		if Machines.GymNames[g] and needAt > 0 and needAt <= (data.growthSpurts or 0) and needAt < firstAt and not Story.GatePassed(data, g) then first, firstAt = g, needAt end
	end
	local bully = first and Story.ByGym[first]
	if not bully then return nil end
	bullyTargets[bully.id] = bullyTargets[bully.id] or { id = "Bully:" .. bully.id, name = bully.name }
	return bullyTargets[bully.id]
end
local function updateTrainButton()
	local data = ClientData.Get()
	local show = false
	-- (29 Oct, playtest: a new player kept lifting on the bench after chest, shoulders and arms were done, with Back, Legs
	-- and Core still at level 1) before the first Growth Spurt the button also shows ON a machine that no longer helps;
	-- a tap leaves the machine and takes you to one that does (goTo)
	local onUseless = false
	if currentMachine and started and data and data.muscles and ((data.growthSpurts or 0) < GO_TRAIN_UNTIL or UIBus.FirstSession()) and not ready and not alterMode then
		local nowMissing = missingGroups(spurtProgress(data))
		onUseless = #nowMissing > 0 and not helps(currentMachine, nowMissing)
	end
	if started and data and data.muscles and (data.growthSpurts or 0) > 1 and ((data.growthSpurts or 0) < GO_TRAIN_UNTIL or UIBus.FirstSession()) and not alterMode and (not currentMachine or onUseless) and not ready and not UIBus.InTutorial()
		and not UIBus.InTutorialChapter() -- (owner, 3 Nov: no "go train chest" to the starter gym after Coral: the tutorial leads at the beach)
		and (data.onboarding and (data.onboarding.tutorialStep or Onboarding.Done) >= (Onboarding.OpenFromStep or Onboarding.Done)) and os.clock() >= trainHiddenUntil
		and not UIBus.CoverOpen(playerGui) and not needsModal.isOpen() and not otherGuideUp() then
		local progress = spurtProgress(data)
		local missing = missingGroups(progress)
		local first = missing[1]
		local machine = first and freshFirst(machinesFor(data, first.group.id))
		-- off a machine with a boss waiting, the one button leads to the boss (on a machine it still says what to train)
		local boss = if currentMachine or data.growthSpurts == 1 then nil else waitingBully(data)
		-- (6 Dec founder shift: you spawn at Benny's table, and a big GO BEAT BENNY sat under you there while his Arm Wrestle
		-- prompt was right beside you) next to the boss, his prompt is the action: no button
		local bossModel = boss and Workspace:FindFirstChild("NPCs") and Workspace.NPCs:FindFirstChild(boss.id) -- (16 Dec: by slot id; the names are the parody names now)
		local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local atBoss = bossModel ~= nil and bossModel:IsA("Model") and myRoot ~= nil and (bossModel:GetPivot().Position - myRoot.Position).Magnitude < 14
		if boss and atBoss then
			stayButton.Visible = false
		elseif boss then
			show = true
			local label = "Go beat " .. string.lower(boss.name)
			if trainTarget ~= boss or trainButton:GetAttribute("Label") ~= label then
				trainTarget = boss
				trainButton:SetAttribute("Label", label)
				Kit.SetButton(trainButton, "Gold", label)
			end
			stayButton.Visible = false
		elseif machine then
			show = true
			local fullNext = onUseless and UIBus.FirstSession() and stayedFor ~= currentMachine
			local label = if fullNext then "Full! Next: " .. string.lower(first.group.name) else "Go train " .. string.lower(first.group.name)
			if trainTarget ~= machine or trainButton:GetAttribute("Label") ~= label then
				trainTarget = machine
				trainButton:SetAttribute("Label", label)
				Kit.SetButton(trainButton, "Gold", label)
			end
			if fullNext and autoNextFor ~= currentMachine and Onboarding.AutoMove ~= true then
				-- (8 Dec, owner: moved to another machine with no word why) say it once; the gold button moves you on a tap
				autoNextFor = currentMachine
				Notify.Hint("This machine's muscles are full! Next: " .. string.upper(first.group.name) .. ". Tap the gold button to go.")
			elseif fullNext and autoNextFor ~= currentMachine then
				autoNextFor = currentMachine
				local onIt, target = currentMachine, machine
				task.delay(Onboarding.FirstSessionAutoNext or 3, function()
					-- (4 Dec rework #4: it pulled a kid out of an open MAX OUT / any window) never while a window is open
					if currentMachine == onIt and stayedFor ~= onIt and trainButton.Visible and trainTarget == target and not player:GetAttribute("WindowOpen") then
						trainHiddenUntil = os.clock() + 12
						trainButton.Visible = false
						stayButton.Visible = false
						goTo(target)
					end
				end)
			end
			stayButton.Visible = fullNext and Onboarding.AutoMove == true
		end
	end
	trainButton.Visible = show
	if not show then stayButton.Visible = false end
	-- (18 Nov, funnel: 20% left between the tutorial's goal and the first Growth Spurt, where it stopped moving you) on a
	-- tutorial step with autoTrain (Config/Onboarding GrowthSpurt1), GO TRAIN presses itself a beat after it shows, once
	-- per machine it leads to; the button stays as the fallback
	if show and trainTarget and data and (data.growthSpurts or 0) == 0 then
		local stepIndex = data.onboarding and data.onboarding.tutorialStep
		local step = type(stepIndex) == "number" and Onboarding.Steps[stepIndex] or nil
		if step and step.autoTrain and Onboarding.AutoMove == true and autoTrainFor ~= trainTarget then -- (8 Dec: AutoMove off)
			autoTrainFor = trainTarget
			local target = trainTarget
			task.delay(Onboarding.AutoTrainAfter or 1.5, function() -- (26 Nov, Phase 2d item 10: only after 5 s with no press)
				if trainTarget == target and trainButton.Visible and not player:GetAttribute("WindowOpen") then -- (4 Dec rework #4)
					trainHiddenUntil = os.clock() + 12
					trainButton.Visible = false
					goTo(target)
				end
			end)
		end
	end
	if show then
		local mobile = currentMachine and require(Shared.UI.MachineHud).LayoutMode() == "phone"
		local bottom = if mobile then 12 elseif currentMachine then 72 else CoachDialog.BottomClear(trainRoot)
		trainButton.Position = UDim2.new(0.5, 0, 1, -bottom)
		stayButton.Position = UDim2.new(trainButton.Position.X.Scale, 128, trainButton.Position.Y.Scale, trainButton.Position.Y.Offset)
	end
	-- (9 Dec, slot 12) on a machine it sits above the machine HUD (30), but never over an open window (Store, Pass,
	-- Trainers draw at 24-29): while Kit.ModalOpen() it drops back under them (also checked every frame below)
	trainGui.DisplayOrder = if currentMachine and not Kit.ModalOpen() then 30 else 5
end
game:GetService("RunService").Heartbeat:Connect(function()
	if trainGui.DisplayOrder ~= 5 and Kit.ModalOpen() then trainGui.DisplayOrder = 5 end
end)
task.spawn(function()
	while true do
		local ok, err = pcall(updateTrainButton)
		if not ok then warn("[GoTrain] " .. tostring(err)) end
		task.wait(0.5)
	end
end)

------------------------------------------------------------------------
task.spawn(function()
	ClientData.Get() -- waits for the data snapshot
	started = true
	refresh()
	-- (10 Dec) the walking strip follows the right column's pick (its slot shows / hides) and its screen
	local slot = holder.Parent
	if slot and slot:IsA("GuiObject") then slot:GetPropertyChangedSignal("Visible"):Connect(function() task.defer(refresh) end) end
	holder:GetPropertyChangedSignal("Visible"):Connect(function() task.defer(refresh) end)
	local g = holder:FindFirstAncestorOfClass("ScreenGui")
	if g then g:GetPropertyChangedSignal("Enabled"):Connect(function() task.defer(refresh) end) end
end)
ClientData.Changed:Connect(function(path)
	local key = path[1]
	if key == "muscles" or key == "growthSpurts" or key == "machines" or key == "coins" or key == "alter" then refresh() end
end)
task.spawn(function()
	while true do
		task.wait(2)
		refresh()
	end
end)

-- (owner, 5 Nov: EARLY GROWTH SPURTS) the lower goals gave this save some Growth Spurts on join: one quiet note, no cutscenes
Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
	if kind ~= "SpurtsGranted" or type(info) ~= "table" then return end
	local n = tonumber(info.count) or 0
	if n <= 0 then return end
	Notify.Reward(if n == 1 then "YOU EARNED A GROWTH SPURT" else "YOU EARNED " .. n .. " GROWTH SPURTS",
		"The early goals got lower. Your muscles stay, you're taller now.", "arrow-big-up", Colors.Gold, "GrowthSpurt", "spurtsgranted")
end)

end
run()
return true
