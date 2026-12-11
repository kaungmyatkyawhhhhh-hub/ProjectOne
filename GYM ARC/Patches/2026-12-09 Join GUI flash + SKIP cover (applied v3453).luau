-- Edit-mode patch (9 Dec, owner live bug: "at the start, all the GUI's load for like a second and it ruins my experience").
-- ReplicatedFirst.LoadingScreen:
--  1. after PLAY (above all after a SKIP) the cover stays until the game's UI is ready (HUD screens built, HUD icons in,
--     no new screen for 0.5 s; max 6 s), then one fade. Owner: "they SKIP ... that's when the GUIs load visibly".
--  2. Roblox's own player list + toolbar (backpack) are switched off from the loading screen's
-- first frame, and the chat + emote menu are held off under the cover and given back when it fades.
-- Why: CoreGui draws ABOVE every PlayerGui screen, our cover included. The player list (LeaderboardClient) and the
-- toolbar (HotbarClient) were switched off only after those scripts had required Theme/Kit/TopBar/HudBottom (the
-- biggest modules), so on join Roblox's list, toolbar and chat drew over the loading screen until then.
-- Backup: ServerStorage.LoadingScreen_Before9DecFlash.
local SES = game:GetService("ScriptEditorService")
local scr = game.ReplicatedFirst.LoadingScreen
local src = SES:GetEditorSource(scr)
if not game:GetService("ServerStorage"):FindFirstChild("LoadingScreen_Before9DecFlash") then
	local b = Instance.new("StringValue") b.Name = "LoadingScreen_Before9DecFlash" b.Value = src b.Parent = game:GetService("ServerStorage")
end
local function rep(o, n)
	local a, b = string.find(src, o, 1, true)
	assert(a, "missing: " .. string.sub(o, 1, 60))
	assert(not string.find(src, o, b + 1, true), "twice: " .. string.sub(o, 1, 60))
	src = string.sub(src, 1, a - 1) .. n .. string.sub(src, b + 1)
