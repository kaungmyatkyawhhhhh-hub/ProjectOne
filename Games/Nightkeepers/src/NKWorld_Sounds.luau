-- NKWorld.Sounds: all sound in the game, 2D, with the Audio API. Effects are cues, music follows the State attributes.

-- MUSIC: to swap a track, change the ONE id on its line (the spare ids are ready to use, their settings are in TRACKS).
local MUSIC = {
	setup = 1837467266, -- Sneaky Ghost. Spare: 9045311328 Sneaking Around (no drums), 9042775767 Haunted Clock (plucked)
	fight = 1837467234, -- Trick or Treat. Spare: 1841274055 Halloween Funk, 9045306593 Sneaking Around (full)
	boss = 1837467198, -- Night of the Ghouls. Spare: 1836009678 Fast Paced Halloween, 1836271798 Spooky Chase
	hiding = 9042775627, -- Haunted Clock (ticking). Spare: 1846896719 The Clock Is Ticking 1, 1839998128 Coconut Clock
	win = 1839881844, -- Spinning Around (b). Spare: 1844278029 Cartoon Time 3, 1839894584 Go for Gold (d)
	lose = 1846887882, -- Fun Sting (f). Spare: 1846942478 Loser Sting Four B, 1839853689 Fun Effect 24
}
-- vol evens out the measured loudness; from = first start; loop = { start, end } in seconds; len = where a short tune is cut; low = bass change in dB (phones lose bass)
local TRACKS: { [number]: any } = {
	[1837467266] = { vol = 0.18, loop = { 25.78, 61.78 } },
	[9045311328] = { vol = 0.4, loop = { 23.18, 99.76 } },
	[9042775767] = { vol = 0.19, loop = { 19.78, 96.58 } },
	[1837467234] = { vol = 0.7, from = 23.58, loop = { 23.58, 110.64 }, low = -6 },
	[1841274055] = { vol = 0.29, from = 19.58, loop = { 19.58, 100.78 }, low = -4 },
	[9045306593] = { vol = 0.78, loop = { 23.18, 99.78 } },
	[1837467198] = { vol = 0.35, from = 36, loop = { 32.78, 82.76 } },
	[1836009678] = { vol = 0.38, from = 38.78, loop = { 38.78, 74.78 }, low = -4 },
	[1836271798] = { vol = 0.24, loop = { 5.98, 59.98 } },
	[9042775627] = { vol = 0.36, from = 5.98, loop = { 5.98, 82.79 }, low = -6 },
	[1846896719] = { vol = 0.8, from = 8 },
	[1839998128] = { vol = 0.77 },
	[1839881844] = { vol = 0.68, len = 3.4 },
	[1844278029] = { vol = 0.66, len = 4.1 },
	[1839894584] = { vol = 0.8, len = 4 },
	[1846887882] = { vol = 0.56, len = 1.9 },
	[1846942478] = { vol = 0.39, len = 5 },
	[1839853689] = { vol = 1, len = 1.8 },
}

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local NK = game:GetService("ReplicatedStorage"):WaitForChild("NK")
local State = NK:WaitForChild("State")
local Config = require(NK:WaitForChild("Config")) :: any
local player = Players.LocalPlayer
local Sounds = {}

-- files that ship with the engine
local BOOM, SPLASH, OOF, OUCH, TICK = "impact_explosion_03.mp3", "impact_water.mp3", "oof.ogg", "ouch.ogg", "volume_slider.ogg"
local LAND, JUMP, UPSND, STEPS, SWIM, FALL = "action_jump_land.mp3", "action_jump.mp3", "action_get_up.mp3", "action_footsteps_plastic.mp3", "action_swim.mp3", "action_falling.ogg"
-- Creator Store, Pro Sound Effects: door chime, wood knock, arrow hit, silly voice, triangle
local CHIME, WOOD, ARROW, VOICE, TRIANGLE = "9114132512", "9126267420", "9113161312", "9118527948", "9116224196"

