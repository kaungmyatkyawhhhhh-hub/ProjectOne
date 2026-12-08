------------------------------------------------------------------------
-- The FORGE MOMENT v2 (8 Dec 2026, worker lift-fx; owner: "the plate forging animation is so bad")
-- Study: vault GYM ARC/Research/forge_moment_study_2026-12-08. NO ViewportFrame (owner: "laggy and theres no good
-- lighting"): the strikes are an EEVEE FLIPBOOK rendered from the gated Blender meshes (vault Art/PlateForge:
-- build_forge.py = anvil / hammer / spark / chip meshes from the Gemini sheet + spec, render_flip.py = the animation,
-- bloom, flash light), 48 frames at 32 fps in 3 sheets of 4x4 (256 px; founder bar: >= 24 fps, ~50 frames, >= 256 px). Then stills of the same shot: the anvil, the plate in
-- WHITE (tinted to the tier colour here) and the plate orange-hot (fades out = it cools).
--   0.00  a light dim (never takes input: the shop's BUY keeps working); the kit card pops in; the hot plate drops
--   0.47 / 0.81 / 1.16  hammer strikes (seen): bloom flash, mesh sparks, a 3 px shake, a clank (3 pitches); hotter each hit
--   1.50  the quench: a hiss, steam rises, the plate cools from orange to its tier colour (0.45 s), a ring in its colour
--   1.85  the reveal under it: the plate name in its tier colour + "+N heavier weights on every machine"
--   ~2.55 fades out. Tap the card = jump to the reveal. A new buy restarts it on the new plate at once.
-- Reduced Motion: the stills only: the plate cools on the anvil (0.35 s), then the reveal.
------------------------------------------------------------------------
local FLIP = { "rbxassetid://101613185305196", "rbxassetid://97628006971560", "rbxassetid://107885303130877" }
local STILL = { anvil = "rbxassetid://86731522042112", plate = "rbxassetid://79446302707234", hot = "rbxassetid://126488590774179" }
local PF_SND = { Clank = { "rbxassetid://88601470237415", "rbxassetid://123841450172423", "rbxassetid://77537735316339" }, Hiss = "rbxassetid://84772219842702" }
local PF_RING = "rbxassetid://131447541702802" -- (EEVEE glow render, white: tinted to the tier)
local FRAMES, FPS, CELL, GRID = 48, 32, 256, 4
local IMPACT = { 15, 26, 37 } -- the strike frames (flip/timing.json)
local PF_FLASH = "rbxassetid://119792313445119" -- (EEVEE glow render, white) an extra pop on each strike, over the flipbook
-- preload every sheet and still: at join, and again whenever the PLATES tab opens (the first play never pops in)
local function preloadForge()
	task.spawn(function()
		local list = {}
		for _, id in ipairs(FLIP) do table.insert(list, id) end
		for _, id in pairs(STILL) do table.insert(list, id) end
		table.insert(list, PF_RING)
		table.insert(list, PF_FLASH)
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
	end)
end
preloadForge()
do
	local show = UIBus.PlateShopPanel and UIBus.PlateShopPanel.show
	if show then
		UIBus.PlateShopPanel.show = function(...)
			preloadForge()
			return show(...)
		end
	end
end

local momentGui = Theme.ScreenGui({ Name = "ForgeMoment", DisplayOrder = 60, Enabled = false, Parent = player:WaitForChild("PlayerGui") })
momentGui.ScreenInsets = Enum.ScreenInsets.None
-- a light dim that never takes input (Active false): repeat buys go straight through to the shop
local dim = New("Frame", { Name = "Dim", Active = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1), Parent = momentGui })
local momentRoot = Kit.Root(momentGui)
local SIZE = 210 -- (Play 8 Dec, phone 844x390: 270 + the reveal ran under the top bar)
local card = Kit.Card({ Name = "ForgeCard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47), Size = UDim2.fromOffset(SIZE + 12, SIZE + 12), Parent = momentRoot })
local cardScale = New("UIScale", { Parent = card })
-- the shot (tap = skip): the flipbook, then the stills
local shot = New("ImageButton", { Name = "Shot", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(SIZE, SIZE), ImageRectSize = Vector2.new(CELL, CELL), ZIndex = 3, Parent = card },
	{ New("UICorner", { CornerRadius = UDim.new(0, 10) }) })
local function still(name: string, image: string, z: number)
	return New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ImageTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = z, Parent = shot },
		{ New("UICorner", { CornerRadius = UDim.new(0, 10) }) })
