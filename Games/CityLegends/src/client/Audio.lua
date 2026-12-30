--[[
	Audio (client)
	All sound in the game. Built entirely from sound files that ship inside
	every Roblox client (rbxasset://sounds/...), so nothing can fail to load
	or be blocked by asset permissions:

	  engine    : Roblox's wind recording pitched way down, run through
	              distortion + EQ + tremolo. Pitch follows RPM, the tremolo gives
	              a lumpy idle that smooths out as revs rise, and a second
	              throttle-driven "growl" layer adds bite under load.
	  wind      : rushing air that grows with speed
	  tyres     : a high, filtered hiss/squeal while sliding
	  cut-ups   : swoosh + rising chime with the combo
	  crashes   : heavy impact + body thud, scaled by severity
	  backfire  : exhaust pops on high-rpm upshifts
	  UI        : button clicks
	  ambience  : low city night hum; reverb switches to "tunnel" inside the tunnel
	  rain      : looping rain bed faded in/out by Weather

	Any asset id put in Config.Sounds is checked and replaces the built-in layer
	only if it actually loads: the general ones at startup, a car's own when that
	car is first heard (Audio.loadCar).
	Layered real recordings per event: shared/SoundBank, played by SoundPlay.
]]

local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CityLayout = require(Shared:WaitForChild("CityLayout"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local Cars = require(Shared:WaitForChild("Cars"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))

local Audio = {}

local BUILTIN = {
	wind = "rbxasset://sounds/action_falling.ogg",
	boom = "rbxasset://sounds/impact_explosion_03.mp3",
	thud = "rbxasset://sounds/action_jump_land.mp3",
	swoosh = "rbxasset://sounds/action_get_up.mp3",
	tick = "rbxasset://sounds/volume_slider.ogg",
}

-- ids from Config.Sounds that passed the load check (each slot may be a list)
local custom: { [string]: { string } } = {}

local lastPick: { [string]: number } = {}
local function pickCustom(key: string): string?
	local list = custom[key]
	if list and #list > 0 then
		local i = math.random(1, #list)
		-- (28 Dec: never the same take twice running; a car's own sounds stay as they were)
		if i == lastPick[key] and #list > 1 and not (string.find(key, "^E[nx][gh]") or string.find(key, "^Shared") or key == "TyreSqueal" or key == "FlamePop") then
			i = i % #list + 1
		end
		lastPick[key] = i
		return list[i]
	end
	return nil
end
Audio.pickCustom = pickCustom
Audio.musicKeyBlocked = nil :: (() -> boolean)?

local function newSound(id: string, parent: Instance, volume: number, looped: boolean?): Sound
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.Looped = looped == true
	s.Parent = parent
	return s
end

local function effect(className: string, parent: Instance, props: { [string]: any }): Instance
	local e = Instance.new(className)
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

-- what lies under everything (city background, rain, traffic): steps back as one under a big moment. Never a car's own
-- engine in here
local bed = Instance.new("SoundGroup")
bed.Name = "Bed"
bed.Parent = SoundService
Audio.bed = bed
SoundPlay.bed = bed

---------------------------------------------------------------------
-- Startup: verify custom ids, set reverb, ambience
---------------------------------------------------------------------
function Audio.init()
	SoundService.AmbientReverb = Enum.ReverbType.City
	SoundService.DistanceFactor = 3.33 -- 1 stud ~= 0.3 m
	SoundService.RolloffScale = 0.6

	-- test-load the general ids (in parallel, during the loading screen)
	-- (21 Nov, owner: "make the loading screen ingame load fast") in the background: it held the start ~5 s (Studio
	-- Play); the music starts when it is done, and a car waits for it (Audio.waitReady) before its sounds are picked
	task.spawn(Audio.preload)
	-- night city ambience: distant traffic / wind hum
	local amb = newSound(BUILTIN.wind, SoundService, 0.06, true)
	amb.Name = "Ambience"
	amb.PlaybackSpeed = 0.42
	amb.SoundGroup = bed
	effect("EqualizerSoundEffect", amb, { LowGain = 4, MidGain = -6, HighGain = -30 })
	amb:Play()

	-- tunnel reverb when the camera is inside the tunnel
	local C = Config.City
	local tx0 = CityLayout.HighwayStartX + C.TunnelStart
	local tx1 = tx0 + C.TunnelLength
	local inTunnel = false
	RunService.Heartbeat:Connect(function()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local p = cam.CFrame.Position
		local now = p.X > tx0 and p.X < tx1 and math.abs(p.Z) < C.HighwayWidth / 2 + 2 and p.Y < 22
		if now ~= inTunnel then
			inTunnel = now
			SoundService.AmbientReverb = if now then Enum.ReverbType.StoneCorridor else Enum.ReverbType.City
		end
	end)
end

-- asks for these files (id -> the keys that use it); one that fails is asked for again later, so a phone that lost its
-- connection for a moment does not lose a car's sound until it joins again
local TRIES, AGAIN = 3, 20 -- times; seconds
local function probe(keysOf: { [string]: { string } }, try: number)
	local probes: { Sound } = {}
	for id in keysOf do
		local s = Instance.new("Sound")
		s.SoundId = id
		table.insert(probes, s)
	end
	if #probes == 0 then
		return
	end
	local why: { [string]: string } = {}
	pcall(function()
		ContentProvider:PreloadAsync(probes, function(contentId, status)
			local list = keysOf[contentId]
			if not list then
				return
			elseif status ~= Enum.AssetFetchStatus.Success then
				why[contentId] = status.Name
				return
			end
			keysOf[contentId] = nil
			for _, key in list do
				custom[key] = custom[key] or {}
				table.insert(custom[key], contentId)
			end
		end)
	end)
	for _, s in probes do
		s:Destroy()
	end
	if next(keysOf) == nil then
		return
	elseif try < TRIES then
		task.delay(AGAIN * try, probe, keysOf, try + 1)
		return
	end
	for id, list in keysOf do
		warn(`[CityLegends] sound {table.concat(list, ", ")} ({id}) did not load ({why[id] or "no answer"}); using the built-in sound`)
	end
end

local soundsReady = false -- the general ones are checked
local asked: { [string]: boolean }, checked: { [string]: boolean } = {}, {} -- by key of Config.Sounds

-- test-loads the sounds of these keys and waits for the answer, also when somebody else asked for one
local function fetch(keys: { string })
	local keysOf: { [string]: { string } } = {}
	local mine: { string } = {}
	for _, key in keys do
		local value = Config.Sounds[key]
		if asked[key] or value == nil then
			continue
		end
		asked[key] = true
		table.insert(mine, key)
		local ids = if type(value) == "table" then value else { value }
		for _, id in ids do
			if type(id) == "string" and id ~= "" then
				keysOf[id] = keysOf[id] or {}
				table.insert(keysOf[id], key)
			end
		end
	end
	probe(keysOf, 1)
	for _, key in mine do
		checked[key] = true
	end
	for _, key in keys do
		while asked[key] and not checked[key] do
			task.wait(0.1)
		end
	end
end

-- the bank's files come last, a little at a time: today's sounds stand in until then
local bankAsked = false
local function loadBank()
	if not bankAsked then
		bankAsked = true
		SoundPlay.loadAll()
	end
end

-- wait (at most maxWait seconds) until the sound check is done and your own car's recordings are in, so its engine is
-- the real one from the first second
function Audio.waitReady(maxWait: number)
	local by = os.clock() + maxWait
	local cars = workspace:FindFirstChild("PlayerCars")
	local mine = if cars then cars:FindFirstChild(Players.LocalPlayer.Name) else nil
	local loaded = false
	task.spawn(function()
		Audio.loadCar(if mine then mine:GetAttribute("CarId") else nil)
		loaded = true
	end)
	while not (soundsReady and loaded) and os.clock() < by do
		task.wait(0.1)
	end
	task.delay(15, loadBank)
end

-- (26 Dec) only the general sounds at the start: it was every sound of every car, 238 files, and the first car waited
-- for all of them. Music streams when its turn comes (playIndex skips a track that won't)
function Audio.preload()
	local general = {}
	for key in Config.Sounds do
		-- (28 Dec) what the bank has is loaded with the bank, not at the start; these four are also asked for by PedSounds
		if SoundPlay.inBank(key) and not (key == "Step" or key == "ThudSoft" or key == "ThudHeavy" or key == "Tumble") then
			continue
		end
		-- (the one per-car engine that swapped engines use is general)
		if key ~= "Music" and not string.find(key, "^Exhaust_") and (key == "Engine_ferrara_458" or not string.find(key, "^Engine_")) then
			table.insert(general, key)
		end
	end
	fetch(general)
	soundsReady = true
	for _, name in { "Click", "Open", "Close", "Tab", "Confirm", "Cash", "Error" } do
		SoundPlay.load("UI" .. name) -- (buttons are pressed long before the rest of the bank is in)
	end
	Audio.startMusic()
	task.delay(60, loadBank) -- (somebody who stays on foot)
end

---------------------------------------------------------------------
-- One-shots
---------------------------------------------------------------------
---------------------------------------------------------------------
-- Music: the radio (owner, 2026-10-30: stations by genre, Config.Radio), M to mute
---------------------------------------------------------------------
local musicSound: Sound? = nil
local musicTween: Tween? = nil -- (a big moment is turning the music down or up)
local musicMuted = false
local musicLevel = 1 -- the menu's music slider (0..1)

-- the music's volume now: the slider and the mute win over a tween that is still running
local function setMusic()
	if musicTween then
		musicTween:Cancel()
		musicTween = nil
	end
	if musicSound then
		musicSound.Volume = if musicMuted then 0 else (Config.Sounds.MusicVolume or 0.22) * musicLevel
	end
end
local station = 1
local order: { string } = {}
local index = 1

local function stationTracks(i: number): { string }
	if i == 1 then
		return Config.Sounds.Music or {}
	end
	local st = Config.Radio.Stations[i]
	return if st then st.tracks else {}
end

-- the next track (a track that won't load is skipped)
local function playIndex(m: Sound)
	if #order == 0 then
		m:Stop()
		return
	end
	local id = order[index]
	m.SoundId = id
	m.TimePosition = 0
	m:Play()
	task.delay(30, function() -- (a slow phone: the tracks are not loaded before)
		if m.SoundId == id and not m.IsLoaded and #order > 1 then
			index = index % #order + 1
			playIndex(m)
		end
	end)
end

local function tune(i: number)
	station = i
	order = table.clone(stationTracks(i))
	for k = #order, 2, -1 do
		local j = math.random(1, k)
		order[k], order[j] = order[j], order[k]
	end
	index = 1
	if musicSound then
		playIndex(musicSound)
	end
end

function Audio.stationName(): string
	if musicMuted then
		return "OFF"
	end
	local st = Config.Radio.Stations[station]
	return if st then st.name else "OFF"
end

-- the next station (after the last: off; then the first again)
function Audio.nextStation(): string
	if musicMuted then
		musicMuted = false
		setMusic()
		tune(1)
	elseif station >= #Config.Radio.Stations then
		Audio.toggleMusic()
	else
		tune(station + 1)
	end
	return Audio.stationName()
end

function Audio.startMusic()
	if musicSound then
		return
	end
	local m = newSound("", SoundService, (Config.Sounds.MusicVolume or 0.22) * musicLevel)
	m.Name = "Music"
	musicSound = m
	m.Ended:Connect(function()
		if #order > 0 then
			index = index % #order + 1
			playIndex(m)
		end
	end)
	tune(1)
	UserInputService.InputBegan:Connect(function(input, processed)
		-- in a car M switches the gearbox instead (Audio.musicKeyBlocked, set by Main)
		if not processed and input.KeyCode == Enum.KeyCode.M and not (Audio.musicKeyBlocked and Audio.musicKeyBlocked()) then
			Audio.toggleMusic()
		end
	end)
end

-- the main menu's sliders (2026-11-02): music and sound effects apart (Playbook), 0..1
function Audio.toggleMusic()
	musicMuted = not musicMuted
	setMusic()
end
function Audio.setMusicLevel(k: number)
	musicLevel = math.clamp(k, 0, 1)
	setMusic()
end
-- every other sound in the game goes through one SoundGroup whose volume the slider sets
local sfxGroup: SoundGroup? = nil
function Audio.setSfxLevel(k: number)
	if not sfxGroup then
		local g = Instance.new("SoundGroup")
		g.Name = "Effects"
		g.Parent = SoundService
		sfxGroup = g
		bed.Parent = g -- (a group in a group: the slider turns the bed down too)
		local function adopt(d: Instance)
			if d:IsA("Sound") and d ~= musicSound and d.Name ~= "Music" and d.SoundGroup == nil then
				d.SoundGroup = g
			end
		end
		for _, root in { workspace, SoundService } do
			for _, d in root:GetDescendants() do
				adopt(d)
			end
			root.DescendantAdded:Connect(adopt)
		end
	end
	(sfxGroup :: SoundGroup).Volume = math.clamp(k, 0, 1)
end

-- today's way: a Sound of its own. A car's own sounds (backfire, starter, blinker) come straight here: never the bank,
-- never the pitch rule
local function playNow(key: string, volume: number, speed: number?, parent: Instance?): Sound
	local id = pickCustom(key) or BUILTIN[key]
	if not id and SoundPlay.inBank(key) then
		local c = Config.Sounds[key] -- (not loaded yet: it loads now)
		id = if type(c) == "table" then c[1] else c
	end
	id = id or key
	local s = newSound(id, parent or SoundService, volume)
	s.PlaybackSpeed = speed or 1
	local cut = SoundPlay.cut(key, id) -- (a library file holds more than the one sound)
	if cut then
		s.Volume *= cut.volume or 1
		if cut.to then
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(cut.from or 0, cut.to)
			s.TimePosition = cut.from or 0
		end
	end
	s:Play()
	Debris:AddItem(s, 4)
	return s
end

-- hits, steps and pickups: another pitch every time, 0.92 to 1.08 round the caller's own (owner, 26 Dec)
-- Not here: music, windows and buttons (the bank varies those), the vault's wheel and its lamp (their pitch tells the player something)
-- RobNote climbs with every note in a row (0.05 a note): a fifth of the change, so the next one is always higher
local VARIES: { [string]: number } = { RobNote = 0.2 }
for _, key in { "Crash", "thud", "ThudSoft", "ThudHeavy", "HandThud", "HandClunk", "CutUp", "UICash", "RobRed", "RobCash", "RobStone", "RobBolt", "RobCrack", "RobGlassOut", "RobTruckHit", "RobFull", "Impact", "ShieldHit", "ShieldDown", "GunHitFast", "GunHitFar", "StunHit", "SedonaKick", "SedonaLand", "SedonaSwitch", "SedonaClip" } do
	VARIES[key] = 1
end
local unheard = Instance.new("Sound") -- what a caller gets when the bank kept quiet (too far, too many)

function Audio.play(key: string, volume: number, speed: number?, parent: Instance?): Sound
	local taken, s = SoundPlay.play(key, volume, speed, parent)
	if taken then
		return s or unheard
	end
	return playNow(key, volume, (speed or 1) * (if VARIES[key] then SoundPlay.pitch(key, VARIES[key]) else 1), parent)
end

-- (2026-11-26) the UI sound family (Config.Sounds.UI*): one sound per press. A button's own sound (Audio.ui) wins over
-- the plain click its kit button also plays: the click waits 30 ms and stays quiet if a UI sound came in between
local lastUi = 0
local UI_FALLBACK = { Tab = { "tick", 1.9 }, Open = { "swoosh", 1.3 }, Close = { "swoosh", 1.0 }, Confirm = { "tick", 2.2 }, Cash = { "tick", 2.6 }, LevelUp = { "boom", 1.0 }, Error = { "tick", 0.9 } }
local UI_VOLUME = { Tab = 0.5, Open = 0.5, Close = 0.45, Confirm = 0.6, Cash = 0.55, LevelUp = 0.7, Error = 0.5 }
-- the music and the bed step back under a big moment (NFS Unbound's mix rule: the most important sound wins), then return
local TweenService = game:GetService("TweenService")
local duckUntil, duckDepth = 0, 1
local function stepBack(depth: number, seconds: number)
	TweenService:Create(bed, TweenInfo.new(seconds), { Volume = depth }):Play()
	local m = musicSound
	if m and not musicMuted then
		local t = TweenService:Create(m, TweenInfo.new(seconds), { Volume = (Config.Sounds.MusicVolume or 0.22) * musicLevel * depth })
		musicTween = t
		t:Play()
	end
end
local function duck(depth: number, hold: number)
	local now = os.clock()
	-- (two big moments at once: the deeper one counts, they don't add up)
	duckDepth = if now < duckUntil then math.min(depth, duckDepth) else depth
	duckUntil = math.max(duckUntil, now + hold)
	stepBack(duckDepth, 0.03)
	task.delay(duckUntil - now, function()
		if os.clock() >= duckUntil - 0.01 then
			stepBack(1, 0.5)
		end
	end)
end
SoundPlay.onKey = function(length: number)
	duck(0.5, length) -- (-6 dB)
end
function Audio.ui(name: string, pitch: number?)
	local at = os.clock()
	lastUi = at
	-- a window closing as another opens (CARS in the menu opens the garage): only the opening is heard
	if name == "Close" then
		task.delay(0.04, function()
			if lastUi == at then
				Audio.uiNow(name, pitch)
			end
		end)
		return
	end
	Audio.uiNow(name, pitch)
end
function Audio.uiNow(name: string, pitch: number?)
	local key = "UI" .. name
	if custom[key] or SoundPlay.has(key) then
		Audio.play(key, UI_VOLUME[name] or 0.5, pitch)
	else
		local f = UI_FALLBACK[name] or { "tick", 1.6 }
		Audio.play(f[1], 0.35, f[2] * (pitch or 1) * (if name == "Cash" then SoundPlay.pitch("UICash") else 1))
	end
	if name == "LevelUp" then
		duck(0.35, 1.3)
	elseif name == "Confirm" then
		duck(0.6, 0.6)
	end
end
function Audio.click()
	local at = os.clock()
	task.delay(0.03, function()
		if lastUi >= at then
			return
		end
		if custom.UIClick or SoundPlay.has("UIClick") then
			Audio.play("UIClick", 0.5)
		else
			Audio.play("tick", 0.35, 1.6)
		end
	end)
end

-- cut-up reward: swoosh + a chime that climbs with the combo (a fifth of the pitch change, so it still climbs; all of it when
-- something is picked up)
local PICKED_UP = { CASH = true, CHIP = true, GIFT = true }
function Audio.cutUp(combo: number, label: string?)
	if custom.CutUp then
		Audio.play("CutUp", 0.55, 1.05)
	else
		Audio.play("swoosh", 0.55, 1.42 * SoundPlay.pitch("CutUp"))
	end
	local pitch = (1.4 + math.min(combo, 12) * 0.08) * SoundPlay.pitch("Chime", if label and PICKED_UP[label] then 1 else 0.2)
	Audio.play("tick", 0.5, pitch)
	task.delay(0.07, function()
		Audio.play("tick", 0.35, pitch * 1.26)
	end)
	if label and string.find(label, "THREAD") then
		task.delay(0.14, function()
			Audio.play("tick", 0.35, pitch * 1.5)
		end)
	end
end

function Audio.crash(severity: number)
	local k = math.clamp(severity / 120, 0.15, 1)
	if SoundPlay.play(if severity < 35 then "CrashLight" elseif severity < 80 then "CrashMedium" else "CrashHeavy", 0.35 + 0.65 * k) then
		return
	end
	local pitch = SoundPlay.pitch("Crash") -- (one for both layers)
	if custom.Crash then
		playNow("Crash", 0.35 + 0.65 * k, pitch)
		playNow("thud", 0.4 + 0.4 * k, 0.8 * pitch)
		return
	end
	local boom = playNow("boom", 0.25 + 0.55 * k, 0.8 * pitch)
	effect("EqualizerSoundEffect", boom, { LowGain = 6, MidGain = 0, HighGain = -12 })
	playNow("thud", 0.6 + 0.4 * k, 0.8 * pitch)
end

-- (2026-11-07) grinding a wall: the crash sound, short, quiet and high
function Audio.scrape(k: number)
	if SoundPlay.play("Scrape", k) then
		return
	end
	local pitch = SoundPlay.pitch("Scrape")
	if custom.Crash then
		playNow("Crash", 0.1 + 0.16 * k, 1.65 * pitch)
	else
		playNow("thud", 0.15 * k, 1.8 * pitch)
	end
end

function Audio.backfire(parent: Instance?)
	local s = playNow("boom", 0.18, 2.3 + math.random() * 0.4, parent)
	effect("EqualizerSoundEffect", s, { LowGain = -4, MidGain = 4, HighGain = -6 })
	if parent then
		s.RollOffMaxDistance = 300
	end
end

--[[
	Rain bed for Weather (looped, starts silent; the caller drives Volume).
	Uses Config.Sounds.Rain if one is configured and passed the load check;
	otherwise, when USE_BUILTIN_RAIN is on, a soft "shhh" made from the wind
	recording with the lows cut away. Returns nil when there is nothing to play.
]]
local USE_BUILTIN_RAIN = true
function Audio.rainLoop(): Sound?
	local id = pickCustom("Rain")
	if not id and not USE_BUILTIN_RAIN then
		return nil
	end
	local s = newSound(id or BUILTIN.wind, SoundService, 0, true)
	s.Name = "Rain"
	s.SoundGroup = bed
	if not id then
		s.PlaybackSpeed = 1.3
		effect("EqualizerSoundEffect", s, { LowGain = -26, MidGain = -3, HighGain = 2 })
	end
	s:Play()
	if not id and Config.Sounds.Rain then
		-- the recording is not in yet (this runs before the sounds are checked): the wind stands in, then it changes over
		task.spawn(function()
			for _ = 1, 120 do
				task.wait(1)
				local real = pickCustom("Rain")
				if real and s.Parent then
					s:ClearAllChildren()
					s.PlaybackSpeed, s.SoundId = 1, real
					s:SetAttribute("Real", true)
					s:Play()
					return
				end
			end
		end)
	elseif id then
		s:SetAttribute("Real", true) -- (much louder than the wind: client/Weather turns it down)
	end
	return s
end

-- big low "hit" for titles / cuts
function Audio.boom(volume: number?)
	if custom.Impact then
		Audio.play("Impact", volume or 0.55, 1)
		return
	end
	local s = playNow("boom", volume or 0.55, 0.55)
	effect("EqualizerSoundEffect", s, { LowGain = 8, MidGain = -4, HighGain = -20 })
	effect("ReverbSoundEffect", s, { DecayTime = 2.5, Density = 1, Diffusion = 1, DryLevel = 0, WetLevel = -4 })
end

-- a real car screaming past (falls back to a whoosh)
function Audio.passBy(volume: number?)
	if custom.PassBy then
		Audio.play("PassBy", volume or 0.8, 1)
	else
		Audio.whoosh(volume, 1.5)
	end
end

-- the blinker relay: a soft click on, a softer one off
function Audio.tick(on: boolean)
	local snd = playNow("tick", if on then 0.22 else 0.14, if on then 1.3 else 1.05)
	snd.Name = "BlinkerTick"
end

function Audio.engineStart(parent: Instance?)
	if custom.EngineStart then
		playNow("EngineStart", 0.6, 1, parent)
	end
end

function Audio.whoosh(volume: number?, speed: number?)
	local s = playNow("wind", volume or 0.5, speed or 1.8)
	effect("EqualizerSoundEffect", s, { LowGain = -6, MidGain = 3, HighGain = 0 })
	task.delay(0.6, function()
		if s.Parent then
			s:Stop()
		end
	end)
end

---------------------------------------------------------------------
-- Engine
---------------------------------------------------------------------
export type Engine = {
	update: (self: Engine, rpm: number, throttle: number, speedFrac: number, slip: number, timeScale: number?, screech: number?) -> (),
	shift: (self: Engine, up: boolean) -> (),
	setRunning: (self: Engine, on: boolean) -> (), -- engine off: only wind and tyres are heard
	crank: (self: Engine) -> (), -- the starter: the car's own start-up sound, else the shared one
	setLaunch: (self: Engine, on: boolean) -> (), -- launch control held (brake + throttle at a stop)
	setTunnel: (self: Engine, inside: boolean) -> (), -- in a tunnel: the engine twice as loud, with an echo
	setMods: (self: Engine, mods: any) -> (), -- the fitted parts' sound (CarStats.tuneOf)
	setRedline: (self: Engine, rpm: number) -> (),
	flame: (self: Engine, size: number) -> (),
	pop: (self: Engine, strength: number) -> (), -- one pop or crackle of the ECU's map
	-- (2026-11-09) heard from the driver's seat: softer and darker than outside
	setCabin: (self: Engine, inside: boolean) -> (),
	-- (2026-11-09) another player's car: duller the further away it is (studs)
	setDistance: (self: Engine, studs: number) -> (),
	destroy: (self: Engine) -> (),
}

-- a car's own exhaust recordings (Config.Sounds.Exhaust_<car id>_<part>), when they loaded
-- (2026-11-03, the SVJs: a fourth loop band, Low, and one-shots: Shift on each upshift, Downshift,
-- ShiftPop on a hard upshift, Pops on lifting off; Crackle stands in for both pops when missing)
-- (2026-11-03, the Bugattis: coast bands LowOff / MidOff / HighOff, the turbo whine loops Turbo and
-- Turbo2, and BlowOff; with Config.ExhaustBands each band is pitched from its recorded rpm)
-- (2026-11-09, the Revuelto: EWhine, the electric motors' whine pulling away)
local EXHAUST_PARTS = { "Start", "Idle", "Low", "Mid", "High", "Launch", "Crackle", "Redline", "Shift", "Downshift", "ShiftPop", "Pops", "LowOff", "MidOff", "HighOff", "Turbo", "Turbo2", "BlowOff", "EWhine", "Pull" }
local function exhaustSet(carId: string?): { [string]: string }?
	if not carId then
		return nil
	end
	local set: { [string]: string } = {}
	for _, k in EXHAUST_PARTS do
		local id = pickCustom("Exhaust_" .. carId .. "_" .. k)
		if id then
			set[k] = id
		end
	end
	return if set.Idle or set.Mid or set.High then set else nil
end

-- loads a car's own recordings, and its base car's when it has no set (a SPORT / TOP trim); waits until they are in.
-- Safe to call early and often
local carIn: { [string]: boolean } = {}
function Audio.loadCar(carId: string?)
	if not carId or carIn[carId] then
		return
	end
	local function own(id: string)
		local keys = { "Engine_" .. id }
		for _, part in EXHAUST_PARTS do
			table.insert(keys, "Exhaust_" .. id .. "_" .. part)
		end
		fetch(keys)
	end
	own(carId)
	local spec = Cars.get(carId) :: any
	if spec and spec.BaseId and not exhaustSet(carId) then
		own(spec.BaseId)
	end
	carIn[carId] = true
end

-- four-band sets (the SVJs): each band's loudness (owner, 2026-11-03: "make the low rev and mid
-- rev louder")
local BAND_GAIN = { Idle = 1, Low = 1.7, Mid = 1.7, High = 1 }

local CLASS_PITCH = { Sedan = 0.9, SUV = 0.82, Coupe = 1.0, Supercar = 1.08, Hypercar = 1.15 }

-- a swapped engine's sound (2026-11-06): the closest in the game by layout. There's one shared engine
-- loop and one high-revving recording, so a layout is that loop's pitch until the owner sends ids:
-- `high` = the high-revving one, I5 is the I6 pitched up (its warble)
local LAYOUT = {
	I4 = { pitch = 1.14 },
	I5 = { pitch = 1.24 },
	I6 = { pitch = 1.04 },
	V6 = { pitch = 0.98 },
	V8 = { pitch = 0.8 },
	V10 = { pitch = 0.95, high = true },
	R = { pitch = 1.42 },
	F4 = { pitch = 0.9 },
	F6 = { pitch = 0.88, high = true },
}

--[[
	parent: a BasePart for positional (3D) sound, or nil for 2D (the local
	player's own car always plays 2D so it sounds the same in every camera).
]]
local function buildEngine(class: string, parent: Instance?, carId: string?, layout: string?): Engine
	local holder = parent or SoundService
	local base = CLASS_PITCH[class] or 1
	local positional = parent ~= nil and parent:IsA("BasePart")

	-- a car's own engine (Config.Sounds["Engine_<car id>"]) when it loaded, else the shared one
	local own = if carId then pickCustom("Engine_" .. carId) else nil
	if own then
		base = 1
	end
	-- (a swapped engine: not the car's own sound, the closest to its layout)
	local swapped = if layout then LAYOUT[layout] else nil
	if swapped then
		own = if swapped.high then pickCustom("Engine_ferrara_458") else nil
		base = swapped.pitch
		carId = nil
	end
	local engineId = own or pickCustom("Engine")
	local squealId = pickCustom("TyreSqueal")
	local rumble = newSound(engineId or BUILTIN.wind, holder, 0, true)
	rumble.Name = "EngineRumble"
	local growl = newSound(BUILTIN.wind, holder, 0, true)
	growl.Name = "EngineGrowl"
	local wind = newSound(BUILTIN.wind, holder, 0, true)
	wind.Name = "SpeedWind"
	local tyres = newSound(squealId or BUILTIN.wind, holder, 0, true)
	tyres.Name = "TyreHiss"
	local squealVol = 0.95
	if squealId == "rbxassetid://5574755868" then
		squealVol = 0.36 -- (measured: four times louder than the one before)
		-- (the owner's screech, 28 Dec, is one skid of 2.7 s: only its loud part goes round, not the silence round it)
		tyres.PlaybackRegionsEnabled = true
		tyres.PlaybackRegion = NumberRange.new(0.35, 1.2)
		tyres.LoopRegion = NumberRange.new(0.35, 1.2)
	end

	local usingCustom = engineId ~= nil
	local tremolo: TremoloSoundEffect? = nil
	if not usingCustom then
		effect("DistortionSoundEffect", rumble, { Level = 0.5 })
		effect("EqualizerSoundEffect", rumble, { LowGain = 9, MidGain = -2, HighGain = -28 })
		tremolo = effect("TremoloSoundEffect", rumble, { Depth = 0.45, Duty = 0.55, Frequency = 6 }) :: TremoloSoundEffect
	end
	effect("DistortionSoundEffect", growl, { Level = 0.72 })
	effect("EqualizerSoundEffect", growl, { LowGain = -4, MidGain = 7, HighGain = -18 })
	effect("EqualizerSoundEffect", wind, { LowGain = -2, MidGain = 0, HighGain = -4 })
	if not squealId then
		effect("EqualizerSoundEffect", tyres, { LowGain = -30, MidGain = -6, HighGain = 6 })
	end

	for _, s in { rumble, growl, wind, tyres } do
		if positional then
			s.RollOffMode = Enum.RollOffMode.InverseTapered
			s.RollOffMinDistance = 12
			s.RollOffMaxDistance = 420
		end
		s:Play()
	end

	local dip = 0
	local smoothRpm = 0.1
	local running, power = true, 1
	-- the fitted parts' sound (setMods): louder and rawer, a turbo's whistle, a blow-off
	local mods: any = {}
	local loudK = 1
	local spoolSnd: Sound? = nil
	local spoolK = 0
	local liftBov = false
	-- in a tunnel (owner, 2026-11-03: "if you drive through the tunnel the car becomes 2 times
	-- louder"): every engine sound x2, eased in and out over half a second
	local tunnelWant, tunnelK = 0, 0
	local self = {} :: any

	-- the car's own exhaust: idle / mid / high loops crossfaded by rpm, plus launch control, the
	-- rev limiter and crackles on lift-off
	-- (2026-11-09) a SPORT / TOP trim plays its base car's set (a set of its own wins)
	local soundId = carId
	if carId and not exhaustSet(carId) then
		local spec = Cars.get(carId) :: any
		local baseId = spec and spec.BaseId
		if baseId and exhaustSet(baseId) then
			soundId = baseId
		end
	end
	local ex = exhaustSet(soundId)
	local layers: { [string]: Sound } = {}
	-- recorded-rpm bands (Config.ExhaustBands): sorted by rpm, and the car's redline in rpm
	local bandCfg = if soundId then Config.ExhaustBands[soundId] else nil
	local carVol = if soundId then (Config.ExhaustVolume[soundId] or 1) else 1 -- (the SV: half, owner)
	local startCfg = if soundId then Config.ExhaustStart[soundId] else nil -- a start-up clip's own timing
	local startGain = (startCfg and startCfg.gain) or 1
	-- (2026-11-09, the supercars' sets by real engine) the car's own tone on top of its family's set, each
	-- one-shot's loudness, the cabin (first person: softer, darker) and distance (another player's car:
	-- duller far away)
	local newSet = soundId ~= nil and Config.SupercarExhaust.Cars[soundId] == true
	local tone = if soundId then Config.ExhaustTone[soundId] else nil
	local tonePitch = (tone and tone.pitch) or 1
	local useTone = ex ~= nil and (newSet or positional)
	local toneEq: { EqualizerSoundEffect } = {}
	local cabinWant, cabinK, distK = 0, 0, 0
	local midShown, highShown = 1e9, 1e9
	local shots = bandCfg and bandCfg.shots
	local function shotK(kind: string): number
		return (shots and shots[kind]) or 1
	end
	local whineSnd: Sound? = nil
	local whineAt, whineCool = -1e9, 0
	local startSnd: Sound? = nil
	local startLive, startWaiting = false, false
	local loopRpm = bandCfg and bandCfg.loopRpm
	local coastCfg = bandCfg and bandCfg.coast
	local coastEq: { EqualizerSoundEffect } = {}
	local coastShown = 0
	local cutUntil, cutK = -1e9, 1
	local downCool = 0
	local bandList: { { name: string, rpm: number } } = {}
	local redlineRpm = if carId then CarStats.redline(carId) * 1000 else 7000
	local boost, seqK, bovCool = 0, 0, 0
	-- (29 Dec, owner: "the turbo tuning blowoff making it loud", "the exhaust needs to be stronger") a turbo part's blow-off and
	-- whistle stay under the exhaust
	local BOV, SPOOL = 0.4, 0.65
	-- lifting off: the throttle (smoothed by Driving) passes from high to low over a few frames, so a
	-- lift is "low now, and high a moment ago"
	local highAt, liftDone, boostAtHigh = -1e9, true, 0
	local startedAt = -1e9
	local launching = false
	local crackleCool = 0
	-- (28 Dec, the R35) a recording of one full-throttle pull (bandCfg.pull): its engine speed at each second is known, so it
	-- plays from the place that fits the car's revs, at the speed that keeps its note exactly on them, while the car really
	-- accelerates; cruising, lifting and the limiter stay with the steady loops. Only the player's own car
	local pull = if positional then nil else (bandCfg and bandCfg.pull)
	local pullK, pullLive, pullDone, rise, rpmWas, riseAt = 0, false, false, 0, 0, 0
	local function pullAt(x: number, from: number, to: number): number
		local c = pull.curve
		for k = 2, #c do
			if x <= c[k][from] or k == #c then
				local a, b = c[k - 1], c[k]
				return a[to] + (b[to] - a[to]) * math.clamp((x - a[from]) / (b[from] - a[from]), 0, 1)
			end
		end
		return c[1][to]
	end
	if ex then
		for _, k in { "Idle", "Low", "Mid", "High", "Launch", "Redline", "LowOff", "MidOff", "HighOff", "Turbo", "Turbo2", "Pull" } do
			local id = if k == "Pull" and not pull then nil else ex[k]
			if id then
				local snd = newSound(id, holder, 0, true)
				snd.Name = "Exhaust" .. k
				if positional then
					snd.RollOffMode = Enum.RollOffMode.InverseTapered
					snd.RollOffMinDistance = 14
					snd.RollOffMaxDistance = 520
				end
				snd:Play()
				layers[k] = snd
			end
		end
		if bandCfg then
			for name, rpm in bandCfg.bands do
				if layers[name] then
					table.insert(bandList, { name = name, rpm = rpm })
				end
			end
			table.sort(bandList, function(a, b)
				return a.rpm < b.rpm
			end)
		end
		if startCfg and ex.Start then
			-- (made now so it has loaded and starts the moment the key turns)
			local clip = newSound(ex.Start, holder, 0)
			clip.Name = "ExhaustStart"
			startSnd = clip
		end
		if coastCfg then
			for _, k in { "Low", "Mid", "High" } do
				if layers[k] then
					table.insert(coastEq, effect("EqualizerSoundEffect", layers[k], { LowGain = 0, MidGain = 0, HighGain = 0 }) :: EqualizerSoundEffect)
				end
			end
		end
		if useTone then
			local list: { Sound } = {}
			for _, snd in layers do
				table.insert(list, snd)
			end
			if startSnd then
				table.insert(list, startSnd)
			end
			for _, snd in list do
				local eq = effect("EqualizerSoundEffect", snd, { LowGain = (tone and tone.low) or 0, MidGain = 0, HighGain = 0 }) :: EqualizerSoundEffect
				eq.Name = "ToneEq"
				table.insert(toneEq, eq)
				if tone and (tone.drive or 0) > 0 then
					local fx = effect("DistortionSoundEffect", snd, { Level = math.clamp(tone.drive :: number, 0, 0.3) })
					fx.Name = "ToneFx"
				end
			end
		end
	end
	-- a one-shot from the car's set (pitch varied a little each time)
	local function oneShot(id: string, volume: number, pitch: number?)
		if pitch == nil then
			pitch = 0.96 + math.random() * 0.08
		end
		local snd = newSound(id, holder, volume * (1 + tunnelK) * carVol)
		snd.PlaybackSpeed = pitch or (0.96 + math.random() * 0.08)
		if positional then
			snd.RollOffMode = Enum.RollOffMode.InverseTapered
			snd.RollOffMinDistance = 14
			snd.RollOffMaxDistance = 520
		end
		snd:Play()
		Debris:AddItem(snd, 6)
	end
	-- (2026-11-21) the flutter's pitch: compressor surge chatters faster on two small turbos (higher, quicker) than
	-- on one big one (deeper, slower); a twin-turbo engine or the Twin-Turbo Kit = twin, the rest single
	local function flutterPitch(): number
		local twin = mods.twin or (layers.Turbo2 ~= nil) or (bandCfg ~= nil and bandCfg.twin == true)
		return (if twin then 1.12 else 0.86) * (0.97 + math.random() * 0.06)
	end
	-- pops and crackles: lifting off (Pops) or a hard upshift (ShiftPop); Crackle when either is missing
	local function crackle(volume: number, kind: string?)
		local id = if ex then (ex[kind or "Pops"] or ex.Pops or ex.Crackle) else nil
		if not id or crackleCool > 0 then
			return
		end
		crackleCool = if id == ex.Crackle then 1.2 else 0.35 -- (the crackle is a whole lift-off, 1.4 s)
		oneShot(id, volume)
	end

	-- the ECU's map: one pop or crackle, from the car's own set or the shared one. Louder and harder
	-- with a loud exhaust. A burble and a crackle are recordings of a whole lift-off: one plays, not one for every pop
	-- (owner, 28 Dec: "fix the burble sound"; it was one short pop played slowly, again and again)
	local clipAt = -1e9
	function self.pop(_, strength: number)
		if not running then
			return
		end
		local kind = mods.pop
		local whole = kind == "burble" or kind == "crackle"
		if whole then
			if os.clock() - clipAt < 1.3 then
				return
			end
			clipAt = os.clock()
			strength = 0.85
		end
		local id: string?
		if kind == "burble" then
			id = pickCustom("SharedBurble")
		elseif kind == "crackle" then
			id = pickCustom("SharedCrackle")
		elseif kind == "antilag" then
			id = pickCustom("SharedPops")
		else
			id = (ex and (ex.Pops or ex.Crackle)) or pickCustom("SharedPops")
		end
		if not id then
			Audio.backfire(if positional then parent else nil)
			return
		end
		local vol = if kind == "burble" then 0.95 elseif kind == "pop" then 0.7 elseif kind == "antilag" then 0.95 else 0.8
		vol *= strength * (1 + 0.12 * (mods.loud or 0)) * (if mods.decat then 1.15 else 1) * shotK("Pops")
		local snd = newSound(id, holder, vol * (1 + tunnelK) * carVol)
		snd.PlaybackSpeed = 0.94 + math.random() * 0.12
		local level = 0.1 * (mods.loud or 0) + (if mods.decat then 0.1 else 0)
		if level > 0 then
			effect("DistortionSoundEffect", snd, { Level = level })
		end
		if positional then
			snd.RollOffMode = Enum.RollOffMode.InverseTapered
			snd.RollOffMinDistance = 14
			snd.RollOffMaxDistance = 520
		end
		snd:Play()
		Debris:AddItem(snd, 6)
	end

	-- (28 Dec) the one deep bang of an exhaust flame (Driving/FlameRule says when), bigger flame = deeper and louder
	function self.flame(_, size: number)
		local id = pickCustom("FlamePop")
		if not running or not id then
			return
		end
		local snd = newSound(id, holder, 0.95 * math.clamp(size, 0.4, 1.6) * (1 + tunnelK) * math.max(carVol, 0.6))
		snd.PlaybackSpeed = (0.92 + math.random() * 0.16) * (1.08 - 0.1 * size)
		snd.PlaybackRegionsEnabled = true
		snd.PlaybackRegion = NumberRange.new(0.17, 1.05)
		if positional then
			snd.RollOffMode = Enum.RollOffMode.InverseTapered
			snd.RollOffMinDistance = 14
			snd.RollOffMaxDistance = 520
		end
		snd:Play()
		Debris:AddItem(snd, 4)
	end

	function self.setRedline(_, rpm: number)
		redlineRpm = rpm
	end

	function self.setMods(_, m: any)
		mods = m or {}
		local loud = mods.loud or 0
		loudK = 1 + 0.14 * loud + (if mods.decat then 0.08 else 0)
		local level = 0.09 * loud + (if mods.decat then 0.05 else 0)
		local list: { Sound } = { rumble, growl }
		for _, snd in layers do
			table.insert(list, snd)
		end
		for _, snd in list do
			local fx = snd:FindFirstChild("LoudFx") :: DistortionSoundEffect?
			if level > 0 and not fx then
				fx = effect("DistortionSoundEffect", snd, { Level = level }) :: any
				if fx then
					fx.Name = "LoudFx"
				end
			elseif fx then
				fx.Level = level
				fx.Enabled = level > 0
			end
		end
		-- a turbo's whistle (the car's own recording, if it has one, stays)
		if (mods.spool or 0) > 0 and not layers.Turbo and not spoolSnd then
			local id = pickCustom("SharedTurbo")
			if id then
				local snd = newSound(id, holder, 0, true)
				snd.Name = "TurboSpool"
				snd:Play()
				spoolSnd = snd
			end
		elseif (mods.spool or 0) <= 0 and spoolSnd then
			spoolSnd:Destroy()
			spoolSnd = nil
		end
	end

	-- screech 0..1: tyres crying on a hard launch / pull-away, on top of what the slip gives
	function self.update(_, rpm: number, throttle: number, speedFrac: number, slip: number, timeScale: number?, screech: number?)
		local ts = timeScale or 1
		power += ((if running then 1 else 0) - power) * 0.2
		tunnelK += (tunnelWant - tunnelK) * 0.06
		smoothRpm += (rpm - smoothRpm) * 0.25
		local r = math.clamp(smoothRpm - dip, 0.05, 1.1)
		dip = math.max(0, dip - 0.04)
		if usingCustom then
			-- recorded engine loop: pitch follows rpm, per-class character
			rumble.PlaybackSpeed = (0.62 + r * 1.05) * base * ts
			rumble.Volume = 0.5 + 0.3 * throttle
		else
			rumble.PlaybackSpeed = (0.26 + r * 0.6) * base * ts
			rumble.Volume = 0.5 + 0.2 * throttle
			if tremolo then
				-- lumpy idle, smooth at high revs
				tremolo.Frequency = 5 + r * 18
				tremolo.Depth = math.clamp(0.55 - r * 0.45, 0.08, 0.55)
			end
		end
		rumble.Volume *= power
		if ex then
			-- the recorded exhaust replaces the shared engine loop and growl
			rumble.Volume = 0
			local now = os.clock()
			crackleCool = math.max(0, crackleCool - 1 / 60)
			-- after the start-up sound, the idle comes in (a clip's own timing in Config.ExhaustStart;
			-- touching the throttle cuts the clip short and the engine answers at once)
			local sinceStart = now - startedAt
			if startLive and startCfg and startSnd then
				-- (the clock follows the clip, if it took a moment to load)
				if startWaiting and (startSnd.IsLoaded or sinceStart > 1.5) then
					startWaiting = false
					if startSnd.IsLoaded then
						startedAt = now - startSnd.TimePosition
						sinceStart = startSnd.TimePosition
					end
				end
				if throttle > 0.15 and sinceStart < startCfg.out then
					startWaiting = false
					startedAt = now - startCfg.out
					sinceStart = startCfg.out
				end
				if sinceStart >= startCfg.ends then
					startLive = false
					startSnd:Stop()
				else
					startSnd.Volume = 0.95 * carVol * startGain * math.clamp((startCfg.ends - sinceStart) / (startCfg.ends - startCfg.out), 0, 1)
				end
			end
			local fadeIn = if not ex.Start
				then 1
				elseif startCfg then math.clamp((sinceStart - startCfg.idleAt) / startCfg.fade, 0, 1)
				else math.clamp((sinceStart - 1.1) / 0.8, 0, 1)
			local load = 0.55 + 0.45 * throttle
			local limiter = r >= 0.97 and throttle > 0.6 and layers.Redline ~= nil
			local duck = if limiter or (launching and layers.Launch) then 0.35 else 1
			-- an upshift cuts the ignition: the note drops for a moment (bandCfg.shiftCut)
			cutK += ((if now < cutUntil then 0.4 else 1) - cutK) * 0.35
			duck *= cutK
			local wIdle = math.clamp(1 - (r - 0.15) / 0.25, 0, 1)
			local wMid = math.clamp((r - 0.15) / 0.25, 0, 1) * math.clamp(1 - (r - 0.6) / 0.25, 0, 1)
			local wHigh = math.clamp((r - 0.6) / 0.25, 0, 1)
			local wLow = 0
			if layers.Low then
				-- four bands (idle, low, mid, high), each fading into the next round its own rpm
				local C = { 0.12, 0.32, 0.56, 0.84 }
				local w = { 0, 0, 0, 0 }
				if r <= C[1] then
					w[1] = 1
				elseif r >= C[4] then
					w[4] = 1
				else
					for k = 1, 3 do
						if r >= C[k] and r <= C[k + 1] then
							local t = (r - C[k]) / (C[k + 1] - C[k])
							w[k], w[k + 1] = math.cos(t * math.pi / 2), math.sin(t * math.pi / 2) -- equal power
						end
					end
				end
				wIdle, wLow, wMid, wHigh = w[1], w[2], w[3], w[4]
			end
			-- a missing band borrows its neighbour
			if not layers.Mid then
				wIdle += wMid * 0.5
				wHigh += wMid * 0.5
			end
			if not layers.High then
				wMid += wHigh
			end
			local function set(k: string, w: number, pitch: number)
				local snd = layers[k]
				if snd then
					snd.Volume = 0.95 * w * load * duck * fadeIn * power * (if layers.Low then (BAND_GAIN[k] or 1) else 1)
					snd.PlaybackSpeed = pitch * ts * tonePitch
				end
			end
			if #bandList > 0 then
				-- recorded-rpm bands (the Bugattis): equal-power crossfade between neighbouring bands by
				-- rpm, each pitched from the rpm it was recorded at; on the throttle the "on" loops, off
				-- it the coast loops (or the same loop, quieter and darker)
				local rpmNow = r * redlineRpm
				-- each band is loudest at its own rpm and fades as its pitch moves away from it (a bell in
				-- log-pitch), so no loop is heard pitched far off; weights are equal-power
				local w: { number } = table.create(#bandList, 0)
				local sum = 0
				for k, band in bandList do
					local d = math.log(math.max(rpmNow, 300) / band.rpm)
					-- (the idle loop gives way quickly as the revs rise: pitched up it sounds thin)
					-- (`width`: how far each band reaches; narrower = one recording at a time)
					-- (`reachDown`: a band that covers the revs below it, with nothing recorded there)
					local sig = if band.name == "Idle" and d > 0
						then ((bandCfg and bandCfg.idleReach) or 0.28)
						elseif d < 0 and bandCfg and bandCfg.reachDown and bandCfg.reachDown[band.name] then bandCfg.reachDown[band.name]
						else ((bandCfg and bandCfg.width) or 0.4)
					w[k] = math.exp(-d * d / (2 * sig * sig))
					if k == 1 and rpmNow < band.rpm then
						w[k] = 1 -- below the lowest band: it alone
					elseif k == #bandList and rpmNow > band.rpm then
						w[k] = 1 -- above the highest
					end
					sum += w[k] * w[k]
				end
				sum = math.sqrt(math.max(sum, 1e-6))
				for k in w do
					w[k] /= sum
				end
				local on = math.clamp(throttle, 0, 1)
				-- (2026-11-03, the Aventador SV's 1,000 rpm loops sit right by its idle) near idle and off
				-- the throttle only the idle loop plays: the other bands fade in with the throttle or as
				-- the revs rise past the idle
				local idleRpm = bandCfg and bandCfg.bands.Idle
				local lift = if idleRpm then math.max(on, math.clamp((rpmNow - idleRpm * 1.15) / (idleRpm * 0.6), 0, 1)) else 1
				local gain = (bandCfg and bandCfg.gain) or 1
				local steady = 1
				local pullSnd = layers.Pull
				if pullSnd then
					local dt = math.clamp(now - riseAt, 1 / 240, 0.1)
					rise += ((rpmNow - rpmWas) / dt - rise) * (1 - math.exp(-13 * dt)) -- (the same on a slow phone)
					rpmWas, riseAt = rpmNow, now
					local top = pull.curve[#pull.curve]
					local fit = rpmNow / pullAt(pullSnd.TimePosition, 1, 2)
					if on < 0.6 or now < cutUntil or limiter or launching then
						pullLive, pullDone = false, false -- (a lift or a gear change: ready for the next pull)
					elseif pullLive then
						if fit < 0.78 or fit > 1.75 or rise < 120 or pullSnd.TimePosition > top[1] then
							pullLive, pullDone = false, true
						end
					elseif rise > (if pullDone then 700 else 350) and rpmNow > pull.curve[1][2] and rpmNow < top[2] * 0.93 and pullSnd.IsLoaded then
						-- (low gears rev faster than the recording: start a little ahead in it)
						local at = pullAt(rpmNow * math.clamp(1 + (rise / rpmNow - 0.22) * 0.25, 1, 1.2), 2, 1)
						pullSnd.TimePosition = at
						fit = rpmNow / pullAt(at, 1, 2)
						pullLive = true
					end
					pullK += ((if pullLive then 1 else 0) - pullK) * (1 - math.exp(-13 * dt))
					pullSnd.Volume = 1.15 * pullK * duck * fadeIn * power * gain * pull.gain
					pullSnd.PlaybackSpeed = math.clamp(fit, 0.6, 1.8) * tonePitch * ts
					steady = math.sqrt(1 - 0.95 * pullK * pullK)
				end
				for k, band in bandList do
					local pitch = math.clamp(rpmNow / band.rpm, 0.45, if band.name == "Idle" then ((bandCfg and bandCfg.idleTop) or 1.45) else 1.8) * ts
					if band.name == "Idle" and startCfg and startCfg.settleFrom then
						-- just started: the idle takes over from the clip's revs and settles down
						-- (2026-11-09: it starts at the clip's own revs, then follows the engine's)
						pitch += (startCfg.settleFrom / band.rpm * ts - pitch) * math.clamp(1 - (sinceStart - startCfg.idleAt) / (startCfg.settle or 2), 0, 1)
					end
					local main = layers[band.name]
					local coast = layers[band.name .. "Off"]
					local g = 1.15 * steady * w[k] * duck * fadeIn * power * gain * ((bandCfg and bandCfg.gains and bandCfg.gains[band.name]) or 1)
					if band.name ~= "Idle" then
						g *= lift
					end
					if band.name == "Idle" then
						main.Volume = g * (0.85 + 0.15 * on)
					elseif coast then
						main.Volume = g * (0.15 + 0.85 * on)
						coast.Volume = g * 0.9 * (1 - on)
						coast.PlaybackSpeed = pitch * tonePitch
					else
						main.Volume = g * (0.45 + 0.55 * on)
					end
					main.PlaybackSpeed = pitch * tonePitch * (if coast or band.name == "Idle" or on > 0.3 then 1 else 0.97)
				end
				if coastCfg and math.abs((1 - on) - coastShown) > 0.02 then
					coastShown = 1 - on
					for _, eq in coastEq do
						eq.MidGain = coastCfg.mid * coastShown
						eq.HighGain = coastCfg.high * coastShown
					end
				end
				-- the turbos: boost builds with throttle above ~1,800 rpm (with a little lag) and drops
				-- fast when you lift; the whine's pitch and loudness follow it
				local target = on * math.clamp((rpmNow - 1800) / 2200, 0, 1)
				boost += (target - boost) * (if target > boost then 0.035 else 0.14)
				if layers.Turbo then
					local whine = (bandCfg and bandCfg.whine) or 0.65
					layers.Turbo.Volume = 0.6 * ((bandCfg and bandCfg.turbo) or 1) * boost ^ 1.3 * power * fadeIn
					layers.Turbo.PlaybackSpeed = whine * (0.55 + 0.45 * boost) * (0.8 + 0.3 * math.clamp(rpmNow / redlineRpm, 0, 1)) * ts
				end
				if layers.Turbo2 then
					-- the second pair of the sequential turbos (the Chiron: from 3,800 rpm)
					local seq = (bandCfg and bandCfg.seq) or 0
					seqK += ((if seq > 0 and rpmNow > seq then 1 else 0) - seqK) * 0.05
					local whine = (bandCfg and bandCfg.whine) or 0.65
					layers.Turbo2.Volume = 0.45 * ((bandCfg and bandCfg.turbo) or 1) * boost ^ 1.3 * seqK * power * fadeIn
					layers.Turbo2.PlaybackSpeed = whine * 1.14 * (0.55 + 0.45 * boost) * (0.8 + 0.3 * math.clamp(rpmNow / redlineRpm, 0, 1)) * ts
				end
				-- the blow-off: lifting off under boost lets the pressure out
				bovCool = math.max(0, bovCool - 1 / 60)
				if throttle > 0.6 then
					boostAtHigh = boost
				end
				-- (owner, 2026-11-21: "dont add a turbo flutter until the player adds performance mods") a stock turbo car's
				-- recirculating valve is quiet; the flutter comes with a boost part (more boost, a downpipe, a BOV)
				if ex and ex.BlowOff and mods.boostMod and running and throttle < 0.3 and os.clock() - highAt < 0.4 and not liftDone and boostAtHigh > 0.3 and bovCool <= 0 then
					oneShot(ex.BlowOff, BOV * ((bandCfg and bandCfg.bov) or 1) * shotK("BlowOff") * (0.45 + 0.65 * boostAtHigh), flutterPitch())
					bovCool = 0.9
					boost *= 0.2
				end
			elseif layers.Low then
				-- each band's pitch follows the revs round the rpm it was recorded at
				local function bandPitch(centre: number, lo: number, hi: number): number
					return math.clamp((r + 0.1) / (centre + 0.1), lo, hi)
				end
				set("Idle", wIdle, bandPitch(0.12, 0.9, 1.5))
				set("Low", wLow, bandPitch(0.32, 0.75, 1.3))
				set("Mid", wMid, bandPitch(0.56, 0.8, 1.22))
				set("High", wHigh, bandPitch(0.84, 0.88, 1.15))
			else
				set("Idle", wIdle, math.clamp((r + 0.05) / 0.2, 0.85, 1.6))
				set("Mid", wMid, math.clamp(0.6 + r * 0.8, 0.75, 1.3))
				set("High", wHigh, math.clamp(0.55 + r * 0.53, 0.85, 1.22))
			end
			if layers.Redline then
				layers.Redline.Volume = if limiter then 0.95 * power * ((bandCfg and bandCfg.gains and bandCfg.gains.Redline) or 1) else 0
				layers.Redline.PlaybackSpeed = ts * tonePitch * (if loopRpm and loopRpm.Redline then math.clamp(r * redlineRpm / loopRpm.Redline, 0.9, 1.1) else 1)
			end
			if layers.Launch then
				layers.Launch.Volume = if launching then 0.95 * power * fadeIn else 0
				layers.Launch.PlaybackSpeed = ts * tonePitch * (if loopRpm and loopRpm.Launch then math.clamp(r * redlineRpm / loopRpm.Launch, 0.9, 1.1) else 1)
			end
			-- lift off at high revs: pops and crackles
			if running and throttle < 0.3 and os.clock() - highAt < 0.4 and not liftDone and r > 0.45 then
				if not (bandCfg and (bandCfg.noPops or bandCfg.liftPops == false)) then
					crackle(0.85 * shotK("Pops"))
				end
			end
			if throttle < 0.3 then
				liftDone = true
			end
			if throttle > 0.6 then
				highAt = os.clock()
				liftDone = false
			end
		end
		growl.PlaybackSpeed = (0.5 + r * 0.95) * base * ts
		growl.Volume = (0.08 + 0.42 * throttle) * math.clamp(r * 1.3, 0.2, 1) * (if usingCustom then 0.35 else 1) * power * (if ex then 0 else 1)
		downCool = math.max(0, downCool - 1 / 60)
		if loudK ~= 1 then
			rumble.Volume *= loudK
			growl.Volume *= loudK
			for _, snd in layers do
				snd.Volume *= loudK
			end
		end
		-- the turbo: boost builds with throttle and revs, a whistle follows it; lifting off under boost
		-- lets it out through the blow-off valve
		if (mods.spool or 0) > 0 then
			local want = throttle * math.clamp((r - 0.22) / 0.3, 0, 1)
			spoolK += (want - spoolK) * (if want > spoolK then 0.05 else 0.16)
			if spoolSnd then
				spoolSnd.Volume = SPOOL * (0.3 + (if mods.downpipe then 0.2 else 0)) * math.min(mods.spool, 1.2) * spoolK ^ 1.3 * power
				spoolSnd.PlaybackSpeed = 0.6 * (0.55 + 0.45 * spoolK) * (0.8 + 0.4 * r) * ts
			end
			if throttle > 0.6 then
				liftBov = true
			elseif liftBov and throttle < 0.3 then
				liftBov = false
				if (mods.bov or mods.boostMod) and spoolK > 0.3 and bovCool <= 0 and running then
					local id = (ex and ex.BlowOff) or pickCustom("SharedBlowOff")
					if id then
						oneShot(id, BOV * ((bandCfg and bandCfg.bov) or 1) * (0.4 + 0.5 * spoolK), flutterPitch())
						bovCool = 0.7
					end
					spoolK *= 0.25
				end
			end
		end
		if carVol ~= 1 then
			for _, snd in layers do
				snd.Volume *= carVol
			end
		end
		if tunnelK > 0.001 then
			local g = 1 + tunnelK
			rumble.Volume *= g
			growl.Volume *= g
			for _, snd in layers do
				snd.Volume *= g
			end
		end
		-- (2026-11-09) from the driver's seat the exhaust is softer and darker; another player's car gets
		-- duller with distance (its volume already falls off with distance)
		cabinK += (cabinWant - cabinK) * 0.15
		if cabinK > 0.005 then
			local c = 1 - 0.3 * cabinK
			for _, snd in layers do
				snd.Volume *= c
			end
		end
		if useTone then
			local mid = ((tone and tone.mid) or 0) - 2 * cabinK - 3 * distK
			local high = ((tone and tone.high) or 0) - 7 * cabinK - 12 * distK
			if math.abs(mid - midShown) > 0.15 or math.abs(high - highShown) > 0.15 then
				midShown, highShown = mid, high
				for _, eq in toneEq do
					eq.MidGain = mid
					eq.HighGain = high
				end
			end
		end
		-- (2026-11-09, the Revuelto) the electric motors' whine as it pulls away, fading as the speed builds
		if ex and ex.EWhine then
			whineCool = math.max(0, whineCool - 1 / 60)
			if running and not whineSnd and whineCool <= 0 and speedFrac < 0.02 and throttle > 0.25 then
				local snd = newSound(ex.EWhine, holder, 0)
				snd.Name = "ExhaustEWhine"
				if positional then
					snd.RollOffMode = Enum.RollOffMode.InverseTapered
					snd.RollOffMinDistance = 14
					snd.RollOffMaxDistance = 300
				end
				snd:Play()
				Debris:AddItem(snd, 4)
				whineSnd, whineAt, whineCool = snd, os.clock(), 4
			end
			local w = whineSnd
			if w then
				if not w.Parent or os.clock() - whineAt > 2.8 then
					whineSnd = nil
				else
					local k = math.clamp(speedFrac / 0.25, 0, 1)
					w.Volume = 0.35 * shotK("EWhine") * (1 - k) * power * carVol * (1 - 0.3 * cabinK)
					w.PlaybackSpeed = (0.75 + 0.9 * k) * ts
				end
			end
		end
		wind.PlaybackSpeed = (0.85 + speedFrac * 0.6) * ts
		-- the driver's own car: wind rushes in from walking pace and roars at speed
		wind.Volume = if positional then 0.55 * speedFrac ^ 1.8 else (if speedFrac > 0.02 then 0.12 + 1.0 * speedFrac ^ 1.3 else 0)
		local squeal = math.max(math.clamp((slip - 8) / 40, 0, 1), screech or 0)
		if squealId then
			tyres.PlaybackSpeed = (0.95 + squeal * 0.1) * ts
			tyres.Volume = squealVol * squeal
		else
			tyres.PlaybackSpeed = (2.4 + squeal * 0.4) * ts
			tyres.Volume = 0.55 * squeal
		end
	end

	-- (`rpmAfter`: the revs, 0..1 of the redline, the new gear runs at; Driving calls this the moment the
	-- gearbox changes gear, when the revs start to move)
	function self.shift(_, up: boolean, rpmAfter: number?)
		if not running then
			return
		end
		if up then
			dip = 0.22
			if bandCfg and bandCfg.shiftCut then
				cutUntil = os.clock() + bandCfg.shiftCut
			end
			if ex and ex.Shift then
				oneShot(ex.Shift, 0.8 * shotK("Shift"))
			end
			-- under boost the blow-off sighs on each upshift too (quieter than a lift-off)
			if ex and ex.BlowOff and mods.boostMod and boost > 0.5 and bovCool <= 0 then
				oneShot(ex.BlowOff, BOV * ((bandCfg and bandCfg.bov) or 1) * (0.4 + 0.3 * boost) * shotK("BlowOff"), flutterPitch())
				bovCool = 0.5
				boost *= 0.6
			end
			if mods.bov and spoolK > 0.4 and bovCool <= 0 then
				local id = (ex and ex.BlowOff) or pickCustom("SharedBlowOff")
				if id then
					oneShot(id, BOV * ((bandCfg and bandCfg.bov) or 1) * (0.3 + 0.35 * spoolK))
					bovCool = 0.5
				end
				spoolK *= 0.5
			end
			if smoothRpm > 0.8 and math.random() < 0.6 and not (bandCfg and (bandCfg.noPops or bandCfg.shiftPops == false)) and not mods.pop then
				if ex and (ex.ShiftPop or ex.Crackle) then
					crackle(0.9 * shotK("Pops"), "ShiftPop")
				else
					Audio.backfire(if positional then parent else nil)
				end
			end
		elseif ex and ex.Downshift and downCool <= 0 then
			-- the blip as it drops a gear, pitched to the revs it lands on (owner, 2026-11-03: "the
			-- downshift sound doesn't match the actual downshift")
			local at = Config.ExhaustShotRpm[ex.Downshift]
			local pitch = if at and rpmAfter then math.clamp(rpmAfter * redlineRpm / at, 0.7, 1.45) else nil
			oneShot(ex.Downshift, 0.85 * shotK("Downshift"), pitch)
			downCool = 0.18
		end
	end

	function self.setRunning(_, on: boolean)
		running = on
	end

	function self.crank(_)
		startedAt = os.clock()
		if startSnd then
			startSnd.Volume = 0.95 * carVol * startGain
			startSnd.TimePosition = 0
			startSnd:Play()
			startLive, startWaiting = true, not startSnd.IsLoaded
		elseif ex and ex.Start then
			local snd = newSound(ex.Start, holder, 0.95 * carVol)
			snd:Play()
			Debris:AddItem(snd, 10)
		else
			Audio.engineStart(if positional then parent else nil)
		end
	end

	function self.setLaunch(_, on: boolean)
		launching = on
	end

	function self.setTunnel(_, inside: boolean)
		tunnelWant = if inside then 1 else 0
	end

	function self.setCabin(_, inside: boolean)
		cabinWant = if inside and newSet then 1 else 0
	end

	function self.setDistance(_, studs: number)
		distK = math.clamp((studs - 40) / 360, 0, 1)
	end

	function self.destroy(_)
		for _, s in { rumble, growl, wind, tyres } do
			s:Destroy()
		end
		for _, snd in layers do
			snd:Destroy()
		end
		if startSnd then
			startSnd:Destroy()
		end
		if spoolSnd then
			spoolSnd:Destroy()
		end
		if whineSnd then
			whineSnd:Destroy()
		end
	end

	return self :: Engine
end

-- a car whose recordings are still on their way gets the shared engine first and its own the moment they are in
local SETTERS = { "setRunning", "setLaunch", "setTunnel", "setMods", "setRedline", "setCabin", "setDistance" }
local OTHERS = { "update", "shift", "crank", "pop", "flame" }
function Audio.engine(class: string, parent: Instance?, carId: string?, layout: string?): Engine
	local ownId = if layout and LAYOUT[layout] then nil else carId -- (a swapped engine plays none of the car's own)
	if ownId and not carIn[ownId] then
		task.spawn(Audio.loadCar, ownId)
	end
	if soundsReady and (not ownId or carIn[ownId]) then
		return buildEngine(class, parent, carId, layout)
	end
	local live = buildEngine(class, parent, nil, layout) :: any
	local told: { [string]: any }, gone = {}, false
	local front = {} :: any
	for _, name in SETTERS do
		front[name] = function(_, value: any)
			told[name] = { value }
			live[name](live, value)
		end
	end
	for _, name in OTHERS do
		front[name] = function(_, ...)
			live[name](live, ...)
		end
	end
	function front.destroy(_)
		gone = true
		live:destroy()
	end
	task.spawn(function()
		Audio.loadCar(ownId)
		while not soundsReady do
			task.wait(0.1)
		end
		if gone then
			return
		end
		live:destroy()
		live = buildEngine(class, parent, carId, layout)
		for name, value in told do
			live[name](live, value[1])
		end
	end)
	return front :: Engine
end

return Audio
