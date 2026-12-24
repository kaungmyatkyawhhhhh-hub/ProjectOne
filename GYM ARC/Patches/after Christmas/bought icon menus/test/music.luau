-- lune run music.luau <folder with MusicPlayerClient, TopBar, RightColumn>: opens the music row on a pretend phone and a PC. What steps aside, where the volume card stands, does the row fold by itself?
local fs, luau, process, roblox = require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/roblox")
local at, fails = process.args[1], 0
local function say(ok, what) print(if ok then "ok  " else "FAIL", what) if not ok then fails += 1 end end
local function signal() local s = { list = {} } function s:Connect(fn) table.insert(s.list, fn) end function s.fire(...) for _, fn in s.list do fn(...) end end return s end
local V2, U2 = roblox.Vector2, roblox.UDim2
local function any() -- something that answers everything
	local t
	t = setmetatable({}, { __index = function() return function() return t end end, __call = function() return t end })
	return t
end
local function between(name, from, to) -- one function out of a big script
	local s = fs.readFile(at .. "/" .. name .. ".luau")
	local a = assert(s:find(from, 1, true), name .. ": " .. from)
	local b = assert(s:find(to, a, true), name .. ": " .. to)
	return s:sub(a, b - 1)
end
local function phone(width, pillX, pillY)
	local attributes, watch, delays = {}, {}, {}
	local me = { FindFirstChild = function() return nil end, WaitForChild = function() return nil end }
	function me:GetAttribute(k) return attributes[k] end
	function me:SetAttribute(k, v) if attributes[k] ~= v then attributes[k] = v if watch[k] then watch[k].fire() end end end
	function me:GetAttributeChangedSignal(k) watch[k] = watch[k] or signal() return watch[k] end
	local icons, hud = {}, { Coins = true, Level = true }
	local Icon = { new = function()
		local i = { events = {}, isSelected = false, widget = { Parent = true, AbsolutePosition = V2.new(pillX, pillY), AbsoluteSize = V2.new(44, 44), GetPropertyChangedSignal = function() return signal() end } }
		for _, n in { "setOrder", "setImage", "setLabel", "oneClick", "setMenu", "setImageScale", "setEnabled" } do i[n] = function(self) return self end end
		function i:setName(n) i.name = n icons[n] = i return i end
		function i:bindEvent(n, fn) i.events[n] = i.events[n] or {} table.insert(i.events[n], fn) return i end
		function i:fire(n) for _, fn in i.events[n] or {} do fn() end end
		function i:select() i.isSelected = true i:fire("selected") end
		function i:deselect() i.isSelected = false i:fire("deselected") end
		return i
	end, getIcon = function(n) return { setEnabled = function(_, on) hud[n] = on end } end }
	local volume = 1
	local Audio = { GetVolumes = function() return volume, 1 end, NowPlaying = function() return nil end, GetStation = function() return "Phonk" end, SetStation = function() end, Skip = function() end, VolumesChanged = { Event = signal() }, TrackChanged = { Event = signal() } }
	function Audio.SetVolumes(v) volume = v Audio.VolumesChanged.Event.fire() end
	local card = { AbsoluteSize = V2.new(236, 42) }
	local gui = setmetatable({}, { __index = function(t, k) if k == "AbsoluteSize" then return if rawget(t, "Enabled") then V2.new(width, 390) else V2.new(800, 600) end end }) -- (as in Roblox: off = a made-up size)
	local slide
	local Kit = { Card = function() return card end, OnScale = function() end, Text = function() return {} end, Slider = function(_, fn) slide = fn return {}, function() end end }
	local value = { UI = { TopBar = { Style = function(i) return i end, Icon = Icon }, Kit = Kit }, Audio = Audio, Config = { Sounds = {}, UI = { Glyphs = {} }, GlowUI = { On = function() return false end } } }
	value.WaitForChild = function(_, k) return value[k] end
	value.Config.WaitForChild = function(_, k) return value.Config[k] end
	local store = { WaitForChild = function(_, k) return if k == "Shared" then value else { PlayerAction = { FireServer = function() end } } end }
	local camera = { ViewportSize = V2.new(width, 390), GetPropertyChangedSignal = function() return signal() end }
	local env = { game = { GetService = function(_, n) return if n == "Players" then { LocalPlayer = me } elseif n == "ReplicatedStorage" then store else {} end }, require = function(x) return x end, workspace = { CurrentCamera = camera },
		script = any(), Instance = { new = function(c) return if c == "ScreenGui" then gui else {} end }, Enum = roblox.Enum, UDim2 = U2, Vector2 = V2, Color3 = roblox.Color3,
		task = { spawn = function() end, delay = function(t, fn) table.insert(delays, { t, fn }) end, wait = function() end } }
	luau.load(fs.readFile(at .. "/MusicPlayerClient.luau"), { environment = env, injectGlobals = true })()
	-- the two functions that show and hide the tiles and the right column
	local tiles, column = { Enabled = true }, { Enabled = true }
	local bus = { MenuOpen = false, InQuietStart = function() return false end }
	local env2 = { UIBus = bus, SideMenu = { IsHidden = function() return false end }, geneticsOpen = false, shown = true, tileGui = tiles, tutorialShown = false, Icon = { container = {} }, game = { GetService = function(_, n) return if n == "Players" then { LocalPlayer = setmetatable({ FindFirstChildOfClass = function() end }, { __index = me }) } else { MenuIsOpen = false } end },
		require = function() return { LayoutMode = function() return "phone" end } end, script = { Parent = {} }, gui = column, geneticsUp = false, coverOpen = function() return false end, liftHidden = function() return false end, Players = { LocalPlayer = me }, idle = {}, tutorialHid = false, Theme = {} }
	local top = luau.load(between("TopBar", "local function refreshVisible()", "-- (6 Dec, owner screenshot: the CANDY CANES pill") .. "\nreturn refreshVisible", { environment = env2, injectGlobals = true })()
	local right = luau.load(between("RightColumn", "	local function refreshCovered()", "	-- (hidden behind the main menu:") .. "\nreturn refreshCovered", { environment = env2, injectGlobals = true })()
	return { music = icons.Music, icons = icons, card = card, tiles = tiles, column = column, hud = hud, look = function() top() right() end, late = function() local list = delays delays = {} for _, d in list do if d[1] == 8 then d[2]() end end end, slide = function(v) slide(v) end }