-- pri: 1 = most important. you = the player's own voices, never shared with the fight. duck = seconds the music dips.
-- Layer = { file, speed, speed spread, volume, longest seconds, delay, start inside the file, end speed }
local cues: { [string]: any } = {
	tap = { gap = 0.04, pri = 3, you = true, { TICK, 8, 0, 0.72, 0.08 } },
	place = { gap = 0.1, pri = 2, you = true, { LAND, 0.9, 0.06, 4, 0.3 }, { WOOD, 1.9, 0.06, 1.2, 0.25 } },
	upgrade = { gap = 0.1, pri = 2, you = true, { CHIME, 3, 0, 0.7, 0.2 }, { CHIME, 3.78, 0, 0.75, 0.2, 0.08 }, { CHIME, 4.76, 0, 0.9, 0.45, 0.16 } },
	sell = { gap = 0.1, pri = 3, you = true, { UPSND, 1.2, 0.1, 5, 0.5 }, { TICK, 3.4, 0, 0.45, 0.12, 0.05 }, { TICK, 2.4, 0, 0.45, 0.2, 0.15 } },
	deny = { gap = 0.15, pri = 3, you = true, { TICK, 1.9, 0, 0.5, 0.12 }, { TICK, 1.45, 0, 0.5, 0.2, 0.1 } },
	flare = { gap = 0.3, pri = 2, you = true, { SWIM, 3, 0.1, 6, 0.8 }, { BOOM, 2, 0.1, 0.25, 0.8, 0.45 }, { SPLASH, 0.6, 0, 0.12, 1.6, 0.45 } },
	right = { gap = 0.3, pri = 1, you = true, duck = 0.9, { CHIME, 1, 0, 0.5, 0.6 }, { CHIME, 1.26, 0, 0.5, 0.6, 0.1 }, { CHIME, 1.5, 0, 0.5, 0.6, 0.2 }, { CHIME, 2, 0, 0.65, 1, 0.3 }, { TRIANGLE, 1, 0, 0.5, 0.8, 0.3 }, { BOOM, 1, 0, 0.3, 1 } },
	wrong = { gap = 0.3, pri = 3, you = true, { OOF, 2, 0.2, 0.15, 0.3 }, { OOF, 1.5, 0.1, 0.13, 0.3, 0.16 } },
	clue = { gap = 0.2, pri = 2, you = true, duck = 0.6, { TICK, 2, 0, 0.6, 0.2 }, { TICK, 2.5, 0, 0.6, 0.2, 0.1 }, { TICK, 3, 0, 0.6, 0.2, 0.2 }, { TICK, 4, 0, 0.7, 0.4, 0.3 } },

	scout = { gap = 0.07, pri = 6, shot = true, { TICK, 2.6, 0.16, 0.16, 0.12 } },
	lantern = { gap = 0.12, pri = 6, shot = true, { SPLASH, 2.4, 0.16, 0.09, 0.35 } },
	arrow = { gap = 0.12, pri = 5, shot = true, { TICK, 3.2, 0.12, 0.15, 0.1 }, { ARROW, 1.7, 0.12, 0.08, 0.2, 0.05, 0.43 } },
	boomer = { gap = 0.15, pri = 5, shot = true, { LAND, 0.7, 0.1, 2, 0.3 }, { BOOM, 2.4, 0.12, 0.09, 0.25 } },
	boom = { gap = 0.15, pri = 5, shot = true, { BOOM, 1.5, 0.12, 0.24, 0.9 } },
	pop = { gap = 0.06, pri = 5, { JUMP, 1.5, 0.2, 1.4, 0.3 }, { OOF, 2.3, 0.2, 0.06, 0.2 } },
	bigpop = { gap = 0.1, pri = 5, { OOF, 1.1, 0.15, 0.12, 0.4 }, { BOOM, 1.9, 0.2, 0.2, 0.5 } },
	coin = { gap = 0.1, pri = 5, { TICK, 6.6, 0.04, 0.45, 0.12, 0.08 } },
	leak = { gap = 0.2, pri = 1, duck = 0.4, { OUCH, 0.95, 0, 0.25, 0.5, 0, 0, 0.7 }, { BOOM, 1.1, 0.1, 0.15, 0.5 } },
	hide = { gap = 0.5, pri = 2, { STEPS, 1.7, 0.1, 4, 1.3 }, { OUCH, 0.5, 0, 0.18, 0.8 } },
	heart = { gap = 0.5, pri = 4, { LAND, 0.55, 0, 2.4, 0.2 }, { LAND, 0.5, 0, 1.7, 0.25, 0.22 } },
	rustle = { gap = 0.25, pri = 2, { SWIM, 2.4, 0.2, 6, 0.35 } },
	sneak = { gap = 0.6, pri = 4, { SWIM, 2.4, 0.2, 5, 0.4 }, { OOF, 2.5, 0.1, 0.05, 0.12, 0.2 }, { OOF, 2.9, 0.1, 0.05, 0.12, 0.32 }, { OOF, 2.6, 0.1, 0.05, 0.12, 0.44 } }, -- a bush shakes and giggles
	boo = { gap = 0.2, pri = 2, { JUMP, 1.3, 0.1, 2.5, 0.3 }, { VOICE, 1.7, 0.06, 0.4, 0.5, 0.04, 0.14 }, { TICK, 5, 0, 0.5, 0.12, 0.35 }, { TICK, 5.6, 0, 0.5, 0.12, 0.43 }, { TICK, 6.6, 0, 0.55, 0.15, 0.51 } }, -- found one: pop, yelp, coins
	unhide = { gap = 0.3, pri = 2, { OUCH, 0.5, 0.05, 0.3, 0.8 } },
	bait = { gap = 0.5, pri = 4, { LAND, 1.6, 0.2, 5, 0.2 }, { LAND, 1.8, 0.2, 5, 0.2, 0.25 }, { LAND, 1.5, 0.2, 5, 0.2, 0.5 } },
	wave = { gap = 0.5, pri = 2, { CHIME, 1, 0, 0.4, 0.9 }, { CHIME, 1.5, 0, 0.4, 1.1, 0.16 }, { OUCH, 0.55, 0, 0.16, 0.8 } },
	lamp = { gap = 0.1, pri = 4, { TICK, 2, 0, 0.3, 0.3 } },
	stomp = { gap = 0.2, pri = 4, { BOOM, 0.8, 0.12, 0.22, 0.55 } },
	call = { gap = 1, pri = 1, { VOICE, 1.05, 0, 0.6, 0.75, 0, 0.14 }, { OOF, 0.75, 0, 0.18, 0.6, 0.05, 0, 1.7 } }, -- "HUH?!": the pitch goes up, like a question
	roar = { gap = 1, pri = 1, duck = 1.6, { OUCH, 0.24, 0.02, 0.9, 1.9 }, { OOF, 0.2, 0.02, 0.45, 1.8 }, { BOOM, 0.4, 0, 0.35, 3 }, { VOICE, 0.7, 0.02, 0.9, 1.4, 0, 0.14 } }, -- the voice is the part a phone can play
	bossdie = { gap = 1, pri = 1, { OUCH, 0.35, 0, 0.6, 1.4 }, { BOOM, 0.6, 0, 0.7, 3.5, 1.2 } },
	-- only when the music is off: the win and lose tunes are music
	win = { gap = 1, pri = 1, { TICK, 2, 0, 1, 0.3, 1.6 }, { TICK, 2.5, 0, 1, 0.3, 1.75 }, { TICK, 3, 0, 1, 0.3, 1.9 }, { TICK, 4, 0, 1.1, 0.5, 2.05 } },
	lose = { gap = 1, pri = 1, { TICK, 1.2, 0, 0.7, 0.4 }, { TICK, 0.95, 0, 0.7, 0.4, 0.25 }, { TICK, 0.7, 0, 0.8, 0.6, 0.5 } },
}
local VOICES = { [TICK] = 5, [BOOM] = 4, [LAND] = 3, [JUMP] = 3 } -- players per file in the fight pool; the rest get 2
local MAX_VOICES = 12
local BUS_GAIN = 2 -- sound comes out of a player's first wire 6 dB softer than the player's own level (measured)
local BUSY = 6 -- with more Hunters firing than this, shots drop 3 dB

