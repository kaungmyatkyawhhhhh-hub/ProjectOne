-- GYM ARC, 10 Dec: join flash v2 (one fade) + windows built on first open (owner: "load them when they first open the GUI")
-- Plain-text replacements with checks; backups in ServerStorage.JoinLazy_Before10Dec. Returns a report.
local SSS = game:GetService("ServerStorage")
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local report = {}

local backup = SSS:FindFirstChild("JoinLazy_Before10Dec")
if not backup then
	backup = Instance.new("Folder")
	backup.Name = "JoinLazy_Before10Dec"
	backup.Parent = SSS
end

local function patch(script, edits)
	if not backup:FindFirstChild(script.Name) then script:Clone().Parent = backup end
	local src = script.Source
	for i, e in ipairs(edits) do
		local a, b = string.find(src, e[1], 1, true)
		if not a then error(script.Name .. " edit " .. i .. " not found") end
		if string.find(src, e[1], b + 1, true) then error(script.Name .. " edit " .. i .. " not unique") end
		src = string.sub(src, 1, a - 1) .. e[2] .. string.sub(src, b + 1)
	end
	script.Source = src
	table.insert(report, script.Name .. ": " .. #edits .. " edits")
end

------------------------------------------------------------------------
-- 1. Kit: a window's content (modal.prewarm) is built on its FIRST open, then kept
------------------------------------------------------------------------
patch(RS.Shared.UI.Kit, {
	{ [[	function modal.isOpen() return open end
]], [[	function modal.isOpen() return open end
	-- (10 Dec, owner: "instead of loading the GUIs when joining, how bout we load them when they first open the GUI")
	-- nothing of a window is drawn or filled at join: its content (modal.prewarm) is built on its first open, then kept
	local built = false
	function modal.isBuilt() return built end
]] },
	{ [[		waiting = false
		if activeModal and activeModal ~= modal then activeModal.close() end]], [[		waiting = false
		if not built then
			built = true
			if modal.prewarm then pcall(modal.prewarm) end
		end
		if activeModal and activeModal ~= modal then activeModal.close() end]] },
	{ [[Kit.Modals = {}
]], [[Kit.Modals = {}
-- (10 Dec) after the loading screen has faded: each window's pictures download quietly, one window at a time, never
-- drawn or built (Shared/Preload.Windows), so a first open isn't blank
function Kit.PreloadWindowArt()
	local ContentProvider = game:GetService("ContentProvider")
	local i = 1
	while i <= #Kit.Modals do
		local modal = Kit.Modals[i]
		if modal.gui and modal.gui.Parent then pcall(function() ContentProvider:PreloadAsync({ modal.gui }) end) end
		i += 1
		task.wait(0.25)
	end
end
]] },
})

------------------------------------------------------------------------
-- 2. Preload.Windows = the quiet picture download (no build, no draw)
------------------------------------------------------------------------
patch(RS.Shared.Preload, {
	{ [[	if ok and Kit.PrewarmAll then Kit.PrewarmAll(deadline, buildOnly) end]],
	  [[	-- (10 Dec) windows are built on their first open now (Kit.Modal); this only downloads their pictures, after the fade
	if ok and Kit.PreloadWindowArt then Kit.PreloadWindowArt() end]] },
})

------------------------------------------------------------------------
-- 3. LoadingScreen: no window pass under the cover (the DailyQuests flash at 99%); the bar never goes back
------------------------------------------------------------------------
patch(RF.LoadingScreen, {
	{ [[	local windowsStart = os.clock()
	pcall(Preload.Windows, if done then nil else os.clock() + TIMING.Windows, done)
	-- (28 Oct) the windows the time cap cut off are built in the background (not drawn), like after a SKIP; the world's
	-- assets already keep downloading behind (Preload.Assets)
	if not done and os.clock() - windowsStart >= TIMING.Windows - 0.05 then
		task.spawn(function() pcall(Preload.Windows, nil, true) end)
	end
	preloadFinished = true]], [[	-- (10 Dec, owner: "load them when they first open the GUI"; the live join showed the Daily Quests window flash over
	-- this screen at 99% while the window pass drew it) no window is built or drawn here any more: each builds on its
	-- first open (Kit.Modal). 4 s after the fade their pictures download quietly (Preload.Windows).
	task.spawn(function()
		while not player:GetAttribute("LoadingDone") do task.wait(0.5) end
		task.wait(4)
		pcall(Preload.Windows)
	end)
	preloadFinished = true]] },
	{ [[	local target = math.min(step + creep, 1)
]], [[	local target = math.min(step + creep, 1)
	-- (10 Dec live: 53% -> 36% -> 34%: a new step reset the creep below what was shown) the bar never goes back
	target = math.max(target, shown)
]] },
})

------------------------------------------------------------------------
-- 4. GuiGuard: the HUD comes in with the cover's fade, all at once, pictures loaded first; late screens fade in
------------------------------------------------------------------------
patch(RF.GuiGuard, {
	{ [[local player = Players.LocalPlayer]], [[local ContentProvider = game:GetService("ContentProvider")
local player = Players.LocalPlayer]] },
	{ [[local pending = {}
local easeIn]], [[local pending = {}
local easeIn
local joinReleasedAt = nil -- (10 Dec) when the HUD first came on
local lateEased = {}
local LATE_EASE = 10 -- s after that: a screen its script switches on fades in instead of popping]] },
	{ [[		if liftHeld[gui] ~= nil and gui.Enabled then
			liftHeld[gui] = true
			gui.Enabled = false
		end
	end)]], [[		if liftHeld[gui] ~= nil and gui.Enabled then
			liftHeld[gui] = true
			gui.Enabled = false
		end
		-- (10 Dec live join: the DAY 1 chip / boosts / cards popped on 0.6-3.5 s after the HUD) a HUD screen switched on in
		-- the first seconds after the join fades in like the rest
		if gui.Enabled and held[gui] == nil and liftHeld[gui] == nil and joinReleasedAt and not lateEased[gui]
			and os.clock() - joinReleasedAt < LATE_EASE and not isOwn(gui) then
			lateEased[gui] = true
			easeIn(gui)
		end
	end)]] },
	{ [[	if introPending == nil or (on("LoadingScreen") and not player:GetAttribute("HudUnderCover")) then return false end]],
	  [[	-- (10 Dec live: after PLAY the cover went, a bare frame, then the HUD piece by piece) the HUD comes on as the cover
	-- starts its fade (LoadingDone), so the two meet in one fade
	if introPending == nil or (on("LoadingScreen") and not player:GetAttribute("HudUnderCover") and not player:GetAttribute("LoadingDone")) then return false end]] },
	{ [[local EASE_ORDER = { MainHud = 0, TopbarStandard = 0, TopbarStandardClipped = 0, TopbarCentered = 0, TopbarCenteredClipped = 0,
	RightColumn = 0.1, ActiveBoosts = 0.16, TalentBar = 0.2, TalentEdges = 0.2, HudBottom = 0.24, Hotbar = 0.24 }
local EASE_LAST = 0.34
easeIn = function(gui)
	if not Theme then return end
	local shift = Kit and Kit.HudAsideParts[gui.Name]
	for _, child in ipairs(gui:GetChildren()) do
		if child:IsA("GuiObject") and child.Visible then
			Theme.FadeWindow(child, true, 0.28)
			if shift and child.Name == "Root" then
				child.Position = UDim2.fromOffset(shift.X, shift.Y)
				game:GetService("TweenService"):Create(child, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new() }):Play()
			end
		end
	end
end]], [[-- (10 Dec, owner on live: "we still have the GUI loading when i first join") no more area by area (0-0.34 s apart, read
-- as loading): every held screen comes on in the SAME frame and they fade up together, once their pictures are in
easeIn = function(gui)
	if not Theme then return end
	for _, child in ipairs(gui:GetChildren()) do
		if child:IsA("GuiObject") and child.Visible then Theme.FadeWindow(child, true, 0.3) end
	end
end
-- the held HUD screens' pictures download while the loading screen / menu is up; at the join the HUD waits for them
-- (at most ART_WAIT s), so no icon comes on blank
local ART_WAIT = 1.5
local artState = {} -- gui -> "loading" | "done"
local function preloadArt(gui)
	if artState[gui] then return end
	artState[gui] = "loading"
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ gui }) end)
		artState[gui] = "done"
	end)