end
local sAnvil = still("Anvil", STILL.anvil, 4)
local sPlate = still("Plate", STILL.plate, 5)
local sHot = still("Hot", STILL.hot, 6)
local flash = New("ImageLabel", { Name = "Flash", BackgroundTransparency = 1, Image = PF_FLASH, ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.444, 0.5), Size = UDim2.fromOffset(150, 150), ImageColor3 = Color3.fromHex("#FFE2A8"), ZIndex = 8, Parent = shot })
local ring = New("ImageLabel", { Name = "Ring", BackgroundTransparency = 1, Image = PF_RING, ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.444, 0.52), Size = UDim2.fromOffset(100, 100), ZIndex = 7, Parent = shot })
local steam = {}
for i = 1, 3 do
	steam[i] = AlterFX.Image(shot, "ember", { Name = "Steam" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.444, 0.52),
		Size = UDim2.fromOffset(70, 70), ImageTransparency = 1, ImageColor3 = Color3.fromRGB(235, 240, 245), ZIndex = 7 })
end
local reveal = Kit.Card({ Name = "Reveal", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -30), Size = UDim2.fromOffset(SIZE + 70, 60), ZIndex = 8, Parent = card }) -- (a banner over the card's bottom edge: fits a 390 px phone)
local revealScale = New("UIScale", { Parent = reveal })
local revealName = Kit.Text({ Name = "Name", Text = "", Font = "Title", TextSize = 26, Upper = true, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.new(1, -16, 0, 30), ZIndex = 9, Parent = reveal })
revealName:SetAttribute("KeepColor", true)
local revealSub = Kit.Text({ Name = "Sub", Text = "", Font = "Strong", TextSize = 13, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.new(1, -16, 0, 17), ZIndex = 9, Parent = reveal })
local skipHint = Kit.Text({ Name = "Skip", Text = "TAP TO SKIP", Font = "Label", TextSize = 11, AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0, -4), Size = UDim2.fromOffset(200, 14), ZIndex = 8, Parent = card })

local function sound(id: string, volume: number, pitch: number?)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed = id, volume, pitch or 1
	s.Parent = game:GetService("SoundService")
	s:Play()
	game:GetService("Debris"):AddItem(s, 2)