local folder: Folder?
local pools: { [string]: { any } } = {}
local voices: { any } = {}
local lastPlayed: { [string]: number } = {}
local queue: { any } = {}
local firedAt: { [any]: number } = {}
local coinChain = 0
local soundBus, musicBus, musicTone, wind
local soundOff, musicOff = false, false

local function make(class: string, parent: Instance, props: any?): any
	local o = Instance.new(class) :: any
	for k, v in props or {} do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function wire(a: Instance, b: Instance)
	make("Wire", a, { SourceInstance = a, TargetInstance = b })
end
local function poolName(cue: any, file: string): string
	return (if cue.you then "you/" else "fight/") .. file
end

-- MUSIC. Scenes follow State, so late joiners and PLAY AGAIN are right by themselves. Only one track may ever play.
local songs: { [string]: any } = {} -- scene track name -> { player, vol, from, low, sting }
local scene: string? = nil
local song: any = nil -- the one that plays
local nextSong: string? = nil
local level, fadeOut, fadeIn, gap = 0, 1, 1, 0
local quietSince, waitUntil, duckUntil, duck, last = 0, 0, 0, 1, 0
local waitRoar = false
local heartAt = 0

local function hasBoss(wave: number): boolean
	for _, g in Config.forNight(State:GetAttribute("Night") or 1).Waves[wave] or {} do
		if g[1] == "Boss" then
			return true
		end
	end
	return false
