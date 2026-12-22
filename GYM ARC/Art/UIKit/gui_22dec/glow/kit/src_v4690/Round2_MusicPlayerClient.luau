local function run()
-- MusicPlayerClient (9 Dec 2026, clean-vibey; owner: "our game need to be clean and vibey too"). One pill in the left
-- top-bar row, after coins and EXP, in the same TopbarPlus pill look (TopBar.Style): a drawn speaker glyph + the playing
-- track's name (glyph only on a phone: no room in the row). A tap slides out four pills in the same row: BACK,
-- PAUSE/PLAY, NEXT and the station (PHONK = Config.Sounds.Radio, licensed DistroKid phonk/trap; AREA = each area's own
-- music as before). PAUSE is the music mute (the same saved "music" setting as the Settings window). The station is
-- saved (settings.musicStation; SettingsClient sets it before the music starts). Glyphs: Config.UI.Glyphs music_*.
-- Source in the vault: GYM ARC/Scripts/clean-vibey/MusicPlayerClient.luau
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TopBar = require(Shared.UI.TopBar)
local Audio = require(Shared.Audio)
local Sounds = require(Shared.Config.Sounds)
local UI = require(Shared.Config.UI)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Icon = TopBar.Icon
local GL = UI.Glyphs
-- (music_ prefixed in Config.UI.Glyphs, so they never replace another screen's icon of the same name)
local G = { sound = GL.music_sound, mute = GL.music_mute, play = GL.music_play, pause = GL.music_pause,
	next = GL.music_next, prev = GL.music_prev }
local MAX_CHARS = 14 -- (TopbarPlus caps a pill's width: longer names were cut at the pill's end)

local function save(changes)
	Remotes.PlayerAction:FireServer("SetSettings", changes)
end

-- track names: the radio's own short names (Config.Sounds.Radio.names), else the asset's name (asked once, cached)
local names = {}
local refresh -- (below)
local function trackName(soundId: string?): string
	local id = tonumber(string.match(soundId or "", "%d+$"))
	if not id then return "MUSIC" end
	local radio = Sounds.Radio
	if radio and radio.names and radio.names[id] then return radio.names[id] end
	if names[id] then return names[id] end
	names[id] = "MUSIC"
	task.spawn(function()
		local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, id, Enum.InfoType.Asset)
		if ok and info and type(info.Name) == "string" then
			local n = string.gsub(info.Name, "%b()", "")
			n = string.gsub(n, "^%s+", "")
			n = string.gsub(n, "%s+$", "")
			if n ~= "" then names[id] = string.upper(n) end
			if refresh then refresh() end
		end
	end)
	return names[id]
end
local function short(text: string): string
	if utf8.len(text) and utf8.len(text) > MAX_CHARS then
		return string.sub(text, 1, utf8.offset(text, MAX_CHARS - 1) - 1) .. "…"
	end
	return text
end

