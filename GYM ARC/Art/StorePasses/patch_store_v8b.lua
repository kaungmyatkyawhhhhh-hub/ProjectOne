-- store-design v8b (7 Dec): with SKINS on, 5 tabs ran under the coin counter (COINS hidden). The tab row now gets a
-- UIScale that makes it end 8 px before the coin counter (never bigger than 1, never under 0.7), on every screen size.
local SSS = game:GetService("ScriptEditorService")
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end
rep([=[-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=], [=[do -- (7 Dec v8b) the tab row always ends before the coin counter
	local function fitTabs()
		local gui = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Store")
		local panel = gui and gui:FindFirstChild("Panel", true)
		local row = panel and panel:FindFirstChild("TitleRow")
		local tabs = row and row:FindFirstChild("Tabs")
		local coins = panel and panel:FindFirstChild("Coins")
		if not (tabs and coins and coins.AbsoluteSize.X > 0) then return end
		local s = tabs:FindFirstChild("FitScale") or New("UIScale", { Name = "FitScale", Parent = tabs })
		local natural = tabs.AbsoluteSize.X / math.max(s.Scale, 0.01)
		local avail = coins.AbsolutePosition.X - 8 - tabs.AbsolutePosition.X
		if natural <= 0 then return end
		local want = math.clamp(avail / natural, 0.7, 1)
		if math.abs(want - s.Scale) > 0.005 then s.Scale = want end
	end
	local refreshOld8b = refresh
	refresh = function(...)
		refreshOld8b(...)
		task.defer(fitTabs)
	end
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=])
assert(loadstring(src))
SSS:UpdateSourceAsync(sc, function() return src end)
return "v8b applied"