end
local sceneKey, sceneNow = "", "setup"
local function sceneOf(): string
	local phase, wave = State:GetAttribute("Phase"), State:GetAttribute("Wave") or 0
	local result = State:GetAttribute("Result")
	local hiding = State:GetAttribute("Hiding") == true
	local key = `{phase}/{wave}/{result}/{hiding}/{State:GetAttribute("Night")}`
	if key ~= sceneKey then
		sceneKey = key
		sceneNow = if phase == "Result" then (if result == "Win" then "win" elseif result == "Lose" then "lose" else "setup")
			elseif phase ~= "Wave" then "setup"
			elseif hiding then "hiding"
			elseif hasBoss(wave) then "boss"
			elseif wave + 1 == #Config.Hours and hasBoss(wave + 1) then "last"
			else "fight"
	end
	return sceneNow
end

local function change(to: string, out: number, wait: number, inn: number)
	nextSong, fadeOut, gap, fadeIn = to, out, wait, inn
end
local function enter(new: string, old: string?)
	waitRoar, waitUntil = false, 0
	if old == nil and (new == "win" or new == "lose") then
		change("setup", 0.1, 0, 1) -- joined on the result screen: the moment is over
	elseif new == "win" or new == "lose" then
		if musicOff then
			Sounds.play(new)
			nextSong = "setup"
		elseif new == "win" then
			change("win", 0.5, 0.7, 0.01)
		else
			change("lose", 1, 0.05, 0.01)
		end
	elseif new == "boss" then
		change("boss", 0.25, 0, 0.3)
		if old and old ~= "hiding" then
			waitRoar, waitUntil = true, os.clock() + 5 -- near silence until he roars
		end
	elseif new == "hiding" then
		change("hiding", 0.2, 0, 0.05)
	elseif new == "setup" then
		change("setup", 0.7, 0, 0.6)
	else
		change("fight", 0.25, 0, 0.1) -- on the wave bell
	end
	if old == "hiding" then
		fadeOut = 0.2
	end
end

