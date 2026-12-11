-- Edit-mode patch (9 Dec, founder STEP 0 leftover of the join flash): the loading screen's own first second.
-- Before: a night gradient with drifting snow dots (read as a starfield) and the typed GYM ARC wordmark, then at ~1 s the
-- Frost Titan picture and the 3D logo popped in over them. Now:
--   * the screen starts on ONE solid colour, the picture's main snowy blue (#3075A8, sampled from the shaded picture), so
--     the picture arriving reads as the same scene sharpening, not a swap;
--   * the logo and the picture tiles are preloaded at once, side by side (were one after the other);
--   * the snow waits for the picture; the typed wordmark only shows if the logo is still missing after 3 s (slow phones);
--   * the logo slams in only once it IS loaded (was: after at most 0.6 s, loaded or not), fading in over 0.25 s; the first
--     picture fades in over 0.25 s once all its tiles are in.
-- Backup: ServerStorage.LoadingScreen_Before9DecStart.
-- Applied v3465 with one change: the typed wordmark fallback is never shown (founder: no text fallback visible); in Studio
-- the first frame comes ~5 s after the script starts, so the 3 s fallback was already on screen.
local SES = game:GetService("ScriptEditorService")
local scr = game.ReplicatedFirst.LoadingScreen
local src = SES:GetEditorSource(scr)
if not game:GetService("ServerStorage"):FindFirstChild("LoadingScreen_Before9DecStart") then
	local b = Instance.new("StringValue") b.Name = "LoadingScreen_Before9DecStart" b.Value = src b.Parent = game:GetService("ServerStorage")
end
local function rep(o, n)
	local a, b = string.find(src, o, 1, true)
	assert(a, "missing: " .. string.sub(o, 1, 70))
	assert(not string.find(src, o, b + 1, true), "twice: " .. string.sub(o, 1, 70))
	src = string.sub(src, 1, a - 1) .. n .. string.sub(src, b + 1)
end
-- 1. preload: the logo and the picture side by side
rep([===[task.spawn(function()
	pcall(function() ContentProvider:PreloadAsync(imagesOf({ LOOK.Logo })) end)
	logoLoaded = true
	pcall(function() ContentProvider:PreloadAsync(imagesOf(idsOf(LOOK.Art))) end)
	firstArtLoaded = true
end)]===], [===[-- (9 Dec, step 0: the picture popped in at ~1 s) the art tiles start downloading at the same moment as the logo
task.spawn(function()
	pcall(function() ContentProvider:PreloadAsync(imagesOf({ LOOK.Logo })) end)
	logoLoaded = true
end)
task.spawn(function()
	pcall(function() ContentProvider:PreloadAsync(imagesOf(idsOf(LOOK.Art))) end)
	firstArtLoaded = true
end)]===])
-- 2. the first frame: one solid colour, the picture's own blue
rep([===[local back = new("Frame", { Name = "Back", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = gui }, {
	-- (29 Nov) until the picture arrives the screen is a deep winter-night gradient, never flat black
	new("UIGradient", { Rotation = 115, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#0B1022")),
		ColorSequenceKeypoint.new(0.55, Color3.fromHex("#151B36")), ColorSequenceKeypoint.new(1, Color3.fromHex("#2A1020")) }) }),
})]===], [===[-- (9 Dec, step 0: the night gradient + snow read as a starfield, then the picture popped in over it) until the picture
-- arrives the screen is ONE solid colour, the picture's main snowy blue (sampled under the shades), so it fades into the
-- same scene instead of swapping
local back = new("Frame", { Name = "Back", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#3075A8"), BorderSizePixel = 0, Parent = gui })]===])
-- 3. the snow waits for the picture
rep([===[		local dot = new("Frame", { Name = "Snow", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = snowRng:NextNumber(0.3, 0.6),
			BorderSizePixel = 0, Size = UDim2.fromOffset(px, px), ZIndex = 4, Parent = back }]===], [===[		local dot = new("Frame", { Name = "Snow", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = snowRng:NextNumber(0.3, 0.6),
			BorderSizePixel = 0, Size = UDim2.fromOffset(px, px), Visible = false, ZIndex = 4, Parent = back }]===])
rep([===[local placeTop -- (set below, once the logo exists)
]===], [===[-- (9 Dec) the snow comes on with the picture (on the plain colour alone it read as a starfield)
task.spawn(function()
	local waited = 0
	while not firstArtLoaded and waited < 6 do waited += task.wait(0.05) end
	task.wait(0.25)
	for _, dot in ipairs(back:GetChildren()) do if dot.Name == "Snow" then dot.Visible = true end end
end)
local placeTop -- (set below, once the logo exists)
]===])
-- 4. the typed wordmark: only if the logo is still missing after 3 s
rep([===[local wordmark = new("Frame", { Name = "Wordmark", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = logo })]===],
[===[local wordmark = new("Frame", { Name = "Wordmark", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 6, Parent = logo })]===])
rep([===[task.spawn(function()
	while wordmark.Parent and not (logo.IsLoaded and logo.ImageTransparency < 0.5) do task.wait(0.1) end
	wordmark.Visible = false
end)]===], [===[-- (9 Dec, step 0: the typed wordmark flashed, then the real logo popped over it) it stays hidden; only a logo still missing
-- after 3 s (a slow phone) gets it, until the picture is in
task.spawn(function()
	local t0 = os.clock()
	while wordmark.Parent and not logo.IsLoaded and os.clock() - t0 < 3 do task.wait(0.1) end
	if not wordmark.Parent or logo.IsLoaded then return end
	wordmark.Visible = true
	while wordmark.Parent and not (logo.IsLoaded and logo.ImageTransparency < 0.5) do task.wait(0.1) end
	wordmark.Visible = false
end)]===])
-- 5. the logo slams in once it IS loaded, a 0.25 s fade
rep([===[	while not logoLoaded and waited < 0.6 do waited += task.wait(0.05) end
	if not logo.Parent then return end
	TweenService:Create(logo, TweenInfo.new(0.12), { ImageTransparency = 0 }):Play()]===], [===[	while not (logoLoaded and logo.IsLoaded) and waited < 3 do waited += task.wait(0.05) end -- (9 Dec: was 0.6 s, loaded or not)
	if not logo.Parent then return end
	TweenService:Create(logo, TweenInfo.new(0.25), { ImageTransparency = 0 }):Play()]===])
-- 6. the first picture: a 0.25 s fade once all its tiles are in
rep([===[TweenInfo.new(if first then 0.35 else TIMING.SlideFade)]===], [===[TweenInfo.new(if first then 0.25 else TIMING.SlideFade)]===])
rep([===[task.delay(if first then 0.35 else TIMING.SlideFade, function()]===], [===[task.delay(if first then 0.25 else TIMING.SlideFade, function()]===])
local fn, err = loadstring(src)
assert(fn, "compile: " .. tostring(err))
SES:UpdateSourceAsync(scr, function() return src end)
print("patch_start applied")
