--[[
	test_switches (Edit, Studio only): turns a Play into a safe test and puts everything back.
	Load: python tools/tool_pack.py tools/ui_pack/test_switches.luau tools/ui_pack/play_kit.luau -> PATCH asset 133014134133489
	-> in Edit require(ClaudeTools.test_switches:Clone())(ClaudeTools.play_kit)
	  _G.testOn(new?)   test store + PreviewPhone + _PlayKit (new: + ServerScriptService._TestNew)
	  _G.shopTest(on)   false ids and prices for the products that don't exist yet
	  _G.freshOn()      after testOn: a brand new save, nothing unlocked
	  _G.testOff()      ALWAYS before a save or a script sync. "LIVE: true" = store, unlock, shop, kit and switches are right
	  _G.pull(stamp)    loads the sync pack of tools/sync_auto.py; _G.sum(list) = its checksum line
	The first sources are kept in ServerStorage._TestKeep (in no save: testOff takes it out), so a reload of this module loses nothing.
]]
local RS, SSS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService"), game:GetService("ServerStorage")
local function client() return game:GetService("StarterPlayer").StarterPlayerScripts.Client end
local LIVE = "CityLegends_v1"

local function find(side: string, name: string): any
	if side == "client" then return client():FindFirstChild(name, true) end
	if side == "shared" then return RS.Shared:FindFirstChild(name, true) end
	return SSS:FindFirstChild(name, true)
end
-- the sources as they were before a test
local function keep(s: any)
	local f = SS:FindFirstChild("_TestKeep") or Instance.new("Folder")
	f.Name = "_TestKeep"
	f.Parent = SS
	if not f:FindFirstChild(s.Name) then
		local c = s:Clone()
		c:ClearAllChildren()
		c.Parent = f
	end
end
local function swap(s: any, a: string, b: string): number
	keep(s)
	local at, to = string.find(s.Source, a, 1, true)
	if not at then return 0 end
	s.Source = string.sub(s.Source, 1, at - 1) .. b .. string.sub(s.Source, to + 1)
	return 1
end

return function(kit: ModuleScript?)
	if kit then
		_G.playKit = kit.Source
	end
	_G.sum = function(list)
		local out = {}
		for _, n in list do
			local side, name = n:match("^(%w+)/(.+)$")
			local s = find(side, name)
			if s then
				local t = s.Source:gsub("\r\n", "\n")
				local h = 0
				for i = 1, #t do h = (h * 31 + t:byte(i)) % 2147483647 end
				table.insert(out, n .. " " .. #t .. " " .. h)
			else
				table.insert(out, n .. " MISSING")
			end
		end
		return table.concat(out, ";")
	end
	_G.pull = function(stamp)
		for _ = 1, 14 do
			local ok, g = pcall(function() return game:GetService("InsertService"):LoadAsset(133014134133489) end)
			local k = ok and g:FindFirstChild("Load_" .. stamp, true)
			if k then return loadstring(k.Source)(g) end
			task.wait(4)
		end
		return "not there yet"
	end
	_G.testOn = function(new)
		local n = swap(find("server", "PlayerData"), LIVE, "CityLegends_test")
		workspace:SetAttribute("PreviewPhone", true)
		if not RS:FindFirstChild("_PlayKit") then
			local m = Instance.new("ModuleScript")
			m.Name = "_PlayKit"
			m.Source = _G.playKit or error("no play kit")
			m.Parent = RS
		end
		if new and not SSS:FindFirstChild("_TestNew") then
			local s = Instance.new("Script")
			s.Name = "_TestNew"
			s.Source = 'game:GetService("Players").PlayerAdded:Connect(function(p) p:SetAttribute("TestNewPlayer", true) end)\nfor _, p in game:GetService("Players"):GetPlayers() do p:SetAttribute("TestNewPlayer", true) end'
			s.Parent = SSS
		end
		return "TEST MODE ON " .. n
	end
	_G.shopTest = function(on)
		if not on then return "testOff puts the shop back" end
		local a, b = RS.Shared.Shop, client().ShopItems
		keep(a) keep(b)
		local n, price, rows = 9000, { 49, 149, 399, 799, 1699, 25, 699, 399 }, {}
		a.Source = string.gsub(a.Source, "id = 0([, ])", function(e) n += 1 table.insert(rows, "[" .. n .. "] = " .. (price[n - 9000] or 0)) return "id = " .. n .. e end)
		swap(a, "Shop.Gifts = { Cash2x = 0, DoublePay = 0, Vip = 0 }", "Shop.Gifts = { Cash2x = 9101, DoublePay = 9102, Vip = 9103 }")
		table.insert(rows, "[9101] = 399, [9102] = 199, [9103] = 249, [2094087139] = 399, [2094591074] = 199, [2094033148] = 249")
		local k = swap(b, "local prices: { [number]: number } = {}", "local prices: { [number]: number } = { " .. table.concat(rows, ", ") .. " }")
		return "SHOP TEST ON " .. n - 9000 .. " " .. k
	end
	_G.freshOn = function()
		-- (the whole name is replaced: it used to grow by a stamp each time, and a store name over 50 letters saves nothing)
		local pd = find("server", "PlayerData")
		return "FRESH " .. swap(RS.Shared.Config, "StudioUnlockAll = true", "StudioUnlockAll = false") .. " " .. swap(pd, string.match(pd.Source, "CityLegends_test[%w_]*") or "CityLegends_test", "CityLegends_test_n" .. os.time())
	end
	_G.testOff = function()
		local f = SS:FindFirstChild("_TestKeep")
		local back = 0
		for _, c in f and f:GetChildren() or {} do
			local s = find("server", c.Name) or find("shared", c.Name) or find("client", c.Name)
			-- (28 Dec: a script changed DURING the test came back old: only the switch itself is turned back in these two)
			local want = c.Source
			if c.Name == "PlayerData" then
				want = string.gsub(s.Source, "CityLegends_test[%w_]*", LIVE)
			elseif c.Name == "Config" then
				want = string.gsub(s.Source, "StudioUnlockAll = false", "StudioUnlockAll = true")
			end
			if s.Source ~= want then s.Source = want back += 1 end
		end
		if f then f:Destroy() end
		for _, o in { RS:FindFirstChild("_PlayKit") or false, SSS:FindFirstChild("_TestNew") or false } do
			if o then o:Destroy() end
		end
		for k in workspace:GetAttributes() do
			if string.find(k, "^Preview") or string.find(k, "^Test") or k == "FlatUi" or k == "GlassShot" or k == "CratesOff" or k == "LampPoolsOff" then workspace:SetAttribute(k, nil) end
		end
		local pd = find("server", "PlayerData").Source
		local ok = string.find(pd, LIVE, 1, true) and not string.find(pd, "CityLegends_test", 1, true) and string.find(RS.Shared.Config.Source, "StudioUnlockAll = true", 1, true) and not string.find(RS.Shared.Shop.Source, "9001", 1, true) and not string.find(client().ShopItems.Source, "9001", 1, true)
		return "LIVE: " .. tostring(ok ~= nil and ok ~= false) .. " (" .. back .. " scripts put back)"
	end
	return "switches ready"
end