local function stepMusic(now: number, dt: number)
	local new = sceneOf()
	if new ~= scene then
		local old = scene
		scene = new
		enter(new, old)
	end
	if song and (musicOff or song ~= songs[nextSong :: string]) then
		level = math.max(0, level - dt / (if musicOff then 0.15 else fadeOut))
		if level == 0 then
			song.player:Stop() -- keeps its place for the next time
			song, quietSince = nil, now
		end
	elseif song then
		level = math.min(1, level + dt / fadeIn)
		if song.sting and not song.player.IsPlaying then
			song, quietSince = nil, now
			change("setup", 0.7, 0.4, 1.5)
		end
	elseif musicOff then
		if songs[nextSong :: string].sting then
			nextSong = "setup"
		end
	elseif now >= waitUntil and now - quietSince >= gap and songs[nextSong :: string].player.IsReady then
		song, level, waitRoar = songs[nextSong :: string], 0, false
		if song.sting then
			song.player.TimePosition, level = 0, 1
		elseif song.player.TimePosition < song.from then
			song.player.TimePosition = song.from
		end
		musicTone.LowGain, last = song.low, 0
		song.player.Volume = song.vol * level
		song.player:Play()
	end
	if song then
		song.player.Volume = song.vol * level
	end
	-- the wave before the boss: the top notes go and it gets 6 dB softer over 5 s
	if scene == "last" and song == songs.fight then
		last = math.min(1, last + dt / 5)
	end
	duck = if now < duckUntil then math.max(0.5, duck - dt / 0.1 * 0.5) else math.min(1, duck + dt / 0.8 * 0.5)
	musicBus.Volume = BUS_GAIN * duck * (1 - 0.5 * last)
	musicTone.HighGain = -20 * last
	if scene == "hiding" and now >= heartAt then
		heartAt = now + 0.95
		Sounds.play("heart")
	end
end

local function readMutes()
	musicOff = player:GetAttribute("MusicOff") == true
	soundOff = player:GetAttribute("SoundOff") == true
	soundBus.Volume = if soundOff then 0 else BUS_GAIN
	if soundOff then
		wind:Stop()
	elseif not wind.IsPlaying then
		wind:Play()
	end
end

function Sounds.start()
	if folder then
		return
	end
	local ok, err = pcall(function()
		local f = Instance.new("Folder")
		f.Name = "NKWorldAudio"
		local out = make("AudioDeviceOutput", f)
		local limiter = make("AudioLimiter", f)
		wire(limiter, out)
		soundBus = make("AudioFader", f, { Name = "SoundBus" })
		musicBus = make("AudioFader", f, { Name = "MusicBus" })
		musicTone = make("AudioEqualizer", f, { Name = "MusicTone", MidRange = NumberRange.new(300, 2000) })
		wire(soundBus, limiter)
		wire(musicTone, musicBus)
		wire(musicBus, limiter)
		for _, cue in cues do
			local need: { [string]: number } = {}
			for _, layer in cue do
				if type(layer) == "table" then
					local file = layer[1]
					need[file] = (need[file] or 0) + 1
					local name = poolName(cue, file)
					local pool = pools[name] or {}
					pools[name] = pool
					while #pool < math.max(need[file], if cue.you then 2 else VOICES[file] or 2) do
						local a = make("AudioPlayer", f, { Asset = if tonumber(file) then "rbxassetid://" .. file else "rbxasset://sounds/" .. file })
						wire(a, soundBus)
						local v = { player = a, stopAt = nil, pri = 9, at = 0 }
						table.insert(pool, v)
						table.insert(voices, v)
					end
				end
			end
		end
		wind = make("AudioPlayer", f, { Name = "Wind", Asset = "rbxasset://sounds/" .. FALL, Looping = true, PlaybackSpeed = 0.5, Volume = 0.8 })
		wire(wind, soundBus)
		-- a folder of its own: the boss arrival dims looping players that sit directly in NKWorldAudio, and the music makes its own silence
		local music = make("Folder", f, { Name = "Music" })
		for name, id in MUSIC do
			local t = TRACKS[id] or { vol = 0.4 }
			local sting = name == "win" or name == "lose"
			local a = make("AudioPlayer", music, { Name = name, Asset = "rbxassetid://" .. id, Looping = not sting, Volume = 0 })
			if t.loop and not sting then
				a.LoopRegion = NumberRange.new(t.loop[1], t.loop[2])
			end
			if t.len then
				a.PlaybackRegion = NumberRange.new(0, t.len)
			end
			wire(a, musicTone)
			songs[name] = { player = a, vol = t.vol, from = t.from or 0, low = t.low or 0, sting = sting }
		end
		f.Parent = SoundService
		folder = f
		readMutes()
		player:GetAttributeChangedSignal("MusicOff"):Connect(readMutes)
		player:GetAttributeChangedSignal("SoundOff"):Connect(readMutes)
	end)
	if not ok then
		warn("[NKWorld] sound is off: " .. tostring(err))
	end