end
for _, size in { { 667, 480 }, { 844, 610 }, { 1024, 700 } } do
	local p = phone(size[1], size[2], 8)
	p.look()
	say(p.tiles.Enabled and p.column.Enabled, size[1] .. ": tiles and growth card show before")
	p.music:select()
	p.look()
	say(not p.tiles.Enabled and not p.column.Enabled, size[1] .. ": both step aside while the row is open")
	say((p.hud.Coins == false and p.hud.Level == false) == (size[1] < 1000), size[1] .. ": coins and EXP give the row their room only on a phone")
	local x = p.card.Position.X.Offset
	say(x >= 8 and x + 236 <= size[1] - 8, size[1] .. ": the volume card is on the screen (" .. x .. " to " .. x + 236 .. ")")
	p.music:deselect()
	p.look()
	say(p.tiles.Enabled and p.column.Enabled, size[1] .. ": both come back when it folds")
	say(p.hud.Coins and p.hud.Level, size[1] .. ": coins and EXP come back too")
	p.music:select()
	p.late()
	p.look()
	say(not p.music.isSelected and p.tiles.Enabled and p.column.Enabled, size[1] .. ": forgotten open, it folds by itself and both come back")
end
do
	local p = phone(844, 610, 8)
	p.music:select()
	p.icons.MusicNext:select()
	p.slide(40)
	p.look()
	say(p.music.isSelected and not p.tiles.Enabled, "Next and the volume bar keep it open")
	local pc = phone(1920, 900, 8)
	pc.music:select()
	pc.late()
	pc.look()
	say(pc.music.isSelected and pc.tiles.Enabled and pc.column.Enabled and pc.card.Position.X.Offset == 900, "a PC: nothing changes")
end
print(if fails == 0 then "PASS" else fails .. " FAILED")
