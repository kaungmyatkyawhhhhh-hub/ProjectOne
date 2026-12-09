-- Edit-mode patch (9 Dec, owner live bug: "at the start, all the GUI's load for like a second and it ruins my experience").
-- ReplicatedFirst.LoadingScreen: Roblox's own player list + toolbar (backpack) are switched off from the loading screen's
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
rep([===[	player:SetAttribute("LoadingDone", true)
]===], [===[	player:SetAttribute("LoadingDone", true)
	coreGiveBack() -- (9 Dec) the chat / emote menu back as the cover fades
]===])
local fn, err = loadstring(src)
assert(fn, "compile: " .. tostring(err))
SES:UpdateSourceAsync(scr, function() return src end)
print("patch_flash applied")