end

-- the least important, then oldest voice that a sound of this priority may take
local function weakest(list: { any }, pri: number): any
	local best = nil
	for _, v in list do
		if v.stopAt and v.pri >= pri and (not best or v.pri > best.pri or (v.pri == best.pri and v.at < best.at)) then
			best = v
		end
	end
	return best
end
local function free(v: any)
	v.stopAt, v.bend = nil, nil
	v.player:Stop()
end

local function fire(cue: any, layer: any, now: number, speed: number, volume: number)
	local pool = pools[poolName(cue, layer[1])]
	local voice, busy = nil, 0
	for _, v in pool do
		if not v.stopAt then
			voice = v
			break
		end
	end
	for _, v in voices do
		busy += if v.stopAt then 1 else 0
	end
	voice = voice or weakest(pool, cue.pri)
	if not voice or not voice.player.IsReady then
		return
	end
	if not voice.stopAt and busy >= MAX_VOICES then
		local other = weakest(voices, cue.pri)
		if not other then
			return
		end
		free(other)
	end
	local a: AudioPlayer = voice.player
	a:Stop()
	a.TimePosition = layer[7] or 0
	a.PlaybackSpeed = layer[2] * speed * (1 + (math.random() - 0.5) * layer[3])
	a.Volume = layer[4] * volume
	a:Play()
	voice.stopAt, voice.pri, voice.at = now + layer[5], cue.pri, now
	voice.bend = if layer[8] then { from = layer[2], to = layer[8], len = layer[5] } else nil
end

function Sounds.play(name: string, speed: number?, loud: number?)
	local cue = cues[name]
	if not cue or not folder then
		return
	end
	local now = os.clock()
	if name == "roar" and waitRoar then
		waitRoar, waitUntil = false, now + 1.1 -- the roar first, then his tune
	end
	local since = now - (lastPlayed[name] or -10)
	if since < cue.gap then
		return
	end
	lastPlayed[name] = now
	if soundOff then
		return
	end
	if cue.duck then
		duckUntil = now + cue.duck
	end
	local pitch, volume = speed or 1, loud or 1
	if name == "coin" then
		coinChain = if since < 0.8 then math.min(coinChain + 1, 7) else 0
		pitch = 1 + coinChain * 0.05
	elseif cue.shot then
		local n = 0
		for _, at in firedAt do
			n += if now - at < 2.3 then 1 else 0
		end
		volume = if n > BUSY then 0.71 else 1
	end
	for _, layer in cue do
		if type(layer) == "table" then
			if (layer[6] or 0) > 0 then
				table.insert(queue, { at = now + layer[6], cue = cue, layer = layer, speed = pitch, volume = volume })
			else
				fire(cue, layer, now, pitch, volume)
			end
		end
	end
end

-- this Hunter (pad number or id) fired just now
function Sounds.fired(id: any)
	firedAt[id] = os.clock()
end

local lastStep = os.clock()
function Sounds.step()
	if not folder then
		return
	end
	local now = os.clock()
	local dt = math.min(now - lastStep, 0.25)
	lastStep = now
	for i = #queue, 1, -1 do
		local q = queue[i]
		if q.at <= now then
			table.remove(queue, i)
			fire(q.cue, q.layer, now, q.speed, q.volume)
		end
	end
	for _, v in voices do
		if v.stopAt then
			if now >= v.stopAt then
				free(v)
			elseif v.bend then
				v.player.PlaybackSpeed = v.bend.from + (v.bend.to - v.bend.from) * math.clamp((now - v.at) / v.bend.len, 0, 1)
			end
		end
	end
	stepMusic(now, dt)
end

function Sounds.clear()
	table.clear(queue)
	table.clear(firedAt)
end

return Sounds