end
local CP = game:GetService("ContentProvider")
local function showFrame(i: number)
	local per = GRID * GRID
	local cell = i % per
	local id = FLIP[i // per + 1]
	shot.Image = id
	shot.ImageRectOffset = Vector2.new((cell % GRID) * CELL, (cell // GRID) * CELL)
	-- (Play 8 Dec: the first buy after joining showed an EMPTY card: the sheets were still loading) until this sheet is in,
	-- the anvil + hot plate stills stand in under the flash, so the strikes never play on a blank card
	local ok, st = pcall(CP.GetAssetFetchStatus, CP, id)
	local ready = not ok or st == Enum.AssetFetchStatus.Success
	sAnvil.ImageTransparency = if ready then 1 else 0
	sHot.ImageTransparency = if ready then 1 else 0
end

local momentToken = 0
local skipped = false
shot.Activated:Connect(function() skipped = true end)
local function playMoment(k: number, info)
	momentToken += 1
	local mine = momentToken
	skipped = false
	local tier = PlateTiers.Get(k)
	local reduced = Theme.ReducedMotion()
	local tc = tierColor(k)
	local function alive() return momentToken == mine end
	local function waitOr(seconds: number)
		local t = os.clock()
		while os.clock() - t < seconds do
			if skipped or not alive() then return false end
			RunService.RenderStepped:Wait()
		end
		return true
	end
	revealName.Text, revealName.TextColor3 = tier.name .. " PLATES", tc:Lerp(Color3.new(1, 1, 1), 0.25)
	local count = type(info) == "table" and tonumber(info.count) or nil
	revealSub.Text = (if count and count > 1 then "x" .. count .. " · " else "") .. string.format("+%d heavier weights on every machine", PlateTiers.Steps)
	reveal.Visible = false
	skipHint.Visible = not reduced
	sAnvil.ImageTransparency, sPlate.ImageTransparency, sHot.ImageTransparency, ring.ImageTransparency = 1, 1, 1, 1
	sPlate.ImageColor3 = tc
	for _, s in ipairs(steam) do s.ImageTransparency = 1 end
	shot.ImageTransparency = 0
	showFrame(0)
	momentGui.Enabled = true
	TweenService:Create(dim, TweenInfo.new(0.15), { BackgroundTransparency = 0.45 }):Play()
	cardScale.Scale = if reduced then 1 else 0.82
	if not reduced then TweenService:Create(cardScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
	if not reduced then
		-- the flipbook, frame by frame from the clock; each strike frame plays its clank and shakes the card
		local t0 = os.clock()
		local shown = -1
		while alive() and not skipped do
			local f = math.floor((os.clock() - t0) * FPS)
			if f >= FRAMES then break end
			if f ~= shown then
				for n = shown + 1, f do
					local hit = table.find(IMPACT, n)
					if hit then
						sound(PF_SND.Clank[hit], if hit == 3 then 0.8 else 0.6, 0.95 + math.random() * 0.1)
						card.Position = UDim2.new(0.5, math.random(-3, 3), 0.47, math.random(2, 4))
						task.delay(0.05, function() card.Position = UDim2.fromScale(0.5, 0.47) end)
						flash.Size = UDim2.fromOffset(if hit == 3 then 150 else 110, if hit == 3 then 150 else 110)
						flash.ImageTransparency = if hit == 3 then 0.05 else 0.25
						TweenService:Create(flash, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 }):Play()
					end
				end
				shown = f
				showFrame(f)
			end
			RunService.RenderStepped:Wait()
		end
	end
	if not alive() then return end
	-- the stills (same shot as the last frame): the anvil, the tier plate, the hot plate on top
	sAnvil.ImageTransparency, sPlate.ImageTransparency, sHot.ImageTransparency = 0, 0, 0
	shot.ImageTransparency = 1
	if not skipped then
		if not reduced then
			sound(PF_SND.Hiss, 0.55)
			for i, s in ipairs(steam) do
				task.spawn(function()
					task.wait((i - 1) * 0.06)
					local p0 = UDim2.fromScale(0.384 + i * 0.03, 0.5)
					local t1 = os.clock()
					while os.clock() - t1 < 0.6 and alive() do
						local f = (os.clock() - t1) / 0.6
						s.Position = p0 - UDim2.fromScale(0, f * 0.25)
						s.Size = UDim2.fromOffset(60 + f * 50, 60 + f * 50)
						s.ImageTransparency = 0.35 + f * 0.65
						RunService.RenderStepped:Wait()
					end
					s.ImageTransparency = 1
				end)
			end
		end
		-- it cools: the hot layer fades off the tier-coloured plate
		local c0 = os.clock()
		local cool = 0.35
		while os.clock() - c0 < cool and not skipped and alive() do
			sHot.ImageTransparency = ((os.clock() - c0) / cool) ^ 0.8
			RunService.RenderStepped:Wait()
		end
	end
	if not alive() then return end
	sHot.ImageTransparency = 1
	-- the ring in the tier colour + the reveal
	ring.ImageColor3 = tc
	ring.Size = UDim2.fromOffset(80, 80)
	ring.ImageTransparency = if reduced then 0.6 else 0.15
	TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1, Size = UDim2.fromOffset(240, 240) }):Play()
	reveal.Visible = true
	revealScale.Scale = if reduced then 1 else 0.6
	if not reduced then TweenService:Create(revealScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
	skipHint.Visible = false
	Audio.PlayUI("TierUnlocked")
	skipped = false
	waitOr(if reduced then 0.8 else 0.5)
	-- (Studio only, for screenshots: Workspace attribute TestForgeHold holds the reveal for that many seconds)
	local hold = if RunService:IsStudio() then workspace:GetAttribute("TestForgeHold") else nil
	if type(hold) == "number" then waitOr(hold) end
	if not alive() then return end
	TweenService:Create(dim, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(cardScale, TweenInfo.new(0.2), { Scale = 0.88 }):Play()
	task.wait(0.2)
	if not alive() then return end
	momentGui.Enabled = false
end