end
rep([===[ReplicatedFirst:RemoveDefaultLoadingScreen()
]===], [===[ReplicatedFirst:RemoveDefaultLoadingScreen()

-- (9 Dec, owner live: "at the start, all the GUI's load for like a second") Roblox's own screens draw ABOVE every
-- PlayerGui screen, this cover included, and the player list / toolbar were switched off only once LeaderboardClient and
-- HotbarClient had required the big UI modules. From the first frame: the player list and toolbar off for good (ours
-- replace them; those scripts still switch them off too), the chat and emote menu off under the cover and given back
-- when it fades (fadeOut). Retried: SetCoreGuiEnabled can fail while the core scripts start.
local StarterGuiCore = game:GetService("StarterGui")
local CORE_OFF = { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack }
local CORE_UNDER = { Enum.CoreGuiType.Chat, Enum.CoreGuiType.EmotesMenu }
local coreBack = {} -- the CORE_UNDER types this screen switched off
local coreDone = false
task.spawn(function()
	for _ = 1, 40 do
		local ok = true
		for _, t in ipairs(CORE_OFF) do
			if not pcall(StarterGuiCore.SetCoreGuiEnabled, StarterGuiCore, t, false) then ok = false end
		end
		for _, t in ipairs(CORE_UNDER) do
			if not coreDone and coreBack[t] == nil then
				local okGet, on = pcall(StarterGuiCore.GetCoreGuiEnabled, StarterGuiCore, t)
				if okGet and on and pcall(StarterGuiCore.SetCoreGuiEnabled, StarterGuiCore, t, false) then coreBack[t] = true
				elseif not okGet then ok = false end
			end
		end
		if ok or coreDone then break end
		task.wait(0.1)
	end
end)
local function coreGiveBack()
	coreDone = true
	for t in pairs(coreBack) do pcall(StarterGuiCore.SetCoreGuiEnabled, StarterGuiCore, t, true) end
	coreBack = {}
end
task.spawn(function() -- (shortcut: whatever way this screen goes, the chat comes back with it)
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	local cover = pg:WaitForChild("LoadingScreen", 30)
	while cover and cover.Parent do cover.AncestryChanged:Wait() end
	coreGiveBack()
end)
]===])
rep([===[local function fadeOut()
	if done then return end
	done = true
	player:SetAttribute("LoadingDone", true)
]===], [===[-- (9 Dec, owner: "they SKIP the loading screen, and that's when the GUIs load visibly for ~1 s") after a SKIP the cover
-- went as soon as PLAY was pressed, while the HUD scripts were still building their screens and the HUD icons were
-- still downloading: each screen popped on as its script made it. Now the cover waits until the game's UI is ready:
-- the menu/world ready, the HUD icons in (hudIconsLoaded), the main HUD screens there and no new screen for 0.5 s.
-- Meanwhile only PLAY / SKIP go (the picture or the live map + the logo stay), then ONE fade. At most UI_WAIT s.
local UI_WAIT = 6
local lastGuiAdded = os.clock()
playerGui.ChildAdded:Connect(function(child) if child:IsA("LayerCollector") then lastGuiAdded = os.clock() end end)
local HUD_SCREENS = { "MainHud", "RightColumn", "HudBottom" }
local function uiReady(): boolean
	if not hudIconsLoaded or not player:GetAttribute("MenuReady") then return false end
	for _, name in ipairs(HUD_SCREENS) do
		if not playerGui:FindFirstChild(name) then return false end
	end
	return os.clock() - lastGuiAdded >= 0.5
end
local function fadeOut()
	if done then return end
	done = true
	for _, item in ipairs(gui:GetDescendants()) do
		if item.Name == "Play" or item.Name == "Skip" then
			if item:IsA("GuiObject") then item.Visible = false end
		end
	end
	if not uiReady() then
		-- (the wait can be seconds on a slow phone: the step line says so, so the picture never looks frozen)
		lineOverride = "GETTING THE GYM READY..."
		local statusLine = root:FindFirstChild("Status")
		if statusLine then statusLine.Visible = true end
		local waitStart = os.clock()
		while gui.Parent and not uiReady() and os.clock() - waitStart < UI_WAIT do task.wait(0.05) end
		player:SetAttribute("LoadUiWait", os.clock() - waitStart) -- (timing check: how long the cover held after PLAY)
	end
	-- (9 Dec batch 2 capture: after an early SKIP the HUD came on 0.2-0.5 s AFTER the cover had gone, area by area, a
	-- button jumping, the icons blank) when the picture still covers the screen (PLAY before the live map was shown) the
	-- HUD is switched on UNDER it (GuiGuard: HudUnderCover), gets ~0.65 s to ease in and lay out, then the picture and
	-- the HUD's finished screen meet in ONE fade
	if not worldShown and gui.Parent then
		player:SetAttribute("HudUnderCover", true)
		local hudWait = os.clock()
		while gui.Parent and os.clock() - hudWait < 1 do
			local mainHud = playerGui:FindFirstChild("MainHud")
			if mainHud and mainHud:IsA("ScreenGui") and mainHud.Enabled then break end
			task.wait(0.05)
		end
		task.wait(0.65)
	end
	player:SetAttribute("LoadingDone", true)
	coreGiveBack() -- (9 Dec) the chat / emote menu back as the cover fades
]===])
-- PLAY pressed before the live map was ready (a SKIP): the picture stays until fadeOut, no separate reveal
rep([===[function revealWorld()
	if worldShown then return end
]===], [===[function revealWorld()
	if worldShown then return end
	if player:GetAttribute("PlayPressed") then return end -- (9 Dec: after a SKIP the picture stays and goes in fadeOut's one fade)
]===])
-- the kit SKIP / PLAY are ImageButtons: they fade too (9 Dec capture: SKIP's blue face stayed after its word had gone)
rep([===[		elseif item:IsA("ImageLabel") then
			TweenService:Create(item, info, { ImageTransparency = 1 }):Play()
		elseif item:IsA("Frame") and item.BackgroundTransparency < 1 then]===], [===[		elseif item:IsA("ImageLabel") or item:IsA("ImageButton") then
			TweenService:Create(item, info, { ImageTransparency = 1, BackgroundTransparency = 1 }):Play()
		elseif item:IsA("Frame") and item.BackgroundTransparency < 1 then]===])
local fn, err = loadstring(src)
assert(fn, "compile: " .. tostring(err))
SES:UpdateSourceAsync(scr, function() return src end)
-- ReplicatedFirst.GuiGuard: the join counts as finished while the cover is still up once it says HudUnderCover
local gg = game.ReplicatedFirst.GuiGuard
local gsrc = SES:GetEditorSource(gg)
if not game:GetService("ServerStorage"):FindFirstChild("GuiGuard_Before9DecFlash") then
	local b = Instance.new("StringValue") b.Name = "GuiGuard_Before9DecFlash" b.Value = gsrc b.Parent = game:GetService("ServerStorage")
end
local o = [=[	if introPending == nil or on("LoadingScreen") then return false end]=]
local a1, b1 = string.find(gsrc, o, 1, true)
assert(a1 and not string.find(gsrc, o, b1 + 1, true), "GuiGuard anchor")
gsrc = string.sub(gsrc, 1, a1 - 1) .. [=[	-- (9 Dec) after a SKIP the loading screen keeps its picture up while the HUD comes on under it (HudUnderCover)
	if introPending == nil or (on("LoadingScreen") and not player:GetAttribute("HudUnderCover")) then return false end]=] .. string.sub(gsrc, b1 + 1)
assert(loadstring(gsrc), "GuiGuard compile")
SES:UpdateSourceAsync(gg, function() return gsrc end)
print("patch_flash applied")