end
local function artReady(): boolean
	local ready = true
	for gui, enabled in pairs(held) do
		if enabled and gui.Parent then
			preloadArt(gui)
			if artState[gui] ~= "done" then ready = false end
		end
	end
	return ready
end
task.spawn(function()
	while not joinReleased do
		for gui, enabled in pairs(held) do
			if enabled and gui.Parent then preloadArt(gui) end
		end
		task.wait(0.5)
	end
end)]] },
	{ [[		if joinDone then joinDoneAt = os.clock() end]], [[		if joinDone then
			joinDoneAt = os.clock()
			table.clear(artState) -- (a last pass for pictures set since: quick when they're in already)
		end]] },
	{ [[	local want = not joinDone or on("MenuScreen") or cutscenePlaying() or windowFirst]],
	  [[	local artWait = joinDone and not joinReleased and os.clock() - joinDoneAt < ART_WAIT and not artReady()
	local want = not joinDone or on("MenuScreen") or cutscenePlaying() or windowFirst or artWait]] },
	{ [[		holding = false
		joinReleased = true
		local back = {}
		for gui, enabled in pairs(held) do
			if gui.Parent and enabled then table.insert(back, gui) end
		end
		table.clear(held)
		for _, gui in ipairs(back) do
			pending[gui] = true
			task.delay(EASE_ORDER[gui.Name] or EASE_LAST, function()
				if pending[gui] and not holding and gui.Parent then
					pending[gui] = nil
					gui.Enabled = true
					easeIn(gui)
				end
			end)
		end]], [[		holding = false
		if not joinReleased then
			joinReleased = true
			joinReleasedAt = os.clock()
			player:SetAttribute("HudShownAt", joinReleasedAt) -- (Notify / the streak card wait a moment after it)
		end
		local back = {}
		for gui, enabled in pairs(held) do
			if gui.Parent and enabled then table.insert(back, gui) end
		end
		table.clear(held)
		for _, gui in ipairs(back) do
			gui.Enabled = true
			easeIn(gui)
		end]] },
})