local main = TopBar.Style(Icon.new():setName("Music"):setOrder(3):setImage(G.sound):setLabel("MUSIC"))
local back = TopBar.Style(Icon.new():setName("MusicBack"):setImage(G.prev):oneClick(true))
local play = TopBar.Style(Icon.new():setName("MusicPlay"):setImage(G.pause):oneClick(true))
local nextIcon = TopBar.Style(Icon.new():setName("MusicNext"):setImage(G.next):oneClick(true))
local station = TopBar.Style(Icon.new():setName("MusicStation"):setLabel("PHONK"):oneClick(true))
main:setMenu({ back, play, nextIcon, station })
-- (22 Dec, GUI redo round 2) the pill left the walking HUD: MUSIC in the MORE drawer opens the same player (it takes the money
-- plate's place while it is open), and the volume stays in Settings too
local playerOpen = false
main:setEnabled(false)
-- (the drawn glyphs have a soft margin in their art: at TopbarPlus's 0.5 they read smaller than the coin icon)
for _, icon in ipairs({ main, back, play, nextIcon }) do pcall(icon.setImageScale, icon, 0.75) end

local function musicOn(): boolean
	local music = Audio.GetVolumes()
	return music > 0
end

-- Phone (narrow screen): the top row has no room. Even the glyph alone pushed the CHRISTMAS ADVENT tile ("50") out of
-- the right tile row (TopBar makeRoom steps the leftmost tiles aside), and the event's daily tile matters more. So on a
-- narrow screen the pill hid. (10 Dec, owner live phone bug: no music player on mobile) it is back on a phone as the GLYPH
-- ONLY (no track name): the same pill look, a tap opens the same player + VOLUME card. TopBar.makeRoom keeps the rows
-- apart (the ranked tiles TOP / XMAS / SHOW / PASS step into MENU when there is no room; DAILY and SETTINGS never do).
local function narrow(): boolean
	local cam = workspace.CurrentCamera
	return cam ~= nil and cam.ViewportSize.X < 1000
end

refresh = function()
	local on = musicOn()
	-- (9 Dec, MOCK C) hidden while seated too
	local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
	local machineHud = pg and pg:FindFirstChild("MachineHud")
	local seated = machineHud ~= nil and machineHud:IsA("LayerCollector") and machineHud.Enabled
	main:setEnabled(playerOpen) -- (10 Dec, owner: the music pill stays while seated, and on a phone)
	main:setImage(if on then G.sound else G.mute)
	main:setLabel(if narrow() then "" else short(if on then trackName(Audio.NowPlaying()) else "MUSIC OFF"))
	play:setImage(if on then G.pause else G.play)
	station:setLabel(if Audio.GetStation() == "Phonk" then "PHONK" else "AREA")
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if refresh then refresh() end
	end)
end

task.spawn(function()
	local was = nil
	while true do
		task.wait(0.25)
		local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
		local machineHud = pg and pg:FindFirstChild("MachineHud")
		local seated = machineHud ~= nil and machineHud:IsA("LayerCollector") and machineHud.Enabled
		if seated ~= was then
			was = seated
			if refresh then refresh() end
		end
	end
end)
back:bindEvent("selected", function()
	Audio.Skip(-1)
end)
nextIcon:bindEvent("selected", function()
	Audio.Skip(1)
end)
local lastOn = 1 -- (play brings back the player's own music level, not always full)
play:bindEvent("selected", function()
	local music, effects = Audio.GetVolumes()
	if music > 0 then lastOn = music end
	local value = if music > 0 then 0 else lastOn
	Audio.SetVolumes(value, effects)
	save({ music = value })
	refresh()
end)
station:bindEvent("selected", function()
	local value = if Audio.GetStation() == "Phonk" then "Area" else "Phonk"
	Audio.SetStation(value)
	save({ musicStation = value })
	refresh()
end)

-- (9 Dec, founder live v3465: "the music player shows only prev/pause/next/genre, no volume slider") while the player is
-- open, a kit card under its pill holds the music volume: VOLUME, the kit slider (gold kit handle), the percent. The same
-- saved "music" setting as the Settings row and PAUSE.
local Players = game:GetService("Players")
local Kit = require(Shared.UI.Kit)
local volGui = Instance.new("ScreenGui")
volGui.Name = "MusicVolume"
volGui.ResetOnSpawn = false
volGui.IgnoreGuiInset = false -- (the same space as the pill's AbsolutePosition)
volGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
volGui.DisplayOrder = 58 -- (over Coach Dex's box, 56: the player opened it on purpose)
volGui.Enabled = false
volGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local volCard = Kit.Card({ Name = "Card", Size = UDim2.fromOffset(236, 42), Parent = volGui }, {})
volCard.BackgroundTransparency = 0.05 -- (it floats over the HUD: solid, nothing shows through)
local volScale = Instance.new("UIScale")
volScale.Parent = volCard
Kit.OnScale(function(s) volScale.Scale = s end)
Kit.Text({ Name = "Label", Text = "VOLUME", Font = "Title", TextSize = 13, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(58, 18), TextXAlignment = Enum.TextXAlignment.Left, Parent = volCard })
local volPercent = Kit.Text({ Name = "Percent", Text = "100%", Font = "Title", TextSize = 13, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(40, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = volCard })
local pendingSave = nil
local _, setVolume = Kit.Slider(100, function(v)
	local _, effects = Audio.GetVolumes()
	if v > 0 then lastOn = v / 100 end
	Audio.SetVolumes(v / 100, effects)
	pendingSave = v / 100
	task.delay(0.4, function()
		if pendingSave ~= nil then save({ music = pendingSave }) pendingSave = nil end
	end)
end, { Name = "Volume", KitKnob = true, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 74, 0.5, 0), Size = UDim2.new(1, -128, 0, 24), Parent = volCard })
local function showVolume()
	local music = Audio.GetVolumes()
	local v = math.floor(music * 100 + 0.5)
	setVolume(v)
	volPercent.Text = if v == 0 then "OFF" else (v .. "%")
end
local function placeVolume()
	local widget = main.widget
	if not (widget and widget.Parent) then return end
	local p, s = widget.AbsolutePosition, widget.AbsoluteSize
	volCard.Position = UDim2.fromOffset(p.X, p.Y + s.Y + 8)
end
do
	local HudIcons = require(Shared.Config.HudIcons)
	HudIcons.Tiles.MoreMusic = HudIcons.Tiles.MoreMusic or { order = 28, label = "MUSIC", accent = Color3.fromHex("#B4BDCF"), image = G.sound }
	local tile = require(Shared.UI.SideMenu).Add("MoreMusic", "MUSIC")
	tile.Activated:Connect(function()
		playerOpen = true
		Players.LocalPlayer:SetAttribute("MusicOpen", true)
		main:setEnabled(true)
		refresh()
		task.defer(function() main:select() end)
	end)
end
main:bindEvent("selected", function()
	showVolume()
	placeVolume()
	volGui.Enabled = true
end)
main:bindEvent("deselected", function()
	volGui.Enabled = false
	playerOpen = false
	main:setEnabled(false)
	Players.LocalPlayer:SetAttribute("MusicOpen", nil)
end)
Audio.VolumesChanged.Event:Connect(showVolume)
Audio.TrackChanged.Event:Connect(refresh)
Audio.VolumesChanged.Event:Connect(refresh) -- (the Settings window's Music row too)
refresh()

end
run()
return true
