-- MusicPlayerClient (9 Dec 2026, owner: "our game need to be clean and vibey too", Winter Arc has a music player at the
-- top left). One pill in the left top-bar row, after coins and EXP, in the same TopbarPlus pill look (TopBar.Style):
-- a speaker glyph + the playing track's name. A tap slides out four pills in the same row: BACK, PAUSE/PLAY, NEXT and the
-- station (PHONK = Config.Sounds.Radio, gym-edit phonk/trap from Roblox's licensed DistroKid library; AREA = each area's
-- own music as before). PAUSE is the music mute (the same saved "music" setting as the Settings window). The station is
-- saved (settings.musicStation; SettingsClient sets it before the music starts). Glyphs: Config.UI.Glyphs (kit art).
local Players = game:GetService("Players")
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
local _player = Players.LocalPlayer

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
-- (the drawn glyphs have a soft margin in their art: at TopbarPlus's 0.5 they read smaller than the coin icon)
for _, icon in ipairs({ main, back, play, nextIcon }) do pcall(icon.setImageScale, icon, 0.75) end

local function musicOn(): boolean
	local music = Audio.GetVolumes()
	return music > 0
end

-- Phone (narrow screen): the top row has no room. Even the glyph alone pushed the CHRISTMAS ADVENT tile ("50") out of
-- the right tile row (TopBar makeRoom steps the leftmost tiles aside), and the event's daily tile matters more. So on a
-- narrow screen the pill hides; the music volume stays in Settings. (9 Dec Play test, a06 sim)
local function narrow(): boolean
	local cam = workspace.CurrentCamera
	return cam ~= nil and cam.ViewportSize.X < 1000
end

refresh = function()
	local on = musicOn()
	main:setEnabled(not narrow())
	main:setImage(if on then G.sound else G.mute)
	main:setLabel(short(if on then trackName(Audio.NowPlaying()) else "MUSIC OFF"))
	play:setImage(if on then G.pause else G.play)
	station:setLabel(if Audio.GetStation() == "Phonk" then "PHONK" else "AREA")
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if refresh then refresh() end
	end)
end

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

Audio.TrackChanged.Event:Connect(refresh)
Audio.VolumesChanged.Event:Connect(refresh) -- (the Settings window's Music row too)
refresh()