------------------------------------------------------------------------
-- 5. Notices after the HUD: toasts wait 1.2 s after the HUD came on, the DAY streak card 2.5 s
------------------------------------------------------------------------
patch(RS.Shared.UI.Notify, {
	{ [[local function run()
	if running then return end]], [[-- (10 Dec live join: "Muscle of the Day" landed with the HUD still fading in, the DAY 1 card on top of it) a toast
-- waits until the HUD has been on 1.2 s (GuiGuard's HudShownAt; without one, 40 s after start)
local moduleStart = os.clock()
local function hudSettled(): boolean
	local at = Players.LocalPlayer:GetAttribute("HudShownAt")
	if type(at) == "number" then return os.clock() - at >= 1.2 end
	return os.clock() - moduleStart > 40
end
local function run()
	if running then return end]] },
	{ [[			if held or (UIBus.MomentOn() and not answer)]], [[			if held or not hudSettled() or (UIBus.MomentOn() and not answer)]] },
})
patch(SPS.DailyClient, {
	{ [[		if offSince and os.clock() - offSince >= 3 and not modal.isOpen()]], [[		local hudAt = Players.LocalPlayer:GetAttribute("HudShownAt") -- (10 Dec: never while the HUD is still fading in)
		if type(hudAt) == "number" and os.clock() - hudAt >= 2.5
			and offSince and os.clock() - offSince >= 3 and not modal.isOpen()]] },
})

return table.concat(report, "\n")
